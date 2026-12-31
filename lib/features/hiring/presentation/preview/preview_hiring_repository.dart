import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/hiring_follow_up.dart';
import '../../domain/entities/hiring_item.dart';
import '../../domain/entities/hiring_request.dart';
import '../../domain/entities/hiring_team.dart';
import '../../domain/repositories/hiring_repository.dart';
import 'hiring_preview_data.dart';
import 'hiring_request_preview_data.dart';

/// Sample hiring data from the Figma frames, for preview routes only: never
/// real account data. Actions say that the service is not connected. A
/// talent's id is the name of its [HiringItemStatus] (`awaitingResponse`,
/// `onHold`...), so every frame can be opened.
class PreviewHiringRepository implements HiringRepository {
  const PreviewHiringRepository();

  @override
  Future<Either<Failure, HiringTeam>> team(String workspaceId) async =>
      const Right(previewTeam);

  @override
  Future<Either<Failure, HiringItem>> item(
    String workspaceId,
    String requestId,
    String itemId,
  ) async {
    for (final status in HiringItemStatus.values) {
      if (status.name == itemId) return Right(previewItem(status));
    }
    return const Left(ServerFailure(message: 'hiring_not_found'));
  }

  @override
  Future<Either<Failure, HiringRequestList>> requests(
    String workspaceId, {
    String search = '',
    HiringRequestStatus? status,
    DateTime? from,
    DateTime? to,
  }) async {
    // The samples have no status codes: only the search narrows them.
    final text = search.trim().toLowerCase();
    if (text.isEmpty) return Right(previewRequests);
    return Right(
      HiringRequestList(
        workspaceName: previewRequests.workspaceName,
        requests: [
          for (final request in previewRequests.requests)
            if (request.code.toLowerCase().contains(text)) request,
        ],
      ),
    );
  }

  @override
  Future<Either<Failure, HiringRequest>> request(
    String workspaceId,
    String requestId,
  ) async => Right(previewRequest(requestId));

  @override
  Future<Either<Failure, List<ReplacementSuggestion>>> suggestedReplacements(
    String workspaceId,
    String itemId,
  ) async => const Right(previewSuggestions);

  /// The sample accepted talent already carries its details.
  @override
  Future<Either<Failure, HiredTalent?>> hiredTalent(
    String workspaceId,
    String itemId,
  ) async => const Right(null);

  static const _pending = Left<Failure, Never>(
    ServerFailure(message: 'service_pending'),
  );

  @override
  Future<Either<Failure, void>> hold(
    String workspaceId,
    String itemId, {
    String? reason,
  }) async => _pending;

  @override
  Future<Either<Failure, void>> resume(
    String workspaceId,
    String itemId,
  ) async => _pending;

  @override
  Future<Either<Failure, void>> cancel(
    String workspaceId,
    String itemId, {
    String? reason,
  }) async => _pending;

  @override
  Future<Either<Failure, void>> decide(
    String workspaceId,
    String itemId, {
    required bool proceed,
    String? reason,
  }) async => _pending;

  @override
  Future<Either<Failure, void>> acceptInterviewTime(
    String workspaceId,
    String interviewId,
  ) async => _pending;

  @override
  Future<Either<Failure, void>> requestNewInterviewTime(
    String workspaceId,
    String interviewId, {
    String? reason,
  }) async => _pending;

  @override
  Future<Either<Failure, void>> removeFromTeam(
    String workspaceId,
    String talentId,
  ) async => _pending;

  @override
  Future<Either<Failure, String?>> createRequest(
    String workspaceId,
    List<HiringDraftItem> items,
  ) async => _pending;
}
