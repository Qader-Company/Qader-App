import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/widgets/default_image.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/marketplace_talent.dart';

/// Round picture; the backend's default avatar is an SVG.
class MarketplaceAvatar extends StatelessWidget {
  const MarketplaceAvatar({super.key, required this.url, required this.size});
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    final fallback = Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.paleBlue,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.person_outline,
        size: size / 2,
        color: QaderDesign.primary,
      ),
    );
    if (url == null) return fallback;
    final path = Uri.tryParse(url)?.path.toLowerCase() ?? '';
    return path.endsWith('.svg')
        ? ClipOval(
            child: SvgPicture.network(
              url,
              width: size,
              height: size,
              fit: BoxFit.cover,
              placeholderBuilder: (_) => fallback,
              errorBuilder: (_, _, _) => fallback,
            ),
          )
        : DefaultImage(
            imageUrl: url,
            width: size,
            height: size,
            radius: size / 2,
          );
  }
}

/// "Senior Full Stack Developer" with the seniority in blue.
class MarketplaceTitle extends StatelessWidget {
  const MarketplaceTitle({super.key, required this.talent, this.size = 14});
  final MarketplaceTalent talent;
  final double size;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        if (talent.seniority.isNotEmpty)
          TextSpan(
            text: '${talent.seniority} ',
            style: const TextStyle(color: QaderDesign.primary),
          ),
        TextSpan(text: talent.jobTitle),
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

/// "$4,500 – $6,000 /mo"; numbers and currency keep their own direction.
class MarketplaceSalary extends StatelessWidget {
  const MarketplaceSalary({
    super.key,
    required this.salary,
    required this.style,
  });
  final IndicativeSalary salary;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final format = NumberFormat.decimalPattern('en');
    final amounts = {salary.minimum, salary.maximum}
        .whereType<int>()
        .map((amount) => '${salary.currency}${format.format(amount)}')
        .join(' – ');
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '\u2066$amounts\u2069'),
          TextSpan(text: ' ${'marketplace_per_month'.tr(context: context)}'),
        ],
      ),
      style: style,
    );
  }
}

class MarketplaceChip extends StatelessWidget {
  const MarketplaceChip(
    this.label, {
    super.key,
    this.background = AppColors.neutral100,
    this.color = AppColors.neutral700,
    this.radius = 11,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    this.fontSize = 12,
    this.border,
  });
  final String label;
  final Color background;
  final Color color;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double fontSize;
  final Color? border;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(radius),
      border: border == null ? null : Border.all(color: border!),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: fontSize,
        height: 1.5,
        fontWeight: FontWeight.w500,
        color: color,
      ),
    ),
  );
}

/// Title and one-line hint under the header of the marketplace screens.
class MarketplaceHeading extends StatelessWidget {
  const MarketplaceHeading({super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'marketplace_title'.tr(context: context),
        style: const TextStyle(
          fontSize: 20,
          height: 1.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        'marketplace_hint'.tr(context: context),
        style: const TextStyle(
          fontSize: 12,
          height: 1.5,
          color: AppColors.neutral500,
        ),
      ),
    ],
  );
}
