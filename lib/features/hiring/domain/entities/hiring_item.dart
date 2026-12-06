/// Where hiring one talent of a request stands, as the Figma frames show it.
///
/// The API's statuses are not known yet (UI only); this is the screen's own
/// list, to be mapped from the backend's when it is connected.
enum HiringItemStatus {
  awaitingResponse,
  onHold,
  cancelled,
  talentRejected,
  waitingForTimes,
  interviewScheduled,
  interviewCancelledByTalent,
  interviewCompleted,
  accepted,
}

/// The three steps of "Hiring Progress".
enum HiringStep { offer, interview, accepted }

/// One talent of a hiring request.
class HiringItem {
  const HiringItem({
    required this.id,
    required this.talentId,
    required this.talentCode,
    required this.jobTitle,
    required this.status,
    required this.offer,
    this.seniority = '',
    this.initials = '',
    this.experience = '',
    this.gender = '',
    this.noticePeriod = '',
    this.relocate = '',
    this.workType = '',
    this.workMode = '',
    this.location = '',
    this.salaryRange = '',
    this.contractType = '',
    this.interviewRequired = false,
    this.closedAt,
    this.interview,
    this.cancellation,
    this.contact,
    this.contract,
  });
  final String id;
  final String talentId;
  final String talentCode;
  final String jobTitle;
  final String seniority;
  final String initials;
  final String experience;
  final String gender;
  final String noticePeriod;
  final String relocate;
  final String workType;
  final String workMode;
  final String location;
  final String salaryRange;
  final String contractType;
  final bool interviewRequired;
  final HiringItemStatus status;
  final HiringOffer offer;

  /// When the talent turned the offer down.
  final DateTime? closedAt;
  final HiringInterview? interview;
  final HiringCancellation? cancellation;
  final HiringContact? contact;
  final HiringContract? contract;

  HiringStep get step => switch (status) {
    HiringItemStatus.awaitingResponse ||
    HiringItemStatus.onHold ||
    HiringItemStatus.cancelled ||
    HiringItemStatus.talentRejected => HiringStep.offer,
    HiringItemStatus.accepted => HiringStep.accepted,
    _ => HiringStep.interview,
  };

  /// The process ended at [step] without a hire.
  bool get failed =>
      status == HiringItemStatus.cancelled ||
      status == HiringItemStatus.talentRejected;

  /// Still running: it can be put on hold or cancelled.
  bool get active => !failed && status != HiringItemStatus.accepted;
}

class HiringOffer {
  const HiringOffer({
    required this.salary,
    required this.currency,
    this.workMode = '',
    this.noticePeriod = '',
    this.sentAt,
    this.workingDays = '',
    this.workingHours = '',
  });
  final num salary;
  final String currency;
  final String workMode;
  final String noticePeriod;
  final DateTime? sentAt;
  final String workingDays;
  final String workingHours;
}

class HiringInterview {
  const HiringInterview({
    required this.startsAt,
    required this.endsAt,
    this.timeZone = '',
    this.meetingType = '',
    this.meetingLink = '',
    this.cancelReason = '',
  });
  final DateTime startsAt;
  final DateTime endsAt;

  /// As the frames show it: GMT+3.
  final String timeZone;
  final String meetingType;
  final String meetingLink;
  final String cancelReason;

  int get minutes => endsAt.difference(startsAt).inMinutes;
}

class HiringCancellation {
  const HiringCancellation({
    required this.by,
    required this.at,
    this.reason = '',
  });
  final String by;
  final DateTime at;
  final String reason;
}

class HiringContact {
  const HiringContact({
    required this.fullName,
    this.email = '',
    this.phone = '',
    this.location = '',
    this.linkedIn = '',
  });
  final String fullName;
  final String email;
  final String phone;
  final String location;
  final String linkedIn;
}

class HiringContract {
  const HiringContract({
    required this.statusLabel,
    required this.salary,
    required this.currency,
    this.workMode = '',
    this.workType = '',
    this.workingDays = '',
    this.workingHours = '',
    this.startDate,
  });
  final String statusLabel;
  final num salary;
  final String currency;
  final String workMode;
  final String workType;
  final String workingDays;
  final String workingHours;
  final DateTime? startDate;
}
