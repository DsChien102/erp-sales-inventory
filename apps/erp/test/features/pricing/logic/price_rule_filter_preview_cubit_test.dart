import 'dart:async';

import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/data/pricing_errors.dart';
import 'package:erp/features/pricing/logic/price_rule_filter_preview_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_list_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_list_filters.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_customer_price_rule_repository.dart';

void main() {
  test('initial uses applied count without call', () async {
    final repo = _CountingFakeRepository();
    final cubit = PriceRuleFilterPreviewCubit(
      repository: repo,
      base: const PriceRuleFilterBase(
        quick: CustomerPriceRuleQuickFilter.all,
        applied: PriceRuleAdvancedFilter.empty,
        appliedCount: 24,
      ),
    );

    await pumpEventQueue();

    expect(cubit.state.draft, PriceRuleAdvancedFilter.empty);
    expect(cubit.state.count, 24);
    expect(cubit.state.failed, isFalse);
    expect(repo.searchCalls, 0);

    await cubit.close();
  });

  test('initial without count calls immediately', () async {
    final repo = _CountingFakeRepository();
    final cubit = PriceRuleFilterPreviewCubit(
      repository: repo,
      base: const PriceRuleFilterBase(
        quick: CustomerPriceRuleQuickFilter.all,
        applied: PriceRuleAdvancedFilter.empty,
        appliedCount: null,
      ),
    );

    await pumpEventQueue();

    expect(repo.searchCalls, 1);
    expect(repo.calls.single.args['limit'], 1);
    expect(repo.calls.single.args['cursor'], isNull);
    expect(cubit.state.count, 24);
    expect(cubit.state.failed, isFalse);

    await cubit.close();
  });

  test('select debounces and counts', () async {
    final repo = _CountingFakeRepository();
    final cubit = PriceRuleFilterPreviewCubit(
      repository: repo,
      base: const PriceRuleFilterBase(
        quick: CustomerPriceRuleQuickFilter.all,
        applied: PriceRuleAdvancedFilter.empty,
        appliedCount: 24,
      ),
      debounce: const Duration(milliseconds: 50),
    );

    cubit.select(
      const PriceRuleAdvancedFilter(
        status: CustomerPriceRuleDerivedStatus.disabled,
      ),
    );

    expect(cubit.state.count, 24);
    expect(repo.searchCalls, 0);

    await Future<void>.delayed(const Duration(milliseconds: 80));
    await pumpEventQueue();

    expect(repo.searchCalls, 1);
    expect(repo.calls.single.args['limit'], 1);
    expect(repo.calls.single.args['cursor'], isNull);
    expect(cubit.state.count, 1);
    expect(cubit.state.failed, isFalse);

    await cubit.close();
  });

  test('back to applied uses applied count', () async {
    final repo = _CountingFakeRepository();
    final cubit = PriceRuleFilterPreviewCubit(
      repository: repo,
      base: const PriceRuleFilterBase(
        quick: CustomerPriceRuleQuickFilter.all,
        applied: PriceRuleAdvancedFilter.empty,
        appliedCount: 24,
      ),
      debounce: const Duration(milliseconds: 50),
    );

    cubit.select(
      const PriceRuleAdvancedFilter(
        status: CustomerPriceRuleDerivedStatus.disabled,
      ),
    );
    cubit.select(PriceRuleAdvancedFilter.empty);

    await Future<void>.delayed(const Duration(milliseconds: 80));
    await pumpEventQueue();

    expect(repo.searchCalls, 0);
    expect(cubit.state.count, 24);

    await cubit.close();
  });

  test('stale count ignored', () async {
    final c1 = Completer<CustomerPriceRuleSearchResultDto>();
    final c2 = Completer<CustomerPriceRuleSearchResultDto>();
    final repo = _CompleterRepository([c1, c2]);
    final cubit = PriceRuleFilterPreviewCubit(
      repository: repo,
      base: const PriceRuleFilterBase(
        quick: CustomerPriceRuleQuickFilter.all,
        applied: PriceRuleAdvancedFilter.empty,
        appliedCount: 24,
      ),
      debounce: const Duration(milliseconds: 10),
    );

    cubit.select(
      const PriceRuleAdvancedFilter(
        status: CustomerPriceRuleDerivedStatus.disabled,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 25));

    cubit.select(
      const PriceRuleAdvancedFilter(
        status: CustomerPriceRuleDerivedStatus.applying,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 25));

    expect(repo.searchCalls, 2);

    c2.complete(_resultWithTotal(15));
    await pumpEventQueue();
    expect(cubit.state.count, 15);

    c1.complete(_resultWithTotal(1));
    await pumpEventQueue();
    expect(cubit.state.count, 15);

    await cubit.close();
  });

  test('error shows no count', () async {
    final repo = _ErrorRepository();
    final cubit = PriceRuleFilterPreviewCubit(
      repository: repo,
      base: const PriceRuleFilterBase(
        quick: CustomerPriceRuleQuickFilter.all,
        applied: PriceRuleAdvancedFilter.empty,
        appliedCount: 24,
      ),
      debounce: const Duration(milliseconds: 10),
    );

    cubit.select(
      const PriceRuleAdvancedFilter(
        status: CustomerPriceRuleDerivedStatus.disabled,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 30));
    await pumpEventQueue();

    expect(cubit.state.count, isNull);
    expect(cubit.state.failed, isTrue);

    await cubit.close();
  });

  test('close cancels pending count', () async {
    final repo = _CountingFakeRepository();
    final cubit = PriceRuleFilterPreviewCubit(
      repository: repo,
      base: const PriceRuleFilterBase(
        quick: CustomerPriceRuleQuickFilter.all,
        applied: PriceRuleAdvancedFilter.empty,
        appliedCount: 24,
      ),
      debounce: const Duration(milliseconds: 50),
    );

    cubit.select(
      const PriceRuleAdvancedFilter(
        status: CustomerPriceRuleDerivedStatus.disabled,
      ),
    );
    await cubit.close();

    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(repo.searchCalls, 0);

    // In-flight request completing after close does not emit / throw StateError.
    final c1 = Completer<CustomerPriceRuleSearchResultDto>();
    final repo2 = _CompleterRepository([c1]);
    final cubit2 = PriceRuleFilterPreviewCubit(
      repository: repo2,
      base: const PriceRuleFilterBase(
        quick: CustomerPriceRuleQuickFilter.all,
        applied: PriceRuleAdvancedFilter.empty,
        appliedCount: null,
      ),
    );
    await cubit2.close();
    c1.complete(_resultWithTotal(5));
    await pumpEventQueue();
  });

  test('preview count equals list total after apply', () async {
    // Case 1: chip belowFloor active, draft clears warning and picks status disabled.
    {
      final repo = _CountingFakeRepository();
      final listCubit = PriceRuleListCubit(repository: repo);
      listCubit.applyQuickFilter(CustomerPriceRuleQuickFilter.belowFloor);
      await pumpEventQueue();

      final previewCubit = PriceRuleFilterPreviewCubit(
        repository: repo,
        base: PriceRuleFilterBase(
          query: listCubit.state.query,
          quick: listCubit.state.quickFilter,
          applied: listCubit.state.advancedFilter,
          appliedCount: listCubit.state.totalCount,
        ),
        debounce: Duration.zero,
      );
      const draft = PriceRuleAdvancedFilter(
        status: CustomerPriceRuleDerivedStatus.disabled,
      );
      previewCubit.select(draft);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await pumpEventQueue();

      final previewCount = previewCubit.state.count;
      listCubit.applyAdvancedFilter(draft);
      await pumpEventQueue();

      expect(listCubit.state.quickFilter, CustomerPriceRuleQuickFilter.all);
      expect(previewCount, listCubit.state.totalCount);
      expect(previewCount, 1);

      await previewCubit.close();
      await listCubit.close();
    }

    // Case 2: chip applying active, draft picks status disabled -> 0.
    {
      final repo = _CountingFakeRepository();
      final listCubit = PriceRuleListCubit(repository: repo);
      listCubit.applyQuickFilter(CustomerPriceRuleQuickFilter.applying);
      await pumpEventQueue();

      final previewCubit = PriceRuleFilterPreviewCubit(
        repository: repo,
        base: PriceRuleFilterBase(
          query: listCubit.state.query,
          quick: listCubit.state.quickFilter,
          applied: listCubit.state.advancedFilter,
          appliedCount: listCubit.state.totalCount,
        ),
        debounce: Duration.zero,
      );
      const draft = PriceRuleAdvancedFilter(
        status: CustomerPriceRuleDerivedStatus.disabled,
      );
      previewCubit.select(draft);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await pumpEventQueue();

      final previewCount = previewCubit.state.count;
      listCubit.applyAdvancedFilter(draft);
      await pumpEventQueue();

      expect(previewCount, 0);
      expect(previewCount, listCubit.state.totalCount);

      await previewCubit.close();
      await listCubit.close();
    }

    // Case 3: chip all, draft only changes updatedWithin last7Days.
    {
      final repo = _CountingFakeRepository();
      final listCubit = PriceRuleListCubit(repository: repo);
      await listCubit.fetchRules(isRefresh: true);

      final previewCubit = PriceRuleFilterPreviewCubit(
        repository: repo,
        base: PriceRuleFilterBase(
          query: listCubit.state.query,
          quick: listCubit.state.quickFilter,
          applied: listCubit.state.advancedFilter,
          appliedCount: listCubit.state.totalCount,
        ),
        debounce: Duration.zero,
      );
      const draft = PriceRuleAdvancedFilter(
        updatedWithin: PriceRuleUpdatedWithin.last7Days,
      );
      previewCubit.select(draft);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await pumpEventQueue();

      final previewCount = previewCubit.state.count;
      listCubit.applyAdvancedFilter(draft);
      await pumpEventQueue();

      expect(previewCount, listCubit.state.totalCount);
      expect(previewCount, 10);

      await previewCubit.close();
      await listCubit.close();
    }
  });

  test('reset clears draft only', () async {
    final repo = _CountingFakeRepository();
    final listCubit = PriceRuleListCubit(repository: repo);
    listCubit.applyAdvancedFilter(
      const PriceRuleAdvancedFilter(
        status: CustomerPriceRuleDerivedStatus.disabled,
      ),
    );
    await pumpEventQueue();
    final listCallsBefore = repo.searchCalls;

    final previewCubit = PriceRuleFilterPreviewCubit(
      repository: repo,
      base: PriceRuleFilterBase(
        query: listCubit.state.query,
        quick: listCubit.state.quickFilter,
        applied: listCubit.state.advancedFilter,
        appliedCount: listCubit.state.totalCount,
      ),
      debounce: Duration.zero,
    );

    previewCubit.reset();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await pumpEventQueue();

    expect(previewCubit.state.draft, PriceRuleAdvancedFilter.empty);
    expect(
      listCubit.state.advancedFilter,
      const PriceRuleAdvancedFilter(
        status: CustomerPriceRuleDerivedStatus.disabled,
      ),
    );
    expect(repo.searchCalls, listCallsBefore + 1);

    await previewCubit.close();
    await listCubit.close();
  });
}

