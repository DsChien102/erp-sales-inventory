import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_filter_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildSubject({
    String? selected,
    bool active = false,
    String label = 'NCC: Tất cả',
    ValueChanged<String?>? onSelected,
  }) {
    return MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: InventoryFilterDropdownButton<String>(
              buttonKey: const Key('filter_btn'),
              label: label,
              active: active,
              searchHint: 'Tìm nhà cung cấp',
              selected: selected,
              options: const [
                InventoryFilterOption(title: 'Tất cả', value: null),
                InventoryFilterOption(
                  title: 'Công ty CP Dược thú y Phương Nam',
                  subtitle: 'SP-PN',
                  value: 'pn',
                ),
                InventoryFilterOption(
                  title: 'Royal Canin Việt Nam',
                  subtitle: 'SP-RCV',
                  value: 'rcv',
                ),
              ],
              onSelected: onSelected ?? (_) {},
            ),
          ),
        ),
      ),
    );
  }

  group('InventoryFilterDropdownButton', () {
    testWidgets('filter_dropdown_search_filters_rows', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.tap(find.byKey(const Key('filter_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Royal Canin Việt Nam'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'phuong nam');
      await tester.pumpAndSettle();

      expect(find.text('Công ty CP Dược thú y Phương Nam'), findsOneWidget);
      expect(find.text('Royal Canin Việt Nam'), findsNothing);
    });

    testWidgets('filter_dropdown_selected_has_check', (tester) async {
      await tester.pumpWidget(
        buildSubject(selected: 'pn', active: true, label: 'NCC: Phương Nam'),
      );
      await tester.tap(find.byKey(const Key('filter_btn')));
      await tester.pumpAndSettle();

      expect(
        find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.check),
        findsOneWidget,
      );
    });

    testWidgets('filter_dropdown_keyboard_enter_selects', (tester) async {
      String? picked = 'initial';
      await tester.pumpWidget(buildSubject(onSelected: (v) => picked = v));
      await tester.tap(find.byKey(const Key('filter_btn')));
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(picked, 'pn');
      expect(find.text('Royal Canin Việt Nam'), findsNothing);
    });

    testWidgets('filter_dropdown_escape_closes', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.tap(find.byKey(const Key('filter_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Royal Canin Việt Nam'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Royal Canin Việt Nam'), findsNothing);
    });

    testWidgets('active_button_brand_colors', (tester) async {
      await tester.pumpWidget(
        buildSubject(selected: 'pn', active: true, label: 'NCC: Phương Nam'),
      );
      final colors = VTheme.lightTheme.extension<VColorScheme>()!;
      final container = tester.widget<Container>(
        find.descendant(
          of: find.byKey(const Key('filter_btn')),
          matching: find.byType(Container),
        ),
      );
      final deco = container.decoration! as BoxDecoration;
      expect(deco.color, colors.surfaceBrand);
      expect((deco.border! as Border).top.color, colors.borderBrand);
    });
  });
}
