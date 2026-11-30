import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/marketplace_talent.dart';
import 'marketplace_card.dart';
import 'marketplace_talent_parts.dart';

class MarketplaceExperienceSection extends StatelessWidget {
  const MarketplaceExperienceSection({super.key, required this.experiences});
  final List<TalentExperience> experiences;

  @override
  Widget build(BuildContext context) => MarketplaceCard(
    title: 'marketplace_experience',
    children: [
      for (final (i, experience) in experiences.indexed) ...[
        if (i > 0) const SizedBox(height: 24),
        _Experience(experience),
      ],
    ],
  );
}

class _Experience extends StatelessWidget {
  const _Experience(this.experience);
  final TalentExperience experience;

  /// "Jan 2021 – Present · 4 yrs 2 mos".
  String? _dates(BuildContext context) {
    final start = experience.startedAt;
    if (start == null) return null;
    final format = DateFormat.yMMM(context.locale.toString());
    final end = experience.current ? DateTime.now() : experience.endedAt;
    final until = experience.current
        ? 'marketplace_present'.tr(context: context)
        : end == null
        ? null
        : format.format(end);
    if (until == null || end == null) return format.format(start);
    // Both months count, as in "Jun 2016 – Feb 2018 · 1 yr 9 mos".
    final months = (end.year - start.year) * 12 + end.month - start.month + 1;
    final length = [
      if (months >= 12)
        (months < 24 ? 'marketplace_length_year' : 'marketplace_length_years')
            .tr(context: context, namedArgs: {'count': '${months ~/ 12}'}),
      if (months % 12 > 0)
        (months % 12 == 1
                ? 'marketplace_length_month'
                : 'marketplace_length_months')
            .tr(context: context, namedArgs: {'count': '${months % 12}'}),
    ].join(' ');
    return '${format.format(start)} – $until'
        '${months > 0 ? ' · $length' : ''}';
  }

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: CircleAvatar(
          radius: 6,
          backgroundColor: experience.current
              ? QaderDesign.blue
              : AppColors.neutral300,
        ),
      ),
      const SizedBox(width: 20),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    experience.jobTitle,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (experience.current)
                  MarketplaceChip(
                    'marketplace_current'.tr(context: context),
                    background: AppColors.green100,
                    color: AppColors.green700,
                    radius: 4,
                    fontSize: 11,
                  ),
              ],
            ),
            Text(
              experience.company,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                fontWeight: FontWeight.w500,
                color: AppColors.neutral700,
              ),
            ),
            if (_dates(context) case final dates?)
              Text(
                dates,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: AppColors.neutral500,
                ),
              ),
            if (experience.responsibilities.isNotEmpty) ...[
              const SizedBox(height: 12),
              MarketplaceWritten(experience.responsibilities),
            ],
          ],
        ),
      ),
    ],
  );
}
