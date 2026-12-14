import 'package:flutter_test/flutter_test.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/talent_marketplace/domain/entities/expert_checkout.dart';
import 'package:qader/features/talent_marketplace/domain/entities/expert_report.dart';
import 'package:qader/features/talent_marketplace/domain/repositories/marketplace_repository.dart';
import 'package:qader/features/talent_marketplace/presentation/cubit/expert_opinion_cubit.dart';

const _report = ExpertReport(
  criteria: [ExpertCriterion(name: 'technical_skills', score: 4)],
  finalFeedback: 'Recommended for hiring.',
);

class _Repo extends Fake implements MarketplaceRepository {
  bool bought = false;
  PaymentState state = PaymentState.processing;
  int checkouts = 0;

  @override
  Future<Either<Failure, ExpertReport?>> expertOpinion(
    String workspaceId,
    String talentId,
  ) async => Right(bought ? _report : null);

  @override
  Future<Either<Failure, ExpertCheckout>> buyExpertOpinion(
    String workspaceId,
    String talentId,
  ) async {
    checkouts++;
    return Right(
      ExpertCheckout(
        reference: 'ref-1',
        url: Uri.parse('https://gateway.example/checkout/1'),
      ),
    );
  }

  @override
  Future<Either<Failure, PaymentState>> payment(
    String workspaceId,
    String reference,
  ) async {
    if (state == PaymentState.paid) bought = true;
    return Right(state);
  }
}

void main() {
  test('not bought: buy opens a checkout, then a paid payment shows the '
      'report', () async {
    final repo = _Repo();
    final cubit = ExpertOpinionCubit(repo, '3', '7');
    addTearDown(cubit.close);

    await cubit.load();
    expect(cubit.state.report, isNull);
    expect(cubit.state.loading, isFalse);

    await cubit.buy();
    expect(cubit.state.checkout?.reference, 'ref-1');
    final opened = cubit.state.event;

    // Back from the gateway before it confirmed.
    await cubit.checkPayment();
    expect(cubit.state.notice, ExpertNotice.paymentProcessing);
    expect(cubit.state.checkout, isNotNull);
    expect(cubit.state.event, greaterThan(opened));

    repo.state = PaymentState.paid;
    await cubit.checkPayment();
    expect(cubit.state.report, same(_report));
    expect(cubit.state.checkout, isNull);
    expect(repo.checkouts, 1);
  });

  test('an unpaid checkout is dropped so the client can buy again', () async {
    final repo = _Repo()..state = PaymentState.notPaid;
    final cubit = ExpertOpinionCubit(repo, '3', '7');
    addTearDown(cubit.close);

    await cubit.load();
    await cubit.buy();
    await cubit.checkPayment();
    expect(cubit.state.notice, ExpertNotice.paymentNotPaid);
    expect(cubit.state.checkout, isNull);
    expect(cubit.state.report, isNull);
  });
}
