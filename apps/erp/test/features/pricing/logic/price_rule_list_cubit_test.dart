import 'dart:async';

import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/pricing/data/customer_price_rule_repository.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/data/pricing_errors.dart';
import 'package:erp/features/pricing/logic/price_rule_list_query.dart';
import 'package:erp/features/pricing/presentation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_customer_price_rule_repository.dart';

void main() {
  test('pending success is inert after cubit closes', () async {
    final repo = _DelayedPricingRepository();
    final cubit = _createCubit(repo);

    final operation = cubit.fetchRules();
    await repo.started.future;
    await cubit.close();
    repo.completeSuccess();

    await expectLater(operation, completes);
  });

  test('pending failure is inert after cubit closes', () async {
    final repo = _DelayedPricingRepository();
    final cubit = _createCubit(repo);

    final operation = cubit.fetchRules();
    await repo.started.future;
    await cubit.close();
    repo.completeError(
      const AppException(PricingErrorCodes.systemError),
    );

    await expectLater(operation, completes);
  });

  group('Quick filter and Advanced filter synchronization', () {
    test('reads quick counts and overall count', () async {
      final repo = _ImmediatePricingRepository(
        pages: [
          CustomerPriceRuleSearchResultDto(
            page: CursorPageDto(
              items: [_sampleListItem(id: 'r1', warningCodes: const [])],
              hasMore: false,
            ),
            availableActions: const [PricingAvailableActions.createManual],
            totalCount: 24,
            quickCounts: const PriceRuleQuickCounts(
              all: 24,
              applying: 15,
              belowFloor: 1,
            ),
            overallCount: 24,
          ),
        ],
      );
      final cubit = _createCubit(repo);

      await cubit.fetchRules();

      expect(cubit.state.quickCounts?.applying, 15);
      expect(cubit.state.overallCount, 24);

      await cubit.close();
    });

    // T4-F1 Q4: chip Đang áp dụng tách khỏi bộ lọc nâng cao
    test('quick applying does not touch advanced status', () async {
      final repo = _ImmediatePricingRepository();
      final cubit = _createCubit(repo);

      cubit.applyQuickFilter(CustomerPriceRuleQuickFilter.applying);
      await pumpEventQueue();

      expect(cubit.state.quickFilter, CustomerPriceRuleQuickFilter.applying);
      expect(cubit.state.advancedFilter.status, isNull);
      expect(cubit.state.advancedFilter.activeCount, 0);
      expect(
        repo.lastCall?.args['quickFilter'],
        CustomerPriceRuleQuickFilter.applying,
      );
      expect(repo.lastCall?.args['statuses'], isEmpty);

      await cubit.close();
    });

    // T4-F1 Q4
    test('advanced status applying keeps chip', () async {
      final repo = _ImmediatePricingRepository();
      final cubit = _createCubit(repo);

      cubit.applyAdvancedFilter(
        const PriceRuleAdvancedFilter(
          status: CustomerPriceRuleDerivedStatus.applying,
        ),
      );
      await pumpEventQueue();

      expect(cubit.state.quickFilter, CustomerPriceRuleQuickFilter.all);
      expect(
        cubit.state.advancedFilter.status,
        CustomerPriceRuleDerivedStatus.applying,
      );
      expect(cubit.state.advancedFilter.activeCount, 1);
      expect(repo.lastCall?.args['quickFilter'], CustomerPriceRuleQuickFilter.all);
      expect(
        repo.lastCall?.args['statuses'],
        [CustomerPriceRuleDerivedStatus.applying],
      );

      await cubit.close();
    });

    test('below floor chip and warning stay in sync', () async {
      final repo = _ImmediatePricingRepository();
      final cubit = _createCubit(repo);

      cubit.applyQuickFilter(CustomerPriceRuleQuickFilter.belowFloor);
      await pumpEventQueue();
      expect(
        cubit.state.advancedFilter.warning,
        PriceRuleWarningFilter.belowFloor,
      );

      cubit.applyAdvancedFilter(const PriceRuleAdvancedFilter(warning: null));
      await pumpEventQueue();
      expect(cubit.state.quickFilter, CustomerPriceRuleQuickFilter.all);
      expect(cubit.state.advancedFilter.warning, isNull);

      await cubit.close();
    });

    test('same quick filter does nothing', () async {
      final repo = _ImmediatePricingRepository();
      final cubit = _createCubit(repo);

      await cubit.fetchRules();
      expect(repo.searchCalls, 1);

      cubit.applyQuickFilter(CustomerPriceRuleQuickFilter.all);
      await pumpEventQueue();
      expect(repo.searchCalls, 1);

      await cubit.close();
    });

    test('apply same advanced filter does nothing', () async {
      final repo = _ImmediatePricingRepository();
      final cubit = _createCubit(repo);

      await cubit.fetchRules();
      expect(repo.searchCalls, 1);

      cubit.applyAdvancedFilter(PriceRuleAdvancedFilter.empty);
      await pumpEventQueue();
      expect(repo.searchCalls, 1);

      await cubit.close();
    });

    test('apply same sort does nothing', () async {
      final repo = _ImmediatePricingRepository();
      final cubit = _createCubit(repo);

      await cubit.fetchRules();
      expect(repo.searchCalls, 1);

      cubit.applySort(PriceRuleSortOption.updatedAtDesc);
      await pumpEventQueue();
      expect(repo.searchCalls, 1);

      await cubit.close();
    });

    test('cubit sends params from priceRuleSearchParams', () async {
      final repo = _ImmediatePricingRepository();
      final cubit = _createCubit(repo);

      cubit.applyQuickFilter(CustomerPriceRuleQuickFilter.belowFloor);
      await pumpEventQueue();
      const advanced = PriceRuleAdvancedFilter(
        status: CustomerPriceRuleDerivedStatus.disabled,
        warning: PriceRuleWarningFilter.belowFloor,
      );
      cubit.applyAdvancedFilter(advanced);
      await pumpEventQueue();

      final expected = priceRuleSearchParams(
        query: cubit.state.query,
        quick: cubit.state.quickFilter,
        advanced: cubit.state.advancedFilter,
        sort: cubit.state.sortOption,
      );
      expect(repo.lastCall?.args['q'], expected.q);
      expect(repo.lastCall?.args['quickFilter'], expected.quickFilter);
      expect(repo.lastCall?.args['statuses'], expected.statuses);
      expect(repo.lastCall?.args['sources'], expected.sources);
      expect(repo.lastCall?.args['updatedWithin'], expected.updatedWithin);
      expect(repo.lastCall?.args['sort'], expected.sort);

      await cubit.close();
    });

    test('clearFilters keeps query', () async {
      final repo = _ImmediatePricingRepository();
      final cubit = _createCubit(repo);

      cubit.search('an');
      await pumpEventQueue();
      cubit.applyQuickFilter(CustomerPriceRuleQuickFilter.applying);
      await pumpEventQueue();
      cubit.applyAdvancedFilter(
        const PriceRuleAdvancedFilter(
          status: CustomerPriceRuleDerivedStatus.disabled,
        ),
      );
      await pumpEventQueue();
      final beforeCalls = repo.searchCalls;

      cubit.clearFilters();
      await pumpEventQueue();

      expect(repo.searchCalls, beforeCalls + 1);
      expect(cubit.state.quickFilter, CustomerPriceRuleQuickFilter.all);
      expect(cubit.state.advancedFilter.hasActiveFilters, isFalse);
      expect(cubit.state.query, 'an');
      expect(repo.lastCall?.args['q'], 'an');

      await cubit.close();
    });

    test('stale response is ignored', () async {
      final c1 = Completer<CustomerPriceRuleSearchResultDto>();
      final c2 = Completer<CustomerPriceRuleSearchResultDto>();
      final repo = _CompleterPricingRepository([c1, c2]);
      final cubit = _createCubit(repo);

      cubit.search('an');
      cubit.search('an phát');

      c2.complete(
        CustomerPriceRuleSearchResultDto(
          page: CursorPageDto(
            items: [_sampleListItem(id: 'an-phat', warningCodes: const [])],
            hasMore: false,
          ),
          availableActions: const [],
          totalCount: 1,
        ),
      );
      await pumpEventQueue();

      c1.complete(
        CustomerPriceRuleSearchResultDto(
          page: CursorPageDto(
            items: [_sampleListItem(id: 'an-old', warningCodes: const [])],
            hasMore: false,
          ),
          availableActions: const [],
          totalCount: 1,
        ),
      );
      await pumpEventQueue();

      expect(cubit.state.items.map((e) => e.id).toList(), ['an-phat']);
      await cubit.close();
    });

    test('load more ignored while loading', () async {
      final c1 = Completer<CustomerPriceRuleSearchResultDto>();
      final c2 = Completer<CustomerPriceRuleSearchResultDto>();
      final repo = _CompleterPricingRepository([c1, c2]);
      final cubit = _createCubit(repo);

      final p1Items = [
        for (var i = 0; i < 20; i++)
          _sampleListItem(id: 'p1-$i', warningCodes: const []),
      ];
      final p2Items = [
        for (var i = 0; i < 20; i++)
          _sampleListItem(id: 'p2-$i', warningCodes: const []),
      ];

      final f1 = cubit.fetchRules();
      c1.complete(
        CustomerPriceRuleSearchResultDto(
          page: CursorPageDto(items: p1Items, hasMore: true, nextCursor: 'c2'),
          availableActions: const [],
          totalCount: 40,
        ),
      );
      await f1;

      final f2 = cubit.fetchRules();
      unawaited(cubit.fetchRules());
      unawaited(cubit.fetchRules());

      final withCursor = repo.calls
          .where((c) => c.method == 'search' && c.args['cursor'] != null)
          .toList();
      expect(withCursor, hasLength(1));

      c2.complete(
        CustomerPriceRuleSearchResultDto(
          page: CursorPageDto(items: p2Items, hasMore: false),
          availableActions: const [],
          totalCount: 40,
        ),
      );
      await f2;

      expect(cubit.state.items, hasLength(40));
      await cubit.close();
    });

    test('refresh during load more wins', () async {
      final c1 = Completer<CustomerPriceRuleSearchResultDto>();
      final c2 = Completer<CustomerPriceRuleSearchResultDto>();
      final c3 = Completer<CustomerPriceRuleSearchResultDto>();
      final repo = _CompleterPricingRepository([c1, c2, c3]);
      final cubit = _createCubit(repo);

      final f1 = cubit.fetchRules();
      c1.complete(
        CustomerPriceRuleSearchResultDto(
          page: CursorPageDto(
            items: [_sampleListItem(id: 'p1', warningCodes: const [])],
            hasMore: true,
            nextCursor: 'c2',
          ),
          availableActions: const [],
          totalCount: 2,
        ),
      );
      await f1;

      unawaited(cubit.fetchRules());
      cubit.search('an');

      c3.complete(
        CustomerPriceRuleSearchResultDto(
          page: CursorPageDto(
            items: [_sampleListItem(id: 'search-an', warningCodes: const [])],
            hasMore: false,
          ),
          availableActions: const [],
          totalCount: 1,
        ),
      );
      await pumpEventQueue();

      c2.complete(
        CustomerPriceRuleSearchResultDto(
          page: CursorPageDto(
            items: [_sampleListItem(id: 'p2-stale', warningCodes: const [])],
            hasMore: false,
          ),
          availableActions: const [],
          totalCount: 2,
        ),
      );
      await pumpEventQueue();

      expect(cubit.state.items.map((e) => e.id).toList(), ['search-an']);
      await cubit.close();
    });

    test('load more error keeps items', () async {
      final c1 = Completer<CustomerPriceRuleSearchResultDto>();
      final c2 = Completer<CustomerPriceRuleSearchResultDto>();
      final repo = _CompleterPricingRepository([c1, c2]);
      final cubit = _createCubit(repo);

      final items = [
        for (var i = 0; i < 20; i++)
          _sampleListItem(id: 'r-$i', warningCodes: const []),
      ];
      const counts = PriceRuleQuickCounts(all: 25, applying: 20, belowFloor: 1);

      final f1 = cubit.fetchRules();
      c1.complete(
        CustomerPriceRuleSearchResultDto(
          page: CursorPageDto(items: items, hasMore: true, nextCursor: 'c2'),
          availableActions: const [],
          totalCount: 25,
          quickCounts: counts,
          overallCount: 25,
        ),
      );
      await f1;

      final f2 = cubit.fetchRules();
      c2.completeError(const AppException(PricingErrorCodes.systemError));
      await f2;

      expect(cubit.state, isA<PriceRuleListError>());
      expect(cubit.state.items, hasLength(20));
      expect(cubit.state.quickCounts, counts);
      expect(cubit.state.overallCount, 25);
      await cubit.close();
    });

    group('B1 — behavioral preservation tests', () {
      test('b1_quick_below_floor_params', () async {
        final repo = _ImmediatePricingRepository();
        final cubit = _createCubit(repo);

        cubit.applyQuickFilter(CustomerPriceRuleQuickFilter.belowFloor);
        await pumpEventQueue();

        expect(
          repo.lastCall?.args['quickFilter'],
          CustomerPriceRuleQuickFilter.belowFloor,
        );
        expect(
          cubit.state.advancedFilter.warning,
          PriceRuleWarningFilter.belowFloor,
        );

        await cubit.close();
      });

      test('b1_advanced_source_params', () async {
        final repo = _ImmediatePricingRepository();
        final cubit = _createCubit(repo);

        cubit.applyAdvancedFilter(
          const PriceRuleAdvancedFilter(
            source: CustomerPriceRuleSourceType.manual,
          ),
        );
        await pumpEventQueue();

        expect(repo.lastCall?.args['sources'], [
          CustomerPriceRuleSourceType.manual,
        ]);
        expect(repo.lastCall?.args['statuses'], isEmpty);

        await cubit.close();
      });

      test('b1_load_more_appends_with_cursor', () async {
        final repo = _ImmediatePricingRepository(
          pages: [
            CustomerPriceRuleSearchResultDto(
              page: CursorPageDto(
                items: [_sampleListItem(id: 'r1', warningCodes: const [])],
                nextCursor: 'c2',
                hasMore: true,
              ),
              availableActions: const [PricingAvailableActions.createManual],
              totalCount: 2,
            ),
            CustomerPriceRuleSearchResultDto(
              page: CursorPageDto(
                items: [_sampleListItem(id: 'r2', warningCodes: const [])],
                nextCursor: null,
                hasMore: false,
              ),
              availableActions: const [PricingAvailableActions.createManual],
              totalCount: 2,
            ),
          ],
        );
        final cubit = _createCubit(repo);

        await cubit.fetchRules(isRefresh: true);
        expect(cubit.state.items.map((i) => i.id).toList(), ['r1']);
        expect(cubit.state.hasReachedMax, isFalse);

        await cubit.fetchRules();
        expect(repo.calls, hasLength(2));
        expect(repo.calls[1].args['cursor'], 'c2');
        expect(cubit.state.items.map((i) => i.id).toList(), ['r1', 'r2']);
        expect(cubit.state.hasReachedMax, isTrue);

        await cubit.close();
      });

      test('h2_sort_sent_to_server', () async {
        final repo = _ImmediatePricingRepository(
          pages: [
            CustomerPriceRuleSearchResultDto(
              page: CursorPageDto(
                items: [
                  _sampleListItem(id: 'r1', warningCodes: const []),
                  _sampleListItem(id: 'r2', warningCodes: const []),
                ],
                hasMore: false,
              ),
              availableActions: const [PricingAvailableActions.createManual],
              totalCount: 2,
            ),
          ],
        );
        final cubit = _createCubit(repo);

        cubit.applySort(PriceRuleSortOption.priceDesc);
        await pumpEventQueue();

        expect(repo.calls, hasLength(1));
        expect(repo.lastCall?.args['sort'], PriceRuleSortOption.priceDesc);
        expect(cubit.state.items.map((i) => i.id).toList(), ['r1', 'r2']);

        await cubit.close();
      });

      test('h2_updated_within_sent', () async {
        final repo = _ImmediatePricingRepository();
        final cubit = _createCubit(repo);

        cubit.applyAdvancedFilter(
          const PriceRuleAdvancedFilter(
            updatedWithin: PriceRuleUpdatedWithin.last7Days,
          ),
        );
        await pumpEventQueue();

        expect(repo.calls, hasLength(1));
        expect(
          repo.lastCall?.args['updatedWithin'],
          PriceRuleUpdatedWithin.last7Days,
        );

        await cubit.close();
      });

      test('h2_sort_change_resets_cursor', () async {
        final repo = _ImmediatePricingRepository(
          pages: [
            CustomerPriceRuleSearchResultDto(
              page: CursorPageDto(
                items: [_sampleListItem(id: 'r1', warningCodes: const [])],
                nextCursor: 'c2',
                hasMore: true,
              ),
              availableActions: const [PricingAvailableActions.createManual],
              totalCount: 5,
            ),
          ],
        );
        final cubit = _createCubit(repo);

        await cubit.fetchRules(isRefresh: true);
        expect(cubit.state.items, hasLength(1));

        cubit.applySort(PriceRuleSortOption.customerNameAsc);
        await pumpEventQueue();

        expect(repo.calls, hasLength(2));
        expect(repo.calls[1].args['cursor'], isNull);
        expect(repo.calls[1].args['sort'], PriceRuleSortOption.customerNameAsc);

        await cubit.close();
      });

      test('h4_total_from_server', () async {
        final repo = _ImmediatePricingRepository(
          pages: [
            CustomerPriceRuleSearchResultDto(
              page: CursorPageDto(
                items: [_sampleListItem(id: 'r1', warningCodes: const [])],
                hasMore: false,
              ),
              availableActions: const [PricingAvailableActions.createManual],
              totalCount: 45,
            ),
          ],
        );
        final cubit = _createCubit(repo);

        await cubit.fetchRules(isRefresh: true);
        expect(cubit.state.totalCount, 45);

        await cubit.close();
      });
    });
  });
}

