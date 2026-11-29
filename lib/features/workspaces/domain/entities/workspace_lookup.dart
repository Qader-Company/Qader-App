/// An option of a workspace form list (`GET /client/master-data/...`):
/// industry, professional field, country or city.
class WorkspaceLookup {
  const WorkspaceLookup({required this.id, required this.name});

  /// Null for an item without an id or a name, or an inactive one.
  static WorkspaceLookup? fromJson(Object? json) {
    if (json is! Map || json['is_active'] == false) return null;
    final id = json['id'];
    final name = json['name'];
    return id is int && name is String && name.isNotEmpty
        ? WorkspaceLookup(id: id, name: name)
        : null;
  }

  final int id;
  final String name;
}
