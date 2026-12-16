import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  group('ExpiryDaysDialog (1280x800)', () {
    testWidgets('default_dialog_45', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy?tab=expiry',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('expiry_default_edit')));
      await tester.pumpAndSettle();

      expect(find.text('Số ngày cận hạn mặc định'), findsWidgets);
      expect(find.text('Dùng mặc định'), findsNothing);

      // Unchanged 30 -> Save disabled
      final saveDisabled = tester.widget<VButton>(
        find.byKey(const Key('expiry_dialog_save_btn')),
      );
      expect(saveDisabled.onPressed, isNull);

      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('expiry_dialog_days_field')),
          matching: find.byType(TextField),
        ),
        '45',
      );
      await tester.pumpAndSettle();

      expect(find.text('45 ngày'), findsOneWidget);
      expect(find.text('WK2603'), findsWidgets);
      expect(find.text('180 ngày · 2 lô xa hơn'), findsOneWidget);
      expect(find.text('Lô cận hạn sau khi lưu'), findsOneWidget);
      expect(find.text('Không có lô nào trong khoảng này.'), findsOneWidget);
    });

    testWidgets('default_dialog_zero_error_and_empty_allowed', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy?tab=expiry',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('expiry_default_edit')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('expiry_dialog_days_field')),
          matching: find.byType(TextField),
        ),
        '0',
      );
      await tester.pumpAndSettle();
      expect(find.text('Số ngày cận hạn phải lớn hơn 0.'), findsOneWidget);
      expect(find.text('Lô cận hạn sau khi lưu'), findsNothing);
      expect(
        tester.widget<VButton>(find.byKey(const Key('expiry_dialog_save_btn'))).onPressed,
        isNull,
      );

      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('expiry_dialog_days_field')),
          matching: find.byType(TextField),
        ),
        '',
      );
      await tester.pumpAndSettle();
      expect(find.text('Chưa đặt: không đánh dấu lô cận hạn.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('expiry_dialog_save_btn')));
      await tester.pumpAndSettle();
      expect(repo.expiryCalls.first.defaultDays, isNull);
    });

    testWidgets('product_dialog_nobivac_save_and_use_default', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy?tab=expiry',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('expiry_row_nob')));
      await tester.pumpAndSettle();

      expect(find.text('SP-000184 · Số ngày cận hạn riêng'), findsOneWidget);
      expect(find.text('Mặc định: 30 ngày'), findsOneWidget);
      expect(find.textContaining('DH2509'), findsWidgets);
      expect(find.text('Dùng mặc định'), findsOneWidget);
      expect(
        tester.widget<VButton>(find.byKey(const Key('expiry_dialog_save_btn'))).onPressed,
        isNull,
      );

      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('expiry_dialog_days_field')),
          matching: find.byType(TextField),
        ),
        '90',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('expiry_dialog_save_btn')));
      await tester.pumpAndSettle();
      expect(repo.expiryCalls.first.overrides.first.days, 90);
      expect(find.text('90 ngày'), findsOneWidget);

      // Reopen & use default
      await tester.tap(find.byKey(const Key('expiry_row_nob')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('expiry_dialog_use_default_btn')));
      await tester.pumpAndSettle();
      expect(repo.expiryCalls.last.overrides, isEmpty);
      expect(find.text('30 ngày · mặc định'), findsNWidgets(4));
    });

    testWidgets('product_dialog_new_tylosin', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy?tab=expiry',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('expiry_row_tylo')));
      await tester.pumpAndSettle();

      expect(find.text('Dùng mặc định'), findsNothing);
      expect(
        tester.widget<VButton>(find.byKey(const Key('expiry_dialog_save_btn'))).onPressed,
        isNotNull,
      );

      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('expiry_dialog_days_field')),
          matching: find.byType(TextField),
        ),
        '',
      );
      await tester.pumpAndSettle();
      expect(find.text('Số ngày cận hạn phải lớn hơn 0.'), findsOneWidget);
      expect(
        tester.widget<VButton>(find.byKey(const Key('expiry_dialog_save_btn'))).onPressed,
        isNull,
      );
    });

    testWidgets('dirty_close_confirms_and_clean_close_no_confirm', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy?tab=expiry',
      );
      await tester.pumpAndSettle();

      // Clean close
      await tester.tap(find.byKey(const Key('expiry_default_edit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Đóng'));
      await tester.pumpAndSettle();
      expect(find.text('Bỏ thay đổi chưa lưu?'), findsNothing);

      // Dirty close via X & Esc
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

      await tester.tap(find.byTooltip('Đóng'));
      await tester.pumpAndSettle();
      expect(find.text('Bỏ thay đổi chưa lưu?'), findsOneWidget);

      await tester.tap(find.text('Ở lại'));
      await tester.pumpAndSettle();
      expect(find.text('Bỏ thay đổi chưa lưu?'), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Bỏ thay đổi chưa lưu?'), findsOneWidget);

      await tester.tap(find.text('Bỏ thay đổi'));
      await tester.pumpAndSettle();
      expect(repo.expiryCalls, isEmpty);
    });

    testWidgets('conflict_in_dialog_reload_and_permission_error', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy?tab=expiry',
      );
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

      repo.saveError = const AppException(
        InventoryErrorCode.versionConflict,
        serverMessage: 'conflict',
      );
      await tester.tap(find.byKey(const Key('expiry_dialog_save_btn')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('policy_conflict_alert')), findsOneWidget);
      expect(
        tester.widget<VButton>(find.byKey(const Key('expiry_dialog_save_btn'))).onPressed,
        isNull,
      );

      repo.saveError = null;
      await tester.tap(find.text('Tải lại'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('policy_conflict_alert')), findsNothing);
      expect(find.byType(VSkeleton), findsNothing);

      // Permission error -> alert, not loading
      repo.saveError = const AppException(
        AppErrorCode.noPermission,
        serverMessage: 'Không có quyền',
      );
      await tester.tap(find.byKey(const Key('expiry_dialog_save_btn')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('policy_save_error_alert')), findsOneWidget);
      expect(
        tester.widget<VButton>(find.byKey(const Key('expiry_dialog_save_btn'))).isLoading,
        isFalse,
      );
    });
  });
}
