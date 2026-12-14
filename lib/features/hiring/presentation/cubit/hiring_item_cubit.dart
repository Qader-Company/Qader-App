import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/hiring_item.dart';
import '../../domain/repositories/hiring_repository.dart';

/// What the client asks for one talent.
enum HiringItemAction {
  hold,
  resume,
  cancel,
  proceed,
  reject,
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
  });
  final bool loading;
  final HiringItem? item;
  final Failure? failure;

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
    emit(HiringItemState(loading: true, item: state.item));
    final result = await _repository.item(workspaceId, requestId, itemId);
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => HiringItemState(failure: failure, item: state.item),
        (item) => HiringItemState(item: item),
      ),
    );
  }

  Future<void> run(HiringItemAction action, {String? reason}) async {
    if (state.sending != null) return;
    emit(HiringItemState(item: state.item, sending: action));
    final result = await _call(action, reason);
    if (isClosed) return;
    if (result.isError) {
      emit(
        HiringItemState(
          item: state.item,
          actionFailure: result.getErrorOrThrow(),
        ),
      );
      return;
    }
    emit(HiringItemState(item: state.item, done: action));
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
      HiringItemAction.newInterviewTime => repository.requestNewInterviewTime(
        workspaceId,
        state.item?.interview?.id ?? '',
        reason: reason,
      ),
    };
  }
}