CustomerPriceRuleSearchResultDto _resultWithTotal(int total) =>
    CustomerPriceRuleSearchResultDto(
      page: const CursorPageDto(items: [], hasMore: false),
      availableActions: const [],
      totalCount: total,
    );

final class _FakeRule {
  const _FakeRule({
    required this.status,
    this.belowFloor = false,
    this.source = CustomerPriceRuleSourceType.manual,
    this.within7Days = false,
  });

  final CustomerPriceRuleDerivedStatus status;
  final bool belowFloor;
  final CustomerPriceRuleSourceType source;
  final bool within7Days;
}

/// Fake backend 24 giá riêng: 15 applying (trong đó 1 dưới sàn, 10 trong 7 ngày),
/// 1 disabled source manual, 8 expired.
final class _CountingFakeRepository extends FakeCustomerPriceRuleRepository {
  static final List<_FakeRule> _rules = [
    // 1 applying + belowFloor + within7Days
    const _FakeRule(
      status: CustomerPriceRuleDerivedStatus.applying,
      belowFloor: true,
      within7Days: true,
    ),
    // 9 applying + within7Days
    for (var i = 0; i < 9; i++)
      const _FakeRule(
        status: CustomerPriceRuleDerivedStatus.applying,
        within7Days: true,
      ),
    // 5 applying (> 7 days)
    for (var i = 0; i < 5; i++)
      const _FakeRule(status: CustomerPriceRuleDerivedStatus.applying),
    // 1 disabled source manual
    const _FakeRule(
      status: CustomerPriceRuleDerivedStatus.disabled,
      source: CustomerPriceRuleSourceType.manual,
    ),
    // 8 expired
    for (var i = 0; i < 8; i++)
      const _FakeRule(status: CustomerPriceRuleDerivedStatus.expired),
  ];

