import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/resources/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../domain/entities/application_quiz.dart';
import '../../domain/repositories/quiz_repository.dart';
import '../cubit/quiz_cubit.dart';
import '../widgets/quiz_intro.dart';
import '../widgets/quiz_parts.dart';
import '../widgets/quiz_progress_header.dart';
import '../widgets/quiz_question_page.dart';
import '../widgets/quiz_review_page.dart';
import '../widgets/quiz_skeleton.dart';

/// The talent's quiz from its rules to its end. There is no Figma design for
/// it: the pages follow the talent home's style.
class QuizView extends StatelessWidget {
  const QuizView({
    super.key,
    required this.repository,
    required this.applicationId,
  });
  final QuizRepository repository;
  final int applicationId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => QuizCubit(repository, applicationId)..load(),
    child: BlocConsumer<QuizCubit, QuizState>(
      listenWhen: (before, now) => now.actionFailure != null,
      listener: (context, state) {
        final message = state.actionFailure!.message;
        showAppToast(
          context,
          message.startsWith('quiz_') ? message.tr(context: context) : message,
          type: ToastType.error,
        );
      },
      builder: (context, state) {
        final open =
            state.quiz?.status == QuizStatus.inProgress && !state.timeUp;
        return PopScope(
          canPop: !open,
          onPopInvokedWithResult: (popped, _) {
            if (!popped) _confirmLeave(context);
          },
          child: Scaffold(
            backgroundColor: open ? Colors.white : AppColors.background,
            appBar: open
                ? null
                : AppBar(
                    backgroundColor: Colors.white,
                    surfaceTintColor: Colors.white,
                    centerTitle: true,
                    leading: BackButton(onPressed: () => _leave(context)),
                    title: Text(
                      'quiz_title'.tr(context: context),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
            body: SafeArea(child: _page(context, state)),
          ),
        );
      },
    ),
  );

  Widget _page(BuildContext context, QuizState state) {
    final cubit = context.read<QuizCubit>();
    final quiz = state.quiz;
    if (quiz == null) {
      if (state.failure == null) return const QuizSkeleton();
      return QuizMessage(
        icon: Icons.cloud_off_outlined,
        color: AppColors.neutral500,
        background: AppColors.neutral100,
        title: 'quiz_load_failed'.tr(context: context),
        message: 'quiz_load_failed_message'.tr(context: context),
        button: 'home_try_again'.tr(context: context),
        isLoading: state.loading,
        onPressed: cubit.load,
      );
    }
    return switch (quiz.status) {
      QuizStatus.notStarted => QuizIntro(
        quiz: quiz,
        busy: state.busy,
        onStart: cubit.start,
      ),
      QuizStatus.inProgress when state.timeUp => QuizMessage(
        icon: Icons.timer_off_outlined,
        color: AppColors.amber700,
        background: AppColors.amber50,
        title: 'quiz_expired_title'.tr(context: context),
        message: 'quiz_closing_message'.tr(context: context),
        button: 'quiz_refresh'.tr(context: context),
        isLoading: state.loading,
        onPressed: cubit.load,
      ),
      QuizStatus.inProgress => _attempt(context, state, quiz),
      QuizStatus.submitted => QuizMessage(
        icon: Icons.check_circle_outline,
        color: AppColors.green600,
        background: AppColors.green50,
        title: 'quiz_submitted_title'.tr(context: context),
        message: 'quiz_submitted_message'.tr(context: context),
        button: 'quiz_back_home'.tr(context: context),
        onPressed: () => _leave(context),
      ),
      QuizStatus.expired => QuizMessage(
        icon: Icons.timer_off_outlined,
        color: AppColors.amber700,
        background: AppColors.amber50,
        title: 'quiz_expired_title'.tr(context: context),
        message: 'quiz_expired_message'.tr(context: context),
        note: 'quiz_expired_support'.tr(context: context),
        button: 'quiz_back_home'.tr(context: context),
        onPressed: () => _leave(context),
      ),
    };
  }

  Widget _attempt(BuildContext context, QuizState state, ApplicationQuiz quiz) {
    final cubit = context.read<QuizCubit>();
    final questions = quiz.questions;
    return Column(
      children: [
        QuizProgressHeader(
          state: state,
          onLeave: () => _confirmLeave(context),
          onRetrySave: cubit.saveNow,
        ),
        Expanded(
          child: state.index < questions.length
              ? QuizQuestionPage(
                  // A new page per question: its own scroll and text field.
                  key: ValueKey(questions[state.index].id),
                  question: questions[state.index],
                  index: state.index,
                  count: questions.length,
                  answer: state.answers[questions[state.index].id],
                  onAnswer: (value) =>
                      cubit.answer(questions[state.index].id, value),
                  onGoTo: cubit.goTo,
                )
              : QuizReviewPage(
                  questions: questions,
                  answers: state.answers,
                  busy: state.busy,
                  onGoTo: cubit.goTo,
                  onSubmit: cubit.submit,
                ),
        ),
      ],
    );
  }

  Future<void> _confirmLeave(BuildContext context) async {
    unawaited(context.read<QuizCubit>().saveNow());
    final leave = await confirmQuizAction(
      context,
      titleKey: 'quiz_leave_title',
      message: 'quiz_leave_message'.tr(context: context),
      confirmKey: 'quiz_leave',
      cancelKey: 'quiz_keep_working',
      stayFirst: true,
    );
    if (leave && context.mounted) _leave(context);
  }

  /// Back to the home; a link can open this page alone.
  void _leave(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRouter.home);
}
