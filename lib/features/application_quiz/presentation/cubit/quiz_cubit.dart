import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/application_quiz.dart';
import '../../domain/repositories/quiz_repository.dart';

part 'quiz_state.dart';

/// Runs the talent's one quiz attempt. Answers are saved while the talent
/// works, because the backend submits the last saved ones when time ends.
class QuizCubit extends Cubit<QuizState> {
  QuizCubit(
    this._repository,
    this.applicationId, {
    this.saveDelay = const Duration(milliseconds: 700),
    this.maxSaveDelay = const Duration(seconds: 3),
  }) : super(const QuizState(loading: true));

  final QuizRepository _repository;
  final int applicationId;

  /// Groups quick changes (typing) into one request.
  final Duration saveDelay;

  /// The longest an answer waits while the talent keeps typing, so time
  /// running out never costs more than its last words.
  final Duration maxSaveDelay;

  final _unsaved = <int>{};
  Timer? _saveTimer;
  Timer? _maxSaveTimer;
  Timer? _deadlineTimer;
  Future<void>? _saving;

  Future<void> load() async {
    if (state.busy) return;
    emit(state.copyWith(loading: true));
    await _reload();
  }

  Future<void> start() => _run(() => _repository.start(applicationId));

  Future<void> submit() => _run(() async {
    await _saving;
    final result = await _repository.submit(applicationId, _pending());
    if (!result.isError) _unsaved.clear();
    return result;
  });

  /// Answers a question; `null` or blank text clears the answer.
  void answer(int questionId, Object? value) {
    if (!state.canAnswer) return;
    final answers = Map.of(state.answers);
    if (value == null || (value is String && value.trim().isEmpty)) {
      answers.remove(questionId);
    } else {
      answers[questionId] = value;
    }
    _unsaved.add(questionId);
    emit(state.copyWith(answers: answers, saveStatus: QuizSaveStatus.saving));
    _scheduleSave();
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(saveDelay, saveNow);
    _maxSaveTimer ??= Timer(maxSaveDelay, saveNow);
  }

  void _cancelScheduledSave() {
    _saveTimer?.cancel();
    _maxSaveTimer?.cancel();
    _maxSaveTimer = null;
  }

  void goTo(int index) {
    final last = state.quiz?.questions.length ?? 0;
    emit(state.copyWith(index: index.clamp(0, last)));
    if (_unsaved.isNotEmpty) saveNow();
  }

  /// Sends the unsaved answers now, also after a failed save.
  Future<void> saveNow() {
    _cancelScheduledSave();
    if (_unsaved.isEmpty) return _saving ?? Future.value();
    return _saving ??= _save().whenComplete(() => _saving = null);
  }

  Future<void> _save() async {
    if (_unsaved.isNotEmpty && state.canAnswer) {
      final sent = _pending();
      if (state.saveStatus != QuizSaveStatus.saving) {
        emit(state.copyWith(saveStatus: QuizSaveStatus.saving));
      }
      final result = await _repository.saveAnswers(applicationId, sent);
      if (isClosed) return;
      if (result.isError) {
        emit(state.copyWith(saveStatus: QuizSaveStatus.failed));
        // The attempt has closed: show how it ended. An action on its way
        // reloads by itself.
        if (result.getErrorOrThrow().statusCode == 409 && !state.busy) {
          await _reload();
        }
        return;
      }
      _unsaved.removeWhere(
        (id) => sent.containsKey(id) && sent[id] == state.answers[id],
      );
    }
    if (_unsaved.isEmpty) {
      emit(state.copyWith(saveStatus: QuizSaveStatus.saved));
    } else if (state.canAnswer) {
      // Changed while the request was on its way. Scheduled, not sent at
      // once: typing on would send requests back to back.
      _scheduleSave();
    }
  }

  Map<int, Object?> _pending() => {
    for (final id in _unsaved) id: state.answers[id],
  };

  /// Runs an action, then reloads: the backend decides what comes next, also
  /// after a failure (the attempt may have closed meanwhile).
  Future<void> _run(Future<Either<Failure, void>> Function() action) async {
    if (state.busy) return;
    _cancelScheduledSave();
    emit(state.copyWith(busy: true));
    final result = await action();
    if (isClosed) return;
    await _reload(
      actionFailure: result.isError ? result.getErrorOrThrow() : null,
    );
  }

  Future<void> _reload({Failure? actionFailure}) async {
    final result = await _repository.load(applicationId);
    if (isClosed) return;
    if (result.isError) {
      emit(
        state.copyWith(
          loading: false,
          busy: false,
          failure: result.getErrorOrThrow(),
          actionFailure: actionFailure,
        ),
      );
      return;
    }
    final quiz = result.getOrThrow();
    if (quiz.status != QuizStatus.inProgress) _unsaved.clear();
    final answers = Map.of(quiz.answers);
    for (final MapEntry(:key, :value) in _pending().entries) {
      value == null ? answers.remove(key) : answers[key] = value;
    }
    emit(
      state.copyWith(
        loading: false,
        busy: false,
        quiz: quiz,
        answers: answers,
        timeUp: _watchDeadline(quiz),
        actionFailure: actionFailure,
      ),
    );
    // A failed submit leaves answers the backend has not seen.
    if (_unsaved.isNotEmpty) unawaited(saveNow());
  }

  /// Schedules the end of an open attempt; true when it has already passed.
  bool _watchDeadline(ApplicationQuiz quiz) {
    _deadlineTimer?.cancel();
    final expiresAt = quiz.expiresAt;
    if (quiz.status != QuizStatus.inProgress || expiresAt == null) return false;
    final left = expiresAt.difference(DateTime.now());
    if (left <= Duration.zero) return true;
    _deadlineTimer = Timer(left, _onTimeUp);
    return false;
  }

  Future<void> _onTimeUp() async {
    _cancelScheduledSave();
    // A submit in progress reloads by itself.
    if (state.busy) return;
    emit(state.copyWith(timeUp: true, loading: true));
    await _saving;
    if (isClosed) return;
    await _reload();
  }

  @override
  Future<void> close() {
    _cancelScheduledSave();
    _deadlineTimer?.cancel();
    // Leaving right after an answer must not lose it.
    if (_unsaved.isNotEmpty && state.canAnswer) {
      unawaited(_repository.saveAnswers(applicationId, _pending()));
    }
    return super.close();
  }
}
