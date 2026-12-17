import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/router/route_args.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/default_dropdown.dart';
import '../../../../core/widgets/default_form_field.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/marketplace_talent.dart';
import '../../domain/entities/replacement_offer.dart';

/// "Replacement Offer": offers [talent] the place of [target], a rejected
/// talent. [send] answers whether the offer went through; the dialog then
/// pops `true`.
///
/// It edits only what the API takes (contract, interview, salary): the
/// backend fills the work terms from the contract and pays in the talent's
/// salary currency, so Figma's work mode, hybrid days and currency picker
/// are left out.
Future<bool> showReplacementOffer(
  BuildContext context, {
  required MarketplaceTalent talent,
  required ReplacementTarget target,
  required Future<bool> Function(ReplacementOffer offer) send,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) =>
          _ReplacementDialog(talent: talent, target: target, send: send),
    ) ??
    false;

class _ReplacementDialog extends StatefulWidget {
  const _ReplacementDialog({
    required this.talent,
    required this.target,
    required this.send,
  });
  final MarketplaceTalent talent;
  final ReplacementTarget target;
  final Future<bool> Function(ReplacementOffer offer) send;
  @override
  State<_ReplacementDialog> createState() => _ReplacementDialogState();
}

class _ReplacementDialogState extends State<_ReplacementDialog> {
  static const _contracts = ['managed', 'one_time'];
  static const _interviews = ['required', 'not_required'];
  static const _small = TextStyle(fontSize: 12, height: 1.5);
  static const _button = TextStyle(fontSize: 12, fontWeight: FontWeight.w600);
  static const _padding = EdgeInsets.symmetric(horizontal: 12, vertical: 10);

  final _salary = TextEditingController();
  var _usePrevious = true;
  var _sending = false;
  var _invalid = false;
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
    final target = widget.target;
    _usePrevious = previous;
    _invalid = false;
    _salary.text = previous
        ? NumberFormat.decimalPattern('en').format(target.salary)
        : '';
    _contract = previous ? target.contractType : null;
    _interview = previous
        ? (target.interviewRequired ? 'required' : 'not_required')
        : null;
  }

  /// The offer to send, or `null` while the new terms are incomplete.
  ReplacementOffer? get _offer {
    final talentId = widget.talent.id;
    if (_usePrevious) return ReplacementOffer.previous(talentId);
    final salary = num.tryParse(_salary.text.replaceAll(',', ''));
    final contract = _contract, interview = _interview;
    if (salary == null ||
        salary <= 0 ||
        contract == null ||
        interview == null) {
      return null;
    }
    return ReplacementOffer.terms(
      talentId,
      contractType: contract,
      interviewRequired: interview == 'required',
      salary: salary,
    );
  }

  Future<void> _send() async {
    final offer = _offer;
    if (offer == null) return setState(() => _invalid = true);
    setState(() => _sending = true);
    final sent = await widget.send(offer);
    if (!mounted) return;
    if (sent) return Navigator.pop(context, true);
    setState(() => _sending = false);
  }

  Widget _dropdown(
    String prefix,
    List<String> values,
    String? value,
    ValueChanged<String> onChanged,
  ) => DefaultDropdown<String>(
    // A new key resets the field when the tab changes its value.
    key: ValueKey((prefix, _usePrevious, value)),
    compact: true,
    label: prefix.tr(context: context),
    initialValue: value,
    items: values,
    itemLabel: (value) => '${prefix}_$value'.tr(context: context),
    textStyle: _small,
    hintStyle: _small.copyWith(color: AppColors.neutral500),
    contentPadding: _padding,
    hint: 'hiring_select'.tr(context: context),
    // The previous offer is sent as it was.
    onChanged: _usePrevious
        ? null
        : (value) {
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
              readOnly: _usePrevious,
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
              prefixIcon: Padding(
                padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.target.currency,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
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
            _dropdown(
              'marketplace_replacement_contract',
              _contracts,
              _contract,
              (value) => _contract = value,
            ),
            const SizedBox(height: 12),
            _dropdown(
              'marketplace_replacement_interview',
              _interviews,
              _interview,
              (value) => _interview = value,
            ),
            if (_invalid) ...[
              const SizedBox(height: 8),
              Text(
                t('marketplace_replacement_incomplete'),
                style: _small.copyWith(color: AppColors.red600),
              ),
            ],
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
                    isLoading: _sending,
                    text: t('marketplace_replacement_send'),
                    onPressed: _send,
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
