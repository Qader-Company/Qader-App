import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/marketplace_query.dart';
import '../../domain/entities/marketplace_talent.dart';
import '../../domain/repositories/marketplace_repository.dart';

const _keep = Object();

class MarketplaceState {
  const MarketplaceState({
    this.loading = false,
    this.loadingMore = false,
    this.failure,
    this.talents = const [],
    this.total = 0,
    this.page = 1,
    this.lastPage = 1,
    this.query = const MarketplaceQuery(),
    this.filters,
    this.busyTalentId,
    this.actionFailure,
  });

  /// The first page is loading (start, search or filters).
  final bool loading;
  final bool loadingMore;

  /// The last page request failed; [talents] keeps what was loaded.
  final Failure? failure;
  final List<MarketplaceTalent> talents;
  final int total;
  final int page;
  final int lastPage;
  final MarketplaceQuery query;

  /// Null until the filter choices have loaded.
  final MarketplaceFilters? filters;

  /// A squad change of this talent is in progress.
  final String? busyTalentId;
  final Failure? actionFailure;

  bool get hasMore => page < lastPage;

  MarketplaceState copyWith({
    bool? loading,
    bool? loadingMore,
    Object? failure = _keep,
    List<MarketplaceTalent>? talents,
    int? total,
    int? page,
    int? lastPage,
    MarketplaceQuery? query,
    MarketplaceFilters? filters,
    Object? busyTalentId = _keep,
    Object? actionFailure = _keep,
  }) => MarketplaceState(
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    failure: identical(failure, _keep) ? this.failure : failure as Failure?,
    talents: talents ?? this.talents,
    total: total ?? this.total,
    page: page ?? this.page,
    lastPage: lastPage ?? this.lastPage,
    query: query ?? this.query,
    filters: filters ?? this.filters,
    busyTalentId: identical(busyTalentId, _keep)
        ? this.busyTalentId
        : busyTalentId as String?,
    actionFailure: identical(actionFailure, _keep)
        ? this.actionFailure
        : actionFailure as Failure?,
  );
}

/// The marketplace list: the server searches, filters, sorts and pages it.
class MarketplaceCubit extends Cubit<MarketplaceState> {
  MarketplaceCubit(this._repository, this.workspaceId)
    : super(const MarketplaceState(loading: true));
  final MarketplaceRepository _repository;
  final String workspaceId;

  /// Only the newest list request may update the state.
  int _request = 0;

  /// The list and the filter choices, also after a language change.
  Future<void> start() => Future.wait([reload(), loadFilters()]);

  Future<void> loadFilters() async {
    final result = await _repository.filters(workspaceId);
    if (isClosed) return;
    // Without choices the filter button stays disabled; search still works.
    result.fold((_) {}, (filters) => emit(state.copyWith(filters: filters)));
  }

  Future<void> search(String text) {
    final query = state.query.withSearch(text);
    if (query.search == state.query.search) return Future.value();
    return apply(query);
  }

  Future<void> apply(MarketplaceQuery query) {
    emit(state.copyWith(query: query));
    return reload();
  }

  /// Drops the filters and keeps the search text.
  Future<void> clearFilters() =>
      apply(MarketplaceQuery(search: state.query.search));

  /// The first page again.
  Future<void> reload() async {
    final request = ++_request;
    emit(state.copyWith(loading: true, loadingMore: false, failure: null));
    final result = await _repository.talents(workspaceId, state.query);
    if (isClosed || request != _request) return;
    emit(
      result.fold(
        (failure) => state.copyWith(
          loading: false,
          failure: failure,
          talents: const [],
          total: 0,
          page: 1,
          lastPage: 1,
        ),
        (page) => state.copyWith(
          loading: false,
          talents: page.talents,
          total: page.total,
          page: page.page,
          lastPage: page.lastPage,
        ),
      ),
    );
  }

  Future<void> loadMore() async {
    if (state.loading || state.loadingMore || !state.hasMore) return;
    final request = ++_request;
    emit(state.copyWith(loadingMore: true, failure: null));
    final result = await _repository.talents(
      workspaceId,
      state.query,
      page: state.page + 1,
    );
    if (isClosed || request != _request) return;
    emit(
      result.fold(
        (failure) => state.copyWith(loadingMore: false, failure: failure),
        (page) => state.copyWith(
          loadingMore: false,
          talents: [...state.talents, ...page.talents],
          total: page.total,
          page: page.page,
          lastPage: page.lastPage,
        ),
      ),
    );
  }

  Future<void> addToSquad(String talentId) =>
      _change(talentId, _repository.addToSquad);

  Future<void> removeFromSquad(String talentId) =>
      _change(talentId, _repository.removeFromSquad);

  Future<void> _change(
    String talentId,
    Future<Either<Failure, void>> Function(String, String) action,
  ) async {
    if (state.busyTalentId != null) return;
    emit(state.copyWith(busyTalentId: talentId, actionFailure: null));
    final result = await action(workspaceId, talentId);
    if (isClosed) return;
    if (result.isError) {
      emit(
        state.copyWith(
          busyTalentId: null,
          actionFailure: result.getErrorOrThrow(),
        ),
      );
      return;
    }
    await refreshLoaded();
    if (!isClosed) emit(state.copyWith(busyTalentId: null));
  }

  /// Every loaded page again, keeping the scroll position.
  Future<void> refreshLoaded() async {
    final request = ++_request;
    final pages = state.page;
    final talents = <MarketplaceTalent>[];
    for (var number = 1; number <= pages; number++) {
      final result = await _repository.talents(
        workspaceId,
        state.query,
        page: number,
      );
      if (isClosed || request != _request) return;
      final page = result.fold((_) => null, (page) => page);
      if (page == null) return;
      talents.addAll(page.talents);
      if (number >= pages || page.page >= page.lastPage) {
        emit(
          state.copyWith(
            loading: false,
            loadingMore: false,
            talents: talents,
            total: page.total,
            page: page.page,
            lastPage: page.lastPage,
          ),
        );
        return;
      }
    }
  }
}
