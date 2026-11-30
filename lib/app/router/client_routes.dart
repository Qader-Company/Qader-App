import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/di/service_locator.dart';
import '../../core/router/app_router.dart';
import '../../core/storage/app_preferences.dart';
import '../../features/auth/domain/entities/account_role.dart';
import '../../features/workspaces/domain/repositories/workspaces_repository.dart';
import '../../features/workspaces/presentation/preview/preview_workspaces_repository.dart';
import '../../features/workspaces/presentation/view/create_workspace_view.dart';
import '../../features/workspaces/presentation/view/workspace_dashboard_view.dart';
import '../../features/workspaces/presentation/view/workspaces_view.dart';

/// Client (employer) routes.
///
/// Signed-in clients get their workspaces from the API. Signed out, only
/// `?preview=true` opens the screens, on sample data; `empty=true` then shows
/// the "no workspace yet" and "nothing started" designs.
final List<RouteBase> clientRoutes = [
  GoRoute(
    path: AppRouter.workspaces,
    redirect: _clientOnly,
    builder: (context, state) => WorkspacesView(
      key: _dataKey(state),
      repository: _repository(context, state),
      preview: !_signedIn,
    ),
  ),
  GoRoute(
    path: AppRouter.createWorkspace,
    redirect: _clientOnly,
    builder: (context, state) => CreateWorkspaceView(
      key: _dataKey(state),
      repository: _repository(context, state),
      preview: !_signedIn,
    ),
  ),
  GoRoute(
    path: AppRouter.workspaceDashboard,
    redirect: (context, state) =>
        _clientOnly(context, state) ??
        ((state.uri.queryParameters['id'] ?? '').isEmpty
            ? AppRouter.workspaces
            : null),
    builder: (context, state) => WorkspaceDashboardView(
      key: _dataKey(state),
      repository: _repository(context, state),
      workspaceId: state.uri.queryParameters['id']!,
      preview: !_signedIn,
    ),
  ),
];

/// Another workspace, talent or session is another screen: without a key the
/// router keeps the old one (and its data) on the same path.
ValueKey<Object> _dataKey(GoRouterState state) => ValueKey((
  _signedIn,
  state.uri.queryParameters['workspace'] ?? state.uri.queryParameters['id'],
  state.pathParameters['id'],
  state.uri.queryParameters['empty'],
));

bool get _signedIn => sl<AppPreferences>().isLoggedIn;

String? _clientOnly(BuildContext context, GoRouterState state) {
  if (!_signedIn) {
    return state.uri.queryParameters['preview'] == 'true'
        ? null
        : '${AppRouter.signIn}?role=${AccountRole.client.name}';
  }
  return sl<AppPreferences>().getAccountRole() == AccountRole.client.name
      ? null
      : AppRouter.home;
}

WorkspacesRepository _repository(BuildContext context, GoRouterState state) =>
    _signedIn
    ? context.read<WorkspacesRepository>()
    : PreviewWorkspacesRepository(
        empty: state.uri.queryParameters['empty'] == 'true',
      );
