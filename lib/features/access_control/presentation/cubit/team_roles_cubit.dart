import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/team_roles.dart';
import '../../domain/repositories/access_control_repository.dart';

/// A change to the team's roles, named for its success message.
enum RoleChange { created, updated, deleted, activated, deactivated }

class TeamRolesState {
  const TeamRolesState({
    this.loading = false,
    this.roles,
    this.failure,
    this.sending = false,
    this.done,
    this.changeFailure,
  });
  final bool loading;
  final TeamRoles? roles;
  final Failure? failure;

  /// A change is on its way to the server.
  final bool sending;

  /// The change that just went through, to say so once.
  final RoleChange? done;
  final Failure? changeFailure;
}

/// Loads the team's roles, keeps them while they reload, and changes them.
/// After a change it reads the roles again instead of guessing.
class TeamRolesCubit extends Cubit<TeamRolesState> {
  TeamRolesCubit(this._repository, this._workspaceId)
    : super(const TeamRolesState(loading: true));
  final AccessControlRepository _repository;
  final String _workspaceId;

  Future<void> load() async {
    emit(TeamRolesState(loading: true, roles: state.roles));
    final result = await _repository.roles(_workspaceId);
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => TeamRolesState(failure: failure, roles: state.roles),
        (roles) => TeamRolesState(roles: roles),
      ),
    );
  }

  /// Creates a role, or saves [roleId] when given.
  Future<void> save(RoleDraft role, {String? roleId}) => _change(
    roleId == null ? RoleChange.created : RoleChange.updated,
    () => roleId == null
        ? _repository.createRole(_workspaceId, role)
        : _repository.updateRole(_workspaceId, roleId, role),
  );

  Future<void> delete(String roleId) => _change(
    RoleChange.deleted,
    () => _repository.deleteRole(_workspaceId, roleId),
  );

  Future<void> setActive(String roleId, {required bool active}) => _change(
    active ? RoleChange.activated : RoleChange.deactivated,
    () => _repository.setRoleActive(_workspaceId, roleId, active: active),
  );

  Future<void> _change(
    RoleChange change,
    Future<Either<Failure, void>> Function() call,
  ) async {
    if (state.sending) return;
    emit(TeamRolesState(roles: state.roles, sending: true));
    final result = await call();
    if (isClosed) return;
    if (result.isError) {
      emit(
        TeamRolesState(
          roles: state.roles,
          changeFailure: result.getErrorOrThrow(),
        ),
      );
      return;
    }
    emit(TeamRolesState(roles: state.roles, done: change));
    await load();
  }
}