  @override
  Future<CustomerPriceRuleSearchResultDto> search({
    required DateTime businessDate,
    String? q,
    CustomerPriceRuleQuickFilter quickFilter = CustomerPriceRuleQuickFilter.all,
    List<CustomerPriceRuleDerivedStatus> statuses = const [],
    List<CustomerPriceRuleSourceType> sources = const [],
    String? customerId,
    String? productId,
    String? cursor,
    int limit = 20,
    PriceRuleSortOption sort = PriceRuleSortOption.updatedAtDesc,
    PriceRuleUpdatedWithin? updatedWithin,
  }) async {
    calls.add(
      FakePricingCall('search', {
        'businessDate': businessDate,
        'q': q,
        'quickFilter': quickFilter,
        'statuses': statuses,
        'sources': sources,
        'cursor': cursor,
        'limit': limit,
        'sort': sort,
        'updatedWithin': updatedWithin,
      }),
    );

    final matched = _rules.where((r) {
      if (quickFilter == CustomerPriceRuleQuickFilter.applying &&
          r.status != CustomerPriceRuleDerivedStatus.applying) {
        return false;
      }
      if (quickFilter == CustomerPriceRuleQuickFilter.belowFloor &&
          !r.belowFloor) {
        return false;
      }
      if (statuses.isNotEmpty && !statuses.contains(r.status)) {
        return false;
      }
      if (sources.isNotEmpty && !sources.contains(r.source)) {
        return false;
      }
      if (updatedWithin == PriceRuleUpdatedWithin.last7Days && !r.within7Days) {
        return false;
      }
      return true;
    }).length;

    return _resultWithTotal(matched);
  }
}

