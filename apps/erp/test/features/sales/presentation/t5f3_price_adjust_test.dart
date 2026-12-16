import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/t5f2_sample_compose.dart';

final _pateLine = t5f2Line(
  id: 'l2',
  name: 'Pate cho mèo vị cá ngừ 85g',
  unit: 'Lon',
  price: 16000,
  list: 18000,
  qty: 6,
  stock: 120,
  floor: 15000,
  special: true,
);

final _listLine = t5f2Line(
  id: 'l1',
  name: 'Amoxicillin 500mg',
  unit: 'Hộp',
  price: 125000,
  list: 125000,
  qty: 2,
  stock: 42,
  floor: 98000,
  special: false,
);

SalesComposeLineVm _lineWithoutFloor() => SalesComposeLineVm.composed(
      identity: const ComposeLineIdentity(
        lineId: 'l-nofloor',
        productId: 'p-1',
        productUnitId: 'u-1',
        productName: 'Thuốc A',
        unitLabel: 'Hộp',
        catalogUnitPrice: MoneyDto(amountMinor: 100000, currencyCode: 'VND'),
      ),
      input: const ComposeLineUserInput(quantity: 1),
      pricing: const ComposeLinePricingReady(
        contextVersion: 1,
        amounts: ComposePricedAmounts(
          listUnitPrice: MoneyDto(amountMinor: 100000, currencyCode: 'VND'),
          appliedUnitPrice: MoneyDto(amountMinor: 100000, currencyCode: 'VND'),
          unitDiscount: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
          lineTotal: MoneyDto(amountMinor: 100000, currencyCode: 'VND'),
          floorUnitPrice: null,
        ),
        meta: ComposePricingMeta(sourceCode: 'LIST'),
      ),
    );

