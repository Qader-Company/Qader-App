import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();

/// Route paths shared by every feature, plus the app's [GoRouter].
///
/// The routes themselves are built in `lib/app/router/app_routes.dart` and
/// registered with [configure] at startup, so this file stays feature-free.
abstract class AppRouter {
  static const root = '/';
  static const onboarding = '/onboarding';
  static const chooseRole = '/choose-role';
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const home = '/home';
  static const statusPreview = '/status-preview';
  static const account = '/account';
  static const forgotPassword = '/forgot-password';
  static const verifyEmail = '/verify-email';
  static const profileSetup = '/profile-setup';
  static const profileEdit = '/profile-edit';
  static const talentProfile = '/talent-profile';
  static const profileReview = '/profile-review';
  static const profileReport = '/profile-report';

  /// The quiz of one talent application (`?application=`). Built ahead of the
  /// API's response examples, so only the preview opens it for now.
  static const quiz = '/quiz';
  static const notifications = '/notifications';
  static const settings = '/settings';

  /// Client: pick or create a workspace, then its dashboard (`?id=`).
  static const workspaces = '/workspaces';
  static const createWorkspace = '/workspaces/new';
  static const workspaceDashboard = '/workspace-dashboard';

  /// Client: the talents one workspace can hire (`?workspace=`); one talent
  /// is `'$marketplace/<id>'`.
  static const marketplace = '/marketplace';

  /// Client hiring (`?workspace=`): Build Your Team, the payment review of
  /// one request and one hired talent. Built from Figma, not connected yet.
  static const hiringTeam = '/hiring/team';
  static const hiringRequests = '/hiring/requests';
  static const hiringItems = '/hiring/items';

  /// [path] with `preview=true` added when [preview].
  static String withPreview(String path, bool preview) {
    if (!preview) return path;
    return '$path${path.contains('?') ? '&' : '?'}preview=true';
  }

  /// The signed-out design preview of the talent home; [quiz] shows it while
  /// the application waits for the quiz.
  static String homePreview({bool quiz = false}) =>
      '$home?preview=true&role=talent${quiz ? '&quiz=true' : ''}';

  static String quizOf(int applicationId, {bool preview = false}) =>
      withPreview('$quiz?application=$applicationId', preview);

  static String dashboardOf(String workspaceId, {bool preview = false}) =>
      withPreview(
        '$workspaceDashboard?id=${Uri.encodeQueryComponent(workspaceId)}',
        preview,
      );

  /// [replacement] shows the preview's sample "Use as Replacement"; a real
  /// replacement passes a `ReplacementTarget` as `extra`.
  static String marketplaceOf(
    String workspaceId, {
    bool preview = false,
    String? talentId,
    bool expertOpinion = false,
    bool replacement = false,
  }) => withPreview(
    '$marketplace'
    '${talentId == null ? '' : '/${Uri.encodeComponent(talentId)}'}'
    '${expertOpinion ? '/expert-opinion' : ''}'
    '?workspace=${Uri.encodeQueryComponent(workspaceId)}'
    '${replacement ? '&replacement=true' : ''}',
    preview,
  );

  static String hiringTeamOf(String workspaceId, {bool preview = false}) =>
      withPreview(
        '$hiringTeam?workspace=${Uri.encodeQueryComponent(workspaceId)}',
        preview,
      );

  /// "Team Members": the workspace's roles (`?workspace=`).
  static const teamMembers = '/team-members';

  static String teamMembersOf(String workspaceId, {bool preview = false}) =>
      withPreview(
        '$teamMembers?workspace=${Uri.encodeQueryComponent(workspaceId)}',
        preview,
      );

  /// A client workspace's notifications (`?workspace=`).
  static const workspaceNotifications = '/workspace-notifications';

  static String workspaceNotificationsOf(String workspaceId) =>
      '$workspaceNotifications?workspace=${Uri.encodeQueryComponent(workspaceId)}';

  /// "Request Qader Assistance" (`?workspace=`).
  static const helpRequest = '/help-request';

  static String helpRequestOf(String workspaceId, {bool preview = false}) =>
      withPreview(
        '$helpRequest?workspace=${Uri.encodeQueryComponent(workspaceId)}',
        preview,
      );

  /// The workspace's hiring requests, or one of them with [requestId].
  static String hiringRequestsOf(
    String workspaceId, {
    String? requestId,
    bool preview = false,
  }) => withPreview(
    '$hiringRequests'
    '${requestId == null ? '' : '/${Uri.encodeComponent(requestId)}'}'
    '?workspace=${Uri.encodeQueryComponent(workspaceId)}',
    preview,
  );

  /// Talent [itemId] of hiring request [requestId].
  static String hiringItemOf(
    String workspaceId,
    String requestId,
    String itemId, {
    bool preview = false,
  }) => withPreview(
    '$hiringItems/${Uri.encodeComponent(itemId)}'
    '?workspace=${Uri.encodeQueryComponent(workspaceId)}'
    '&request=${Uri.encodeQueryComponent(requestId)}',
    preview,
  );

  /// The list; one offer is `'$offers/<id>'`.
  static const offers = '/offers';
  static GoRouter Function()? _build;
  static GoRouter? _router;

  static void configure(GoRouter Function() build) {
    _build = build;
    _router = null;
  }

  static GoRouter get router {
    final build = _build;
    if (build == null) {
      throw StateError(
        'AppRouter.configure was not called (initServiceLocator).',
      );
    }
    return _router ??= build();
  }
}
