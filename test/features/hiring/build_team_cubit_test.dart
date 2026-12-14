import 'package:flutter_test/flutter_test.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/hiring/domain/entities/hiring_item.dart';
import 'package:qader/features/hiring/domain/entities/hiring_team.dart';
import 'package:qader/features/hiring/domain/entities/payment_review.dart';
import 'package:qader/features/hiring/domain/entities/team_summary.dart';
import 'package:qader/features/hiring/domain/repositories/hiring_repository.dart';
import 'package:qader/features/hiring/presentation/cubit/build_team_cubit.dart';
import 'package:qader/features/hiring/presentation/cubit/hiring_load_cubit.dart';
import 'package:qader/features/hiring/presentation/preview/hiring_preview_data.dart';
import 'package:qader/features/hiring/presentation/preview/preview_hiring_repository.dart';

class _Repo extends Fake implements HiringRepository {
  Failure? failure;
  Failure? sendFailure;
  List<HiringDraftItem>? sent;
  String? removed;
  int loads = 0;

  @override
  Future<Either<Failure, HiringTeam>> team(String workspaceId) async {
    loads++;
    return failure == null ? const Right(previewTeam) : Left(failure!);
  }

  @override
  Future<Either<Failure, String?>> createRequest(
    String workspaceId,
    List<HiringDraftItem> items,
  ) async {
    sent = items;
    return sendFailure == null ? const Right('42') : Left(sendFailure!);
  }

  @override
  Future<Either<Failure, void>> removeFromTeam(
    String workspaceId,
    String talentId,
  ) async {
    removed = talentId;
    return sendFailure == null ? const Right(null) : Left(sendFailure!);
  }
}

