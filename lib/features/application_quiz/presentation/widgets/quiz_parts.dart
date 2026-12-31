import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../../../core/widgets/spaced_column.dart';

const quizButtonText = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w600,
  letterSpacing: 0,
);

/// Scrolling [children] with the page's [actions] fixed at the bottom.
class QuizPageBody extends StatelessWidget {
  const QuizPageBody({
    super.key,
    required this.children,
    required this.actions,
    this.gap = 16,
  });
  final List<Widget> children;
  final Widget actions;
  final double gap;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: SpacedColumn(gap: gap, children: children),
            ),
          ),
        ),
      ),
      DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.neutral200)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: actions,
            ),
          ),
        ),
      ),
    ],
  );
}

/// White card with a light border.
class QuizCard extends StatelessWidget {
  const QuizCard({super.key, required this.children, this.gap = 16});
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.neutral200),
    ),
    child: SpacedColumn(gap: gap, children: children),
  );
}

/// A centered icon, title and message with one button: the end of the quiz,
/// time running out and loading errors.
class QuizMessage extends StatelessWidget {
  const QuizMessage({
    super.key,
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.message,
    required this.button,
    required this.onPressed,
    this.note,
    this.isLoading = false,
  });
  final IconData icon;
  final Color color, background;

  /// Already translated, like [message] and [button].
  final String title, message, button;

  /// A smaller line under the button.
  final String? note;
  final VoidCallback onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: background,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 48, color: color),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                height: 1.4,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 32),
            DefaultButton.compact(
              height: 52,
              textStyle: quizButtonText,
              text: button,
              isLoading: isLoading,
              onPressed: onPressed,
            ),
            if (note case final note?) ...[
              const SizedBox(height: 16),
              Text(
                note,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.6,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Asks before leaving or submitting; true when confirmed. [stayFirst] makes
/// staying the main button.
Future<bool> confirmQuizAction(
  BuildContext context, {
  required String titleKey,
  required String message,
  required String confirmKey,
  required String cancelKey,
  bool stayFirst = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: SpacedColumn(
              gap: 12,
              children: [
                Text(
                  titleKey.tr(context: context),
                  style: const TextStyle(
                    fontSize: 18,
                    height: 28 / 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                for (final confirm in [!stayFirst, stayFirst])
                  DefaultButton.compact(
                    height: 48,
                    isOutlined: confirm == stayFirst,
                    text: (confirm ? confirmKey : cancelKey).tr(
                      context: context,
                    ),
                    onPressed: () => Navigator.pop(context, confirm),
                  ),
              ],
            ),
          ),
        ),
      ),
    ) ??
    false;
