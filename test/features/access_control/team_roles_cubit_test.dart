import 'package:flutter_test/flutter_test.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/access_control/domain/entities/team_roles.dart';
import 'package:qader/features/access_control/presentation/cubit/team_roles_cubit.dart';
import 'package:qader/features/access_control/presentation/preview/preview_access_control_repository.dart';

/// Counts reads and records the last change; fails changes on demand.
class _Repository extends PreviewAccessControlRepository {
  int reads = 0;
  String? changed;
  Failure? failure;

  @override
  Future<Either<Failure, TeamRoles>> roles(
    String workspaceId, {
    String search = '',
    bool? active,
  }) {
    reads++;
    asked = (search, active);
    return super.roles(workspaceId, search: search, active: active);
  }

  /// The search and filter of the last read.
  (String, bool?)? asked;

  @override
  Future<Either<Failure, void>> setRoleActive(
    String workspaceId,
    String roleId, {
    required bool active,
  }) async {
    changed = '$roleId $active';
    return failure == null ? const Right(null) : Left(failure!);
  }
}

void main() {
  late _Repository repository;
  late TeamRolesCubit cubit;
  setUp(() async {
    repository = _Repository();
    cubit = TeamRolesCubit(repository, '3');
    await cubit.load();
  });
  tearDown(() => cubit.close());

  test('a change is sent, then the roles are read again', () async {
    final states = <TeamRolesState>[];
    final sub = cubit.stream.listen(states.add);
    await cubit.setActive('3', active: true);
    await sub.cancel();

    expect(repository.changed, '3 true');
    expect(states.first.sending, isTrue);
    expect(states.any((s) => s.done == RoleChange.activated), isTrue);
    expect(repository.reads, 2);
  });

  test('a refused change keeps the roles and does not reload', () async {
    repository.failure = const ServerFailure(message: 'Not allowed.');
    await cubit.setActive('3', active: false);

    expect(cubit.state.changeFailure?.message, 'Not allowed.');
    expect(cubit.state.roles, isNotNull);
    expect(repository.reads, 1);
  });

  test('search waits for a pause; the filter reloads at once', () async {
    final repo = _Repository();
    final cubit = TeamRolesCubit(repo, '3');
    addTearDown(cubit.close);

    cubit
      ..search('Sa')
      ..search('Sales ');
    expect(repo.reads, 0);
    await Future<void>.delayed(
      TeamRolesCubit.searchDelay + const Duration(milliseconds: 50),
    );
    expect((repo.reads, repo.asked), (1, ('Sales', null)));

    cubit.filterActive(false);
    await pumpEventQueue();
    expect((repo.reads, repo.asked), (2, ('Sales', false)));
    expect(cubit.state.roles?.roles.every((role) => !role.active), isTrue);
  });
}
