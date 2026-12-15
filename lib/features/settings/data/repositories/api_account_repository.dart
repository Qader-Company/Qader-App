import '../../../../core/network/api_consumer.dart';
import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/repositories/account_repository.dart';

class ApiAccountRepository implements AccountRepository {
  const ApiAccountRepository(this._api);
  final ApiConsumer _api;

  static const path = '/talent/account';

  @override
  Future<Either<Failure, String>> deleteAccount() async {
    // Not retried: deleting is not something to repeat on a lost response.
    final result = await _api.delete<Object?>(
      path,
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
