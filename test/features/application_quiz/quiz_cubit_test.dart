import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/application_quiz/domain/entities/application_quiz.dart';
import 'package:qader/features/application_quiz/domain/repositories/quiz_repository.dart';
import 'package:qader/features/application_quiz/presentation/cubit/quiz_cubit.dart';

const _offline = NetworkFailure(message: 'offline');

class _Repo extends Fake implements QuizRepository {
  QuizStatus status = QuizStatus.inProgress;
  DateTime? expiresAt;
  Map<int, Object> stored = {};
  Failure? loadFailure, startFailure, saveFailure, submitFailure;
  Completer<void>? saveGate;
  final saves = <Map<int, Object?>>[];
  final submits = <Map<int, Object?>>[];

  @override
  Future<Either<Failure, ApplicationQuiz>> load(int applicationId) async =>
      loadFailure != null
      ? Left(loadFailure!)
      : Right(
          ApplicationQuiz(
            status: status,
            answers: stored,
            expiresAt: expiresAt,
            questions: const [
              QuizQuestion(
                id: 11,
                type: QuizQuestionType.multipleChoice,
                prompt: 'Even?',
                options: ['3', '4'],
              ),
              QuizQuestion(id: 12, type: QuizQuestionType.text, prompt: 'Why?'),
            ],
          ),
        );

