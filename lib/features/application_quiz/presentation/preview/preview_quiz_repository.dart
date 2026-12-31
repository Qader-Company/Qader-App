import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/application_quiz.dart';
import '../../domain/repositories/quiz_repository.dart';

/// A sample quiz that behaves like the backend's, for the preview routes.
class PreviewQuizRepository implements QuizRepository {
  PreviewQuizRepository({
    QuizStatus status = QuizStatus.notStarted,
    this.duration = const Duration(minutes: 30),
  }) : _status = status {
    if (status == QuizStatus.inProgress) _begin();
  }

  final Duration duration;
  QuizStatus _status;
  DateTime? _expiresAt;

  /// The end of the attempt, once started.
  DateTime? get expiresAt => _expiresAt;
  final _answers = <int, Object>{};

  static const _questions = [
    QuizQuestion(
      id: 1,
      type: QuizQuestionType.multipleChoice,
      prompt: 'Which widget rebuilds only when the selected value changes?',
      options: ['BlocBuilder', 'BlocSelector', 'BlocListener', 'BlocProvider'],
    ),
    QuizQuestion(
      id: 2,
      type: QuizQuestionType.multipleChoice,
      prompt: 'What does the "const" keyword give a Flutter widget?',
      options: [
        'It can be reused without rebuilding',
        'It becomes private',
        'It loads its data faster from the network',
      ],
    ),
    QuizQuestion(
      id: 3,
      type: QuizQuestionType.text,
      prompt: 'Describe a hard bug you solved and how you found its cause.',
    ),
    QuizQuestion(
      id: 4,
      type: QuizQuestionType.multipleChoice,
      prompt: 'Where should access tokens be stored on a phone?',
      options: ['Shared preferences', 'Secure storage', 'A local text file'],
    ),
    QuizQuestion(
      id: 5,
      type: QuizQuestionType.text,
      prompt: 'How do you keep a long list smooth while scrolling?',
    ),
  ];

  void _begin() {
    _status = QuizStatus.inProgress;
    _expiresAt = DateTime.now().add(duration);
  }

  @override
  Future<Either<Failure, ApplicationQuiz>> load(int applicationId) async {
    if (_status == QuizStatus.inProgress &&
        !_expiresAt!.isAfter(DateTime.now())) {
      _status = QuizStatus.expired;
    }
    return Right(
      ApplicationQuiz(
        status: _status,
        questions: _status == QuizStatus.inProgress ? _questions : const [],
        answers: Map.of(_answers),
        questionCount: _questions.length,
        duration: duration,
        expiresAt: _expiresAt,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> start(int applicationId) async {
    _begin();
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> saveAnswers(
    int applicationId,
    Map<int, Object?> answers,
  ) async {
    for (final MapEntry(:key, :value) in answers.entries) {
      value == null ? _answers.remove(key) : _answers[key] = value;
    }
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> submit(
    int applicationId,
    Map<int, Object?> answers,
  ) async {
    await saveAnswers(applicationId, answers);
    _status = QuizStatus.submitted;
    return const Right(null);
  }
}
