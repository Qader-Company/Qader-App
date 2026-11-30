import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/widgets/client_page.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/default_dropdown.dart';
import '../../../../core/widgets/default_form_field.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/marketplace_query.dart';

/// Lets the client filter and sort; answers the new query, or null when
/// closed. Figma has no frame for it: it follows the client form styles.
Future<MarketplaceQuery?> showMarketplaceFilters(
  BuildContext context, {
  required MarketplaceFilters filters,
  required MarketplaceQuery query,
}) => showModalBottomSheet<MarketplaceQuery>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.white,
  builder: (_) => FractionallySizedBox(
    heightFactor: 0.9,
    child: _FiltersSheet(filters: filters, query: query),
  ),
);

class _FiltersSheet extends StatefulWidget {
  const _FiltersSheet({required this.filters, required this.query});
  final MarketplaceFilters filters;
  final MarketplaceQuery query;
  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  static const _numberKeys = [
    'years_of_experience_min',
    'salary_min',
    'salary_max',
    'notice_period_days_max',
  ];
  late MarketplaceQuery _query = widget.query;
  late final _numbers = {
    for (final key in _numberKeys)
      key: TextEditingController(text: widget.query.single[key]),
  };

  /// The first reason the filters cannot be applied (translation key).
  String? _error;

  @override
  void dispose() {
    for (final controller in _numbers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _set(String key, String? value) => setState(() {
    _error = null;
    _query = _query.withValue(key, value);
    // A city belongs to the country it was picked for.
    if (key == 'country_id') _query = _query.withValue('city_id', null);
  });

  void _toggle(String key, String value) => setState(() {
    _error = null;
    _query = _query.toggled(key, value);
  });

  void _apply() {
    var query = _query;
    for (final MapEntry(:key, :value) in _numbers.entries) {
      query = query.withValue(key, value.text);
    }
    final low = int.tryParse(query.single['salary_min'] ?? '');
    final high = int.tryParse(query.single['salary_max'] ?? '');
    final error = query.needsCurrency
        ? 'marketplace_needs_currency'
        : query.needsLanguagePair
        ? 'marketplace_needs_language_level'
        : low != null && high != null && low > high
        ? 'marketplace_salary_order'
        : null;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pop(context, query);
  }

  void _clear() => setState(() {
    _error = null;
    _query = MarketplaceQuery(search: _query.search);
    for (final controller in _numbers.values) {
      controller.clear();
    }
  });

  @override
  Widget build(BuildContext context) {
    final filters = widget.filters;
    final country = _query.single['country_id'];
    return DefaultTextStyle.merge(
      style: const TextStyle(letterSpacing: 0),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'marketplace_filters'.tr(context: context),
                      style: const TextStyle(
                        fontSize: 18,
                        height: 28 / 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'cancel'.tr(context: context),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _select('sort', filters['sort_options']),
                    _select('job_title_id', filters['job_titles']),
                    _chips('seniority_level', filters['seniority_levels']),
                    _number('years_of_experience_min', max: 3),
                    _chips('work_types', filters['work_types']),
                    _chips('work_modes', filters['work_modes']),
                    _select('currency_id', filters['currencies']),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _number('salary_min')),
                        const SizedBox(width: 12),
                        Expanded(child: _number('salary_max')),
                      ],
                    ),
                    _chips('skill_ids', filters['skills']),
                    _chips('tool_ids', filters['tools']),
                    _number('notice_period_days_max', max: 4),
                    _select('country_id', filters['countries']),
                    if (country != null)
                      _select(
                        'city_id',
                        filters['cities']
                            .where((city) => city.parent == country)
                            .toList(),
                      ),
                    _select('language_id', filters['languages']),
                    _select(
                      'language_proficiency_level',
                      filters['language_proficiency_levels'],
                    ),
                  ],
                ),
              ),
            ),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  error.tr(context: context),
                  style: const TextStyle(fontSize: 12, color: AppColors.red600),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: DefaultButton.compact(
                      height: 48,
                      isOutlined: true,
                      text: 'marketplace_clear_filters'.tr(context: context),
                      onPressed: _clear,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DefaultButton.compact(
                      height: 48,
                      text: 'marketplace_apply'.tr(context: context),
                      onPressed: _apply,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _labelled(String key, Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'marketplace_filter_$key'.tr(context: context),
          style: const TextStyle(
            fontSize: 14,
            height: 20 / 14,
            fontWeight: FontWeight.w500,
            color: AppColors.neutral700,
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    ),
  );

  Widget _select(String key, List<MarketplaceOption> options) {
    if (options.isEmpty) return const SizedBox.shrink();
    final value = _query.single[key];
    // The empty value clears the choice.
    const any = MarketplaceOption(value: '', label: '');
    return _labelled(
      key,
      DefaultDropdown<MarketplaceOption>(
        key: ValueKey((key, value, options.length)),
        compact: true,
        textStyle: ClientField.text,
        hintStyle: ClientField.hint,
        contentPadding: ClientField.padding,
        icon: ClientField.chevron,
        initialValue: options
            .where((option) => option.value == value)
            .firstOrNull,
        hint: 'marketplace_any'.tr(context: context),
        items: [any, ...options],
        itemLabel: (option) => option.value.isEmpty
            ? 'marketplace_any'.tr(context: context)
            : option.label,
        onChanged: (option) => _set(key, option?.value),
      ),
    );
  }

  Widget _chips(String key, List<MarketplaceOption> options) {
    if (options.isEmpty) return const SizedBox.shrink();
    final selected = _query.multi[key] ?? const <String>{};
    return _labelled(
      key,
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final option in options)
            _FilterChip(
              label: option.label,
              selected: selected.contains(option.value),
              onTap: () => _toggle(key, option.value),
            ),
        ],
      ),
    );
  }

  Widget _number(String key, {int max = 9}) => _labelled(
    key,
    DefaultFormField(
      compact: true,
      controller: _numbers[key],
      textStyle: ClientField.text,
      hintStyle: ClientField.hint,
      contentPadding: ClientField.padding,
      hint: '0',
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(max),
      ],
    ),
  );
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      textStyle: DefaultTextStyle.of(context).style,
      color: selected ? AppColors.paleBlue : Colors.white,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? QaderDesign.primary : QaderDesign.border,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              height: 20 / 14,
              color: selected ? QaderDesign.primary : AppColors.neutral700,
            ),
          ),
        ),
      ),
    ),
  );
}
