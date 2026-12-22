/// The workspace home: counters and the latest activity.
///
/// Projects are Figma's: the backend has none yet, so [fromJson] does not
/// read their items and only notes that there is activity.
class WorkspaceDashboard {
  const WorkspaceDashboard({
    this.teamMembers = 0,
    this.activeHiringRequests = 0,
    this.activeContracts = 0,
    this.activeProjects = 0,
    this.recentRequests = const [],
    this.team = const [],
    this.projects = const [],
    this.hasActivity = false,
  });

  factory WorkspaceDashboard.fromJson(Map<String, dynamic> json) {
    int count(String key) => switch (json[key]) {
      final num value => value.toInt(),
      _ => 0,
    };
    bool any(String key) => switch (json[key]) {
      final List<Object?> list => list.isNotEmpty,
      _ => false,
    };
    final requests = count('active_hiring_requests');
    final contracts = count('active_contracts');
    final projects = count('active_projects');
    return WorkspaceDashboard(
      teamMembers: count('team_members'),
      activeHiringRequests: requests,
      activeContracts: contracts,
      activeProjects: projects,
      recentRequests: [
        for (final item in _maps(json['recent_hiring_requests']))
          DashboardHiringRequest(
            id: _text(item['id']),
            title: _text(item['reference']),
            statusLabel: _text(item['status_label']),
            postedAt: DateTime.tryParse(_text(item['created_at']))?.toLocal(),
            candidates: switch (item['items_count']) {
              final num value => value.toInt(),
              _ => 0,
            },
          ),
      ],
      team: [
        for (final item in _maps(json['team'])) DashboardMember.fromJson(item),
      ],
      hasActivity:
          requests + contracts + projects > 0 ||
          any('recent_hiring_requests') ||
          any('team') ||
          any('projects'),
    );
  }

  final int teamMembers;
  final int activeHiringRequests;
  final int activeContracts;
  final int activeProjects;
  final List<DashboardHiringRequest> recentRequests;
  final List<DashboardMember> team;
  final List<DashboardProject> projects;

  /// Something has started, even when its items are not listed here.
  final bool hasActivity;

  /// Nothing started yet: the dashboard offers ways to build the team.
  bool get isEmpty =>
      !hasActivity &&
      recentRequests.isEmpty &&
      team.isEmpty &&
      projects.isEmpty;
}

class DashboardHiringRequest {
  const DashboardHiringRequest({
    this.id = '',
    required this.title,
    this.subtitle = '',
    required this.statusLabel,
    this.postedAt,
    required this.candidates,
  });
  final String id;

  /// The request's reference; the API sends no job title or [subtitle].
  final String title;
  final String subtitle;
  final String statusLabel;
  final DateTime? postedAt;
  final int candidates;
}

/// A hired talent: an accepted item of a completed request.
class DashboardMember {
  const DashboardMember({
    this.itemId = '',
    this.requestId = '',
    required this.name,
    required this.role,
    this.statusLabel = '',
  });

  factory DashboardMember.fromJson(Map<String, dynamic> json) {
    final talent = _map(json['talent']);
    final name = _text(talent['full_name']);
    return DashboardMember(
      itemId: _text(json['id']),
      requestId: _text(_map(json['hiring_request'])['id']),
      name: name.isEmpty ? _text(talent['talent_code']) : name,
      role: _text(_map(json['job_title'])['name']),
    );
  }

  final String itemId;
  final String requestId;
  final String name;
  final String role;

  /// Empty from the API, which sends no status for a hired talent.
  final String statusLabel;
}

class DashboardProject {
  const DashboardProject({
    required this.name,
    required this.category,
    required this.statusLabel,
    required this.teamSize,
  });
  final String name;
  final String category;
  final String statusLabel;
  final int teamSize;
}

String _text(Object? raw) => raw == null ? '' : '$raw'.trim();

Map<String, dynamic> _map(Object? raw) =>
    raw is Map ? Map<String, dynamic>.from(raw) : const <String, dynamic>{};

List<Map<String, dynamic>> _maps(Object? raw) => [
  if (raw is List)
    for (final item in raw)
      if (item is Map) Map<String, dynamic>.from(item),
];
