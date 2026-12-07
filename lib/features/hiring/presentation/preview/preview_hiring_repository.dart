import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/hiring_item.dart';
import '../../domain/entities/hiring_request.dart';
import '../../domain/entities/hiring_team.dart';
import '../../domain/entities/payment_review.dart';
import '../../domain/repositories/hiring_repository.dart';
import 'hiring_preview_data.dart';
import 'hiring_request_preview_data.dart';

/// Sample hiring data from the Figma frames, for preview routes only: never
/// real account data. A talent's id is the name of its [HiringItemStatus]
/// (`awaitingResponse`, `onHold`...), so every frame can be opened.
class PreviewHiringRepository implements HiringRepository {
  const PreviewHiringRepository();

  @override
  Future<Either<Failure, HiringTeam>> team(String workspaceId) async =>
      const Right(previewTeam);

  @override
  Future<Either<Failure, PaymentReview>> paymentReview(
    String workspaceId,
    String requestId,
  ) async => const Right(previewPayment);

  @override
  Future<Either<Failure, HiringItem>> item(
    String workspaceId,
    String itemId,
  ) async {
    for (final status in HiringItemStatus.values) {
      if (status.name == itemId) return Right(previewItem(status));
    }
    return const Left(ServerFailure(message: 'hiring_not_found'));
  }

  @override
  Future<Either<Failure, HiringRequestList>> requests(
    String workspaceId,
  ) async => Right(previewRequests);

  @override
  Future<Either<Failure, HiringRequest>> request(
    String workspaceId,
    String requestId,
  ) async => Right(previewRequest(requestId));
}
