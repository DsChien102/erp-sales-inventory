import 'dart:ui';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/presentation/widgets/web/sales_web_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('page head shows back, title, subtitle, action', (tester) async {
    var backed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: SalesWebPageHead(
            title: 'Đơn nháp',
            subtitle: '4 đơn nháp',
            backKey: const Key('btn_back'),
            onBack: () => backed = true,
            action: const Text('Tạo đơn mới'),
          ),
        ),
      ),
    );
    expect(find.text('Đơn nháp'), findsOneWidget);
    expect(find.text('4 đơn nháp'), findsOneWidget);
    expect(find.text('Tạo đơn mới'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_back')));
    expect(backed, isTrue);
  });

  testWidgets('tabs hide count when null and mark selected', (tester) async {
    var selected = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SalesWebTabs(
              tabs: const [
                SalesWebTab(label: 'Đơn của tôi', count: 4),
                SalesWebTab(label: 'Tất cả đơn nháp'),
              ],
              selected: selected,
              onSelected: (i) => setState(() => selected = i),
            ),
          ),
        ),
      ),
    );

    expect(find.text('4'), findsOneWidget);
    expect(find.text('Tất cả đơn nháp'), findsOneWidget);

    final handle = tester.ensureSemantics();
    final tab0 = tester.getSemantics(find.text('Đơn của tôi'));
    expect(tab0.flagsCollection.isSelected, Tristate.isTrue);
    await tester.tap(find.text('Tất cả đơn nháp'));
    await tester.pump();
    final tab1 = tester.getSemantics(find.text('Tất cả đơn nháp'));
    expect(tab1.flagsCollection.isSelected, Tristate.isTrue);
    handle.dispose();
  });

  testWidgets('row reports hovered on mouse enter and focus', (tester) async {
    var hoveredSeen = false;
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: SalesWebTableRow(
            onOpen: () => opened++,
            cells: (hovered) {
              hoveredSeen = hovered;
              return [
                SalesWebCell(
                  flexWidth: 240,
                  child: Text(hovered ? 'HOVERED' : 'IDLE'),
                ),
              ];
            },
          ),
        ),
      ),
    );

    expect(find.text('IDLE'), findsOneWidget);
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(find.byType(SalesWebTableRow)));
    await tester.pump();
    expect(hoveredSeen, isTrue);
    expect(find.text('HOVERED'), findsOneWidget);

    await gesture.moveTo(const Offset(0, 600));
    await tester.pump();
    expect(find.text('IDLE'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(find.text('HOVERED'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(opened, 1);
  });
}
