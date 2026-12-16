import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/data/customer_price_rule_repository.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_list_filters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont;
import '../pricing_e2e_harness.dart';

class _PagedPricingRepository extends FakeCustomerPriceRuleRepository {
  _PagedPricingRepository({required this.totalItems});

  final int totalItems;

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
        'customerId': customerId,
        'productId': productId,
        'cursor': cursor,
        'limit': limit,
        'sort': sort,
        'updatedWithin': updatedWithin,
      }),
    );

    final start = cursor == null ? 0 : int.parse(cursor);
    final end = (start + limit).clamp(0, totalItems);
    final items = [
      for (var i = start; i < end; i++)
        CustomerPriceRuleListItemDto(
          id: 'paged-rule-$i',
          customer: CustomerRefDto(
            customerId: 'cus-$i',
            displayName: 'Khách hàng $i',
            status: 'active',
          ),
          productUnit: ProductUnitRefDto(
            productId: 'prod-$i',
            productName: 'Sản phẩm $i',
            productUnitId: 'unit-$i',
            unitName: 'Hộp',
            sellableStatus: 'active',
          ),
          price: MoneyDto(amountMinor: 90000 + i * 1000, currencyCode: 'VND'),
          effectivePeriod: EffectivePeriodDto(
            effectiveFrom: DateTime.utc(2026, 7, 1),
          ),
          ruleType: CustomerPriceRuleType.specialPrice,
          sourceType: CustomerPriceRuleSourceType.manual,
          persistedStatus: CustomerPriceRuleStatus.active,
          derivedStatus: CustomerPriceRuleDerivedStatus.applying,
          validationOutcome: const RuleValidationOutcomeDto(
            outcome: 'notChecked',
            warningCodes: [],
            blockingCodes: [],
            floorPriceHidden: true,
          ),
          updatedAt: DateTime.utc(2026, 7, 16),
        ),
    ];

    final hasMore = end < totalItems;
    return CustomerPriceRuleSearchResultDto(
      page: CursorPageDto(
        items: items,
        hasMore: hasMore,
        nextCursor: hasMore ? '$end' : null,
      ),
      availableActions: const [PricingAvailableActions.createManual],
      totalCount: totalItems,
    );
  }
}

void main() {
  setUpAll(loadInterFont);

  tearDown(() async {
    await tearDownPricingE2E();
  });

  void setPhoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('t0_title_and_create', (tester) async {
    setPhoneSize(tester);
    await setUpPricingE2E(
      searchAvailableActions: const [PricingAvailableActions.createManual],
    );

    await tester.pumpWidget(buildPricingRouter());
    await tester.pumpAndSettle();

    expect(find.text('2 giá riêng'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.add),
      findsOneWidget,
    );
  });

  testWidgets('t0_search_debounced_once', (tester) async {
    setPhoneSize(tester);
    final repo = await setUpPricingE2E();

    await tester.pumpWidget(buildPricingRouter());
    await tester.pumpAndSettle();
    final initialCalls = repo.searchCalls;

    await tester.enterText(find.byType(TextField), 'an');
    await tester.pump(const Duration(milliseconds: 349));
    expect(repo.searchCalls, initialCalls);

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    expect(repo.searchCalls, initialCalls + 1);
    final lastSearch = repo.calls.lastWhere((c) => c.method == 'search');
    expect(lastSearch.args['q'], 'an');
  });

  testWidgets('t0_quick_below_floor_params', (tester) async {
    setPhoneSize(tester);
    final repo = await setUpPricingE2E();

    await tester.pumpWidget(buildPricingRouter());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dưới giá sàn').first);
    await tester.pumpAndSettle();

    final lastSearch = repo.calls.lastWhere((c) => c.method == 'search');
    expect(
      lastSearch.args['quickFilter'],
      CustomerPriceRuleQuickFilter.belowFloor,
    );
    expect(lastSearch.args['cursor'], isNull);
  });

  testWidgets('t0_scroll_loads_next_page', (tester) async {
    setPhoneSize(tester);
    final getIt = GetIt.instance;
    await getIt.reset();
    final repo = _PagedPricingRepository(totalItems: 25);
    getIt.registerSingleton<CustomerPriceRuleRepository>(repo);

    await tester.pumpWidget(buildPricingRouter());
    await tester.pumpAndSettle();
    expect(repo.searchCalls, 1);

    await tester.drag(find.byType(ListView), const Offset(0, -4000));
    await tester.pumpAndSettle();

    final withCursor = repo.calls
        .where((c) => c.method == 'search' && c.args['cursor'] != null)
        .toList();
    expect(withCursor, hasLength(1));
    expect(withCursor.first.args['cursor'], '20');
  });

  testWidgets('t0_tap_row_opens_detail_and_refreshes', (tester) async {
    setPhoneSize(tester);
    final repo = await setUpPricingE2E();

    await tester.pumpWidget(buildPricingRouter());
    await tester.pumpAndSettle();
    final n0 = repo.searchCalls;

    await tester.tap(find.text('Khách hàng mẫu'));
    await tester.pumpAndSettle();

    expect(findByWgtKey('wgt_e02_u03_fr01_01'), findsOneWidget);
    expect(repo.searchCalls, n0);
    expect(
      find.byKey(const Key('wgt_e02_u01_fr01_01'), skipOffstage: false),
      findsOneWidget,
    );

    Navigator.of(tester.element(findByWgtKey('wgt_e02_u03_fr01_01'))).pop();
    await tester.pumpAndSettle();

    expect(findByWgtKey('wgt_e02_u01_fr01_01'), findsOneWidget);
    expect(repo.searchCalls, n0 + 1);
  });

  testWidgets('t0_empty_copy', (tester) async {
    setPhoneSize(tester);
    await setUpPricingE2E(searchScenario: FakePricingScenario.searchRulesEmpty);

    await tester.pumpWidget(buildPricingRouter());
    await tester.pumpAndSettle();

    expect(find.text('Chưa có giá riêng nào'), findsOneWidget);
    expect(find.text('Tạo giá riêng để bắt đầu.'), findsOneWidget);
  });

  testWidgets('t0_deep_link_detail_opens', (tester) async {
    setPhoneSize(tester);
    await setUpPricingE2E();

    await tester.pumpWidget(buildPricingRouter(initialLocation: '/pricing/rule-1'));
    await tester.pumpAndSettle();

    expect(findByWgtKey('wgt_e02_u03_fr01_01'), findsOneWidget);
  });

  testWidgets('t0_filter_sheet_applies', (tester) async {
    setPhoneSize(tester);
    final repo = await setUpPricingE2E();

    await tester.pumpWidget(buildPricingRouter());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_price_rule_filter')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đã tắt'));
    await tester.pump(const Duration(milliseconds: 260));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_price_rule_filter_apply')));
    await tester.pumpAndSettle();

    final lastSearch = repo.calls.lastWhere((c) => c.method == 'search');
    expect(
      lastSearch.args['statuses'],
      [CustomerPriceRuleDerivedStatus.disabled],
    );
  });

  testWidgets('t0_sort_sheet_applies', (tester) async {
    setPhoneSize(tester);
    final repo = await setUpPricingE2E();

    await tester.pumpWidget(buildPricingRouter());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_price_rule_sort')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('price_rule_sort_priceDesc')));
    await tester.pumpAndSettle();

    final lastSearch = repo.calls.lastWhere((c) => c.method == 'search');
    expect(lastSearch.args['sort'], PriceRuleSortOption.priceDesc);
  });
}
