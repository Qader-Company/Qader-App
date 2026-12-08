/// One choice of a hiring field (contract type, work mode, day...).
class HiringOption {
  const HiringOption({required this.value, required this.label});
  final String value;
  final String label;
}

/// A contract the client can pick for a talent. [feeRate] is Qader's share of
/// the monthly salary: every month for a managed contract, once for a
/// one-time placement.
class ContractTypeOption extends HiringOption {
  const ContractTypeOption({
    required super.value,
    required super.label,
    required this.managed,
    required this.feeRate,
  });
  final bool managed;
  final double feeRate;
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
    this.noticePeriod = '',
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
  final String noticePeriod;

  /// What the form starts with.
  final HiringTerms terms;
}

/// What the client offers one talent.
class HiringTerms {
  const HiringTerms({
    this.contractType,
    this.workMode,
    this.workType,
    this.firstDay,
    this.lastDay,
    this.hours = '',
    this.monthlyOffer,
    this.interview = true,
  });
  final String? contractType;
  final String? workMode;
  final String? workType;
  final String? firstDay;
  final String? lastDay;
  final String hours;
  final num? monthlyOffer;
  final bool interview;

  HiringTerms copyWith({
    String? contractType,
    String? workMode,
    String? workType,
    String? firstDay,
    String? lastDay,
    String? hours,
    num? Function()? monthlyOffer,
    bool? interview,
  }) => HiringTerms(
    contractType: contractType ?? this.contractType,
    workMode: workMode ?? this.workMode,
    workType: workType ?? this.workType,
    firstDay: firstDay ?? this.firstDay,
    lastDay: lastDay ?? this.lastDay,
    hours: hours ?? this.hours,
    monthlyOffer: monthlyOffer == null ? this.monthlyOffer : monthlyOffer(),
    interview: interview ?? this.interview,
  );
}

/// The squad and the choices of the hiring form.
class HiringTeam {
  const HiringTeam({
    required this.candidates,
    this.contractTypes = const [],
    this.workModes = const [],
    this.workTypes = const [],
    this.weekdays = const [],
    this.currencies = const [],
  });
  final List<HiringCandidate> candidates;
  final List<ContractTypeOption> contractTypes;
  final List<HiringOption> workModes;
  final List<HiringOption> workTypes;
  final List<HiringOption> weekdays;

  /// Codes (USD, EGP); the first is the default.
  final List<HiringOption> currencies;

  ContractTypeOption? contractType(String? value) {
    for (final type in contractTypes) {
      if (type.value == value) return type;
    }
    return null;
  }
}
