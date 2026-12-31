import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/marketplace_talent.dart';
import '../../domain/entities/replacement_offer.dart';
import '../../domain/repositories/marketplace_repository.dart';

class MarketplaceProfileState {
  const MarketplaceProfileState({
    this.loading = false,
    this.profile,
    this.failure,
    this.busy = false,
    this.actionFailure,
    this.changed = false,
  });
  final bool loading;
  final MarketplaceProfile? profile;
  final Failure? failure;

  /// A squad change is in progress.
  final bool busy;
  final Failure? actionFailure;

  /// The squad changed here: the list behind should load again.
  final bool changed;
}

class MarketplaceProfileCubit extends Cubit<MarketplaceProfileState> {
  MarketplaceProfileCubit(this._repository, this.workspaceId, this.talentId)
    : super(const MarketplaceProfileState(loading: true));
  final MarketplaceRepository _repository;
  final String workspaceId;
  final String talentId;

  Future<void> load() async {
    emit(
      MarketplaceProfileState(
        loading: true,
        profile: state.profile,
        changed: state.changed,
      ),
    );
    final result = await _repository.profile(workspaceId, talentId);
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => MarketplaceProfileState(
          failure: failure,
          profile: state.profile,
          changed: state.changed,
        ),
        (profile) =>
            MarketplaceProfileState(profile: profile, changed: state.changed),
      ),
    );
  }

  /// Offers this talent the place of hiring item [itemId]; `true` once sent.
  Future<bool> sendReplacement(String itemId, ReplacementOffer offer) async {
    if (state.busy) return false;
    final changed = state.changed;
    emit(
      MarketplaceProfileState(
        profile: state.profile,
        busy: true,
        changed: changed,
      ),
    );
    final result = await _repository.sendReplacementOffer(
      workspaceId,
      itemId,
      offer,
    );
    if (isClosed) return false;
    emit(
      MarketplaceProfileState(
        profile: state.profile,
        actionFailure: result.isError ? result.getErrorOrThrow() : null,
        changed: changed,
      ),
    );
    return !result.isError;
  }

  Future<void> addToSquad() => _change(_repository.addToSquad);

  Future<void> removeFromSquad() => _change(_repository.removeFromSquad);

  Future<void> _change(
    Future<Either<Failure, void>> Function(String, String) action,
  ) async {
    if (state.busy) return;
    final changed = state.changed;
    emit(
      MarketplaceProfileState(
        profile: state.profile,
        busy: true,
        changed: changed,
      ),
    );
    final result = await action(workspaceId, talentId);
    if (isClosed) return;
    if (result.isError) {
      emit(
        MarketplaceProfileState(
          profile: state.profile,
          actionFailure: result.getErrorOrThrow(),
          changed: changed,
        ),
      );
      return;
    }
    emit(
      MarketplaceProfileState(
        profile: state.profile,
        busy: true,
        changed: true,
      ),
    );
    await load();
  }
}
