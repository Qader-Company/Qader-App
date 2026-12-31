import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../entities/help_request_options.dart';

/// Requests for Qader's help with hiring.
abstract class HelpRequestsRepository {
  Future<Either<Failure, HelpRequestOptions>> options(String workspaceId);

  Future<Either<Failure, void>> send(
    String workspaceId,
    HelpRequestDraft request,
  );
}
