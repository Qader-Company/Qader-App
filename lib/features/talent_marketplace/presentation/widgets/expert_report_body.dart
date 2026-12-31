import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/default_button.dart';
import '../../domain/entities/expert_report.dart';
import '../../domain/entities/marketplace_talent.dart';
import 'expert_report_parts.dart';
import 'marketplace_profile_sections.dart';

/// The bought Expert Opinion under the talent's header. [onAddToSquad] is
/// `null` when the talent cannot be added.
class ExpertReportBody extends StatelessWidget {
  const ExpertReportBody({
    super.key,
    required this.talent,
    required this.report,
    this.onAddToSquad,
    this.busy = false,
  });
  final MarketplaceTalent talent;
  final ExpertReport report;
  final VoidCallback? onAddToSquad;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final texts = [
      ('marketplace_report_hr', report.hrReport, false),
      ('marketplace_report_technical', report.technicalReport, false),
      ('marketplace_report_psychology', report.psychologyReport, false),
      ('marketplace_report_final', report.finalFeedback, true),
      ('marketplace_report_salary', _salary(context, report.salary), false),
      ('marketplace_report_tips', _tips(report.tips), false),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 3, 16, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MarketplaceProfileHeader(
            talent: talent,
            compactFacts: true,
            facts: marketplaceCompactFacts(context, talent),
          ),
          const SizedBox(height: 24),
          if (report.criteria.isNotEmpty)
            ExpertCriteriaCard(criteria: report.criteria),
          for (final (label, text, required) in texts)
            if (text.isNotEmpty) ...[
              const SizedBox(height: 16),
              ExpertReportText(label: label, text: text, required: required),
            ],
          if (onAddToSquad case final add?) ...[
            const SizedBox(height: 16),
            DefaultButton.compact(
              height: 44,
              isLoading: busy,
              icon: const Icon(
                Icons.person_add_alt_outlined,
                size: 18,
                color: Colors.white,
              ),
              text: 'marketplace_add_to_squad'.tr(context: context),
              onPressed: add,
            ),
          ],
        ],
      ),
    );
  }

  static String _salary(BuildContext context, ExpertSalary? salary) {
    if (salary == null) return '';
    // Latin digits in a left-to-right isolate, as on the talent cards: in
    // Arabic the range would otherwise read max – min.
    final format = NumberFormat.decimalPattern('en');
    String amount(num value) => '${salary.currency}${format.format(value)}';
    final range = switch ((salary.min, salary.max)) {
      (final num min, final num max) => '${amount(min)} – ${amount(max)}',
      (final num min, null) => amount(min),
      (null, final num max) => amount(max),
      _ => '',
    };
    return range.isEmpty ? '' : '\u2066$range\u2069';
  }

  static String _tips(List<ExpertTip> tips) => [
    for (final tip in tips)
      tip.description.isEmpty
          ? '• ${tip.title}'
          : '• ${tip.title}: ${tip.description}',
  ].join('\n');
}
