import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/qader_design.dart';
import 'hiring_widgets.dart';

/// "Upload transfer receipt". Sending it is not connected yet.
Future<void> showReceiptSheet(BuildContext context) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.white,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
  ),
  builder: (_) => const _ReceiptSheet(),
);

class _ReceiptSheet extends StatefulWidget {
  const _ReceiptSheet();
  @override
  State<_ReceiptSheet> createState() => _ReceiptSheetState();
}

class _ReceiptSheetState extends State<_ReceiptSheet> {
  static const _extensions = ['jpg', 'jpeg', 'png', 'pdf'];
  static const _maxBytes = 10 * 1024 * 1024;
  PlatformFile? _file;
  bool _picking = false;

  Future<void> _pick() async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: _extensions,
      );
      if (!mounted || result == null) return;
      final file = result.files.single;
      if (file.size > _maxBytes ||
          !_extensions.contains(file.extension?.toLowerCase())) {
        showAppToast(
          context,
          'hiring_receipt_invalid'.tr(context: context),
          type: ToastType.error,
        );
        return;
      }
      setState(() => _file = file);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final file = _file;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'hiring_receipt_title'.tr(context: context),
                    style: hiringTitle,
                  ),
                ),
                IconButton(
                  tooltip: 'cancel'.tr(context: context),
                  onPressed: () => Navigator.pop(context),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.neutral100,
                  ),
                  icon: const Icon(Icons.close, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'hiring_receipt_hint'.tr(context: context),
              style: const TextStyle(
                fontSize: 12,
                height: 1.5,
                color: AppColors.neutral600,
              ),
            ),
            const Divider(height: 32, color: AppColors.neutral200),
            _DropZone(onPick: _picking ? null : _pick),
            if (file != null) ...[
              const SizedBox(height: 12),
              _PickedReceipt(
                file: file,
                onRemove: () => setState(() => _file = null),
              ),
            ],
            const SizedBox(height: 12),
            HiringNotice(
              tone: HiringTone.info,
              icon: Icons.info_outline,
              title: 'hiring_receipt_before'.tr(context: context),
              body: 'hiring_receipt_before_body'.tr(context: context),
              titleColor: QaderDesign.primary,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DefaultButton.compact(
                    height: 44,
                    isOutlined: true,
                    color: AppColors.neutral300,
                    textColor: QaderDesign.ink,
                    text: 'cancel'.tr(context: context),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DefaultButton.compact(
                    height: 44,
                    text: 'hiring_receipt_submit'.tr(context: context),
                    onPressed: file == null
                        ? null
                        : () => showPendingFeature(
                            context,
                            'hiring_receipt_submit',
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DropZone extends StatelessWidget {
  const _DropZone({required this.onPick});
  final VoidCallback? onPick;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.paleBlue,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.blueBorder),
    ),
    child: Column(
      children: [
        const CircleAvatar(
          radius: 18,
          backgroundColor: Colors.white,
          child: Icon(
            Icons.upload_outlined,
            size: 18,
            color: QaderDesign.primary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'hiring_receipt_drop'.tr(context: context),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text('hiring_receipt_types'.tr(context: context), style: hiringLabel),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: onPick,
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: QaderDesign.ink,
            side: const BorderSide(color: AppColors.neutral300),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text('hiring_receipt_browse'.tr(context: context)),
        ),
      ],
    ),
  );
}

class _PickedReceipt extends StatelessWidget {
  const _PickedReceipt({required this.file, required this.onRemove});
  final PlatformFile file;
  final VoidCallback onRemove;
  @override
  Widget build(BuildContext context) => HiringCard(
    padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 4, 8),
    children: [
      Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.blueSoft,
            child: Icon(
              Icons.image_outlined,
              size: 18,
              color: QaderDesign.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'hiring_receipt_size'.tr(
                    context: context,
                    namedArgs: {
                      'size': (file.size / (1024 * 1024)).toStringAsFixed(1),
                    },
                  ),
                  style: hiringLabel,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'workspace_upload_remove'.tr(context: context),
            onPressed: onRemove,
            icon: const Icon(Icons.close, size: 18),
          ),
        ],
      ),
    ],
  );
}
