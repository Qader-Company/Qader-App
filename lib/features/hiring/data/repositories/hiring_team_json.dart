import '../../domain/entities/hiring_team.dart';

/// `data` of `GET /client/workspaces/{ws}/talent-selections` (read from the
/// test server: `selections` and `contract_types`).
abstract final class HiringTeamJson {
  /// `null` unless [data] has the `selections` list.
  static HiringTeam? team(Object? data) {
    final json = _map(data);
    if (json['selections'] is! List) return null;
    final types = [
      if (json['contract_types'] case final List list)
        for (final raw in list)
          if (_contractType(_map(raw)) case final type?) type,
    ];
    // With a single contract there is nothing to pick.
    final terms = HiringTerms(
      contractType: types.length == 1 ? types.single.value : null,
    );
    return HiringTeam(
      candidates: [
        for (final raw in json['selections'] as List)
          if (_candidate(_map(raw), terms) case final candidate?) candidate,
      ],
      contractTypes: types,
    );
  }

  static HiringCandidate? _candidate(
    Map<String, dynamic> json,
    HiringTerms terms,
  ) {
    final id = _string(json['id']);
    if (id.isEmpty) return null;
    final salary = _map(json['indicative_salary']);
    final currency = _map(salary['currency']);
    final symbol = _string(currency['symbol']);
    final code = _string(currency['code']);
    final currencyName = _string(currency['name']);
    final image = _string(json['image']);
    return HiringCandidate(
      talentId: id,
      code: _string(json['talent_code']),
      jobTitle: _string(_map(json['job_title'])['name']),
      seniority: _string(_map(json['seniority_level'])['label']),
      imageUrl: image.isEmpty ? null : image,
      yearsOfExperience: _num(json['years_of_experience'])?.toInt(),
      salaryMinimum: _num(salary['minimum']),
      salaryMaximum: _num(salary['maximum']),
      salaryCurrency: symbol.isNotEmpty ? symbol : code,
      salaryCurrencyName: currencyName.isEmpty ? code : '$code ($currencyName)',
      noticeDays: _num(json['notice_period_days'])?.toInt(),
      terms: terms,
    );
  }

  static ContractTypeOption? _contractType(Map<String, dynamic> json) {
    final value = _string(json['type']);
    if (value.isEmpty || json['is_active'] == false) return null;
    final fee = _map(json['fee']);
    final feeCurrency = _map(fee['fixed_currency']);
    final symbol = _string(feeCurrency['symbol']);
    final defaults = _map(json['defaults']);
    return ContractTypeOption(
      value: value,
      label: _string(json['name']).isEmpty ? value : _string(json['name']),
      managed: value == 'managed',
      fee: _num(fee['fixed_amount']),
      feeCurrency: symbol.isNotEmpty ? symbol : _string(feeCurrency['code']),
      defaults: ContractDefaults(
        workMode: _string(defaults['work_mode']),
        workType: _string(defaults['work_type']),
        startDay: _string(defaults['work_start_day']),
        endDay: _string(defaults['work_end_day']),
        startTime: defaults['work_start_time'] as String?,
        endTime: defaults['work_end_time'] as String?,
        hours: _num(defaults['work_hours']),
      ),
    );
  }

  static Map<String, dynamic> _map(Object? value) => value is Map
      ? Map<String, dynamic>.from(value)
      : const <String, dynamic>{};

  static String _string(Object? value) => value == null ? '' : '$value'.trim();

  static num? _num(Object? value) => switch (value) {
    final num number => number,
    final String text => num.tryParse(text),
    _ => null,
  };
}
