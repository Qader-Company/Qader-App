import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../profile_copy.dart';

/// A CV: stored on the profile (`personal-information.cv`) or just picked.
/// Without [onReplace] it is read only, as while editing the profile, where
/// replacing it is not connected yet.
class SavedCvTile extends StatelessWidget {
  const SavedCvTile({
    super.key,
    required this.cv,
    this.uploaded = true,
    this.onReplace,
    this.onRemove,
  });
  final Map<String, dynamic>? cv;
  final bool uploaded;
  final VoidCallback? onReplace;
  final VoidCallback? onRemove;

  /// "124 KB" / "2.4 MB" from the backend's size in bytes.
  static String? _size(Object? raw) {
    final bytes = num.tryParse('${raw ?? ''}');
    if (bytes == null || bytes <= 0) return null;
    return bytes >= 1024 * 1024
        ? '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB'
        : '${(bytes / 1024).ceil()} KB';
  }

  @override
  Widget build(BuildContext context) {
    final name =
        cv?['file_name']?.toString() ??
        cv?['name']?.toString() ??
        (cv == null ? '' : pc(context, 'CV'));
    final size = _size(cv?['size']);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.paleBlue,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.insert_drive_file,
              size: 18,
              color: AppColors.blueStrong,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                    color: AppColors.blueStrong,
                  ),
                ),
                if (size != null)
                  Text(
                    size,
                    style: const TextStyle(
                      fontSize: 10,
                      height: 1.5,
                      color: AppColors.neutral600,
                    ),
                  ),
              ],
            ),
          ),
          if (uploaded) ...[
            const SizedBox(width: 8),
            Text(
              pc(context, 'Uploaded'),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: AppColors.blueStrong,
              ),
            ),
          ],
          if (onReplace != null)
            IconButton(
              tooltip: pc(context, 'Replace CV'),
              onPressed: onReplace,
              icon: const Icon(
                Icons.sync,
                size: 18,
                color: AppColors.blueStrong,
              ),
            ),
          if (onRemove != null)
            IconButton(
              tooltip: pc(context, 'Remove CV'),
              onPressed: onRemove,
              icon: const QaderAsset('profile_trash', width: 16, height: 18),
            ),
        ],
      ),
    );
  }
}
