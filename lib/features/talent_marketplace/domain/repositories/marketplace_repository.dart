import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../entities/expert_report.dart';
import '../entities/marketplace_query.dart';
import '../entities/marketplace_talent.dart';
import '../entities/replacement_offer.dart';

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

  /// The talent's Expert Opinion; `null` while the workspace has no access
  /// to it (403). The app sells nothing: access comes from the backend.
  Future<Either<Failure, ExpertReport?>> expertOpinion(
    String workspaceId,
    String talentId,
  );

  /// Offers [talentId] the place of rejected hiring item [itemId]: a new item
  /// of the same request. Reload the request to see it.
  Future<Either<Failure, void>> sendReplacementOffer(
    String workspaceId,
    String itemId,
    ReplacementOffer offer,
  );
}
