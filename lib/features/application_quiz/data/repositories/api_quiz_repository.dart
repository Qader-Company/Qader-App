import '../../../../core/network/api_consumer.dart';
import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/application_quiz.dart';
import '../../domain/repositories/quiz_repository.dart';
import 'quiz_json.dart';

class ApiQuizRepository implements QuizRepository {
  const ApiQuizRepository(this._api);
  final ApiConsumer _api;

  static String quizPath(int applicationId) =>
      '/talent/application/$applicationId/quiz';

  @override
  Future<Either<Failure, ApplicationQuiz>> load(int applicationId) async {
    final result = await _api.get<Object?>(
      quizPath(applicationId),
      fromJson: (raw) => raw,
    );
    return result.fold(Left.new, (raw) {
      final quiz = raw is Map && raw['success'] == true
          ? QuizJson.quiz(raw['data'])
          : null;
      return quiz == null
          ? const Left(ServerFailure(message: 'quiz_load_failed'))
          : Right(quiz);
    });
  }

  @override
  Future<Either<Failure, void>> start(int applicationId) async => _done(
    await _api.post<Object?>(
      '${quizPath(applicationId)}/start',
      fromJson: (raw) => raw,
    ),
  );

  @override
  Future<Either<Failure, void>> saveAnswers(
    int applicationId,
    Map<int, Object?> answers,
  ) async => _done(
    await _api.patch<Object?>(
      '${quizPath(applicationId)}/answers',
      data: _body(answers),
      fromJson: (raw) => raw,
    ),
  );

  @override
  Future<Either<Failure, void>> submit(
    int applicationId,
    Map<int, Object?> answers,
  ) async => _done(
    await _api.post<Object?>(
      '${quizPath(applicationId)}/submit',
      data: answers.isEmpty ? null : _body(answers),
      contentType: answers.isEmpty ? null : 'application/json',
      fromJson: (raw) => raw,
    ),
  );

  /// A choice goes as a JSON number, a text as a string, `null` clears.
  static Map<String, Object> _body(Map<int, Object?> answers) => {
    'answers': [
      for (final MapEntry(:key, :value) in answers.entries)
        {'question_id': key, 'value': value},
    ],
  };

  static Either<Failure, void> _done(Either<Failure, Object?> result) =>
      result.fold(
        Left.new,
        (raw) => raw is Map && raw['success'] == true
            ? const Right(null)
            : const Left(ServerFailure(message: 'quiz_action_failed')),
      );
}