Widget _host({
  required SalesComposeLineVm line,
  required bool canSavePrivatePrice,
  required Future<bool> Function(BuildContext sheetContext, SalesManualPriceDraft draft)
      onSubmit,
}) {
  return MaterialApp(
    theme: VTheme.lightTheme,
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => SalesComposePriceAdjustSheet.show(
            context,
            line: line,
            canSavePrivatePrice: canSavePrivatePrice,
            onSubmit: onSubmit,
          ),
          child: const Text('OPEN_PRICE'),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('private line shows private price and hint, list line does not', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(
        line: _pateLine,
        canSavePrivatePrice: true,
        onSubmit: (_, _) async => true,
      ),
    );
    await tester.tap(find.text('OPEN_PRICE'));
    await tester.pumpAndSettle();

    expect(find.text('Giá riêng áp dụng'), findsOneWidget);
    expect(
      find.textContaining('Dòng đang dùng giá riêng'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('btn_price_adjust_cancel')));
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      _host(
        line: _listLine,
        canSavePrivatePrice: true,
        onSubmit: (_, _) async => true,
      ),
    );
    await tester.tap(find.text('OPEN_PRICE'));
    await tester.pumpAndSettle();

    expect(find.text('Giá riêng áp dụng'), findsNothing);
    expect(find.textContaining('Dòng đang dùng giá riêng'), findsNothing);
  });

  testWidgets('floor hidden when null', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(
        line: _lineWithoutFloor(),
        canSavePrivatePrice: true,
        onSubmit: (_, _) async => true,
      ),
    );
    await tester.tap(find.text('OPEN_PRICE'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Giá sàn hiện tại'), findsNothing);
  });

  testWidgets('percent 12,5 submits basisPoints 1250 and accepted price', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SalesManualPriceDraft? submitted;
    await tester.pumpWidget(
      _host(
        line: _pateLine,
        canSavePrivatePrice: true,
        onSubmit: (_, draft) async {
          submitted = draft;
          return true;
        },
      ),
    );
    await tester.tap(find.text('OPEN_PRICE'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Giảm %'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('input_price_adjust_value')),
      '12,5',
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('btn_apply_price_adjust')));
    await tester.pumpAndSettle();

    expect(submitted, isNotNull);
    expect(submitted!.manualDiscountBasisPoints, 1250);
    expect(submitted!.acceptedUnitPrice.amountMinor, 15750);
  });

  testWidgets('amount above list shows inline error and does not submit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    var called = false;
    await tester.pumpWidget(
      _host(
        line: _pateLine,
        canSavePrivatePrice: true,
        onSubmit: (_, _) async {
          called = true;
          return true;
        },
      ),
    );
    await tester.tap(find.text('OPEN_PRICE'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Giảm tiền'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('input_price_adjust_value')),
      '20000',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_apply_price_adjust')));
    await tester.pumpAndSettle();

    expect(called, isFalse);
    expect(find.text('Vui lòng nhập giá trị hợp lệ.'), findsOneWidget);
  });

  testWidgets('invalid shows inline error', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(
        line: _pateLine,
        canSavePrivatePrice: true,
        onSubmit: (_, _) async => true,
      ),
    );
    await tester.tap(find.text('OPEN_PRICE'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Giảm %'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('input_price_adjust_value')),
      '101',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_apply_price_adjust')));
    await tester.pumpAndSettle();

    expect(find.text('Vui lòng nhập giá trị hợp lệ.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('input_price_adjust_value')),
      '10',
    );
    await tester.pump();
    expect(find.text('Vui lòng nhập giá trị hợp lệ.'), findsNothing);
  });

  testWidgets('cancelled confirm keeps dialog and typed value', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(
        line: _pateLine,
        canSavePrivatePrice: true,
        onSubmit: (sheetContext, _) async {
          return SalesComposePriceAdjustSheet.confirmBelowFloor(sheetContext);
        },
      ),
    );
    await tester.tap(find.text('OPEN_PRICE'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('input_price_adjust_value')),
      '14000',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_apply_price_adjust')));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Xác nhận giá dưới sàn?'), findsOneWidget);
    await tester.tap(find.text('Quay lại'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg02_price_adjust_sheet')), findsOneWidget);
    final field = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('input_price_adjust_value')),
        matching: find.byType(TextField),
      ),
    );
    expect(field.controller?.text, contains('14'));
  });

  testWidgets('submit twice calls onSubmit once and blocks dismiss', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    var submitCount = 0;
    final pending = Completer<bool>();
    await tester.pumpWidget(
      _host(
        line: _pateLine,
        canSavePrivatePrice: true,
        onSubmit: (_, _) {
          submitCount++;
          return pending.future;
        },
      ),
    );
    await tester.tap(find.text('OPEN_PRICE'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_apply_price_adjust')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_apply_price_adjust')));
    await tester.pump();

    expect(submitCount, 1);

    await tester.tapAt(const Offset(20, 20));
    await tester.pump();
    await tester.drag(find.text('Điều chỉnh giá'), const Offset(0, 300));
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();

    expect(find.byKey(const Key('wgt_sg02_price_adjust_sheet')), findsOneWidget);

    pending.complete(true);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_sg02_price_adjust_sheet')), findsNothing);
  });

  testWidgets('wide enter key applies', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    var called = false;
    await tester.pumpWidget(
      _host(
        line: _pateLine,
        canSavePrivatePrice: true,
        onSubmit: (_, _) async {
          called = true;
          return true;
        },
      ),
    );
    await tester.tap(find.text('OPEN_PRICE'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('input_price_adjust_value')));
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(called, isTrue);
  });

  testWidgets('wide overflow 1024x600 none', (tester) async {
    tester.view.physicalSize = const Size(1024, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(
        line: _pateLine,
        canSavePrivatePrice: true,
        onSubmit: (_, _) async => true,
      ),
    );
    await tester.tap(find.text('OPEN_PRICE'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('btn_apply_price_adjust')), findsOneWidget);
  });
}
