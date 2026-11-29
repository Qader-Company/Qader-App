import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../core/di/service_locator.dart';
import '../../core/router/app_router.dart';
import '../../core/storage/app_preferences.dart';
import '../../features/workspaces/presentation/preview/preview_workspaces_repository.dart';
import '../../features/workspaces/presentation/view/create_workspace_view.dart';
import '../../features/workspaces/presentation/view/workspace_dashboard_view.dart';
import '../../features/workspaces/presentation/view/workspaces_view.dart';

/// Client (employer) routes.
///
/// The workspace screens run on sample data only, until the workspace API's
/// responses are confirmed, so a signed-in account never opens them: it is
/// sent to its account screen. `empty=true` shows the "no workspace yet" and
/// "nothing started" designs.
final List<RouteBase> clientRoutes = [
  GoRoute(
    path: AppRouter.workspaces,
    redirect: _signedOutOnly,
    builder: (context, state) =>
        WorkspacesView(repository: _preview(state), preview: true),
  ),
  GoRoute(
    path: AppRouter.createWorkspace,
    redirect: _signedOutOnly,
    builder: (context, state) =>
        CreateWorkspaceView(repository: _preview(state), preview: true),
  ),
  GoRoute(
    path: AppRouter.workspaceDashboard,
    redirect: _signedOutOnly,
    builder: (context, state) => WorkspaceDashboardView(
      repository: _preview(state),
      workspaceId: state.uri.queryParameters['id'] ?? '',
      preview: true,
    ),
  ),
];

/// Sample data is never shown to a signed-in account.
String? _signedOutOnly(BuildContext context, GoRouterState state) =>
    sl<AppPreferences>().isLoggedIn ? AppRouter.account : null;

PreviewWorkspacesRepository _preview(GoRouterState state) =>
    PreviewWorkspacesRepository(
      empty: state.uri.queryParameters['empty'] == 'true',
    );
