import 'package:flutter/material.dart';
import '../../../../core/widgets/default_image.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../../../core/widgets/skeleton.dart';

const _avatarSize = 56.0;

BoxDecoration get _cardDecoration => BoxDecoration(
  color: Colors.white,
  border: Border.all(color: AppColors.neutral200),
  borderRadius: BorderRadius.circular(12),
);

/// Who is signed in: photo (or initials), name, job title and email.
class SettingsIdentityCard extends StatelessWidget {
  const SettingsIdentityCard({
    super.key,
    required this.name,
    required this.email,
    this.title = '',
    this.avatarUrl,
  });
  final String name, email, title;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final url = avatarUrl;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Row(
        children: [
          if (url != null && url.isNotEmpty)
            DefaultImage(
              imageUrl: url,
              width: _avatarSize,
              height: _avatarSize,
              radius: _avatarSize / 2,
            )
          else
            CircleAvatar(
              radius: _avatarSize / 2,
              backgroundColor: AppColors.blueSoft,
              child: Text(
                _initials(name),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.blueStrong,
                ),
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    color: QaderDesign.ink,
                  ),
                ),
                if (title.isNotEmpty) _Line(title, color: AppColors.blueStrong),
                if (email.isNotEmpty) _Line(email),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _initials(String name) => name
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part.characters.first.toUpperCase())
      .join();
}

class _Line extends StatelessWidget {
  const _Line(this.text, {this.color = AppColors.neutral500});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(fontSize: 13, height: 20 / 13, color: color),
  );
}

/// [SettingsIdentityCard] while the profile loads.
class SettingsIdentitySkeleton extends StatelessWidget {
  const SettingsIdentitySkeleton({super.key});
  @override
  Widget build(BuildContext context) => Shimmer(
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: const Row(
        children: [
          SkeletonBox.circle(size: _avatarSize),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 140, height: 14),
                SizedBox(height: 8),
                SkeletonBox(width: 100, height: 10),
                SizedBox(height: 8),
                SkeletonBox(width: 170, height: 10),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
