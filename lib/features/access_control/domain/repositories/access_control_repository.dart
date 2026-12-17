import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../entities/team_roles.dart';

/// Roles and permissions of a workspace's team.
abstract class AccessControlRepository {
  /// [search] matches the Arabic or English name; [active] keeps only
  /// active (`true`) or inactive (`false`) roles.
  Future<Either<Failure, TeamRoles>> roles(
    String workspaceId, {
    String search = '',
    bool? active,
  });

  Future<Either<Failure, void>> createRole(String workspaceId, RoleDraft role);

  Future<Either<Failure, void>> updateRole(
    String workspaceId,
    String roleId,
    RoleDraft role,
  );

  Future<Either<Failure, void>> deleteRole(String workspaceId, String roleId);

  Future<Either<Failure, void>> setRoleActive(
    String workspaceId,
    String roleId, {
    required bool active,
  });
}
