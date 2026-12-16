import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:c45_design_system/design_system.dart';

import '../support/fake_customer_price_rule_repository.dart';
import '../support/fake_pricing_backend.dart';

void main() {
  final testActivity = CustomerPriceRuleActivityDto(
    id: 'act-001',
    activityType: CustomerPriceRuleActivityType.updated,
    actor: const CustomerPriceRuleActivityActorDto(
      actorId: 'user-01',
      displayName: 'Nguyễn Văn A',
      isSystemActor: false,
    ),
    sourceType: CustomerPriceRuleSourceType.manual,
    sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
    oldValue: const {
      'rule_price_minor': 95000,
      'effective_from': '2024-03-01T00:00:00Z',
      'effective_to': null,
      'floor_price_diff_minor': 5000,
    },
    newValue: const {
      'rule_price_minor': 100200,
      'effective_from': '2024-03-01T00:00:00Z',
      'effective_to': '2026-12-31T00:00:00Z',
      'floor_price_diff_minor': 10200,
    },
    reason: 'Điều chỉnh theo chính sách bán hàng tháng 7.',
    sensitiveValuesHidden: false,
    createdAt: DateTime.parse('2026-07-06T09:41:00Z'),
  );

  final testOrderActivity = CustomerPriceRuleActivityDto(
    id: 'act-002',
    activityType: CustomerPriceRuleActivityType.memoryCreated,
    actor: const CustomerPriceRuleActivityActorDto(
      actorId: 'system',
      displayName: 'Hệ thống',
      isSystemActor: true,
    ),
    sourceType: CustomerPriceRuleSourceType.salesOrder,
    sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(
      orderId: 'HD-2026-002381',
    ),
    oldValue: null,
    newValue: const {'rule_price_minor': 190000},
    reason: null,
    sensitiveValuesHidden: false,
    createdAt: DateTime.parse('2026-07-05T16:20:00Z'),
  );

  testWidgets(
    'SG-06 D-02: PriceRuleHistoryView renders timeline & quick filter',
    (tester) async {
      // T4-F6 Q8, Q9: chuyển sang PriceRuleHistoryNarrow.
      final ctrl = TextEditingController();
      addTearDown(ctrl.dispose);
      final rule = CustomerPriceRuleDetailDto(
        id: 'r1',
        customer: const CustomerRefDto(
          customerId: 'c1',
          displayName: 'Mai Phương Retail',
          status: 'active',
        ),
        productUnit: const ProductUnitRefDto(
          productId: 'p1',
          productName: 'ANK-500mg',
          productUnitId: 'u1',
          unitName: 'Hộp',
          sellableStatus: 'active',
        ),
        price: const MoneyDto(amountMinor: 100200, currencyCode: 'VND'),
        effectivePeriod: EffectivePeriodDto(effectiveFrom: DateTime.utc(2026, 7, 1)),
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
        createdAt: DateTime.utc(2026, 7, 1),
        updatedBy: 'u1',
        updatedAt: DateTime.utc(2026, 7, 1),
        version: 1,
        availableActions: const [],
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: PriceRuleHistoryNarrow(
            state: PriceRuleHistoryState(
              status: PriceRuleHistoryStatus.loaded,
              rule: rule,
              items: [testActivity, testOrderActivity],
            ),
            visible: [testActivity, testOrderActivity],
            quickCounts: const {
              PriceRuleHistoryQuick.all: 2,
              PriceRuleHistoryQuick.priceEdit: 1,
              PriceRuleHistoryQuick.toggle: 0,
            },
            queryController: ctrl,
            onBack: () {},
            onRetry: () {},
            onQuick: (_) {},
            onApplyAdvanced: (_, _) {},
            onClearAdvanced: () {},
            onToggleOrder: () {},
            onResetAll: () {},
            onClearQuery: () {},
            onOpenActivity: (_) {},
          ),
        ),
      );

      expect(find.text('Mai Phương Retail'), findsOneWidget);
      expect(find.text('ANK-500mg · Hộp'), findsOneWidget);
      expect(find.text('Sửa giá riêng'), findsOneWidget);
      expect(find.text('Nguyễn Văn A'), findsOneWidget);
    },
  );

  testWidgets(
    'SG-06 D-03: PriceRuleHistoryFilterSheet selects and resets options',
    (tester) async {
      // T4-F6 Q22: dùng PriceRuleHistoryType / PriceRuleHistoryTime, bỏ actorOptions.
      ({PriceRuleHistoryType type, PriceRuleHistoryTime time})? appliedFilter;

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: PriceRuleHistoryFilterSheet(
              initialType: PriceRuleHistoryType.all,
              initialTime: PriceRuleHistoryTime.all,
              onApply: (f) => appliedFilter = f,
            ),
          ),
        ),
      );

      expect(find.text('Bộ lọc lịch sử'), findsOneWidget);
      expect(find.text('Loại hoạt động'), findsOneWidget);
      expect(find.text('Sửa giá'), findsOneWidget);

      await tester.tap(find.text('Sửa giá'));
      await tester.pump();

      await tester.tap(find.text('Áp dụng'));
      await tester.pump();

      expect(appliedFilter, isNotNull);
      expect(appliedFilter!.type, PriceRuleHistoryType.updated);
    },
  );

  testWidgets(
    'SG-06 D-05 & D-07: PriceRuleActivityDetailSheet shows diff table and masked data',
    (tester) async {
      // T4-F6 Q11: banner theo sensitiveValuesHidden, bỏ hàng Chênh lệch giá sàn.
      final maskedActivity = CustomerPriceRuleActivityDto(
        id: testActivity.id,
        activityType: testActivity.activityType,
        actor: testActivity.actor,
        sourceType: testActivity.sourceType,
        sourceTrace: testActivity.sourceTrace,
        oldValue: testActivity.oldValue,
        newValue: testActivity.newValue,
        reason: testActivity.reason,
        sensitiveValuesHidden: true,
        createdAt: testActivity.createdAt,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: PriceRuleActivityDetailSheet(activity: maskedActivity),
          ),
        ),
      );

      expect(
        find.text('Bạn không có quyền xem một số dữ liệu nhạy cảm.'),
        findsOneWidget,
      );
      expect(find.text('So sánh trước / sau'), findsOneWidget);
      expect(find.text('95.000đ'), findsOneWidget);
      expect(find.text('100.200đ'), findsOneWidget);
      expect(find.text('Chênh lệch giá sàn'), findsNothing);
      expect(
        find.text('Điều chỉnh theo chính sách bán hàng tháng 7.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('SG-06 D-08: System states render no permission state', (
    tester,
  ) async {
    // T4-F6 Q8, Q13: chuyển sang PriceRuleHistoryNarrow.
    final ctrl = TextEditingController();
    addTearDown(ctrl.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: PriceRuleHistoryNarrow(
          state: const PriceRuleHistoryState(
            status: PriceRuleHistoryStatus.noPermission,
          ),
          visible: const [],
          quickCounts: const {},
          queryController: ctrl,
          onBack: () {},
          onRetry: () {},
          onQuick: (_) {},
          onApplyAdvanced: (_, _) {},
          onClearAdvanced: () {},
          onToggleOrder: () {},
          onResetAll: () {},
          onClearQuery: () {},
          onOpenActivity: (_) {},
        ),
      ),
    );

    expect(
      find.text('Bạn không có quyền xem lịch sử giá riêng'),
      findsOneWidget,
    );
    expect(
      find.text('Vui lòng liên hệ quản trị viên để được cấp quyền.'),
      findsOneWidget,
    );
    expect(find.text('Quay lại'), findsOneWidget);
  });

  test('history_error_message_by_code', () async {
    // T4-F6 Q2: đổi sang state.status
    final noPermissionCubit = PriceRuleHistoryCubit(
      ruleId: 'fake-rule-1',
      repository: FakeCustomerPriceRuleRepository(
        historyScenario: FakePricingScenario.historyDenied,
      ),
    );
    await noPermissionCubit.load();
    expect(noPermissionCubit.state.status, PriceRuleHistoryStatus.noPermission);
    await noPermissionCubit.close();

    final notFoundCubit = PriceRuleHistoryCubit(
      ruleId: 'fake-rule-1',
      repository: FakeCustomerPriceRuleRepository(
        historyScenario: FakePricingScenario.historyNotFound,
      ),
    );
    await notFoundCubit.load();
    expect(notFoundCubit.state.status, PriceRuleHistoryStatus.error);
    expect(notFoundCubit.state.message, 'Không tìm thấy giá riêng này.');
    await notFoundCubit.close();

    final systemErrorCubit = PriceRuleHistoryCubit(
      ruleId: 'fake-rule-1',
      repository: FakeCustomerPriceRuleRepository(
        historyScenario: FakePricingScenario.historySystemError,
      ),
    );
    await systemErrorCubit.load();
    expect(systemErrorCubit.state.status, PriceRuleHistoryStatus.error);
    expect(systemErrorCubit.state.message, 'Đã xảy ra lỗi. Vui lòng thử lại.');
    await systemErrorCubit.close();
  });

  // T4-F6 Q2: đã xoá history_loaded_keeps_sensitive_permission (bỏ hasSensitivePermission).

  test('history_no_permission_stops_paging', () async {
    // T4-F6 Q1, Q2: load() dừng ngay sau lỗi NO_PERMISSION ở trang 1.
    final repo = FakeCustomerPriceRuleRepository(
      historyScenario: FakePricingScenario.historyDenied,
    );
    final cubit = PriceRuleHistoryCubit(
      ruleId: 'fake-rule-1',
      repository: repo,
    );
    await cubit.load();
    expect(cubit.state.status, PriceRuleHistoryStatus.noPermission);
    expect(repo.calls.where((c) => c.method == 'getHistory').length, 1);
    await cubit.close();
  });

  group('B2 — history filter and search behavioral preservation', () {
    final now = DateTime.now();
    final items = [
      CustomerPriceRuleActivityDto(
        id: 'act-1',
        activityType: CustomerPriceRuleActivityType.created,
        actor: const CustomerPriceRuleActivityActorDto(
          actorId: 'user-lan',
          displayName: 'Lan',
          isSystemActor: false,
        ),
        sourceType: CustomerPriceRuleSourceType.manual,
        sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
        oldValue: null,
        newValue: const {},
        reason: null,
        sensitiveValuesHidden: false,
        createdAt: now,
      ),
      CustomerPriceRuleActivityDto(
        id: 'act-2',
        activityType: CustomerPriceRuleActivityType.updated,
        actor: const CustomerPriceRuleActivityActorDto(
          actorId: 'user-minh',
          displayName: 'Minh',
          isSystemActor: false,
        ),
        sourceType: CustomerPriceRuleSourceType.manual,
        sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
        oldValue: null,
        newValue: const {},
        reason: null,
        sensitiveValuesHidden: false,
        createdAt: now,
      ),
      CustomerPriceRuleActivityDto(
        id: 'act-3',
        activityType: CustomerPriceRuleActivityType.disabled,
        actor: const CustomerPriceRuleActivityActorDto(
          actorId: 'user-lan',
          displayName: 'Lan',
          isSystemActor: false,
        ),
        sourceType: CustomerPriceRuleSourceType.manual,
        sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
        oldValue: null,
        newValue: const {},
        reason: null,
        sensitiveValuesHidden: false,
        createdAt: now.subtract(const Duration(days: 20)),
      ),
      CustomerPriceRuleActivityDto(
        id: 'act-4',
        activityType: CustomerPriceRuleActivityType.reenabled,
        actor: const CustomerPriceRuleActivityActorDto(
          actorId: 'user-minh',
          displayName: 'Minh',
          isSystemActor: false,
        ),
        sourceType: CustomerPriceRuleSourceType.manual,
        sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
        oldValue: null,
        newValue: const {},
        reason: null,
        sensitiveValuesHidden: false,
        createdAt: now,
      ),
    ];

    // T4-F6 Q4, Q8: dùng PriceRuleHistoryNarrow + priceRuleHistoryApply.
    Future<void> pumpHistoryView(WidgetTester tester) async {
      var filter = const PriceRuleHistoryFilter();
      final ctrl = TextEditingController();
      addTearDown(ctrl.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: StatefulBuilder(
            builder: (context, setState) {
              ctrl.removeListener(() {});
              final visible = priceRuleHistoryApply(items, filter, now: now);
              final counts =
                  priceRuleHistoryQuickCounts(items, filter, now: now);
              return PriceRuleHistoryNarrow(
                state: PriceRuleHistoryState(
                  status: PriceRuleHistoryStatus.loaded,
                  items: items,
                  filter: filter,
                ),
                visible: visible,
                quickCounts: counts,
                queryController: ctrl,
                onBack: () {},
                onRetry: () {},
                onQuick: (q) =>
                    setState(() => filter = filter.copyWith(quick: q)),
                onApplyAdvanced: (t, time) => setState(
                  () => filter = filter.copyWith(type: t, time: time),
                ),
                onClearAdvanced: () => setState(
                  () => filter = filter.copyWith(
                    type: PriceRuleHistoryType.all,
                    time: PriceRuleHistoryTime.all,
                  ),
                ),
                onToggleOrder: () => setState(
                  () =>
                      filter = filter.copyWith(newestFirst: !filter.newestFirst),
                ),
                onResetAll: () {
                  ctrl.clear();
                  setState(() => filter = const PriceRuleHistoryFilter());
                },
                onClearQuery: () {
                  ctrl.clear();
                  setState(() => filter = filter.copyWith(query: ''));
                },
                onOpenActivity: (_) {},
              );
            },
          ),
        ),
      );
      ctrl.addListener(() {
        // Trigger rebuild via element markNeedsBuild is handled in individual tests via setQuery or tester
      });
      await tester.pumpAndSettle();
    }

    Finder historyRows() => find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith(
            'price_rule_history_row_',
          ),
    );

    testWidgets('b2_filter_type_disabled', (tester) async {
      await pumpHistoryView(tester);
      expect(historyRows(), findsNWidgets(4));

      await tester.tap(find.byKey(const Key('btn_price_rule_history_filter')));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(PriceRuleHistoryFilterSheet),
          matching: find.text('Tắt'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Áp dụng'),
        50,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Áp dụng'));
      await tester.pumpAndSettle();

      expect(historyRows(), findsNWidgets(1));
    });

    // T4-F6 Q3, Q22: đã xoá b2_filter_actor (bỏ lọc theo người thực hiện).

    testWidgets('b2_filter_7_days', (tester) async {
      await pumpHistoryView(tester);
      await tester.tap(find.byKey(const Key('btn_price_rule_history_filter')));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('7 ngày gần đây'),
        50,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('7 ngày gần đây'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Áp dụng'),
        50,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Áp dụng'));
      await tester.pumpAndSettle();

      expect(historyRows(), findsNWidgets(3));
    });

    testWidgets('b2_search_actor', (tester) async {
      // T4-F6 Q4: kiểm qua hàm thuần priceRuleHistoryApply (search UI kiểm ở Narrow/Page test).
      final filtered = priceRuleHistoryApply(
        items,
        const PriceRuleHistoryFilter(query: 'minh'),
        now: now,
      );
      expect(filtered.length, 2);
    });

    testWidgets('b2_quick_price_edit', (tester) async {
      await pumpHistoryView(tester);
      await tester.tap(
        find.byKey(const Key('price_rule_history_quick_priceEdit')),
      );
      await tester.pumpAndSettle();

      expect(historyRows(), findsNWidgets(2));
    });
  });

  group('H7 — history without source / orders', () {
    testWidgets('h7_history_filter_sheet_options', (tester) async {
      // T4-F6 Q22: 2 nhóm, không có Người thực hiện.
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: PriceRuleHistoryFilterSheet(
              initialType: PriceRuleHistoryType.all,
              initialTime: PriceRuleHistoryTime.all,
              onApply: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nhập Excel'), findsNothing);
      expect(find.text('Từ đơn hàng'), findsNothing);
      expect(find.text('Migration'), findsNothing);
      expect(find.text('Tùy chọn'), findsNothing);
      expect(find.text('Nguồn'), findsNothing);
      expect(find.text('Nguyễn Văn A'), findsNothing);
      expect(find.text('Quản trị viên'), findsNothing);
      expect(find.text('Người thực hiện'), findsNothing);

      expect(find.text('Tạo giá riêng'), findsOneWidget);
      expect(find.text('Sửa giá'), findsOneWidget);
      expect(find.text('Tắt'), findsOneWidget);
      expect(find.text('Bật lại'), findsOneWidget);
      expect(find.text('7 ngày gần đây'), findsOneWidget);
    });

    testWidgets('h7_history_quick_chips', (tester) async {
      // T4-F6 Q12: nút chuyển 3 ô.
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: PriceRuleHistoryQuickSegment(
              selected: PriceRuleHistoryQuick.all,
              onChanged: (_) {},
              wide: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tất cả'), findsOneWidget);
      expect(find.text('Sửa giá'), findsOneWidget);
      expect(find.text('Bật / tắt'), findsOneWidget);
      expect(find.text('Từ đơn hàng'), findsNothing);
      expect(find.text('Nhập Excel'), findsNothing);
    });

    testWidgets('h7_no_source_order_block', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: PriceRuleActivityDetailSheet(
              activity: testOrderActivity,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chứng từ nguồn'), findsNothing);
      expect(find.textContaining('Đơn hàng'), findsNothing);
      expect(find.text('Xem chứng từ'), findsNothing);
    });

    // T4-F6 Q3, Q22: đã xoá t93_history_actor_options_from_data (bỏ nhóm Người thực hiện).
  });
}
