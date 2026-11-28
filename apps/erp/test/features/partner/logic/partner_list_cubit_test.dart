import 'dart:async';

import 'package:erp/core/errors/app_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import '../support/fake_partner_repository.dart';
import 'package:erp/features/partner/presentation.dart';
import '../support/scripted_partner_repository.dart';

void main() {
  test('fetchPartners loads mixed types from fake repository', () async {
    final cubit = PartnerListCubit(
      repository: FakePartnerRepository(scenario: FakePartnerScenario.searchMixedTypes),
    );

    await cubit.fetchPartners();

    final state = cubit.state;
    expect(state, isA<PartnerListLoaded>());
    expect((state as PartnerListLoaded).items, hasLength(2));
    expect(state.total, 2);
    await cubit.close();
  });

  test('searchByKeyword refreshes with query', () async {
    final cubit = PartnerListCubit(
      repository: FakePartnerRepository(scenario: FakePartnerScenario.searchEmpty),
    );

    cubit.searchByKeyword('Minh');
    await cubit.stream.firstWhere((state) => state is PartnerListLoaded);

    expect((cubit.state as PartnerListLoaded).query, 'Minh');
    await cubit.close();
  });

  test('contact keyword search surfaces the linked organization', () async {
    final cubit = PartnerListCubit(
      repository: FakePartnerRepository(
        scenario: FakePartnerScenario.searchByContact,
      ),
    );

    cubit.searchByKeyword('Trần Thị B');
    await cubit.stream.firstWhere((state) => state is PartnerListLoaded);

    final state = cubit.state as PartnerListLoaded;
    expect(state.query, 'Trần Thị B');
    expect(state.items, hasLength(1));
    expect(state.items.single.partnerId, 'p-org-contact-match');
    expect(state.items.single.partnerType, PartnerType.organization);
    await cubit.close();
  });

  test('seven-day filter is forwarded to search query', () async {
    final module = _RecordingPartnerModule();
    final cubit = PartnerListCubit(
      repository: module.repository,
    );

    cubit.applyFilters(updatedTimeFilter: PartnerUpdatedTimeFilter.last7Days);
    await cubit.stream.firstWhere((state) => state is PartnerListLoaded);

    expect(module.lastSearch?.updatedWithinDays, 7);
    expect(cubit.state.updatedTimeFilter, PartnerUpdatedTimeFilter.last7Days);
    await cubit.close();
  });

  test('all statuses forwards null so active and inactive are included', () async {
    final module = _RecordingPartnerModule();
    final cubit = PartnerListCubit(
      repository: module.repository,
    );

    await cubit.fetchPartners();

    expect(module.lastSearch?.status, isNull);
    await cubit.close();
  });

  test('main list requires at least one transactional role', () async {
    final module = _RecordingPartnerModule();
    final cubit = PartnerListCubit(
      repository: module.repository,
    );

    await cubit.fetchPartners();

    expect(module.lastSearch?.requireAnyRole, isTrue);
    await cubit.close();
  });

  test('keyword search keeps all-status filter', () async {
    final module = _RecordingPartnerModule();
    final cubit = PartnerListCubit(
      repository: module.repository,
    );

    cubit.searchByKeyword('Minh');
    await cubit.stream.firstWhere((state) => state is PartnerListLoaded);

    expect(module.lastSearch?.query, 'Minh');
    expect(module.lastSearch?.status, isNull);
    await cubit.close();
  });

  test('both-role filter is forwarded to backend without local filtering', () async {
    final module = _RecordingPartnerModule(
      result: PartnerSearchResultDto(
        items: List.generate(
          20,
          (index) => PartnerListItemDto(
            partnerId: 'p-both-$index',
            partnerType: PartnerType.organization,
            status: PartnerStatus.active,
            displayName: 'Both roles $index',
            roles: const [PartnerRoleType.customer, PartnerRoleType.supplier],
          ),
        ),
        total: 25,
        page: 1,
        limit: 20,
      ),
    );
    final cubit = PartnerListCubit(
      repository: module.repository,
    );

    cubit.applyFilters(roleFilter: PartnerRoleFilter.both);
    await cubit.stream.firstWhere((state) => state is PartnerListLoaded);

    expect(module.lastSearch?.requireBothRoles, isTrue);
    expect((cubit.state as PartnerListLoaded).total, 25);
    expect((cubit.state as PartnerListLoaded).hasReachedMax, isFalse);
    await cubit.close();
  });

  group('sort option is forwarded as p_sort (behavior parity 4-B B1)', () {
    const expected = {
      PartnerSortOption.updatedAtDesc: 'updated_at_desc',
      PartnerSortOption.updatedAtAsc: 'updated_at_asc',
      PartnerSortOption.nameAsc: 'display_name_asc',
      PartnerSortOption.nameDesc: 'display_name_desc',
    };
    for (final entry in expected.entries) {
      test('${entry.key.name} -> ${entry.value}', () async {
        final module = _RecordingPartnerModule();
        final cubit = PartnerListCubit(repository: module.repository);

        cubit.applyFilters(sortOption: entry.key);
        await cubit.stream.firstWhere((state) => state is PartnerListLoaded);

        expect(module.lastSearch?.sort, entry.value);
        await cubit.close();
      });
    }
  });

  test('ignores a search response that completes after the cubit is closed', () async {
    final queryStarted = Completer<void>();
    final result = Completer<PartnerSearchResultDto>();
    final cubit = PartnerListCubit(
      repository: ScriptedPartnerRepository(
        onCall: (_, _) {
          if (!queryStarted.isCompleted) queryStarted.complete();
          return result.future;
        },
      ),
    );

    final fetch = cubit.fetchPartners();
    await queryStarted.future;
    await cubit.close();
    result.complete(
      const PartnerSearchResultDto(
        items: [],
        total: 0,
        page: 1,
        limit: 20,
      ),
    );

    await expectLater(fetch, completes);
  });

  test('clearFilters keeps sort', () async {
    final module = _RecordingPartnerModule();
    final cubit = PartnerListCubit(repository: module.repository);

    cubit.applyFilters(
      roleFilter: PartnerRoleFilter.customer,
      sortOption: PartnerSortOption.nameAsc,
    );
    await cubit.stream.firstWhere((state) => state is PartnerListLoaded);

    cubit.clearFilters();
    await cubit.stream.firstWhere((state) => state is PartnerListLoaded);

    expect(cubit.state.sortOption, PartnerSortOption.nameAsc);
    expect(cubit.state.roleFilter, isNull);
    expect(module.lastSearch?.sort, 'display_name_asc');
    await cubit.close();
  });

  test('applySelection sends all four filters', () async {
    final module = _RecordingPartnerModule();
    final cubit = PartnerListCubit(repository: module.repository);

    cubit.applySelection(
      const PartnerFilterSelection(
        role: PartnerRoleFilter.supplier,
        partnerType: PartnerType.organization,
        status: PartnerStatus.inactive,
        updatedTime: PartnerUpdatedTimeFilter.last30Days,
      ),
    );
    await cubit.stream.firstWhere((state) => state is PartnerListLoaded);

    final last = module.repository.callsOf('search').last.args;
    expect(last['role'], PartnerRoleType.supplier);
    expect(last['partnerType'], PartnerType.organization);
    expect(last['status'], PartnerStatus.inactive);
    expect(last['updatedWithinDays'], 30);
    await cubit.close();
  });

  test('applySelection with a null group clears that filter', () async {
    final module = _RecordingPartnerModule();
    final cubit = PartnerListCubit(repository: module.repository);

    cubit.applySelection(
      const PartnerFilterSelection(status: PartnerStatus.active),
    );
    await cubit.stream.firstWhere((state) => state is PartnerListLoaded);
    expect(module.lastSearch?.status, PartnerStatus.active);

    cubit.applySelection(const PartnerFilterSelection(status: null));
    await cubit.stream.firstWhere((state) => state is PartnerListLoaded);
    expect(module.lastSearch?.status, isNull);
    await cubit.close();
  });

  group('stale responses (R8)', () {
    List<PartnerListItemDto> items(String prefix, int n) => List.generate(
      n,
      (i) => PartnerListItemDto(
        partnerId: '$prefix-$i',
        displayName: '$prefix $i',
        partnerType: PartnerType.person,
        status: PartnerStatus.active,
        roles: const [PartnerRoleType.customer],
      ),
    );

    test('page 2 of the old query arriving after a new search is dropped', () async {
      final page2 = Completer<PartnerSearchResultDto>();
      final repo = ScriptedPartnerRepository(
        onCall: (method, args) {
          if (args['page'] == 2) return page2.future;
          final q = args['query'] as String?;
          return PartnerSearchResultDto(
            items: q == null ? items('old', 20) : items('new', 3),
            page: 1,
            limit: 20,
            total: q == null ? 40 : 3,
          );
        },
      );
      final cubit = PartnerListCubit(repository: repo);
      await cubit.fetchPartners();
      final loadMore = cubit.fetchPartners();
      await cubit.fetchPartners(isRefresh: true, query: 'new');

      page2.complete(
        PartnerSearchResultDto(items: items('old2', 20), page: 2, limit: 20, total: 40),
      );
      await loadMore;

      final state = cubit.state as PartnerListLoaded;
      expect(state.query, 'new');
      expect(state.items.map((e) => e.partnerId), ['new-0', 'new-1', 'new-2']);
      await cubit.close();
    });

    test('page 2 failure of the old query after a new search shows no error', () async {
      final page2 = Completer<PartnerSearchResultDto>();
      final repo = ScriptedPartnerRepository(
        onCall: (method, args) {
          if (args['page'] == 2) return page2.future;
          final q = args['query'] as String?;
          return PartnerSearchResultDto(
            items: q == null ? items('old', 20) : const [],
            page: 1,
            limit: 20,
            total: q == null ? 40 : 0,
          );
        },
      );
      final cubit = PartnerListCubit(repository: repo);
      await cubit.fetchPartners();
      final loadMore = cubit.fetchPartners();
      await cubit.fetchPartners(isRefresh: true, query: 'zzz');

      page2.completeError(const AppException(AppErrorCode.network));
      await loadMore;

      final state = cubit.state;
      expect(state, isA<PartnerListLoaded>());
      expect((state as PartnerListLoaded).loadMoreFailed, isFalse);
      expect(state.items, isEmpty);
      await cubit.close();
    });
  });

  test('load more ignored while loading', () async {
    final page2Completer = Completer<PartnerSearchResultDto>();
    final repo = ScriptedPartnerRepository(
      onCall: (method, args) {
        if (method == 'search') {
          final page = args['page'] as int;
          if (page == 1) {
            return PartnerSearchResultDto(
              items: List.generate(
                20,
                (i) => PartnerListItemDto(
                  partnerId: 'p-$i',
                  displayName: 'Partner $i',
                  partnerType: PartnerType.person,
                  status: PartnerStatus.active,
                  roles: const [PartnerRoleType.customer],
                ),
              ),
              page: 1,
              limit: 20,
              total: 40,
            );
          }
          return page2Completer.future;
        }
        return null;
      },
    );
    final cubit = PartnerListCubit(repository: repo);
    await cubit.fetchPartners();

    final f1 = cubit.fetchPartners();
    final f2 = cubit.fetchPartners();
    final f3 = cubit.fetchPartners();
    expect(
      repo.callsOf('search').where((c) => c.args['page'] == 2).length,
      1,
    );

    page2Completer.complete(
      const PartnerSearchResultDto(items: [], page: 2, limit: 20, total: 40),
    );
    await Future.wait([f1, f2, f3]);
    await cubit.close();
  });

  test('load more failure keeps page one and flags loadMoreFailed', () async {
    const err = AppException(AppErrorCode.network);
    final repo = ScriptedPartnerRepository(
      onCall: (method, args) {
        if (method == 'search') {
          final page = args['page'] as int;
          if (page == 1) {
            return PartnerSearchResultDto(
              items: List.generate(
                20,
                (i) => PartnerListItemDto(
                  partnerId: 'p-$i',
                  displayName: 'Partner $i',
                  partnerType: PartnerType.person,
                  status: PartnerStatus.active,
                  roles: const [PartnerRoleType.customer],
                ),
              ),
              page: 1,
              limit: 20,
              total: 40,
            );
          }
          throw err;
        }
        return null;
      },
    );
    final cubit = PartnerListCubit(repository: repo);
    await cubit.fetchPartners();
    await cubit.fetchPartners();

    final state = cubit.state as PartnerListLoaded;
    expect(state.items, hasLength(20));
    expect(state.total, 40);
    expect(state.loadMoreFailed, isTrue);
    expect(state.loadMoreMessage, err.userMessage());
    await cubit.close();
  });

  test('first load failure uses userMessage, not toString', () async {
    final repo = ScriptedPartnerRepository(
      onCall: (_, _) => throw StateError('raw internal boom'),
    );
    final cubit = PartnerListCubit(repository: repo);
    await cubit.fetchPartners();

    final state = cubit.state as PartnerListError;
    expect(state.message, const AppException(AppErrorCode.unknown).userMessage());
    expect(state.message, isNot(contains('raw internal boom')));
    await cubit.close();
  });

  test('after clearLoadMoreFailure scrolling loads page two again', () async {
    var shouldFail = true;
    final repo = ScriptedPartnerRepository(
      onCall: (method, args) {
        if (method == 'search') {
          final page = args['page'] as int;
          if (page == 1) {
            return PartnerSearchResultDto(
              items: List.generate(
                20,
                (i) => PartnerListItemDto(
                  partnerId: 'p-$i',
                  displayName: 'Partner $i',
                  partnerType: PartnerType.person,
                  status: PartnerStatus.active,
                  roles: const [PartnerRoleType.customer],
                ),
              ),
              page: 1,
              limit: 20,
              total: 40,
            );
          }
          if (shouldFail) throw const AppException(AppErrorCode.network);
          return const PartnerSearchResultDto(
            items: [
              PartnerListItemDto(
                partnerId: 'p-20',
                displayName: 'Partner 20',
                partnerType: PartnerType.person,
                status: PartnerStatus.active,
                roles: [PartnerRoleType.customer],
              ),
            ],
            page: 2,
            limit: 20,
            total: 21,
          );
        }
        return null;
      },
    );
    final cubit = PartnerListCubit(repository: repo);
    await cubit.fetchPartners();
    await cubit.fetchPartners();
    expect((cubit.state as PartnerListLoaded).loadMoreFailed, isTrue);

    cubit.clearLoadMoreFailure();
    expect((cubit.state as PartnerListLoaded).loadMoreFailed, isFalse);

    shouldFail = false;
    await cubit.fetchPartners();
    final state = cubit.state as PartnerListLoaded;
    expect(state.items, hasLength(21));
    expect(repo.callsOf('search').last.args['page'], 2);
    await cubit.close();
  });
}

/// Repository ghi lại lần tìm cuối; [result] là kết quả trả về.
final class _RecordingPartnerModule {
  _RecordingPartnerModule({
    this.result = const PartnerSearchResultDto(
      items: [],
      total: 0,
      page: 1,
      limit: 20,
    ),
  }) {
    repository = ScriptedPartnerRepository(onCall: (_, _) => result);
  }

  final PartnerSearchResultDto result;
  late final ScriptedPartnerRepository repository;

  /// Đối số lần gọi `search` cuối.
  _SearchArgs? get lastSearch =>
      repository.invocations.isEmpty ? null : _SearchArgs(repository.invocations.last.args);
}

final class _SearchArgs {
  const _SearchArgs(this.args);

  final Map<String, Object?> args;

  int? get updatedWithinDays => args['updatedWithinDays'] as int?;
  PartnerStatus? get status => args['status'] as PartnerStatus?;
  bool get requireAnyRole => args['requireAnyRole'] as bool;
  bool get requireBothRoles => args['requireBothRoles'] as bool;
  String? get query => args['query'] as String?;
  String? get sort => args['sort'] as String?;
}
