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
    this.summary = const TeamSummary(),
    this.sending = false,
    this.created = false,
    this.createdId,
    this.sendFailure,
  });
  final bool loading;
  final Failure? failure;
  final HiringTeam? team;

  /// The offer to each candidate, in the team's order.
  final List<HiringTerms> terms;

  /// Talents the "Apply to All Talents" interview choice changes.
  final Set<String> checked;

  final TeamSummary summary;

  /// Creating the request.
  final bool sending;

  /// The request was created; [createdId] when the backend gave its id.
  final bool created;
  final String? createdId;
  final Failure? sendFailure;

  /// Symbol of the offers' currency.
  String get currency => team?.currency ?? '';

  /// The same currency in words.
  String get currencyName => team?.currencyName ?? '';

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

/// The "Build Your Team" form: what to offer each talent of the squad,
/// what it costs, and creating the hiring request.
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
          summary: state.summary,
        ),
      ),
      (team) => _emit(team, [
        for (final candidate in team.candidates) candidate.terms,
      ], checked: const {}),
    );
  }

  /// Takes a talent out of the squad, then reloads it.
  Future<void> remove(String talentId) async {
    final team = state.team;
    if (team == null || state.sending) return;
    _emit(team, state.terms, sending: true);
    final result = await _repository.removeFromTeam(_workspaceId, talentId);
    if (isClosed) return;
    await result.fold(
      (failure) async => _emit(team, state.terms, sendFailure: failure),
      (_) => load(),
    );
  }

  /// Creates the request from the form; the view checks the form first.
  Future<void> submit() async {
    final team = state.team;
    if (team == null || state.sending) return;
    final items = <HiringDraftItem>[
      for (var i = 0; i < team.candidates.length; i++)
        if ((state.terms[i].contractType, state.terms[i].monthlyOffer) case (
          final String type,
          final num salary,
        ))
          HiringDraftItem(
            talentId: team.candidates[i].talentId,
            contractType: type,
            interview: state.terms[i].interview,
            salary: salary,
          ),
    ];
    if (items.isEmpty || items.length != team.candidates.length) return;
    _emit(team, state.terms, sending: true);
    final result = await _repository.createRequest(_workspaceId, items);
    if (isClosed) return;
    result.fold(
      (failure) => _emit(team, state.terms, sendFailure: failure),
      (id) => emit(
        BuildTeamState(
          team: team,
          terms: state.terms,
          checked: state.checked,
          summary: state.summary,
          created: true,
          createdId: id,
        ),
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

  void _emit(
    HiringTeam team,
    List<HiringTerms> terms, {
    Set<String>? checked,
    bool sending = false,
    Failure? sendFailure,
  }) => emit(
    BuildTeamState(
      team: team,
      terms: terms,
      checked: checked ?? state.checked,
      summary: TeamSummary.of(team, terms),
      sending: sending,
      sendFailure: sendFailure,
    ),
  );
}
