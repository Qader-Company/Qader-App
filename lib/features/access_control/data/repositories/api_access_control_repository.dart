import '../../../../core/network/api_consumer.dart';
import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/team_roles.dart';
import '../../domain/repositories/access_control_repository.dart';

/// The client access-control API: a workspace's roles and the permissions
/// they can grant.
class ApiAccessControlRepository implements AccessControlRepository {
  const ApiAccessControlRepository(this._api);
  final ApiConsumer _api;

  static const _invalid = Left<Failure, Never>(
    ServerFailure(message: 'roles_invalid_response'),
  );

  @override
  Future<Either<Failure, TeamRoles>> roles(
    String workspaceId, {
    String search = '',
    bool? active,
  }) async {
    final text = search.trim();
    final (roles, groups) = await (
      _list(
        '${_workspace(workspaceId)}/roles',
        query: {
          // The API takes up to 100 characters.
          if (text.isNotEmpty)
            'search': text.length > 100 ? text.substring(0, 100) : text,
          if (active != null) 'is_active': active ? 1 : 0,
        },
      ),
      _list('${_workspace(workspaceId)}/permissions'),
    ).wait;
    if (roles.isError) return Left(roles.getErrorOrThrow());
    if (groups.isError) return Left(groups.getErrorOrThrow());
    return Right(
      TeamRoles(
        roles: [for (final json in roles.getOrThrow()) _role(json)],
        groups: [for (final json in groups.getOrThrow()) _group(json)],
      ),
    );
  }

  @override
  Future<Either<Failure, void>> createRole(
    String workspaceId,
    RoleDraft role,
  ) => _send(
    _api.post<Object?>(
      '${_workspace(workspaceId)}/roles',
      data: _draft(role),
      contentType: 'application/json',
      fromJson: (raw) => raw,
    ),
  );

  @override
  Future<Either<Failure, void>> updateRole(
    String workspaceId,
    String roleId,
    RoleDraft role,
  ) => _send(
    _api.patch<Object?>(
      _role$(workspaceId, roleId),
      data: _draft(role),
      contentType: 'application/json',
      fromJson: (raw) => raw,
    ),
  );

  @override
  Future<Either<Failure, void>> deleteRole(String workspaceId, String roleId) =>
      _send(
        _api.delete<Object?>(_role$(workspaceId, roleId), fromJson: (r) => r),
      );

  @override
  Future<Either<Failure, void>> setRoleActive(
    String workspaceId,
    String roleId, {
    required bool active,
  }) => _send(
    _api.patch<Object?>(
      '${_role$(workspaceId, roleId)}/status',
      data: {'is_active': active},
      contentType: 'application/json',
      fromJson: (raw) => raw,
    ),
  );

  static String _workspace(String workspaceId) =>
      '/client/access-control/workspaces/${Uri.encodeComponent(workspaceId)}';

  static String _role$(String workspaceId, String roleId) =>
      '${_workspace(workspaceId)}/roles/${Uri.encodeComponent(roleId)}';

  static Map<String, dynamic> _draft(RoleDraft role) => {
    'name_en': role.nameEn.trim(),
    'name_ar': role.nameAr.trim().isEmpty ? null : role.nameAr.trim(),
    'is_active': role.active,
    'permissions': role.permissionIds.toList(),
  };

  Future<Either<Failure, List<Map<String, dynamic>>>> _list(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    final result = await _api.get<Object?>(
      path,
      queryParameters: query == null || query.isEmpty ? null : query,
      fromJson: (raw) => raw,
    );
    if (result.isError) return Left(result.getErrorOrThrow());
    final raw = result.getOrThrow();
    if (raw is! Map || raw['success'] != true || raw['data'] is! List) {
      return _invalid;
    }
    return Right([
      for (final item in raw['data'] as List)
        if (item is Map) Map<String, dynamic>.from(item),
    ]);
  }

  static Future<Either<Failure, void>> _send(
    Future<Either<Failure, Object?>> call,
  ) async => (await call).fold(
    Left.new,
    (raw) =>
        raw is Map && raw['success'] == true ? const Right(null) : _invalid,
  );

  static TeamRole _role(Map<String, dynamic> json) {
    final nameEn = _text(json['name_en']);
    final permissions = json['permissions'];
    return TeamRole(
      id: _text(json['id']),
      name: nameEn.isNotEmpty ? nameEn : _text(json['key']),
      nameEn: nameEn,
      nameAr: _text(json['name_ar']),
      userType: _text(json['key']),
      users: json['members_count'] is num
          ? (json['members_count'] as num).toInt()
          : 0,
      active: json['is_active'] != false,
      protected: json['is_protected'] == true,
      permissionIds: {
        if (permissions is List)
          for (final permission in permissions)
            if (permission is Map)
              _text(permission['value'])
            else if (permission is String)
              permission,
      }..remove(''),
    );
  }

  static PermissionGroup _group(Map<String, dynamic> json) {
    final permissions = json['permissions'];
    return PermissionGroup(
      label: _text(json['label']),
      permissions: [
        if (permissions is List)
          for (final permission in permissions)
            if (permission is Map && _text(permission['value']).isNotEmpty)
              RolePermission(
                id: _text(permission['value']),
                label: _text(permission['label']),
              ),
      ],
    );
  }

  static String _text(Object? value) => value?.toString() ?? '';
}
