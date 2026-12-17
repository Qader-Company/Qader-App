import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/marketplace_talent.dart';
import 'marketplace_card.dart';
import 'marketplace_talent_parts.dart';
import 'project_dialog.dart';

const _label = TextStyle(
  fontSize: 12,
  height: 1.5,
  fontWeight: FontWeight.w500,
  color: AppColors.neutral600,
);

/// The short facts of the Expert Opinion pages' header.
List<(String, Widget)> marketplaceCompactFacts(
  BuildContext context,
  MarketplaceTalent talent,
) {
  const value = TextStyle(
    fontSize: 12,
    height: 1.5,
    fontWeight: FontWeight.w600,
  );
  return [
    if (talent.yearsOfExperience case final years?)
      (
        'marketplace_fact_experience',
        Text(
          'marketplace_years'.tr(
            context: context,
            namedArgs: {'count': '$years'},
          ),
          style: value,
        ),
      ),
    if (talent.workTypes.isNotEmpty)
      (
        'marketplace_fact_work_type',
        Text(talent.workTypes.join(', '), style: value),
      ),
    if (talent.workModes.isNotEmpty)
      (
        'marketplace_fact_work_mode',
        Text(talent.workModes.join(', '), style: value),
      ),
    if (talent.location.isNotEmpty)
      ('marketplace_fact_location', Text(talent.location, style: value)),
  ];
}

/// Picture, title, code and [facts] (label key, value, emphasized).
class MarketplaceProfileHeader extends StatelessWidget {
  const MarketplaceProfileHeader({
    super.key,
    required this.talent,
    required this.facts,
    this.compactFacts = false,
  });
  final MarketplaceTalent talent;
  final List<(String, Widget)> facts;
  final bool compactFacts;

  @override
  Widget build(BuildContext context) => MarketplaceCard(
    children: [
      Row(
        children: [
          MarketplaceAvatar(url: talent.imageUrl, size: 64),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MarketplaceTitle(talent: talent, size: 16),
                Text(
                  talent.code,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppColors.neutral500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      if (facts.isNotEmpty) ...[
        const SizedBox(height: 16),
        const Divider(height: 1, color: AppColors.neutral200),
        const SizedBox(height: 12),
        Wrap(
          spacing: compactFacts ? 16 : 32,
          runSpacing: 16,
          children: [
            for (final (key, value) in facts)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    key.tr(context: context),
                    style: TextStyle(
                      fontSize: compactFacts ? 10 : 12,
                      height: 1.5,
                      color: AppColors.neutral500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  value,
                ],
              ),
          ],
        ),
      ],
    ],
  );
}

class MarketplaceSummarySection extends StatelessWidget {
  const MarketplaceSummarySection({super.key, required this.profile});
  final MarketplaceProfile profile;

  static bool hasContent(MarketplaceProfile profile) =>
      profile.summary.isNotEmpty ||
      profile.talent.professionalField.isNotEmpty ||
      profile.industries.isNotEmpty;

  @override
  Widget build(BuildContext context) => MarketplaceCard(
    title: 'marketplace_summary',
    children: [
      if (profile.summary.isNotEmpty) MarketplaceWritten(profile.summary),
      if (profile.talent.professionalField.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text('marketplace_specialization'.tr(context: context), style: _label),
        const SizedBox(height: 4),
        Text(
          profile.talent.professionalField,
          style: const TextStyle(
            fontSize: 14,
            height: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
      if (profile.industries.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text('marketplace_industries'.tr(context: context), style: _label),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final industry in profile.industries)
              MarketplaceChip(
                industry,
                radius: 8,
                fontSize: 13,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
              ),
          ],
        ),
      ],
    ],
  );
}

class MarketplaceSkillsSection extends StatelessWidget {
  const MarketplaceSkillsSection({super.key, required this.profile});
  final MarketplaceProfile profile;

  Widget _pills(List<String> names, {required bool blue}) => Wrap(
    spacing: 4,
    runSpacing: 8,
    children: [
      for (final name in names)
        MarketplaceChip(
          name,
          background: blue ? AppColors.paleBlue : Colors.white,
          color: blue ? QaderDesign.blue : AppColors.neutral700,
          border: AppColors.neutral300,
          radius: 18,
          fontSize: 13,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        ),
    ],
  );

  Widget _heading(BuildContext context, String key) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      key.tr(context: context),
      style: const TextStyle(
        fontSize: 14,
        height: 1.5,
        fontWeight: FontWeight.w500,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => MarketplaceCard(
    title: 'marketplace_skills_tools',
    children: [
      if (profile.skills.isNotEmpty) ...[
        _heading(context, 'marketplace_skills'),
        _pills(profile.skills, blue: false),
      ],
      if (profile.skills.isNotEmpty && profile.tools.isNotEmpty)
        const SizedBox(height: 16),
      if (profile.tools.isNotEmpty) ...[
        _heading(context, 'marketplace_tools'),
        _pills(profile.tools, blue: true),
      ],
    ],
  );
}

/// Each project shows its first lines; a tap opens it in full.
class MarketplaceProjectsSection extends StatelessWidget {
  const MarketplaceProjectsSection({super.key, required this.projects});
  final List<TalentProject> projects;

  @override
  Widget build(BuildContext context) => MarketplaceCard(
    title: 'marketplace_projects',
    children: [
      for (final (i, project) in projects.indexed) ...[
        if (i > 0) const SizedBox(height: 24),
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => showProjectDetails(context, project),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                project.name,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (project.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  project.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: marketplaceBody.copyWith(color: AppColors.neutral500),
                ),
              ],
            ],
          ),
        ),
        if (project.url.isNotEmpty) ...[
          const SizedBox(height: 4),
          SelectableText(
            project.url,
            textDirection: TextDirection.ltr,
            style: marketplaceBody.copyWith(color: QaderDesign.blue),
          ),
        ],
      ],
    ],
  );
}

class MarketplaceLanguagesSection extends StatelessWidget {
  const MarketplaceLanguagesSection({super.key, required this.languages});
  final List<TalentLanguage> languages;

  @override
  Widget build(BuildContext context) => MarketplaceCard(
    title: 'marketplace_additional',
    children: [
      Text(
        'marketplace_languages'.tr(context: context),
        style: const TextStyle(
          fontSize: 12,
          height: 1.5,
          fontWeight: FontWeight.w500,
        ),
      ),
      const SizedBox(height: 12),
      for (final language in languages)
        Text(
          language.level.isEmpty
              ? language.name
              : '${language.name} — ${language.level}',
          style: const TextStyle(
            fontSize: 14,
            height: 1.5,
            color: AppColors.neutral700,
          ),
        ),
    ],
  );
}
