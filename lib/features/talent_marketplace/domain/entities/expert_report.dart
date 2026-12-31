/// The Qader Expert Opinion of one talent, once bought
/// (`GET …/talent-marketplace/{talent}/expert-opinion`; 403 before).
class ExpertReport {
  const ExpertReport({
    required this.criteria,
    this.hrReport = '',
    this.technicalReport = '',
    this.psychologyReport = '',
    this.finalFeedback = '',
    this.salary,
    this.tips = const [],
  });
  final List<ExpertCriterion> criteria;
  final String hrReport;
  final String technicalReport;
  final String psychologyReport;
  final String finalFeedback;
  final ExpertSalary? salary;

  /// In the backend's `display_order`.
  final List<ExpertTip> tips;

  /// `null` when [data] has neither ratings nor any report text.
  static ExpertReport? fromJson(Map<String, dynamic> data) {
    final ratings = data['ratings'];
    final reports = data['reports'] is Map
        ? Map<String, dynamic>.from(data['reports'] as Map)
        : const <String, dynamic>{};
    final tips = [
      if (data['tips'] case final List list)
        for (final item in list)
          if (item is Map)
            if (ExpertTip._fromJson(Map<String, dynamic>.from(item))
                case final tip?)
              tip,
    ]..sort((a, b) => a.order.compareTo(b.order));
    final report = ExpertReport(
      criteria: [
        if (ratings is Map)
          for (final MapEntry(:key, :value) in ratings.entries)
            if (_number(value) case final score?)
              ExpertCriterion(name: '$key', score: score.round().clamp(1, 5)),
      ],
      hrReport: _text(reports['hr']),
      technicalReport: _text(reports['technical']),
      psychologyReport: _text(reports['psychology']),
      finalFeedback: _text(data['final_feedback']),
      salary: data['recommended_salary'] is Map
          ? ExpertSalary._fromJson(
              Map<String, dynamic>.from(data['recommended_salary'] as Map),
            )
          : null,
      tips: tips,
    );
    final empty =
        report.criteria.isEmpty &&
        report.hrReport.isEmpty &&
        report.technicalReport.isEmpty &&
        report.psychologyReport.isEmpty &&
        report.finalFeedback.isEmpty;
    return empty ? null : report;
  }
}

/// One rated criterion: [score] runs from 1 (poor) to 5 (excellent).
class ExpertCriterion {
  const ExpertCriterion({required this.name, required this.score, this.weight});

  /// The backend key (e.g. `technical_skills`) or, in the preview, a label.
  final String name;
  final int score;

  /// Share of the total, in percent, when the criterion is weighted.
  final int? weight;
}

/// The salary range the experts recommend.
class ExpertSalary {
  const ExpertSalary({this.min, this.max, this.currency = ''});
  final num? min, max;

  /// The symbol when there is one, otherwise the code.
  final String currency;

  static ExpertSalary? _fromJson(Map<String, dynamic> json) {
    final min = _number(json['min']);
    final max = _number(json['max']);
    if (min == null && max == null) return null;
    final currency = json['currency'] is Map
        ? Map<String, dynamic>.from(json['currency'] as Map)
        : const <String, dynamic>{};
    final symbol = _text(currency['symbol']);
    return ExpertSalary(
      min: min,
      max: max,
      currency: symbol.isNotEmpty ? symbol : _text(currency['code']),
    );
  }
}

/// Advice from the experts; [priority] is `high`, `medium` or `low`.
class ExpertTip {
  const ExpertTip({
    required this.title,
    this.description = '',
    this.priority = '',
    this.order = 0,
  });
  final String title, description, priority;
  final int order;

  static ExpertTip? _fromJson(Map<String, dynamic> json) {
    final title = _text(json['title']);
    if (title.isEmpty) return null;
    return ExpertTip(
      title: title,
      description: _text(json['description']),
      priority: _text(json['priority']),
      order: _number(json['display_order'])?.toInt() ?? 0,
    );
  }
}

String _text(Object? value) => value is String ? value.trim() : '';

num? _number(Object? value) => switch (value) {
  final num number => number,
  final String text => num.tryParse(text),
  _ => null,
};
