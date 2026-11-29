import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';

/// White page of the workspace screens. The Figma text styles have no letter
/// spacing, while the app theme's default text does.
class WorkspacePage extends StatelessWidget {
  const WorkspacePage({super.key, required this.child, this.drawer, this.fab});
  final Widget child;
  final Widget? drawer;
  final Widget? fab;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    drawer: drawer,
    floatingActionButton: fab,
    body: SafeArea(
      child: DefaultTextStyle.merge(
        style: const TextStyle(letterSpacing: 0),
        child: child,
      ),
    ),
  );
}

/// Label of the 52 px main buttons (Figma "Text md/Semibold").
const workspaceButtonText = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w600,
  letterSpacing: 0,
);

/// Field text of the workspace form (Figma "Text md/Regular", 48 px fields).
abstract final class WorkspaceField {
  static const text = TextStyle(
    fontSize: 16,
    height: 1.5,
    letterSpacing: 0,
    color: QaderDesign.ink,
  );
  static const hint = TextStyle(
    fontSize: 16,
    height: 1.5,
    letterSpacing: 0,
    color: AppColors.neutral600,
  );
  static const padding = EdgeInsets.symmetric(horizontal: 14, vertical: 12);

  /// Four lines in the 128 px text area.
  static const areaPadding = EdgeInsets.symmetric(horizontal: 14, vertical: 16);

  /// Chevron of the dropdowns.
  static const chevron = QaderAsset('chevron_down', width: 16, height: 16);
}
