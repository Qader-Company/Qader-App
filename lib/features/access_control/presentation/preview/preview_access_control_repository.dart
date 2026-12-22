import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/team_roles.dart';
import '../../domain/repositories/access_control_repository.dart';

/// Sample roles for the preview route only: never real account data.
/// Changes say that the service is not connected.
class PreviewAccessControlRepository implements AccessControlRepository {
  const PreviewAccessControlRepository();

  static const _pending = Left<Failure, Never>(
    ServerFailure(message: 'service_pending'),
  );

  @override
  Future<Either<Failure, TeamRoles>> roles(
    String workspaceId, {
    String search = '',
    bool? active,
  }) async {
    final text = search.trim().toLowerCase();
    return Right(
      TeamRoles(
        groups: previewTeamRoles.groups,
        roles: [
          for (final role in previewTeamRoles.roles)
            if ((active == null || role.active == active) &&
                (text.isEmpty ||
                    '${role.nameEn} ${role.nameAr}'.toLowerCase().contains(
                      text,
                    )))
              role,
        ],
      ),
    );
  }

  @override
  Future<Either<Failure, void>> createRole(
    String workspaceId,
    RoleDraft role,
  ) async => _pending;

  @override
  Future<Either<Failure, void>> updateRole(
    String workspaceId,
    String roleId,
    RoleDraft role,
  ) async => _pending;

  @override
  Future<Either<Failure, void>> deleteRole(
    String workspaceId,
    String roleId,
  ) async => _pending;

  @override
  Future<Either<Failure, void>> setRoleActive(
    String workspaceId,
    String roleId, {
    required bool active,
  }) async => _pending;
}

PermissionGroup _group(String key, String label, List<String> actions) =>
    PermissionGroup(
      label: label,
      permissions: [
        for (final action in actions)
          RolePermission(id: '$key.${action.toLowerCase()}', label: action),
      ],
    );

final _groups = [
  _group('applications', 'Applications', ['View', 'Manage']),
  _group('interviews', 'Interviews', ['View', 'Schedule', 'Join', 'Cancel']),
  _group('accepted', 'Accepted Talents', ['View', 'Manage']),
  _group('rejected', 'Rejected Talents', [
    'View',
    'Restore',
    'Export',
    'Delete',
  ]),
  _group('team', 'Team Member', ['View', 'Manage']),
];

/// The roles of the "Team Members" frame.
final previewTeamRoles = TeamRoles(
  groups: _groups,
  roles: [
    for (final (id, name, users, active) in [
      ('1', 'Sales', 3, true),
      ('2', 'Recruiter', 2, true),
      ('3', 'Finance', 1, false),
    ])
      TeamRole(
        id: id,
        name: name,
        nameEn: name,
        userType: name,
        users: users,
        active: active,
        permissionIds: {
          for (final group in _groups.take(int.parse(id) + 1))
            for (final permission in group.permissions) permission.id,
        },
      ),
  ],
);
