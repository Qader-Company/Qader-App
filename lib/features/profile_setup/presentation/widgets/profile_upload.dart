import 'package:file_picker/file_picker.dart';
import '../../../../core/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../profile_copy.dart';
import 'profile_image_thumbnails.dart';
import 'saved_cv_tile.dart';

class ProfileUpload extends StatefulWidget {
  const ProfileUpload({
    super.key,
    required this.files,
    required this.onChanged,
    this.images = false,
    this.savedCv,
  });
  final List<PlatformFile> files;
  final ValueChanged<List<PlatformFile>> onChanged;
  final bool images;

  /// The CV already on the profile, kept unless another one is picked.
  final Map<String, dynamic>? savedCv;
  @override
  State<ProfileUpload> createState() => _ProfileUploadState();
}

class _ProfileUploadState extends State<ProfileUpload> {
  bool _picking = false;
  Future<void> _pick(FormFieldState<List<PlatformFile>> field) async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final extensions = widget.images
          ? ['png', 'jpg', 'jpeg']
          : ['pdf', 'doc', 'docx'];
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: extensions,
        allowMultiple: widget.images,
        withData: widget.images,
      );
      if (!mounted || result == null) return;
      final limit = (widget.images ? 5 : 10) * 1024 * 1024;
      if (result.files.any(
        (f) =>
            f.size > limit || !extensions.contains(f.extension?.toLowerCase()),
      )) {
        _error(
          widget.images
              ? 'Choose PNG or JPG images up to 5 MB each'
              : 'Choose a PDF or DOC file up to 10 MB',
        );
        return;
      }
      final files = widget.images
          ? [...widget.files, ...result.files]
          : result.files.take(1).toList();
      if (files.length > 5) {
        _error('You can select up to 5 images');
        return;
      }
      if (widget.images && files.any((f) => f.bytes == null)) {
        _error('Could not read this file. Please try again.');
        return;
      }
      field.didChange(files);
      widget.onChanged(files);
    } catch (_) {
      if (mounted) _error('Could not read this file. Please try again.');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _error(String text) =>
      showAppToast(context, pc(context, text), type: ToastType.error);
  @override
  Widget build(BuildContext context) => FormField<List<PlatformFile>>(
    initialValue: widget.files,
    validator: widget.images
        ? null
        : (_) => widget.files.isEmpty && widget.savedCv == null
              ? pc(context, 'Please select your CV')
              : null,
    builder: (field) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.images &&
            (widget.files.isNotEmpty || widget.savedCv != null))
          _cvTile(field)
        else
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              onTap: _picking ? null : () => _pick(field),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.all(14),
                constraints: const BoxConstraints(minHeight: 158),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: field.hasError
                        ? Theme.of(context).colorScheme.error
                        : QaderDesign.border,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.blueSoft,
                      ),
                      child: const Center(
                        child: QaderAsset(
                          'profile_upload',
                          width: 13,
                          height: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_picking)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      Text(
                        pc(
                          context,
                          widget.images
                              ? 'Drag & Drop images here'
                              : 'Drag & Drop your cv here',
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: QaderDesign.primary,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      pc(
                        context,
                        widget.images
                            ? 'PNG, JPG up to 5 MB each'
                            : 'PDF, DOC up to 10 MB',
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.neutral500,
                      ),
                    ),
                    if (widget.images) ...[
                      const SizedBox(height: 8),
                      Text(
                        pc(context, 'Browse Files'),
                        style: const TextStyle(
                          fontSize: 12,
                          color: QaderDesign.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        if (field.hasError)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              field.errorText!,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        if (widget.images && widget.files.isNotEmpty) ...[
          const SizedBox(height: 8),
          ProfileImageThumbnails(
            files: widget.files,
            onRemove: (index) => _remove(index, field),
          ),
        ],
      ],
    ),
  );

  Widget _cvTile(FormFieldState<List<PlatformFile>> field) {
    final picked = widget.files.firstOrNull;
    return SavedCvTile(
      cv: picked == null
          ? widget.savedCv
          : {'file_name': picked.name, 'size': picked.size},
      uploaded: picked == null,
      onReplace: _picking ? null : () => _pick(field),
      onRemove: picked == null ? null : () => _remove(0, field),
    );
  }

  void _remove(int index, FormFieldState<List<PlatformFile>> field) {
    final files = [...widget.files]..removeAt(index);
    field.didChange(files);
    widget.onChanged(files);
  }
}
