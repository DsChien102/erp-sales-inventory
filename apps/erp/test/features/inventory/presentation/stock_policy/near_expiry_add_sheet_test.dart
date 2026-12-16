import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_router_harness.dart';
import '../../support/t7f1_samples.dart';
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

  group('NearExpiryAddSheet (390x844)', () {
    testWidgets('add_sheet_lists_lot_products_and_search', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy?tab=expiry',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('expiry_add_product_row')));
      await tester.pumpAndSettle();

      expect(find.text('Chọn sản phẩm để đặt số ngày cận hạn riêng'), findsOneWidget);
      expect(find.byKey(const Key('add_product_row_tylo')), findsOneWidget);
      expect(find.byKey(const Key('add_product_row_fro')), findsOneWidget);
      expect(find.byKey(const Key('add_product_row_wk')), findsOneWidget);
      expect(find.byKey(const Key('add_product_row_nob')), findsNothing);
      expect(find.byKey(const Key('add_product_row_amx')), findsNothing);
      expect(find.text('Chỉ hiện sản phẩm quản lý theo lô và chưa có số ngày riêng.'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('add_product_search_field')), 'pate');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('add_product_row_wk')), findsOneWidget);
      expect(find.byKey(const Key('add_product_row_tylo')), findsNothing);
    });

    testWidgets('add_then_expiry_sheet', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy?tab=expiry',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('expiry_add_product_row')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('add_product_row_tylo')));
      await tester.pumpAndSettle();

      expect(find.text('SP-000122 · Số ngày cận hạn riêng'), findsOneWidget);
      expect(find.text('Nâng cao'), findsNothing);
      expect(
        tester.widget<VButton>(find.byKey(const Key('expiry_sheet_save_btn'))).onPressed,
        isNotNull,
      );

      await tester.tap(find.byKey(const Key('expiry_sheet_save_btn')));
      await tester.pumpAndSettle();
      expect(
        {for (final o in repo.expiryCalls.first.overrides) o.productId: o.days},
        {'nob': 60, 'tylo': 30},
      );
    });

    testWidgets('add_sheet_all_taken', (tester) async {
      repo.snapshot = t7PolicySnapshot(
        overrides: const {'nob': 60, 'tylo': 30, 'fro': 30, 'wk': 30},
      );
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy?tab=expiry',
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('expiry_add_product_row')));
      await tester.tap(find.byKey(const Key('expiry_add_product_row')));
      await tester.pumpAndSettle();

      expect(find.text('Mọi sản phẩm theo lô đã có số ngày riêng.'), findsOneWidget);
    });
  });
}
