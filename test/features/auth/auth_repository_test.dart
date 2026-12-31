import 'package:qader/features/auth/domain/entities/registration_request.dart';
import 'package:qader/features/auth/presentation/cubit/registration_cubit.dart';
import 'dart:async';
import 'package:qader/features/auth/presentation/cubit/email_verification_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qader/core/network/api_consumer.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/core/storage/app_preferences.dart';
import 'package:qader/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:qader/features/auth/data/repositories/api_auth_repository.dart';
import 'package:qader/features/auth/domain/entities/account_role.dart';
import 'package:qader/features/auth/domain/entities/email_verification_challenge.dart';
import 'package:qader/features/auth/presentation/cubit/auth_session_cubit.dart';

class AuthApi extends Fake implements ApiConsumer {
  Object? response;
  Failure? failure;
  Completer<void>? gate;
  int calls = 0;
  String? path;
  Map<String, dynamic>? body;
  String? credential;
  @override
  Future<Either<Failure, T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    String? authToken,
    String? contentType,
    required T Function(dynamic) fromJson,
  }) async {
    calls++;
    this.path = path;
    body = data as Map<String, dynamic>?;
    credential = authToken;
    await gate?.future;
    return failure == null ? Right(fromJson(response)) : Left(failure!);
  }

  @override
  Future<Either<Failure, T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    String? authToken,
    String? contentType,
    required T Function(dynamic) fromJson,
  }) => post(path, data: data, authToken: authToken, fromJson: fromJson);

  @override
  Future<Either<Failure, T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) fromJson,
  }) async => failure == null ? Right(fromJson(response)) : Left(failure!);
  @override
  Future<Either<Failure, T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) fromJson,
  }) async => failure == null ? Right(fromJson(response)) : Left(failure!);
}

Map<String, Object?> loginResponse({bool verified = true}) => {
  'success': true,
  'data': {
    'user': {
      'id': 2,
      'first_name': 'Test',
      'last_name': 'Talent',
      'email': 'talent@example.test',
      'type': 'talent',
      'is_active': true,
      'email_verified_at': verified ? '2026-01-01T00:00:00Z' : null,
    },
    'access_token': {'token': 'access', 'ttl': 60},
    'refresh_token': {'token': 'refresh', 'ttl': 1440},
  },
};

/// [loginResponse] for a client account: the client folder in Apidog has no
/// response example, and the backend shares one auth response for both
/// roles (`user.type` tells them apart).
Map<String, Object?> clientLoginResponse() {
  final response = loginResponse();
  final user = (response['data'] as Map)['user'] as Map;
  user['type'] = 'client';
  user['last_name'] = 'Client';
  user['email'] = 'client@qader.test';
  return response;
}

