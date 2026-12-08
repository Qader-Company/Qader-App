import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../entities/hiring_item.dart';
import '../entities/hiring_request.dart';
import '../entities/hiring_team.dart';
import '../entities/payment_review.dart';

/// Hiring requests of one workspace. Only reads for now: the screens are
/// built from Figma and not connected to the API yet, so every action shows
/// that the service is pending.
abstract class HiringRepository {
  /// The squad, with the choices of the hiring form.
  Future<Either<Failure, HiringTeam>> team(String workspaceId);

  Future<Either<Failure, PaymentReview>> paymentReview(
    String workspaceId,
    String requestId,
  );

  Future<Either<Failure, HiringItem>> item(String workspaceId, String itemId);

  Future<Either<Failure, HiringRequestList>> requests(String workspaceId);

  /// One request with its talents.
  Future<Either<Failure, HiringRequest>> request(
    String workspaceId,
    String requestId,
  );
}
