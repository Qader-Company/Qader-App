/// One permission a role can grant.
class RolePermission {
  const RolePermission({required this.id, required this.label});
  final String id;
  final String label;
}

/// Permissions of one area of the platform ("Interviews").
class PermissionGroup {
  const PermissionGroup({required this.label, required this.permissions});
  final String label;
  final List<RolePermission> permissions;
}

/// A role of the workspace's team.
class TeamRole {
  const TeamRole({
    required this.id,
    required this.name,
    this.nameEn = '',
    this.nameAr = '',
    this.userType = '',
    this.users = 0,
    this.active = true,
    this.protected = false,
    this.permissionIds = const {},
  });
  final String id;

  /// In the app language.
  final String name;
  final String nameEn;
  final String nameAr;
  final String userType;
  final int users;
  final bool active;

  /// The workspace owner's role: the backend refuses to change or delete it.
  final bool protected;
  final Set<String> permissionIds;

  /// [nameAr] in Arabic when the role has one, [name] otherwise.
  String nameIn(String languageCode) =>
      languageCode == 'ar' && nameAr.isNotEmpty ? nameAr : name;
}

/// What the role form sends: a new role, or the new state of one.
class RoleDraft {
  const RoleDraft({
    required this.nameEn,
    this.nameAr = '',
    this.active = true,
    this.permissionIds = const {},
  });
  final String nameEn;
  final String nameAr;
  final bool active;
  final Set<String> permissionIds;
}

/// The "Team Members" page: the roles and every permission they can hold.
class TeamRoles {
  const TeamRoles({required this.roles, required this.groups});
  final List<TeamRole> roles;
  final List<PermissionGroup> groups;
}
