import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dropdown.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_test_surface.dart';

void main() {
  testWidgets('dropdown_keys', (tester) async {
    useInventoryTestSurface(const Size(1280, 800));
    final focusNode = FocusNode();
    final controller = TextEditingController(text: 'a');
    String? picked;

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: InventoryDropdownField<String>(
              items: const ['Mục 1', 'Mục 2', 'Mục 3'],
              focusNode: focusNode,
              controller: controller,
              onSelect: (item) => picked = item,
              itemBuilder: (context, item, highlighted, onHover, onTap) {
                return InventoryDropdownRow(
                  highlighted: highlighted,
                  onHover: onHover,
                  onTap: onTap,
                  child: Text(item),
                );
              },
              child: TextField(
                focusNode: focusNode,
                controller: controller,
              ),
            ),
          ),
        ),
      ),
    );

    focusNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Mục 1'), findsOneWidget);
    expect(find.text('Mục 3'), findsOneWidget);

    // Arrow down twice -> index 2 ('Mục 3'), then Enter
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(picked, 'Mục 3');
    expect(find.text('Mục 1'), findsNothing);

    // Re-open with text and hover, then Esc closes
    controller.text = 'b';
    focusNode.requestFocus();
    await tester.pumpAndSettle();
    expect(find.text('Mục 2'), findsOneWidget);

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(find.text('Mục 2')));
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Mục 2'), findsNothing);
  });

  testWidgets('dropdown_open_above', (tester) async {
    useInventoryTestSurface(const Size(1280, 800));
    final focusNode = FocusNode();
    final controller = TextEditingController(text: 'a');

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: 400,
                child: InventoryDropdownField<String>(
                  items: const ['Bravecto chó 10–20kg'],
                  focusNode: focusNode,
                  controller: controller,
                  openAbove: true,
                  verticalGap: 4,
                  onSelect: (_) {},
                  itemBuilder: (context, item, highlighted, onHover, onTap) {
                    return InventoryDropdownRow(
                      highlighted: highlighted,
                      onHover: onHover,
                      onTap: onTap,
                      child: Text(item),
                    );
                  },
                  child: TextField(
                    key: const Key('dd_input'),
                    focusNode: focusNode,
                    controller: controller,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    focusNode.requestFocus();
    await tester.pumpAndSettle();

    final inputRect = tester.getRect(find.byKey(const Key('dd_input')));
    final panelRect = tester.getRect(find.byType(InventoryDropdownPanel));
    expect(panelRect.bottom, closeTo(inputRect.top - 4, 0.5));
  });
}
