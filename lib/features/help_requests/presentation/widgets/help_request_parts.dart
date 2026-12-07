import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../domain/entities/help_request_options.dart';

/// Field text of the assistance form (Figma: 14 px in 40 px fields).
const helpFieldText = TextStyle(
  fontSize: 14,
  height: 20 / 14,
  letterSpacing: 0,
  color: QaderDesign.ink,
);
const helpFieldHint = TextStyle(
  fontSize: 14,
  height: 20 / 14,
  letterSpacing: 0,
  color: AppColors.neutral500,
);
const helpFieldPadding = EdgeInsets.symmetric(horizontal: 14, vertical: 10);

/// A question above its field.
class HelpRequestLabel extends StatelessWidget {
  const HelpRequestLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 14,
      height: 1.5,
      fontWeight: FontWeight.w500,
      color: QaderDesign.ink,
    ),
  );
}

/// "Email" or "Whatsapp" as radio buttons.
class HelpContactChoice extends StatelessWidget {
  const HelpContactChoice({
    super.key,
    required this.value,
    required this.onChanged,
  });
  final HelpContact value;
  final ValueChanged<HelpContact> onChanged;

  @override
  Widget build(BuildContext context) => RadioGroup<HelpContact>(
    groupValue: value,
    onChanged: (via) {
      if (via != null) onChanged(via);
    },
    child: Row(
      children: [
        for (final via in HelpContact.values)
          InkWell(
            onTap: () => onChanged(via),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Radio<HelpContact>(
                    value: via,
                    activeColor: QaderDesign.primary,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                  Text(
                    'help_request_via_${via.name}'.tr(context: context),
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: QaderDesign.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

/// "Request Submitted Successfully": closes with a tap outside it.
Future<void> showHelpRequestSent(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => Dialog(
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 24, 12, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.green500,
            child: Icon(Icons.check, size: 32, color: Colors.white),
          ),
          const SizedBox(height: 24),
          Text(
            'help_request_sent_title'.tr(context: context),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              height: 1.5,
              fontWeight: FontWeight.w600,
              color: QaderDesign.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'help_request_sent_body'.tr(context: context),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              height: 1.5,
              color: AppColors.neutral600,
            ),
          ),
        ],
      ),
    ),
  ),
);

/// The form's shape while its choices load.
class HelpRequestSkeleton extends StatelessWidget {
  const HelpRequestSkeleton({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(16),
    child: Shimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: 240, height: 24),
          SizedBox(height: 8),
          SkeletonBox(height: 14),
          SizedBox(height: 24),
          SkeletonBox(width: 220, height: 16),
          SizedBox(height: 8),
          SkeletonBox(height: 40, radius: 8),
          SizedBox(height: 24),
          SkeletonBox(width: 220, height: 16),
          SizedBox(height: 8),
          SkeletonBox(width: 180, height: 20),
          SizedBox(height: 8),
          SkeletonBox(height: 40, radius: 8),
        ],
      ),
    ),
  );
}

/// The message of a failed load, with a retry.
class HelpRequestFailure extends StatelessWidget {
  const HelpRequestFailure({
    super.key,
    required this.message,
    required this.onRetry,
  });
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          DefaultButton.compact(
            text: 'auth_retry'.tr(context: context),
            onPressed: onRetry,
          ),
        ],
      ),
    ),
  );
}
