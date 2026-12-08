import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../router/app_router.dart';
import 'language_toggle_button.dart';
import 'qader_logo.dart';

/// Client menu until the full client navigation is designed.
class ClientDrawer extends StatelessWidget {
  const ClientDrawer({
    super.key,
    required this.workspaceId,
    this.preview = false,
  });

  /// The open workspace.
  final String workspaceId;
  final bool preview;

  @override
  Widget build(BuildContext context) => Drawer(
    backgroundColor: Colors.white,
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: QaderLogo(),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: Text('workspace_dashboard'.tr(context: context)),
            onTap: () => context.go(
              AppRouter.dashboardOf(workspaceId, preview: preview),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person_search_outlined),
            title: Text('marketplace_title'.tr(context: context)),
            onTap: () => context.go(
              AppRouter.marketplaceOf(workspaceId, preview: preview),
            ),
          ),
          // Built from Figma, not connected yet: the preview only.
          if (preview) ...[
            ListTile(
              leading: const Icon(Icons.assignment_outlined),
              title: Text('hiring_requests_title'.tr(context: context)),
              onTap: () => context.go(
                AppRouter.hiringRequestsOf(workspaceId, preview: true),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.groups_outlined),
              title: Text('roles_title'.tr(context: context)),
              onTap: () => context.go(
                AppRouter.teamMembersOf(workspaceId, preview: true),
              ),
            ),
          ],
          ListTile(
            leading: const Icon(Icons.swap_horiz),
            title: Text('workspace_switch'.tr(context: context)),
            onTap: () => context.go(
              AppRouter.withPreview(AppRouter.workspaces, preview),
            ),
          ),
          if (!preview)
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text('auth_my_account'.tr(context: context)),
              onTap: () => context.push(AppRouter.account),
            ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.all(16),
            child: LanguageToggleButton(),
          ),
        ],
      ),
    ),
  );
}
