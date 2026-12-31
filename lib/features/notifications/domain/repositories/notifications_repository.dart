import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../entities/app_notification.dart';

/// In-app notifications of the talent, or of one client workspace.
abstract class NotificationsRepository {
  Future<Either<Failure, NotificationPage>> loadNotifications({
    int page = 1,
    int perPage = 20,
    bool unreadOnly = false,
  });

  Future<Either<Failure, int>> unreadCount();

  Future<Either<Failure, void>> markRead(String id);

  Future<Either<Failure, void>> markAllRead();
}
