import 'package:flutter_test/flutter_test.dart';
import 'package:qader/core/network/api_consumer.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/application_quiz/data/repositories/api_quiz_repository.dart';
import 'package:qader/features/application_quiz/data/repositories/quiz_json.dart';
import 'package:qader/features/application_quiz/domain/entities/application_quiz.dart';

/// Records the last call and answers it with [response] or [failure].
class _Api extends Fake implements ApiConsumer {
  Object? response = {'success': true, 'data': <String, Object?>{}};
  Failure? failure;
  String? call;
  Object? body;

  Either<Failure, T> _answer<T>(
    String call,
    Object? body,
    T Function(dynamic) read,
  ) {
    this.call = call;
    this.body = body;
    return failure == null ? Right(read(response)) : Left(failure!);
  }

  @override
  Future<Either<Failure, T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    String? authToken,
    required T Function(dynamic json) fromJson,
  }) async => _answer('GET $path', null, fromJson);

  @override
  Future<Either<Failure, T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    String? authToken,
    String? contentType,
    required T Function(dynamic json) fromJson,
  }) async => _answer('POST $path', data, fromJson);

  @override
  Future<Either<Failure, T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    String? authToken,
    String? contentType,
    required T Function(dynamic json) fromJson,
  }) async => _answer('PATCH $path', data, fromJson);
}

/// The Apidog examples of `GET /talent/application/{id}/quiz`.
const _notStarted = <String, Object?>{
  'status': 'not_started',
  'questions_count': 2,
  'duration_minutes': 30,
  'remaining_seconds': null,
  'started_at': null,
  'expires_at': null,
  'submitted_at': null,
};

const _inProgress = <String, Object?>{
  'status': 'in_progress',
  'questions_count': 2,
  'duration_minutes': 30,
  'remaining_seconds': 1200,
  'started_at': '2026-12-31T10:00:00.000000Z',
  'expires_at': '2026-12-31T10:30:00.000000Z',
  'submitted_at': null,
  'questions': [
    {
      'id': 12,
      'type': 'multiple_choice',
      'prompt': 'Which HTTP status indicates a newly created resource?',
      'options': ['200', '201'],
      'answer': 1,
    },
    {
      'id': 18,
      'type': 'text',
      'prompt': 'How would you prevent duplicate orders?',
      'options': null,
      'answer': null,
    },
  ],
};

void main() {
  late _Api api;
  late ApiQuizRepository repository;
  setUp(() {
    api = _Api();
    repository = ApiQuizRepository(api);
  });

  Future<ApplicationQuiz> load(Object? data) async {
    api.response = {'success': true, 'data': data};
    return (await repository.load(7)).getOrThrow();
  }

  test('before the start: how many questions and how long', () async {
    final quiz = await load(_notStarted);
    expect(api.call, 'GET /talent/application/7/quiz');
    expect(quiz.status, QuizStatus.notStarted);
    expect(quiz.totalQuestions, 2);
    expect(quiz.duration, const Duration(minutes: 30));
    expect(quiz.expiresAt, isNull);
  });

  test('an open attempt has its questions, answers and time', () {
    // A phone whose clock is a day behind still gets 20 minutes.
    final now = DateTime(2026, 12, 30);
    final quiz = QuizJson.quiz(_inProgress, now: now)!;
    expect(quiz.expiresAt, now.add(const Duration(minutes: 20)));
    final [choice, text] = quiz.questions;
    expect(choice.type, QuizQuestionType.multipleChoice);
    expect(choice.options, ['200', '201']);
    expect(text.type, QuizQuestionType.text);
    expect(quiz.answers, {12: 1});

    final withoutSeconds = QuizJson.quiz({
      ..._inProgress,
      'remaining_seconds': null,
    })!;
    expect(
      withoutSeconds.expiresAt?.toUtc(),
      DateTime.utc(2026, 12, 31, 10, 30),
    );
  });

  test('a closed attempt says how it ended', () async {
    for (final (status, expected) in const [
      ('submitted', QuizStatus.submitted),
      ('expired', QuizStatus.expired),
    ]) {
      final quiz = await load({..._inProgress, 'status': status});
      expect(quiz.status, expected);
    }
  });

  test('odd questions and answers are left out', () async {
    final quiz = await load({
      ..._inProgress,
      'questions': [
        'broken',
        {'id': 1, 'type': 'multiple_choice', 'prompt': 'No options'},
        {'id': 2, 'type': 'drawing', 'prompt': 'Unknown type'},
        {
          'id': 3,
          'type': 'multiple_choice',
          'prompt': 'Pick',
          'options': ['a'],
          'answer': 5,
        },
      ],
    });
    expect(quiz.questions.single.id, 3);
    expect(quiz.answers, isEmpty);
  });

  test('an unknown answer from the server is a failure', () async {
    for (final data in [
      null,
      <String, Object?>{'status': 'paused'},
    ]) {
      api.response = {'success': true, 'data': data};
      final result = await repository.load(7);
      expect(result.getErrorOrThrow().message, 'quiz_load_failed');
    }
  });

  test('actions go to their endpoints', () async {
    await repository.start(7);
    expect(api.call, 'POST /talent/application/7/quiz/start');

    // Zero is a number, not "0"; null clears.
    await repository.saveAnswers(7, {12: 0, 18: 'Use a key.', 20: null});
    expect(api.call, 'PATCH /talent/application/7/quiz/answers');
    expect(api.body, {
      'answers': [
        {'question_id': 12, 'value': 0},
        {'question_id': 18, 'value': 'Use a key.'},
        {'question_id': 20, 'value': null},
      ],
    });

    await repository.submit(7, {});
    expect(api.call, 'POST /talent/application/7/quiz/submit');
    expect(api.body, isNull, reason: 'the saved answers are kept');
    await repository.submit(7, {12: 1});
    expect(api.body, {
      'answers': [
        {'question_id': 12, 'value': 1},
      ],
    });

    api.failure = const ServerFailure(message: 'Closed.', statusCode: 409);
    final closed = await repository.saveAnswers(7, {12: 1});
    expect(closed.getErrorOrThrow().statusCode, 409);
  });
}
