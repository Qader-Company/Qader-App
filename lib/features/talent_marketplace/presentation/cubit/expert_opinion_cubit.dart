import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/expert_checkout.dart';
import '../../domain/entities/expert_report.dart';
import '../../domain/repositories/marketplace_repository.dart';

/// What to tell the client after checking a payment.
enum ExpertNotice { paymentProcessing, paymentNotPaid }

class ExpertOpinionState {
  const ExpertOpinionState({
    this.loading = false,
    this.report,
    this.failure,
    this.checkout,
    this.busy = false,
    this.notice,
    this.actionFailure,
    this.event = 0,
  });
  final bool loading;

  /// `null` while not bought: the view offers to buy it.
  final ExpertReport? report;
  final Failure? failure;

  /// The purchase waiting for the client to pay on its page.
  final ExpertCheckout? checkout;

  /// Starting a purchase or checking its payment.
  final bool busy;
  final ExpertNotice? notice;
  final Failure? actionFailure;

  /// Changes with every [notice], [actionFailure] or new [checkout], so the
  /// view reacts once to each.
  final int event;

  ExpertOpinionState copyWith({
    bool? loading,
    ExpertReport? report,
    Failure? failure,
    ExpertCheckout? Function()? checkout,
    bool? busy,
    ExpertNotice? notice,
    Failure? actionFailure,
    bool newEvent = false,
  }) => ExpertOpinionState(
    loading: loading ?? false,
    report: report ?? this.report,
    failure: failure,
    checkout: checkout == null ? this.checkout : checkout(),
    busy: busy ?? false,
    notice: notice,
    actionFailure: actionFailure,
    event: newEvent ? event + 1 : event,
  );
}

/// The Expert Opinion of one talent: the report once bought, otherwise its
/// purchase. Payment happens on the gateway's page; the client comes back
/// and [checkPayment] asks the backend whether it was paid.
class ExpertOpinionCubit extends Cubit<ExpertOpinionState> {
  ExpertOpinionCubit(this._repository, this._workspaceId, this._talentId)
    : super(const ExpertOpinionState(loading: true));
  final MarketplaceRepository _repository;
  final String _workspaceId, _talentId;

  Future<void> load() async {
    emit(state.copyWith(loading: true));
    final result = await _repository.expertOpinion(_workspaceId, _talentId);
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => state.copyWith(failure: failure),
        (report) => ExpertOpinionState(
          report: report,
          checkout: state.checkout,
          event: state.event,
        ),
      ),
    );
  }

  /// Creates the checkout; the view opens its page.
  Future<void> buy() async {
    if (state.busy) return;
    emit(state.copyWith(busy: true));
    final result = await _repository.buyExpertOpinion(_workspaceId, _talentId);
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => state.copyWith(actionFailure: failure, newEvent: true),
        (checkout) => state.copyWith(checkout: () => checkout, newEvent: true),
      ),
    );
  }

  /// Asks whether the open purchase was paid; reloads the report if so.
  Future<void> checkPayment() async {
    final checkout = state.checkout;
    if (checkout == null || state.busy) return;
    emit(state.copyWith(busy: true));
    final result = await _repository.payment(_workspaceId, checkout.reference);
    if (isClosed) return;
    switch (result.fold<Object>((failure) => failure, (paid) => paid)) {
      case final Failure failure:
        emit(state.copyWith(actionFailure: failure, newEvent: true));
      case PaymentState.paid:
        emit(state.copyWith(checkout: () => null));
        await load();
      case PaymentState.processing:
        emit(
          state.copyWith(
            notice: ExpertNotice.paymentProcessing,
            newEvent: true,
          ),
        );
      case _:
        emit(
          state.copyWith(
            checkout: () => null,
            notice: ExpertNotice.paymentNotPaid,
            newEvent: true,
          ),
        );
    }
  }
}
