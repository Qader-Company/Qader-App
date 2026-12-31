import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'qader_asset.dart';

class QaderLogo extends StatelessWidget {
  const QaderLogo({super.key, this.large = false});
  final bool large;

  /// The artwork's width over its height (its SVG view box).
  static const _aspectRatio = 956 / 327;
  double get _width => large ? 239 : 80;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'app_name'.tr(context: context),
    image: true,
    child: SizedBox(
      width: _width,
      height: large ? 102 : 34,
      // flutter_svg derives the width from the height, so the height has to
      // follow the artwork's own ratio.
      child: Center(
        child: QaderAsset(
          'qader_logo',
          width: _width,
          height: _width / _aspectRatio,
        ),
      ),
    ),
  );
}
