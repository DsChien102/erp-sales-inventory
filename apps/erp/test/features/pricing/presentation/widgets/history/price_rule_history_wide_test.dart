import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_history_filter.dart';
import 'package:erp/features/pricing/logic/price_rule_history_state.dart';
import 'package:erp/features/pricing/logic/price_rule_history_view.dart';
import 'package:erp/features/pricing/presentation/routing/pricing_subroute_page.dart';
import 'package:erp/features/pricing/presentation/widgets/history/price_rule_history_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/pricing_detail_dto_builder.dart';

CustomerPriceRuleDetailDto _buildRule() {
  final at = DateTime.utc(2026, 7, 16);
  return CustomerPriceRuleDetailDto(
    id: 'r1',
    customer: const CustomerRefDto(
      customerId: 'c1',
      displayName: 'Công ty TNHH Thú y An Phát',
      status: 'active',
    ),
    productUnit: const ProductUnitRefDto(
      productId: 'p1',
      productName: 'Amoxicillin 500mg',
      productUnitId: 'u1',
      unitName: 'Hộp',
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

  Future<void> pumpWide(
    WidgetTester tester, {
    required PriceRuleHistoryState state,
    Size size = const Size(1280, 800),
    double maxWidth = 1080,
    double maxHeight = 736,
    double textScale = 1.0,
    TextEditingController? controller,
    VoidCallback? onBack,
    VoidCallback? onClose,
    VoidCallback? onRetry,
    ValueChanged<PriceRuleHistoryQuick>? onQuick,
    void Function(PriceRuleHistoryType, PriceRuleHistoryTime)? onApplyAdvanced,
    VoidCallback? onClearType,
    VoidCallback? onClearTime,
    VoidCallback? onClearAdvanced,
    VoidCallback? onToggleOrder,
    VoidCallback? onResetAll,
    VoidCallback? onClearQuery,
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
        home: Scaffold(
          body: Center(
            child: PricingSubrouteScope(
              isDialog: true,
              maxWidth: maxWidth,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: maxWidth,
                  maxHeight: maxHeight,
                ),
                child: PriceRuleHistoryWide(
                  state: state,
                  visible: visible,
                  quickCounts: counts,
                  queryController: ctrl,
                  onBack: onBack ?? () {},
                  onClose: onClose ?? () {},
                  onRetry: onRetry ?? () {},
                  onQuick: onQuick ?? (_) {},
                  onApplyAdvanced: onApplyAdvanced ?? (_, _) {},
                  onClearType: onClearType ?? () {},
                  onClearTime: onClearTime ?? () {},
                  onClearAdvanced: onClearAdvanced ?? () {},
                  onToggleOrder: onToggleOrder ?? () {},
                  onResetAll: onResetAll ?? () {},
                  onClearQuery: onClearQuery ?? () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (state.status == PriceRuleHistoryStatus.loading) {
      await tester.pump();
    } else {
      await tester.pumpAndSettle();
    }
  }

  group('PriceRuleHistoryWide', () {
    testWidgets('loaded layout', (tester) async {
      await pumpWide(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: items,
        ),
      );

      expect(find.text('Lịch sử giá riêng'), findsOneWidget);
      expect(
        find.text('Công ty TNHH Thú y An Phát · Amoxicillin 500mg · Hộp'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('btn_price_rule_history_back')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('btn_price_rule_history_close')),
        findsOneWidget,
      );
      expect(
        find.text('Tìm theo hành động, người thực hiện...'),
        findsOneWidget,
      );
      expect(find.text('Tất cả'), findsOneWidget);
      expect(find.text('Sửa giá'), findsAtLeastNWidgets(1));
      expect(find.text('Bật / tắt'), findsOneWidget);
      expect(find.text('Bộ lọc'), findsOneWidget);
      expect(find.text('Mới nhất trước'), findsOneWidget);

      expect(find.text('Thời gian'), findsOneWidget);
      expect(find.text('Hoạt động'), findsOneWidget);
      expect(find.text('Người thực hiện'), findsOneWidget);
      expect(find.text('Giá riêng'), findsOneWidget);
      expect(find.text('Hiệu lực'), findsOneWidget);
      expect(find.text('Ghi chú / lý do'), findsOneWidget);

      final a5Row = find.byKey(const Key('price_rule_history_tr_a5'));
      expect(find.descendant(of: a5Row, matching: find.text('05/10/2026\n10:21')), findsOneWidget);
      expect(find.descendant(of: a5Row, matching: find.text('Sửa giá')), findsOneWidget);
      expect(find.descendant(of: a5Row, matching: find.text('Nguyễn Thị Lan')), findsOneWidget);
      expect(find.descendant(of: a5Row, matching: find.text('Tạo thủ công')), findsOneWidget);
      final oldPriceText = tester.widget<Text>(
        find.descendant(of: a5Row, matching: find.text('110.000đ')),
      );
      expect(oldPriceText.style?.decoration, TextDecoration.lineThrough);
      expect(find.descendant(of: a5Row, matching: find.text('105.000đ')), findsOneWidget);
      expect(
        find.descendant(
          of: a5Row,
          matching: find.text('01/07/2026 – Không giới hạn'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: a5Row,
          matching: find.text('Theo hợp đồng đại lý Q4'),
        ),
        findsOneWidget,
      );

      expect(find.text('5 kết quả'), findsOneWidget);
      final wideBox = tester.getSize(
        find.byKey(const Key('price_rule_history_wide')),
      );
      expect(wideBox.height, 736);
    });

    testWidgets('real shape rows', (tester) async {
      await pumpWide(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: items,
        ),
      );

      final a3Row = find.byKey(const Key('price_rule_history_tr_a3'));
      expect(find.descendant(of: a3Row, matching: find.text('—')), findsNWidgets(2));

      final a1Row = find.byKey(const Key('price_rule_history_tr_a1'));
      final noNote = tester.widget<Text>(
        find.descendant(of: a1Row, matching: find.text('Không có ghi chú')),
      );
      expect(noNote.style?.fontStyle, FontStyle.italic);

      final a2Row = find.byKey(const Key('price_rule_history_tr_a2'));
      expect(
        find.descendant(
          of: a2Row,
          matching: find.text('Trước: 01/07/2026 – 31/12/2026'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('tags row', (tester) async {
      var clearType = 0;
      var clearTime = 0;
      var clearAdv = 0;
      await pumpWide(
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
        onClearType: () => clearType++,
        onClearTime: () => clearTime++,
        onClearAdvanced: () => clearAdv++,
      );

      expect(
        find.byKey(const Key('price_rule_history_filter_dot')),
        findsOneWidget,
      );
      expect(find.widgetWithText(VChip, 'Sửa giá'), findsOneWidget);
      expect(find.widgetWithText(VChip, '90 ngày gần đây'), findsOneWidget);

      await tester.tap(find.byKey(const Key('btn_price_rule_history_clear_filters')));
      expect(clearAdv, 1);

      // Tap remove icon inside each VChip
      final chips = tester.widgetList<VChip>(find.byType(VChip)).toList();
      chips[0].onRemove?.call();
      chips[1].onRemove?.call();
      expect(clearType, 1);
      expect(clearTime, 1);
    });

    testWidgets('quick does not light filter', (tester) async {
      await pumpWide(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: items,
          filter: const PriceRuleHistoryFilter(
            quick: PriceRuleHistoryQuick.toggle,
          ),
        ),
      );
      expect(
        find.byKey(const Key('price_rule_history_filter_dot')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('btn_price_rule_history_clear_filters')),
        findsNothing,
      );
    });

    testWidgets('filter panel', (tester) async {
      PriceRuleHistoryType? appliedType;
      PriceRuleHistoryTime? appliedTime;

      await pumpWide(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: items,
          filter: const PriceRuleHistoryFilter(
            type: PriceRuleHistoryType.disabled,
          ),
        ),
        onApplyAdvanced: (t, time) {
          appliedType = t;
          appliedTime = time;
        },
      );

      await tester.tap(find.byKey(const Key('btn_price_rule_history_filter')));
      await tester.pumpAndSettle();

      final panel = find.byKey(const Key('price_rule_history_filter_panel'));
      expect(panel, findsOneWidget);
      expect(tester.getSize(panel).width, closeTo(640, 1));
      expect(find.text('Đang chọn 1 bộ lọc'), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('btn_price_rule_history_filter_reset')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Đang chọn 0 bộ lọc'), findsOneWidget);
      expect(panel, findsOneWidget);

      await tester.tap(
        find.byKey(const Key('price_rule_history_filter_type_updated')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Đang chọn 1 bộ lọc'), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('btn_price_rule_history_filter_apply')),
      );
      await tester.pumpAndSettle();
      expect(panel, findsNothing);
      expect(appliedType, PriceRuleHistoryType.updated);
      expect(appliedTime, PriceRuleHistoryTime.all);

      // Reopen -> draft matches applied (disabled)
      await tester.tap(find.byKey(const Key('btn_price_rule_history_filter')));
      await tester.pumpAndSettle();
      expect(find.text('Đang chọn 1 bộ lọc'), findsOneWidget);

      // Esc closes without applying
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(panel, findsNothing);
    });

    testWidgets('panel position', (tester) async {
      await pumpWide(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: items,
        ),
      );

      final btnRect = tester.getRect(
        find.byKey(const Key('btn_price_rule_history_filter')),
      );
      await tester.tap(find.byKey(const Key('btn_price_rule_history_filter')));
      await tester.pumpAndSettle();

      final panelRect = tester.getRect(
        find.byKey(const Key('price_rule_history_filter_panel')),
      );
      expect(panelRect.right, closeTo(btnRect.right + 119, 4));
      expect(panelRect.top, closeTo(btnRect.bottom + 8, 4));
    });

    testWidgets('states', (tester) async {
      var backCalls = 0;
      var retryCalls = 0;
      var resetCalls = 0;

      await pumpWide(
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
        find.text('Công ty TNHH Thú y An Phát · Amoxicillin 500mg · Hộp'),
        findsNothing,
      );
      expect(find.text('0 kết quả'), findsNothing);

      await pumpWide(
        tester,
        state: const PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.noPermission,
        ),
        onBack: () => backCalls++,
      );
      expect(
        find.byKey(const Key('btn_price_rule_history_filter')),
        findsNothing,
      );
      await tester.tap(find.text('Quay lại'));
      expect(backCalls, 1);

      await pumpWide(
        tester,
        state: const PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.error,
          message: 'Lỗi hệ thống',
        ),
        onRetry: () => retryCalls++,
      );
      await tester.tap(find.byKey(const Key('btn_price_rule_history_retry')));
      expect(retryCalls, 1);

      await pumpWide(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: const [],
        ),
      );
      expect(
        find.byKey(const Key('btn_price_rule_history_filter')),
        findsOneWidget,
      );
      expect(find.text('Thời gian'), findsNothing);
      expect(find.text('Quay lại chi tiết'), findsOneWidget);

      await pumpWide(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: items,
          filter: const PriceRuleHistoryFilter(query: 'giá sàn'),
        ),
        onResetAll: () => resetCalls++,
      );
      expect(find.text('Không tìm thấy lịch sử phù hợp'), findsOneWidget);
      await tester.tap(find.byKey(const Key('btn_price_rule_history_reset')));
      expect(resetCalls, 1);
    });

    testWidgets('back and close buttons', (tester) async {
      var backCalls = 0;
      var closeCalls = 0;
      await pumpWide(
        tester,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: items,
        ),
        onBack: () => backCalls++,
        onClose: () => closeCalls++,
      );

      await tester.tap(find.byKey(const Key('btn_price_rule_history_back')));
      await tester.tap(find.byKey(const Key('btn_price_rule_history_close')));
      expect(backCalls, 1);
      expect(closeCalls, 1);
    });

    testWidgets('fits 840', (tester) async {
      await pumpWide(
        tester,
        size: const Size(840, 800),
        maxWidth: 808,
        textScale: 1.3,
        state: PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: _buildRule(),
          items: items,
        ),
      );
      expect(find.byType(SingleChildScrollView), findsAtLeastNWidgets(1));
      expect(tester.takeException(), isNull);
    });
  });
}
