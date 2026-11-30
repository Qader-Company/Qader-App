import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../entities/marketplace_query.dart';
import '../entities/marketplace_talent.dart';

/// The talents a workspace can hire, and its squad.
abstract class MarketplaceRepository {
  Future<Either<Failure, MarketplaceFilters>> filters(String workspaceId);
  Future<Either<Failure, MarketplacePage>> talents(
    String workspaceId,
    MarketplaceQuery query, {
    int page = 1,
  });
  Future<Either<Failure, MarketplaceProfile>> profile(
    String workspaceId,
    String talentId,
  );

  /// Changes the squad; reload to see it.
  Future<Either<Failure, void>> addToSquad(String workspaceId, String talentId);
  Future<Either<Failure, void>> removeFromSquad(
    String workspaceId,
    String talentId,
  );
}
