import 'package:flutter/material.dart';
import '../../../../core/widgets/skeleton.dart';

/// One talent card while it loads.
class MarketplaceCardSkeleton extends StatelessWidget {
  const MarketplaceCardSkeleton({super.key});
  @override
  Widget build(BuildContext context) => const Shimmer(
    child: SkeletonCard(
      padding: EdgeInsets.all(16),
      children: [
        Row(
          children: [
            SkeletonBox.circle(size: 32),
            SizedBox(width: 10),
            Expanded(child: SkeletonBox(height: 16)),
            SizedBox(width: 80),
          ],
        ),
        SkeletonBox(width: 140),
        SkeletonBox(width: 120, height: 20, radius: 10),
        SkeletonBox(width: 182, height: 48, radius: 4),
        SkeletonBox(width: 220, height: 24, radius: 4),
        SkeletonBox(height: 36, radius: 8),
      ],
    ),
  );
}

/// The profile while it loads.
class MarketplaceProfileSkeleton extends StatelessWidget {
  const MarketplaceProfileSkeleton({super.key});
  @override
  Widget build(BuildContext context) => Shimmer(
    child: Column(
      children: [
        const SkeletonCard(
          padding: EdgeInsets.all(16),
          children: [
            Row(
              children: [
                SkeletonBox.circle(size: 64),
                SizedBox(width: 12),
                Expanded(child: SkeletonBox(height: 18)),
              ],
            ),
            SkeletonBox(width: 260, height: 36),
            SkeletonBox(width: 240, height: 36),
          ],
        ),
        for (var i = 0; i < 2; i++) ...[
          const SizedBox(height: 24),
          const SkeletonCard(
            padding: EdgeInsets.all(16),
            children: [
              SkeletonBox(width: 160, height: 18),
              SkeletonBox(),
              SkeletonBox(),
              SkeletonBox(width: 220),
            ],
          ),
        ],
      ],
    ),
  );
}
