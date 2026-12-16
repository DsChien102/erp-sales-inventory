import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_stat_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(body: Center(child: SizedBox(width: 800, child: child))),
    );

void main() {
  testWidgets('strip_four_equal_cells_with_three_dividers', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const ReportStatStrip(
          valueSize: 16,
          cells: [
            ReportStatCell(label: 'Kỳ', value: '01/12 – 01/12/2026'),
            ReportStatCell(label: 'Sản phẩm có biến động', value: '3 / 8'),
            ReportStatCell(label: 'Tổng giá trị cuối kỳ', value: '39.856.100 đ'),
            ReportStatCell(label: 'Số liệu đến', value: '01/12/2026 · 09:41'),
          ],
        ),
      ),
    );

    final widths = [
      for (var i = 0; i < 4; i++)
        tester.getSize(find.byKey(Key('report_stat_cell_$i'))).width,
    ];
    for (final w in widths) {
      expect(w, closeTo(widths.first, 1.0));
    }
    for (var i = 1; i < 4; i++) {
      expect(find.byKey(Key('report_stat_divider_$i')), findsOneWidget);
    }
    expect(find.byKey(const Key('report_stat_divider_4')), findsNothing);
  });

  testWidgets('strip_five_equal_cells_with_four_dividers', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const ReportStatStrip(
          valueSize: 18,
          cells: [
            ReportStatCell(label: 'Đầu kỳ (hộp)', value: '85'),
            ReportStatCell(label: 'Nhập (hộp)', value: '+31'),
            ReportStatCell(label: 'Xuất (hộp)', value: '−31'),
            ReportStatCell(label: 'Cuối kỳ (hộp)', value: '85'),
            ReportStatCell(label: 'Giá trị cuối kỳ (đ)', value: '15.725.000 đ'),
          ],
        ),
      ),
    );

    for (var i = 0; i < 5; i++) {
      expect(find.byKey(Key('report_stat_cell_$i')), findsOneWidget);
    }
    for (var i = 1; i < 5; i++) {
      expect(find.byKey(Key('report_stat_divider_$i')), findsOneWidget);
    }
    expect(find.byKey(const Key('report_stat_divider_5')), findsNothing);
  });
}
