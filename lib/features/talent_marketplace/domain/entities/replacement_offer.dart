/// What the client offers a talent who takes a rejected talent's place.
class ReplacementOffer {
  /// Sends the previous offer's terms again.
  const ReplacementOffer.previous(this.talentId)
    : usePrevious = true,
      contractType = null,
      interviewRequired = null,
      salary = null;

  /// New terms; the backend fills the work terms from the contract.
  const ReplacementOffer.terms(
    this.talentId, {
    required String this.contractType,
    required bool this.interviewRequired,
    required num this.salary,
  }) : usePrevious = false;

  final String talentId;
  final bool usePrevious;

  /// `managed` or `one_time`.
  final String? contractType;
  final bool? interviewRequired;
  final num? salary;

  /// The request body; `null` when the talent id is not a number.
  Map<String, dynamic>? toJson() {
    final id = int.tryParse(talentId);
    if (id == null) return null;
    return {
      'talent_id': id,
      'use_previous_offer': usePrevious,
      if (!usePrevious) ...{
        'contract_type': contractType,
        'interview_required': interviewRequired,
        'salary_amount': salary,
      },
    };
  }
}
