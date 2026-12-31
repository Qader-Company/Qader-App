import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/team_summary.dart';
import 'hiring_widgets.dart';

/// "Team Summary": counts, the managed contracts' monthly cost and the
/// one-time commission, then Confirm.
class TeamSummaryCard extends StatelessWidget {
  const TeamSummaryCard({
    super.key,
    required this.summary,
    required this.currency,
    required this.currencyName,
    required this.onConfirm,
    this.sending = false,
  });
  final TeamSummary summary;

  /// Symbol of the team's currency ($).
  final String currency;

  /// The same currency in words, for the note under the amounts.
  final String currencyName;
  final VoidCallback onConfirm;

  /// Creating the request.
  final bool sending;

  @override
  Widget build(BuildContext context) {
    String t(String key) => key.tr(context: context);
    String monthly(num amount) => hiringMonthly(context, amount, currency);
    String money(num amount) => hiringMoney(amount, currency);
    return HiringCard(
      children: [
        Text(t('hiring_team_summary'), style: hiringTitle),
        const SizedBox(height: 12),
        HiringRow(t('hiring_summary_talents'), '${summary.talents}'),
        HiringRow(t('hiring_summary_managed'), '${summary.managed}'),
        HiringRow(t('hiring_summary_one_time'), '${summary.oneTime}'),
        HiringRow(t('hiring_summary_interviews'), '${summary.interviews}'),
        const Divider(height: 24, color: AppColors.neutral200),
        _Section(t('hiring_managed_contracts'), color: QaderDesign.blue),
        HiringRow(t('hiring_managed_talents'), '${summary.managed}'),
        HiringRow(
          t('hiring_combined_salaries'),
          monthly(summary.managedSalaries),
        ),
        HiringRow(t('hiring_management_fee'), monthly(summary.managementFee)),
        HiringRow(
          t('hiring_consolidated_total'),
          monthly(summary.managedTotal),
          strong: true,
          valueColor: QaderDesign.blue,
        ),
        const Divider(height: 24, color: AppColors.neutral200),
        _Section(t('hiring_one_time_commission'), color: AppColors.neutral500),
        HiringRow(t('hiring_talents_placed'), '${summary.oneTime}'),
        HiringRow(t('hiring_direct_salary'), monthly(summary.oneTimeSalaries)),
        Text(t('hiring_direct_salary_hint'), style: hiringLabel),
        HiringRow(t('hiring_hiring_fee'), money(summary.hiringFee)),
        HiringRow(
          t('hiring_one_time_due'),
          money(summary.hiringFee),
          strong: true,
        ),
        const Divider(height: 24, color: AppColors.neutral200),
        Center(
          child: Text(
            'hiring_amounts_in'.tr(
              context: context,
              namedArgs: {'currency': currencyName},
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              height: 1.5,
              color: AppColors.neutral500,
            ),
          ),
        ),
        const SizedBox(height: 16),
        DefaultButton.compact(
          height: 44,
          text: t('hiring_confirm'),
          isLoading: sending,
          onPressed: sending ? null : onConfirm,
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text, {required this.color});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 10,
        height: 1.5,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    ),
  );
}
