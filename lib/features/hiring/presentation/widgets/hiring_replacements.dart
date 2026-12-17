import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/hiring_follow_up.dart';
import 'hiring_widgets.dart';

/// "Suggested Replacements" under a rejected talent: the backend's picks
/// (up to three). Opening one leads to its profile and the replacement
/// offer. Nothing shows when there are none.
class HiringReplacements extends StatelessWidget {
  const HiringReplacements({
    super.key,
    required this.suggestions,
    required this.onOpen,
  });
  final List<ReplacementSuggestion> suggestions;
  final ValueChanged<ReplacementSuggestion> onOpen;

  @override
  Widget build(BuildContext context) => HiringCard(
    children: [
      Text(
        'hiring_replacements_title'.tr(context: context),
        style: hiringTitle,
      ),
      const SizedBox(height: 4),
      Text('hiring_replacements_hint'.tr(context: context), style: hiringLabel),
      for (final suggestion in suggestions) ...[
        const SizedBox(height: 12),
        _Suggestion(suggestion, onTap: () => onOpen(suggestion)),
      ],
    ],
  );
}

class _Suggestion extends StatelessWidget {
  const _Suggestion(this.suggestion, {required this.onTap});
  final ReplacementSuggestion suggestion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final min = suggestion.salaryMin, max = suggestion.salaryMax;
    final days = suggestion.noticeDays;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.neutral200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              suggestion.code,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                fontWeight: FontWeight.w600,
                color: QaderDesign.primary,
              ),
            ),
            if (suggestion.jobTitle.isNotEmpty)
              Text(suggestion.jobTitle, style: hiringValue),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (min != null && max != null)
                  Expanded(
                    child: HiringFact(
                      'hiring_salary_range_label',
                      'hiring_salary_range'.tr(
                        context: context,
                        namedArgs: {
                          'min': hiringMoney(min, suggestion.currency),
                          'max': hiringMoney(max, suggestion.currency),
                        },
                      ),
                    ),
                  ),
                if (days != null)
                  Expanded(
                    child: HiringFact(
                      'hiring_notice_period_label',
                      'hiring_days_count'.tr(
                        context: context,
                        namedArgs: {'count': '$days'},
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'marketplace_view_profile'.tr(context: context),
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    color: QaderDesign.primary,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.arrow_forward,
                  size: 16,
                  color: QaderDesign.primary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
