import 'package:flutter_test/flutter_test.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/hiring/domain/entities/hiring_item.dart';
import 'package:qader/features/hiring/presentation/cubit/hiring_item_cubit.dart';
import 'package:qader/features/hiring/presentation/preview/preview_hiring_repository.dart';

/// Counts reads and records the last decision; fails actions on demand.
class _Repository extends PreviewHiringRepository {
  _Repository();
  int reads = 0;
  bool? proceed;
  String? reason;
  Failure? failure;

  @override
  Future<Either<Failure, HiringItem>> item(
    String workspaceId,
    String requestId,
    String itemId,
  ) {
    reads++;
    return super.item(workspaceId, requestId, 'interviewCompleted');
  }

  @override
  Future<Either<Failure, void>> decide(
    String workspaceId,
    String itemId, {
    required bool proceed,
    String? reason,
  }) async {
    this.proceed = proceed;
    this.reason = reason;
    return failure == null ? const Right(null) : Left(failure!);
  }
}

void main() {
  late _Repository repository;
  late HiringItemCubit cubit;
  setUp(() async {
    repository = _Repository();
    cubit = HiringItemCubit(
      repository,
      workspaceId: '3',
      requestId: '36',
      itemId: '17',
    );
    await cubit.load();
  });
  tearDown(() => cubit.close());

  test('a decision is sent, then the talent is read again', () async {
    final states = <HiringItemState>[];
    final sub = cubit.stream.listen(states.add);
    await cubit.run(HiringItemAction.reject, reason: 'Skills');
    await sub.cancel();

    expect(repository.proceed, isFalse);
    expect(repository.reason, 'Skills');
    expect(states.first.sending, HiringItemAction.reject);
    expect(states.any((s) => s.done == HiringItemAction.reject), isTrue);
    expect(repository.reads, 2);
    expect(cubit.state.item, isNotNull);
  });

  test('a refused action keeps the talent and does not reload', () async {
    repository.failure = const ServerFailure(message: 'Not allowed.');
    await cubit.run(HiringItemAction.proceed);

    expect(cubit.state.actionFailure?.message, 'Not allowed.');
    expect(cubit.state.item, isNotNull);
    expect(repository.reads, 1);
  });

  test('a rejected talent brings its suggested replacements', () async {
    for (final status in const [
      HiringItemStatus.talentRejected,
      HiringItemStatus.clientRejected,
    ]) {
      final rejected = HiringItemCubit(
        _Rejected(status),
        workspaceId: '3',
        requestId: '36',
        itemId: '17',
      );
      addTearDown(rejected.close);
      await rejected.load();
      expect(rejected.state.item?.status, status);
      expect(rejected.state.suggestions, isNotEmpty);
    }
    // Other talents have none to show.
    expect(cubit.state.suggestions, isEmpty);
  });

  test('accepting the time answers the talent\'s interview', () async {
    final proposed = _Proposed();
    final accepting = HiringItemCubit(
      proposed,
      workspaceId: '3',
      requestId: '36',
      itemId: '17',
    );
    addTearDown(accepting.close);
    await accepting.load();
    await accepting.run(HiringItemAction.acceptInterviewTime);
    expect(proposed.accepted, '11');
    expect(proposed.reads, 2, reason: 'the talent is read again');
  });
}

class _Proposed extends PreviewHiringRepository {
  String? accepted;
  int reads = 0;

  @override
  Future<Either<Failure, HiringItem>> item(
    String workspaceId,
    String requestId,
    String itemId,
  ) async {
    reads++;
    return Right(
      HiringItem(
        id: itemId,
        talentId: '54',
        talentCode: 'QDR-1',
        jobTitle: 'Software Engineer',
        status: HiringItemStatus.waitingForTimes,
        offer: const HiringOffer(salary: 1, currency: r'$'),
        interview: HiringInterview(
          id: '11',
          startsAt: DateTime(2027, 1, 5, 14),
          endsAt: DateTime(2027, 1, 5, 15),
        ),
        actions: const ['accept_schedule'],
      ),
    );
  }

  @override
  Future<Either<Failure, void>> acceptInterviewTime(
    String workspaceId,
    String interviewId,
  ) async {
    accepted = interviewId;
    return const Right(null);
  }
}

class _Rejected extends PreviewHiringRepository {
  const _Rejected(this.status);
  final HiringItemStatus status;

  @override
  Future<Either<Failure, HiringItem>> item(
    String workspaceId,
    String requestId,
    String itemId,
  ) => super.item(workspaceId, requestId, status.name);
}
