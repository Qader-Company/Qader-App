import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../core/router/app_router.dart';
import '../domain/entities/app_notification.dart';

/// `notifications_<key>` translated.
String nt(BuildContext context, String key) =>
    'notifications_$key'.tr(context: context);

/// Where tapping [notification] leads, or `null` to stay on the list.
///
/// `hiring_*` notifications point at a hiring item (`target_id`), shown by
/// the offer details screen; `talent_*` ones are about the talent's own
/// application and interview, shown on home. Unknown types stay put.
String? notificationRoute(AppNotification notification) =>
    notificationRouteFor(notification.type, notification.targetId);

/// [notificationRoute] from the raw `type` and `target_id`, shared with
/// push taps, whose data carry the same fields.
String? notificationRouteFor(String type, String? target) {
  if (type.startsWith('hiring_')) {
    return target == null
        ? AppRouter.offers
        : '${AppRouter.offers}/${Uri.encodeComponent(target)}';
  }
  if (type.startsWith('talent_')) return AppRouter.home;
  return null;
}

/// Where tapping a notification of client workspace [workspaceId] leads.
///
/// `hiring_*` ones open their talent when `hiring_request_item_id` names
/// one, otherwise their request: `hiring_request_id`, or `target_id` on
/// older notifications (the backend sends the request id in both). Without
/// a request they open the workspace's requests.
String? workspaceNotificationRoute(
  String workspaceId,
  String type, {
  String? requestId,
  String? itemId,
}) {
  if (!type.startsWith('hiring_')) return null;
  if (requestId == null || requestId.isEmpty) {
    return AppRouter.hiringRequestsOf(workspaceId);
  }
  return itemId == null || itemId.isEmpty
      ? AppRouter.hiringRequestsOf(workspaceId, requestId: requestId)
      : AppRouter.hiringItemOf(workspaceId, requestId, itemId);
}

/// An icon for the kind of event; new backend types get the plain bell.
IconData notificationIcon(String type) {
  if (type.contains('interview')) return Icons.event_outlined;
  if (type.contains('cancelled') ||
      type.contains('expired') ||
      type.contains('rejected')) {
    return Icons.highlight_off;
  }
  if (type.contains('on_hold')) return Icons.pause_circle_outline;
  if (type.contains('resumed')) return Icons.play_circle_outline;
  if (type.contains('decision') || type.contains('accepted')) {
    return Icons.task_alt;
  }
  if (type.contains('offer')) return Icons.work_outline;
  return Icons.notifications_none;
}
