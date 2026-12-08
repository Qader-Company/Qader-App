import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../entities/help_request_options.dart';

/// Requests for Qader's help with hiring. Only reads for now: the form is
/// built from Figma and not connected to the API yet.
abstract class HelpRequestsRepository {
  Future<Either<Failure, HelpRequestOptions>> options(String workspaceId);
}
