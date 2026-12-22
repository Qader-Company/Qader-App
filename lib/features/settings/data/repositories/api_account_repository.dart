import '../../../../core/network/api_consumer.dart';
import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/repositories/account_repository.dart';

class ApiAccountRepository implements AccountRepository {
  const ApiAccountRepository(this._api)
    : _path = '/talent/account',
      _checksEligibility = false;

  /// A client's account: it cannot be deleted while it has workspaces, which
  /// the backend tells before the client confirms.
  const ApiAccountRepository.client(this._api)
    : _path = '/client/account',
      _checksEligibility = true;

  final ApiConsumer _api;
  final String _path;
  final bool _checksEligibility;

  @override
  Future<Either<Failure, String?>> deletionBlocker() async {
    if (!_checksEligibility) return const Right(null);
    final result = await _api.get<Object?>(
      '$_path/deletion-eligibility',
      fromJson: (raw) => raw,
    );
    if (result.isError) return Left(result.getErrorOrThrow());
    final raw = result.getOrThrow();
    final data = raw is Map && raw['success'] == true ? raw['data'] : null;
    if (data is! Map || data['can_delete'] is! bool) {
      return const Left(
        ServerFailure(message: 'settings_delete_invalid_response'),
      );
    }
    if (data['can_delete'] == true) return const Right(null);
    final reason = data['blockers'];
    return Right(
      reason is String && reason.trim().isNotEmpty
          ? reason.trim()
          : 'settings_delete_blocked',
    );
  }

  @override
  Future<Either<Failure, String>> deleteAccount() async {
    // Not retried: deleting is not something to repeat on a lost response.
    final result = await _api.delete<Object?>(
      _path,
      data: const {'confirmation': true},
      fromJson: (raw) => raw,
    );
    if (result.isError) return Left(result.getErrorOrThrow());
    final raw = result.getOrThrow();
    if (raw is! Map || raw['success'] != true) {
      return const Left(
        ServerFailure(message: 'settings_delete_invalid_response'),
      );
    }
    final message = raw['message'];
    return Right(message is String ? message.trim() : '');
  }
}
