import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/team_roles.dart';
import '../../domain/repositories/access_control_repository.dart';

class TeamRolesState {
  const TeamRolesState({this.loading = false, this.roles, this.failure});
  final bool loading;
  final TeamRoles? roles;
  final Failure? failure;
}

/// Loads the team's roles and keeps them while they reload.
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
}
