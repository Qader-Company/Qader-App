/// What the form offers (`GET /client/workspaces/options`).
class WorkspaceOptions {
  const WorkspaceOptions({
    required this.sizeBands,
    required this.socialPlatforms,
  });
  final List<String> sizeBands;
  final List<String> socialPlatforms;
}

class WorkspaceSocialLink {
  const WorkspaceSocialLink({required this.platform, required this.url});
  final String platform;
  final String url;
}

/// A local file picked for the workspace (logo or tax card).
class WorkspaceFile {
  const WorkspaceFile({required this.name, required this.path});
  final String name;
  final String path;
}

/// What the "Create Your Workspace" form sends.
class WorkspaceDraft {
  const WorkspaceDraft({
    required this.name,
    required this.industryIds,
    required this.professionalFieldIds,
    required this.description,
    required this.isCompany,
    required this.countryId,
    required this.sizeBand,
    this.crNumber,
    this.taxCard,
    this.cityId,
    this.websiteUrl,
    this.logo,
    this.socialLinks = const [],
  });
  final String name;
  final List<int> industryIds;
  final List<int> professionalFieldIds;
  final String description;
  final bool isCompany;
  final String? crNumber;
  final WorkspaceFile? taxCard;
  final int countryId;
  final int? cityId;
  final String sizeBand;
  final String? websiteUrl;
  final WorkspaceFile? logo;
  final List<WorkspaceSocialLink> socialLinks;
}
