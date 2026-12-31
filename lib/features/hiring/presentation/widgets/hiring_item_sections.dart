import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/hiring_item.dart';
import 'hiring_copy.dart';
import 'hiring_widgets.dart';

/// "Hiring Progress": Offer, Interview, Accepted.
class HiringProgress extends StatelessWidget {
  const HiringProgress({super.key, required this.item});
  final HiringItem item;

  @override
  Widget build(BuildContext context) {
    final current = item.step.index;
    final done = item.status == HiringItemStatus.accepted;
    return HiringCard(
      children: [
        Text(
          'offers_hiring_progress'.tr(context: context),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final step in HiringStep.values) ...[
              if (step.index > 0)
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 25),
                    child: Divider(color: AppColors.neutral200),
                  ),
                ),
              _Step(
                labelKey: 'hiring_step_${step.name}',
                state: step.index < current || done
                    ? _StepState.done
                    : step.index > current
                    ? _StepState.pending
                    : item.failed
                    ? _StepState.failed
                    : _StepState.current,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

enum _StepState { done, current, failed, pending }

class _Step extends StatelessWidget {
  const _Step({required this.labelKey, required this.state});
  final String labelKey;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      _StepState.done || _StepState.current => QaderDesign.blue,
      _StepState.failed => AppColors.red600,
      _StepState.pending => AppColors.neutral400,
    };
    return Column(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: switch (state) {
              _StepState.done => QaderDesign.blue,
              _StepState.failed => AppColors.red100,
              _ => AppColors.blueSoft,
            },
          ),
          alignment: Alignment.center,
          child: state == _StepState.done
              ? const Icon(Icons.check, size: 16, color: Colors.white)
              : Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
        ),
        const SizedBox(height: 4),
        Text(
          labelKey.tr(context: context),
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            fontWeight: state == _StepState.pending
                ? FontWeight.w400
                : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

/// "Offer Details": the salary offered and the terms; dimmed once cancelled.
class HiringOfferCard extends StatelessWidget {
  const HiringOfferCard({super.key, required this.item});
  final HiringItem item;

  @override
  Widget build(BuildContext context) {
    final offer = item.offer;
    final locale = context.locale.toString();
    return Opacity(
      opacity: item.status == HiringItemStatus.cancelled ? .6 : 1,
      child: HiringCard(
        children: [
          Text(
            'hiring_offer_details'.tr(context: context),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              text: hiringMoney(offer.salary, offer.currency),
              children: [
                TextSpan(
                  text: ' ${'hiring_month_unit'.tr(context: context)}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
            style: const TextStyle(
              fontSize: 28,
              height: 1.3,
              fontWeight: FontWeight.w600,
              color: QaderDesign.blue,
            ),
          ),
          Text(
            'hiring_offered_salary'.tr(context: context),
            style: hiringLabel,
          ),
          const Divider(height: 24, color: AppColors.neutral200),
          for (final (label, value) in [
            ('hiring_work_mode_inline', hiringCode(context, offer.workMode)),
            (
              'hiring_notice_period_inline',
              hiringNotice(context, offer.noticePeriod, offer.noticeDays),
            ),
            (
              'hiring_sent_inline',
              offer.sentAt == null
                  ? ''
                  : 'hiring_date_at_time'.tr(
                      context: context,
                      namedArgs: {
                        'date': DateFormat.yMMMd(locale).format(offer.sentAt!),
                        'time': DateFormat.jm(locale).format(offer.sentAt!),
                      },
                    ),
            ),
            ('hiring_working_days_inline', hiringWorkingDays(context, offer)),
            ('hiring_working_hours_inline', hiringWorkingHours(context, offer)),
          ])
            if (value.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: HiringInlineFact(label, value),
              ),
        ],
      ),
    );
  }
}

/// The red or orange banner of a stopped process.
class HiringStatusBanner extends StatelessWidget {
  const HiringStatusBanner({super.key, required this.item});
  final HiringItem item;

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.toString();
    return switch (item.status) {
      HiringItemStatus.cancelled => HiringNotice(
        tone: HiringTone.danger,
        icon: Icons.cancel_outlined,
        body: 'hiring_cancelled_banner'.tr(context: context),
      ),
      HiringItemStatus.talentRejected ||
      HiringItemStatus.clientRejected => HiringNotice(
        tone: HiringTone.danger,
        icon: Icons.cancel,
        title:
            (item.status == HiringItemStatus.clientRejected
                    ? 'hiring_client_rejected'
                    : 'hiring_talent_rejected')
                .tr(context: context),
        titleColor: AppColors.red600,
        body: [
          if (item.closedAt case final closedAt?)
            'hiring_closed_on'.tr(
              context: context,
              namedArgs: {'date': DateFormat.yMMMd(locale).format(closedAt)},
            ),
          if (item.rejectionReason.isNotEmpty)
            'hiring_rejection_reason'.tr(
              context: context,
              namedArgs: {'reason': item.rejectionReason},
            ),
        ].join('\n'),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

/// The note under the offer while waiting, or on hold.
class HiringWaitingNotice extends StatelessWidget {
  const HiringWaitingNotice({super.key, required this.item});
  final HiringItem item;
  @override
  Widget build(BuildContext context) => switch (item.status) {
    HiringItemStatus.awaitingResponse => HiringNotice(
      tone: HiringTone.info,
      icon: Icons.schedule,
      title: 'hiring_awaiting_title'.tr(context: context),
      body: 'hiring_awaiting_body'.tr(context: context),
    ),
    HiringItemStatus.onHold => HiringNotice(
      tone: HiringTone.warning,
      icon: Icons.pause,
      title: 'hiring_on_hold_title'.tr(context: context),
      body: 'hiring_on_hold_body'.tr(context: context),
    ),
    _ => const SizedBox.shrink(),
  };
}

/// "Cancellation Details".
class HiringCancellationCard extends StatelessWidget {
  const HiringCancellationCard({super.key, required this.cancellation});
  final HiringCancellation cancellation;
  @override
  Widget build(BuildContext context) => HiringCard(
    children: [
      Text(
        'hiring_cancellation_details'.tr(context: context),
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(child: HiringFact('hiring_cancelled_by', cancellation.by)),
          Expanded(
            child: HiringFact(
              'hiring_cancellation_date',
              DateFormat.yMMMd(
                context.locale.toString(),
              ).format(cancellation.at),
            ),
          ),
        ],
      ),
      if (cancellation.reason.isNotEmpty) ...[
        const SizedBox(height: 8),
        HiringFact('hiring_reason', cancellation.reason),
      ],
    ],
  );
}