CustomerPriceRuleListItemDto _sampleListItem({
  required String id,
  required List<String> warningCodes,
}) => CustomerPriceRuleListItemDto(
  id: id,
  customer: const CustomerRefDto(
    customerId: 'customer-1',
    displayName: 'Khách A',
    status: 'active',
  ),
  productUnit: const ProductUnitRefDto(
    productId: 'product-1',
    productName: 'Sản phẩm A',
    productUnitId: 'unit-1',
    unitName: 'Hộp',
    sellableStatus: 'active',
  ),
  price: const MoneyDto(amountMinor: 100000, currencyCode: 'VND'),
  effectivePeriod: EffectivePeriodDto(effectiveFrom: DateTime.utc(2026, 7, 1)),
  ruleType: CustomerPriceRuleType.specialPrice,
  sourceType: CustomerPriceRuleSourceType.manual,
  persistedStatus: CustomerPriceRuleStatus.active,
  derivedStatus: CustomerPriceRuleDerivedStatus.applying,
  validationOutcome: RuleValidationOutcomeDto(
    outcome: warningCodes.isEmpty ? 'valid' : 'warning',
    warningCodes: warningCodes,
    blockingCodes: const [],
    floorPriceHidden: true,
  ),
  updatedAt: DateTime.utc(2026, 7, 20),
);

