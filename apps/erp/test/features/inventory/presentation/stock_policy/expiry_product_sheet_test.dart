import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_router_harness.dart';
import '../../support/t7f3_fake_repo.dart';

void main() {
  late FakeT7F3PolicyRepository repo;

  setUp(() async {
    await setUpInventoryRouterTest();
    repo = FakeT7F3PolicyRepository();
    getIt.unregister<StockPolicyRepository>();
    getIt.registerSingleton<StockPolicyRepository>(repo);
  });

  tearDown(() async {
    await tearDownInventoryRouterTest();
  });

  group('ExpiryProductSheet (390x844)', () {
    testWidgets('sheet_expiry_nobivac_and_advanced_use_default', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy?tab=expiry',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('expiry_override_row_nob')));
      await tester.pumpAndSettle();

      expect(find.text('SP-000184 · Số ngày cận hạn riêng'), findsOneWidget);
      expect(find.text('60 ngày'), findsWidgets);
      expect(find.text('DH2509'), findsOneWidget);
      expect(find.text('Hôm nay'), findsOneWidget);
      expect(find.text('90 ngày · 1 lô xa hơn'), findsOneWidget);
      expect(find.text('Mặc định: 30 ngày'), findsOneWidget);
      expect(find.text('Nâng cao'), findsOneWidget);
      expect(find.text('Dùng mặc định (30 ngày)'), findsOneWidget);
      expect(
        tester.widget<VButton>(find.byKey(const Key('expiry_sheet_save_btn'))).onPressed,
        isNull,
      );

      await tester.tap(find.byKey(const Key('expiry_sheet_advanced_toggle')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('expiry_sheet_use_default_btn')));
      await tester.pumpAndSettle();

      expect(repo.expiryCalls.first.overrides, isEmpty);
      expect(find.text('Đã lưu chính sách · Lần 8'), findsOneWidget);
      expect(find.text('Chưa có sản phẩm nào có chính sách riêng.'), findsOneWidget);
    });

    testWidgets('sheet_expiry_save_keeps_default_draft', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy?tab=expiry',
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('expiry_default_inline_field')),
        '45',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('expiry_override_row_nob')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('expiry_sheet_days_field')),
        '90',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('expiry_sheet_save_btn')));
      await tester.pumpAndSettle();

      expect(repo.expiryCalls.first.defaultDays, 30);
      final defaultField = tester.widget<TextField>(
        find.byKey(const Key('expiry_default_inline_field')),
      );
      expect(defaultField.controller?.text, '45');
    });
  });
}
