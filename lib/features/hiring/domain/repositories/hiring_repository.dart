import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../entities/hiring_item.dart';
import '../entities/hiring_request.dart';
import '../entities/hiring_team.dart';
import '../entities/payment_review.dart';

/// Hiring requests of one workspace and what the client can do to one of
/// their talents. A [reason] is optional everywhere.
abstract class HiringRepository {
  /// The squad, with the contracts it can be hired on.
  Future<Either<Failure, HiringTeam>> team(String workspaceId);

  /// Takes [talentId] out of the squad; reload to see it.
  Future<Either<Failure, void>> removeFromTeam(
    String workspaceId,
    String talentId,
  );

  /// Creates and submits a hiring request; the new request's id when the
  /// backend returns one.
  Future<Either<Failure, String?>> createRequest(
    String workspaceId,
    List<HiringDraftItem> items,
  );

  Future<Either<Failure, PaymentReview>> paymentReview(
    String workspaceId,
    String requestId,
  );

  /// One talent of request [requestId].
  Future<Either<Failure, HiringItem>> item(
    String workspaceId,
    String requestId,
    String itemId,
  );

  /// [search] is matched by the backend; an empty one lists everything.
  Future<Either<Failure, HiringRequestList>> requests(
    String workspaceId, {
    String search = '',
    HiringRequestStatus? status,
  });

  /// One request with its talents.
  Future<Either<Failure, HiringRequest>> request(
    String workspaceId,
    String requestId,
  );

  Future<Either<Failure, void>> hold(
    String workspaceId,
    String itemId, {
    String? reason,
  });

  Future<Either<Failure, void>> resume(String workspaceId, String itemId);

  Future<Either<Failure, void>> cancel(
    String workspaceId,
    String itemId, {
    String? reason,
  });

  /// The client's answer after the interview: go on with the talent or not.
  Future<Either<Failure, void>> decide(
    String workspaceId,
    String itemId, {
    required bool proceed,
    String? reason,
  });

  /// The client can't attend: Qader proposes new times.
  Future<Either<Failure, void>> requestNewInterviewTime(
    String workspaceId,
    String interviewId, {
    String? reason,
  });
}
