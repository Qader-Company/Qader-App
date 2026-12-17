import 'package:flutter_test/flutter_test.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/talent_marketplace/domain/entities/expert_report.dart';
import 'package:qader/features/talent_marketplace/domain/repositories/marketplace_repository.dart';
import 'package:qader/features/talent_marketplace/presentation/cubit/expert_opinion_cubit.dart';

const _report = ExpertReport(
  criteria: [ExpertCriterion(name: 'technical_skills', score: 4)],
  finalFeedback: 'Recommended for hiring.',
);

class _Repo extends Fake implements MarketplaceRepository {
  Either<Failure, ExpertReport?> answer = const Right(null);

  @override
  Future<Either<Failure, ExpertReport?>> expertOpinion(
    String workspaceId,
    String talentId,
  ) async => answer;
}

void main() {
  test('no access shows no report; access shows it on reload', () async {
    final repo = _Repo();
    final cubit = ExpertOpinionCubit(repo, '3', '7');
    addTearDown(cubit.close);

    await cubit.load();
    expect((cubit.state.report, cubit.state.loading), (null, false));

    repo.answer = const Right(_report);
    await cubit.load();
    expect(cubit.state.report?.finalFeedback, 'Recommended for hiring.');
  });

  test('a failed reload keeps the report and can be retried', () async {
    final repo = _Repo()..answer = const Right(_report);
    final cubit = ExpertOpinionCubit(repo, '3', '7');
    addTearDown(cubit.close);
    await cubit.load();

    repo.answer = const Left(NetworkFailure(message: 'offline'));
    await cubit.load();
    expect(cubit.state.failure?.message, 'offline');
    expect(cubit.state.report, isNotNull);
  });
}
