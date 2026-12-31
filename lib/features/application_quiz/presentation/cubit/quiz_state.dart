part of 'quiz_cubit.dart';

/// Whether the answers on screen have reached the backend.
enum QuizSaveStatus { idle, saving, saved, failed }

class QuizState {
  const QuizState({
    this.loading = false,
    this.busy = false,
    this.timeUp = false,
    this.quiz,
    this.answers = const {},
    this.index = 0,
    this.saveStatus = QuizSaveStatus.idle,
    this.failure,
    this.actionFailure,
  });

  final bool loading;

  /// Starting or submitting.
  final bool busy;

  /// The time limit has passed, but the backend still shows the attempt open.
  final bool timeUp;
  final ApplicationQuiz? quiz;

  /// What the talent sees: the saved answers plus the ones being saved.
  final Map<int, Object> answers;

  /// The question on screen; the number of questions means the review page.
  final int index;
  final QuizSaveStatus saveStatus;

  /// The quiz could not be loaded.
  final Failure? failure;

  /// Starting or submitting failed. Set for one state only.
  final Failure? actionFailure;

  bool get canAnswer =>
      quiz?.status == QuizStatus.inProgress && !busy && !timeUp;

  int get answeredCount =>
      quiz?.questions.where((q) => answers.containsKey(q.id)).length ?? 0;

  /// [failure] and [actionFailure] are dropped unless passed again.
  QuizState copyWith({
    bool? loading,
    bool? busy,
    bool? timeUp,
    ApplicationQuiz? quiz,
    Map<int, Object>? answers,
    int? index,
    QuizSaveStatus? saveStatus,
    Failure? failure,
    Failure? actionFailure,
  }) => QuizState(
    loading: loading ?? this.loading,
    busy: busy ?? this.busy,
    timeUp: timeUp ?? this.timeUp,
    quiz: quiz ?? this.quiz,
    answers: answers ?? this.answers,
    index: index ?? this.index,
    saveStatus: saveStatus ?? this.saveStatus,
    failure: failure,
    actionFailure: actionFailure,
  );
}
