import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/catalog/presentation/widgets/catalog_confirm_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> open(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showCatalogConfirmSheet<bool>(
                context,
                title: 'Tắt đơn vị này?',
                child: const Text('Nội dung'),
              ),
              child: const Text('mở'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
  }

  testWidgets('390 → BottomSheet', (tester) async {
    await open(tester, 390);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(VSheetDialog), findsNothing);
    expect(find.text('Nội dung'), findsOneWidget);
  });

  for (final w in [900.0, 1280.0]) {
    testWidgets('$w → VSheetDialog', (tester) async {
      await open(tester, w);
      expect(find.byType(VSheetDialog), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Tắt đơn vị này?'), findsOneWidget);
    });
  }
}
