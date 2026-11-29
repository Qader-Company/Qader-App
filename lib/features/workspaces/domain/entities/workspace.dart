/// A client workspace (`GET /client/workspaces`).
class Workspace {
  const Workspace({
    required this.id,
    required this.name,
    this.industry = '',
    this.membersCount = 0,
  });

  /// Null when the item has no usable id or name.
  static Workspace? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final name = json['name'];
    if (id is! int || name is! String || name.trim().isEmpty) return null;
    final industries = json['industries'];
    final members = json['members_count'];
    return Workspace(
      id: '$id',
      name: name,
      industry: industries is List
          ? industries
                .whereType<Map<Object?, Object?>>()
                .map((item) => item['name'])
                .whereType<String>()
                .join(', ')
          : '',
      membersCount: members is num ? members.toInt() : 0,
    );
  }

  final String id;
  final String name;

  /// Shown under the name on the workspace cards.
  final String industry;
  final int membersCount;

  /// Up to two letters for the avatar.
  String get initials {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    return words.take(2).map((w) => w[0].toUpperCase()).join();
  }
}
