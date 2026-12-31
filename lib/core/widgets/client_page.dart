import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../router/app_router.dart';
import 'qader_design.dart';

/// White page of the client screens. The Figma text styles have no letter
/// spacing, while the app theme's default text does.
class ClientPage extends StatelessWidget {
  const ClientPage({super.key, required this.child, this.drawer, this.fab});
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
const clientButtonText = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w600,
  letterSpacing: 0,
);

/// Field text of the client forms (Figma "Text md/Regular", 48 px fields).
abstract final class ClientField {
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

/// Support bubble: rounded, with one square corner like a speech bubble.
/// Opens "Request Qader Assistance".
class ClientSupportButton extends StatelessWidget {
  const ClientSupportButton({
    super.key,
    required this.workspaceId,
    required this.preview,
  });
  final String workspaceId;
  final bool preview;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'workspace_get_help'.tr(context: context),
    child: GestureDetector(
      onTap: () =>
          context.push(AppRouter.helpRequestOf(workspaceId, preview: preview)),
      child: Container(
        width: 56,
        height: 56,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.primaryNavy],
          ),
          borderRadius: BorderRadiusDirectional.only(
            topStart: Radius.circular(28),
            topEnd: Radius.circular(28),
            bottomStart: Radius.circular(28),
            bottomEnd: Radius.circular(4),
          ),
        ),
        child: const Icon(Icons.headset_mic_outlined, color: Colors.white),
      ),
    ),
  );
}
