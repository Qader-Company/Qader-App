/// The quiz a reviewer asks of a talent whose application is in review
/// (`screen_state: quiz_required`). One attempt, with a time limit.
class ApplicationQuiz {
  const ApplicationQuiz({
    required this.status,
    this.questions = const [],
    this.answers = const {},
    this.questionCount,
    this.duration,
    this.expiresAt,
  });

  final QuizStatus status;

  /// Known once the attempt has started.
  final List<QuizQuestion> questions;

  /// Saved answers by question id: the zero-based option index for a choice,
  /// the text otherwise.
  final Map<int, Object> answers;

  final int? questionCount;
  final Duration? duration;

  /// When the backend closes the attempt and submits the saved answers.
  final DateTime? expiresAt;

  int? get totalQuestions =>
      questions.isEmpty ? questionCount : questions.length;
}

/// When an open attempt ends, from a quiz's `remaining_seconds` or, without
/// them, its `expires_at`. The seconds come first: they stay right on a phone
/// whose clock is wrong. `null` before the start.
DateTime? quizDeadlineOf(Object? quiz, {DateTime? now}) {
  if (quiz is! Map) return null;
  final left = quiz['remaining_seconds'];
  final seconds = left is num ? left.toInt() : int.tryParse('${left ?? ''}');
  if (seconds != null) {
    return (now ?? DateTime.now()).add(Duration(seconds: seconds));
  }
  final expiresAt = quiz['expires_at'];
  return expiresAt is String ? DateTime.tryParse(expiresAt)?.toLocal() : null;
}

enum QuizStatus { notStarted, inProgress, submitted, expired }

enum QuizQuestionType { multipleChoice, text }

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.type,
    required this.prompt,
    this.options = const [],
  });
  final int id;
  final QuizQuestionType type;
  final String prompt;

  /// Only for [QuizQuestionType.multipleChoice].
  final List<String> options;
}
