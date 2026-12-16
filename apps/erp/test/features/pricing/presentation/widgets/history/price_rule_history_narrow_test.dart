import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_history_filter.dart';
import 'package:erp/features/pricing/logic/price_rule_history_state.dart';
import 'package:erp/features/pricing/logic/price_rule_history_view.dart';
import 'package:erp/features/pricing/presentation/widgets/history/price_rule_history_narrow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/pricing_detail_dto_builder.dart';

CustomerPriceRuleDetailDto _buildRule({
  String customer = 'Công ty TNHH Thú y An Phát',
  String product = 'Amoxicillin 500mg',
  String unit = 'Hộp',
}) {
  final at = DateTime.utc(2026, 7, 16);
  return CustomerPriceRuleDetailDto(
    id: 'r1',
    customer: CustomerRefDto(
      customerId: 'c1',
      displayName: customer,
      status: 'active',
    ),
    productUnit: ProductUnitRefDto(
      productId: 'p1',
      productName: product,
      productUnitId: 'u1',
      unitName: unit,
      sellableStatus: 'active',
    ),
    price: const MoneyDto(amountMinor: 105000, currencyCode: 'VND'),
    effectivePeriod: EffectivePeriodDto(effectiveFrom: at),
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
    referenceHealth: const CustomerPriceRuleReferenceHealthDto(
      customerState: CustomerPriceRuleReferenceState.valid,
      productUnitState: CustomerPriceRuleReferenceState.valid,
      priceBandState: CustomerPriceRulePriceBandState.current,
      issueCodes: [],
      usedStoredPriceBandSnapshot: false,
    ),
    sourceTrace: const CustomerPriceRuleSourceTraceDto(hidden: false),
    createdBy: 'u1',
    createdAt: at,
    updatedBy: 'u1',
    updatedAt: at,
    version: 1,
    availableActions: const [],
  );
}

