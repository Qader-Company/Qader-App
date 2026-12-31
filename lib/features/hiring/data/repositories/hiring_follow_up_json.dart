import '../../domain/entities/hiring_follow_up.dart';
import '../../domain/entities/hiring_item.dart';

/// Reads what follows an item's outcome: the replacements suggested for a
/// rejected talent and the hired talent's details. Tolerates missing or odd
/// fields.
abstract final class HiringFollowUpJson {
  /// `data` of `.../suggested-replacements`: `{suggested_replacements: [...]}`;
  /// `null` when the list is missing.
  static List<ReplacementSuggestion>? suggestions(Object? data) {
    final list = _map(data)['suggested_replacements'];
    if (list is! List) return null;
    return [
      for (final raw in list)
        if (_suggestion(_map(raw)) case final suggestion?) suggestion,
    ];
  }

  static ReplacementSuggestion? _suggestion(Map<String, dynamic> json) {
    final id = _id(json['id']);
    if (id == null) return null;
    final salary = _map(json['indicative_salary']);
    return ReplacementSuggestion(
      talentId: id,
      code: _string(json['talent_code']),
      jobTitle: _string(_map(json['job_title'])['name']),
      noticeDays: _num(json['notice_period_days'])?.toInt(),
      salaryMin: _num(salary['minimum']),
      salaryMax: _num(salary['maximum']),
      currency: _currency(salary['currency']),
    );
  }

  /// `data` of `.../hired-talents/{item}`; `null` without a talent.
  static HiredTalent? hired(Object? data) {
    final json = _map(data);
    final talent = _map(json['talent']);
    if (talent.isEmpty) return null;
    final salary = _map(json['salary']);
    final phone = [
      _string(talent['phone_country_code']),
      _string(talent['phone_number']),
    ].where((part) => part.isNotEmpty).join(' ');
    return HiredTalent(
      contact: HiringContact(
        fullName: _string(talent['full_name']),
        email: _string(talent['email']),
        phone: phone,
        location: _string(talent['location']),
        linkedIn: _string(talent['linkedin_url']),
      ),
      salary: _num(salary['amount']),
      currency: _currency(salary['currency']),
      startDate: DateTime.tryParse(_string(json['start_date'])),
    );
  }

  /// The symbol (`$`), or the code when there is none.
  static String _currency(Object? raw) {
    final currency = _map(raw);
    final symbol = _string(currency['symbol']);
    return symbol.isNotEmpty ? symbol : _string(currency['code']);
  }

  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : const {};

  static String _string(Object? value) =>
      value is String || value is num ? '$value'.trim() : '';

  static String? _id(Object? value) {
    final id = _string(value);
    return id.isEmpty ? null : id;
  }

  static num? _num(Object? value) =>
      value is num ? value : num.tryParse(_string(value));
}
