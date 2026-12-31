import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/failure.dart';
import '../../domain/repositories/account_repository.dart';

class DeleteAccountState {
  const DeleteAccountState({
    this.checking = false,
    this.deleting = false,
    this.blocker,
    this.failure,
    this.deletedMessage,
  });
  final bool checking;
  final bool deleting;

  /// Why the account cannot be deleted now.
  final String? blocker;
  final Failure? failure;

  /// Set once the account is deleted: the backend's message, possibly empty.
  final String? deletedMessage;
  bool get deleted => deletedMessage != null;
  bool get busy => checking || deleting || deleted;
}

class DeleteAccountCubit extends Cubit<DeleteAccountState> {
  DeleteAccountCubit(this._repository) : super(const DeleteAccountState());
  final AccountRepository _repository;

  /// True when the account can be deleted, so the user can be asked to
  /// confirm; otherwise the state says why not.
  Future<bool> check() async {
    if (state.busy) return false;
    emit(const DeleteAccountState(checking: true));
    final result = await _repository.deletionBlocker();
    if (isClosed) return false;
    final next = result.fold(
      (failure) => DeleteAccountState(failure: failure),
      (blocker) => DeleteAccountState(blocker: blocker),
    );
    emit(next);
    return next.failure == null && next.blocker == null;
  }

  Future<void> delete() async {
    if (state.busy) return;
    emit(const DeleteAccountState(deleting: true));
    final result = await _repository.deleteAccount();
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => DeleteAccountState(failure: failure),
        (message) => DeleteAccountState(deletedMessage: message),
      ),
    );
  }
}
