import 'package:flutter_test/flutter_test.dart';
import 'package:qader/core/network/api_consumer.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/talent_marketplace/data/repositories/api_marketplace_repository.dart';
import 'package:qader/features/talent_marketplace/domain/entities/marketplace_query.dart';
import 'package:qader/features/talent_marketplace/domain/entities/replacement_offer.dart';

class _Api extends Fake implements ApiConsumer {
  _Api(this.response);
  Object? response;
  Failure? failure;
  String? method;
  String? path;
  Map<String, dynamic>? query;
  Object? body;

  Either<Failure, T> _answer<T>(
    String method,
    String path,
    T Function(dynamic) fromJson,
  ) {
    this.method = method;
    this.path = path;
    return failure == null ? Right(fromJson(response)) : Left(failure!);
  }

  @override
  Future<Either<Failure, T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) fromJson,
  }) async {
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
  }) async {
    body = data;
    return _answer('POST', path, fromJson);
  }

  @override
  Future<Either<Failure, T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) fromJson,
  }) async => _answer('DELETE', path, fromJson);
}

// Answers of the test server (GET, 2026-11-30), shortened.
const _talent = <String, Object?>{
  'id': 10,
  'talent_code': 'QDR-37S2T6CS',
  'image':
      'https://test.api.qadereg.com/storage/images/default-talent-avatar.svg',
  'job_title': {'id': 4, 'name': 'QA Engineer'},
  'professional_field': {'id': 1, 'name': 'Software Development'},
  'seniority_level': {'value': 'mid_level', 'label': 'Mid-Level'},
  'years_of_experience': '5',
  'location': {
    'country': {'id': 1, 'code': 'EG', 'name': 'Egypt'},
    'city': {'id': 1, 'name': 'Cairo'},
  },
  'work_types': [
    {'value': 'full_time', 'label': 'Full Time'},
  ],
  'work_modes': [
    {'value': 'remote', 'label': 'Remote'},
  ],
  'indicative_salary': {
    'minimum': 20000,
    'maximum': 30000,
    'currency': {'id': 1, 'code': 'EGP', 'symbol': 'E£'},
  },
  'top_skills': [
    {'id': 3, 'name': 'JavaScript'},
    {'id': 4, 'name': 'React'},
  ],
  'is_selected': false,
  'available_actions': ['view_profile', 'add_to_squad'],
};
const _profile = <String, Object?>{
  ..._talent,
  'professional_summary': 'ملف تجريبي',
  'gender': 'male',
  'notice_period_days': '30',
  'willing_to_relocate': null,
  'industry_experience': [
    {'id': 1, 'slug': 'technology', 'name': 'Technology & Software'},
  ],
  'skills': [
    {'id': 3, 'name': 'JavaScript'},
  ],
  'tools': <Object>[],
  'languages': [
    {
      'id': 1,
      'name': 'Arabic',
      'proficiency_level': {'value': 'native', 'label': 'Native'},
    },
  ],
  'work_experience': [
    {
      'id': 7,
      'job_title': 'QA Engineer',
      'company_name': 'Qader QA Test',
      'company_url': null,
      'started_at': '2026-10-01',
      'ended_at': null,
      'currently_working': true,
      'responsibilities': null,
    },
  ],
  'projects': [
    {
      'id': 4,
      'name': 'Qader Platform',
      'description': 'Talent registration platform.',
      'url': 'https://project.example.com',
      'images': <Object>[],
    },
  ],
  'expert_opinion_is_available': false,
};

Map<String, Object?> _ok(Object? data) => {'success': true, 'data': data};

