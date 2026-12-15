import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/failure.dart';
import '../../domain/repositories/account_repository.dart';

class DeleteAccountState {
  const DeleteAccountState({
    this.deleting = false,
    this.failure,
    this.deletedMessage,
  });
  final bool deleting;
  final Failure? failure;

  /// Set once the account is deleted: the backend's message, possibly empty.
  final String? deletedMessage;
  bool get deleted => deletedMessage != null;
}

class DeleteAccountCubit extends Cubit<DeleteAccountState> {
  DeleteAccountCubit(this._repository) : super(const DeleteAccountState());
  final AccountRepository _repository;

  Future<void> delete() async {
    if (state.deleting || state.deleted) return;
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
