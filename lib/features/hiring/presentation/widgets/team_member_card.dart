import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/widgets/default_dropdown.dart';
import '../../../../core/widgets/default_form_field.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../../talent_marketplace/presentation/widgets/marketplace_talent_parts.dart';
import '../../domain/entities/hiring_team.dart';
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
    required this.onCurrency,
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
  final ValueChanged<String> onCurrency;
  final VoidCallback onRemove;

  @override
  State<TeamMemberCard> createState() => _TeamMemberCardState();
}

class _TeamMemberCardState extends State<TeamMemberCard> {
  late final _hours = TextEditingController(text: widget.terms.hours);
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
    _hours.dispose();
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

  Widget _dropdown(
    String labelKey,
    List<HiringOption> options,
    String? value,
    ValueChanged<String> onChanged,
  ) {
    HiringOption? selected;
    for (final option in options) {
      if (option.value == value) selected = option;
    }
    return DefaultDropdown<HiringOption>(
      key: ValueKey((labelKey, selected?.value)),
      compact: true,
      label: labelKey.isEmpty ? null : labelKey.tr(context: context),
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
            if (candidate.noticePeriod.isNotEmpty)
              HiringInlineFact('hiring_notice_period', candidate.noticePeriod),
          ],
        ),
        const SizedBox(height: 12),
        _dropdown(
          'hiring_contract_type',
          team.contractTypes,
          terms.contractType,
          (value) => change(terms.copyWith(contractType: value)),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _dropdown(
                'hiring_work_mode',
                team.workModes,
                terms.workMode,
                (value) => change(terms.copyWith(workMode: value)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _dropdown(
                'hiring_work_type',
                team.workTypes,
                terms.workType,
                (value) => change(terms.copyWith(workType: value)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'hiring_work_days'.tr(context: context),
          style: const TextStyle(
            fontSize: 14,
            height: 20 / 14,
            fontWeight: FontWeight.w500,
            color: AppColors.neutral700,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _dropdown(
                '',
                team.weekdays,
                terms.firstDay,
                (value) => change(terms.copyWith(firstDay: value)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _dropdown(
                '',
                team.weekdays,
                terms.lastDay,
                (value) => change(terms.copyWith(lastDay: value)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DefaultFormField(
          compact: true,
          controller: _hours,
          label: 'hiring_work_hours'.tr(context: context),
          hint: 'hiring_work_hours_hint'.tr(context: context),
          textStyle: _small,
          hintStyle: _small.copyWith(color: AppColors.neutral500),
          contentPadding: _padding,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(2),
          ],
          suffix: Text(
            'hiring_hours_unit'.tr(context: context),
            style: _small.copyWith(color: AppColors.neutral500),
          ),
          onChanged: (value) => change(terms.copyWith(hours: value.trim())),
          validator: (value) => (value ?? '').trim().isEmpty
              ? 'field_required'.tr(context: context)
              : null,
        ),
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
          prefixIcon: _CurrencyPicker(
            currencies: team.currencies,
            value: widget.currency,
            onChanged: widget.onCurrency,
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

/// "USD ⌄" at the start of the offer field.
class _CurrencyPicker extends StatelessWidget {
  const _CurrencyPicker({
    required this.currencies,
    required this.value,
    required this.onChanged,
  });
  final List<HiringOption> currencies;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    String label = '';
    for (final currency in currencies) {
      if (currency.value == value) label = currency.label;
    }
    return PopupMenuButton<String>(
      tooltip: 'hiring_currency'.tr(context: context),
      onSelected: onChanged,
      itemBuilder: (_) => [
        for (final currency in currencies)
          PopupMenuItem(value: currency.value, child: Text(currency.label)),
      ],
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: const TextStyle(fontSize: 14)),
            const Icon(Icons.keyboard_arrow_down, size: 16),
          ],
        ),
      ),
    );
  }
}
