import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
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

  group('ThresholdEditSheet (390x844)', () {
    testWidgets('sheet_edit_amox', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('policy_row_amx')));
      await tester.pumpAndSettle();

      expect(find.text('SP-000066 · Khả dụng 41 hộp'), findsOneWidget);
      expect(find.byTooltip('Đóng'), findsOneWidget);
      expect(find.text('Huỷ'), findsNothing);

      await tester.enterText(find.byKey(const Key('sheet_threshold_field')), '20');
      await tester.enterText(find.byKey(const Key('sheet_target_field')), '60');
      await tester.pumpAndSettle();

      expect(find.text('Sau khi lưu'), findsOneWidget);
      expect(find.text('Không có cảnh báo'), findsOneWidget);

      await tester.tap(find.byKey(const Key('sheet_save_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Đã lưu chính sách · Lần 8'), findsOneWidget);
    });

    testWidgets('sheet_edit_error_and_oxy_empty', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('policy_row_amx')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('sheet_threshold_field')), '20');
      await tester.enterText(find.byKey(const Key('sheet_target_field')), '10');
      await tester.pumpAndSettle();

      expect(find.text('Mục tiêu phải lớn hơn hoặc bằng ngưỡng.'), findsOneWidget);
      expect(
        tester.widget<VButton>(find.byKey(const Key('sheet_save_btn'))).onPressed,
        isNull,
      );

      await tester.tap(find.byTooltip('Đóng'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('policy_row_oxy')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<VButton>(find.byKey(const Key('sheet_save_btn'))).onPressed,
        isNull,
      );
    });

    testWidgets('narrow_sheet_error_then_page_block', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      repo.saveError = const AppException(
        AppErrorCode.network,
        serverMessage: 'offline',
      );

      await tester.tap(find.byKey(const Key('policy_row_amx')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sheet_save_btn')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('policy_save_error_alert')), findsOneWidget);

      await tester.tap(find.byTooltip('Đóng'));
      await tester.pumpAndSettle();

      expect(find.text('Chưa lưu được chính sách'), findsOneWidget);
      repo.saveError = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(repo.thresholdCalls, hasLength(2));
      expect(repo.thresholdCalls[1].key, repo.thresholdCalls[0].key);
      expect(repo.thresholdCalls[1].changes.first.productId, 'amx');
    });
  });
}
