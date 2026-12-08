import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/hiring_item.dart';
import '../../domain/repositories/hiring_repository.dart';
import '../cubit/hiring_load_cubit.dart';
import '../widgets/hiring_accepted_cards.dart';
import '../widgets/hiring_interview_card.dart';
import '../widgets/hiring_item_header.dart';
import '../widgets/hiring_item_sections.dart';
import '../widgets/hiring_page.dart';
import '../widgets/hiring_sheets.dart';

typedef _Cubit = HiringLoadCubit<HiringItem>;
typedef _State = HiringLoadState<HiringItem>;

/// One talent of a hiring request: the offer, the interview and the outcome.
/// Built from Figma; only the preview routes open it, and every action says
/// that the service is not connected yet.
class HiringItemView extends StatelessWidget {
  const HiringItemView({
    super.key,
    required this.repository,
    required this.workspaceId,
    required this.itemId,
    this.preview = false,
  });
  final HiringRepository repository;
  final String workspaceId;
  final String itemId;
  final bool preview;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => _Cubit(() => repository.item(workspaceId, itemId))..load(),
    child: Builder(
      builder: (context) => HiringPage(
        workspaceId: workspaceId,
        preview: preview,
        onLocaleChanged: context.read<_Cubit>().load,
        child: BlocBuilder<_Cubit, _State>(
          builder: (context, state) => HiringBody<HiringItem>(
            data: state.data,
            failure: state.failure,
            onRetry: context.read<_Cubit>().load,
            builder: (item) =>
                _Item(item: item, workspaceId: workspaceId, preview: preview),
          ),
        ),
      ),
    ),
  );
}

class _Item extends StatelessWidget {
  const _Item({
    required this.item,
    required this.workspaceId,
    required this.preview,
  });
  final HiringItem item;
  final String workspaceId;
  final bool preview;

  /// "Interview — Jun 18, 2025 at 2:00 PM", what holding or skipping stops.
  String? _scheduled(BuildContext context) {
    final interview = item.interview;
    if (interview == null ||
        item.status != HiringItemStatus.interviewScheduled) {
      return null;
    }
    final locale = context.locale.toString();
    return 'hiring_scheduled_activity'.tr(
      context: context,
      namedArgs: {
        'date': DateFormat.yMMMd(locale).format(interview.startsAt),
        'time': DateFormat.jm(locale).format(interview.startsAt),
      },
    );
  }

  void _onAction(BuildContext context, HiringMenuAction action) {
    switch (action) {
      case HiringMenuAction.hold:
        showHiringQuestion(
          context,
          HiringQuestion.hold,
          notice: _scheduled(context),
        );
      case HiringMenuAction.cancel:
        showHiringQuestion(context, HiringQuestion.cancel);
      case HiringMenuAction.cantAttend:
        showHiringQuestion(
          context,
          HiringQuestion.cantAttend,
          notice: _scheduled(context),
        );
      case HiringMenuAction.resume:
        showPendingFeature(context, 'hiring_menu_resume');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cancellation = item.cancellation;
    final interviewStep = item.step == HiringStep.interview;
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 3, 16, 96),
      children: [
        HiringItemHeader(
          item: item,
          onProfile: () => context.push(
            AppRouter.marketplaceOf(
              workspaceId,
              talentId: item.talentId,
              preview: preview,
            ),
          ),
          onAction: (action) => _onAction(context, action),
        ),
        if (item.failed) ...[
          const SizedBox(height: 16),
          HiringStatusBanner(item: item),
        ],
        const SizedBox(height: 16),
        HiringProgress(item: item),
        const SizedBox(height: 16),
        if (interviewStep)
          HiringInterviewCard(
            item: item,
            onJoin: () => showPendingFeature(context, 'hiring_join_interview'),
            onReject: () => showPendingFeature(context, 'hiring_reject_talent'),
            onProceed: () =>
                showPendingFeature(context, 'hiring_proceed_talent'),
          )
        else if (item.status == HiringItemStatus.accepted)
          HiringAcceptedCards(item: item)
        else ...[
          HiringOfferCard(item: item),
          if (cancellation != null) ...[
            const SizedBox(height: 16),
            HiringCancellationCard(cancellation: cancellation),
          ],
          if (!item.failed) ...[
            const SizedBox(height: 16),
            HiringWaitingNotice(item: item),
          ],
        ],
      ],
    );
  }
}
