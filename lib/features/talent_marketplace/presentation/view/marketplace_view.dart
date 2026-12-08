import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_home_header.dart';
import '../../../../core/widgets/client_drawer.dart';
import '../../../../core/widgets/client_page.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/locale_change_listener.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/marketplace_query.dart';
import '../../domain/repositories/marketplace_repository.dart';
import '../cubit/marketplace_cubit.dart';
import '../widgets/marketplace_filters_sheet.dart';
import '../widgets/marketplace_messages.dart';
import '../widgets/marketplace_skeleton.dart';
import '../widgets/marketplace_talent_card.dart';
import '../widgets/marketplace_talent_parts.dart';

/// Talent Marketplace: search, filter and add talents to the squad.
class MarketplaceView extends StatelessWidget {
  const MarketplaceView({
    super.key,
    required this.repository,
    required this.workspaceId,
    this.preview = false,
  });
  final MarketplaceRepository repository;
  final String workspaceId;
  final bool preview;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => MarketplaceCubit(repository, workspaceId)..start(),
    child: ClientPage(
      drawer: ClientDrawer(workspaceId: workspaceId, preview: preview),
      child: Builder(
        // Labels follow the app language: reload on change.
        builder: (context) => LocaleChangeListener(
          onChanged: context.read<MarketplaceCubit>().start,
          child: _Marketplace(preview: preview),
        ),
      ),
    ),
  );
}

class _Marketplace extends StatelessWidget {
  const _Marketplace({required this.preview});
  final bool preview;

  @override
  Widget build(BuildContext context) =>
      BlocListener<MarketplaceCubit, MarketplaceState>(
        listenWhen: (a, b) =>
            b.actionFailure != null && a.actionFailure != b.actionFailure,
        listener: (context, state) =>
            showMarketplaceFailure(context, state.actionFailure!),
        child: Column(
          children: [
            const SizedBox(height: 4),
            const AppHomeHeader(),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 3, 16, 16),
              child: Column(
                children: [
                  const MarketplaceHeading(),
                  const SizedBox(height: 16),
                  DefaultButton.compact(
                    height: 44,
                    text: 'workspace_new_hiring_request'.tr(context: context),
                    // The squad becomes a request on the hiring screen,
                    // which is preview only for now.
                    onPressed: preview
                        ? () => context.push(
                            AppRouter.hiringTeamOf(
                              context.read<MarketplaceCubit>().workspaceId,
                              preview: true,
                            ),
                          )
                        : () => showPendingFeature(
                            context,
                            'workspace_new_hiring_request',
                          ),
                  ),
                  const SizedBox(height: 16),
                  const _SearchBar(),
                  const SizedBox(height: 16),
                  const _CountRow(),
                ],
              ),
            ),
            Expanded(child: _Results(preview: preview)),
          ],
        ),
      );
}

class _SearchBar extends StatefulWidget {
  const _SearchBar();
  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  final _text = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _search() {
    _debounce?.cancel();
    context.read<MarketplaceCubit>().search(_text.text);
  }

  void _changed(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _search);
  }

  Future<void> _openFilters(MarketplaceFilters filters) async {
    final cubit = context.read<MarketplaceCubit>();
    final query = await showMarketplaceFilters(
      context,
      filters: filters,
      query: cubit.state.query,
    );
    // The text typed meanwhile wins over the sheet's copy of it.
    if (query != null && !cubit.isClosed) {
      await cubit.apply(query.withSearch(_text.text));
    }
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _text,
    textInputAction: TextInputAction.search,
    onChanged: _changed,
    onSubmitted: (_) => _search(),
    // The API takes at most 100 characters.
    inputFormatters: [LengthLimitingTextInputFormatter(100)],
    style: const TextStyle(fontSize: 14, height: 20 / 14, letterSpacing: 0),
    decoration: InputDecoration(
      hintText: 'marketplace_search_hint'.tr(context: context),
      hintStyle: const TextStyle(
        fontSize: 14,
        height: 20 / 14,
        letterSpacing: 0,
        color: AppColors.neutral500,
      ),
      prefixIcon: const Icon(Icons.search, size: 22, color: QaderDesign.ink),
      suffixIcon:
          BlocSelector<
            MarketplaceCubit,
            MarketplaceState,
            (MarketplaceFilters?, bool)
          >(
            selector: (state) => (state.filters, state.query.isFiltered),
            builder: (context, data) {
              final (filters, active) = data;
              return IconButton(
                tooltip: 'marketplace_filters'.tr(context: context),
                // Keeps the field at Figma's 40 px.
                padding: EdgeInsets.zero,
                style: IconButton.styleFrom(
                  minimumSize: const Size.square(40),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: filters == null ? null : () => _openFilters(filters),
                icon: Badge(
                  isLabelVisible: active,
                  smallSize: 6,
                  child: Icon(
                    Icons.tune,
                    size: 18,
                    color: filters == null
                        ? AppColors.neutral300
                        : QaderDesign.primary,
                  ),
                ),
              );
            },
          ),
    ),
  );
}

