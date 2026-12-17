import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/hiring_item.dart';
import 'hiring_widgets.dart';

/// "Monday, Jun 23, 2025" and "2:00 PM – 3:00 PM (GMT+3)".
(String, String) hiringInterviewWhen(
  BuildContext context,
  HiringInterview interview,
) {
  final locale = context.locale.toString();
  final time = DateFormat.jm(locale);
  return (
    DateFormat.yMMMMEEEEd(locale).format(interview.startsAt),
    '${time.format(interview.startsAt)} – ${time.format(interview.endsAt)}'
        '${interview.timeZone.isEmpty ? '' : '  (${interview.timeZone})'}',
  );
}

/// Tinted box of an interview state.
class HiringInterviewBox extends StatelessWidget {
  const HiringInterviewBox({
    super.key,
    required this.tone,
    required this.children,
  });
  final HiringTone tone;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => HiringCard(
    padding: const EdgeInsets.all(12),
    color: tone.background,
    border: tone.border,
    children: children,
  );
}

/// The date on top of a green box, with the length at the end.
class HiringInterviewDate extends StatelessWidget {
  const HiringInterviewDate({super.key, required this.interview});
  final HiringInterview interview;
  @override
  Widget build(BuildContext context) {
    final (day, hours) = hiringInterviewWhen(context, interview);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(day, style: hiringTitle.copyWith(fontSize: 14)),
              Text(hours, style: hiringLabel),
            ],
          ),
        ),
        HiringChip(
          'hiring_minutes'.tr(
            context: context,
            namedArgs: {'count': '${interview.minutes}'},
          ),
          background: Colors.white,
          foreground: AppColors.green600,
        ),
      ],
    );
  }
}

/// A scheduled interview: when, where and the link to join.
class HiringScheduledInterview extends StatefulWidget {
  const HiringScheduledInterview({
    super.key,
    required this.item,
    required this.interview,
    required this.onJoin,
  });
  final HiringItem item;
  final HiringInterview interview;
  final VoidCallback onJoin;
  @override
  State<HiringScheduledInterview> createState() =>
      _HiringScheduledInterviewState();
}

/// The link opens 10 minutes before the start until the end; a timer
/// rebuilds at each of those moments instead of polling.
class _HiringScheduledInterviewState extends State<HiringScheduledInterview> {
  static const _early = Duration(minutes: 10);
  Timer? _timer;

  bool get _open {
    final now = DateTime.now();
    return now.isAfter(widget.interview.startsAt.subtract(_early)) &&
        now.isBefore(widget.interview.endsAt);
  }

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    final now = DateTime.now();
    final opens = widget.interview.startsAt.subtract(_early);
    final next = now.isBefore(opens)
        ? opens
        : now.isBefore(widget.interview.endsAt)
        ? widget.interview.endsAt
        : null;
    if (next == null) return;
    _timer = Timer(next.difference(now), () {
      if (!mounted) return;
      setState(() {});
      _schedule();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final interview = widget.interview;
    final item = widget.item;
    return HiringInterviewBox(
      tone: HiringTone.success,
      children: [
        HiringInterviewDate(interview: interview),
        const Divider(height: 24, color: AppColors.neutral200),
        Text('hiring_meeting_type'.tr(context: context), style: hiringLabel),
        Row(
          children: [
            const Icon(Icons.videocam_outlined, size: 18),
            const SizedBox(width: 6),
            Text(interview.meetingType, style: hiringValue),
          ],
        ),
        const SizedBox(height: 8),
        HiringFact(
          'hiring_talent',
          '${item.seniority} ${item.jobTitle} (${item.talentCode})'.trim(),
          valueStyle: hiringValue.copyWith(color: QaderDesign.primary),
        ),
        const SizedBox(height: 8),
        Text('hiring_meeting_link'.tr(context: context), style: hiringLabel),
        Row(
          children: [
            Flexible(
              child: Text(
                interview.meetingLink,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10),
              ),
            ),
            IconButton(
              tooltip: 'hiring_copy_link'.tr(context: context),
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.copy_outlined, size: 16),
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(text: interview.meetingLink),
                );
                if (context.mounted) {
                  showAppToast(
                    context,
                    'hiring_link_copied'.tr(context: context),
                    type: ToastType.success,
                  );
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        DefaultButton.compact(
          height: 40,
          text: 'hiring_join_interview'.tr(context: context),
          onPressed: _open ? widget.onJoin : null,
        ),
        const SizedBox(height: 8),
        Text(
          'hiring_link_active_hint'.tr(context: context),
          textAlign: TextAlign.center,
          style: hiringLabel,
        ),
      ],
    );
  }
}
