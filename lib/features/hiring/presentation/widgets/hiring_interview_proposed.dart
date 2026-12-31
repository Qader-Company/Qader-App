import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/hiring_item.dart';
import 'hiring_interview_scheduled.dart';
import 'hiring_widgets.dart';

/// A proposed interview time that is not confirmed yet. The backend's
/// `available_actions` say whether the client can still answer it.
class HiringProposedInterview extends StatelessWidget {
  const HiringProposedInterview({
    super.key,
    required this.item,
    required this.interview,
    required this.onAccept,
    required this.onNewTime,
    this.accepting = false,
    this.enabled = true,
  });
  final HiringItem item;
  final HiringInterview interview;
  final VoidCallback onAccept;
  final VoidCallback onNewTime;

  /// The acceptance is on its way.
  final bool accepting;

  /// `false` while any action is on its way.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final canAccept = item.canAcceptInterview;
    final canChange =
        item.actions?.contains('request_schedule_change') ?? false;
    return Column(
      children: [
        HiringInterviewBox(
          tone: HiringTone.info,
          children: [
            HiringInterviewDate(interview: interview),
            const Divider(height: 24, color: AppColors.neutral200),
            HiringFact('hiring_talent_id_label', item.talentCode),
            const SizedBox(height: 8),
            Text(
              (canAccept ? 'hiring_proposed_hint' : 'hiring_no_action_now').tr(
                context: context,
              ),
              style: const TextStyle(fontSize: 10, height: 1.5),
            ),
          ],
        ),
        if (canAccept) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              if (canChange) ...[
                Expanded(
                  child: DefaultButton.compact(
                    height: 40,
                    isOutlined: true,
                    text: 'hiring_cant_attend_confirm'.tr(context: context),
                    onPressed: enabled ? onNewTime : null,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: DefaultButton.compact(
                  height: 40,
                  text: 'hiring_accept_time'.tr(context: context),
                  isLoading: accepting,
                  onPressed: enabled ? onAccept : null,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