  @override
  Future<Either<Failure, void>> start(int applicationId) async {
    if (startFailure != null) return Left(startFailure!);
    status = QuizStatus.inProgress;
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> saveAnswers(
    int applicationId,
    Map<int, Object?> answers,
  ) async {
    saves.add(answers);
    await saveGate?.future;
    return saveFailure != null ? Left(saveFailure!) : const Right(null);
  }

  @override
  Future<Either<Failure, void>> submit(
    int applicationId,
    Map<int, Object?> answers,
  ) async {
    submits.add(answers);
    if (submitFailure != null) return Left(submitFailure!);
    status = QuizStatus.submitted;
    return const Right(null);
  }
}

void main() {
  late _Repo repo;
  setUp(() => repo = _Repo());

  Future<QuizCubit> open({Duration delay = Duration.zero}) async {
    final cubit = QuizCubit(repo, 7, saveDelay: delay);
    addTearDown(cubit.close);
    await cubit.load();
    return cubit;
  }

  Future<void> settle([int ms = 20]) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  test('starting opens the questions with the saved answers', () async {
    repo
      ..status = QuizStatus.notStarted
      ..stored = {11: 1};
    final cubit = await open();
    expect(cubit.state.canAnswer, isFalse);
    await cubit.start();
    expect(cubit.state.quiz!.status, QuizStatus.inProgress);
    expect(cubit.state.answers, {11: 1});
    expect(cubit.state.answeredCount, 1);
    expect(cubit.state.busy, isFalse);
  });

  test('a failed start is reported once and can be repeated', () async {
    repo
      ..status = QuizStatus.notStarted
      ..startFailure = _offline;
    final cubit = await open();
    await cubit.start();
    expect(cubit.state.actionFailure, _offline);
    expect(cubit.state.quiz!.status, QuizStatus.notStarted);
    repo.startFailure = null;
    await cubit.start();
    expect(cubit.state.actionFailure, isNull);
    expect(cubit.state.quiz!.status, QuizStatus.inProgress);
  });

  test('quick changes are saved in one request', () async {
    final cubit = await open(delay: const Duration(milliseconds: 30));
    cubit
      ..answer(11, 0)
      ..answer(11, 1)
      ..answer(12, 'Because');
    expect(cubit.state.saveStatus, QuizSaveStatus.saving);
    await settle(80);
    expect(repo.saves, [
      {11: 1, 12: 'Because'},
    ]);
    expect(cubit.state.saveStatus, QuizSaveStatus.saved);
  });

  test('typing without a pause is still saved, once per interval', () async {
    final cubit = QuizCubit(
      repo,
      7,
      saveDelay: const Duration(milliseconds: 200),
      maxSaveDelay: const Duration(milliseconds: 300),
    );
    addTearDown(cubit.close);
    await cubit.load();
    // 1000 ms of typing with a change every 50 ms never reaches saveDelay.
    for (var i = 1; i <= 20; i++) {
      cubit.answer(12, 'a' * i);
      await settle(50);
    }
    expect(repo.saves.length, inInclusiveRange(2, 4));
    await settle(400);
    expect(repo.saves.last, {12: 'a' * 20});
    expect(cubit.state.saveStatus, QuizSaveStatus.saved);
  });

  test('blank text clears the answer with null', () async {
    repo.stored = {12: 'Because'};
    final cubit = await open();
    cubit.answer(12, '  ');
    await settle();
    expect(repo.saves, [
      {12: null},
    ]);
    expect(cubit.state.answeredCount, 0);
  });

  test('a change made during a save is saved after it', () async {
    repo.saveGate = Completer();
    final cubit = await open();
    cubit.answer(11, 0);
    await settle();
    cubit.answer(11, 1);
    await settle();
    expect(repo.saves, hasLength(1));
    repo.saveGate!.complete();
    await settle();
    expect(repo.saves, [
      {11: 0},
      {11: 1},
    ]);
    expect(cubit.state.saveStatus, QuizSaveStatus.saved);
  });

  test('a failed save keeps the answer and sends it with the next', () async {
    repo.saveFailure = _offline;
    final cubit = await open();
    cubit.answer(11, 1);
    await settle();
    expect(cubit.state.saveStatus, QuizSaveStatus.failed);
    expect(cubit.state.answers, {11: 1});
    repo.saveFailure = null;
    cubit.answer(12, 'Because');
    await settle();
    expect(repo.saves.last, {11: 1, 12: 'Because'});
    expect(cubit.state.saveStatus, QuizSaveStatus.saved);
  });

  test(
    'submitting sends the unsaved answers and follows the backend',
    () async {
      final cubit = await open(delay: const Duration(minutes: 1));
      cubit.answer(11, 1);
      await cubit.submit();
      expect(repo.submits, [
        {11: 1},
      ]);
      expect(cubit.state.quiz!.status, QuizStatus.submitted);
      cubit.answer(11, 0);
      expect(cubit.state.answers, isNot(containsPair(11, 0)));
    },
  );

  test('a failed submit keeps the attempt and its unsaved answers', () async {
    repo.submitFailure = _offline;
    final cubit = await open(delay: const Duration(minutes: 1));
    cubit.answer(11, 1);
    await cubit.submit();
    expect(cubit.state.actionFailure, _offline);
    expect(cubit.state.canAnswer, isTrue);
    expect(cubit.state.answers, {11: 1});
    // Nothing else would send it: the save timer was cancelled.
    await settle();
    expect(repo.saves, [
      {11: 1},
    ]);
    expect(cubit.state.saveStatus, QuizSaveStatus.saved);
    repo.submitFailure = null;
    await cubit.submit();
    expect(cubit.state.quiz!.status, QuizStatus.submitted);
  });

  test('when time ends the quiz locks and asks the backend', () async {
    repo.expiresAt = DateTime.now().add(const Duration(milliseconds: 60));
    final cubit = await open();
    expect(cubit.state.canAnswer, isTrue);
    repo.status = QuizStatus.expired;
    await settle(150);
    expect(cubit.state.quiz!.status, QuizStatus.expired);
    expect(cubit.state.canAnswer, isFalse);
  });

  test(
    'an attempt past its time stays locked until the backend closes it',
    () async {
      repo.expiresAt = DateTime.now().subtract(const Duration(seconds: 1));
      final cubit = await open();
      expect(cubit.state.timeUp, isTrue);
      expect(cubit.state.canAnswer, isFalse);
      repo.status = QuizStatus.expired;
      await cubit.load();
      expect(cubit.state.quiz!.status, QuizStatus.expired);
      expect(cubit.state.timeUp, isFalse);
    },
  );

  test('leaving right after an answer still saves it', () async {
    final cubit = await open(delay: const Duration(minutes: 1));
    cubit.answer(11, 1);
    await cubit.close();
    expect(repo.saves, [
      {11: 1},
    ]);
  });

  test('a failed load can be retried', () async {
    repo.loadFailure = _offline;
    final cubit = await open();
    expect(cubit.state.failure, _offline);
    expect(cubit.state.loading, isFalse);
    repo.loadFailure = null;
    await cubit.load();
    expect(cubit.state.failure, isNull);
    expect(cubit.state.quiz, isNotNull);
  });

  test('an answer after the attempt closed shows how it ended', () async {
    final cubit = await open();
    repo
      ..saveFailure = const ServerFailure(message: 'Closed.', statusCode: 409)
      ..status = QuizStatus.expired;
    cubit.answer(11, 1);
    await settle();
    expect(cubit.state.quiz?.status, QuizStatus.expired);
    expect(repo.saves, hasLength(1), reason: 'a closed quiz takes no more');
  });

  test('a refused answer is kept while the attempt is still open', () async {
    final cubit = await open();
    repo.saveFailure = const ServerFailure(message: 'Closed.', statusCode: 409);
    cubit.answer(11, 1);
    await settle();
    expect(cubit.state.answers[11], 1);
    expect(cubit.state.saveStatus, QuizSaveStatus.failed);
    expect(repo.saves, hasLength(1), reason: 'no endless retries');
  });
}
