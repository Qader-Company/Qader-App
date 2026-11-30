import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/qader_design.dart';

/// Our own failures are translation keys; the server's come translated.
String marketplaceMessage(BuildContext context, Failure failure) =>
    failure.message.startsWith('marketplace_')
    ? failure.message.tr(context: context)
    : failure.message;

void showMarketplaceFailure(BuildContext context, Failure failure) =>
    showAppToast(
      context,
      marketplaceMessage(context, failure),
      type: ToastType.error,
    );

/// A failed load with a retry button.
class MarketplaceFailure extends StatelessWidget {
  const MarketplaceFailure({
    super.key,
    required this.failure,
    required this.onRetry,
  });
  final Failure failure;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            marketplaceMessage(context, failure),
            textAlign: TextAlign.center,
          ),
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

/// "No talents found".
class MarketplaceEmpty extends StatelessWidget {
  const MarketplaceEmpty({super.key});
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search, size: 40, color: QaderDesign.primary),
          const SizedBox(height: 20),
          Text(
            'marketplace_empty_title'.tr(context: context),
            style: const TextStyle(
              fontSize: 16,
              height: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'marketplace_empty_hint'.tr(context: context),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              height: 1.5,
              color: AppColors.neutral500,
            ),
          ),
        ],
      ),
    ),
  );
}
