import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../../../core/widgets/spaced_column.dart';
import '../../../application_quiz/presentation/preview/open_preview_quiz.dart';
import '../profile_copy.dart';
import 'profile_setup_header.dart';

/// Final step: profile saved (live) or submitted (offline preview).
class ProfileSetupConfirmation extends StatelessWidget {
  const ProfileSetupConfirmation({
    super.key,
    required this.connected,
    required this.onBack,
    this.quiz = false,
  });
  final bool connected;

  /// The talent's quiz comes next: offers it here, before the home. Never
  /// opened by itself, because its one attempt is timed.
  final bool quiz;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        left: 16,
        right: 16,
        bottom: 24,
        child: quiz
            ? SpacedColumn(
                gap: 12,
                children: [
                  DefaultButton.compact(
                    text: 'quiz_banner_button'.tr(context: context),
                    onPressed: () => openPreviewQuiz(context),
                  ),
                  DefaultButton.compact(
                    isOutlined: true,
                    text: 'quiz_later'.tr(context: context),
                    onPressed: () =>
                        context.go(AppRouter.homePreview(quiz: true)),
                  ),
                ],
              )
            : DefaultButton.compact(
                text: pc(context, connected ? 'Go to Home' : 'Preview Home'),
                onPressed: () => context.go(
                  connected ? AppRouter.home : AppRouter.homePreview(),
                ),
              ),
      ),
      Padding(
        padding: const EdgeInsets.all(16),
        child: ProfileSetupHeader(showBack: false, onBack: onBack),
      ),
      Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.blueSoft,
                ),
                child: const Center(
                  child: QaderAsset(
                    'profile_success',
                    width: 44.8,
                    height: 44.8,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                pc(
                  context,
                  connected ? 'Profile Saved!' : 'Profile Submitted!',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  height: 32 / 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                quiz
                    ? 'quiz_profile_submitted'.tr(context: context)
                    : pc(
                        context,
                        connected
                            ? 'Your profile information has been saved successfully.'
                            : "Your talent profile has been submitted successfully, We'll review it and get back to you shortly.",
                      ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  height: 20 / 14,
                  color: AppColors.neutral500,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
