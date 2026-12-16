import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/presentation/widgets/result/sales_result_link_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('link row draws 1px card border on top of its surface', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: const Scaffold(
          body: SalesResultLinkRow(
            icon: VIcons.fileCheck,
            title: 'Hóa đơn điện tử',
            subtitle: 'Quản lý HĐĐT',
            badgeLabel: 'Chưa phát hành',
          ),
        ),
      ),
    );

    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(SalesResultLinkRow),
        matching: find.byType(Material),
      ).first,
    );
    final shape = material.shape;
    expect(shape, isA<RoundedRectangleBorder>());
    final side = (shape! as RoundedRectangleBorder).side;
    expect(side.width, 1);
    expect(side.style, BorderStyle.solid);
    expect(material.clipBehavior, Clip.antiAlias);
  });

  testWidgets('link row tap calls onTap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: SalesResultLinkRow(
            icon: VIcons.fileCheck,
            title: 'Hóa đơn điện tử',
            subtitle: 'Quản lý HĐĐT',
            onTap: () => taps++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Hóa đơn điện tử'));
    expect(taps, 1);
  });
}
