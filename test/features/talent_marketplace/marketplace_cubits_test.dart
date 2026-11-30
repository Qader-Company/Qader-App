import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/talent_marketplace/domain/entities/marketplace_query.dart';
import 'package:qader/features/talent_marketplace/domain/entities/marketplace_talent.dart';
import 'package:qader/features/talent_marketplace/domain/repositories/marketplace_repository.dart';
import 'package:qader/features/talent_marketplace/presentation/cubit/marketplace_cubit.dart';
import 'package:qader/features/talent_marketplace/presentation/cubit/marketplace_profile_cubit.dart';

class _Repo extends Fake implements MarketplaceRepository {
  Failure? failure;
  Failure? actionFailure;
  final squad = <String>{};
  final gates = <String, Completer<void>>{};
  final pages = <int>[];

  MarketplaceTalent _talent(String id) => MarketplaceTalent(
    id: id,
    code: id,
    actions: {squad.contains(id) ? 'remove_from_squad' : 'add_to_squad'},
  );

  @override
  Future<Either<Failure, MarketplaceFilters>> filters(String w) async =>
      const Right(MarketplaceFilters({}));

  @override
  Future<Either<Failure, MarketplacePage>> talents(
    String workspaceId,
    MarketplaceQuery query, {
    int page = 1,
  }) async {
    pages.add(page);
    await gates[query.search]?.future;
    if (failure case final failure?) return Left(failure);
    return Right(
      MarketplacePage(
        talents: [_talent('${query.search}$page')],
        page: page,
        lastPage: 2,
        total: 2,
      ),
    );
  }

  @override
  Future<Either<Failure, MarketplaceProfile>> profile(
    String w,
    String id,
  ) async => failure == null
      ? Right(MarketplaceProfile(talent: _talent(id)))
      : Left(failure!);

  @override
  Future<Either<Failure, void>> addToSquad(String w, String id) async {
    if (actionFailure case final failure?) return Left(failure);
    squad.add(id);
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> removeFromSquad(String w, String id) async {
    squad.remove(id);
    return const Right(null);
  }
}

void main() {
  late _Repo repo;
  late MarketplaceCubit cubit;
  setUp(() {
    repo = _Repo();
    cubit = MarketplaceCubit(repo, '1');
  });
  tearDown(() => cubit.close());

  Iterable<String> ids() => cubit.state.talents.map((t) => t.id);

  test('pages append until the last one', () async {
    await cubit.start();
    expect(ids(), ['1']);
    expect(cubit.state.filters, isNotNull);
    await cubit.loadMore();
    expect(ids(), ['1', '2']);
    expect(cubit.state.hasMore, isFalse);
    await cubit.loadMore();
    expect(repo.pages, [1, 2]);
  });

  test('a failed next page keeps the list and can be retried', () async {
    await cubit.start();
    repo.failure = const NetworkFailure(message: 'offline');
    await cubit.loadMore();
    expect(ids(), ['1']);
    expect(cubit.state.failure?.message, 'offline');
    repo.failure = null;
    await cubit.loadMore();
    expect(ids(), ['1', '2']);
    expect(cubit.state.failure, isNull);
  });

  test('a newer search wins over a slow older one', () async {
    await cubit.start();
    repo.gates['slow'] = Completer<void>();
    final slow = cubit.search('slow');
    await cubit.search('fast');
    repo.gates['slow']!.complete();
    await slow;
    expect(ids(), ['fast1']);
    expect(cubit.state.loading, isFalse);
    // The same text again asks nothing.
    final asked = repo.pages.length;
    await cubit.search(' fast ');
    expect(repo.pages, hasLength(asked));
  });

  test('clearing filters keeps the search text', () async {
    await cubit.start();
    await cubit.search('a');
    await cubit.apply(cubit.state.query.toggled('work_modes', 'remote'));
    expect(cubit.state.query.isFiltered, isTrue);
    await cubit.clearFilters();
    expect(cubit.state.query.isFiltered, isFalse);
    expect(cubit.state.query.search, 'a');
  });

  test('a squad change reloads every loaded page', () async {
    await cubit.start();
    await cubit.loadMore();
    await cubit.addToSquad('2');
    expect(cubit.state.talents.map((t) => t.canRemove), [false, true]);
    expect(cubit.state.busyTalentId, isNull);
    expect(repo.pages, [1, 2, 1, 2]);
    await cubit.removeFromSquad('2');
    expect(cubit.state.talents.any((t) => t.canRemove), isFalse);
  });

  test('a refused squad change is reported and changes nothing', () async {
    await cubit.start();
    repo.actionFailure = const ServerFailure(message: 'no');
    await cubit.addToSquad('1');
    expect(cubit.state.actionFailure?.message, 'no');
    expect(cubit.state.busyTalentId, isNull);
    expect(ids(), ['1']);
  });

  test('the profile reloads after a squad change and remembers it', () async {
    final profile = MarketplaceProfileCubit(repo, '1', '7');
    addTearDown(profile.close);
    await profile.load();
    expect(profile.state.changed, isFalse);
    repo.actionFailure = const ServerFailure(message: 'no');
    await profile.addToSquad();
    expect(profile.state.actionFailure?.message, 'no');
    expect(profile.state.changed, isFalse);
    repo.actionFailure = null;
    await profile.addToSquad();
    expect(profile.state.profile?.talent.canRemove, isTrue);
    expect(profile.state.changed, isTrue);
    expect(profile.state.busy, isFalse);
    repo.failure = const NetworkFailure(message: 'offline');
    await profile.load();
    expect(profile.state.profile, isNotNull);
    expect(profile.state.changed, isTrue);
  });
}