PriceRuleListCubit _createCubit(CustomerPriceRuleRepository repository) =>
    PriceRuleListCubit(repository: repository);

final class _DelayedPricingRepository extends FakeCustomerPriceRuleRepository {
  final started = Completer<void>();
  final _result = Completer<CustomerPriceRuleSearchResultDto>();

  void completeSuccess() {
    _result.complete(
      const CustomerPriceRuleSearchResultDto(
        page: CursorPageDto(items: [], hasMore: false),
        availableActions: [],
        totalCount: 0,
      ),
    );
  }

  void completeError(Object error) => _result.completeError(error);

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
    if (!started.isCompleted) started.complete();
    return _result.future;
  }
}

final class _ImmediatePricingRepository extends FakeCustomerPriceRuleRepository {
  _ImmediatePricingRepository({List<CustomerPriceRuleSearchResultDto>? pages})
    : _pages = pages ?? const [];

  final List<CustomerPriceRuleSearchResultDto> _pages;
  FakePricingCall? get lastCall => calls.isEmpty ? null : calls.last;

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
    final index = calls.length;
    calls.add(
      FakePricingCall('search', {
        'businessDate': businessDate,
        'q': q,
        'quickFilter': quickFilter,
        'statuses': statuses,
        'sources': sources,
        'customerId': customerId,
        'productId': productId,
        'cursor': cursor,
        'limit': limit,
        'sort': sort,
        'updatedWithin': updatedWithin,
      }),
    );
    if (index < _pages.length) {
      return _pages[index];
    }
      return const CustomerPriceRuleSearchResultDto(
        page: CursorPageDto(items: [], hasMore: false),
        availableActions: [],
        totalCount: 0,
      );
    }
  }

final class _CompleterPricingRepository extends FakeCustomerPriceRuleRepository {
  _CompleterPricingRepository(this._completers);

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
        'businessDate': businessDate,
        'q': q,
        'quickFilter': quickFilter,
        'statuses': statuses,
        'sources': sources,
        'customerId': customerId,
        'productId': productId,
        'cursor': cursor,
        'limit': limit,
        'sort': sort,
        'updatedWithin': updatedWithin,
      }),
    );
    return _completers[idx].future;
  }
}
