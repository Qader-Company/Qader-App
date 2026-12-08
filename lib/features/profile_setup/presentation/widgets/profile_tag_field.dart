import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../profile_copy.dart';

/// The input-shaped box of the skills and tools fields: removable tags, then
/// [trailing] (a hint or a text input), and a chevron for dropdown-like
/// fields. [onTap] opens the choices.
class ProfileTagBox extends StatelessWidget {
  const ProfileTagBox({
    super.key,
    required this.tags,
    required this.trailing,
    this.onTap,
    this.chevron = false,
    this.hasError = false,
  });
  final List<Widget> tags;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool chevron;
  final bool hasError;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
      side: BorderSide(
        color: hasError
            ? Theme.of(context).colorScheme.error
            : QaderDesign.border,
      ),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [...tags, ?trailing],
                ),
              ),
              if (chevron) ...const [
                SizedBox(width: 8),
                SizedBox.square(
                  dimension: 16,
                  child: Center(
                    child: QaderAsset('profile_down', width: 9, height: 5),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

/// One chosen value with its remove button.
class ProfileTag extends StatelessWidget {
  const ProfileTag({super.key, required this.label, required this.onRemove});
  final String label;

  /// `null` disables removing (the list is loading or failed).
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(8, 2, 6, 2),
    decoration: BoxDecoration(
      color: AppColors.paleBlue,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              height: 18 / 12,
              fontWeight: FontWeight.w500,
              color: AppColors.blueStrong,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Tooltip(
          message: '${pc(context, 'Remove')} $label',
          child: InkWell(
            onTap: onRemove,
            child: const QaderAsset('profile_close', width: 12, height: 12),
          ),
        ),
      ],
    ),
  );
}

/// The grey hint inside a [ProfileTagBox].
class ProfileTagHint extends StatelessWidget {
  const ProfileTagHint(this.text, {super.key});

  /// Already translated.
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 14,
      height: 20 / 14,
      color: AppColors.neutral500,
    ),
  );
}
