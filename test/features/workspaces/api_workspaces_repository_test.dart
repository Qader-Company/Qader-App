import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qader/core/network/api_consumer.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/workspaces/domain/entities/workspace_dashboard.dart';
import 'package:qader/features/workspaces/data/repositories/api_workspaces_repository.dart';
import 'package:qader/features/workspaces/domain/entities/workspace_draft.dart';

class _Api extends Fake implements ApiConsumer {
  _Api(this.response);
  Object? response;
  Failure? failure;
  String? path;
  Map<String, dynamic>? query;
  FormData? form;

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
    form = data as FormData;
    return failure == null ? Right(fromJson(response)) : Left(failure!);
  }
}

// Answers of the test server (GET, 2026-11-29), shortened.
const _workspaces = {
  'success': true,
  'data': [
    {
      'id': 3,
      'name': 'UI Test Workspace',
      'logo_url': null,
      'industries': [
        {'id': 1, 'slug': 'technology', 'name': 'Technology & Software'},
      ],
      'professional_fields': [
        {'id': 1, 'slug': 'software-development-1', 'name': 'Software'},
      ],
      'status': 'active',
      'status_label': 'Active',
      'is_company': true,
      'cr_number': null,
      'country': {'id': 1, 'code': 'EG', 'name': 'Egypt'},
      'city': null,
      'size_band': '1-10',
      'social_links': <Object>[],
      'members_count': 1,
    },
  ],
};
const _dashboard = {
  'success': true,
  'data': {
    'workspace_id': 3,
    'team_members': 1,
    'active_hiring_requests': 0,
    'active_contracts': 0,
    'active_projects': 0,
    'recent_hiring_requests': <Object>[],
    'team': <Object>[],
    'projects': <Object>[],
  },
};

