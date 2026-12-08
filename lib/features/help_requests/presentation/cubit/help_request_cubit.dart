import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/help_request_options.dart';
import '../../domain/repositories/help_requests_repository.dart';

class HelpRequestState {
  const HelpRequestState({this.loading = false, this.options, this.failure});
  final bool loading;
  final HelpRequestOptions? options;
  final Failure? failure;
}

/// Loads the choices of the assistance form.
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
}
