import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/expert_report.dart';
import 'marketplace_card.dart';

/// "Evaluation Criteria": every criterion with its 1–5 score.
class ExpertCriteriaCard extends StatelessWidget {
  const ExpertCriteriaCard({super.key, required this.criteria});
  final List<ExpertCriterion> criteria;

  static const _legend = ['poor', 'avg', 'good', 'vg', 'excel'];

  @override
  Widget build(BuildContext context) => MarketplaceCard(
    title: 'marketplace_report_criteria',
    children: [
      Text(
        'marketplace_report_scale'.tr(context: context),
        style: const TextStyle(
          fontSize: 12,
          height: 1.5,
          color: AppColors.neutral500,
        ),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final key in _legend)
            _Pill('marketplace_report_$key'.tr(context: context)),
        ],
      ),
      for (final criterion in criteria) ...[
        const SizedBox(height: 12),
        _Criterion(criterion),
      ],
    ],
  );
}

class _Pill extends StatelessWidget {
  const _Pill(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.blueSoft,
      borderRadius: BorderRadius.circular(100),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 10,
        height: 1.5,
        color: QaderDesign.primary,
      ),
    ),
  );
}

class _Criterion extends StatelessWidget {
  const _Criterion(this.criterion);
  final ExpertCriterion criterion;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: AppColors.neutral100,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          criterion.name,
          style: const TextStyle(
            fontSize: 12,
            height: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (criterion.weight case final weight?) ...[
          const SizedBox(height: 8),
          _Pill('$weight%'),
        ],
        const SizedBox(height: 8),
        Semantics(
          label: 'marketplace_report_score'.tr(
            context: context,
            namedArgs: {'score': '${criterion.score}'},
          ),
          child: ExcludeSemantics(
            child: Row(
              children: [
                for (var score = 1; score <= 5; score++) ...[
                  if (score > 1) const SizedBox(width: 8),
                  _Score(score, selected: score == criterion.score),
                ],
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _Score extends StatelessWidget {
  const _Score(this.score, {required this.selected});
  final int score;
  final bool selected;
  @override
  Widget build(BuildContext context) => Container(
    width: 26,
    height: 26,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: selected ? AppColors.yellow50 : Colors.white,
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(
      '$score',
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: selected ? AppColors.yellow600 : QaderDesign.ink,
      ),
    ),
  );
}

/// A written part of the report ("HR Report"…), read only.
class ExpertReportText extends StatelessWidget {
  const ExpertReportText({
    super.key,
    required this.label,
    required this.text,
    this.required = false,
  });
  final String label;
  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '${label.tr(context: context)}${required ? ' *' : ''}',
        style: const TextStyle(
          fontSize: 12,
          height: 1.5,
          color: AppColors.neutral700,
        ),
      ),
      const SizedBox(height: 6),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.blueLight),
        ),
        // Written in the reviewer's language, whatever the app's is.
        child: MarketplaceWritten(
          text,
          style: const TextStyle(fontSize: 12, height: 1.5),
        ),
      ),
    ],
  );
}
