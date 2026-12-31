/// A contract the client can pick for a talent
/// (`contract_types` of `GET …/talent-selections`).
class ContractTypeOption {
  const ContractTypeOption({
    required this.value,
    required this.label,
    required this.managed,
    this.fee,
    this.feeCurrency = '',
    this.defaults = const ContractDefaults(),
  });

  /// `managed` or `one_time`: what Create Hiring Request takes.
  final String value;
  final String label;
  final bool managed;

  /// Qader's fixed fee per talent (`fee.fixed_amount`), in [feeCurrency].
  final num? fee;
  final String feeCurrency;

  /// The terms the backend applies: the client does not choose them.
  final ContractDefaults defaults;
}

/// Working terms of a contract type, set by the backend.
class ContractDefaults {
  const ContractDefaults({
    this.workMode = '',
    this.workType = '',
    this.startDay = '',
    this.endDay = '',
    this.startTime,
    this.endTime,
    this.hours,
  });

  /// Backend codes: `hybrid`, `full_time`, `sunday`…
  final String workMode, workType, startDay, endDay;

  /// `HH:mm:ss`.
  final String? startTime, endTime;
  final num? hours;
}

/// A talent of the squad, as the "Build Your Team" screen shows it.
class HiringCandidate {
  const HiringCandidate({
    required this.talentId,
    required this.code,
    required this.jobTitle,
    this.seniority = '',
    this.imageUrl,
    this.yearsOfExperience,
    this.salaryMinimum,
    this.salaryMaximum,
    this.salaryCurrency = '',
    this.salaryCurrencyName = '',
    this.noticePeriod = '',
    this.noticeDays,
    this.terms = const HiringTerms(),
  });
  final String talentId;
  final String code;
  final String jobTitle;
  final String seniority;
  final String? imageUrl;
  final int? yearsOfExperience;
  final num? salaryMinimum;
  final num? salaryMaximum;

  /// Symbol of the indicative salary's currency; the offer is in it too.
  final String salaryCurrency;

  /// The same currency in words: "USD (US Dollar)".
  final String salaryCurrencyName;

  /// Ready text (preview); the API gives [noticeDays].
  final String noticePeriod;
  final int? noticeDays;

  /// What the form starts with.
  final HiringTerms terms;
}

/// What the client offers one talent: all Create Hiring Request takes.
class HiringTerms {
  const HiringTerms({
    this.contractType,
    this.monthlyOffer,
    this.interview = true,
  });
  final String? contractType;
  final num? monthlyOffer;
  final bool interview;

  HiringTerms copyWith({
    String? contractType,
    num? Function()? monthlyOffer,
    bool? interview,
  }) => HiringTerms(
    contractType: contractType ?? this.contractType,
    monthlyOffer: monthlyOffer == null ? this.monthlyOffer : monthlyOffer(),
    interview: interview ?? this.interview,
  );
}

/// The squad and the contracts it can be hired on.
class HiringTeam {
  const HiringTeam({required this.candidates, this.contractTypes = const []});
  final List<HiringCandidate> candidates;
  final List<ContractTypeOption> contractTypes;

  /// The offers' currency: the squad's salaries share one in practice.
  String get currency =>
      candidates.isEmpty ? '' : candidates.first.salaryCurrency;
  String get currencyName =>
      candidates.isEmpty ? '' : candidates.first.salaryCurrencyName;

  ContractTypeOption? contractType(String? value) {
    for (final type in contractTypes) {
      if (type.value == value) return type;
    }
    return null;
  }
}

/// One talent of a new hiring request (Confirm and Submit Hiring Request).
class HiringDraftItem {
  const HiringDraftItem({
    required this.talentId,
    required this.contractType,
    required this.interview,
    required this.salary,
  });
  final String talentId;
  final String contractType;
  final bool interview;
  final num salary;
}
