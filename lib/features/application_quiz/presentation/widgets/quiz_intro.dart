import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/application_quiz.dart';
import 'quiz_parts.dart';

/// What the quiz is and its rules, before the time starts.
class QuizIntro extends StatelessWidget {
  const QuizIntro({
    super.key,
    required this.quiz,
    required this.busy,
    required this.onStart,
  });
  final ApplicationQuiz quiz;
  final bool busy;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => QuizPageBody(
    actions: DefaultButton.compact(
      height: 52,
      textStyle: quizButtonText,
      text: 'quiz_start'.tr(context: context),
      isLoading: busy,
      onPressed: onStart,
    ),
    children: [
      const _Hero(),
      Row(
        spacing: 8,
        children: [
          if (quiz.totalQuestions case final count?)
            _Fact(Icons.quiz_outlined, '$count', 'quiz_fact_questions'),
          if (quiz.duration case final duration?)
            _Fact(
              Icons.timer_outlined,
              '${duration.inMinutes}',
              'quiz_fact_minutes',
            ),
          const _Fact(Icons.looks_one_outlined, '1', 'quiz_fact_attempt'),
        ],
      ),
      QuizCard(
        children: [
          Text(
            'quiz_before_you_start'.tr(context: context),
            style: const TextStyle(
              fontSize: 16,
              height: 1.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          for (final (icon, key) in const [
            (Icons.wifi_rounded, 'quiz_rule_ready'),
            (Icons.hourglass_bottom_rounded, 'quiz_rule_timer'),
            (Icons.cloud_done_outlined, 'quiz_rule_saved'),
            (Icons.flag_outlined, 'quiz_rule_time_up'),
          ])
            _Rule(icon, key),
        ],
      ),
    ],
  );
}

class _Hero extends StatelessWidget {
  const _Hero();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.primaryNavy, AppColors.primary, AppColors.blue],
        stops: [0, .6, 1],
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.fact_check_outlined,
            size: 26,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'quiz_intro_title'.tr(context: context),
          style: const TextStyle(
            fontSize: 20,
            height: 1.4,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'quiz_intro_message'.tr(context: context),
          style: const TextStyle(
            fontSize: 14,
            height: 1.6,
            color: AppColors.white80,
          ),
        ),
      ],
    ),
  );
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.value, this.labelKey);
  final IconData icon;
  final String value, labelKey;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: AppColors.blue),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              height: 1.4,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              labelKey.tr(context: context),
              style: const TextStyle(
                fontSize: 12,
                height: 1.5,
                color: AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Rule extends StatelessWidget {
  const _Rule(this.icon, this.textKey);
  final IconData icon;
  final String textKey;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.blueSoft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: AppColors.primary),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          textKey.tr(context: context),
          style: const TextStyle(
            fontSize: 14,
            height: 1.5,
            color: AppColors.textBody,
          ),
        ),
      ),
    ],
  );
}
