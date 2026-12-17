import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/hiring_request.dart';
import '../../domain/repositories/hiring_repository.dart';

class HiringRequestsState {
  const HiringRequestsState({
    this.loading = false,
    this.list,
    this.failure,
    this.search = '',
    this.status,
    this.from,
    this.to,
  });
  final bool loading;
  final HiringRequestList? list;
  final Failure? failure;
  final String search;
  final HiringRequestStatus? status;

  /// Created between these days, both included.
  final DateTime? from, to;

  HiringRequestsState _copyWith({
    required bool loading,
    HiringRequestList? list,
    Failure? failure,
  }) => HiringRequestsState(
    loading: loading,
    list: list,
    failure: failure,
    search: search,
    status: status,
    from: from,
    to: to,
  );
}

/// The workspace's hiring requests, searched and filtered by the backend.
class HiringRequestsCubit extends Cubit<HiringRequestsState> {
  HiringRequestsCubit(this._repository, this._workspaceId)
    : super(const HiringRequestsState(loading: true));
  final HiringRepository _repository;
  final String _workspaceId;
  Timer? _typing;

  /// Answers to an older search are dropped.
  int _latest = 0;

  static const searchDelay = Duration(milliseconds: 400);

  Future<void> load() async {
    final call = ++_latest;
    emit(state._copyWith(loading: true, list: state.list));
    final result = await _repository.requests(
      _workspaceId,
      search: state.search,
      status: state.status,
      from: state.from,
      to: state.to,
    );
    if (isClosed || call != _latest) return;
    emit(
      result.fold(
        (failure) =>
            state._copyWith(loading: false, list: state.list, failure: failure),
        (list) => state._copyWith(loading: false, list: list),
      ),
    );
  }

  /// Searches once the client stops typing.
  void search(String text) {
    if (text.trim() == state.search) return;
    _typing?.cancel();
    emit(_with(search: text.trim()));
    _typing = Timer(searchDelay, load);
  }

  void filter(HiringRequestStatus? status) {
    if (status == state.status) return;
    _typing?.cancel();
    emit(_with(status: () => status));
    load();
  }

  /// Requests created from [from] to [to]; `null`s show every date.
  void filterDates(DateTime? from, DateTime? to) {
    if (from == state.from && to == state.to) return;
    _typing?.cancel();
    emit(_with(dates: () => (from, to)));
    load();
  }

  HiringRequestsState _with({
    String? search,
    HiringRequestStatus? Function()? status,
    (DateTime?, DateTime?) Function()? dates,
  }) {
    final (from, to) = dates == null ? (state.from, state.to) : dates();
    return HiringRequestsState(
      loading: state.loading,
      list: state.list,
      failure: state.failure,
      search: search ?? state.search,
      status: status == null ? state.status : status(),
      from: from,
      to: to,
    );
  }

  @override
  Future<void> close() {
    _typing?.cancel();
    return super.close();
  }
}
