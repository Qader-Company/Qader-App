/// The workspace home: counters and the latest activity.
///
/// The counters are the API's. The items are Figma's: the API has only been
/// seen with empty lists, so [fromJson] does not read items and only notes
/// that there is activity.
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
    required this.title,
    required this.subtitle,
    required this.statusLabel,
    required this.postedAt,
    required this.candidates,
  });
  final String title;
  final String subtitle;
  final String statusLabel;
  final DateTime postedAt;
  final int candidates;
}

class DashboardMember {
  const DashboardMember({
    required this.name,
    required this.role,
    required this.statusLabel,
  });
  final String name;
  final String role;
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
