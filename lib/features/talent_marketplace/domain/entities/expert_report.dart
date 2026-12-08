/// The Qader Expert Opinion of one talent, once bought. Built from Figma:
/// the API answers 403 until the purchase, so its shape is not known yet.
class ExpertReport {
  const ExpertReport({
    required this.criteria,
    this.hrReport = '',
    this.technicalReport = '',
    this.psychologyReport = '',
    this.finalFeedback = '',
  });
  final List<ExpertCriterion> criteria;
  final String hrReport;
  final String technicalReport;
  final String psychologyReport;
  final String finalFeedback;
}

/// One rated criterion: [score] runs from 1 (poor) to 5 (excellent).
class ExpertCriterion {
  const ExpertCriterion({required this.name, required this.score, this.weight});
  final String name;
  final int score;

  /// Share of the total, in percent, when the criterion is weighted.
  final int? weight;
}
