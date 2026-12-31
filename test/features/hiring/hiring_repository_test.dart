import 'package:flutter_test/flutter_test.dart';
import 'package:qader/core/network/api_consumer.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/hiring/data/repositories/api_hiring_repository.dart';
import 'package:qader/features/hiring/domain/entities/hiring_item.dart';
import 'package:qader/features/hiring/domain/entities/hiring_request.dart';

class _Api extends Fake implements ApiConsumer {
  _Api(this.response);
  Object? response;
  Failure? failure;
  String? path;
  Map<String, dynamic>? query;

  @override
  Future<Either<Failure, T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) fromJson,
  }) async {
    this.path = path;
    query = queryParameters;
    return failure == null ? Right(fromJson(response)) : Left(failure!);
  }

  Object? body;

  @override
  Future<Either<Failure, T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    String? authToken,
    String? contentType,
    required T Function(dynamic) fromJson,
  }) async {
    this.path = path;
    body = data;
    return failure == null ? Right(fromJson(response)) : Left(failure!);
  }
}

// Answers of the test server (GET, 2026-12-13), shortened.
const _list = <String, Object?>{
  'success': true,
  'data': {
    'requests': [
      {
        'id': 36,
        'reference': 'HR-2026-MRL2CSMA',
        'status': 'active',
        'status_label': 'Active',
        'workspace': null,
        'items_count': 1,
        'progress': 0,
        'status_counts': <String, Object?>{},
        'available_actions': ['view'],
        'submitted_at': '2026-12-05T10:00:00.000000Z',
        'created_at': '2026-12-02T09:38:14.000000Z',
      },
    ],
    'meta': {'current_page': 1, 'last_page': 1, 'per_page': 15, 'total': 1},
  },
};

Map<String, Object?> _item({
  String status = 'interview',
  Map<String, Object?>? interview = _interview,
  String offerStatus = 'accepted',
}) => {
  'id': 17,
  'reference': 'RI-2026-ZPLDWY2K',
  'status': status,
  'status_label': 'Interview',
  'contract_type': 'managed',
  'contract_configuration': {'name': 'Managed Contract', 'type': 'managed'},
  'interview_required': true,
  'talent': {
    'id': 31,
    'talent_code': 'QDR-MBSNYK40',
    'job_title': {'id': 2, 'name': 'Frontend Developer'},
  },
  'offer': {
    'id': 31,
    'salary_amount': '26500.0000',
    'currency': {'id': 1, 'code': 'EGP', 'symbol': 'E£'},
    'work_type': 'full_time',
    'work_mode': 'hybrid',
    'work_start_day': 'sunday',
    'work_end_day': 'thursday',
    'work_start_time': '09:00:00',
    'work_end_time': '17:00:00',
    'notice_period_days': 30,
    'work_location': 'Cairo, Egypt',
    'status': offerStatus,
    'sent_at': '2026-12-02T09:38:18.000000Z',
    'responded_at': '2026-12-02T09:38:50.000000Z',
  },
  'interview': interview,
  'available_actions': ['view', 'hold', 'cancel', 'submit_decision'],
  'cancellation_reason': null,
  'cancelled_by': null,
  'cancelled_at': null,
  'updated_at': '2026-12-03T10:58:30.000000Z',
};

const _interview = <String, Object?>{
  'id': 11,
  'status': 'completed',
  'status_label': 'Completed',
  'start': '2026-12-02T22:55:00.000000Z',
  'end': '2026-12-02T23:55:00.000000Z',
  'duration_minutes': 60,
  'talent_response': {'status': 'accepted', 'reason': null},
  'meeting_url': 'https://meet.google.com/abc-defg-hij',
  'can_join': false,
};

Map<String, Object?> _request(Map<String, Object?> item) => {
  'success': true,
  'data': {
    'id': 36,
    'reference': 'HR-2026-MRL2CSMA',
    'status': 'active',
    'status_label': 'Active',
    'workspace': {'id': 3, 'name': 'UI Test Workspace'},
    'items_count': 1,
    'progress': 0,
    'items': [item],
    'submitted_at': '2026-12-02T09:38:14.000000Z',
  },
};

