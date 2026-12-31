import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/router/route_args.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/hiring_follow_up.dart';
import '../../domain/entities/hiring_item.dart';
import '../../domain/repositories/hiring_repository.dart';
import '../cubit/hiring_item_cubit.dart';
import '../widgets/hiring_accepted_cards.dart';
import '../widgets/hiring_interview_card.dart';
import '../widgets/hiring_item_header.dart';
import '../widgets/hiring_item_sections.dart';
import '../widgets/hiring_page.dart';
import '../widgets/hiring_replacements.dart';
import '../widgets/hiring_sheets.dart';

/// One talent of a hiring request: the offer, the interview and the outcome,
/// with what the client can do to it (hold, resume, cancel, decide, ask for
/// a new interview time).
class HiringItemView extends StatelessWidget {
  const HiringItemView({
    super.key,
    required this.repository,
    required this.workspaceId,
    required this.requestId,
    required this.itemId,
    this.preview = false,
  });
  final HiringRepository repository;
  final String workspaceId;
  final String requestId;
  final String itemId;
  final bool preview;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => HiringItemCubit(
      repository,
      workspaceId: workspaceId,
      requestId: requestId,
      itemId: itemId,
    )..load(),
    child: Builder(
      builder: (context) => HiringPage(
        workspaceId: workspaceId,
        preview: preview,
        onLocaleChanged: context.read<HiringItemCubit>().load,
        child: BlocConsumer<HiringItemCubit, HiringItemState>(
          listenWhen: (before, now) =>
              now.done != null || now.actionFailure != null,
          listener: _onResult,
          buildWhen: (before, now) =>
              before.item != now.item ||
              before.failure != now.failure ||
              before.sending != now.sending ||
              before.suggestions != now.suggestions ||
              before.hired != now.hired,
          builder: (context, state) => HiringBody<HiringItem>(
            data: state.item,
            failure: state.failure,
            onRetry: context.read<HiringItemCubit>().load,
            builder: (item) => _Item(
              item: item,
              workspaceId: workspaceId,
              preview: preview,
              sending: state.sending,
              suggestions: state.suggestions,
              hired: state.hired,
            ),
          ),
        ),
      ),
    ),
  );

  void _onResult(BuildContext context, HiringItemState state) {
    if (state.done case final done?) {
      showAppToast(
        context,
        'hiring_done_${done.name}'.tr(context: context),
        type: ToastType.success,
      );
    } else if (state.actionFailure case final failure?) {
      final message = failure.message;
      showAppToast(
        context,
        message == 'service_pending' || message.startsWith('hiring_')
            ? message.tr(context: context)
            : message,
        type: ToastType.error,
      );
    }
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.item,
    required this.workspaceId,
    required this.preview,
    required this.sending,
    required this.suggestions,
    required this.hired,
  });
  final HiringItem item;
  final String workspaceId;
  final bool preview;
  final HiringItemAction? sending;
  final List<ReplacementSuggestion> suggestions;
  final HiredTalent? hired;

  /// Opens [suggestion]'s profile to offer it this talent's place. Once
  /// offered, the request (where the new talent is) shows again.
  Future<void> _replace(
    BuildContext context,
    ReplacementSuggestion suggestion,
  ) async {
    final offered = await context.push<Object?>(
      AppRouter.marketplaceOf(
        workspaceId,
        talentId: suggestion.talentId,
        replacement: preview,
        preview: preview,
      ),
      extra: preview
          ? null
          : ReplacementTarget(
              itemId: item.id,
              salary: item.offer.salary,
              currency: item.offer.currency,
              contractType: item.contractCode,
              interviewRequired: item.interviewRequired,
            ),
    );
    if (offered == true && context.mounted) context.pop();
  }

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

  Future<void> _onAction(BuildContext context, HiringMenuAction action) async {
    final cubit = context.read<HiringItemCubit>();
    if (action == HiringMenuAction.resume) {
      return cubit.run(HiringItemAction.resume);
    }
    final (question, run) = switch (action) {
      HiringMenuAction.hold => (HiringQuestion.hold, HiringItemAction.hold),
      HiringMenuAction.cancel => (
        HiringQuestion.cancel,
        HiringItemAction.cancel,
      ),
      _ => (HiringQuestion.cantAttend, HiringItemAction.newInterviewTime),
    };
    final reason = await showHiringQuestion(
      context,
      question,
      notice: question == HiringQuestion.cancel ? null : _scheduled(context),
    );
    if (reason != null) await cubit.run(run, reason: reason);
  }

  Future<void> _onReject(BuildContext context) async {
    final cubit = context.read<HiringItemCubit>();
    final reason = await showHiringQuestion(context, HiringQuestion.reject);
    if (reason == null) return;
    await cubit.run(HiringItemAction.reject, reason: reason);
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
            // The sample link leads nowhere: the preview only says so.
            onJoin: preview
                ? () => showPendingFeature(context, 'hiring_join_interview')
                : () => _join(context, item.interview?.meetingLink ?? ''),
            onReject: () => _onReject(context),
            onProceed: () =>
                context.read<HiringItemCubit>().run(HiringItemAction.proceed),
            onAccept: () => context.read<HiringItemCubit>().run(
              HiringItemAction.acceptInterviewTime,
            ),
            onNewTime: () => _onAction(context, HiringMenuAction.cantAttend),
            sending: sending,
          )
        else if (item.status == HiringItemStatus.accepted)
          HiringAcceptedCards(item: item, hired: hired)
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
        if (suggestions.isNotEmpty) ...[
          const SizedBox(height: 16),
          HiringReplacements(
            suggestions: suggestions,
            onOpen: (suggestion) => _replace(context, suggestion),
          ),
        ],
      ],
    );
  }
}

/// Opens the interview's meeting in its own app (Meet, Zoom) or the browser.
Future<void> _join(BuildContext context, String link) async {
  final uri = Uri.tryParse(link.trim());
  if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) {
    showAppToast(
      context,
      'hiring_join_no_link'.tr(context: context),
      type: ToastType.info,
    );
    return;
  }
  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (opened || !context.mounted) return;
  showAppToast(
    context,
    'hiring_join_failed'.tr(context: context),
    type: ToastType.error,
  );
}
