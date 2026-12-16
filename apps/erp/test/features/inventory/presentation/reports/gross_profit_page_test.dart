import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/data/reports/reports_repository.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/presentation/reports/gross_profit_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'reports_test_support.dart';

void main() {
  late FakeReportsRepository repo;

  setUp(() async {
    await GetIt.I.reset();
    repo = FakeReportsRepository()
      ..grossProductResult = grossProductOf()
      ..grossOrderResult = grossOrderOf();
    GetIt.I.registerSingleton<ReportsRepository>(repo);
    GetIt.I.registerSingleton<WarehouseHubRepository>(
      FakeWarehouseHubRepository(),
    );
  });

  tearDown(() async {
    await GetIt.I.reset();
  });

  Widget page({
    Size size = const Size(390, 844),
    ValueChanged<String>? onOpenOrder,
    ReportPeriod? period,
    DateTime? today,
  }) {
    DateTime clock() => today ?? reportsToday;
    return reportsApp(
      GrossProfitPage(
        initialPeriod: period,
        clock: clock,
        onOpenOrder: onOpenOrder ?? (_) {},
        onBack: () {},
      ),
      size: size,
    );
  }

  group('GrossProfitPage web (1280)', () {
    testWidgets('shows_bridge_table_and_switches_to_order', (tester) async {
      String? opened;
      await tester.pumpWidget(
        page(size: const Size(1280, 800), onOpenOrder: (id) => opened = id),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lãi sau hao hụt'), findsAtLeastNWidgets(2));
      expect(find.text('+1.670.000 đ'), findsOneWidget);
      expect(find.text('Sản phẩm'), findsOneWidget);
      expect(find.text('Doanh thu thuần'), findsOneWidget);
      expect(find.text('Giá vốn sau điều chỉnh'), findsOneWidget);
      expect(find.text('35,0%'), findsOneWidget);

      await tester.tap(find.text('Theo đơn'));
      await tester.pumpAndSettle();

      expect(repo.grossPeriods, hasLength(2));
      expect(find.text('DH-0001'), findsOneWidget);
      expect(find.text('Giá tạm'), findsOneWidget);
      expect(
        find.text('Điều chỉnh giá vốn không chia xuống từng đơn.'),
        findsOneWidget,
      );

      await tester.tap(find.text('DH-0001'));
      await tester.pumpAndSettle();
      expect(opened, 'o1');
    });

    testWidgets('tapping_product_opens_520_dialog_and_highlights_row',
        (tester) async {
      final today = DateTime(2026, 12, 1, 9, 41);
      final period = ReportPeriod.lastMonth(today);
      await tester.pumpWidget(
        page(size: const Size(1280, 800), period: period, today: today),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Amoxicillin 500mg'));
      await tester.pumpAndSettle();

      expect(find.text('AM-500 · hộp · Tháng 11/2026'), findsOneWidget);
      expect(find.text('Doanh thu'), findsNWidgets(2));
      expect(find.text('Giảm trừ (trả / huỷ)'), findsOneWidget);
      expect(find.text('Giá vốn lúc bán'), findsOneWidget);
      expect(find.text('Chiết khấu NCC'), findsOneWidget);
      expect(find.text('Tỷ lệ 35,0%'), findsOneWidget);
      expect(find.text('Đóng'), findsOneWidget);

      await tester.tap(find.text('Đóng'));
      await tester.pumpAndSettle();
      expect(find.text('AM-500 · hộp · Tháng 11/2026'), findsNothing);
    });

    testWidgets('error_and_denied_show_retry_error_state', (tester) async {
      repo.error = const AppException(InventoryErrorCode.permissionDenied);
      await tester.pumpWidget(page(size: const Size(1280, 800)));
      await tester.pumpAndSettle();

      expect(find.text('Không tải được báo cáo lãi gộp.'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(findMoneyText(), findsNothing);
    });

    testWidgets('negative_profit_uses_danger_and_hides_bar', (tester) async {
      final negRow = GrossProfitRow(
        productId: 'p1',
        name: 'SP Lỗ',
        code: 'LO-1',
        uom: 'hộp',
        revenueVnd: 100000,
        deductionVnd: 0,
        netRevenueVnd: 100000,
        cogsAtSaleVnd: 200000,
        cogsAdjustVnd: 0,
        rebateVnd: 0,
        cogsAfterVnd: 200000,
        grossProfitVnd: -100000,
        marginPct: -100.0,
      );
      repo.grossProductResult = GrossProfitByProduct(
        from: DateTime(2026, 11, 1),
        to: DateTime(2026, 11, 13),
        asOf: DateTime(2026, 11, 13, 10, 20),
        rows: [negRow],
        lossVnd: 50000,
        totals: const GrossProfitTotals(
          revenue: 100000,
          deduction: 0,
          netRevenue: 100000,
          cogsAtSale: 200000,
          cogsAdjust: 0,
          rebate: 0,
          cogsAfter: 200000,
          grossProfit: -100000,
          marginPct: -100.0,
          loss: 50000,
          profitAfterLoss: -150000,
        ),
      );
      await tester.pumpWidget(page(size: const Size(1280, 800)));
      await tester.pumpAndSettle();

      final big = tester.widget<Text>(find.text('−150.000 đ').first);
      expect(big.style?.color, VColorScheme.light.danger);
      expect(find.byType(ClipRRect), findsNothing);
    });
  });

  group('GrossProfitPage narrow (390)', () {
    testWidgets('product_390_shows_top_hero_group_and_sheet', (tester) async {
      final today = DateTime(2026, 12, 1, 9, 41);
      final period = ReportPeriod.lastMonth(today);
      repo.grossProductResult = GrossProfitByProduct(
        from: DateTime(2026, 11, 1),
        to: DateTime(2026, 11, 30),
        asOf: today,
        rows: [grossRow()],
        lossVnd: 150000,
        totals: grossProductOf().totals,
      );
      await tester.pumpWidget(page(period: period, today: today));
      await tester.pumpAndSettle();

      expect(find.text('Báo cáo'), findsOneWidget);
      expect(find.text('Tháng 11/2026'), findsOneWidget);
      expect(find.text('01/11 – 30/11/2026 · đến 01/12'), findsOneWidget);
      expect(find.text('+1.670.000đ'), findsOneWidget);
      expect(find.text('DT 5.200.000đ'), findsOneWidget);
      expect(find.text('GV 3.380.000đ'), findsOneWidget);
      expect(find.text('+1.820.000đ'), findsAtLeastNWidgets(2));

      await tester.tap(find.text('Amoxicillin 500mg'));
      await tester.pumpAndSettle();
      expect(find.text('Đóng'), findsOneWidget);
      await tester.tap(find.text('Đóng'));
      await tester.pumpAndSettle();
      expect(find.text('Đóng'), findsNothing);
    });

    testWidgets('order_390_shows_provisional_badge_and_foot', (tester) async {
      await tester.pumpWidget(page());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Theo đơn'));
      await tester.pumpAndSettle();

      expect(find.text('DH-0001'), findsOneWidget);
      expect(find.text('Giá tạm'), findsOneWidget);
      expect(
        find.text('Điều chỉnh giá vốn không chia xuống từng đơn.'),
        findsOneWidget,
      );
    });

    testWidgets('empty_390_keeps_period_pill', (tester) async {
      repo.grossProductResult = grossProductOf(rows: const [], loss: 0);
      await tester.pumpWidget(page());
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('report_narrow_period_pill')), findsOneWidget);
      expect(find.text('Chưa có đơn bán trong kỳ'), findsOneWidget);
    });

    testWidgets('error_390_hides_period_pill', (tester) async {
      repo.error = const AppException(InventoryErrorCode.permissionDenied);
      await tester.pumpWidget(page());
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('report_narrow_period_pill')), findsNothing);
      expect(find.text('Không tải được báo cáo lãi gộp.'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(findMoneyText(), findsNothing);
    });
  });
}
