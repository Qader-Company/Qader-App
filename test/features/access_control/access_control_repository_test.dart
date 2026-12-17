import 'package:flutter_test/flutter_test.dart';
import 'package:qader/core/network/api_consumer.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/access_control/data/repositories/api_access_control_repository.dart';
import 'package:qader/features/access_control/domain/entities/team_roles.dart';

/// Answers each path with its response and records what was sent.
class _Api extends Fake implements ApiConsumer {
  _Api(this.responses);
  final Map<String, Object?> responses;
  final calls = <String>[];
  Object? body;

  Either<Failure, T> _answer<T>(
    String method,
    String path,
    T Function(dynamic) fromJson,
  ) {
    calls.add('$method $path');
    return Right(fromJson(responses[path] ?? const {'success': true}));
  }

  @override
  Future<Either<Failure, T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) fromJson,
  }) async => _answer('GET', path, fromJson);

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
  Future<Either<Failure, T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    String? authToken,
    String? contentType,
    required T Function(dynamic) fromJson,
  }) async {
    body = data;
    return _answer('PATCH', path, fromJson);
  }

  @override
  Future<Either<Failure, T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) fromJson,
  }) async => _answer('DELETE', path, fromJson);
}

const _base = '/client/access-control/workspaces/3';

// Answers of the test server (GET, 2026-12-13), shortened.
const _roles = {
  'success': true,
  'data': [
    {
      'id': 3,
      'key': 'owner',
      'name_en': 'Owner',
      'name_ar': 'المالك',
      'is_active': true,
      'is_protected': true,
      'members_count': 1,
      'permissions': [
        {'value': 'client.workspace.view', 'label': 'View workspace'},
        {'value': 'client.roles.manage', 'label': 'Manage roles'},
      ],
    },
  ],
};

const _permissions = {
  'success': true,
  'data': [
    {
      'section': 'workspace',
      'label': 'Workspace',
      'permissions': [
        {'value': 'client.workspace.view', 'label': 'View workspace'},
        {'value': 'client.workspace.update', 'label': 'Update workspace'},
      ],
    },
    {
      'section': 'roles',
      'label': 'Roles',
      'permissions': [
        {'value': 'client.roles.view', 'label': 'View roles'},
        {'value': 'client.roles.manage', 'label': 'Manage roles'},
      ],
    },
  ],
};

void main() {
  test('reads the roles with every permission group', () async {
    final api = _Api({
      '$_base/roles': _roles,
      '$_base/permissions': _permissions,
    });
    final team = (await ApiAccessControlRepository(
      api,
    ).roles('3')).getOrThrow();

    final owner = team.roles.single;
    expect(owner.id, '3');
    expect(owner.name, 'Owner');
    expect(owner.nameIn('ar'), 'المالك');
    expect(owner.users, 1);
    expect(owner.active, isTrue);
    expect(owner.protected, isTrue);
    expect(owner.permissionIds, {
      'client.workspace.view',
      'client.roles.manage',
    });
    expect(team.groups.map((g) => g.label), ['Workspace', 'Roles']);
    expect(team.groups.first.permissions.last.id, 'client.workspace.update');
  });

  test('an unexpected answer is a failure', () async {
    final api = _Api({
      '$_base/roles': {'success': true, 'data': {}},
      '$_base/permissions': _permissions,
    });
    final result = await ApiAccessControlRepository(api).roles('3');
    expect(result.getErrorOrThrow().message, 'roles_invalid_response');
  });

  test('changes go to the role', () async {
    final api = _Api({});
    final repository = ApiAccessControlRepository(api);
    const draft = RoleDraft(
      nameEn: ' Sales ',
      permissionIds: {'client.roles.view'},
    );

    await repository.createRole('3', draft);
    expect(api.calls.last, 'POST $_base/roles');
    expect(api.body, {
      'name_en': 'Sales',
      'name_ar': null,
      'is_active': true,
      'permissions': ['client.roles.view'],
    });

    await repository.updateRole('3', '7', draft);
    expect(api.calls.last, 'PATCH $_base/roles/7');

    await repository.setRoleActive('3', '7', active: false);
    expect(api.calls.last, 'PATCH $_base/roles/7/status');
    expect(api.body, {'is_active': false});

    await repository.deleteRole('3', '7');
    expect(api.calls.last, 'DELETE $_base/roles/7');
  });
}
