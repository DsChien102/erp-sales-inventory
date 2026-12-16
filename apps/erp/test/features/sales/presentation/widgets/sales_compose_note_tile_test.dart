import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/presentation/widgets/sales_compose_order_note_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) {
  return MaterialApp(
    theme: VTheme.lightTheme,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('note row toggles and keeps text', (tester) async {
    String? changed;
    await tester.pumpWidget(
      _host(
        SalesComposeOrderNoteTile(
          note: 'Giao trước 16:00',
          style: SalesComposeNoteStyle.row,
          onChanged: (v) => changed = v,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ghi chú đơn hàng'), findsOneWidget);
    expect(find.text('Giao trước 16:00'), findsOneWidget);
    expect(find.byKey(const Key('input_compose_order_note')), findsNothing);

    await tester.tap(find.byKey(const Key('btn_compose_order_note')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('input_compose_order_note')), findsOneWidget);
    // Mô tả ẩn khi mở (chỉ còn text trong TextField, không còn Text widget ngoài).
    expect(find.text('Giao trước 16:00'), findsOneWidget);

    final rotation = tester.widget<AnimatedRotation>(
      find.byType(AnimatedRotation),
    );
    expect(rotation.turns, 0.25);

    await tester.enterText(
      find.byKey(const Key('input_compose_order_note')),
      'Gọi trước khi giao',
    );
    expect(changed, 'Gọi trước khi giao');
  });

  testWidgets('note panel web', (tester) async {
    await tester.pumpWidget(
      _host(
        SalesComposeOrderNoteTile(
          note: null,
          style: SalesComposeNoteStyle.panel,
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chưa có ghi chú'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.chevronDown),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('btn_compose_order_note')));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.chevronUp),
      findsOneWidget,
    );
    expect(find.byKey(const Key('input_compose_order_note')), findsOneWidget);
  });
}
