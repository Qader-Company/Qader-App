import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/marketplace_talent.dart';
import 'marketplace_talent_parts.dart';

/// One talent of the list.
class MarketplaceTalentCard extends StatelessWidget {
  const MarketplaceTalentCard({
    super.key,
    required this.talent,
    required this.onView,
    required this.onAdd,
    required this.onRemove,
    this.busy = false,
  });
  final MarketplaceTalent talent;
  final VoidCallback onView;

  /// Null while another squad change is running.
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;
  final bool busy;

  static const _small = TextStyle(
    fontSize: 10,
    height: 1.5,
    color: AppColors.neutral500,
  );

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.neutral200),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            MarketplaceAvatar(url: talent.imageUrl, size: 32),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MarketplaceTitle(talent: talent),
                  Text(
                    talent.code,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: AppColors.neutral500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            if (talent.yearsOfExperience case final years?)
              _Meta(
                icon: Icons.business_center_outlined,
                text: 'marketplace_years_experience'.tr(
                  context: context,
                  namedArgs: {'count': '$years'},
                ),
              ),
            if (talent.country.isNotEmpty)
              _Meta(icon: Icons.location_on_outlined, text: talent.country),
          ],
        ),
        if (talent.workTypes.isNotEmpty || talent.workModes.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final type in talent.workTypes)
                MarketplaceChip(
                  type,
                  background: AppColors.paleBlue,
                  color: QaderDesign.primary,
                ),
              for (final mode in talent.workModes) MarketplaceChip(mode),
            ],
          ),
        ],
        if (talent.salary case final salary?) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            constraints: const BoxConstraints(minWidth: 182),
            decoration: BoxDecoration(
              color: AppColors.neutral50,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'marketplace_indicative_salary'.tr(context: context),
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: AppColors.neutral500,
                  ),
                ),
                const SizedBox(height: 2),
                MarketplaceSalary(
                  salary: salary,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    color: QaderDesign.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (talent.topSkills.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('marketplace_top_skills'.tr(context: context), style: _small),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final skill in talent.topSkills)
                MarketplaceChip(
                  skill,
                  background: AppColors.neutral50,
                  color: AppColors.neutral500,
                  radius: 4,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        const Divider(height: 1, color: AppColors.neutral200),
        const SizedBox(height: 8),
        Row(
          children: [
            if (talent.canView)
              Expanded(
                child: DefaultButton.compact(
                  height: 36,
                  isOutlined: true,
                  color: AppColors.neutral300,
                  textColor: AppColors.neutral700,
                  text: 'marketplace_view_profile'.tr(context: context),
                  onPressed: onView,
                ),
              ),
            if (talent.canView && (talent.canAdd || talent.canRemove))
              const SizedBox(width: 24),
            if (talent.canRemove)
              Expanded(
                child: DefaultButton.compact(
                  height: 36,
                  isOutlined: true,
                  color: AppColors.red600,
                  isLoading: busy,
                  text: 'marketplace_remove_from_squad'.tr(context: context),
                  onPressed: onRemove,
                ),
              )
            else if (talent.canAdd)
              Expanded(
                child: DefaultButton.compact(
                  height: 36,
                  isLoading: busy,
                  text: 'marketplace_add_to_squad'.tr(context: context),
                  onPressed: onAdd,
                ),
              ),
          ],
        ),
      ],
    ),
  );
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 12, color: AppColors.neutral500),
      const SizedBox(width: 2),
      Text(text, style: MarketplaceTalentCard._small),
    ],
  );
}
