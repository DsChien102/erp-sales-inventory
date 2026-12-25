import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/data/reports/reports_repository.dart';
import 'package:erp/features/inventory/presentation/reports/gross_profit_page.dart';
import 'package:erp/features/inventory/presentation/reports/stock_report_page.dart';
import 'package:erp/features/inventory/presentation/reports/supplier_purchase_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'reports_test_support.dart';

/// Tab Báo cáo web: tiêu đề, thanh tab, bộ lọc, dải số liệu, dòng tên cột và
/// chân bảng đứng yên; chỉ các dòng cuộn (như Tồn kho, Kiểm kê).
void main() {
  late FakeReportsRepository repo;

  setUp(() async {
    await GetIt.I.reset();
    repo = FakeReportsRepository()
      ..stockReportResult = stockReportOf([
        for (var i = 1; i <= 20; i++) stockRow(id: 'p$i', name: 'Hàng $i'),
      ])
      ..grossProductResult = grossProductOf(
        rows: [
          for (var i = 1; i <= 20; i++) grossRow(id: 'p$i', name: 'Hàng $i'),
        ],
      )
      ..grossOrderResult = grossOrderOf(
        rows: [
          for (var i = 1; i <= 20; i++)
            GrossProfitOrderRow(
              orderId: 'o$i',
              orderCode: 'Hàng $i',
              completedOn: DateTime(2026, 11, 2),
              revenueVnd: 300000,
              cogsVnd: 200000,
              grossProfitVnd: 100000,
              marginPct: 33.3,
              hasProvisional: false,
            ),
        ],
      )
      ..supplierResult = SupplierPurchaseReport(
        from: DateTime(2026, 11, 1),
        to: DateTime(2026, 11, 13),
        asOf: DateTime(2026, 11, 13, 10, 20),
        suppliers: [
          for (var i = 1; i <= 20; i++)
            SupplierPurchaseRow(
              supplierId: 's$i',
              name: 'Hàng $i',
              isSystem: false,
              receiptCount: 1,
              purchaseVnd: 1000000,
              freightVnd: 0,
              tradeDiscountVnd: 0,
              landedVnd: 1000000,
              rebateVnd: 0,
              products: const [],
            ),
        ],
        totals: supplierReportOf().totals,
      );
    GetIt.I.registerSingleton<ReportsRepository>(repo);
    GetIt.I.registerSingleton<WarehouseHubRepository>(
      FakeWarehouseHubRepository(),
    );
  });

  tearDown(() => GetIt.I.reset());

  Widget stock() => StockReportPage(clock: () => reportsToday);
  Widget gross() => GrossProfitPage(
        clock: () => reportsToday,
        onOpenOrder: (_) {},
        onBack: () {},
      );
  Widget supplier() =>
      SupplierPurchasePage(clock: () => reportsToday, onBack: () {});

  final cases = <String, (Widget Function(), String?, List<String>)>{
    'stock_report': (
      stock,
      null,
      [
        'Tổng giá trị cuối kỳ', // dải số liệu và chân bảng
        'Đầu kỳ',
        'SỐ LƯỢNG',
        'Không cộng các số lượng khác đơn vị thành một tổng giả.',
      ],
    ),
    'gross_profit_product': (
      gross,
      null,
      [
        '+1.670.000 đ',
        'Doanh thu thuần',
        'Hao hụt / huỷ 150.000 đ không chia theo sản phẩm',
      ],
    ),
    'gross_profit_order': (
      gross,
      'Theo đơn',
      ['Đơn', 'Doanh thu', 'Điều chỉnh giá vốn không chia xuống từng đơn.'],
    ),
    'supplier_purchase': (
      supplier,
      null,
      [
        'Tổng giá gốc',
        'Tỷ trọng giá gốc',
        'Bấm một nhà cung cấp để xem sản phẩm đã nhập',
      ],
    ),
  };

  for (final MapEntry(key: name, value: (page, tapFirst, texts))
      in cases.entries) {
    testWidgets('${name}_only_rows_scroll', (tester) async {
      await tester.pumpWidget(reportsApp(page(), size: const Size(1288, 770)));
      await tester.pumpAndSettle();
      if (tapFirst != null) {
        await tester.tap(find.text(tapFirst));
        await tester.pumpAndSettle();
      }

      List<Offset> fixed() => [
            for (final t in ['Kho', 'Nhập hàng theo NCC', ...texts])
              for (final e in find.text(t).evaluate())
                (e.renderObject! as RenderBox).localToGlobal(Offset.zero),
            tester.getTopLeft(find.byKey(const Key('warehouse_tab_reports'))),
          ];
      final before = fixed();
      expect(before.length, greaterThanOrEqualTo(texts.length + 3));
      // Mọi phần đứng yên phải nằm trong khung nhìn ngay từ đầu.
      expect(before.every((o) => o.dy < 770), isTrue, reason: '$before');

      final first = find.text('Hàng 1');
      final top = tester.getTopLeft(first).dy;
      await tester.drag(first, const Offset(0, -100));
      await tester.pumpAndSettle();

      expect(fixed(), before);
      expect(tester.getTopLeft(find.text('Hàng 2')).dy, lessThan(top + 56));

      // Kéo hết thì tới được dòng cuối, nằm trên chân bảng.
      await tester.drag(find.text('Hàng 4'), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(fixed(), before);
      expect(
        tester.getBottomLeft(find.text('Hàng 20')).dy,
        lessThan(tester.getTopLeft(find.text(texts.last)).dy),
      );
    });

    // Cửa sổ thấp và hẹp nhất của khổ web: không tràn, vẫn xem được dòng cuối.
    testWidgets('${name}_short_window_reaches_last_row', (tester) async {
      await tester.pumpWidget(reportsApp(page(), size: const Size(1024, 520)));
      await tester.pumpAndSettle();
      if (tapFirst != null) {
        await tester.tap(find.text(tapFirst));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);

      await tester.scrollUntilVisible(
        find.text('Hàng 20').hitTestable(),
        120,
        scrollable: find
            .ancestor(
              of: find.text('Hàng 1'),
              matching: find.byWidgetPredicate(
                (w) => w is Scrollable && w.axis == Axis.vertical,
              ),
            )
            .first,
      );
      expect(find.text('Hàng 20').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('gross_profit_switch_mode_starts_at_top', (tester) async {
    await tester.pumpWidget(reportsApp(gross(), size: const Size(1288, 770)));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Hàng 1'), const Offset(0, -300));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Theo đơn'));
    await tester.pumpAndSettle();
    final header = tester.getBottomLeft(find.text('Đơn')).dy;
    final first = tester.getTopLeft(find.text('Hàng 1')).dy;
    expect(first, greaterThan(header));
    expect(first - header, lessThan(56));
  });
}
