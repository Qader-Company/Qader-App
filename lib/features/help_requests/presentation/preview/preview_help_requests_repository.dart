import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/help_request_options.dart';
import '../../domain/repositories/help_requests_repository.dart';

/// Sample choices for the preview route only: never real account data.
/// Sending says that the service is not connected.
class PreviewHelpRequestsRepository implements HelpRequestsRepository {
  const PreviewHelpRequestsRepository();

  @override
  Future<Either<Failure, HelpRequestOptions>> options(
    String workspaceId,
  ) async => const Right(previewHelpOptions);

  @override
  Future<Either<Failure, void>> send(
    String workspaceId,
    HelpRequestDraft request,
  ) async => const Left(ServerFailure(message: 'service_pending'));
}

const previewHelpOptions = HelpRequestOptions(
  types: [
    HelpType(value: 'find_talent', label: 'Find the right talent'),
    HelpType(value: 'build_team', label: 'Build a full team'),
    HelpType(value: 'other', label: 'Other', needsDetails: true),
  ],
);