Map<String, Object?> registrationResponse() => {
  'success': true,
  'message': 'auth.verify_account',
  'data': {
    'user': {
      'id': 12,
      'first_name': 'Demo',
      'last_name': 'Talent',
      'email': 'talent@example.test',
      'type': 'talent',
      'is_active': false,
      'email_verified_at': null,
    },
    'verification_token': {'token': 'verification-only', 'ttl': 60},
  },
};
const registrationRequest = RegistrationRequest(
  firstName: 'Demo',
  lastName: 'Talent',
  email: 'talent@example.test',
  password: 'password123',
  passwordConfirmation: 'password123',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppPreferences prefs;
  late AuthApi api;
  late ApiAuthRepository repository;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = AppPreferencesImpl(await SharedPreferences.getInstance());
    api = AuthApi()..response = loginResponse();
    repository = ApiAuthRepository(AuthRemoteDataSource(api), prefs);
  });
  test('login parses observed response and saves a complete session', () async {
    final result = await repository.login(
      ' talent@example.test ',
      'password123',
    );
    expect(result.isSuccess, isTrue);
    expect(result.getOrThrow().fullName, 'Test Talent');
    expect(prefs.getToken(), 'access');
    expect(prefs.getRefreshToken(), 'refresh');
    expect(api.path, '/auth/talent/login');
    expect(prefs.getAccountRole(), 'talent');
    expect(api.body, {
      'email': 'talent@example.test',
      'password': 'password123',
    });
    expect(api.credential, '');
  });
  test('Google login sends the ID token and saves the session', () async {
    // The backend answers Social Login like Login.
    final result = await repository.googleLogin(
      'google-id-token',
      name: ' Test Talent ',
    );
    expect(result.getOrThrow().fullName, 'Test Talent');
    expect(prefs.getToken(), 'access');
    expect(prefs.getRefreshToken(), 'refresh');
    expect(api.path, '/auth/talent/social/google/login');
    expect(api.body, {'token': 'google-id-token', 'name': 'Test Talent'});
    expect(api.credential, '');

    // Same checks as Login: no session for an unverified or client account.
    await prefs.logout();
    api.response = loginResponse(verified: false);
    expect((await repository.googleLogin('t')).isError, isTrue);
    expect(prefs.isLoggedIn, isFalse);
    expect(api.body, {'token': 't'});
  });
  test('Google login through the session cubit', () async {
    final cubit = AuthSessionCubit(repository, prefs);
    addTearDown(cubit.close);
    await cubit.googleLogin('google-id-token');
    expect(cubit.state.status, AuthStatus.authenticated);
    expect(cubit.state.user!.email, 'talent@example.test');

    await prefs.logout();
    api.failure = const ServerFailure(message: 'auth.invalid_social_token');
    await cubit.googleLogin('bad');
    expect(cubit.state.status, AuthStatus.failure);
    expect(prefs.isLoggedIn, isFalse);
  });
  test('malformed response cannot create a session', () async {
    api.response = {
      'success': true,
      'data': {
        'access_token': {'token': 'access'},
      },
    };
    expect((await repository.login('email', 'password')).isError, isTrue);
    expect(prefs.isLoggedIn, isFalse);
  });
  test('unverified account is never granted a full session', () async {
    api.response = loginResponse(verified: false);
    expect((await repository.login('email', 'password')).isError, isTrue);
    expect(prefs.isLoggedIn, isFalse);
    expect(prefs.getRefreshToken(), isEmpty);
  });
  test('logout during login discards the late response', () async {
    api.gate = Completer<void>();
    final pending = repository.login('email', 'password');
    await prefs.logout();
    api.gate!.complete();
    expect((await pending).isError, isTrue);
    expect(prefs.isLoggedIn, isFalse);
  });
  test('server logout failure still clears local credentials', () async {
    await prefs.saveToken('access');
    await prefs.saveRefreshToken('refresh');
    api.failure = const NetworkFailure(message: 'offline');
    expect((await repository.logout()).isError, isTrue);
    expect(prefs.isLoggedIn, isFalse);
    expect(prefs.getRefreshToken(), isEmpty);
  });
  test('duplicate submissions issue only one request', () async {
    api.gate = Completer<void>();
    final cubit = AuthSessionCubit(repository, prefs);
    final pending = cubit.login('email', 'password');
    await cubit.login('email', 'password');
    expect(api.calls, 1);
    api.gate!.complete();
    await pending;
    expect(cubit.state.status, AuthStatus.authenticated);
    await cubit.close();
  });
  test('restore retains the session on a temporary network error', () async {
    await prefs.saveToken('access');
    api.failure = const NetworkFailure(message: 'offline');
    final cubit = AuthSessionCubit(repository, prefs);
    await cubit.restore();
    expect(cubit.state.status, AuthStatus.failure);
    expect(prefs.isLoggedIn, isTrue);
    await cubit.close();
  });

  test('client response cannot establish a Talent session', () async {
    final wrongRole = loginResponse();
    ((wrongRole['data'] as Map)['user'] as Map)['type'] = 'client';
    api.response = wrongRole;
    expect((await repository.login('email', 'password')).isError, isTrue);
    expect(prefs.isLoggedIn, isFalse);
  });

  test('restoring an old client session clears it', () async {
    await prefs.saveToken('client-token');
    final wrongRole = loginResponse();
    ((wrongRole['data'] as Map)['user'] as Map)['type'] = 'client';
    api.response = wrongRole;
    expect((await repository.currentUser()).isError, isTrue);
    expect(prefs.isLoggedIn, isFalse);
  });

  test(
    'registration success never authenticates and double submit is ignored',
    () async {
      api.response = registrationResponse();
      api.gate = Completer<void>();
      final cubit = RegistrationCubit(repository);
      const request = RegistrationRequest(
        firstName: 'Demo',
        lastName: 'Talent',
        email: 'talent@example.test',
        password: 'password123',
        passwordConfirmation: 'password123',
      );
      final pending = cubit.submit(request);
      await cubit.submit(request);
      expect(api.calls, 1);
      api.gate!.complete();
      await pending;
      expect(cubit.state.status, RegistrationStatus.success);
      expect(prefs.isLoggedIn, isFalse);
      await cubit.submit(request);
      expect(api.calls, 1);
      await cubit.close();
    },
  );

  test('registration does not accept a non-success envelope', () async {
    api.response = {'message': 'not a success'};
    final result = await repository.register(
      const RegistrationRequest(
        firstName: 'Demo',
        lastName: 'Talent',
        email: 'talent@example.test',
        password: 'password123',
        passwordConfirmation: 'password123',
      ),
    );
    expect(result.isError, isTrue);
    expect(prefs.isLoggedIn, isFalse);
  });
  test(
    'registration saves only verification credentials and rejects malformed data',
    () async {
      api.response = registrationResponse();
      final result = await repository.register(registrationRequest);
      expect(result.getOrThrow().email, 'talent@example.test');
      expect(prefs.getVerificationToken(), 'verification-only');
      expect(prefs.getToken(), isEmpty);
      expect(prefs.getRefreshToken(), isEmpty);
      api.response = {'success': true, 'data': {}};
      expect((await repository.register(registrationRequest)).isError, isTrue);
    },
  );

  test(
    'verification uses its own token, retries errors and clears it only on success',
    () async {
      api.response = registrationResponse();
      final challenge = (await repository.register(
        registrationRequest,
      )).getOrThrow();
      expect(
        (await repository.verifyEmail(challenge, '12345')).isError,
        isTrue,
      );
      expect(api.calls, 1);
      api.failure = const ServerFailure(message: 'Invalid OTP');
      expect(
        (await repository.verifyEmail(challenge, '123456')).isError,
        isTrue,
      );
      expect(api.path, '/auth/talent/email-verification');
      expect(api.body, {'otp': '123456'});
      expect(api.credential, 'verification-only');
      expect(prefs.getVerificationToken(), 'verification-only');
      api.failure = null;
      api.response = {'success': true};
      expect(
        (await repository.verifyEmail(challenge, '123456')).isSuccess,
        isTrue,
      );
      expect(prefs.getVerificationToken(), isEmpty);
      expect(prefs.isLoggedIn, isFalse);
      expect(
        (await repository.verifyEmail(challenge, '123456')).isError,
        isTrue,
      );
    },
  );

  test(
    'an old verification screen cannot use a newer registration token',
    () async {
      api.response = registrationResponse();
      final old = (await repository.register(registrationRequest)).getOrThrow();
      await repository.register(registrationRequest);
      expect((await repository.verifyEmail(old, '123456')).isError, isTrue);
      expect(api.calls, 2);
    },
  );

  test('logout during registration discards the late challenge', () async {
    api.response = registrationResponse();
    api.gate = Completer<void>();
    final pending = repository.register(registrationRequest);
    await prefs.logout();
    api.gate!.complete();
    expect((await pending).isError, isTrue);
    expect(prefs.getVerificationToken(), isEmpty);
  });

  test(
    'resend sends registration email without a session credential',
    () async {
      api.response = registrationResponse();
      final challenge = (await repository.register(
        registrationRequest,
      )).getOrThrow();
      api.response = {'success': true};
      expect(
        (await repository.resendVerificationEmail(challenge)).isSuccess,
        isTrue,
      );
      expect(api.path, '/auth/talent/email-verification/send-otp');
      expect(api.body, {'email': 'talent@example.test'});
      expect(api.credential, '');
      expect(prefs.getVerificationToken(), 'verification-only');
      expect(prefs.isLoggedIn, isFalse);

      api.failure = const NetworkFailure(message: 'offline');
      expect(
        (await repository.resendVerificationEmail(challenge)).isError,
        isTrue,
      );
      expect(prefs.getVerificationToken(), 'verification-only');
      api.failure = null;
      api.response = {'success': false};
      expect(
        (await repository.resendVerificationEmail(challenge)).isError,
        isTrue,
      );

      api.response = {
        'success': true,
        'data': {
          'verification_token': {'token': 'rotated', 'ttl': 60},
        },
      };
      expect(
        (await repository.resendVerificationEmail(challenge)).isSuccess,
        isTrue,
      );
      expect(prefs.getVerificationToken(), 'rotated');
      api.response = {'success': true};
      await repository.verifyEmail(challenge, '123456');
      expect(api.credential, 'rotated');
    },
  );

  test(
    'resend rejects old challenges and late responses after logout',
    () async {
      api.response = registrationResponse();
      final old = (await repository.register(registrationRequest)).getOrThrow();
      final current = (await repository.register(
        registrationRequest,
      )).getOrThrow();
      expect((await repository.resendVerificationEmail(old)).isError, isTrue);
      expect(api.calls, 2);
      api.gate = Completer<void>();
      api.response = {
        'success': true,
        'data': {
          'verification_token': {'token': 'late'},
        },
      };
      final pending = repository.resendVerificationEmail(current);
      await prefs.logout();
      api.gate!.complete();
      expect((await pending).isError, isTrue);
      expect(prefs.getVerificationToken(), isEmpty);
    },
  );

  test(
    'resend and verification cannot overlap and errors allow retry',
    () async {
      api.response = registrationResponse();
      final challenge = (await repository.register(
        registrationRequest,
      )).getOrThrow();
      final cubit = EmailVerificationCubit(repository, challenge);
      api.gate = Completer<void>();
      api.failure = const NetworkFailure(message: 'offline');
      final pending = cubit.resend();
      await cubit.resend();
      await cubit.submit('123456');
      expect(api.calls, 2);
      expect(cubit.state.status, EmailVerificationStatus.resending);
      api.gate!.complete();
      await pending;
      expect(cubit.state.status, EmailVerificationStatus.failure);
      api.failure = null;
      api.response = {'success': true};
      await cubit.resend();
      expect(cubit.state.status, EmailVerificationStatus.resent);
      expect(prefs.isLoggedIn, isFalse);
      await cubit.close();
    },
  );

  group('client', () {
    test('login uses the client endpoint and remembers the role', () async {
      api.response = clientLoginResponse();
      final result = await repository.login(
        'client@qader.test',
        'Password123!',
        role: AccountRole.client,
      );
      expect(result.getOrThrow().role, AccountRole.client);
      expect(api.path, '/auth/client/login');
      expect(api.body, {
        'email': 'client@qader.test',
        'password': 'Password123!',
      });
      expect(prefs.getToken(), 'access');
      expect(prefs.getAccountRole(), 'client');
    });

    test('a talent account cannot sign in as a client', () async {
      final result = await repository.login(
        'talent@example.test',
        'password123',
        role: AccountRole.client,
      );
      expect(result.isError, isTrue);
      expect(result.getErrorOrThrow().message, 'auth_wrong_role');
      expect(prefs.isLoggedIn, isFalse);
      expect(prefs.getAccountRole(), isEmpty);
    });

    test('Google login uses the client endpoint', () async {
      api.response = clientLoginResponse();
      final result = await repository.googleLogin(
        'google-id-token',
        role: AccountRole.client,
      );
      expect(result.isSuccess, isTrue);
      expect(api.path, '/auth/client/social/google/login');
      expect(prefs.getAccountRole(), 'client');
    });

    test('restore keeps a client session', () async {
      await prefs.setAccountRole('client');
      await prefs.saveToken('access');
      api.response = clientLoginResponse();
      final result = await repository.currentUser();
      expect(result.getOrThrow().role, AccountRole.client);
      expect(prefs.isLoggedIn, isTrue);
    });

    test('registration and verification use the client endpoints', () async {
      final response = registrationResponse();
      ((response['data'] as Map)['user'] as Map)['type'] = 'client';
      api.response = response;
      const request = RegistrationRequest(
        firstName: 'New',
        lastName: 'Client',
        email: 'new.client@qader.test',
        password: 'Password123!',
        passwordConfirmation: 'Password123!',
        role: AccountRole.client,
      );
      final challenge = (await repository.register(request)).getOrThrow();
      expect(api.path, '/auth/client/register');
      expect(api.body, {
        'first_name': 'New',
        'last_name': 'Client',
        'email': 'new.client@qader.test',
        'password': 'Password123!',
        'password_confirmation': 'Password123!',
      });
      expect(challenge.role, AccountRole.client);

      api.response = {'success': true};
      await repository.resendVerificationEmail(challenge);
      expect(api.path, '/auth/client/email-verification/send-otp');
      await repository.verifyEmail(challenge, '123456');
      expect(api.path, '/auth/client/email-verification');
      expect(api.credential, 'verification-only');
    });

    test('a talent registration cannot finish as a client', () async {
      api.response = registrationResponse();
      const request = RegistrationRequest(
        firstName: 'New',
        lastName: 'Client',
        email: 'new.client@qader.test',
        password: 'Password123!',
        passwordConfirmation: 'Password123!',
        role: AccountRole.client,
      );
      final result = await repository.register(request);
      expect(result.getErrorOrThrow().message, 'auth_wrong_role');
      expect(
        const EmailVerificationChallenge(email: 'x').role,
        AccountRole.talent,
      );
    });
  });
}
