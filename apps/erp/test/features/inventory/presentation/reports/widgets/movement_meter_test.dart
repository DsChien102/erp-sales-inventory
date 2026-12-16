import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/movement_meter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(body: Center(child: SizedBox(width: 300, child: child))),
    );

void main() {
  testWidgets('meter_renders_custom_paint_with_correct_height', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const MovementMeter(keep: 0.81, isOut: true),
      ),
    );

    final paint = find.descendant(
      of: find.byType(MovementMeter),
      matching: find.byType(CustomPaint),
    );
    expect(paint, findsOneWidget);
    expect(tester.getSize(paint).height, 10);
    expect(tester.getSize(paint).width, 300);
  });

  testWidgets('meter_in_state_uses_success_color', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const MovementMeter(keep: 0.65, isOut: false),
      ),
    );

    final widget = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(MovementMeter),
        matching: find.byType(CustomPaint),
      ),
    );
    final ctx = tester.element(find.byType(MovementMeter));
    final painter = widget.painter! as MovementMeterPainter;
    expect(painter.keep, closeTo(0.65, 0.001));
    expect(painter.stripeColor, ctx.vColors.success);
  });
}
