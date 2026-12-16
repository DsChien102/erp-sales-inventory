import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/presentation/widgets/web/einvoice_steps.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(EInvoiceStep step) => MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(body: SizedBox(width: 480, child: step)),
    );

void main() {
  const subtitle = Text('Gửi qua email · mở sau khi phát hành');

  testWidgets('badge trailing aligns to top of step (t5.css:120 align-self flex-start)', (tester) async {
    await tester.pumpWidget(_host(const EInvoiceStep(
      dotState: EInvoiceStepDotState.locked,
      title: 'Gửi hóa đơn',
      subtitle: subtitle,
      trailing: SizedBox(key: Key('trail'), width: 60, height: 22),
      trailingAlignTop: true,
    )));
    final trailTop = tester.getTopLeft(find.byKey(const Key('trail'))).dy;
    final titleTop = tester.getTopLeft(find.text('Gửi hóa đơn')).dy;
    expect(trailTop, closeTo(titleTop, 0.5));
  });

  testWidgets('button trailing stays vertically centered by default', (tester) async {
    await tester.pumpWidget(_host(const EInvoiceStep(
      dotState: EInvoiceStepDotState.current,
      number: 2,
      title: 'Phát hành hóa đơn điện tử',
      subtitle: subtitle,
      trailing: SizedBox(key: Key('trail'), width: 60, height: 40),
    )));
    final trail = tester.getCenter(find.byKey(const Key('trail'))).dy;
    final row = tester.getCenter(find.byType(EInvoiceStep)).dy;
    expect(trail, closeTo(row, 0.5));
  });
}
