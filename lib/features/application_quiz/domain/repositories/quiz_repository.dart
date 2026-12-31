import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../entities/application_quiz.dart';

/// The quiz of one talent application (`/talent/application/{id}/quiz`).
abstract class QuizRepository {
  Future<Either<Failure, ApplicationQuiz>> load(int applicationId);

  /// `POST …/start`: the time limit runs from here.
  Future<Either<Failure, void>> start(int applicationId);

  /// `PATCH …/answers`. A `null` value clears the answer.
  Future<Either<Failure, void>> saveAnswers(
    int applicationId,
    Map<int, Object?> answers,
  );

  /// `POST …/submit`. Saved answers are kept; [answers] are the ones not
  /// saved yet.
  Future<Either<Failure, void>> submit(
    int applicationId,
    Map<int, Object?> answers,
  );
}
