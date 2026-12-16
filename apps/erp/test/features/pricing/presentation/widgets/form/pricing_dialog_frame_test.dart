import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/presentation/widgets/form/pricing_dialog_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders title, subtitle, 40x40 close button and footer', (
    tester,
  ) async {
    var closed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Center(
            child: PricingDialogFrame(
              title: 'Sửa giá riêng',
              subtitle: 'Công ty TNHH Thú y An Phát',
              width: 640,
              onClose: () => closed = true,
              body: const Text('BODY'),
              footer: const Text('FOOTER'),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Sửa giá riêng'), findsOneWidget);
    expect(find.text('Công ty TNHH Thú y An Phát'), findsOneWidget);
    expect(find.text('BODY'), findsOneWidget);
    expect(find.text('FOOTER'), findsOneWidget);

    final closeBtn = find.bySemanticsLabel('Đóng');
    expect(closeBtn, findsOneWidget);
    expect(tester.getSize(closeBtn), const Size(40, 40));

    await tester.tap(closeBtn);
    expect(closed, isTrue);
  });
}
