import '../../domain/entities/hiring_item.dart';
import '../../domain/entities/hiring_request.dart';

/// Reads the client hiring-requests API (`GET .../hiring-requests` and
/// `GET .../hiring-requests/{id}`) into the screens' entities. Every reader
/// tolerates missing or odd fields; one returns `null` only when the thing
/// has no id.
abstract final class HiringJson {
  /// `data` of the list: `{requests: [...], meta: {...}}`.
  static HiringRequestList? list(Object? data) {
    if (data is! Map || data['requests'] is! List) return null;
    return HiringRequestList(
      requests: [
        for (final raw in data['requests'] as List)
          if (_summary(raw) case final summary?) summary,
      ],
    );
  }

  /// `data` of one request.
  static HiringRequest? request(Object? data) {
    final json = _map(data);
    final id = _id(json['id']);
    if (id == null) return null;
    final items = [
      if (json['items'] is List)
        for (final raw in json['items'] as List) _map(raw),
    ];
    final types = [for (final item in items) _string(item['contract_type'])];
    final completed = _string(json['status']) == 'completed';
    return HiringRequest(
      id: id,
      code: _string(json['reference']),
      statusLabel: _string(json['status_label']),
      workspaceName: _string(_map(json['workspace'])['name']),
      managed: types.where((type) => type == _managed).length,
      oneTime: types
          .where((type) => type.isNotEmpty && type != _managed)
          .length,
      createdAt: _createdAt(json),
      items: [
        for (final item in items)
          if (_requestItem(item, completed: completed) case final value?) value,
      ],
    );
  }

  /// The talent [itemId] of the request in [data].
  static HiringItem? item(Object? data, String itemId) {
    final json = _map(data);
    final requestId = _id(json['id']) ?? '';
    if (json['items'] is! List) return null;
    for (final raw in json['items'] as List) {
      final item = _map(raw);
      if (_id(item['id']) == itemId) return _item(item, requestId);
    }
    return null;
  }

  static const _managed = 'managed';

  static HiringRequestSummary? _summary(Object? raw) {
    final json = _map(raw);
    final id = _id(json['id']);
    if (id == null) return null;
    return HiringRequestSummary(
      id: id,
      code: _string(json['reference']),
      statusLabel: _string(json['status_label']),
      talents: _int(json['items_count']) ?? 0,
      progress: _progress(json['progress']),
      createdAt: _createdAt(json),
    );
  }

  static HiringRequestItem? _requestItem(
    Map<String, dynamic> json, {
    required bool completed,
  }) {
    final id = _id(json['id']);
    if (id == null) return null;
    final talent = _map(json['talent']);
    final offer = _map(json['offer']);
    return HiringRequestItem(
      id: id,
      talentCode: _string(talent['talent_code']),
      jobTitle: _string(_map(talent['job_title'])['name']),
      stage: _stage(_string(json['status']), requestCompleted: completed),
      statusLabel: _string(json['status_label']),
      salary: _num(offer['salary_amount']) ?? 0,
      currency: _currency(offer['currency']),
      contractType: _string(_map(json['contract_configuration'])['name']),
      contractCode: _string(json['contract_type']),
      interviewRequired: json['interview_required'] == true,
      updatedAt: _date(json['updated_at']),
    );
  }

  static HiringItem _item(Map<String, dynamic> json, String requestId) {
    final talent = _map(json['talent']);
    final offer = _map(json['offer']);
    final interview = _map(json['interview']);
    final cancelledAt = _date(json['cancelled_at']);
    final status = _status(json, offer, interview);
    final byClient = status == HiringItemStatus.clientRejected;
    return HiringItem(
      id: _id(json['id']) ?? '',
      requestId: requestId,
      talentId: _id(talent['id']) ?? '',
      talentCode: _string(talent['talent_code']),
      jobTitle: _string(_map(talent['job_title'])['name']),
      seniority: _string(_map(talent['seniority_level'])['label']),
      profile: _profile(talent),
      status: status,
      workType: _string(offer['work_type']),
      workMode: _string(offer['work_mode']),
      location: _string(offer['work_location']),
      contractType: _string(_map(json['contract_configuration'])['name']),
      contractCode: _string(json['contract_type']),
      interviewRequired: json['interview_required'] == true,
      offer: HiringOffer(
        salary: _num(offer['salary_amount']) ?? 0,
        currency: _currency(offer['currency']),
        workMode: _string(offer['work_mode']),
        noticeDays: _int(offer['notice_period_days']),
        sentAt: _date(offer['sent_at']),
        startDay: _string(offer['work_start_day']),
        endDay: _string(offer['work_end_day']),
        startTime: _nullable(offer['work_start_time']),
        endTime: _nullable(offer['work_end_time']),
      ),
      closedAt:
          _date(json['rejected_at']) ??
          _date(byClient ? json['client_decided_at'] : offer['responded_at']),
      rejectionReason: byClient ? _string(json['client_decision_reason']) : '',
      interview: _interview(interview),
      actions: [
        ..._strings(json['available_actions']),
        ..._strings(interview['available_actions']),
      ],
      cancellation: cancelledAt == null
          ? null
          : HiringCancellation(
              by: _name(json['cancelled_by']),
              at: cancelledAt,
              reason: _string(json['cancellation_reason']),
            ),
    );
  }

