import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/widgets/app_home_header.dart';
import '../../../../core/widgets/client_drawer.dart';
import '../../../../core/widgets/client_page.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/locale_change_listener.dart';
import '../../../../core/widgets/skeleton.dart';

/// Page of the hiring screens: the client header, drawer and support button.
class HiringPage extends StatelessWidget {
  const HiringPage({
    super.key,
    required this.workspaceId,
    required this.preview,
    required this.onLocaleChanged,
    required this.child,
  });
  final String workspaceId;
  final bool preview;
  final VoidCallback onLocaleChanged;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClientPage(
    fab: ClientSupportButton(workspaceId: workspaceId, preview: preview),
    drawer: ClientDrawer(workspaceId: workspaceId, preview: preview),
    child: LocaleChangeListener(
      onChanged: onLocaleChanged,
      child: Column(
        children: [
          const SizedBox(height: 4),
          AppHomeHeader(workspaceId: workspaceId),
          Expanded(child: child),
        ],
      ),
    ),
  );
}

/// The content when loaded, a retry on failure, cards of shimmer meanwhile.
class HiringBody<T> extends StatelessWidget {
  const HiringBody({
    super.key,
    required this.data,
    required this.failure,
    required this.onRetry,
    required this.builder,
  });
  final T? data;
  final Failure? failure;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    if (data case final data?) return builder(data);
    if (failure case final failure?) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                failure.message.startsWith('hiring_')
                    ? failure.message.tr(context: context)
                    : failure.message,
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
    return const HiringSkeleton();
  }
}

/// Cards in the shape of the hiring screens while they load.
class HiringSkeleton extends StatelessWidget {
  const HiringSkeleton({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    physics: const NeverScrollableScrollPhysics(),
    children: const [
      Shimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: 200, height: 24),
            SizedBox(height: 8),
            SkeletonBox(height: 14),
            SizedBox(height: 16),
            SkeletonCard(
              padding: EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    SkeletonBox.circle(size: 32),
                    SizedBox(width: 10),
                    Expanded(child: SkeletonBox(height: 16)),
                  ],
                ),
                SkeletonBox(width: 180),
                SkeletonBox(height: 40, radius: 8),
                SkeletonBox(height: 40, radius: 8),
              ],
            ),
            SizedBox(height: 16),
            SkeletonCard(
              padding: EdgeInsets.all(16),
              children: [
                SkeletonBox(width: 140, height: 18),
                SkeletonBox(height: 14),
                SkeletonBox(height: 14),
                SkeletonBox(width: 220, height: 14),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}
