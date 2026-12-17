import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';

/// The signed-in talent's own account.
abstract class AccountRepository {
  /// `DELETE /talent/account`: soft-deletes the account (restorable during
  /// the backend's trash retention) and revokes every token. Right is the
  /// backend's message.
  Future<Either<Failure, String>> deleteAccount();
}
