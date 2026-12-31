import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/hiring_item.dart';
import 'hiring_copy.dart';
import 'hiring_widgets.dart';

/// What the kebab menu of a hired talent offers.
enum HiringMenuAction { hold, resume, cancel, cantAttend }

/// The talent card on top of a hiring item: facts, contract and menu.
class HiringItemHeader extends StatelessWidget {
  const HiringItemHeader({
    super.key,
    required this.item,
    required this.onProfile,
    required this.onAction,
  });
  final HiringItem item;
  final VoidCallback onProfile;
  final ValueChanged<HiringMenuAction> onAction;

  /// The backend's actions when it sends them; the preview's from the status.
  List<HiringMenuAction> get _actions {
    final backend = item.actions;
    if (backend == null) return _previewActions;
    return [
      if (backend.contains('request_schedule_change'))
        HiringMenuAction.cantAttend,
      if (backend.contains('resume')) HiringMenuAction.resume,
      if (backend.contains('hold')) HiringMenuAction.hold,
      if (backend.contains('cancel')) HiringMenuAction.cancel,
    ];
  }

  List<HiringMenuAction> get _previewActions => [
    if (item.status == HiringItemStatus.interviewScheduled)
      HiringMenuAction.cantAttend,
    if (item.status == HiringItemStatus.onHold)
      HiringMenuAction.resume
    else if (item.active)
      HiringMenuAction.hold,
    if (item.active) HiringMenuAction.cancel,
  ];

  @override
  Widget build(BuildContext context) {
    final actions = _actions;
    final facts = hiringTalentFacts(context, item);
    Widget row(List<(String, String)> facts) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, value) in facts)
          if (value.isNotEmpty)
            Expanded(
              child: HiringFact(
                label,
                value,
                valueStyle: const TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
      ],
    );
    return HiringCard(
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.paleBlue,
              // The API keeps the name private, so there are no initials.
              child: item.initials.isEmpty
                  ? const Icon(
                      Icons.person_outline,
                      size: 20,
                      color: QaderDesign.primary,
                    )
                  : Text(
                      item.initials,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: QaderDesign.primary,
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HiringTitle(
                    seniority: item.seniority,
                    jobTitle: item.jobTitle,
                  ),
                  InkWell(
                    onTap: onProfile,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'hiring_talent_id'.tr(
                            context: context,
                            namedArgs: {'code': item.talentCode},
                          ),
                          style: const TextStyle(fontSize: 12, height: 1.5),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.chevron_right,
                          size: 18,
                          color: QaderDesign.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (actions.isNotEmpty) _Menu(actions: actions, onAction: onAction),
          ],
        ),
        const Divider(height: 24, color: AppColors.neutral200),
        row([
          ('hiring_experience', facts.experience),
          ('hiring_gender', facts.gender),
          ('hiring_notice_period_label', facts.notice),
        ]),
        const SizedBox(height: 12),
        row([
          ('hiring_relocate', facts.relocate),
          ('hiring_work_type', hiringCode(context, item.workType)),
          ('hiring_work_mode', hiringCode(context, item.workMode)),
        ]),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.location.isNotEmpty)
              Expanded(child: HiringFact('hiring_location', item.location)),
            if (facts.salary.isNotEmpty)
              Expanded(
                child: HiringFact(
                  'hiring_salary_range_label',
                  facts.salary,
                  valueStyle: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    color: QaderDesign.blue,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (hiringContract(context, item.contractType, item.contractCode)
                case final contract when contract.isNotEmpty)
              HiringChip(contract),
            if (item.interviewRequired)
              HiringChip(
                'hiring_interview_required'.tr(context: context),
                background: AppColors.green100,
                foreground: AppColors.green600,
              ),
          ],
        ),
      ],
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.actions, required this.onAction});
  final List<HiringMenuAction> actions;
  final ValueChanged<HiringMenuAction> onAction;

  @override
  Widget build(BuildContext context) => PopupMenuButton<HiringMenuAction>(
    tooltip: 'hiring_more'.tr(context: context),
    onSelected: onAction,
    color: Colors.white,
    icon: const CircleAvatar(
      radius: 14,
      backgroundColor: AppColors.neutral100,
      child: Icon(Icons.more_vert, size: 18, color: QaderDesign.ink),
    ),
    itemBuilder: (context) => [
      for (final action in actions)
        PopupMenuItem(
          value: action,
          child: Row(
            children: [
              Icon(
                switch (action) {
                  HiringMenuAction.hold => Icons.pause_outlined,
                  HiringMenuAction.resume => Icons.play_arrow,
                  HiringMenuAction.cancel => Icons.cancel_outlined,
                  HiringMenuAction.cantAttend => Icons.event_busy_outlined,
                },
                size: 18,
                color: _color(action),
              ),
              const SizedBox(width: 8),
              Text(
                switch (action) {
                  HiringMenuAction.hold => 'hiring_menu_hold',
                  HiringMenuAction.resume => 'hiring_menu_resume',
                  HiringMenuAction.cancel => 'hiring_menu_cancel',
                  HiringMenuAction.cantAttend => 'hiring_menu_cant_attend',
                }.tr(context: context),
                style: TextStyle(fontSize: 12, color: _color(action)),
              ),
            ],
          ),
        ),
    ],
  );

  static Color _color(HiringMenuAction action) => switch (action) {
    HiringMenuAction.resume => AppColors.green600,
    HiringMenuAction.cancel => AppColors.red600,
    _ => QaderDesign.ink,
  };
}
