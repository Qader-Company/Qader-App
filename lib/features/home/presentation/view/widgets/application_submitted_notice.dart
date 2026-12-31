import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../../core/widgets/qader_design.dart';
import '../../../domain/entities/talent_application.dart';

/// The "Under Review" notice: the backend's `status_message` when there is
/// one (its `type` picks the color), else the design's "submitted" text.
class ApplicationSubmittedNotice extends StatelessWidget {
  const ApplicationSubmittedNotice({super.key, this.message});
  final StatusMessage? message;
  @override
  Widget build(BuildContext context) {
    final message = this.message;
    final (fill, icon) = switch (message?.type) {
      null || 'success' => (AppColors.green100, 'success'),
      'warning' => (AppColors.yellow50, 'success'),
      'error' || 'danger' => (AppColors.red100, 'status_cancel'),
      _ => (AppColors.paleBlue, 'success'),
    };
    const strong = TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w500,
    );
    final title = message == null
        ? 'submitted_notice'.tr(context: context)
        : message.title ?? message.message;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: Center(child: QaderAsset(icon, width: 21.5, height: 21.5)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: strong),
                if (message?.title != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    message!.message,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: AppColors.neutral600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
