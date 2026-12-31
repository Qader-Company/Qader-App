import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/network/either.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/entities/application_quiz.dart';
import 'preview_quiz_repository.dart';

/// Opens the sample quiz, then the preview home that follows from it: the
/// review once it has ended, else the invitation. An open attempt goes along,
/// so the home shows its time and can continue it.
Future<void> openPreviewQuiz(
  BuildContext context, {
  PreviewQuizRepository? attempt,
}) async {
  final repository = attempt ?? PreviewQuizRepository();
  await context.push(AppRouter.quizOf(0, preview: true), extra: repository);
  final quiz = (await repository.load(0)).getOrThrow();
  if (!context.mounted) return;
  switch (quiz.status) {
    case QuizStatus.notStarted:
      context.go(AppRouter.homePreview(quiz: true));
    case QuizStatus.inProgress:
      context.go(AppRouter.homePreview(quiz: true), extra: repository);
    case QuizStatus.submitted || QuizStatus.expired:
      context.go(AppRouter.homePreview());
  }
}
