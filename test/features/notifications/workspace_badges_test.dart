import 'package:flutter_test/flutter_test.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:qader/features/notifications/presentation/cubit/workspace_badges.dart';

class _Counts extends Fake implements NotificationsRepository {
  _Counts(this.count);
  final int count;
  @override
  Future<Either<Failure, int>> unreadCount() async => Right(count);
}

void main() {
  test('each workspace keeps its own count', () async {
    var signedIn = true;
    final badges = WorkspaceBadges(
      (workspace) => _Counts(workspace == '3' ? 13 : 2),
      isSignedIn: () => signedIn,
    );
    addTearDown(badges.dispose);

    expect(badges.of('3'), same(badges.of('3')));
    await badges.of('3').refresh();
    await badges.of('4').refresh();
    expect(badges.of('3').unreadCount.value, 13);
    expect(badges.of('4').unreadCount.value, 2);

    signedIn = false;
    expect(badges.of('3').enabled, isFalse);
    await badges.of('3').refresh();
    expect(badges.of('3').unreadCount.value, 0);
  });
}