  static HiringTalentProfile _profile(Map<String, dynamic> talent) {
    final salary = _map(talent['indicative_salary']);
    return HiringTalentProfile(
      years: _int(talent['years_of_experience']),
      gender: _string(talent['gender']),
      noticeDays: _int(talent['notice_period_days']),
      relocates: switch (talent['willing_to_relocate']) {
        final bool value => value,
        _ => null,
      },
      salaryMinimum: _num(salary['minimum']),
      salaryMaximum: _num(salary['maximum']),
      currency: _currency(salary['currency']),
    );
  }

  static HiringInterview? _interview(Map<String, dynamic> json) {
    final start = _date(json['start']);
    final end = _date(json['end']);
    if (start == null || end == null) return null;
    final (cancelledBy, cancelReason) = _cancelledBy(json);
    return HiringInterview(
      id: _id(json['id']) ?? '',
      startsAt: start,
      endsAt: end,
      timeZone: _gmt(start.timeZoneOffset),
      meetingLink: _string(json['meeting_url']),
      cancelReason: cancelReason,
      cancelledBy: cancelledBy,
    );
  }

  /// Whoever answered the interview with a change request, and why.
  static (HiringParty?, String) _cancelledBy(Map<String, dynamic> interview) {
    for (final (party, key) in const [
      (HiringParty.talent, 'talent_response'),
      (HiringParty.client, 'client_response'),
    ]) {
      final response = _map(interview[key]);
      if (_string(response['status']) == 'change_requested') {
        return (party, _string(response['reason']));
      }
    }
    return (null, '');
  }

  /// The day the client made the request, as the dashboard shows it; it can
  /// be submitted later.
  static DateTime? _createdAt(Map<String, dynamic> json) =>
      _date(json['created_at']) ?? _date(json['submitted_at']);

  /// The symbol (`$`), or the code when there is none.
  static String _currency(Object? raw) {
    final currency = _map(raw);
    return _nullable(currency['symbol']) ?? _string(currency['code']);
  }

  /// `GMT+3`, `GMT+5:30`: dates are shown in the phone's time zone.
  static String _gmt(Duration offset) {
    final minutes = offset.inMinutes.abs();
    final rest = minutes % 60;
    return 'GMT${offset.isNegative ? '-' : '+'}${minutes ~/ 60}'
        '${rest == 0 ? '' : ':${'$rest'.padLeft(2, '0')}'}';
  }

  /// Item `status`: pending, offer, interview, accepted, on_hold, rejected,
  /// cancelled or completed (the backend's full list). A talent is hired
  /// when their item is `accepted` and the request is completed: the current
  /// flow leaves such items `accepted`.
  static HiringRequestStage _stage(
    String status, {
    required bool requestCompleted,
  }) => switch (status) {
    'interview' => HiringRequestStage.interviewScheduling,
    'accepted' when requestCompleted => HiringRequestStage.completed,
    'accepted' => HiringRequestStage.readyForContract,
    'completed' => HiringRequestStage.completed,
    'cancelled' || 'rejected' => HiringRequestStage.cancelled,
    _ => HiringRequestStage.waitingForResponse,
  };

  static HiringItemStatus _status(
    Map<String, dynamic> item,
    Map<String, dynamic> offer,
    Map<String, dynamic> interview,
  ) => switch (_string(item['status'])) {
    'on_hold' => HiringItemStatus.onHold,
    'cancelled' => HiringItemStatus.cancelled,
    'rejected' when _string(item['client_decision']) == 'reject' =>
      HiringItemStatus.clientRejected,
    'rejected' => HiringItemStatus.talentRejected,
    'accepted' || 'completed' => HiringItemStatus.accepted,
    'interview' => switch (_string(interview['status'])) {
      'completed' => HiringItemStatus.interviewCompleted,
      'confirmed' || 'in_progress' => HiringItemStatus.interviewScheduled,
      'cancelled' => HiringItemStatus.interviewCancelled,
      _ => HiringItemStatus.waitingForTimes,
    },
    _ => switch (_string(offer['status'])) {
      'rejected' || 'expired' => HiringItemStatus.talentRejected,
      _ => HiringItemStatus.awaitingResponse,
    },
  };

  /// `progress` is a percentage; a share (0 to 1) is kept as it is.
  static double _progress(Object? raw) {
    final value = _num(raw)?.toDouble() ?? 0;
    return (value > 1 ? value / 100 : value).clamp(0, 1).toDouble();
  }

  static String _name(Object? raw) =>
      raw is Map ? _string(raw['full_name']) : _string(raw);
}

List<String> _strings(Object? raw) => [
  if (raw is List) ...raw.whereType<String>(),
];

Map<String, dynamic> _map(Object? raw) =>
    raw is Map ? Map<String, dynamic>.from(raw) : const <String, dynamic>{};

String? _id(Object? raw) {
  if (raw == null) return null;
  final id = '$raw'.trim();
  return id.isEmpty ? null : id;
}

String _string(Object? raw) => _nullable(raw) ?? '';

String? _nullable(Object? raw) => raw is String && raw.trim().isNotEmpty
    ? raw.trim()
    : (raw is num ? '$raw' : null);

num? _num(Object? raw) => raw is num ? raw : num.tryParse('${raw ?? ''}');

int? _int(Object? raw) => _num(raw)?.toInt();

DateTime? _date(Object? raw) =>
    raw is String ? DateTime.tryParse(raw)?.toLocal() : null;
