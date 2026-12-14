import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/help_request_options.dart';
import '../../domain/repositories/help_requests_repository.dart';

class HelpRequestState {
  const HelpRequestState({
    this.loading = false,
    this.options,
    this.failure,
    this.sending = false,
    this.sent = false,
    this.sendFailure,
  });
  final bool loading;
  final HelpRequestOptions? options;
  final Failure? failure;
  final bool sending;

  /// The request went through, to say so once.
  final bool sent;
  final Failure? sendFailure;
}

/// Loads the choices of the assistance form and sends the request.
class HelpRequestCubit extends Cubit<HelpRequestState> {
  HelpRequestCubit(this._repository, this._workspaceId)
    : super(const HelpRequestState(loading: true));
  final HelpRequestsRepository _repository;
  final String _workspaceId;

  Future<void> load() async {
    emit(HelpRequestState(loading: true, options: state.options));
    final result = await _repository.options(_workspaceId);
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => HelpRequestState(failure: failure, options: state.options),
        (options) => HelpRequestState(options: options),
      ),
    );
  }

  Future<void> send(HelpRequestDraft request) async {
    if (state.sending) return;
    emit(HelpRequestState(options: state.options, sending: true));
    final result = await _repository.send(_workspaceId, request);
    if (isClosed) return;
    emit(
      result.fold(
        (failure) =>
            HelpRequestState(options: state.options, sendFailure: failure),
        (_) => HelpRequestState(options: state.options, sent: true),
      ),
    );
  }
}
