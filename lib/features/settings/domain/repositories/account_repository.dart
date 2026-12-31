import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';

/// The signed-in talent's or client's own account.
abstract class AccountRepository {
  /// Why the account cannot be deleted now, or `null` when it can. The text
  /// is the backend's, or a `settings_*` key when it gives no reason.
  Future<Either<Failure, String?>> deletionBlocker();

  /// `DELETE /<role>/account`: soft-deletes the account (restorable during
  /// the backend's trash retention) and revokes every token. Right is the
  /// backend's message.
  Future<Either<Failure, String>> deleteAccount();
}