void main() {
  test('the summary matches the Figma frame', () {
    final summary = TeamSummary.of(previewTeam, [
      for (final candidate in previewTeam.candidates) candidate.terms,
    ]);
    expect(
      (summary.talents, summary.managed, summary.oneTime, summary.interviews),
      (3, 2, 1, 2),
    );
    expect(summary.managedSalaries, 13500);
    expect(summary.managementFee, closeTo(2700, .001));
    expect(summary.managedTotal, closeTo(16200, .001));
    expect(summary.oneTimeSalaries, 4200);
    expect(summary.hiringFee, closeTo(2520, .001));
  });

  test('a talent without a contract adds nothing; the fee is fixed', () {
    final summary = TeamSummary.of(previewTeam, const [
      HiringTerms(),
      HiringTerms(contractType: 'managed', interview: false),
    ]);
    expect((summary.talents, summary.managed, summary.interviews), (2, 1, 1));
    expect(summary.managedSalaries, 0);
    // The contract's fee does not depend on the salary.
    expect(summary.managedTotal, 1350);
  });

  test('the interview choice changes the checked talents only', () async {
    final cubit = BuildTeamCubit(_Repo(), '1');
    addTearDown(cubit.close);
    await cubit.load();
    expect(cubit.state.currency, r'$');
    expect(cubit.state.checkedInterview, isNull);
    // Nothing checked: nothing changes.
    cubit.setInterview(false);
    expect(cubit.state.summary.interviews, 2);

    cubit.toggleChecked('9102');
    expect(cubit.state.checkedInterview, isTrue);
    cubit.setInterview(false);
    expect(cubit.state.terms.map((t) => t.interview), [false, true, false]);
    expect(cubit.state.summary.interviews, 1);

    cubit.toggleAll();
    expect(cubit.state.allChecked, isTrue);
    expect(cubit.state.checkedInterview, isNull);
    cubit.setInterview(true);
    expect(cubit.state.summary.interviews, 3);
    cubit.toggleAll();
    expect(cubit.state.checked, isEmpty);
  });

  test('a new offer updates the summary', () async {
    final cubit = BuildTeamCubit(_Repo(), '1');
    addTearDown(cubit.close);
    await cubit.load();
    cubit.setTerms(0, cubit.state.terms[0].copyWith(monthlyOffer: () => 7500));
    expect(cubit.state.summary.managedSalaries, 14500);
    cubit.setTerms(0, cubit.state.terms[0].copyWith(monthlyOffer: () => null));
    expect(cubit.state.summary.managedSalaries, 7000);
    // Out of range: ignored.
    cubit.setTerms(9, const HiringTerms());
    expect(cubit.state.terms, hasLength(3));
  });

  test('submit sends every offer and reports the new request', () async {
    final repo = _Repo();
    final cubit = BuildTeamCubit(repo, '1');
    addTearDown(cubit.close);
    await cubit.load();
    await cubit.submit();
    expect(
      [
        for (final item in repo.sent!)
          (item.talentId, item.contractType, item.interview, item.salary),
      ],
      [
        ('9102', 'managed', true, 6500),
        ('9103', 'managed', true, 7000),
        ('9104', 'one_time', false, 4200),
      ],
    );
    expect((cubit.state.created, cubit.state.createdId), (true, '42'));
    expect(cubit.state.sending, isFalse);
  });

  test('an incomplete offer is not sent; a failure keeps the form', () async {
    final repo = _Repo()..sendFailure = const ServerFailure(message: 'nope');
    final cubit = BuildTeamCubit(repo, '1');
    addTearDown(cubit.close);
    await cubit.load();
    cubit.setTerms(1, cubit.state.terms[1].copyWith(monthlyOffer: () => null));
    await cubit.submit();
    expect(repo.sent, isNull);

    cubit.setTerms(1, cubit.state.terms[1].copyWith(monthlyOffer: () => 6000));
    await cubit.submit();
    expect(cubit.state.sendFailure?.message, 'nope');
    expect(cubit.state.created, isFalse);
    expect(cubit.state.terms[1].monthlyOffer, 6000);
  });

  test('removing a talent reloads the squad', () async {
    final repo = _Repo();
    final cubit = BuildTeamCubit(repo, '1');
    addTearDown(cubit.close);
    await cubit.load();
    await cubit.remove('9103');
    expect((repo.removed, repo.loads), ('9103', 2));
  });

  test('a failed load can be retried', () async {
    final repo = _Repo()..failure = const NetworkFailure(message: 'offline');
    final cubit = BuildTeamCubit(repo, '1');
    addTearDown(cubit.close);
    await cubit.load();
    expect(cubit.state.failure?.message, 'offline');
    repo.failure = null;
    await cubit.load();
    expect(cubit.state.team, isNotNull);
    expect(cubit.state.failure, isNull);
  });

  test('the preview has every hiring state and no other', () async {
    const repository = PreviewHiringRepository();
    for (final status in HiringItemStatus.values) {
      final item = (await repository.item('1', '1', status.name)).getOrThrow();
      expect(item.status, status);
    }
    expect(
      (await repository.item('1', '1', 'x')).getErrorOrThrow().message,
      'hiring_not_found',
    );
    final cubit = HiringLoadCubit<PaymentReview>(
      () => repository.paymentReview('1', 'sample'),
    );
    addTearDown(cubit.close);
    await cubit.load();
    expect(cubit.state.data?.salaries, 19500);
    expect(cubit.state.loading, isFalse);
  });

  test('the preview requests open every item page', () async {
    const repository = PreviewHiringRepository();
    final list = (await repository.requests('1')).getOrThrow();
    expect(list.requests, hasLength(5));
    expect(list.workspaceName, 'Q3 Hiring Sprint');
    final request = (await repository.request('1', 'HR-2024-002')).getOrThrow();
    expect(request.code, 'HR-2024-002');
    expect(request.items.where((i) => i.stage.inProgress), hasLength(3));
    for (final item in request.items) {
      expect((await repository.item('1', '1', item.id)).isError, isFalse);
    }
  });

  test('steps follow the status', () {
    expect(previewItem(HiringItemStatus.onHold).step, HiringStep.offer);
    expect(
      previewItem(HiringItemStatus.interviewCompleted).step,
      HiringStep.interview,
    );
    expect(previewItem(HiringItemStatus.accepted).active, isFalse);
    expect(previewItem(HiringItemStatus.talentRejected).failed, isTrue);
  });
}
