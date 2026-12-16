import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/logic/price_rule_list_filters.dart';
import 'package:erp/features/pricing/presentation/widgets/filter/price_rule_sort_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void setSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('wide: right aligned under button, 7 items, check on selected', (
    tester,
  ) async {
    setSize(tester, const Size(1280, 800));
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 160, right: 53),
              child: PriceRuleSortMenu(
                selected: PriceRuleSortOption.updatedAtDesc,
                onSelected: (_) {},
                style: PriceRuleSortMenuStyle.wide,
                builder: (context, controller) => InkWell(
                  key: const Key('btn_price_rule_sort'),
                  onTap: () => controller.isOpen
                      ? controller.close()
                      : controller.open(),
                  child: const SizedBox(
                    width: 220,
                    height: 40,
                    child: Center(child: Text('Sắp xếp: Cập nhật gần nhất')),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final btnRect = tester.getRect(find.byKey(const Key('btn_price_rule_sort')));
    await tester.tap(find.byKey(const Key('btn_price_rule_sort')));
    await tester.pumpAndSettle();

    expect(find.text('Sắp xếp danh sách'), findsOneWidget);
    for (final opt in PriceRuleSortOption.values) {
      expect(find.byKey(ValueKey('price_rule_sort_${opt.name}')), findsOneWidget);
    }

    final menuRect = tester.getRect(
      find.byKey(const Key('price_rule_sort_menu')),
    );
    expect(menuRect.width, closeTo(300, 1.0));
    expect(menuRect.right, closeTo(btnRect.right, 1.0));
    expect(menuRect.top, closeTo(btnRect.bottom + 7, 1.0));

    final selectedItem = find.byKey(
      const ValueKey('price_rule_sort_updatedAtDesc'),
    );
    expect(
      find.descendant(
        of: selectedItem,
        matching: find.byWidgetPredicate(
          (w) => w is VIcon && w.icon == VIcons.check,
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('narrow: 4 groups, cap, warning icon', (tester) async {
    setSize(tester, const Size(390, 844));
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topRight,
            child: Padding(
              // Nút sát lề phải 8 của hàng meta (t4.css:825) như trang thật.
              padding: const EdgeInsets.only(top: 234, right: 8),
              child: PriceRuleSortMenu(
                selected: PriceRuleSortOption.updatedAtDesc,
                onSelected: (_) {},
                style: PriceRuleSortMenuStyle.narrow,
                builder: (context, controller) => InkWell(
                  key: const Key('btn_price_rule_sort'),
                  onTap: () => controller.isOpen
                      ? controller.close()
                      : controller.open(),
                  child: const SizedBox(
                    width: 150,
                    height: 36,
                    child: Center(child: Text('Cập nhật gần nhất')),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('btn_price_rule_sort')));
    await tester.pumpAndSettle();

    expect(find.text('Sắp xếp theo'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('price_rule_sort_menu')),
        matching: find.byType(Divider),
      ),
      findsNWidgets(3),
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('price_rule_sort_warningsFirst')),
        matching: find.byWidgetPredicate(
          (w) => w is VIcon && w.icon == VIcons.warning,
        ),
      ),
      findsOneWidget,
    );

    final menuRect = tester.getRect(
      find.byKey(const Key('price_rule_sort_menu')),
    );
    expect(menuRect.right, closeTo(374, 2.0));
  });

  testWidgets('tap applies and closes', (tester) async {
    setSize(tester, const Size(1280, 800));
    PriceRuleSortOption? picked;

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topRight,
            child: PriceRuleSortMenu(
              selected: PriceRuleSortOption.updatedAtDesc,
              onSelected: (v) => picked = v,
              style: PriceRuleSortMenuStyle.wide,
              builder: (context, controller) => InkWell(
                key: const Key('btn_price_rule_sort'),
                onTap: controller.open,
                child: const SizedBox(
                  width: 200,
                  height: 40,
                  child: Text('Sắp xếp'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('btn_price_rule_sort')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Giá riêng cao → thấp'));
    await tester.pumpAndSettle();

    expect(picked, PriceRuleSortOption.priceDesc);
    expect(find.byKey(const Key('price_rule_sort_menu')), findsNothing);
  });

  testWidgets('esc and outside tap close without select', (tester) async {
    setSize(tester, const Size(1280, 800));
    PriceRuleSortOption? picked;
    var rowTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: PriceRuleSortMenu(
                  selected: PriceRuleSortOption.updatedAtDesc,
                  onSelected: (v) => picked = v,
                  style: PriceRuleSortMenuStyle.wide,
                  builder: (context, controller) => InkWell(
                    key: const Key('btn_price_rule_sort'),
                    onTap: controller.open,
                    child: const SizedBox(
                      width: 200,
                      height: 40,
                      child: Text('Sắp xếp'),
                    ),
                  ),
                ),
              ),
              GestureDetector(
                key: const Key('underneath_row'),
                onTap: () => rowTapped = true,
                child: const SizedBox(
                  width: 400,
                  height: 100,
                  child: Text('Dòng phía dưới'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    // Esc closes without selecting.
    await tester.tap(find.byKey(const Key('btn_price_rule_sort')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('price_rule_sort_menu')), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('price_rule_sort_menu')), findsNothing);
    expect(picked, isNull);

    // Reopen and tap outside: closes menu and consumes tap (underneath row not opened).
    await tester.tap(find.byKey(const Key('btn_price_rule_sort')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('price_rule_sort_menu')), findsOneWidget);

    await tester.tap(find.byKey(const Key('underneath_row')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('price_rule_sort_menu')), findsNothing);
    expect(picked, isNull);
    expect(rowTapped, isFalse);
  });

  testWidgets('narrow text scale 2.0 no overflow', (tester) async {
    setSize(tester, const Size(390, 844));
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(2.0),
          ),
          child: child!,
        ),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 120, right: 16),
              child: PriceRuleSortMenu(
                selected: PriceRuleSortOption.warningsFirst,
                onSelected: (_) {},
                style: PriceRuleSortMenuStyle.narrow,
                builder: (context, controller) => InkWell(
                  key: const Key('btn_price_rule_sort'),
                  onTap: controller.open,
                  child: const SizedBox(
                    width: 150,
                    height: 36,
                    child: Text('Sắp xếp'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('btn_price_rule_sort')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('price_rule_sort_menu')), findsOneWidget);
  });
}
