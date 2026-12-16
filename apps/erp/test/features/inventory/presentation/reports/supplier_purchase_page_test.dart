import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/reports/reports_repository.dart';
import 'package:erp/features/inventory/presentation/reports/supplier_purchase_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'reports_test_support.dart';

void main() {
  late FakeReportsRepository repo;

  setUp(() async {
    await GetIt.I.reset();
    repo = FakeReportsRepository()..supplierResult = supplierReportOf();
    GetIt.I.registerSingleton<ReportsRepository>(repo);
    GetIt.I.registerSingleton<WarehouseHubRepository>(
      FakeWarehouseHubRepository(),
    );
  });

  tearDown(() async {
    await GetIt.I.reset();
  });

  Widget page({Size size = const Size(390, 844)}) => reportsApp(
        SupplierPurchasePage(clock: () => reportsToday, onBack: () {}),
        size: size,
      );

  group('SupplierPurchasePage web (1280)', () {
    testWidgets('shows_head_table_and_rebate_success_color', (tester) async {
      await tester.pumpWidget(page(size: const Size(1280, 800)));
      await tester.pumpAndSettle();

      expect(find.text('Tổng giá gốc'), findsOneWidget);
      expect(find.text('45.200.000 đ'), findsOneWidget);
      expect(find.text('Nhà cung cấp'), findsOneWidget);
      expect(find.text('Tỷ trọng giá gốc'), findsOneWidget);
      expect(find.text('Chi phí − chiết khấu'), findsOneWidget);
      expect(find.text('Giá gốc'), findsOneWidget);
      expect(find.text('Chiết khấu đạt mốc'), findsOneWidget);

      final rebate = tester.widget<Text>(find.text('500.000 đ'));
      expect(rebate.style?.color, VColorScheme.light.success);
    });

    testWidgets('accordion_expand_collapse_single_open_row', (tester) async {
      await tester.pumpWidget(page(size: const Size(1280, 800)));
      await tester.pumpAndSettle();

      // Initially closed
      expect(find.text('Nobivac DHPPi'), findsNothing);

      // Open supplier 1
      await tester.tap(find.text('Cty Thú y A'));
      await tester.pumpAndSettle();
      expect(find.text('Nobivac DHPPi'), findsOneWidget);
      expect(find.text('93.636,36 đ/hộp'), findsOneWidget);

      // Open supplier 2 => supplier 1 closes (D4)
      await tester.tap(find.text('Mua lẻ / khác'));
      await tester.pumpAndSettle();
      expect(find.text('Nobivac DHPPi'), findsNothing);
      expect(find.text('Không có sản phẩm nhập trong kỳ.'), findsOneWidget);

      // Tap supplier 2 again => closes
      await tester.tap(find.text('Mua lẻ / khác'));
      await tester.pumpAndSettle();
      expect(find.text('Không có sản phẩm nhập trong kỳ.'), findsNothing);
    });

    testWidgets('error_and_denied_show_retry', (tester) async {
      repo.error = const AppException(InventoryErrorCode.permissionDenied);
      await tester.pumpWidget(page(size: const Size(1280, 800)));
      await tester.pumpAndSettle();

      expect(
        find.text('Không tải được báo cáo nhập hàng theo NCC.'),
        findsOneWidget,
      );
      expect(find.text('Thử lại'), findsOneWidget);
      expect(findMoneyText(), findsNothing);
    });
  });

  group('SupplierPurchasePage narrow (390)', () {
    testWidgets('supplier_list_390', (tester) async {
      await tester.pumpWidget(page());
      await tester.pumpAndSettle();

      expect(find.text('Báo cáo'), findsOneWidget);
      expect(find.byKey(const Key('warehouse_switch_2')), findsOneWidget);
      expect(find.text('Tổng giá gốc · 4 phiếu'), findsOneWidget);
      expect(find.text('45.200.000đ'), findsAtLeastNWidgets(2));
      expect(find.text('Cty Thú y A'), findsOneWidget);
      expect(
        find.text('3 phiếu · Chiết khấu đạt mốc 500.000đ'),
        findsOneWidget,
      );
      expect(find.text('Mua lẻ / khác'), findsOneWidget);
    });

    testWidgets('supplier_sheet_products', (tester) async {
      await tester.pumpWidget(page());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cty Thú y A'));
      await tester.pumpAndSettle();

      expect(find.text('Chiết khấu đạt mốc'), findsOneWidget);
      expect(find.text('Nobivac DHPPi'), findsOneWidget);
      expect(find.text('Mua 10 · Tặng 1 hộp'), findsOneWidget);
      expect(find.text('Đơn giá gốc 93.636,36 đ/hộp'), findsOneWidget);
      expect(find.text('Đóng'), findsOneWidget);
    });

    testWidgets('supplier_sheet_without_rebate_hides_row', (tester) async {
      await tester.pumpWidget(page());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mua lẻ / khác'));
      await tester.pumpAndSettle();
      expect(find.text('Chiết khấu đạt mốc'), findsNothing);
    });

    testWidgets('supplier_empty_keeps_period_pill', (tester) async {
      repo.supplierResult = supplierReportOf(empty: true);
      await tester.pumpWidget(page());
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('report_narrow_period_pill')), findsOneWidget);
      expect(find.text('Chưa nhập hàng trong kỳ'), findsOneWidget);
      expect(find.text('Đổi khoảng ngày để xem dữ liệu khác.'), findsOneWidget);
    });

    testWidgets('supplier_denied_390_hides_period_pill', (tester) async {
      repo.error = const AppException(InventoryErrorCode.permissionDenied);
      await tester.pumpWidget(page());
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('report_narrow_period_pill')), findsNothing);
      expect(
        find.text('Không tải được báo cáo nhập hàng theo NCC.'),
        findsOneWidget,
      );
      expect(find.text('Thử lại'), findsOneWidget);
      expect(findMoneyText(), findsNothing);
    });
  });
}