void main() {
  test('the workspace list parses the server answer', () async {
    final api = _Api(_workspaces);
    final list = (await ApiWorkspacesRepository(api).workspaces()).getOrThrow();
    expect(api.path, '/client/workspaces');
    expect(list.single.id, '3');
    expect(list.single.name, 'UI Test Workspace');
    expect(list.single.industry, 'Technology & Software');
    expect(list.single.membersCount, 1);
  });

  test('broken items are skipped and missing fields tolerated', () async {
    final list = (await ApiWorkspacesRepository(
      _Api({
        'success': true,
        'data': [
          null,
          {'id': 'x', 'name': 'No id'},
          {'id': 5, 'name': null},
          {'id': 6, 'name': 'Bare', 'industries': 'x', 'members_count': null},
        ],
      }),
    ).workspaces()).getOrThrow();
    expect(list.single.name, 'Bare');
    expect(list.single.industry, isEmpty);
    expect(list.single.membersCount, 0);
  });

  test('the dashboard parses counters; only activity makes it full', () async {
    final api = _Api(_dashboard);
    final repository = ApiWorkspacesRepository(api);
    final empty = (await repository.dashboard('3')).getOrThrow();
    expect(api.path, '/client/workspaces/3/dashboard');
    expect(empty.teamMembers, 1);
    expect(empty.isEmpty, isTrue);

    api.response = {
      'success': true,
      'data': {
        ..._dashboard['data']! as Map<String, Object>,
        'active_hiring_requests': 2,
        // Projects have no items yet: noted as activity, not read.
        'projects': [
          {'anything': true},
        ],
      },
    };
    final busy = (await repository.dashboard('3')).getOrThrow();
    expect(busy.activeHiringRequests, 2);
    expect(busy.isEmpty, isFalse);
    expect(busy.projects, isEmpty);
  });

  test('the dashboard lists its latest requests and hired talents', () async {
    final api = _Api({
      'success': true,
      'data': {
        ..._dashboard['data']! as Map<String, Object>,
        'recent_hiring_requests': [
          {
            'id': 53,
            'reference': 'HR-QA-INTERVIEW',
            'status': 'active',
            'status_label': 'Active',
            'items_count': 1,
            'progress': 0,
            'created_at': '2026-12-17T14:58:41.000000Z',
          },
          {'id': null, 'items_count': 'x', 'created_at': 'soon'},
          'broken',
        ],
        'team': [
          {
            'id': 29,
            'reference': 'RI-QA-HIRED',
            'talent': {
              'id': 1,
              'talent_code': 'QDR-I29ZFD0M',
              'full_name': 'Demo Talent',
            },
            'job_title': {'id': 1, 'name': 'Software Engineer'},
            'hiring_request': {'id': 52, 'reference': 'HR-QA-HIRED'},
          },
          {
            'id': 30,
            'talent': {'talent_code': 'QDR-1', 'full_name': null},
            'job_title': null,
            'hiring_request': null,
          },
        ],
      },
    });
    final dashboard = (await ApiWorkspacesRepository(
      api,
    ).dashboard('3')).getOrThrow();
    final [request, broken] = dashboard.recentRequests;
    expect(request.id, '53');
    expect(request.title, 'HR-QA-INTERVIEW');
    expect(request.statusLabel, 'Active');
    expect(request.candidates, 1);
    expect(request.postedAt?.toUtc(), DateTime.utc(2026, 12, 17, 14, 58, 41));
    expect(broken.id, isEmpty);
    expect(broken.postedAt, isNull);
    final [member, unnamed] = dashboard.team;
    expect(member.name, 'Demo Talent');
    expect(member.role, 'Software Engineer');
    expect((member.itemId, member.requestId), ('29', '52'));
    expect(unnamed.name, 'QDR-1');
    expect(unnamed.requestId, isEmpty);
    expect(dashboard.isEmpty, isFalse);
  });

  test('a recent request is named after the jobs it asks for', () {
    // The test server's `positions`, plus a request for several jobs.
    Map<String, Object?> position(String job, String? field, String mode) => {
      'item_id': 1,
      'job_title': {'id': 1, 'name': job},
      'professional_field': field == null ? null : {'id': 1, 'name': field},
      'work_mode': mode,
    };
    DashboardHiringRequest read(List<Object?> positions) =>
        DashboardHiringRequest.fromJson({
          'id': 1,
          'reference': 'HR-1',
          'positions': positions,
        });
    const software = 'Software Development';

    final one = read([
      position('Software Engineer', null, 'hybrid'),
      position('Software Engineer', software, 'hybrid'),
    ]);
    expect((one.title, one.subtitle), ('Software Engineer', software));
    expect(one.workModes, ['hybrid']);
    final many = read([
      position('Software Engineer', software, 'hybrid'),
      position('Frontend Developer', software, 'remote'),
      'broken',
    ]);
    expect((many.title, many.subtitle), ('Software Engineer +1', software));
    expect(many.workModes, ['hybrid', 'remote']);
    expect(read(const []).title, 'HR-1');
  });

  test('form lists and options come from the server', () async {
    final api = _Api({
      'success': true,
      'data': [
        {'id': 3, 'country_id': '1', 'name': 'Alexandria', 'is_active': true},
        {'id': 9, 'country_id': '1', 'name': 'Closed', 'is_active': false},
      ],
    });
    final repository = ApiWorkspacesRepository(api);
    expect((await repository.cities(1)).getOrThrow().single.name, 'Alexandria');
    expect(api.path, '/client/master-data/cities');
    expect(api.query, {'country_id': 1});
    await repository.industries();
    expect(api.path, '/client/master-data/industries');
    await repository.professionalFields();
    expect(api.path, '/client/master-data/professional-fields');
    await repository.countries();
    expect(api.path, '/client/master-data/countries');

    api.response = {
      'success': true,
      'data': {
        'size_bands': ['1-10', '11-50'],
        'social_platforms': ['linkedin', 'x'],
        'member_statuses': ['active', 'suspended'],
      },
    };
    final options = (await repository.options()).getOrThrow();
    expect(api.path, '/client/workspaces/options');
    expect(options.sizeBands, ['1-10', '11-50']);
    expect(options.socialPlatforms, ['linkedin', 'x']);
  });

  test('create sends the multipart fields Apidog documents', () async {
    final dir = await Directory.systemTemp.createTemp('workspace');
    addTearDown(() => dir.delete(recursive: true));
    final logo = File('${dir.path}/logo.png')..writeAsBytesSync([1, 2, 3]);
    final api = _Api({'success': true, 'data': <String, Object>{}});
    final result = await ApiWorkspacesRepository(api).create(
      WorkspaceDraft(
        name: 'Qader Technology',
        industryIds: const [1, 2],
        professionalFieldIds: const [3],
        description: 'Digital products',
        isCompany: true,
        crNumber: '123',
        countryId: 1,
        sizeBand: '11-50',
        logo: WorkspaceFile(name: 'logo.png', path: logo.path),
        socialLinks: const [WorkspaceSocialLink(platform: 'x', url: 'x.com/q')],
      ),
    );
    expect(result.isSuccess, isTrue);
    expect(api.path, '/client/workspaces');
    expect(Map.fromEntries(api.form!.fields), {
      'name': 'Qader Technology',
      'description': 'Digital products',
      'is_company': '1',
      'cr_number': '123',
      'country_id': '1',
      'size_band': '11-50',
      'industry_ids[0]': '1',
      'industry_ids[1]': '2',
      'professional_field_ids[0]': '3',
      'social_links[0][platform]': 'x',
      'social_links[0][url]': 'x.com/q',
    });
    expect(api.form!.files.single.key, 'logo');
    expect(api.form!.files.single.value.filename, 'logo.png');
  });

  test('a missing file, a bad answer and a failure come back', () async {
    final api = _Api({'success': false});
    final repository = ApiWorkspacesRepository(api);
    const draft = WorkspaceDraft(
      name: 'n',
      industryIds: [1],
      professionalFieldIds: [1],
      description: 'd',
      isCompany: false,
      countryId: 1,
      sizeBand: '1-10',
    );
    expect(
      (await repository.create(draft)).getErrorOrThrow().message,
      'workspace_invalid_response',
    );
    for (final result in [
      await repository.workspaces(),
      await repository.dashboard('3'),
      await repository.options(),
      await repository.countries(),
    ]) {
      expect(result.isError, isTrue);
    }
    final missing = await repository.create(
      const WorkspaceDraft(
        name: 'n',
        industryIds: [1],
        professionalFieldIds: [1],
        description: 'd',
        isCompany: false,
        countryId: 1,
        sizeBand: '1-10',
        logo: WorkspaceFile(name: 'x.png', path: '/no/such/file.png'),
      ),
    );
    expect(missing.getErrorOrThrow().message, 'workspace_file_unreadable');
    api.failure = const NetworkFailure(message: 'offline');
    expect(
      (await repository.workspaces()).getErrorOrThrow(),
      isA<NetworkFailure>(),
    );
  });
}
