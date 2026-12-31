import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../../core/widgets/default_button.dart';
import '../../../../../core/widgets/qader_design.dart';
import '../../../../application_quiz/presentation/widgets/quiz_timer.dart';

/// Replaces the "Under Review" banner while the application waits for the
/// talent's quiz (`screen_state: quiz_required`).
class QuizRequiredBanner extends StatelessWidget {
  const QuizRequiredBanner({
    super.key,
    required this.name,
    required this.onOpen,
    this.expiresAt,
    this.message,
  });
  final String name;

  /// The backend's invitation; the app's own words without it.
  final String? message;

  /// Set while an attempt is open: the talent left it and its time runs on.
  final DateTime? expiresAt;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.primaryNavy, QaderDesign.primary, QaderDesign.blue],
        stops: [0, .6, 1],
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'hello'.tr(context: context)),
              TextSpan(
                text: name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          style: const TextStyle(
            fontSize: 12,
            height: 1.5,
            color: Colors.white,
          ),
        ),
        if (expiresAt case final expiresAt?) ...[
          const SizedBox(height: 12),
          QuizTimer(expiresAt: expiresAt),
        ],
        const SizedBox(height: 8),
        Text(
          (expiresAt == null ? 'quiz_banner_title' : 'quiz_open_title').tr(
            context: context,
          ),
          style: const TextStyle(
            fontSize: 16,
            height: 1.5,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          expiresAt != null
              ? 'quiz_open_message'.tr(context: context)
              : message ?? 'quiz_banner_message'.tr(context: context),
          style: const TextStyle(
            fontSize: 12,
            height: 1.5,
            color: AppColors.white80,
          ),
        ),
        const SizedBox(height: 16),
        DefaultButton.compact(
          height: 44,
          color: Colors.white,
          textColor: AppColors.primary,
          text: (expiresAt == null ? 'quiz_banner_button' : 'quiz_open_button')
              .tr(context: context),
          onPressed: onOpen,
        ),
      ],
    ),
  );
}
