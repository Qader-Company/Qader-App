import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/hiring_follow_up.dart';
import '../../domain/entities/hiring_item.dart';
import '../../domain/repositories/hiring_repository.dart';

/// What the client asks for one talent.
enum HiringItemAction {
  hold,
  resume,
  cancel,
  proceed,
  reject,
  acceptInterviewTime,
  newInterviewTime,
}

class HiringItemState {
  const HiringItemState({
    this.loading = false,
    this.item,
    this.failure,
    this.sending,
    this.done,
    this.actionFailure,
    this.suggestions = const [],
    this.hired,
  });
  final bool loading;
  final HiringItem? item;
  final Failure? failure;

  /// Talents suggested in place of a rejected one.
  final List<ReplacementSuggestion> suggestions;

  /// An accepted talent's details, once the request is completed.
  final HiredTalent? hired;

  /// The action on its way to the server.
  final HiringItemAction? sending;

  /// The action that just went through, to say so once.
  final HiringItemAction? done;
  final Failure? actionFailure;
}

/// One talent of a hiring request and the client's actions on it. After an
/// action it reads the talent again instead of guessing the new state.
class HiringItemCubit extends Cubit<HiringItemState> {
  HiringItemCubit(
    this._repository, {
    required this.workspaceId,
    required this.requestId,
    required this.itemId,
  }) : super(const HiringItemState(loading: true));
  final HiringRepository _repository;
  final String workspaceId, requestId, itemId;

  Future<void> load() async {
    emit(_keep(loading: true));
    final result = await _repository.item(workspaceId, requestId, itemId);
    if (isClosed) return;
    if (result.isError) {
      emit(_keep(failure: result.getErrorOrThrow()));
      return;
    }
    final item = result.getOrThrow();
    final (suggestions, hired) = await _followUp(item);
    if (isClosed) return;
    emit(HiringItemState(item: item, suggestions: suggestions, hired: hired));
  }

  /// What the item's outcome opens. Neither is needed to show the item, so
  /// a failure leaves it out.
  Future<(List<ReplacementSuggestion>, HiredTalent?)> _followUp(
    HiringItem item,
  ) async => switch (item.status) {
    HiringItemStatus.talentRejected || HiringItemStatus.clientRejected => (
      (await _repository.suggestedReplacements(
        workspaceId,
        itemId,
      )).fold((_) => const <ReplacementSuggestion>[], (list) => list),
      null,
    ),
    HiringItemStatus.accepted => (
      const <ReplacementSuggestion>[],
      (await _repository.hiredTalent(
        workspaceId,
        itemId,
      )).fold((_) => null, (hired) => hired),
    ),
    _ => (const <ReplacementSuggestion>[], null),
  };

  /// The state with the item and what follows it kept.
  HiringItemState _keep({
    bool loading = false,
    Failure? failure,
    HiringItemAction? sending,
    HiringItemAction? done,
    Failure? actionFailure,
  }) => HiringItemState(
    loading: loading,
    item: state.item,
    failure: failure,
    sending: sending,
    done: done,
    actionFailure: actionFailure,
    suggestions: state.suggestions,
    hired: state.hired,
  );

  Future<void> run(HiringItemAction action, {String? reason}) async {
    if (state.sending != null) return;
    emit(_keep(sending: action));
    final result = await _call(action, reason);
    if (isClosed) return;
    if (result.isError) {
      emit(_keep(actionFailure: result.getErrorOrThrow()));
      return;
    }
    emit(_keep(done: action));
    await load();
  }

  Future<Either<Failure, void>> _call(HiringItemAction action, String? reason) {
    final repository = _repository;
    return switch (action) {
      HiringItemAction.hold => repository.hold(
        workspaceId,
        itemId,
        reason: reason,
      ),
      HiringItemAction.resume => repository.resume(workspaceId, itemId),
      HiringItemAction.cancel => repository.cancel(
        workspaceId,
        itemId,
        reason: reason,
      ),
      HiringItemAction.proceed => repository.decide(
        workspaceId,
        itemId,
        proceed: true,
      ),
      HiringItemAction.reject => repository.decide(
        workspaceId,
        itemId,
        proceed: false,
        reason: reason,
      ),
      HiringItemAction.acceptInterviewTime => repository.acceptInterviewTime(
        workspaceId,
        state.item?.interview?.id ?? '',
      ),
      HiringItemAction.newInterviewTime => repository.requestNewInterviewTime(
        workspaceId,
        state.item?.interview?.id ?? '',
        reason: reason,
      ),
    };
  }
}
