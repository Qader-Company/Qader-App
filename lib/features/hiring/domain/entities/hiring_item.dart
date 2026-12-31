/// Where hiring one talent of a request stands, as the Figma frames show it.
/// The data layer maps the API's item and interview statuses to it.
enum HiringItemStatus {
  awaitingResponse,
  onHold,
  cancelled,
  talentRejected,

  /// The client turned the talent down.
  clientRejected,
  waitingForTimes,
  interviewScheduled,
  interviewCancelled,
  interviewCompleted,
  accepted,
}

/// Who asked for an interview to be cancelled.
enum HiringParty { client, talent }

/// The three steps of "Hiring Progress".
enum HiringStep { offer, interview, accepted }

/// One talent of a hiring request.
class HiringItem {
  const HiringItem({
    required this.id,
    this.requestId = '',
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
    this.profile,
    this.contractType = '',
    this.contractCode = '',
    this.interviewRequired = false,
    this.closedAt,
    this.rejectionReason = '',
    this.interview,
    this.cancellation,
    this.contact,
    this.contract,
    this.actions,
  });
  final String id;

  /// The request it belongs to: the API reads a talent through its request.
  final String requestId;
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

  /// The API's talent facts; `null` in the preview, whose texts are ready.
  final HiringTalentProfile? profile;
  final String contractType;

  /// Backend code of [contractType]: `managed` or `one_time`.
  final String contractCode;
  final bool interviewRequired;
  final HiringItemStatus status;
  final HiringOffer offer;

  /// When the talent or the client turned the other down.
  final DateTime? closedAt;

  /// Why the client turned the talent down.
  final String rejectionReason;
  final HiringInterview? interview;
  final HiringCancellation? cancellation;
  final HiringContact? contact;
  final HiringContract? contract;

  /// The backend's `available_actions` (`hold`, `resume`, `cancel`,
  /// `submit_decision`), with the interview's own (`accept_schedule`,
  /// `request_schedule_change`) added. `null` in the preview, where the screen derives them from
  /// [status].
  final List<String>? actions;

  /// The client can agree to the proposed interview time.
  bool get canAcceptInterview => actions?.contains('accept_schedule') ?? false;

  HiringStep get step => switch (status) {
    HiringItemStatus.awaitingResponse ||
    HiringItemStatus.onHold ||
    HiringItemStatus.cancelled ||
    HiringItemStatus.talentRejected => HiringStep.offer,
    HiringItemStatus.clientRejected when interview == null => HiringStep.offer,
    HiringItemStatus.accepted => HiringStep.accepted,
    _ => HiringStep.interview,
  };

  /// The process ended at [step] without a hire.
  bool get failed => status == HiringItemStatus.cancelled || rejected;

  /// One side turned the other down, so a replacement can be picked.
  bool get rejected =>
      status == HiringItemStatus.talentRejected ||
      status == HiringItemStatus.clientRejected;

  /// Still running: it can be put on hold or cancelled.
  bool get active => !failed && status != HiringItemStatus.accepted;
}

/// What the talent's own profile says. A field the talent left empty is
/// `null` (or empty) and is not shown.
class HiringTalentProfile {
  const HiringTalentProfile({
    this.years,
    this.gender = '',
    this.noticeDays,
    this.relocates,
    this.salaryMinimum,
    this.salaryMaximum,
    this.currency = '',
  });
  final int? years;

  /// Backend code: `male` or `female`.
  final String gender;
  final int? noticeDays;
  final bool? relocates;
  final num? salaryMinimum, salaryMaximum;
  final String currency;
}

class HiringOffer {
  const HiringOffer({
    required this.salary,
    required this.currency,
    this.workMode = '',
    this.noticePeriod = '',
    this.noticeDays,
    this.sentAt,
    this.workingDays = '',
    this.workingHours = '',
    this.startDay = '',
    this.endDay = '',
    this.startTime,
    this.endTime,
  });
  final num salary;
  final String currency;

  /// Backend code (`remote`, `hybrid`) or, in the preview, ready text.
  final String workMode;

  /// Ready text (preview); the API gives [noticeDays].
  final String noticePeriod;
  final int? noticeDays;
  final DateTime? sentAt;

  /// Ready text (preview); the API gives [startDay] to [endDay] and
  /// [startTime] to [endTime].
  final String workingDays;
  final String workingHours;

  /// Backend day codes (`sunday`).
  final String startDay, endDay;

  /// Time of day, `HH:mm:ss`.
  final String? startTime, endTime;
}

class HiringInterview {
  const HiringInterview({
    this.id = '',
    required this.startsAt,
    required this.endsAt,
    this.timeZone = '',
    this.meetingType = '',
    this.meetingLink = '',
    this.cancelReason = '',
    this.cancelledBy,
  });
  final String id;
  final DateTime startsAt;
  final DateTime endsAt;

  /// As the frames show it: GMT+3.
  final String timeZone;
  final String meetingType;
  final String meetingLink;
  final String cancelReason;

  /// Who [cancelReason] is from; `null` when the backend names neither side.
  final HiringParty? cancelledBy;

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