void main() {
  final now = DateTime.utc(2026, 11, 22, 2, 41);
  final a5 = activityUpdated(
    id: 'a5',
    actor: 'Nguyễn Thị Lan',
    createdAt: DateTime.utc(2026, 10, 5, 3, 21),
    oldPrice: 110000,
    newPrice: 105000,
    reason: 'Theo hợp đồng đại lý Q4',
  );
  final a4 = activityReenabled(
    id: 'a4',
    actor: 'Trần Minh Đức',
    createdAt: DateTime.utc(2026, 9, 18, 1, 5),
  );
  final a3 = activityDisabled(
    id: 'a3',
    actor: 'Trần Minh Đức',
    createdAt: DateTime.utc(2026, 9, 2, 9, 40),
    reason: 'Khách tạm ngưng nhập hàng',
  );
  final a2 = activityUpdated(
    id: 'a2',
    actor: 'Nguyễn Thị Lan',
    createdAt: DateTime.utc(2026, 7, 15, 7, 12),
    oldPrice: 115000,
    newPrice: 110000,
    oldTo: '2026-12-31',
    newTo: null,
    reason: '',
  );
  final a1 = activityCreated(
    id: 'a1',
    actor: 'Nguyễn Thị Lan',
    createdAt: DateTime.utc(2026, 7, 1, 1, 0),
    newPrice: 115000,
  );
  final items = [a5, a4, a3, a2, a1];

  Future<void> pumpNarrow(
    WidgetTester tester, {
    required PriceRuleHistoryState state,
    Size size = const Size(390, 844),
    double textScale = 1.0,
    TextEditingController? controller,
    VoidCallback? onBack,
    VoidCallback? onRetry,
    ValueChanged<PriceRuleHistoryQuick>? onQuick,
    void Function(PriceRuleHistoryType, PriceRuleHistoryTime)? onApplyAdvanced,
    VoidCallback? onClearAdvanced,
    VoidCallback? onToggleOrder,
    VoidCallback? onResetAll,
    VoidCallback? onClearQuery,
    ValueChanged<CustomerPriceRuleActivityDto>? onOpenActivity,
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final ctrl = controller ?? TextEditingController(text: state.filter.query);
    if (controller == null) addTearDown(ctrl.dispose);

    final visible = priceRuleHistoryApply(state.items, state.filter, now: now);
    final counts =
        priceRuleHistoryQuickCounts(state.items, state.filter, now: now);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: PriceRuleHistoryNarrow(
          state: state,
          visible: visible,
          quickCounts: counts,
          queryController: ctrl,
          onBack: onBack ?? () {},
          onRetry: onRetry ?? () {},
          onQuick: onQuick ?? (_) {},
          onApplyAdvanced: onApplyAdvanced ?? (_, _) {},
          onClearAdvanced: onClearAdvanced ?? () {},
          onToggleOrder: onToggleOrder ?? () {},
          onResetAll: onResetAll ?? () {},
          onClearQuery: onClearQuery ?? () {},
          onOpenActivity: onOpenActivity ?? (_) {},
        ),
      ),
    );
    if (state.status == PriceRuleHistoryStatus.loading) {
      await tester.pump();
    } else {
      await tester.pumpAndSettle();
    }
  }

  group('PriceRuleHistoryNarrow', () {
    testWidgets('loaded layout', (tester) async {
      await pumpNarrow(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: items,
        ),
      );

      expect(find.text('Lịch sử'), findsOneWidget);
      expect(
        find.byKey(const Key('btn_price_rule_history_search')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('btn_price_rule_history_filter')),
        findsOneWidget,
      );
      expect(find.text('Công ty TNHH Thú y An Phát'), findsOneWidget);
      expect(find.text('Amoxicillin 500mg · Hộp'), findsOneWidget);
      expect(find.text('Tất cả 5'), findsOneWidget);
      expect(find.text('Đổi giá 3'), findsOneWidget);
      expect(find.text('Bật / tắt 2'), findsOneWidget);
      expect(find.text('5 hoạt động'), findsOneWidget);
      expect(find.text('Mới nhất trước'), findsOneWidget);
      expect(find.text('Tháng 10/2026'), findsOneWidget);
      expect(find.text('Tháng 9/2026'), findsOneWidget);
      expect(find.text('Tháng 7/2026'), findsOneWidget);
      expect(find.text('05/10 · 10:21'), findsOneWidget);
      expect(find.text('110.000đ → 105.000đ'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Đã hiện toàn bộ lịch sử'),
        200,
      );
      expect(find.text('Đã hiện toàn bộ lịch sử'), findsOneWidget);
    });

    testWidgets('real shape rows', (tester) async {
      await pumpNarrow(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: items,
        ),
      );

      final a4Row = find.byKey(const Key('price_rule_history_row_a4'));
      expect(
        find.descendant(of: a4Row, matching: find.text('Bật lại giá riêng')),
        findsOneWidget,
      );
      // a4 has 2 texts: title + time + actor (no summary)
      expect(
        find.descendant(of: a4Row, matching: find.byType(Text)),
        findsNWidgets(3),
      );

      final a3Row = find.byKey(const Key('price_rule_history_row_a3'));
      expect(
        find.descendant(
          of: a3Row,
          matching: find.text('Khách tạm ngưng nhập hàng'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('quick and filter bar', (tester) async {
      PriceRuleHistoryQuick? quickTapped;
      var clearAdvCalls = 0;

      await pumpNarrow(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: items,
          filter: const PriceRuleHistoryFilter(
            quick: PriceRuleHistoryQuick.toggle,
          ),
        ),
        onQuick: (q) => quickTapped = q,
      );

      await tester.tap(
        find.byKey(const Key('price_rule_history_quick_priceEdit')),
      );
      expect(quickTapped, PriceRuleHistoryQuick.priceEdit);
      // Quick filter alone does NOT show filter dot
      expect(
        find.byKey(const Key('price_rule_history_filter_dot')),
        findsNothing,
      );

      await pumpNarrow(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: items,
          filter: const PriceRuleHistoryFilter(
            type: PriceRuleHistoryType.updated,
            time: PriceRuleHistoryTime.days90,
          ),
        ),
        onClearAdvanced: () => clearAdvCalls++,
      );

      expect(
        find.byKey(const Key('price_rule_history_filter_dot')),
        findsOneWidget,
      );
      expect(
        find.text('Đang lọc: Sửa giá · 90 ngày gần đây'),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const Key('btn_price_rule_history_clear_filters')),
      );
      expect(clearAdvCalls, 1);
    });

    testWidgets('search mode', (tester) async {
      var backCalls = 0;
      var clearQueryCalls = 0;
      final ctrl = TextEditingController();
      addTearDown(ctrl.dispose);

      await pumpNarrow(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: items,
        ),
        controller: ctrl,
        onBack: () => backCalls++,
        onClearQuery: () {
          clearQueryCalls++;
          ctrl.clear();
        },
      );

      await tester.tap(find.byKey(const Key('btn_price_rule_history_search')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('input_price_rule_history_search')),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('input_price_rule_history_search')),
        'đức',
      );
      expect(ctrl.text, 'đức');

      await tester.tap(
        find.byKey(const Key('btn_price_rule_history_search_clear')),
      );
      await tester.pumpAndSettle();
      expect(clearQueryCalls, 1);
      expect(
        find.byKey(const Key('input_price_rule_history_search')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('btn_price_rule_history_back')));
      await tester.pumpAndSettle();
      expect(clearQueryCalls, 2);
      expect(backCalls, 0);
      expect(find.text('Lịch sử'), findsOneWidget);
    });

    testWidgets('no result', (tester) async {
      var clearQueryCalls = 0;
      var resetAllCalls = 0;

      await pumpNarrow(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: items,
          filter: const PriceRuleHistoryFilter(query: 'giá sàn'),
        ),
        onClearQuery: () => clearQueryCalls++,
      );
      expect(find.text('Không tìm thấy hoạt động phù hợp'), findsOneWidget);
      expect(
        find.text(
          'Không có hoạt động nào khớp “giá sàn”. Tìm theo tên việc hoặc người thực hiện.',
        ),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const Key('btn_price_rule_history_clear_query')),
      );
      expect(clearQueryCalls, 1);

      await pumpNarrow(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: [a5],
          filter: const PriceRuleHistoryFilter(
            quick: PriceRuleHistoryQuick.toggle,
          ),
        ),
        onResetAll: () => resetAllCalls++,
      );
      expect(find.text('Thử bỏ bớt điều kiện lọc.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('btn_price_rule_history_reset')));
      expect(resetAllCalls, 1);
    });

    testWidgets('states', (tester) async {
      var backCalls = 0;
      var retryCalls = 0;

      await pumpNarrow(
        tester,
        state: const PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loading,
        ),
      );
      expect(
        find.byKey(const Key('price_rule_history_skeleton')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('btn_price_rule_history_search')),
        findsNothing,
      );

      await pumpNarrow(
        tester,
        state: const PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.noPermission,
        ),
        onBack: () => backCalls++,
      );
      expect(
        find.text('Bạn không có quyền xem lịch sử giá riêng'),
        findsOneWidget,
      );
      await tester.tap(find.text('Quay lại'));
      expect(backCalls, 1);

      await pumpNarrow(
        tester,
        state: const PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.error,
          message: 'Lỗi mạng',
        ),
        onRetry: () => retryCalls++,
      );
      expect(find.text('Không tải được lịch sử'), findsOneWidget);
      expect(find.text('Lỗi mạng'), findsOneWidget);
      await tester.tap(find.byKey(const Key('btn_price_rule_history_retry')));
      expect(retryCalls, 1);

      await pumpNarrow(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: const [],
        ),
      );
      expect(find.text('Chưa có lịch sử thay đổi'), findsOneWidget);
      expect(find.text('Quay lại chi tiết'), findsOneWidget);
      expect(
        find.byKey(const Key('price_rule_history_quick_all')),
        findsNothing,
      );
    });

    testWidgets('order toggle', (tester) async {
      var orderCalls = 0;
      await pumpNarrow(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: items,
          filter: const PriceRuleHistoryFilter(newestFirst: false),
        ),
        onToggleOrder: () => orderCalls++,
      );
      expect(find.text('Cũ nhất trước'), findsOneWidget);
      await tester.tap(find.byKey(const Key('btn_price_rule_history_order')));
      expect(orderCalls, 1);
    });

    testWidgets('row opens activity', (tester) async {
      CustomerPriceRuleActivityDto? opened;
      await pumpNarrow(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: items,
        ),
        onOpenActivity: (a) => opened = a,
      );
      await tester.tap(find.byKey(const Key('price_rule_history_row_a5')));
      expect(opened?.id, 'a5');
    });

    testWidgets('truncated note', (tester) async {
      await pumpNarrow(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: items,
          truncated: true,
        ),
      );
      await tester.scrollUntilVisible(
        find.text('Chỉ hiện 1.000 hoạt động gần nhất.'),
        200,
      );
      expect(
        find.text('Chỉ hiện 1.000 hoạt động gần nhất.'),
        findsOneWidget,
      );
    });

    testWidgets('long history counts', (tester) async {
      final many = List.generate(
        230,
        (i) => activityUpdated(
          id: 'm-$i',
          createdAt: now.subtract(Duration(hours: i)),
        ),
      );
      await pumpNarrow(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: many,
        ),
      );
      expect(find.text('230 hoạt động'), findsOneWidget);
      expect(find.text('Tất cả 230'), findsOneWidget);
    });

    testWidgets('long name wraps', (tester) async {
      await pumpNarrow(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(
            product: 'Dầu tắm trị ve rận cho chó mèo 250ml',
            unit: 'Chai',
          ),
          items: items,
        ),
      );
      expect(
        find.text('Dầu tắm trị ve rận cho chó mèo 250ml · Chai'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('narrow fits small screen', (tester) async {
      await pumpNarrow(
        tester,
        size: const Size(320, 568),
        textScale: 1.3,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: items,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
