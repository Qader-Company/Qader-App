import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/hiring_item.dart';
import '../cubit/hiring_item_cubit.dart';
import 'hiring_interview_proposed.dart';
import 'hiring_interview_scheduled.dart';
import 'hiring_widgets.dart';

/// "Interview Scheduling" in each of its states.
class HiringInterviewCard extends StatelessWidget {
  const HiringInterviewCard({
    super.key,
    required this.item,
    required this.onJoin,
    required this.onReject,
    required this.onProceed,
    required this.onAccept,
    required this.onNewTime,
    this.sending,
  });
  final HiringItem item;
  final VoidCallback onJoin;
  final VoidCallback onAccept;
  final VoidCallback onNewTime;
  final VoidCallback onReject;
  final VoidCallback onProceed;

  /// The action on its way: the buttons wait.
  final HiringItemAction? sending;

  @override
  Widget build(BuildContext context) {
    final interview = item.interview;
    final proposed =
        interview != null &&
        (item.status == HiringItemStatus.waitingForTimes ||
            item.canAcceptInterview);
    final (chipKey, tone) = switch (item.status) {
      _ when proposed => ('hiring_interview_proposed', HiringTone.info),
      HiringItemStatus.interviewScheduled => (
        'hiring_interview_scheduled',
        HiringTone.success,
      ),
      HiringItemStatus.interviewCancelled => (
        'hiring_interview_cancelled',
        HiringTone.danger,
      ),
      HiringItemStatus.interviewCompleted || HiringItemStatus.clientRejected =>
        ('hiring_interview_completed', HiringTone.info),
      _ => ('hiring_waiting_for_times', HiringTone.info),
    };
    return HiringCard(
      children: [
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.calendar_month,
                size: 18,
                color: QaderDesign.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'hiring_interview_scheduling'.tr(context: context),
                style: hiringTitle,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: HiringChip(
            chipKey.tr(context: context),
            background: tone == HiringTone.info
                ? AppColors.blueSoft
                : tone.background,
            foreground: tone.foreground,
          ),
        ),
        const SizedBox(height: 16),
        if (interview == null)
          const _Waiting()
        else if (proposed)
          HiringProposedInterview(
            item: item,
            interview: interview,
            onAccept: onAccept,
            onNewTime: onNewTime,
            accepting: sending == HiringItemAction.acceptInterviewTime,
            enabled: sending == null,
          )
        else
          switch (item.status) {
            HiringItemStatus.interviewCancelled => _Cancelled(
              interview: interview,
            ),
            HiringItemStatus.interviewCompleted ||
            HiringItemStatus.clientRejected => _Completed(
              item: item,
              interview: interview,
              onReject: onReject,
              onProceed: onProceed,
              deciding:
                  sending == HiringItemAction.proceed ||
                  sending == HiringItemAction.reject,
            ),
            _ => HiringScheduledInterview(
              item: item,
              interview: interview,
              onJoin: onJoin,
            ),
          },
      ],
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting();
  @override
  Widget build(BuildContext context) => Column(
    children: [
      const CircleAvatar(
        radius: 26,
        backgroundColor: AppColors.blueSoft,
        child: CircleAvatar(
          radius: 16,
          backgroundColor: QaderDesign.primary,
          child: Icon(Icons.schedule, size: 18, color: Colors.white),
        ),
      ),
      const SizedBox(height: 16),
      Text(
        'hiring_preparing_times'.tr(context: context),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      ),
      const SizedBox(height: 8),
      Text(
        'hiring_notified_when_ready'.tr(context: context),
        textAlign: TextAlign.center,
        style: hiringLabel,
      ),
      const SizedBox(height: 16),
      _NoAction('hiring_no_action_now'.tr(context: context)),
    ],
  );
}

class _NoAction extends StatelessWidget {
  const _NoAction(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Icon(Icons.info, size: 14, color: AppColors.neutral500),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 10,
            height: 1.5,
            color: AppColors.neutral600,
          ),
        ),
      ),
    ],
  );
}

class _Cancelled extends StatelessWidget {
  const _Cancelled({required this.interview});
  final HiringInterview interview;
  @override
  Widget build(BuildContext context) {
    final (day, hours) = hiringInterviewWhen(context, interview);
    return HiringInterviewBox(
      tone: HiringTone.danger,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.red100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(Icons.error, size: 16, color: AppColors.red600),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  switch (interview.cancelledBy) {
                    HiringParty.talent => 'hiring_talent_cant_attend',
                    HiringParty.client => 'hiring_client_cant_attend',
                    null => 'hiring_interview_was_cancelled',
                  }.tr(context: context),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.red900,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        HiringFact('hiring_cancelled_interview_time', '$day - $hours'),
        if (interview.cancelReason.isNotEmpty) ...[
          const SizedBox(height: 8),
          HiringFact('hiring_reason', interview.cancelReason),
        ],
        const SizedBox(height: 8),
        HiringFact(
          'hiring_current_state',
          'hiring_waiting_for_new_times'.tr(context: context),
        ),
        const SizedBox(height: 12),
        _NoAction('hiring_no_action_new_slots'.tr(context: context)),
      ],
    );
  }
}

class _Completed extends StatelessWidget {
  const _Completed({
    required this.item,
    required this.interview,
    required this.onReject,
    required this.onProceed,
    required this.deciding,
  });
  final HiringItem item;
  final HiringInterview interview;
  final VoidCallback onReject;
  final VoidCallback onProceed;
  final bool deciding;

  /// The backend says when a decision can be sent; the preview always can.
  bool get _canDecide =>
      !item.failed && (item.actions?.contains('submit_decision') ?? true);

  @override
  Widget build(BuildContext context) {
    final (day, hours) = hiringInterviewWhen(context, interview);
    return Column(
      children: [
        HiringInterviewBox(
          tone: HiringTone.success,
          children: [
            HiringInterviewDate(interview: interview),
            const Divider(height: 24, color: AppColors.neutral200),
            HiringFact('hiring_talent_id_label', item.talentCode),
            const SizedBox(height: 8),
            HiringFact('hiring_interview_time', '$day - $hours'),
            const SizedBox(height: 8),
            Text(
              'hiring_meeting_status'.tr(context: context),
              style: hiringLabel,
            ),
            Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  size: 16,
                  color: AppColors.green500,
                ),
                const SizedBox(width: 6),
                Text(
                  'hiring_completed'.tr(context: context),
                  style: hiringValue,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              (_canDecide ? 'hiring_completed_hint' : 'hiring_completed_only')
                  .tr(context: context),
              style: const TextStyle(fontSize: 10, height: 1.5),
            ),
          ],
        ),
        if (_canDecide) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DefaultButton.compact(
                  height: 40,
                  isOutlined: true,
                  color: AppColors.red600,
                  textColor: AppColors.red600,
                  text: 'hiring_reject_talent'.tr(context: context),
                  onPressed: deciding ? null : onReject,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DefaultButton.compact(
                  height: 40,
                  text: 'hiring_proceed_talent'.tr(context: context),
                  isLoading: deciding,
                  onPressed: deciding ? null : onProceed,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
