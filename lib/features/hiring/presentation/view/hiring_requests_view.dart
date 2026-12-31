import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/hiring_request.dart';
import '../../domain/repositories/hiring_repository.dart';
import '../cubit/hiring_requests_cubit.dart';
import '../widgets/hiring_page.dart';
import '../widgets/hiring_request_cards.dart';

/// "Hiring Requests" of the workspace, searched and filtered by status and
/// created date through the API.
class HiringRequestsView extends StatelessWidget {
  const HiringRequestsView({
    super.key,
    required this.repository,
    required this.workspaceId,
    this.workspaceName,
    this.preview = false,
  });
  final HiringRepository repository;

  /// Reads the open workspace's name; empty when unknown.
  final Future<String> Function()? workspaceName;
  final String workspaceId;
  final bool preview;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => HiringRequestsCubit(
      repository,
      workspaceId,
      readWorkspaceName: workspaceName,
    )..load(),
    child: Builder(
      builder: (context) => HiringPage(
        workspaceId: workspaceId,
        preview: preview,
        onLocaleChanged: context.read<HiringRequestsCubit>().load,
        child: BlocBuilder<HiringRequestsCubit, HiringRequestsState>(
          buildWhen: (a, b) =>
              a.list != b.list ||
              a.loading != b.loading ||
              a.failure != b.failure,
          builder: (context, state) {
            final list = state.list;
            // The first load fills the screen; later ones keep the header.
            if (list == null) {
              return HiringBody<HiringRequestList>(
                data: null,
                failure: state.loading ? null : state.failure,
                onRetry: context.read<HiringRequestsCubit>().load,
                builder: (_) => const SizedBox.shrink(),
              );
            }
            return _List(
              state: state,
              list: list,
              onOpen: (request) => context.push(
                AppRouter.hiringRequestsOf(
                  workspaceId,
                  requestId: request.id,
                  preview: preview,
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

class _List extends StatelessWidget {
  const _List({required this.state, required this.list, required this.onOpen});
  final HiringRequestsState state;
  final HiringRequestList list;
  final ValueChanged<HiringRequestSummary> onOpen;

  @override
  Widget build(BuildContext context) {
    final requests = list.requests;
    final Widget? note = switch (state) {
      HiringRequestsState(loading: true) => const _CardsSkeleton(),
      HiringRequestsState(failure: final failure?) => _Failure(failure),
      _ when requests.isEmpty => Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Text(
          'hiring_requests_none'.tr(context: context),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.neutral600),
        ),
      ),
      _ => null,
    };
    return ListView.separated(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 3, 16, 96),
      itemCount: 1 + (note == null ? requests.length : 1),
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        if (index == 0) return _Header(workspaceName: list.workspaceName);
        if (note != null) return note;
        final request = requests[index - 1];
        return HiringRequestCard(
          request: request,
          onTap: () => onOpen(request),
        );
      },
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure(this.failure);
  final Failure failure;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        failure.message.startsWith('hiring_')
            ? failure.message.tr(context: context)
            : failure.message,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 12),
      DefaultButton.compact(
        text: 'auth_retry'.tr(context: context),
        onPressed: context.read<HiringRequestsCubit>().load,
      ),
    ],
  );
}

/// Two request cards while a search or filter loads.
class _CardsSkeleton extends StatelessWidget {
  const _CardsSkeleton();

  @override
  Widget build(BuildContext context) => const Shimmer(
    child: Column(children: [_card, SizedBox(height: 16), _card]),
  );

  static const _card = SkeletonCard(
    padding: EdgeInsets.all(16),
    children: [
      SkeletonBox(width: 160, height: 16),
      SkeletonBox(height: 12),
      SkeletonBox(height: 8, radius: 4),
    ],
  );
}

class _Header extends StatefulWidget {
  const _Header({required this.workspaceName});
  final String workspaceName;

  @override
  State<_Header> createState() => _HeaderState();
}

class _HeaderState extends State<_Header> {
  late final _search = TextEditingController(
    text: context.read<HiringRequestsCubit>().state.search,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HiringRequestsCubit>();
    Future<void> pickDates() async {
      final now = DateTime.now();
      final state = cubit.state;
      final from = state.from, to = state.to;
      final range = await showDateRangePicker(
        context: context,
        firstDate: DateTime(now.year - 5),
        lastDate: DateTime(now.year + 1, 12, 31),
        initialDateRange: from != null && to != null
            ? DateTimeRange(start: from, end: to)
            : null,
      );
      if (range != null) cubit.filterDates(range.start, range.end);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'hiring_requests_title'.tr(context: context),
          style: const TextStyle(
            fontSize: 20,
            height: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        BlocSelector<HiringRequestsCubit, HiringRequestsState, String>(
          selector: (state) => widget.workspaceName.isEmpty
              ? state.workspaceName
              : widget.workspaceName,
          builder: (context, name) => name.isEmpty
              ? const SizedBox.shrink()
              : Text(
                  'hiring_active_workspace_name'.tr(
                    context: context,
                    namedArgs: {'name': name},
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: AppColors.neutral600,
                  ),
                ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _search,
          onChanged: cubit.search,
          textInputAction: TextInputAction.search,
          inputFormatters: [LengthLimitingTextInputFormatter(100)],
          style: const TextStyle(fontSize: 14, height: 20 / 14),
          decoration: InputDecoration(
            hintText: 'marketplace_search_hint'.tr(context: context),
            hintStyle: const TextStyle(
              fontSize: 14,
              height: 20 / 14,
              color: AppColors.neutral500,
            ),
            prefixIcon: const Icon(
              Icons.search,
              size: 22,
              color: QaderDesign.ink,
            ),
            // The one filter that is not a dropdown below: the dates.
            suffixIcon: IconButton(
              tooltip: 'hiring_pick_dates'.tr(context: context),
              onPressed: pickDates,
              icon: const Icon(
                Icons.tune,
                size: 18,
                color: QaderDesign.primary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child:
                  BlocSelector<
                    HiringRequestsCubit,
                    HiringRequestsState,
                    HiringRequestStatus?
                  >(
                    selector: (state) => state.status,
                    builder: (context, status) => PopupMenuButton<String>(
                      tooltip: 'hiring_all_statuses'.tr(context: context),
                      onSelected: (value) => cubit.filter(
                        HiringRequestStatus.values.asNameMap()[value],
                      ),
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: '',
                          child: Text(
                            'hiring_all_statuses'.tr(context: context),
                          ),
                        ),
                        for (final option in HiringRequestStatus.values)
                          PopupMenuItem(
                            value: option.name,
                            child: Text(_statusLabel(context, option)),
                          ),
                      ],
                      child: _Selector(
                        status == null
                            ? 'hiring_all_statuses'.tr(context: context)
                            : _statusLabel(context, status),
                      ),
                    ),
                  ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: BlocBuilder<HiringRequestsCubit, HiringRequestsState>(
                buildWhen: (a, b) => a.from != b.from || a.to != b.to,
                builder: (context, state) => PopupMenuButton<bool>(
                  tooltip: 'hiring_all_dates'.tr(context: context),
                  onSelected: (pick) =>
                      pick ? pickDates() : cubit.filterDates(null, null),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: false,
                      child: Text('hiring_all_dates'.tr(context: context)),
                    ),
                    PopupMenuItem(
                      value: true,
                      child: Text('hiring_pick_dates'.tr(context: context)),
                    ),
                  ],
                  child: _Selector(_datesLabel(context, state.from, state.to)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// "All Dates", or the chosen days.
String _datesLabel(BuildContext context, DateTime? from, DateTime? to) {
  if (from == null || to == null) {
    return 'hiring_all_dates'.tr(context: context);
  }
  final format = DateFormat.yMMMd(context.locale.toString());
  return from == to
      ? format.format(from)
      : '${format.format(from)} - ${format.format(to)}';
}

String _statusLabel(BuildContext context, HiringRequestStatus status) =>
    'hiring_request_status_${status.name}'.tr(context: context);

/// A closed dropdown ("All Statuses").
class _Selector extends StatelessWidget {
  const _Selector(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppColors.neutral300),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              height: 20 / 14,
              color: AppColors.neutral600,
            ),
          ),
        ),
        const Icon(
          Icons.keyboard_arrow_down,
          size: 20,
          color: AppColors.neutral600,
        ),
      ],
    ),
  );
}
