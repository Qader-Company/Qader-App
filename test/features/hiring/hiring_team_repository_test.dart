import 'package:flutter_test/flutter_test.dart';
import 'package:qader/core/network/api_consumer.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/hiring/data/repositories/api_hiring_repository.dart';
import 'package:qader/features/hiring/domain/entities/hiring_team.dart';

class _Api extends Fake implements ApiConsumer {
  _Api(this.response);
  Object? response;
  String? method, path;
  Map<String, dynamic>? query;
  Object? body;

  Future<Either<Failure, T>> _answer<T>(
    String method,
    String path,
    T Function(dynamic) fromJson,
  ) async {
    this.method = method;
    this.path = path;
    return Right(fromJson(response));
  }

  @override
  Future<Either<Failure, T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) fromJson,
  }) {
    query = queryParameters;
    return _answer('GET', path, fromJson);
  }

  @override
  Future<Either<Failure, T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    String? authToken,
    String? contentType,
    required T Function(dynamic) fromJson,
  }) {
    body = data;
    return _answer('POST', path, fromJson);
  }

  @override
  Future<Either<Failure, T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) fromJson,
  }) => _answer('DELETE', path, fromJson);
}

// Answer of the test server (GET talent-selections, 2026-12-14), shortened.
const _squad = <String, Object?>{
  'success': true,
  'data': {
    'selections': [
      {
        'id': 10,
        'talent_code': 'QDR-37S2T6CS',
        'image': null,
        'job_title': {'id': 4, 'name': 'QA Engineer'},
        'seniority_level': {'value': 'mid_level', 'label': 'Mid-Level'},
        'years_of_experience': '5',
        'notice_period_days': '30',
        'indicative_salary': {
          'minimum': 20000,
          'maximum': 30000,
          'currency': {
            'id': 1,
            'code': 'EGP',
            'symbol': 'E£',
            'name': 'Egyptian Pound',
          },
        },
        'is_selected': false,
        'available_actions': ['view_profile'],
      },
      {'talent_code': 'no id'},
    ],
    'contract_types': [
      {
        'id': 1,
        'type': 'managed',
        'is_active': true,
        'name': 'Managed Contract',
        'fee': {
          'fixed_amount': '12.0000',
          'fixed_currency': {'id': 1, 'code': 'EGP', 'symbol': 'E£'},
        },
        'defaults': {
          'work_start_day': 'sunday',
          'work_end_day': 'thursday',
          'work_start_time': '09:00:00',
          'work_end_time': '17:00:00',
          'work_hours': 8,
          'work_type': 'full_time',
          'work_mode': 'hybrid',
        },
      },
      {'id': 2, 'type': 'one_time', 'is_active': false, 'name': 'Off'},
    ],
  },
};

void main() {
  test('reads the squad and its contracts', () async {
    final api = _Api(_squad);
    final team = (await ApiHiringRepository(api).team('3')).getOrThrow();
    expect(api.path, '/client/workspaces/3/talent-selections');
    expect(api.query, {'per_page': 50});

    final talent = team.candidates.single;
    expect(
      (talent.talentId, talent.code, talent.jobTitle, talent.seniority),
      ('10', 'QDR-37S2T6CS', 'QA Engineer', 'Mid-Level'),
    );
    expect(talent.yearsOfExperience, 5);
    expect((talent.salaryMinimum, talent.salaryMaximum), (20000, 30000));
    expect(team.currency, 'E£');
    expect(team.currencyName, 'EGP (Egyptian Pound)');
    expect(talent.noticeDays, 30);
    // The only active contract is picked for the client.
    expect(talent.terms.contractType, 'managed');

    final managed = team.contractTypes.single;
    expect((managed.label, managed.managed), ('Managed Contract', true));
    expect((managed.fee, managed.feeCurrency), (12, 'E£'));
    expect(
      (managed.defaults.workMode, managed.defaults.startDay),
      ('hybrid', 'sunday'),
    );
  });

  test('a squad without selections is a failure', () async {
    final api = _Api({'success': true, 'data': <String, Object?>{}});
    final result = await ApiHiringRepository(api).team('3');
    expect(result.getErrorOrThrow().message, 'hiring_invalid_response');
  });

  test('creating sends the API body and reads the id', () async {
    final api = _Api({
      'success': true,
      'data': {'id': 51},
    });
    final result = await ApiHiringRepository(api).createRequest('3', const [
      HiringDraftItem(
        talentId: '10',
        contractType: 'managed',
        interview: true,
        salary: 25000,
      ),
    ]);
    expect(result.getOrThrow(), '51');
    expect(
      (api.method, api.path),
      ('POST', '/client/workspaces/3/hiring-requests'),
    );
    expect(api.body, {
      'items': [
        {
          'talent_id': 10,
          'contract_type': 'managed',
          'interview_required': true,
          'salary_amount': 25000,
        },
      ],
    });
  });

  test('creating without an id in the answer still succeeds', () async {
    final api = _Api({'success': true, 'message': 'ok'});
    final result = await ApiHiringRepository(api).createRequest('3', const [
      HiringDraftItem(
        talentId: '10',
        contractType: 'managed',
        interview: false,
        salary: 1,
      ),
    ]);
    expect(result.getOrThrow(), isNull);
  });

  test('removing a talent deletes it from the squad', () async {
    final api = _Api({'success': true});
    final result = await ApiHiringRepository(api).removeFromTeam('3', '10');
    expect(result.isError, isFalse);
    expect(
      (api.method, api.path),
      ('DELETE', '/client/workspaces/3/talent-selections/10'),
    );
  });
}
