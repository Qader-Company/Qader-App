/// The "Hiring Requests" list of a workspace.
class HiringRequestList {
  const HiringRequestList({required this.requests, this.workspaceName = ''});
  final String workspaceName;
  final List<HiringRequestSummary> requests;
}

/// One hiring request in the "Hiring Requests" list.
class HiringRequestSummary {
  const HiringRequestSummary({
    required this.id,
    required this.code,
    required this.statusLabel,
    required this.talents,
    required this.progress,
    this.createdAt,
  });
  final String id;
  final String code;

  /// As the backend words it ("Active").
  final String statusLabel;
  final int talents;

  /// Share of its talents that are done, from 0 to 1.
  final double progress;
  final DateTime? createdAt;
}

/// Where one talent of a request stands, as the request's cards show it.
///
/// The API's values are not known yet (UI only): this is the Figma list, to
/// be mapped from the backend's when it is connected.
enum HiringRequestStage {
  waitingForResponse,
  interviewScheduling,
  readyForContract,
  completed,
  cancelled;

  bool get inProgress =>
      this != HiringRequestStage.completed &&
      this != HiringRequestStage.cancelled;
}

/// One talent on a request's page.
class HiringRequestItem {
  const HiringRequestItem({
    required this.id,
    required this.talentCode,
    required this.jobTitle,
    required this.stage,
    required this.salary,
    required this.currency,
    this.contractType = '',
    this.interviewRequired = false,
    this.updatedAt,
  });
  final String id;
  final String talentCode;
  final String jobTitle;
  final HiringRequestStage stage;
  final num salary;
  final String currency;

  /// As the backend words it ("Managed Contract").
  final String contractType;
  final bool interviewRequired;
  final DateTime? updatedAt;
}

/// A hiring request with its talents.
class HiringRequest {
  const HiringRequest({
    required this.id,
    required this.code,
    required this.statusLabel,
    required this.items,
    this.workspaceName = '',
    this.managed = 0,
    this.oneTime = 0,
    this.createdAt,
  });
  final String id;
  final String code;
  final String statusLabel;
  final String workspaceName;
  final int managed;
  final int oneTime;
  final DateTime? createdAt;
  final List<HiringRequestItem> items;
}
