import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../../../core/widgets/text_direction_of.dart';

const marketplaceBody = TextStyle(
  fontSize: 12,
  height: 1.5,
  color: AppColors.neutral700,
);

/// White rounded card of the profile screens.
class MarketplaceCard extends StatelessWidget {
  const MarketplaceCard({super.key, required this.children, this.title});
  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.neutral200),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title case final title?) ...[
          Text(
            title.tr(context: context),
            style: const TextStyle(
              fontSize: 16,
              height: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
        ],
        ...children,
      ],
    ),
  );
}

/// Text someone wrote, in its own direction.
class MarketplaceWritten extends StatelessWidget {
  const MarketplaceWritten(
    this.text, {
    super.key,
    this.style = marketplaceBody,
  });
  final String text;
  final TextStyle style;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Text(
      text,
      textDirection: textDirectionOf(text, Directionality.of(context)),
      style: style,
    ),
  );
}
