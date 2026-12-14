import '../../../../core/notifications/notification_badge.dart';
import '../../domain/repositories/notifications_repository.dart';
import 'notification_badge_controller.dart';

/// One [NotificationBadgeController] per client workspace, kept for the
/// session so every header of a workspace shares its count.
class WorkspaceBadges implements WorkspaceNotificationBadges {
  WorkspaceBadges(this._repositoryOf, {required this.isSignedIn});
  final NotificationsRepository Function(String workspaceId) _repositoryOf;

  /// Read on every refresh: signing in or out does not rebuild this object.
  final bool Function() isSignedIn;
  final _badges = <String, NotificationBadgeController>{};

  @override
  NotificationBadge of(String workspaceId) => _badges.putIfAbsent(
    workspaceId,
    () => NotificationBadgeController(
      _repositoryOf(workspaceId),
      isSignedIn: isSignedIn,
    ),
  );

  void dispose() {
    for (final badge in _badges.values) {
      badge.dispose();
    }
    _badges.clear();
  }
}