void main() {
  test('the list parses a page and sends the documented parameters', () async {
    final api = _Api(
      _ok({
        'data': [
          _talent,
          null,
          {'id': 'x'},
        ],
        'links': {'next': null},
        'meta': {'current_page': 2, 'last_page': 3, 'total': 25},
      }),
    );
    final query = const MarketplaceQuery()
        .withSearch(' backend ')
        .withValue('country_id', '1')
        .toggled('skill_ids', '3')
        .toggled('skill_ids', '4')
        .toggled('work_modes', 'remote');
    final page = (await ApiMarketplaceRepository(
      api,
    ).talents('1', query, page: 2)).getOrThrow();
    expect(api.path, '/client/workspaces/1/talent-marketplace');
    expect(api.query, {
      'page': 2,
      'search': 'backend',
      'country_id': '1',
      'skill_ids[]': ['3', '4'],
      'work_modes[]': ['remote'],
    });
    expect((page.page, page.lastPage, page.total), (2, 3, 25));
    final talent = page.talents.single;
    expect(talent.id, '10');
    expect(talent.code, 'QDR-37S2T6CS');
    expect(talent.jobTitle, 'QA Engineer');
    expect(talent.seniority, 'Mid-Level');
    expect(talent.yearsOfExperience, 5);
    expect(talent.location, 'Cairo, Egypt');
    expect(talent.salary?.minimum, 20000);
    expect(talent.salary?.currency, 'E£');
    expect(talent.topSkills, ['JavaScript', 'React']);
    expect(talent.canView && talent.canAdd, isTrue);
    expect(talent.canRemove, isFalse);
  });

  test('a talent of the squad can be removed, not added', () async {
    // available_actions after POST talent-selections on the test server.
    final profile = (await ApiMarketplaceRepository(
      _Api(
        _ok({
          ..._profile,
          'is_selected': true,
          'available_actions': ['view_profile', 'remove_from_squad'],
        }),
      ),
    ).profile('1', '10')).getOrThrow();
    expect(profile.talent.canRemove, isTrue);
    expect(profile.talent.canAdd, isFalse);
  });

  test('a bare talent does not crash', () async {
    final page = (await ApiMarketplaceRepository(
      _Api(
        _ok({
          'data': [
            {
              'id': 5,
              'job_title': 'x',
              'location': null,
              'indicative_salary': {'minimum': null, 'maximum': null},
              'work_types': 'x',
              'available_actions': null,
              'years_of_experience': null,
            },
          ],
        }),
      ),
    ).talents('1', const MarketplaceQuery())).getOrThrow();
    final talent = page.talents.single;
    expect(talent.salary, isNull);
    expect(talent.location, isEmpty);
    expect(talent.canAdd, isFalse);
    expect(page.total, 1);
  });

  test('the profile parses', () async {
    final api = _Api(_ok(_profile));
    final profile = (await ApiMarketplaceRepository(
      api,
    ).profile('1', '10')).getOrThrow();
    expect(api.path, '/client/workspaces/1/talent-marketplace/10');
    expect(profile.gender, 'male');
    expect(profile.noticePeriodDays, 30);
    expect(profile.willingToRelocate, isNull);
    expect(profile.industries, ['Technology & Software']);
    expect(profile.languages.single.level, 'Native');
    expect(profile.experiences.single.current, isTrue);
    expect(profile.experiences.single.startedAt, DateTime(2026, 10));
    expect(profile.projects.single.url, 'https://project.example.com');
    expect(profile.expertOpinionAvailable, isFalse);
  });

  test('filters keep codes, ids, currencies and city countries', () async {
    final api = _Api(
      _ok({
        'job_titles': [
          {'id': 10, 'name': 'Account Executive'},
        ],
        'seniority_levels': [
          {'value': 'intern', 'label': 'Intern'},
        ],
        'currencies': [
          {'id': 1, 'code': 'EGP', 'symbol': 'E£', 'name': 'Egyptian Pound'},
        ],
        'cities': [
          {'id': 1, 'country_id': '1', 'name': 'Cairo'},
        ],
      }),
    );
    final filters = (await ApiMarketplaceRepository(
      api,
    ).filters('1')).getOrThrow();
    expect(api.path, '/client/workspaces/1/talent-marketplace/filters');
    expect(filters['job_titles'].single.value, '10');
    expect(filters['seniority_levels'].single.value, 'intern');
    expect(filters['currencies'].single.label, 'EGP');
    expect(filters['cities'].single.parent, '1');
    expect(filters['missing'], isEmpty);
  });

  test('squad changes use the documented requests', () async {
    final api = _Api({'success': true});
    final repository = ApiMarketplaceRepository(api);
    expect((await repository.addToSquad('1', '10')).isSuccess, isTrue);
    expect(
      (api.method, api.path),
      ('POST', '/client/workspaces/1/talent-selections'),
    );
    expect(api.body, {'talent_id': 10});
    expect((await repository.removeFromSquad('1', '10')).isSuccess, isTrue);
    expect(
      (api.method, api.path),
      ('DELETE', '/client/workspaces/1/talent-selections/10'),
    );
  });

  test('bad answers and failures come back as failures', () async {
    final api = _Api({'success': false});
    final repository = ApiMarketplaceRepository(api);
    for (final result in [
      await repository.talents('1', const MarketplaceQuery()),
      await repository.profile('1', '1'),
      await repository.filters('1'),
      await repository.addToSquad('1', '1'),
      await repository.removeFromSquad('1', '1'),
    ]) {
      expect(result.getErrorOrThrow().message, 'marketplace_invalid_response');
    }
    api.failure = const NetworkFailure(message: 'offline');
    expect(
      (await repository.profile('1', '1')).getErrorOrThrow(),
      isA<NetworkFailure>(),
    );
  });

  test('the query follows the rules the server enforces', () {
    const query = MarketplaceQuery();
    expect(query.isFiltered, isFalse);
    expect(query.withValue('salary_min', '5').needsCurrency, isTrue);
    expect(query.withValue('sort', 'salary_low_to_high').needsCurrency, isTrue);
    expect(
      query
          .withValue('sort', 'salary_low_to_high')
          .withValue('currency_id', '1')
          .needsCurrency,
      isFalse,
    );
    expect(query.withValue('language_id', '1').needsLanguagePair, isTrue);
    final toggled = query.toggled('skill_ids', '3');
    expect(toggled.isFiltered, isTrue);
    expect(toggled.toggled('skill_ids', '3').isFiltered, isFalse);
    expect(query.withValue('sort', ' ').isFiltered, isFalse);
  });

  group('expert opinion', () {
    // Apidog examples of Get / Purchase Qader Expert Opinion and the
    // payment status.
    const opinion = {
      'success': true,
      'data': {
        'talent_code': 'QDR-9102',
        'ratings': {
          'technical_skills': 4,
          'communication_skills': 5,
          'problem_solving': 4,
          'soft_skills': 5,
        },
        'average_rating': 4.5,
        'recommended_salary': {
          'min': '6500.0000',
          'max': '8500.0000',
          'currency': {'id': 1, 'code': 'USD', 'symbol': r'$'},
        },
        'reports': {
          'hr': 'Demonstrates strong leadership and collaboration.',
          'technical': 'Exhibits advanced technical proficiency.',
          'psychology': 'Displays adaptability and composure under pressure.',
        },
        'final_feedback': 'Recommended for hiring.',
        'tips': [
          {
            'title': 'Expand project details',
            'priority': 'medium',
            'description': 'Explain your role.',
            'display_order': 2,
          },
          {
            'title': 'Highlight measurable impact',
            'priority': 'high',
            'description': 'Add measurable outcomes.',
            'display_order': 1,
          },
        ],
      },
    };

    test('reads the bought report', () async {
      final api = _Api(opinion);
      final report = (await ApiMarketplaceRepository(
        api,
      ).expertOpinion('3', '7')).getOrThrow()!;
      expect(
        api.path,
        '/client/workspaces/3/talent-marketplace/7/expert-opinion',
      );
      expect(report.criteria.map((c) => (c.name, c.score)), [
        ('technical_skills', 4),
        ('communication_skills', 5),
        ('problem_solving', 4),
        ('soft_skills', 5),
      ]);
      expect(report.hrReport, startsWith('Demonstrates'));
      expect(report.finalFeedback, 'Recommended for hiring.');
      expect(report.salary!.min, 6500);
      expect(report.salary!.currency, r'$');
      expect(
        report.tips.map((tip) => tip.title).first,
        'Highlight measurable impact',
      );
    });

    test('403 means no access yet', () async {
      final api = _Api(null)
        ..failure = const ServerFailure(
          message: 'Purchase the expert opinion to view this report.',
          statusCode: 403,
        );
      final result = await ApiMarketplaceRepository(
        api,
      ).expertOpinion('3', '7');
      expect(result.getOrThrow(), isNull);
    });
  });

  test('a replacement offer posts to the rejected item', () async {
    // The 201 body: the new item created for the replacement talent.
    final api = _Api({
      'success': true,
      'message': 'Replacement offer sent successfully.',
      'data': {
        'id': 41,
        'reference': 'RI-2026-RPLC1234',
        'status': 'offer',
        'status_label': 'Offer',
        'contract_type': 'managed',
        'interview_required': true,
      },
    });
    final repository = ApiMarketplaceRepository(api);

    await repository.sendReplacementOffer(
      '3',
      '17',
      const ReplacementOffer.previous('25'),
    );
    expect(
      (api.method, api.path),
      (
        'POST',
        '/client/workspaces/3/hiring-request-items/17/replacement-offers',
      ),
    );
    expect(api.body, {'talent_id': 25, 'use_previous_offer': true});

    final result = await repository.sendReplacementOffer(
      '3',
      '17',
      const ReplacementOffer.terms(
        '25',
        contractType: 'managed',
        interviewRequired: true,
        salary: 6500,
      ),
    );
    expect(result.isError, isFalse);
    expect(api.body, {
      'talent_id': 25,
      'use_previous_offer': false,
      'contract_type': 'managed',
      'interview_required': true,
      'salary_amount': 6500,
    });

    api.failure = const ServerFailure(
      message: 'The salary is outside the talent range.',
      statusCode: 422,
    );
    final refused = await repository.sendReplacementOffer(
      '3',
      '17',
      const ReplacementOffer.previous('25'),
    );
    expect(refused.getErrorOrThrow().statusCode, 422);
  });
}
