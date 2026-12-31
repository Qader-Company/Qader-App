import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/resources/app_colors.dart';
import '../cubit/quiz_cubit.dart';
import 'quiz_timer.dart';

/// Above every question: leave, time left, progress and whether the answers
/// are saved.
class QuizProgressHeader extends StatelessWidget {
  const QuizProgressHeader({
    super.key,
    required this.state,
    required this.onLeave,
    required this.onRetrySave,
  });
  final QuizState state;
  final VoidCallback onLeave, onRetrySave;

  @override
  Widget build(BuildContext context) {
    final quiz = state.quiz!;
    final count = quiz.questions.length;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: onLeave,
                icon: const Icon(Icons.close, color: AppColors.textPrimary),
              ),
              Expanded(
                child: Text(
                  state.index < count
                      ? 'quiz_question_of'.tr(
                          context: context,
                          namedArgs: {
                            'number': '${state.index + 1}',
                            'count': '$count',
                          },
                        )
                      : 'quiz_title'.tr(context: context),
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (quiz.expiresAt case final expiresAt?)
                QuizTimer(expiresAt: expiresAt),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8),
            child: Column(
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(
                    end: count == 0 ? 0 : state.answeredCount / count,
                  ),
                  duration: const Duration(milliseconds: 250),
                  builder: (context, value, _) => LinearProgressIndicator(
                    value: value,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                    color: AppColors.primary,
                    backgroundColor: AppColors.neutral200,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'quiz_answered_of'.tr(
                          context: context,
                          namedArgs: {
                            'number': '${state.answeredCount}',
                            'count': '$count',
                          },
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                    _SaveStatus(state.saveStatus, onRetry: onRetrySave),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SaveStatus extends StatelessWidget {
  const _SaveStatus(this.status, {required this.onRetry});
  final QuizSaveStatus status;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final (icon, color, key) = switch (status) {
      QuizSaveStatus.idle => (null, AppColors.textMuted, null),
      QuizSaveStatus.saving => (
        Icons.cloud_upload_outlined,
        AppColors.textMuted,
        'quiz_saving',
      ),
      QuizSaveStatus.saved => (
        Icons.cloud_done_outlined,
        AppColors.green700,
        'quiz_saved',
      ),
      QuizSaveStatus.failed => (
        Icons.cloud_off_outlined,
        AppColors.red600,
        'quiz_not_saved',
      ),
    };
    if (key == null) return const SizedBox(height: 18);
    return Semantics(
      liveRegion: true,
      button: status == QuizSaveStatus.failed,
      child: InkWell(
        onTap: status == QuizSaveStatus.failed ? onRetry : null,
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              key.tr(context: context),
              style: TextStyle(fontSize: 12, height: 1.5, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
