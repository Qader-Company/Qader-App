import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/language_toggle_button.dart';
import '../../../../core/widgets/qader_design.dart';

/// Arabic or English. The app has exactly these two, so choosing the other
/// one is the same switch [LanguageToggleButton] makes everywhere else.
class SettingsLanguageSection extends StatelessWidget {
  const SettingsLanguageSection({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'settings_language'.tr(context: context),
        style: const TextStyle(
          fontSize: 16,
          height: 1.5,
          fontWeight: FontWeight.w600,
          color: QaderDesign.ink,
        ),
      ),
      const SizedBox(height: 8),
      DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.neutral200),
          borderRadius: BorderRadius.circular(12),
        ),
        child: LanguageToggleButton(
          builder: (context, onPressed, _) {
            final arabic = context.locale.languageCode == 'ar';
            return Column(
              children: [
                _LanguageOption(
                  label: 'settings_language_arabic'.tr(context: context),
                  selected: arabic,
                  onTap: arabic ? null : onPressed,
                ),
                const Divider(height: 1, color: AppColors.neutral200),
                _LanguageOption(
                  label: 'settings_language_english'.tr(context: context),
                  selected: !arabic,
                  onTap: arabic ? onPressed : null,
                ),
              ],
            );
          },
        ),
      ),
    ],
  );
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;

  /// Null for the current language, and while a change is in progress.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    inMutuallyExclusiveGroup: true,
    checked: selected,
    button: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  height: 20 / 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: QaderDesign.ink,
                ),
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 22,
              color: selected ? QaderDesign.primary : AppColors.neutral400,
            ),
          ],
        ),
      ),
    ),
  );
}
