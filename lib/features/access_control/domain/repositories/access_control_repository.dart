import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../entities/team_roles.dart';

/// Roles and permissions of a workspace's team. Only reads for now: the
/// screens are built from Figma and not connected to the API yet.
abstract class AccessControlRepository {
  Future<Either<Failure, TeamRoles>> roles(String workspaceId);
}
