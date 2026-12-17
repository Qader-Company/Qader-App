import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/expert_report.dart';
import '../../domain/repositories/marketplace_repository.dart';

class ExpertOpinionState {
  const ExpertOpinionState({this.loading = false, this.report, this.failure});
  final bool loading;

  /// `null` while the workspace has no access to it.
  final ExpertReport? report;
  final Failure? failure;
}

/// The Expert Opinion of one talent. The app sells nothing: the report
/// shows once the backend gives the workspace access to it.
class ExpertOpinionCubit extends Cubit<ExpertOpinionState> {
  ExpertOpinionCubit(this._repository, this._workspaceId, this._talentId)
    : super(const ExpertOpinionState(loading: true));
  final MarketplaceRepository _repository;
  final String _workspaceId, _talentId;

  Future<void> load() async {
    emit(ExpertOpinionState(loading: true, report: state.report));
    final result = await _repository.expertOpinion(_workspaceId, _talentId);
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => ExpertOpinionState(failure: failure, report: state.report),
        (report) => ExpertOpinionState(report: report),
      ),
    );
  }
}