void main() {
  test('reads the list of a workspace in one page', () async {
    final api = _Api(_list);
    final list = (await ApiHiringRepository(api).requests('3')).getOrThrow();

    expect(api.path, '/client/workspaces/3/hiring-requests');
    expect(api.query, {'per_page': 100});
    final request = list.requests.single;
    expect(request.id, '36');
    expect(request.code, 'HR-2026-MRL2CSMA');
    expect(request.statusLabel, 'Active');
    expect(request.talents, 1);
    expect(request.progress, 0);
    expect(request.createdAt, DateTime.utc(2026, 12, 2, 9, 38, 14).toLocal());
  });

  test('search and status go to the API', () async {
    final api = _Api(_list);
    await ApiHiringRepository(
      api,
    ).requests('3', search: '  HR-26 ', status: HiringRequestStatus.completed);
    expect(api.query, {
      'per_page': 100,
      'search': 'HR-26',
      'status': 'completed',
    });
    await ApiHiringRepository(api).requests('3', search: 'x' * 120);
    expect((api.query!['search'] as String).length, 100);
  });

  test('progress is a percentage', () async {
    final data = Map<String, Object?>.from(_list['data']! as Map);
    final raw = Map<String, Object?>.from((data['requests']! as List).first);
    raw['progress'] = 50;
    final api = _Api({
      'success': true,
      'data': {
        'requests': [raw],
      },
    });
    final list = (await ApiHiringRepository(api).requests('3')).getOrThrow();
    expect(list.requests.single.progress, .5);
  });

  test('reads one request with its talents', () async {
    final api = _Api(_request(_item()));
    final request = (await ApiHiringRepository(
      api,
    ).request('3', '36')).getOrThrow();

    expect(api.path, '/client/workspaces/3/hiring-requests/36');
    expect(request.workspaceName, 'UI Test Workspace');
    expect(request.managed, 1);
    expect(request.oneTime, 0);
    final item = request.items.single;
    expect(item.id, '17');
    expect(item.talentCode, 'QDR-MBSNYK40');
    expect(item.jobTitle, 'Frontend Developer');
    expect(item.stage, HiringRequestStage.interviewScheduling);
    expect(item.statusLabel, 'Interview');
    expect(item.salary, 26500);
    expect(item.currency, 'E£');
    expect(item.contractType, 'Managed Contract');
    expect(item.interviewRequired, isTrue);
  });

  test('reads one talent through its request', () async {
    final api = _Api(_request(_item()));
    final item = (await ApiHiringRepository(
      api,
    ).item('3', '36', '17')).getOrThrow();

    expect(api.path, '/client/workspaces/3/hiring-requests/36');
    expect(item.requestId, '36');
    expect(item.talentId, '31');
    expect(item.status, HiringItemStatus.interviewCompleted);
    expect(item.workType, 'full_time');
    expect(item.location, 'Cairo, Egypt');
    expect(item.offer.salary, 26500);
    expect(item.offer.noticeDays, 30);
    expect(item.offer.startDay, 'sunday');
    expect(item.offer.endTime, '17:00:00');
    expect(item.interview!.minutes, 60);
    expect(item.interview!.meetingLink, 'https://meet.google.com/abc-defg-hij');
  });

  test('maps the item and interview statuses to the screens', () async {
    Future<HiringItemStatus> status(Map<String, Object?> item) async =>
        (await ApiHiringRepository(
          _Api(_request(item)),
        ).item('3', '36', '17')).getOrThrow().status;

    expect(
      await status(_item(status: 'offer', interview: null, offerStatus: '')),
      HiringItemStatus.awaitingResponse,
    );
    expect(
      await status(
        _item(status: 'offer', interview: null, offerStatus: 'rejected'),
      ),
      HiringItemStatus.talentRejected,
    );
    expect(await status(_item(status: 'on_hold')), HiringItemStatus.onHold);
    expect(
      await status(_item(status: 'cancelled')),
      HiringItemStatus.cancelled,
    );
    expect(await status(_item(status: 'accepted')), HiringItemStatus.accepted);
    expect(
      await status(_item(interview: null)),
      HiringItemStatus.waitingForTimes,
    );
    expect(
      await status(_item(interview: {..._interview, 'status': 'confirmed'})),
      HiringItemStatus.interviewScheduled,
    );
  });

  // Request 36 on the test server (2026-12-28): no `rejected_at` or
  // `rejected_by`, only the client's decision.
  test('tells the client turning a talent down from the talent', () async {
    final api = _Api(
      _request({
        ..._item(status: 'rejected'),
        'client_decision': 'reject',
        'client_decision_reason': 'Skills',
        'client_decided_at': '2026-12-14T13:01:39.000000Z',
        'rejected_at': null,
      }),
    );
    final item = (await ApiHiringRepository(
      api,
    ).item('3', '36', '17')).getOrThrow();
    expect(item.status, HiringItemStatus.clientRejected);
    expect((item.step, item.failed), (HiringStep.interview, true));
    expect(item.rejectionReason, 'Skills');
    expect(item.closedAt, DateTime.utc(2026, 12, 14, 13, 1, 39).toLocal());
  });

  test('a cancelled interview names who asked for it', () async {
    Future<HiringInterview> read(Map<String, Object?> responses) async =>
        (await ApiHiringRepository(
          _Api(
            _request(
              _item(
                interview: {..._interview, 'status': 'cancelled', ...responses},
              ),
            ),
          ),
        ).item('3', '36', '17')).getOrThrow().interview!;
    const change = {'status': 'change_requested', 'reason': 'Travel'};
    const pending = {'status': 'pending', 'reason': null};

    final talent = await read({
      'talent_response': change,
      'client_response': pending,
    });
    expect(
      (talent.cancelledBy, talent.cancelReason),
      (HiringParty.talent, 'Travel'),
    );
    final client = await read({
      'talent_response': pending,
      'client_response': change,
    });
    expect(
      (client.cancelledBy, client.cancelReason),
      (HiringParty.client, 'Travel'),
    );
    final unknown = await read({'client_response': null});
    expect((unknown.cancelledBy, unknown.cancelReason), (null, ''));
    // Times are shown in the phone's zone, and say which.
    expect(unknown.timeZone, matches(RegExp(r'^GMT[+-]\d{1,2}(:\d{2})?$')));
  });

  test('a missing talent or an odd answer is a failure', () async {
    final api = _Api(_request(_item()));
    final repository = ApiHiringRepository(api);
    expect(
      (await repository.item('3', '36', '99')).getErrorOrThrow().message,
      'hiring_not_found',
    );

    api.response = {'success': false};
    expect(
      (await repository.requests('3')).getErrorOrThrow().message,
      'hiring_invalid_response',
    );

    api.failure = const NetworkFailure(message: 'offline');
    expect((await repository.request('3', '36')).isError, isTrue);
  });

  group('actions', () {
    const ws = '/client/workspaces/3';
    late _Api api;
    late ApiHiringRepository repository;
    setUp(() {
      api = _Api({'success': true, 'message': 'Done.'});
      repository = ApiHiringRepository(api);
    });

    test('hold, resume and cancel post to the item', () async {
      expect((await repository.hold('3', '17', reason: ' ')).isError, isFalse);
      expect(api.path, '$ws/hiring-request-items/17/hold');
      expect(api.body, isNull, reason: 'an empty reason is left out');

      await repository.resume('3', '17');
      expect(api.path, '$ws/hiring-request-items/17/resume');

      await repository.cancel('3', '17', reason: 'Filled');
      expect(api.path, '$ws/hiring-request-items/17/cancel');
      expect(api.body, {'reason': 'Filled'});
    });

    test('decide sends proceed or reject', () async {
      await repository.decide('3', '17', proceed: true);
      expect(api.path, '$ws/hiring-request-items/17/decision');
      expect(api.body, {'decision': 'proceed'});

      await repository.decide('3', '17', proceed: false, reason: 'Skills');
      expect(api.body, {'decision': 'reject', 'reason': 'Skills'});
    });

    test('a new interview time goes to the interview', () async {
      await repository.requestNewInterviewTime('3', '11', reason: 'Travel');
      expect(api.path, '$ws/hiring-interviews/11/request-schedule-change');
      expect(api.body, {'reason': 'Travel'});
    });

    test('accepting the proposed time goes to the interview', () async {
      final result = await repository.acceptInterviewTime('3', '11');
      expect(api.path, '$ws/hiring-interviews/11/accept-schedule');
      expect(api.body, isNull);
      expect(result.isError, isFalse);
    });

    test('a refused action is a failure', () async {
      api.response = {'success': false};
      expect((await repository.resume('3', '17')).isError, isTrue);
      api.failure = const ServerFailure(message: 'Not allowed.');
      final result = await repository.resume('3', '17');
      expect(result.getErrorOrThrow().message, 'Not allowed.');
    });
  });

  test(
    "the item carries the talent's profile, empty fields left out",
    () async {
      // The test server's answers for requests 52 and 53.
      Future<HiringItem> read(Map<String, Object?> talent) async {
        final raw = _item();
        raw['talent'] = {...raw['talent']! as Map<String, Object?>, ...talent};
        final result = await ApiHiringRepository(
          _Api(_request(raw)),
        ).item('3', '36', '17');
        return result.getOrThrow();
      }

      final full = await read({
        'seniority_level': {'value': 'senior', 'label': 'Senior'},
        'years_of_experience': '7',
        'gender': 'male',
        'notice_period_days': '30',
        'willing_to_relocate': true,
        'indicative_salary': {
          'minimum': 5000,
          'maximum': 8000,
          'currency': {'id': 4, 'code': 'USD', 'symbol': r'$'},
        },
      });
      expect(full.seniority, 'Senior');
      final profile = full.profile!;
      expect((profile.years, profile.noticeDays), (7, 30));
      expect((profile.gender, profile.relocates), ('male', true));
      expect((profile.salaryMinimum, profile.salaryMaximum), (5000, 8000));
      expect(profile.currency, r'$');

      final empty = await read({'gender': null, 'willing_to_relocate': null});
      expect(empty.seniority, isEmpty);
      expect(empty.profile!.gender, isEmpty);
      expect(empty.profile!.relocates, isNull);
      expect(empty.profile!.salaryMinimum, isNull);
    },
  );

  test('the item keeps the backend actions and the interview id', () async {
    final api = _Api(_request(_item()));
    final item = (await ApiHiringRepository(
      api,
    ).item('3', '36', '17')).getOrThrow();
    expect(item.actions, containsAll(['hold', 'cancel', 'submit_decision']));
    expect(item.interview?.id, '11');
  });

  test('dates go to the API as days', () async {
    final api = _Api(_list);
    await ApiHiringRepository(
      api,
    ).requests('3', from: DateTime(2026, 12, 1), to: DateTime(2026, 12, 31));
    expect(api.query, {
      'per_page': 100,
      'date_from': '2026-12-01',
      'date_to': '2026-12-31',
    });
  });

  // Apidog examples (2026-12-17).
  test('reads the suggested replacements of a rejected talent', () async {
    final api = _Api({
      'success': true,
      'data': {
        'suggested_replacements': [
          {
            'id': 22,
            'talent_code': 'QDR-AB12CD34',
            'job_title': {'id': 10, 'name': 'Backend Developer'},
            'notice_period_days': 30,
            'indicative_salary': {
              'minimum': 5000,
              'maximum': 7000,
              'currency': {
                'id': 1,
                'code': 'USD',
                'symbol': r'$',
                'name': 'US Dollar',
              },
            },
            'is_selected': false,
            'available_actions': ['view_profile', 'add_to_squad'],
          },
          {'talent_code': 'no id'},
        ],
      },
    });
    final result = await ApiHiringRepository(
      api,
    ).suggestedReplacements('3', '17');
    expect(
      api.path,
      '/client/workspaces/3/hiring-request-items/17/suggested-replacements',
    );
    final list = result.getOrThrow();
    expect(list, hasLength(1));
    final suggestion = list.single;
    expect(
      (
        suggestion.talentId,
        suggestion.code,
        suggestion.jobTitle,
        suggestion.noticeDays,
        suggestion.salaryMin,
        suggestion.salaryMax,
        suggestion.currency,
      ),
      ('22', 'QDR-AB12CD34', 'Backend Developer', 30, 5000, 7000, r'$'),
    );

    api.response = {'success': true, 'data': <String, Object?>{}};
    expect(
      (await ApiHiringRepository(api).suggestedReplacements('3', '17')).isError,
      isTrue,
    );
  });

  test('reads a hired talent; 404 means not completed yet', () async {
    final api = _Api({
      'success': true,
      'data': {
        'id': 12,
        'reference': 'RI-2026-YQV3VMRE',
        'talent': {
          'id': 22,
          'talent_code': 'QDR-AB12CD34',
          'full_name': 'Demo Talent',
          'email': 'talent@qader.test',
          'phone_country_code': '+20',
          'phone_number': '1000000000',
          'phone': '+20 1000000000',
          'linkedin_url': 'https://linkedin.com/in/demo-talent',
          'years_of_experience': 7,
          'seniority_level': 'senior',
          'location': 'Cairo, Egypt',
        },
        'job_title': {'id': 10, 'name': 'Senior Backend Developer'},
        'contract_type': 'managed',
        'salary': {
          'amount': '6500.0000',
          'currency': {'id': 1, 'code': 'USD', 'symbol': r'$'},
        },
        'work': {
          'type': 'full_time',
          'mode': 'hybrid',
          'start_day': 'sunday',
          'end_day': 'thursday',
          'start_time': '09:00:00',
          'end_time': '17:00:00',
          'hours': 8,
          'hybrid_work_days': ['thursday'],
          'location': 'Cairo, Egypt',
          'latitude': '30.0444200',
          'longitude': '31.2357120',
        },
        'notice_period_days': 30,
        'contracted_at': '2026-12-17T10:00:00.000000Z',
        'start_date': '2027-01-15',
        'hiring_request': {'id': 30, 'reference': 'HR-2026-QQBCMT8J'},
        'workspace': {'id': 3, 'name': 'Qader Demo Company'},
        'available_actions': ['view'],
      },
    });
    final hired = (await ApiHiringRepository(
      api,
    ).hiredTalent('3', '12')).getOrThrow()!;
    expect(api.path, '/client/workspaces/3/hired-talents/12');
    final contact = hired.contact;
    expect(
      (contact.fullName, contact.email, contact.phone, contact.linkedIn),
      (
        'Demo Talent',
        'talent@qader.test',
        '+20 1000000000',
        'https://linkedin.com/in/demo-talent',
      ),
    );
    expect(contact.location, 'Cairo, Egypt');
    expect((hired.salary, hired.currency), (6500, r'$'));
    expect(hired.startDate, DateTime(2027, 1, 15));

    api.failure = const ServerFailure(message: 'Not found', statusCode: 404);
    expect(
      (await ApiHiringRepository(api).hiredTalent('3', '12')).getOrThrow(),
      isNull,
    );
    api.failure = const ServerFailure(message: 'Denied', statusCode: 403);
    expect(
      (await ApiHiringRepository(api).hiredTalent('3', '12')).isError,
      isTrue,
    );
  });

  // HR-QA-HIRED on the test server (2026-12-21): no contract configuration,
  // and the hired talent stays `accepted` in a completed request.
  test('a completed request counts its accepted talent as done', () async {
    final hired = {
      ..._item(status: 'accepted'),
      'contract_configuration': null,
    };
    Future<HiringRequestItem> read(String status) async {
      final response = _request(hired);
      (response['data']! as Map<String, Object?>)['status'] = status;
      final request = await ApiHiringRepository(
        _Api(response),
      ).request('3', '52');
      return request.getOrThrow().items.single;
    }

    final item = await read('completed');
    expect(item.stage, HiringRequestStage.completed);
    expect((item.contractType, item.contractCode), ('', 'managed'));
    expect((await read('active')).stage, HiringRequestStage.readyForContract);
  });

  test('an item keeps its contract code', () async {
    final api = _Api({
      'success': true,
      'data': {
        'id': 36,
        'items': [_item()],
      },
    });
    final item = (await ApiHiringRepository(
      api,
    ).item('3', '36', '17')).getOrThrow();
    expect(
      (item.contractCode, item.contractType),
      ('managed', 'Managed Contract'),
    );
  });
}
