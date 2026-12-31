import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/application_quiz.dart';
import 'quiz_parts.dart';

/// Every question at a glance before submitting; a number opens its question.
class QuizReviewPage extends StatelessWidget {
  const QuizReviewPage({
    super.key,
    required this.questions,
    required this.answers,
    required this.busy,
    required this.onGoTo,
    required this.onSubmit,
  });
  final List<QuizQuestion> questions;
  final Map<int, Object> answers;
  final bool busy;
  final ValueChanged<int> onGoTo;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final missing = questions.where((q) => !answers.containsKey(q.id)).length;
    return QuizPageBody(
      actions: Row(
        children: [
          Expanded(
            child: DefaultButton.compact(
              height: 52,
              isOutlined: true,
              textStyle: quizButtonText,
              text: 'quiz_previous'.tr(context: context),
              onPressed: busy ? null : () => onGoTo(questions.length - 1),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: DefaultButton.compact(
              height: 52,
              textStyle: quizButtonText,
              text: 'quiz_submit'.tr(context: context),
              isLoading: busy,
              onPressed: () => _confirm(context, missing),
            ),
          ),
        ],
      ),
      children: [
        Text(
          'quiz_review_answers'.tr(context: context),
          style: const TextStyle(
            fontSize: 20,
            height: 1.4,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        _Notice(missing: missing),
        QuizCard(
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final (i, question) in questions.indexed)
                  _Number(
                    number: i + 1,
                    answered: answers.containsKey(question.id),
                    onTap: busy ? null : () => onGoTo(i),
                  ),
              ],
            ),
            const Row(
              children: [
                _Legend(AppColors.primary, 'quiz_answered'),
                SizedBox(width: 20),
                _Legend(AppColors.amber500, 'quiz_not_answered'),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _confirm(BuildContext context, int missing) async {
    final confirmed = await confirmQuizAction(
      context,
      titleKey: 'quiz_submit_title',
      message: missing == 0
          ? 'quiz_submit_message'.tr(context: context)
          : 'quiz_submit_missing'.tr(
              context: context,
              namedArgs: {'count': '$missing'},
            ),
      confirmKey: 'quiz_submit',
      cancelKey: 'quiz_keep_working',
    );
    if (confirmed) onSubmit();
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.missing});
  final int missing;

  @override
  Widget build(BuildContext context) {
    final done = missing == 0;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: done ? AppColors.green50 : AppColors.amber50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle_outline : Icons.error_outline,
            size: 22,
            color: done ? AppColors.green700 : AppColors.amber700,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              done
                  ? 'quiz_all_answered'.tr(context: context)
                  : 'quiz_unanswered_count'.tr(
                      context: context,
                      namedArgs: {'count': '$missing'},
                    ),
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppColors.textBody,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Number extends StatelessWidget {
  const _Number({
    required this.number,
    required this.answered,
    required this.onTap,
  });
  final int number;
  final bool answered;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: (answered ? 'quiz_answered' : 'quiz_not_answered').tr(
      context: context,
    ),
    child: Material(
      color: answered ? AppColors.primary : AppColors.amber50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: answered ? AppColors.primary : AppColors.amber500,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: Text(
              '$number',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: answered ? Colors.white : AppColors.amber700,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Legend extends StatelessWidget {
  const _Legend(this.color, this.labelKey);
  final Color color;
  final String labelKey;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 6),
      Text(
        labelKey.tr(context: context),
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
    ],
  );
}
