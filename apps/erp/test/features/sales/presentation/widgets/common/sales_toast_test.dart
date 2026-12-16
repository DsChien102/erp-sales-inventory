import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/presentation/widgets/common/sales_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('toast is 560 wide on wide layout', (tester) async {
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
              onPressed: () => showSalesToast(
                context,
                title: 'Đã xóa đơn nháp',
                message: 'Đơn nháp đã được xóa.',
                type: VToastType.success,
              ),
              child: const Text('SHOW'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('SHOW'));
    await tester.pumpAndSettle();

    // Phần toast nhìn thấy rộng 560 (t5.css:863); VToast tự có lề ngang VSpacing.space4.
    final toastRect = tester.getRect(find.byType(VToast));
    expect(toastRect.width - 2 * VSpacing.space4, 560);
  });

  testWidgets('toast uses VToast.show on narrow layout', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showSalesToast(
                context,
                title: 'Đã xóa đơn nháp',
                message: 'Đơn nháp đã được xóa.',
                type: VToastType.success,
              ),
              child: const Text('SHOW'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('SHOW'));
    await tester.pumpAndSettle();

    final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snackBar.width, isNull);
  });
}
