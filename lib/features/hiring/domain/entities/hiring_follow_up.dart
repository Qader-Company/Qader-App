import 'hiring_item.dart';

/// A talent the backend suggests in place of a rejected one: same job title,
/// closest skills and experience.
class ReplacementSuggestion {
  const ReplacementSuggestion({
    required this.talentId,
    required this.code,
    this.jobTitle = '',
    this.noticeDays,
    this.salaryMin,
    this.salaryMax,
    this.currency = '',
  });
  final String talentId;
  final String code;
  final String jobTitle;
  final int? noticeDays;
  final num? salaryMin, salaryMax;

  /// Symbol, or the code when there is none.
  final String currency;
}

/// A hired talent's contact details and final terms, which the backend gives
/// once the talent accepted and the request is completed.
class HiredTalent {
  const HiredTalent({
    required this.contact,
    this.salary,
    this.currency = '',
    this.startDate,
  });
  final HiringContact contact;
  final num? salary;
  final String currency;
  final DateTime? startDate;
}
