import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../profile_copy.dart';

/// The picked project images, three per row, and how many of the five are
/// used.
class ProfileImageThumbnails extends StatelessWidget {
  const ProfileImageThumbnails({
    super.key,
    required this.files,
    required this.onRemove,
  });
  final List<PlatformFile> files;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LayoutBuilder(
        builder: (context, constraints) {
          final width = (constraints.maxWidth - 16) / 3;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < files.length; i++)
                _Thumbnail(
                  file: files[i],
                  width: width,
                  onRemove: () => onRemove(i),
                ),
            ],
          );
        },
      ),
      const SizedBox(height: 8),
      Text(
        'profile_images_uploaded'.tr(
          context: context,
          namedArgs: {'count': '${files.length}'},
        ),
        style: const TextStyle(
          fontSize: 12,
          height: 18 / 12,
          color: AppColors.neutral500,
        ),
      ),
    ],
  );
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    required this.file,
    required this.width,
    required this.onRemove,
  });
  final PlatformFile file;
  final double width;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: 78,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: AppColors.neutral200,
      borderRadius: BorderRadius.circular(8),
    ),
    foregroundDecoration: BoxDecoration(
      border: Border.all(color: QaderDesign.border),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Stack(
      children: [
        Positioned.fill(
          child: Image.memory(
            file.bytes!,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                const Center(child: Icon(Icons.broken_image_outlined)),
          ),
        ),
        PositionedDirectional(
          top: 6,
          end: 6,
          child: Tooltip(
            message: '${pc(context, 'Remove')} ${file.name}',
            child: Material(
              color: AppColors.red600,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onRemove,
                child: const SizedBox.square(
                  dimension: 20,
                  child: Center(
                    child: QaderAsset(
                      'profile_image_remove',
                      width: 7.75,
                      height: 7.75,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
