import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/hiring_request.dart';
import '../../domain/repositories/hiring_repository.dart';
import '../cubit/hiring_load_cubit.dart';
import '../widgets/hiring_page.dart';
import '../widgets/hiring_request_cards.dart';

typedef _Cubit = HiringLoadCubit<HiringRequest>;
typedef _State = HiringLoadState<HiringRequest>;

/// The tabs of a request's talents.
enum _Tab {
  all,
  inProgress,
  cancelled,
  completed;

  bool shows(HiringRequestItem item) => switch (this) {
    _Tab.all => true,
    _Tab.inProgress => item.stage.inProgress,
    _Tab.cancelled => item.stage == HiringRequestStage.cancelled,
    _Tab.completed => item.stage == HiringRequestStage.completed,
  };
}

/// One hiring request: its summary and its talents by tab.
class HiringRequestView extends StatelessWidget {
  const HiringRequestView({
    super.key,
    required this.repository,
    required this.workspaceId,
    required this.requestId,
    this.preview = false,
  });
  final HiringRepository repository;
  final String workspaceId;
  final String requestId;
  final bool preview;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        _Cubit(() => repository.request(workspaceId, requestId))..load(),
    child: Builder(
      builder: (context) => HiringPage(
        workspaceId: workspaceId,
        preview: preview,
        onLocaleChanged: context.read<_Cubit>().load,
        child: BlocBuilder<_Cubit, _State>(
          builder: (context, state) => HiringBody<HiringRequest>(
            data: state.data,
            failure: state.failure,
            onRetry: context.read<_Cubit>().load,
            builder: (request) => _Request(
              request: request,
              // What was done on the talent's page shows here too.
              onDetails: (item) async {
                final cubit = context.read<_Cubit>();
                await context.push(
                  AppRouter.hiringItemOf(
                    workspaceId,
                    requestId,
                    item.id,
                    preview: preview,
                  ),
                );
                if (!cubit.isClosed) await cubit.load();
              },
            ),
          ),
        ),
      ),
    ),
  );
}

class _Request extends StatefulWidget {
  const _Request({required this.request, required this.onDetails});
  final HiringRequest request;
  final ValueChanged<HiringRequestItem> onDetails;

  @override
  State<_Request> createState() => _RequestState();
}

class _RequestState extends State<_Request> {
  var _tab = _Tab.all;
  late Map<_Tab, List<HiringRequestItem>> _items = _group();

  @override
  void didUpdateWidget(_Request oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.request != widget.request) _items = _group();
  }

  Map<_Tab, List<HiringRequestItem>> _group() => {
    for (final tab in _Tab.values)
      tab: widget.request.items.where(tab.shows).toList(),
  };

  @override
  Widget build(BuildContext context) {
    final items = _items[_tab]!;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 3, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              children: [
                HiringRequestHeader(request: widget.request),
                const SizedBox(height: 16),
                _Tabs(
                  selected: _tab,
                  counts: {
                    for (final entry in _items.entries)
                      entry.key: entry.value.length,
                  },
                  onSelected: (tab) => setState(() => _tab = tab),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 96),
          sliver: SliverList.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 16),
            itemBuilder: (context, index) => HiringRequestItemCard(
              item: items[index],
              onDetails: () => widget.onDetails(items[index]),
            ),
          ),
        ),
      ],
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.selected,
    required this.counts,
    required this.onSelected,
  });
  final _Tab selected;
  final Map<_Tab, int> counts;
  final ValueChanged<_Tab> onSelected;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.neutral200)),
    ),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final tab in _Tab.values)
            InkWell(
              onTap: () => onSelected(tab),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      width: 2,
                      color: tab == selected
                          ? QaderDesign.primary
                          : Colors.transparent,
                    ),
                  ),
                ),
                child: Text(
                  'hiring_tab_${tab.name}'.tr(
                    context: context,
                    namedArgs: {'count': '${counts[tab] ?? 0}'},
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    fontWeight: tab == selected
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: tab == selected
                        ? QaderDesign.primary
                        : AppColors.neutral600,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
