import 'package:flutter_test/flutter_test.dart';
import 'package:qader/core/network/api_consumer.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/settings/data/repositories/api_account_repository.dart';
import 'package:qader/features/settings/domain/repositories/account_repository.dart';
import 'package:qader/features/settings/presentation/cubit/delete_account_cubit.dart';

class _Api extends Fake implements ApiConsumer {
  _Api({this.response, this.failure});
  final Object? response;
  final Failure? failure;
  String? path;
  Object? body;
  int calls = 0;

  @override
  Future<Either<Failure, T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) fromJson,
  }) async {
    calls++;
    this.path = path;
    return failure == null ? Right(fromJson(response)) : Left(failure!);
  }

  @override
  Future<Either<Failure, T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) fromJson,
  }) async {
    calls++;
    this.path = path;
    body = data;
    return failure == null ? Right(fromJson(response)) : Left(failure!);
  }
}

class _Repo implements AccountRepository {
  _Repo(this.result, {this.blocker = const Right(null)});
  final Either<Failure, String> result;
  final Either<Failure, String?> blocker;
  int calls = 0;
  @override
  Future<Either<Failure, String?>> deletionBlocker() async => blocker;
  @override
  Future<Either<Failure, String>> deleteAccount() async {
    calls++;
    return result;
  }
}

// Apidog examples of DELETE /talent/account.
const _deleted = {
  'success': true,
  'message': 'Your account has been scheduled for deletion.',
  'data': {
    'deleted_at': '2026-12-15T10:00:00+00:00',
    'restore_until': '2027-01-14T10:00:00+00:00',
    'retention_days': 30,
  },
};

void main() {
  group('ApiAccountRepository', () {
    test('sends the confirmation and returns the message', () async {
      final api = _Api(response: _deleted);
      final result = await ApiAccountRepository(api).deleteAccount();
      expect(api.path, '/talent/account');
      expect(api.body, {'confirmation': true});
      expect(
        result.getOrThrow(),
        'Your account has been scheduled for deletion.',
      );
    });

    test('keeps the backend message of a 409', () async {
      final api = _Api(
        failure: const ServerFailure(
          message:
              'Your account cannot be deleted while it belongs to a '
              'workspace.',
          statusCode: 409,
        ),
      );
      final result = await ApiAccountRepository(api).deleteAccount();
      expect(
        result.getErrorOrThrow().message,
        'Your account cannot be deleted while it belongs to a workspace.',
      );
    });

    test('rejects an unexpected body', () async {
      final result = await ApiAccountRepository(
        _Api(response: {'success': false}),
      ).deleteAccount();
      expect(
        result.getErrorOrThrow().message,
        'settings_delete_invalid_response',
      );
    });
  });

  group('ApiAccountRepository.client', () {
    test('deletes the client account', () async {
      final api = _Api(response: _deleted);
      await ApiAccountRepository.client(api).deleteAccount();
      expect(api.path, '/client/account');
      expect(api.body, {'confirmation': true});
    });

    test('tells why the account cannot be deleted', () async {
      Future<Either<Failure, String?>> ask(Object? response) =>
          ApiAccountRepository.client(
            _Api(response: response),
          ).deletionBlocker();
      // The test server's answer for a client with workspaces.
      const blocked = {
        'success': true,
        'data': {
          'can_delete': false,
          'retention_days': 30,
          'blockers':
              'Delete or leave all workspaces before deleting your account.',
        },
      };
      final api = _Api(response: blocked);
      final reason = await ApiAccountRepository.client(api).deletionBlocker();
      expect(api.path, '/client/account/deletion-eligibility');
      expect(
        reason.getOrThrow(),
        'Delete or leave all workspaces before deleting your account.',
      );
      expect(
        (await ask({
          'success': true,
          'data': {'can_delete': true, 'blockers': null},
        })).getOrThrow(),
        isNull,
      );
      expect(
        (await ask({
          'success': true,
          'data': {'can_delete': false, 'blockers': null},
        })).getOrThrow(),
        'settings_delete_blocked',
      );
      // Never read as "can delete".
      expect((await ask({'success': true, 'data': null})).isError, isTrue);
    });

    test('a talent has no such check', () async {
      final api = _Api();
      final result = await ApiAccountRepository(api).deletionBlocker();
      expect(result.getOrThrow(), isNull);
      expect(api.calls, 0);
    });
  });

  group('DeleteAccountCubit', () {
    test('a blocked account is not offered the confirmation', () async {
      final cubit = DeleteAccountCubit(
        _Repo(const Right('Done.'), blocker: const Right('Has workspaces.')),
      );
      addTearDown(cubit.close);
      expect(await cubit.check(), isFalse);
      expect(cubit.state.blocker, 'Has workspaces.');
      expect(cubit.state.busy, isFalse);
    });

    test('deletes once and keeps the message', () async {
      final repo = _Repo(const Right('Done.'));
      final cubit = DeleteAccountCubit(repo);
      await Future.wait([cubit.delete(), cubit.delete()]);
      expect(repo.calls, 1);
      expect(cubit.state.deleted, isTrue);
      expect(cubit.state.deletedMessage, 'Done.');
      await cubit.delete();
      expect(repo.calls, 1);
      await cubit.close();
    });

    test('a failure can be retried', () async {
      final repo = _Repo(const Left(NetworkFailure(message: 'offline')));
      final cubit = DeleteAccountCubit(repo);
      await cubit.delete();
      expect(cubit.state.failure?.message, 'offline');
      expect(cubit.state.deleting, isFalse);
      await cubit.delete();
      expect(repo.calls, 2);
      await cubit.close();
    });
  });
}