final class _CompleterRepository extends FakeCustomerPriceRuleRepository {
  _CompleterRepository(this._completers);

  final List<Completer<CustomerPriceRuleSearchResultDto>> _completers;

  @override
  Future<CustomerPriceRuleSearchResultDto> search({
    required DateTime businessDate,
    String? q,
    CustomerPriceRuleQuickFilter quickFilter = CustomerPriceRuleQuickFilter.all,
    List<CustomerPriceRuleDerivedStatus> statuses = const [],
    List<CustomerPriceRuleSourceType> sources = const [],
    String? customerId,
    String? productId,
    String? cursor,
    int limit = 20,
    PriceRuleSortOption sort = PriceRuleSortOption.updatedAtDesc,
    PriceRuleUpdatedWithin? updatedWithin,
  }) {
    final idx = calls.length;
    calls.add(
      FakePricingCall('search', {
        'quickFilter': quickFilter,
        'statuses': statuses,
        'sources': sources,
        'cursor': cursor,
        'limit': limit,
        'sort': sort,
        'updatedWithin': updatedWithin,
      }),
    );
    return _completers[idx].future;
  }
}

final class _ErrorRepository extends FakeCustomerPriceRuleRepository {
  @override
  Future<CustomerPriceRuleSearchResultDto> search({
    required DateTime businessDate,
    String? q,
    CustomerPriceRuleQuickFilter quickFilter = CustomerPriceRuleQuickFilter.all,
    List<CustomerPriceRuleDerivedStatus> statuses = const [],
    List<CustomerPriceRuleSourceType> sources = const [],
    String? customerId,
    String? productId,
    String? cursor,
    int limit = 20,
    PriceRuleSortOption sort = PriceRuleSortOption.updatedAtDesc,
    PriceRuleUpdatedWithin? updatedWithin,
  }) async {
    throw const AppException(PricingErrorCodes.noPermission);
  }
}