class _CountRow extends StatelessWidget {
  const _CountRow();
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<MarketplaceCubit, MarketplaceState>(
        buildWhen: (a, b) =>
            a.total != b.total || a.loading != b.loading || a.query != b.query,
        builder: (context, state) => SizedBox(
          height: 20,
          child: Row(
            children: [
              Expanded(
                child: state.loading || state.failure != null
                    ? const SizedBox.shrink()
                    : Text(
                        'marketplace_count'.tr(
                          context: context,
                          namedArgs: {'count': '${state.total}'},
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          height: 20 / 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.neutral500,
                        ),
                      ),
              ),
              TextButton(
                onPressed: state.query.isFiltered
                    ? context.read<MarketplaceCubit>().clearFilters
                    : null,
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  padding: EdgeInsets.zero,
                  foregroundColor: QaderDesign.primary,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'marketplace_clear_filters'.tr(context: context),
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _Results extends StatelessWidget {
  const _Results({required this.preview});
  final bool preview;

  Future<void> _open(BuildContext context, String talentId) async {
    final cubit = context.read<MarketplaceCubit>();
    final changed = await context.push<bool>(
      AppRouter.marketplaceOf(
        cubit.workspaceId,
        talentId: talentId,
        preview: preview,
      ),
    );
    if (changed == true && !cubit.isClosed) await cubit.refreshLoaded();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<MarketplaceCubit, MarketplaceState>(
        builder: (context, state) {
          final cubit = context.read<MarketplaceCubit>();
          if (state.loading) {
            return ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 3,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (_, _) => const MarketplaceCardSkeleton(),
            );
          }
          if (state.failure case final failure? when state.talents.isEmpty) {
            return MarketplaceFailure(failure: failure, onRetry: cubit.start);
          }
          if (state.talents.isEmpty) return const MarketplaceEmpty();
          final more = state.hasMore;
          return NotificationListener<ScrollNotification>(
            onNotification: (scroll) {
              // After a failed page only the button below tries again.
              if (scroll.metrics.extentAfter < 400 && state.failure == null) {
                cubit.loadMore();
              }
              return false;
            },
            child: ListView.separated(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
              itemCount: state.talents.length + (more ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                if (index == state.talents.length) {
                  return state.failure == null
                      ? const MarketplaceCardSkeleton()
                      : DefaultButton.compact(
                          isOutlined: true,
                          text: 'auth_retry'.tr(context: context),
                          onPressed: cubit.loadMore,
                        );
                }
                final talent = state.talents[index];
                final free = state.busyTalentId == null;
                // A preview has no squad to change.
                void pending() =>
                    showPendingFeature(context, 'marketplace_add_to_squad');
                return MarketplaceTalentCard(
                  talent: talent,
                  busy: state.busyTalentId == talent.id,
                  onView: () => _open(context, talent.id),
                  onAdd: preview
                      ? pending
                      : free
                      ? () => cubit.addToSquad(talent.id)
                      : null,
                  onRemove: free
                      ? () => cubit.removeFromSquad(talent.id)
                      : null,
                );
              },
            ),
          );
        },
      );
}
