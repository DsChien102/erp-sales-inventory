import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/presentation/widgets/web/sales_confirm_dialog_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('confirm dialog is 480 wide over root navigator', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                showSalesConfirmDialog<void>(
                  context,
                  semanticLabel: 'Xóa đơn nháp',
                  builder: (_) => const SalesConfirmDialogFrame(
                    title: 'Xóa đơn nháp?',
                    body: Text('Nội dung'),
                    actions: [Text('Quay lại')],
                  ),
                );
              },
              child: const Text('OPEN'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(SalesConfirmDialogFrame)).width, 480);
  });
}
