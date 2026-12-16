import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/pricing/data/customer_price_rule_repository.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/data/pricing_errors.dart';
import 'package:erp/features/pricing/presentation/widgets/price_rule_activity_detail_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../../partner/support/fake_partner_repository.dart';
import '../../pricing_e2e_harness.dart';
import '../../support/pricing_detail_dto_builder.dart';

void main() {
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
  );
  final a1 = activityCreated(
    id: 'a1',
    actor: 'Nguyễn Thị Lan',
    createdAt: DateTime.utc(2026, 7, 1, 1, 0),
    newPrice: 115000,
  );
  final sampleItems = [a5, a4, a3, a2, a1];

  Future<FakeCustomerPriceRuleRepository> setupCustomRepo({
    Future<CursorPageDto<CustomerPriceRuleActivityDto>> Function({
      required String ruleId,
      String? cursor,
      int limit,
    })?
    historyResolver,
  }) async {
    final getIt = GetIt.instance;
    await getIt.reset();
    final repo = FakeCustomerPriceRuleRepository(
      detailScenario: FakePricingScenario.ruleDetailActive,
      historyResolver:
          historyResolver ??
          ({required ruleId, cursor, limit = 50}) async =>
              CursorPageDto(items: sampleItems, hasMore: false),
    );
    getIt.registerSingleton<CustomerPriceRuleRepository>(repo);
    getIt.registerSingleton<PartnerRepository>(FakePartnerRepository());
    return repo;
  }

  tearDown(() async {
    await tearDownPricingE2E();
  });

  void setWindowSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('PricingHistoryPage', () {
    testWidgets('detail link opens history', (tester) async {
      setWindowSize(tester, const Size(390, 844));

      await setupCustomRepo();
      await tester.pumpWidget(
        buildPricingRouter(initialLocation: '/pricing/r1'),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const Key('btn_price_rule_detail_history')),
      );
      await tester.tap(find.byKey(const Key('btn_price_rule_detail_history')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('price_rule_history_narrow')),
        findsOneWidget,
      );
    });

    testWidgets('back and close', (tester) async {
      // 390: from detail -> history -> back to detail
      setWindowSize(tester, const Size(390, 844));

      await setupCustomRepo();
      await tester.pumpWidget(
        buildPricingRouter(initialLocation: '/pricing/r1'),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('btn_price_rule_detail_history')),
      );
      await tester.tap(find.byKey(const Key('btn_price_rule_detail_history')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('price_rule_history_narrow')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('btn_price_rule_history_back')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('price_rule_history_narrow')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('btn_price_rule_detail_history')),
        findsOneWidget,
      );

      // 390: direct /pricing/r1/history -> back -> /pricing/r1
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        buildPricingRouter(initialLocation: '/pricing/r1/history'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn_price_rule_history_back')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('btn_price_rule_detail_history')),
        findsOneWidget,
      );

      // 1280: /pricing/r1/history -> back -> detail; close -> /pricing; Esc -> detail
      setWindowSize(tester, const Size(1280, 800));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        buildPricingRouter(initialLocation: '/pricing/r1/history'),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('price_rule_history_wide')), findsOneWidget);

      await tester.tap(find.byKey(const Key('btn_price_rule_history_back')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('price_rule_history_wide')), findsNothing);
      expect(
        find.byKey(const Key('btn_price_rule_detail_history')),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        buildPricingRouter(initialLocation: '/pricing/r1/history'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn_price_rule_history_close')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('price_rule_history_wide')), findsNothing);
      expect(
        find.byKey(const Key('btn_price_rule_detail_history')),
        findsNothing,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        buildPricingRouter(initialLocation: '/pricing/r1/history'),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('btn_price_rule_detail_history')),
        findsOneWidget,
      );
    });

    testWidgets('activity sheet from row', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await setupCustomRepo();
      await tester.pumpWidget(
        buildPricingRouter(initialLocation: '/pricing/r1/history'),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('price_rule_history_row_a5')));
      await tester.pumpAndSettle();
      expect(find.byType(PriceRuleActivityDetailSheet), findsOneWidget);

      await tester.ensureVisible(find.text('Xem chi tiết giá riêng >'));
      await tester.tap(find.text('Xem chi tiết giá riêng >'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('btn_price_rule_detail_history')),
        findsOneWidget,
      );
    });

    testWidgets('filter sheet applies', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await setupCustomRepo();
      await tester.pumpWidget(
        buildPricingRouter(initialLocation: '/pricing/r1/history'),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_price_rule_history_filter')));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VChip, 'Tắt'));
      await tester.tap(find.text('Áp dụng'));
      await tester.pumpAndSettle();

      expect(find.text('Đang lọc: Tắt'), findsOneWidget);
      expect(find.byKey(const Key('price_rule_history_row_a3')), findsOneWidget);
      expect(find.byKey(const Key('price_rule_history_row_a5')), findsNothing);
    });

    testWidgets('resize keeps filters', (tester) async {
      setWindowSize(tester, const Size(1280, 800));

      final repo = await setupCustomRepo();
      await tester.pumpWidget(
        buildPricingRouter(initialLocation: '/pricing/r1/history'),
      );
      await tester.pumpAndSettle();

      final callsAfterLoad =
          repo.calls.where((c) => c.method == 'getHistory').length;

      await tester.tap(
        find.byKey(const Key('price_rule_history_quick_priceEdit')),
      );
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('input_price_rule_history_search')),
          matching: find.byType(EditableText),
        ),
        'lan',
      );
      await tester.pumpAndSettle();
      expect(find.text('3 kết quả'), findsOneWidget);

      // Resize to 390
      setWindowSize(tester, const Size(390, 844));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('price_rule_history_narrow')),
        findsOneWidget,
      );
      expect(find.text('Đổi giá 3'), findsOneWidget);
      expect(find.text('3 hoạt động'), findsOneWidget);
      final field = tester.widget<TextField>(
        find.byKey(const Key('input_price_rule_history_search')),
      );
      expect(field.controller?.text, 'lan');
      expect(
        repo.calls.where((c) => c.method == 'getHistory').length,
        callsAfterLoad,
      );
    });

    testWidgets('retry after error', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      var fail = true;
      await setupCustomRepo(
        historyResolver: ({required ruleId, cursor, limit = 50}) async {
          if (fail) throw const AppException(PricingErrorCodes.systemError);
          return CursorPageDto(items: sampleItems, hasMore: false);
        },
      );
      await tester.pumpWidget(
        buildPricingRouter(initialLocation: '/pricing/r1/history'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Không tải được lịch sử'), findsOneWidget);

      fail = false;
      await tester.tap(find.byKey(const Key('btn_price_rule_history_retry')));
      await tester.pumpAndSettle();
      expect(find.text('5 hoạt động'), findsOneWidget);
    });

    testWidgets('reset clears search box', (tester) async {
      setWindowSize(tester, const Size(1280, 800));

      await setupCustomRepo();
      await tester.pumpWidget(
        buildPricingRouter(initialLocation: '/pricing/r1/history'),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('input_price_rule_history_search')),
          matching: find.byType(EditableText),
        ),
        'zzz',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn_price_rule_history_reset')));
      await tester.pumpAndSettle();

      final wideField = tester.widget<VSearchBar>(
        find.byKey(const Key('input_price_rule_history_search')),
      );
      expect(wideField.controller?.text, '');
      expect(find.text('5 kết quả'), findsOneWidget);

      // 390: 'giá sàn' -> 'Xóa từ khóa' -> empty
      setWindowSize(tester, const Size(390, 844));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn_price_rule_history_search')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('input_price_rule_history_search')),
        'giá sàn',
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('btn_price_rule_history_clear_query')),
      );
      await tester.pumpAndSettle();
      final narrowField = tester.widget<TextField>(
        find.byKey(const Key('input_price_rule_history_search')),
      );
      expect(narrowField.controller?.text, '');
      expect(find.text('5 hoạt động'), findsOneWidget);
    });

    testWidgets('leave while loading', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final completer =
          Completer<CursorPageDto<CustomerPriceRuleActivityDto>>();
      await setupCustomRepo(
        historyResolver: ({required ruleId, cursor, limit = 50}) async {
          if (limit == 100) return completer.future;
          return CursorPageDto(items: sampleItems, hasMore: false);
        },
      );
      await tester.pumpWidget(
        buildPricingRouter(initialLocation: '/pricing/r1/history'),
      );
      await tester.pump();
      expect(
        find.byKey(const Key('price_rule_history_skeleton')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('btn_price_rule_history_back')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('btn_price_rule_detail_history')),
        findsOneWidget,
      );

      completer.complete(CursorPageDto(items: sampleItems, hasMore: false));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
