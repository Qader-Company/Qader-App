import '../../domain/entities/application_quiz.dart';

/// Reads `data` of `GET /talent/application/{id}/quiz`.
abstract final class QuizJson {
  /// `null` when the status is missing or unknown: nothing can be shown.
  static ApplicationQuiz? quiz(Object? data, {DateTime? now}) {
    if (data is! Map) return null;
    final status = switch (data['status']) {
      'not_started' => QuizStatus.notStarted,
      'in_progress' => QuizStatus.inProgress,
      'submitted' => QuizStatus.submitted,
      'expired' => QuizStatus.expired,
      _ => null,
    };
    if (status == null) return null;
    final questions = <QuizQuestion>[];
    final answers = <int, Object>{};
    if (data['questions'] case final List<Object?> list) {
      for (final raw in list) {
        final question = _question(raw);
        if (question == null) continue;
        questions.add(question);
        final answer = _answer(question, (raw! as Map)['answer']);
        if (answer != null) answers[question.id] = answer;
      }
    }
    return ApplicationQuiz(
      status: status,
      questions: questions,
      answers: answers,
      questionCount: _int(data['questions_count']),
      duration: switch (_int(data['duration_minutes'])) {
        final int minutes => Duration(minutes: minutes),
        null => null,
      },
      expiresAt: quizDeadlineOf(data, now: now),
    );
  }

  static QuizQuestion? _question(Object? raw) {
    if (raw is! Map) return null;
    final id = _int(raw['id']);
    final prompt = raw['prompt'];
    if (id == null || prompt is! String) return null;
    final options = [
      if (raw['options'] case final List<Object?> list)
        for (final option in list) '${option ?? ''}',
    ];
    return switch (raw['type']) {
      'multiple_choice' when options.isNotEmpty => QuizQuestion(
        id: id,
        type: QuizQuestionType.multipleChoice,
        prompt: prompt,
        options: options,
      ),
      'text' => QuizQuestion(
        id: id,
        type: QuizQuestionType.text,
        prompt: prompt,
      ),
      _ => null,
    };
  }

  static Object? _answer(QuizQuestion question, Object? raw) =>
      switch (question.type) {
        QuizQuestionType.multipleChoice => switch (_int(raw)) {
          final int index when index >= 0 && index < question.options.length =>
            index,
          _ => null,
        },
        QuizQuestionType.text =>
          raw is String && raw.trim().isNotEmpty ? raw : null,
      };

  static int? _int(Object? raw) =>
      raw is num ? raw.toInt() : int.tryParse('${raw ?? ''}');
}
