import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/hiring_team.dart';
import '../../domain/entities/team_summary.dart';
import '../../domain/repositories/hiring_repository.dart';

class BuildTeamState {
  const BuildTeamState({
    this.loading = false,
    this.failure,
    this.team,
    this.terms = const [],
    this.checked = const {},
    this.currency = '',
    this.summary = const TeamSummary(),
  });
  final bool loading;
  final Failure? failure;
  final HiringTeam? team;

  /// The offer to each candidate, in the team's order.
  final List<HiringTerms> terms;

  /// Talents the "Apply to All Talents" interview choice changes.
  final Set<String> checked;

  /// One currency for the whole team, so the summary adds up.
  final String currency;
  final TeamSummary summary;

  bool get allChecked {
    final team = this.team;
    return team != null &&
        team.candidates.isNotEmpty &&
        checked.length == team.candidates.length;
  }

  /// The interview choice of the checked talents; null when they differ.
  bool? get checkedInterview {
    final team = this.team;
    if (team == null || checked.isEmpty) return null;
    final choices = {
      for (var i = 0; i < team.candidates.length; i++)
        if (checked.contains(team.candidates[i].talentId)) terms[i].interview,
    };
    return choices.length == 1 ? choices.single : null;
  }
}

/// The "Build Your Team" form: what to offer each talent of the squad, and
/// what it costs. Nothing is sent: the screen is not connected yet.
class BuildTeamCubit extends Cubit<BuildTeamState> {
  BuildTeamCubit(this._repository, this._workspaceId)
    : super(const BuildTeamState(loading: true));
  final HiringRepository _repository;
  final String _workspaceId;

  Future<void> load() async {
    emit(BuildTeamState(loading: true, team: state.team, terms: state.terms));
    final result = await _repository.team(_workspaceId);
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        BuildTeamState(
          failure: failure,
          team: state.team,
          terms: state.terms,
          checked: state.checked,
          currency: state.currency,
          summary: state.summary,
        ),
      ),
      (team) => _emit(
        team,
        [for (final candidate in team.candidates) candidate.terms],
        checked: const {},
        currency: team.currencies.isEmpty ? '' : team.currencies.first.value,
      ),
    );
  }

  void setTerms(int index, HiringTerms terms) {
    final team = state.team;
    if (team == null || index < 0 || index >= state.terms.length) return;
    _emit(team, [...state.terms]..[index] = terms);
  }

  void toggleChecked(String talentId) {
    final team = state.team;
    if (team == null) return;
    final checked = {...state.checked};
    if (!checked.remove(talentId)) checked.add(talentId);
    _emit(team, state.terms, checked: checked);
  }

  void toggleAll() {
    final team = state.team;
    if (team == null) return;
    _emit(
      team,
      state.terms,
      checked: state.allChecked
          ? const {}
          : {for (final candidate in team.candidates) candidate.talentId},
    );
  }

  /// Interview or not, for every checked talent.
  void setInterview(bool interview) {
    final team = state.team;
    if (team == null || state.checked.isEmpty) return;
    _emit(team, [
      for (var i = 0; i < state.terms.length; i++)
        state.checked.contains(team.candidates[i].talentId)
            ? state.terms[i].copyWith(interview: interview)
            : state.terms[i],
    ]);
  }

  void setCurrency(String currency) {
    final team = state.team;
    if (team == null) return;
    _emit(team, state.terms, currency: currency);
  }

  void _emit(
    HiringTeam team,
    List<HiringTerms> terms, {
    Set<String>? checked,
    String? currency,
  }) => emit(
    BuildTeamState(
      team: team,
      terms: terms,
      checked: checked ?? state.checked,
      currency: currency ?? state.currency,
      summary: TeamSummary.of(team, terms),
    ),
  );
}
