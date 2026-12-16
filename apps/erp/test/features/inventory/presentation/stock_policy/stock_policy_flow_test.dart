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

  group('StockPolicy end-to-end flow', () {
    testWidgets('flow_web_1280_edit_threshold_and_expiry', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('policy_row_amx')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('threshold_dialog_threshold_field')),
          matching: find.byType(TextField),
        ),
        '20',
      );
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('threshold_dialog_target_field')),
          matching: find.byType(TextField),
        ),
        '60',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('threshold_dialog_save_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Đã lưu chính sách · Lần 8'), findsOneWidget);

      await tester.tap(find.text('Cận hạn'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('expiry_default_edit')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('expiry_dialog_days_field')),
          matching: find.byType(TextField),
        ),
        '45',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('expiry_dialog_save_btn')));
      await tester.pumpAndSettle();
      expect(find.text('45 ngày'), findsOneWidget);
    });

    testWidgets('flow_mobile_390_edit_threshold_and_add_expiry', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('policy_row_amx')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('sheet_threshold_field')), '20');
      await tester.enterText(find.byKey(const Key('sheet_target_field')), '60');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sheet_save_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Đã lưu chính sách · Lần 8'), findsOneWidget);

      await tester.tap(find.text('Cận hạn'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('expiry_add_product_row')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('add_product_row_tylo')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('expiry_sheet_save_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Đã lưu chính sách · Lần 9'), findsOneWidget);
      expect(find.byKey(const Key('expiry_override_row_tylo')), findsOneWidget);
      expect(find.byType(VAppBar), findsOneWidget);
    });
  });
}
