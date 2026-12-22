import 'package:flutter_test/flutter_test.dart';
import 'package:qader/core/network/api_consumer.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/help_requests/data/repositories/api_help_requests_repository.dart';
import 'package:qader/features/help_requests/domain/entities/help_request_options.dart';
import 'package:qader/features/help_requests/presentation/widgets/help_phone.dart';

class _Api extends Fake implements ApiConsumer {
  _Api(this.response);
  Object? response;
  String? path;
  Object? body;

  @override
  Future<Either<Failure, T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) fromJson,
  }) async {
    this.path = path;
    return Right(fromJson(response));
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
    body = data;
    return Right(fromJson(response));
  }
}

// The test server's answer (GET, 2026-12-13).
const _options = {
  'success': true,
  'data': {
    'help_types': [
      {'value': 'hiring_support', 'label': 'Hiring Support'},
      {'value': 'finding_talent', 'label': 'Finding the Right Talent'},
      {'value': 'other', 'label': 'Other'},
    ],
    'contact_methods': [
      {'value': 'email', 'label': 'Email'},
      {'value': 'whatsapp', 'label': 'WhatsApp'},
    ],
    'defaults': {
      'contact_method': 'email',
      'contact_email': 'client@qader.test',
    },
  },
};

void main() {
  const path = '/client/workspaces/3/help-requests';

  test('reads the help types and the account defaults', () async {
    final api = _Api(_options);
    final options = (await ApiHelpRequestsRepository(
      api,
    ).options('3')).getOrThrow();
    expect(api.path, '$path/options');
    expect(options.types.map((t) => t.label), [
      'Hiring Support',
      'Finding the Right Talent',
      'Other',
    ]);
    expect(options.types.map((t) => t.needsDetails), [false, false, true]);
    expect(options.contact, HelpContact.email);
    expect(options.email, 'client@qader.test');
  });

  test('sends an email request without the phone', () async {
    final api = _Api({'success': true});
    final result = await ApiHelpRequestsRepository(api).send(
      '3',
      const HelpRequestDraft(
        type: 'other',
        contact: HelpContact.email,
        details: ' Need a team ',
        email: 'client@qader.test ',
      ),
    );
    expect(result.isError, isFalse);
    expect(api.path, path);
    expect(api.body, {
      'help_type': 'other',
      'description': 'Need a team',
      'contact_method': 'email',
      'contact_email': 'client@qader.test',
    });
  });

  test('sends a WhatsApp request with the number split', () async {
    final api = _Api({'success': true});
    await ApiHelpRequestsRepository(api).send(
      '3',
      const HelpRequestDraft(
        type: 'hiring_support',
        contact: HelpContact.whatsapp,
        phoneCode: '+20',
        phoneNumber: '1000000000',
      ),
    );
    expect(api.body, {
      'help_type': 'hiring_support',
      'contact_method': 'whatsapp',
      'contact_phone_country_code': '+20',
      'contact_phone_number': '1000000000',
    });
  });

  test('a refused request is a failure', () async {
    final api = _Api({'success': false});
    final result = await ApiHelpRequestsRepository(api).send(
      '3',
      const HelpRequestDraft(type: 'other', contact: HelpContact.email),
    );
    expect(result.getErrorOrThrow().message, 'help_request_invalid_response');
  });

  test('splits international numbers by their calling code', () {
    expect(splitPhone('+20 100 000 0000'), ('+20', '1000000000'));
    expect(splitPhone('+966501234567'), ('+966', '501234567'));
    expect(splitPhone('+971 50 123 4567'), ('+971', '501234567'));
    expect(splitPhone('01000000000'), isNull);
    expect(splitPhone('+20'), isNull);
  });
}
