import '../../../../core/network/api_consumer.dart';
import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/expert_checkout.dart';
import '../../domain/entities/expert_report.dart';
import '../../domain/entities/marketplace_query.dart';
import '../../domain/entities/marketplace_talent.dart';
import '../../domain/repositories/marketplace_repository.dart';

class ApiMarketplaceRepository implements MarketplaceRepository {
  const ApiMarketplaceRepository(this._api);
  final ApiConsumer _api;
  static const _invalid = Left<Failure, Never>(
    ServerFailure(message: 'marketplace_invalid_response'),
  );

  static String _workspace(String id) =>
      '/client/workspaces/${Uri.encodeComponent(id)}';
  static String marketplacePath(String workspaceId) =>
      '${_workspace(workspaceId)}/talent-marketplace';
  static String squadPath(String workspaceId) =>
      '${_workspace(workspaceId)}/talent-selections';

  @override
  Future<Either<Failure, MarketplaceFilters>> filters(
    String workspaceId,
  ) async {
    final data = await _get('${marketplacePath(workspaceId)}/filters');
    return data.fold(
      Left.new,
      (data) => data is Map
          ? Right(MarketplaceFilters.fromJson(Map<String, dynamic>.from(data)))
          : _invalid,
    );
  }

  @override
  Future<Either<Failure, MarketplacePage>> talents(
    String workspaceId,
    MarketplaceQuery query, {
    int page = 1,
  }) async {
    final data = await _get(
      marketplacePath(workspaceId),
      query: query.toParameters(page: page),
    );
    return data.fold(Left.new, (data) {
      final result = MarketplacePage.fromJson(data);
      return result == null ? _invalid : Right(result);
    });
  }

  @override
  Future<Either<Failure, MarketplaceProfile>> profile(
    String workspaceId,
    String talentId,
  ) async {
    final data = await _get(
      '${marketplacePath(workspaceId)}/${Uri.encodeComponent(talentId)}',
    );
    return data.fold(Left.new, (data) {
      final result = MarketplaceProfile.fromJson(data);
      return result == null ? _invalid : Right(result);
    });
  }

  @override
  Future<Either<Failure, void>> addToSquad(
    String workspaceId,
    String talentId,
  ) async {
    final id = int.tryParse(talentId);
    if (id == null) return _invalid;
    return _acknowledged(
      await _api.post<Object?>(
        squadPath(workspaceId),
        data: {'talent_id': id},
        fromJson: (raw) => raw,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> removeFromSquad(
    String workspaceId,
    String talentId,
  ) async => _acknowledged(
    await _api.delete<Object?>(
      '${squadPath(workspaceId)}/${Uri.encodeComponent(talentId)}',
      fromJson: (raw) => raw,
    ),
  );

  @override
  Future<Either<Failure, ExpertReport?>> expertOpinion(
    String workspaceId,
    String talentId,
  ) async {
    final data = await _get(_expertPath(workspaceId, talentId));
    return data.fold(
      // 403 is "buy it first", not an error.
      (failure) =>
          failure.statusCode == 403 ? const Right(null) : Left(failure),
      (data) {
        final report = data is Map
            ? ExpertReport.fromJson(Map<String, dynamic>.from(data))
            : null;
        return report == null ? _invalid : Right(report);
      },
    );
  }

  @override
  Future<Either<Failure, ExpertCheckout>> buyExpertOpinion(
    String workspaceId,
    String talentId,
  ) async {
    final result = await _api.post<Object?>(
      '${_expertPath(workspaceId, talentId)}/checkout',
      fromJson: (raw) => raw,
    );
    return result.fold(Left.new, (raw) {
      final data = raw is Map && raw['success'] == true ? raw['data'] : null;
      final checkout = data is Map
          ? ExpertCheckout.fromJson(Map<String, dynamic>.from(data))
          : null;
      return checkout == null ? _invalid : Right(checkout);
    });
  }

  @override
  Future<Either<Failure, PaymentState>> payment(
    String workspaceId,
    String reference,
  ) async {
    final data = await _get(
      '${_workspace(workspaceId)}/payments/${Uri.encodeComponent(reference)}',
    );
    return data.fold(
      Left.new,
      (data) => data is Map && data['status'] is String
          ? Right(paymentStateOf(data['status']))
          : _invalid,
    );
  }

  static String _expertPath(String workspaceId, String talentId) =>
      '${marketplacePath(workspaceId)}/'
      '${Uri.encodeComponent(talentId)}/expert-opinion';

  Either<Failure, void> _acknowledged(Either<Failure, Object?> result) =>
      result.fold(
        Left.new,
        (raw) =>
            raw is Map && raw['success'] == true ? const Right(null) : _invalid,
      );

  /// The `data` of a successful answer.
  Future<Either<Failure, Object?>> _get(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    final result = await _api.get<Object?>(
      path,
      queryParameters: query,
      fromJson: (raw) => raw,
    );
    return result.fold(
      Left.new,
      (raw) =>
          raw is Map && raw['success'] == true ? Right(raw['data']) : _invalid,
    );
  }
}
