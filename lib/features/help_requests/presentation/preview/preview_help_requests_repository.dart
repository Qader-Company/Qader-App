import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/help_request_options.dart';
import '../../domain/repositories/help_requests_repository.dart';

/// Sample choices for the preview route only: never real account data.
class PreviewHelpRequestsRepository implements HelpRequestsRepository {
  const PreviewHelpRequestsRepository();

  @override
  Future<Either<Failure, HelpRequestOptions>> options(
    String workspaceId,
  ) async => const Right(previewHelpOptions);
}

const previewHelpOptions = HelpRequestOptions(
  types: [
    HelpType(value: 'find_talent', label: 'Find the right talent'),
    HelpType(value: 'build_team', label: 'Build a full team'),
    HelpType(value: 'other', label: 'Other', needsDetails: true),
  ],
);
