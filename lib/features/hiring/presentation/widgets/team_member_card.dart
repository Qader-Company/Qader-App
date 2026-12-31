import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/widgets/default_dropdown.dart';
import '../../../../core/widgets/default_form_field.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../../talent_marketplace/presentation/widgets/marketplace_talent_parts.dart';
import '../../domain/entities/hiring_team.dart';
import 'hiring_copy.dart';
import 'hiring_widgets.dart';

/// One talent of the squad and the offer the client makes them.
class TeamMemberCard extends StatefulWidget {
  const TeamMemberCard({
    super.key,
    required this.team,
    required this.candidate,
    required this.terms,
    required this.currency,
    required this.checked,
    required this.onChecked,
    required this.onChanged,
    required this.onRemove,
  });
  final HiringTeam team;
  final HiringCandidate candidate;
  final HiringTerms terms;

  /// Symbol of the team's currency.
  final String currency;
  final bool checked;
  final VoidCallback onChecked;
  final ValueChanged<HiringTerms> onChanged;

  /// `null` while a change is being sent.
  final VoidCallback? onRemove;

  @override
  State<TeamMemberCard> createState() => _TeamMemberCardState();
}

class _TeamMemberCardState extends State<TeamMemberCard> {
  late final _offer = TextEditingController(
    text: switch (widget.terms.monthlyOffer) {
      final num offer => NumberFormat('#,##0.##', 'en').format(offer),
      null => '',
    },
  );

  static const _small = TextStyle(fontSize: 12, height: 1.5);
  static const _padding = EdgeInsets.symmetric(horizontal: 12, vertical: 10);

  @override
  void dispose() {
    _offer.dispose();
    super.dispose();
  }

  num? _amount(String text) => num.tryParse(text.replaceAll(',', '').trim());

  String? _offerError(String? text) {
    final amount = _amount(text ?? '');
    if (amount == null || amount <= 0) {
      return 'field_required'.tr(context: context);
    }
    final minimum = widget.candidate.salaryMinimum;
    if (minimum != null && amount < minimum) {
      return 'hiring_offer_below_minimum'.tr(
        context: context,
        namedArgs: {'amount': hiringMoney(minimum, widget.currency)},
      );
    }
    return null;
  }

  Widget _contractType(
    List<ContractTypeOption> options,
    String? value,
    ValueChanged<String> onChanged,
  ) {
    ContractTypeOption? selected;
    for (final option in options) {
      if (option.value == value) selected = option;
    }
    const labelKey = 'hiring_contract_type';
    return DefaultDropdown<ContractTypeOption>(
      key: ValueKey((labelKey, selected?.value)),
      compact: true,
      label: labelKey.tr(context: context),
      initialValue: selected,
      items: options,
      itemLabel: (option) => option.label,
      textStyle: _small,
      hintStyle: _small.copyWith(color: AppColors.neutral500),
      contentPadding: _padding,
      hint: 'hiring_select'.tr(context: context),
      onChanged: (option) {
        if (option != null) onChanged(option.value);
      },
      validator: (option) =>
          option == null ? 'field_required'.tr(context: context) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final candidate = widget.candidate;
    final terms = widget.terms;
    final team = widget.team;
    void change(HiringTerms terms) => widget.onChanged(terms);
    return HiringCard(
      children: [
        Row(
          children: [
            Checkbox(
              value: widget.checked,
              onChanged: (_) => widget.onChecked(),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            const SizedBox(width: 4),
            MarketplaceAvatar(url: candidate.imageUrl, size: 32),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HiringTitle(
                    seniority: candidate.seniority,
                    jobTitle: candidate.jobTitle,
                    size: 12,
                  ),
                  Text(
                    'hiring_talent_id'.tr(
                      context: context,
                      namedArgs: {'code': candidate.code},
                    ),
                    style: hiringLabel,
                  ),
                ],
              ),
            ),
            if (candidate.yearsOfExperience case final years?)
              HiringChip(
                'hiring_years_exp'.tr(
                  context: context,
                  namedArgs: {'count': '$years'},
                ),
              ),
            IconButton(
              tooltip: 'hiring_remove_talent'.tr(context: context),
              onPressed: widget.onRemove,
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.delete_outline,
                size: 20,
                color: AppColors.red600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            if (candidate.salaryMinimum != null)
              Expanded(
                child: HiringInlineFact(
                  'hiring_salary',
                  'hiring_salary_range'.tr(
                    context: context,
                    namedArgs: {
                      'min': hiringMoney(
                        candidate.salaryMinimum!,
                        widget.currency,
                      ),
                      'max': hiringMoney(
                        candidate.salaryMaximum ?? candidate.salaryMinimum!,
                        widget.currency,
                      ),
                    },
                  ),
                ),
              ),
            if (hiringNotice(
                  context,
                  candidate.noticePeriod,
                  candidate.noticeDays,
                )
                case final notice when notice.isNotEmpty)
              HiringInlineFact('hiring_notice_period', notice),
          ],
        ),
        const SizedBox(height: 12),
        _contractType(
          team.contractTypes,
          terms.contractType,
          (value) => change(terms.copyWith(contractType: value)),
        ),
        if (team.contractType(terms.contractType)?.defaults case final terms?)
          _ContractTerms(terms),
        const SizedBox(height: 12),
        DefaultFormField(
          compact: true,
          controller: _offer,
          label: 'hiring_monthly_offer'.tr(context: context),
          textStyle: _small,
          contentPadding: _padding,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            LengthLimitingTextInputFormatter(12),
          ],
          prefixIcon: Padding(
            padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
            child: Align(
              widthFactor: 1,
              child: Text(
                widget.currency,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
          suffixIcon: Container(
            width: 52,
            height: 44,
            margin: const EdgeInsetsDirectional.only(end: 1),
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.neutral100,
              borderRadius: BorderRadiusDirectional.horizontal(
                end: Radius.circular(8),
              ),
            ),
            child: Text(
              'hiring_month_unit'.tr(context: context),
              style: const TextStyle(fontSize: 14),
            ),
          ),
          onChanged: (value) =>
              change(terms.copyWith(monthlyOffer: () => _amount(value))),
          validator: _offerError,
        ),
        const SizedBox(height: 6),
        Text(
          'hiring_offer_hint'.tr(context: context),
          style: const TextStyle(
            fontSize: 10,
            height: 1.5,
            color: AppColors.neutral600,
          ),
        ),
      ],
    );
  }
}

/// What the chosen contract sets for the talent: the client sees it but
/// does not choose it.
class _ContractTerms extends StatelessWidget {
  const _ContractTerms(this.terms);
  final ContractDefaults terms;

  @override
  Widget build(BuildContext context) {
    final facts = [
      if (terms.workMode.isNotEmpty)
        ('hiring_work_mode', hiringCode(context, terms.workMode)),
      if (terms.workType.isNotEmpty)
        ('hiring_work_type', hiringCode(context, terms.workType)),
      ('hiring_work_days', hiringDays(context, terms.startDay, terms.endDay)),
      (
        'hiring_work_hours',
        hiringHours(context, terms.startTime, terms.endTime),
      ),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        children: [
          for (final (label, value) in facts)
            if (value.isNotEmpty) HiringInlineFact(label, value),
        ],
      ),
    );
  }
}
