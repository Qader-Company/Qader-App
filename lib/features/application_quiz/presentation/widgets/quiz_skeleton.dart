import 'package:flutter/material.dart';
import '../../../../core/widgets/skeleton.dart';

/// Placeholder of the quiz's first page while it loads.
class QuizSkeleton extends StatelessWidget {
  const QuizSkeleton({super.key});
  @override
  Widget build(BuildContext context) => const SingleChildScrollView(
    padding: EdgeInsets.all(16),
    child: Shimmer(
      child: Column(
        children: [
          SkeletonBox(height: 176, radius: 20),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: SkeletonBox(height: 92, radius: 16)),
              SizedBox(width: 8),
              Expanded(child: SkeletonBox(height: 92, radius: 16)),
              SizedBox(width: 8),
              Expanded(child: SkeletonBox(height: 92, radius: 16)),
            ],
          ),
          SizedBox(height: 16),
          SkeletonCard(
            padding: EdgeInsets.all(16),
            gap: 16,
            children: [
              SkeletonBox(width: 150, height: 16),
              SkeletonBox(height: 36, radius: 10),
              SkeletonBox(height: 36, radius: 10),
              SkeletonBox(height: 36, radius: 10),
            ],
          ),
        ],
      ),
    ),
  );
}
