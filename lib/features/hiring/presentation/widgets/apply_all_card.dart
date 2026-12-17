import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import 'hiring_widgets.dart';

/// "Apply to All Talents": one interview choice for the checked talents.
class ApplyAllCard extends StatelessWidget {
  const ApplyAllCard({
    super.key,
    required this.allChecked,
    required this.checkedCount,
    required this.interview,
    required this.onToggleAll,
    required this.onInterview,
  });
  final bool allChecked;
  final int checkedCount;

  /// The checked talents' choice; null when none is checked or they differ.
  final bool? interview;
  final VoidCallback onToggleAll;
  final ValueChanged<bool> onInterview;

  @override
  Widget build(BuildContext context) => HiringCard(
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: allChecked,
            onChanged: (_) => onToggleAll(),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    text: '${'hiring_apply_all'.tr(context: context)} ',
                    children: [
                      TextSpan(
                        text: 'hiring_selected_count'.tr(
                          context: context,
                          namedArgs: {'count': '$checkedCount'},
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: QaderDesign.primary,
                        ),
                      ),
                    ],
                  ),
                  style: const TextStyle(fontSize: 14, height: 1.5),
                ),
                Text(
                  'hiring_apply_all_hint'.tr(context: context),
                  style: const TextStyle(
                    fontSize: 10,
                    height: 1.5,
                    color: AppColors.neutral600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: _Choice(
              labelKey: 'hiring_interview',
              selected: interview == true,
              onTap: checkedCount == 0 ? null : () => onInterview(true),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _Choice(
              labelKey: 'hiring_no_interview',
              selected: interview == false,
              onTap: checkedCount == 0 ? null : () => onInterview(false),
            ),
          ),
        ],
      ),
    ],
  );
}

/// A pill with a radio: filled blue when selected.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.labelKey,
    required this.selected,
    required this.onTap,
  });
  final String labelKey;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? Colors.white : QaderDesign.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? QaderDesign.primary : Colors.white,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? QaderDesign.primary : AppColors.neutral300,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 40,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 18,
                  color: selected ? Colors.white : AppColors.neutral400,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    labelKey.tr(context: context),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: foreground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
