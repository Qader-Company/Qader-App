import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';

/// `$6,500`: grouped, with decimals only when there are some. Isolated
/// left-to-right, so Arabic text keeps the symbol before the number.
String hiringMoney(num amount, String currency, {bool cents = false}) =>
    '$_isolate$currency'
    '${NumberFormat(cents ? '#,##0.00' : '#,##0.##', 'en').format(amount)}'
    '$_popIsolate';

/// Left-to-right isolate (U+2066) and its end (U+2069).
final _isolate = String.fromCharCode(0x2066);
final _popIsolate = String.fromCharCode(0x2069);

/// A phone number reads left to right in Arabic too, its `+` first.
String hiringPhone(String phone) =>
    phone.isEmpty ? '' : '$_isolate$phone$_popIsolate';

/// `$6,500 /mo`.
String hiringMonthly(BuildContext context, num amount, String currency) =>
    'hiring_per_month'.tr(
      context: context,
      namedArgs: {'amount': hiringMoney(amount, currency)},
    );

const hiringLabel = TextStyle(
  fontSize: 10,
  height: 1.5,
  color: AppColors.neutral500,
);
const hiringValue = TextStyle(
  fontSize: 12,
  height: 1.5,
  fontWeight: FontWeight.w600,
);
const hiringTitle = TextStyle(
  fontSize: 16,
  height: 1.5,
  fontWeight: FontWeight.w600,
);

/// White rounded card of the hiring screens.
class HiringCard extends StatelessWidget {
  const HiringCard({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
    this.border = AppColors.neutral200,
  });
  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color border;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );
}

/// "Senior Full Stack Developer" with the seniority in blue.
class HiringTitle extends StatelessWidget {
  const HiringTitle({
    super.key,
    required this.seniority,
    required this.jobTitle,
    this.size = 14,
  });
  final String seniority;
  final String jobTitle;
  final double size;
  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        if (seniority.isNotEmpty)
          TextSpan(
            text: '$seniority ',
            style: const TextStyle(color: QaderDesign.primary),
          ),
        TextSpan(text: jobTitle),
      ],
    ),
    style: TextStyle(
      fontSize: size,
      height: 1.5,
      fontWeight: FontWeight.w600,
      color: QaderDesign.ink,
    ),
  );
}

/// Small label above its value.
class HiringFact extends StatelessWidget {
  const HiringFact(this.labelKey, this.value, {super.key, this.valueStyle});
  final String labelKey;
  final String value;
  final TextStyle? valueStyle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(labelKey.tr(context: context), style: hiringLabel),
      const SizedBox(height: 2),
      // An empty value (no phone yet) still shows the field is known empty.
      Text(value.isEmpty ? '-' : value, style: valueStyle ?? hiringValue),
    ],
  );
}

/// "Label: value" on one line.
class HiringInlineFact extends StatelessWidget {
  const HiringInlineFact(this.labelKey, this.value, {super.key});
  final String labelKey;
  final String value;
  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      text: '${labelKey.tr(context: context)} ',
      style: const TextStyle(color: AppColors.neutral600),
      children: [
        TextSpan(
          text: value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: QaderDesign.ink,
          ),
        ),
      ],
    ),
    style: const TextStyle(fontSize: 12, height: 1.5),
  );
}

/// Colored pill ("Managed Contract", "Interview Scheduled").
class HiringChip extends StatelessWidget {
  const HiringChip(
    this.text, {
    super.key,
    this.background = AppColors.blueSoft,
    this.foreground = QaderDesign.primary,
  });
  final String text;
  final Color background;
  final Color foreground;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 10,
        height: 1.5,
        fontWeight: FontWeight.w600,
        color: foreground,
      ),
    ),
  );
}

/// The tones of the hiring notices.
enum HiringTone {
  info(AppColors.blueSoft, AppColors.blueBorder, QaderDesign.primary),
  warning(AppColors.orange50, AppColors.amber200, AppColors.orange600),
  danger(AppColors.red50, AppColors.red300, AppColors.red600),
  success(AppColors.green50, AppColors.green500, AppColors.green700);

  const HiringTone(this.background, this.border, this.foreground);
  final Color background;
  final Color border;
  final Color foreground;
}

/// A tinted box with an icon, a title and a message.
class HiringNotice extends StatelessWidget {
  const HiringNotice({
    super.key,
    required this.tone,
    required this.icon,
    this.title,
    this.body,
    this.titleColor,
  });
  final HiringTone tone;
  final IconData icon;
  final String? title;
  final String? body;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: tone.background,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: tone.border),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: Colors.white,
          child: Icon(icon, size: 18, color: tone.foreground),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title case final title?)
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    color: titleColor ?? QaderDesign.ink,
                  ),
                ),
              if (body case final body?)
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: AppColors.neutral700,
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// "Title" at the start, a value at the end.
class HiringRow extends StatelessWidget {
  const HiringRow(
    this.label,
    this.value, {
    super.key,
    this.strong = false,
    this.valueColor,
  });
  final String label;
  final String value;
  final bool strong;
  final Color? valueColor;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
              color: strong ? QaderDesign.ink : AppColors.neutral600,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: strong ? 14 : 12,
            height: 1.5,
            fontWeight: strong ? FontWeight.w600 : FontWeight.w500,
            color: valueColor ?? QaderDesign.ink,
          ),
        ),
      ],
    ),
  );
}
