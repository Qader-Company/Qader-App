import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/di/service_locator.dart';
import '../../core/router/app_router.dart';
import '../../core/storage/app_preferences.dart';
import '../../features/auth/domain/entities/account_role.dart';
import '../../features/hiring/presentation/preview/preview_hiring_repository.dart';
import '../../features/hiring/presentation/view/build_team_view.dart';
import '../../features/hiring/presentation/view/hiring_item_view.dart';
import '../../features/hiring/presentation/view/payment_review_view.dart';
import '../../features/talent_marketplace/domain/repositories/marketplace_repository.dart';
import '../../features/talent_marketplace/presentation/preview/preview_marketplace_repository.dart';
import '../../features/talent_marketplace/presentation/view/expert_opinion_view.dart';
import '../../features/talent_marketplace/presentation/view/marketplace_profile_view.dart';
import '../../features/talent_marketplace/presentation/view/marketplace_view.dart';
import '../../features/workspaces/domain/repositories/workspaces_repository.dart';
import '../../features/workspaces/presentation/preview/preview_workspaces_repository.dart';
import '../../features/workspaces/presentation/view/create_workspace_view.dart';
import '../../features/workspaces/presentation/view/workspace_dashboard_view.dart';
import '../../features/workspaces/presentation/view/workspaces_view.dart';

/// Client (employer) routes.
///
/// Signed-in clients get their own data from the API. Signed out, only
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
  GoRoute(
    path: AppRouter.marketplace,
    redirect: _workspaceOnly,
    builder: (context, state) => MarketplaceView(
      key: _dataKey(state),
      repository: _marketplace(context, state),
      workspaceId: _workspaceOf(state),
      preview: !_signedIn,
    ),
    routes: [
      GoRoute(
        path: ':id',
        builder: (context, state) => MarketplaceProfileView(
          key: _dataKey(state),
          repository: _marketplace(context, state),
          workspaceId: _workspaceOf(state),
          talentId: state.pathParameters['id']!,
          preview: !_signedIn,
        ),
        routes: [
          GoRoute(
            path: 'expert-opinion',
            builder: (context, state) => ExpertOpinionView(
              key: _dataKey(state),
              repository: _marketplace(context, state),
              workspaceId: _workspaceOf(state),
              talentId: state.pathParameters['id']!,
              preview: !_signedIn,
            ),
          ),
        ],
      ),
    ],
  ),
  GoRoute(
    path: AppRouter.hiringTeam,
    redirect: _hiringPreviewOnly,
    builder: (context, state) => BuildTeamView(
      key: _dataKey(state),
      repository: const PreviewHiringRepository(),
      workspaceId: _workspaceOf(state),
      preview: true,
    ),
  ),
  GoRoute(
    path: '${AppRouter.hiringRequests}/:id/payment',
    redirect: _hiringPreviewOnly,
    builder: (context, state) => PaymentReviewView(
      key: _dataKey(state),
      repository: const PreviewHiringRepository(),
      workspaceId: _workspaceOf(state),
      requestId: state.pathParameters['id']!,
      preview: true,
    ),
  ),
  GoRoute(
    path: '${AppRouter.hiringItems}/:id',
    redirect: _hiringPreviewOnly,
    builder: (context, state) => HiringItemView(
      key: _dataKey(state),
      repository: const PreviewHiringRepository(),
      workspaceId: _workspaceOf(state),
      itemId: state.pathParameters['id']!,
      preview: true,
    ),
  ),
];

/// Hiring is built from Figma and not connected to the API yet: only the
/// signed-out preview opens it, so no client sees sample data.
String? _hiringPreviewOnly(BuildContext context, GoRouterState state) =>
    _workspaceOnly(context, state) ??
    (_signedIn ? AppRouter.dashboardOf(_workspaceOf(state)) : null);

/// Another workspace, talent or session is another screen: without a key the
/// router keeps the old one (and its data) on the same path.
ValueKey<Object> _dataKey(GoRouterState state) => ValueKey((
  _signedIn,
  state.uri.queryParameters['workspace'] ?? state.uri.queryParameters['id'],
  state.pathParameters['id'],
  state.uri.queryParameters['empty'],
));

String _workspaceOf(GoRouterState state) =>
    state.uri.queryParameters['workspace'] ?? '';

/// Client screens of one workspace: without it there is nothing to show.
String? _workspaceOnly(BuildContext context, GoRouterState state) =>
    _clientOnly(context, state) ??
    (_workspaceOf(state).isEmpty
        ? AppRouter.withPreview(AppRouter.workspaces, !_signedIn)
        : null);

MarketplaceRepository _marketplace(BuildContext context, GoRouterState state) =>
    _signedIn
    ? context.read<MarketplaceRepository>()
    : PreviewMarketplaceRepository(
        empty: state.uri.queryParameters['empty'] == 'true',
      );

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
