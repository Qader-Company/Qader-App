/// A client workspace as the Figma list shows it. Design fields, not the
/// API's: Apidog has no response example yet, so review them with it.
class Workspace {
  const Workspace({
    required this.id,
    required this.name,
    this.industry = '',
    this.membersCount = 0,
  });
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
