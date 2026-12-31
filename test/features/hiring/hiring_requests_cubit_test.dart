import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/hiring/domain/entities/hiring_request.dart';
import 'package:qader/features/hiring/domain/repositories/hiring_repository.dart';
import 'package:qader/features/hiring/presentation/cubit/hiring_requests_cubit.dart';

class _Repo extends Fake implements HiringRepository {
  final calls = <(String, HiringRequestStatus?)>[];
  final dates = <(DateTime?, DateTime?)>[];

  /// Answers wait here until the test completes them.
  final answers = <Completer<Either<Failure, HiringRequestList>>>[];

  @override
  Future<Either<Failure, HiringRequestList>> requests(
    String workspaceId, {
    String search = '',
    HiringRequestStatus? status,
    DateTime? from,
    DateTime? to,
  }) {
    calls.add((search, status));
    dates.add((from, to));
    final answer = Completer<Either<Failure, HiringRequestList>>();
    answers.add(answer);
    return answer.future;
  }
}

HiringRequestList _list(String code) => HiringRequestList(
  requests: [
    HiringRequestSummary(
      id: code,
      code: code,
      statusLabel: '',
      talents: 1,
      progress: 0,
    ),
  ],
);

void main() {
  test('the workspace name shows without holding the list', () async {
    final repo = _Repo();
    var reads = 0;
    final cubit = HiringRequestsCubit(
      repo,
      '3',
      readWorkspaceName: () async => ++reads == 1 ? '' : 'Acme',
    );
    addTearDown(cubit.close);
    unawaited(cubit.load());
    repo.answers.last.complete(Right(_list('A')));
    await pumpEventQueue();
    expect(cubit.state.list?.requests.single.code, 'A');
    expect(cubit.state.workspaceName, isEmpty);

    // Unknown the first time, it is asked for again, then kept.
    unawaited(cubit.load());
    await pumpEventQueue();
    expect(cubit.state.workspaceName, 'Acme');
    repo.answers.last.complete(Right(_list('B')));
    await pumpEventQueue();
    unawaited(cubit.load());
    expect((cubit.state.workspaceName, reads), ('Acme', 2));
  });

  test('typing searches once, after a pause', () async {
    final repo = _Repo();
    final cubit = HiringRequestsCubit(repo, '3');
    addTearDown(cubit.close);
    unawaited(cubit.load());
    repo.answers.last.complete(Right(_list('A')));
    await pumpEventQueue();

    cubit
      ..search('H')
      ..search('HR')
      ..search('HR ');
    expect(repo.calls, hasLength(1));
    await Future<void>.delayed(
      HiringRequestsCubit.searchDelay + const Duration(milliseconds: 50),
    );
    expect(repo.calls, [('', null), ('HR', null)]);
    // The old list stays while the search loads.
    expect(cubit.state.loading, isTrue);
    expect(cubit.state.list?.requests.single.code, 'A');
  });

  test('a filter loads at once and an older answer is dropped', () async {
    final repo = _Repo();
    final cubit = HiringRequestsCubit(repo, '3');
    addTearDown(cubit.close);
    unawaited(cubit.load());
    cubit.filter(HiringRequestStatus.active);
    expect(repo.calls.last, ('', HiringRequestStatus.active));

    repo.answers.last.complete(Right(_list('ACTIVE')));
    repo.answers.first.complete(Right(_list('OLD')));
    await pumpEventQueue();
    expect(cubit.state.list?.requests.single.code, 'ACTIVE');
    expect(cubit.state.loading, isFalse);

    cubit.filter(null);
    repo.answers.last.complete(const Left(NetworkFailure(message: 'offline')));
    await pumpEventQueue();
    expect(cubit.state.failure?.message, 'offline');
    expect(cubit.state.status, isNull);
    expect(cubit.state.list?.requests.single.code, 'ACTIVE');
  });

  test('choosing dates reloads with them; clearing them shows all', () async {
    final repo = _Repo();
    final cubit = HiringRequestsCubit(repo, '3');
    addTearDown(cubit.close);
    final from = DateTime(2026, 12), to = DateTime(2026, 12, 31);

    cubit.filterDates(from, to);
    expect(repo.dates, [(from, to)]);
    expect((cubit.state.from, cubit.state.to), (from, to));

    cubit.filterDates(null, null);
    expect(repo.dates.last, (null, null));
  });
}
