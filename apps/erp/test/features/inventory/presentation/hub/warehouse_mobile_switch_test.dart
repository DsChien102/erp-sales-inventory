import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_mobile_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(body: child),
    );

void main() {
  testWidgets('switch_selected_style', (tester) async {
    await tester.pumpWidget(
      _wrap(
        WarehouseMobileSwitch(
          items: const ['Giá vốn', 'Chương trình NCC'],
          selected: 0,
          onSelected: (_) {},
        ),
      ),
    );

    final ctx = tester.element(find.byType(WarehouseMobileSwitch));
    final colors = ctx.vColors;

    final selectedContainer = tester.widget<Container>(
      find.descendant(
        of: find.byKey(const Key('warehouse_switch_0')),
        matching: find.byType(Container),
      ),
    );
    final selectedDeco = selectedContainer.decoration! as BoxDecoration;
    expect(selectedDeco.color, colors.textPrimary);

    final unselectedContainer = tester.widget<Container>(
      find.descendant(
        of: find.byKey(const Key('warehouse_switch_1')),
        matching: find.byType(Container),
      ),
    );
    final unselectedDeco = unselectedContainer.decoration! as BoxDecoration;
    expect(unselectedDeco.color, colors.surface);
  });

  testWidgets('switch_tap_calls_index', (tester) async {
    int? tapped;
    await tester.pumpWidget(
      _wrap(
        WarehouseMobileSwitch(
          items: const ['Giá vốn', 'Chương trình NCC'],
          selected: 0,
          onSelected: (i) => tapped = i,
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('warehouse_switch_1')));
    await tester.pump();
    expect(tapped, 1);
  });

  testWidgets('switch_joined_has_bottom_padding_2_and_no_border', (tester) async {
    await tester.pumpWidget(
      _wrap(
        WarehouseMobileSwitch(
          items: const ['Nhập – xuất – tồn', 'Lãi gộp'],
          selected: 0,
          joined: true,
          onSelected: (_) {},
        ),
      ),
    );

    final outer = tester.widget<Container>(
      find.descendant(
        of: find.byType(WarehouseMobileSwitch),
        matching: find.byType(Container),
      ).first,
    );
    final deco = outer.decoration! as BoxDecoration;
    expect(deco.border, isNull);

    final scroll = tester.widget<SingleChildScrollView>(
      find.descendant(
        of: find.byType(WarehouseMobileSwitch),
        matching: find.byType(SingleChildScrollView),
      ),
    );
    expect(scroll.padding, const EdgeInsets.fromLTRB(16, 10, 16, 2));
  });
}
