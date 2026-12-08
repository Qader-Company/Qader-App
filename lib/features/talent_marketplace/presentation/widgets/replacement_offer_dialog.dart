import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/default_dropdown.dart';
import '../../../../core/widgets/default_form_field.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/marketplace_talent.dart';

/// The terms of the client's previous offer, which "Use Previous Offer"
/// starts from.
typedef PreviousOffer = ({
  String currency,
  String salary,
  String workMode,
  String contractType,
  String interview,
});

/// "Replacement Offer": offers [talent] the place of a talent who left.
/// Sending waits for the API.
Future<void> showReplacementOffer(
  BuildContext context, {
  required MarketplaceTalent talent,
  required PreviousOffer previous,
}) => showDialog<void>(
  context: context,
  builder: (_) => _ReplacementDialog(talent: talent, previous: previous),
);

class _ReplacementDialog extends StatefulWidget {
  const _ReplacementDialog({required this.talent, required this.previous});
  final MarketplaceTalent talent;
  final PreviousOffer previous;
  @override
  State<_ReplacementDialog> createState() => _ReplacementDialogState();
}

class _ReplacementDialogState extends State<_ReplacementDialog> {
  static const _workModes = ['remote', 'onsite', 'hybrid'];
  static const _hybridDays = ['1', '2', '3', '4'];
  static const _contracts = ['managed', 'one_time'];
  static const _interviews = ['required', 'not_required'];
  static const _currencies = ['USD', 'EGP'];
  static const _small = TextStyle(fontSize: 12, height: 1.5);
  static const _button = TextStyle(fontSize: 12, fontWeight: FontWeight.w600);
  static const _padding = EdgeInsets.symmetric(horizontal: 12, vertical: 10);

  final _salary = TextEditingController();
  var _usePrevious = true;
  var _currency = 'USD';
  String? _workMode;
  String? _days;
  String? _contract;
  String? _interview;

  @override
  void initState() {
    super.initState();
    _fill(previous: true);
  }

  @override
  void dispose() {
    _salary.dispose();
    super.dispose();
  }

  void _fill({required bool previous}) {
    final offer = widget.previous;
    _usePrevious = previous;
    _currency = offer.currency;
    _salary.text = previous ? offer.salary : '';
    _workMode = previous ? offer.workMode : null;
    _days = null;
    _contract = previous ? offer.contractType : null;
    _interview = previous ? offer.interview : null;
  }

  Widget _dropdown(
    String label,
    String prefix,
    List<String> values,
    String? value,
    ValueChanged<String> onChanged, {
    String? hint,
  }) => DefaultDropdown<String>(
    // A new key resets the field when the tab changes its value.
    key: ValueKey((label, _usePrevious, value)),
    compact: true,
    label: label.tr(context: context),
    initialValue: value,
    items: values,
    itemLabel: (value) => prefix == 'marketplace_replacement_days'
        ? prefix.tr(context: context, namedArgs: {'count': value})
        : '${prefix}_$value'.tr(context: context),
    textStyle: _small,
    hintStyle: _small.copyWith(color: AppColors.neutral500),
    contentPadding: _padding,
    hint: (hint ?? 'hiring_select').tr(context: context),
    onChanged: (value) {
      if (value != null) setState(() => onChanged(value));
    },
  );

  @override
  Widget build(BuildContext context) {
    String t(String key) => key.tr(context: context);
    final talent = widget.talent;
    return Dialog(
      alignment: Alignment.bottomCenter,
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              t('marketplace_replacement_title'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '(${talent.code}) ${[talent.seniority, talent.jobTitle].where((s) => s.isNotEmpty).join(' ')}',
              textAlign: TextAlign.center,
              style: _small.copyWith(color: AppColors.neutral500),
            ),
            const SizedBox(height: 12),
            _Tabs(
              usePrevious: _usePrevious,
              onChanged: (previous) =>
                  setState(() => _fill(previous: previous)),
            ),
            const SizedBox(height: 16),
            DefaultFormField(
              key: ValueKey(('salary', _usePrevious)),
              compact: true,
              controller: _salary,
              label: t('marketplace_replacement_salary'),
              textStyle: const TextStyle(fontSize: 14),
              contentPadding: _padding,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                LengthLimitingTextInputFormatter(12),
              ],
              prefixIcon: PopupMenuButton<String>(
                tooltip: t('hiring_currency'),
                onSelected: (value) => setState(() => _currency = value),
                itemBuilder: (_) => [
                  for (final currency in _currencies)
                    PopupMenuItem(value: currency, child: Text(currency)),
                ],
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_currency, style: const TextStyle(fontSize: 14)),
                      const Icon(Icons.keyboard_arrow_down, size: 16),
                    ],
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
                  t('hiring_month_unit'),
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              t('marketplace_replacement_work_mode'),
              style: const TextStyle(
                fontSize: 14,
                height: 20 / 14,
                fontWeight: FontWeight.w500,
                color: AppColors.neutral700,
              ),
            ),
            RadioGroup<String>(
              groupValue: _workMode,
              onChanged: (value) => setState(() => _workMode = value),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final mode in _workModes)
                    // The label selects too.
                    InkWell(
                      onTap: () => setState(() => _workMode = mode),
                      borderRadius: BorderRadius.circular(8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Radio<String>(
                            value: mode,
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 4),
                            child: Text(
                              t('marketplace_replacement_mode_$mode'),
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (_workMode == 'hybrid') ...[
              const SizedBox(height: 8),
              _dropdown(
                'marketplace_replacement_hybrid_days',
                'marketplace_replacement_days',
                _hybridDays,
                _days,
                (value) => _days = value,
              ),
            ],
            const SizedBox(height: 12),
            _dropdown(
              'marketplace_replacement_contract',
              'marketplace_replacement_contract',
              _contracts,
              _contract,
              (value) => _contract = value,
            ),
            const SizedBox(height: 12),
            _dropdown(
              'marketplace_replacement_interview',
              'marketplace_replacement_interview',
              _interviews,
              _interview,
              (value) => _interview = value,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: DefaultButton.compact(
                    height: 40,
                    textStyle: _button,
                    isOutlined: true,
                    text: t('cancel'),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: DefaultButton.compact(
                    height: 40,
                    textStyle: _button,
                    text: t('marketplace_replacement_send'),
                    onPressed: () => showPendingFeature(
                      context,
                      'marketplace_replacement_send',
                    ),
                  ),
                ),
              ],
            ),
            if (_usePrevious) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.blueSoft,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.blueBorder),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info,
                      size: 16,
                      color: QaderDesign.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        t('marketplace_replacement_previous_note'),
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: AppColors.neutral700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "Use Previous Offer" / "Create New Offer".
class _Tabs extends StatelessWidget {
  const _Tabs({required this.usePrevious, required this.onChanged});
  final bool usePrevious;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.neutral200)),
    ),
    child: Row(
      children: [
        for (final previous in [true, false])
          Expanded(
            child: InkWell(
              onTap: () => onChanged(previous),
              child: Container(
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      width: 2,
                      color: previous == usePrevious
                          ? QaderDesign.primary
                          : Colors.transparent,
                    ),
                  ),
                ),
                child: Text(
                  (previous
                          ? 'marketplace_replacement_previous'
                          : 'marketplace_replacement_new')
                      .tr(context: context),
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    fontWeight: previous == usePrevious
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: previous == usePrevious
                        ? QaderDesign.primary
                        : AppColors.neutral700,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
