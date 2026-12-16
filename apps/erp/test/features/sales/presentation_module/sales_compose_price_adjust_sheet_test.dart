import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/compose_line_test_data.dart';

final _line = composeTestLine(
  lineId: 'line-1',
  productId: 'product-1',
  productUnitId: 'unit-1',
  productName: 'San pham 1',
  unitLabel: 'Hop',
  quantity: 1,
  baseUnitPrice: composeTestMoney(100000),
  appliedUnitPrice: composeTestMoney(100000),
  listUnitPrice: composeTestMoney(100000),
  floorUnitPrice: composeTestMoney(80000),
);

void main() {
  testWidgets('apply returns normalized unit-price manual intent', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SalesManualPriceDraft? submitted;
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => SalesComposePriceAdjustSheet.show(
                context,
                line: _line,
                canSavePrivatePrice: true,
                onSubmit: (_, draft) async {
                  submitted = draft;
                  return true;
                },
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('chk_save_private_price')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_apply_price_adjust')));
    await tester.pumpAndSettle();

    expect(submitted, isNotNull);
    expect(submitted!.mode, SalesPriceAdjustMode.unitPrice);
    expect(submitted!.acceptedUnitPrice.amountMinor, 100000);
    expect(submitted!.manualUnitPriceMinor, 100000);
    expect(submitted!.saveAsPrivatePrice, isTrue);
  });

  testWidgets('walk-in customer cannot request private-price persistence', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => SalesComposePriceAdjustSheet.show(
                context,
                line: _line,
                canSavePrivatePrice: false,
                onSubmit: (_, _) async => true,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(
      find.text('Lưu ngay làm giá riêng cho khách hàng này.'),
      findsOneWidget,
    );
    expect(find.text('Chọn khách hàng để lưu giá riêng.'), findsOneWidget);
    final sw = tester.widget<VSwitch>(
      find.byKey(const Key('chk_save_private_price')),
    );
    expect(sw.onChanged, isNull);
  });
}
