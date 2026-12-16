import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/presentation/models/shared/sales_sellable_product_vm.dart';
import 'package:erp/features/sales/presentation/widgets/sales_compose_leave_sheet.dart';
import 'package:erp/features/sales/presentation/widgets/sales_order_line_row.dart';
import 'package:erp/features/sales/presentation/widgets/sales_product_unit_sheet.dart';
import 'package:erp/features/sales/presentation/widgets/web/sales_confirm_dialog_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

SalesSellableProductVm _pateProduct() {
  return const SalesSellableProductVm(
    productId: 'p4',
    sku: 'PATE-85',
    displayName: 'Pate cho mèo vị cá ngừ 85g',
    stockQuantity: 120,
    units: [
      SalesProductUnitVm(
        productUnitId: 'u4',
        unitCode: 'LON',
        unitName: 'Lon',
        isDefault: true,
        unitPrice: MoneyDto(amountMinor: 18000, currencyCode: 'VND'),
        floorUnitPrice: MoneyDto(amountMinor: 15000, currencyCode: 'VND'),
        stockQuantity: 120,
      ),
      SalesProductUnitVm(
        productUnitId: 'u5',
        unitCode: 'LOC6',
        unitName: 'Lốc 6 lon',
        unitPrice: MoneyDto(amountMinor: 102000, currencyCode: 'VND'),
        floorUnitPrice: MoneyDto(amountMinor: 90000, currencyCode: 'VND'),
        stockQuantity: 20,
      ),
      SalesProductUnitVm(
        productUnitId: 'u6',
        unitCode: 'THUNG24',
        unitName: 'Thùng 24 lon',
        unitPrice: MoneyDto(amountMinor: 410000, currencyCode: 'VND'),
        floorUnitPrice: MoneyDto(amountMinor: 380000, currencyCode: 'VND'),
        stockQuantity: 5,
      ),
    ],
  );
}

Widget _host(Widget Function(BuildContext context) builder) {
  return MaterialApp(
    theme: VTheme.lightTheme,
    home: Scaffold(body: Builder(builder: builder)),
  );
}

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('leave sheet narrow order and tones', (tester) async {
    _setViewport(tester, const Size(390, 844));

    late BuildContext ctx;
    await tester.pumpWidget(_host((c) {
      ctx = c;
      return const SizedBox.shrink();
    }));

    showSalesComposeLeaveSheet(ctx);
    await tester.pumpAndSettle();

    final save = find.text('Lưu nháp và đóng');
    final cont = find.text('Tiếp tục soạn đơn');
    final discard = find.text('Bỏ thay đổi và đóng');

    expect(tester.getTopLeft(save).dy, lessThan(tester.getTopLeft(cont).dy));
    expect(tester.getTopLeft(cont).dy, lessThan(tester.getTopLeft(discard).dy));

    final colors = ctx.vColors;
    final saveText = tester.widget<Text>(save);
    expect(saveText.style?.color, colors.textBrand);
    final discardText = tester.widget<Text>(discard);
    expect(discardText.style?.color, colors.danger);

    final sheet = find.byKey(const Key('wgt_sg02_leave_sheet'));
    expect(
      find.descendant(
        of: sheet,
        matching: find.byWidgetPredicate(
          (w) => w is VIcon && w.icon == VIcons.chevronRight,
        ),
      ),
      findsNothing,
    );
  });

  testWidgets('leave dialog web 460 and close = null', (tester) async {
    _setViewport(tester, const Size(1280, 800));

    late BuildContext ctx;
    await tester.pumpWidget(_host((c) {
      ctx = c;
      return const SizedBox.shrink();
    }));

    SalesComposeLeaveAction? result = SalesComposeLeaveAction.saveAndClose;
    showSalesComposeLeaveSheet(ctx).then((v) => result = v);
    await tester.pumpAndSettle();

    final frame = tester.widget<SalesConfirmDialogFrame>(
      find.byType(SalesConfirmDialogFrame),
    );
    expect(frame.width, 460);

    await tester.tap(find.byKey(const Key('btn_compose_leave_close')));
    await tester.pumpAndSettle();
    expect(result, isNull);

    showSalesComposeLeaveSheet(ctx).then((v) => result = v);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bỏ thay đổi và đóng'));
    await tester.pumpAndSettle();
    expect(result, SalesComposeLeaveAction.discardAndClose);

    result = SalesComposeLeaveAction.saveAndClose;
    showSalesComposeLeaveSheet(ctx).then((v) => result = v);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(result, isNull);
  });

  testWidgets('unit dialog web shows product and stock', (tester) async {
    _setViewport(tester, const Size(1280, 800));

    late BuildContext ctx;
    await tester.pumpWidget(_host((c) {
      ctx = c;
      return const SizedBox.shrink();
    }));

    SalesProductUnitVm? picked;
    SalesProductUnitSheet.show(ctx, product: _pateProduct())
        .then((v) => picked = v);
    await tester.pumpAndSettle();

    final frame = tester.widget<SalesConfirmDialogFrame>(
      find.byType(SalesConfirmDialogFrame),
    );
    expect(frame.width, 440);
    expect(find.text('Pate cho mèo vị cá ngừ 85g'), findsOneWidget);
    expect(find.text('Tồn 120'), findsOneWidget);
    expect(find.text('18.000đ'), findsOneWidget);

    await tester.tap(find.text('Lốc 6 lon'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_sg03_unit_sheet')), findsOneWidget);
    expect(picked, isNull);

    await tester.tap(find.byKey(const Key('btn_sg03_unit_confirm')));
    await tester.pumpAndSettle();
    expect(picked?.productUnitId, 'u5');
  });

  testWidgets('unit dialog web close / cancel return null', (tester) async {
    _setViewport(tester, const Size(1280, 800));

    late BuildContext ctx;
    await tester.pumpWidget(_host((c) {
      ctx = c;
      return const SizedBox.shrink();
    }));

    SalesProductUnitVm? picked = _pateProduct().units.first;
    SalesProductUnitSheet.show(ctx, product: _pateProduct())
        .then((v) => picked = v);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_sg03_unit_close')));
    await tester.pumpAndSettle();
    expect(picked, isNull);

    picked = _pateProduct().units.first;
    SalesProductUnitSheet.show(ctx, product: _pateProduct())
        .then((v) => picked = v);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_sg03_unit_cancel')));
    await tester.pumpAndSettle();
    expect(picked, isNull);
  });

  testWidgets('unit sheet narrow unchanged', (tester) async {
    _setViewport(tester, const Size(390, 844));

    late BuildContext ctx;
    await tester.pumpWidget(_host((c) {
      ctx = c;
      return const SizedBox.shrink();
    }));

    SalesProductUnitSheet.show(ctx, product: _pateProduct());
    await tester.pumpAndSettle();

    final sheet = find.byKey(const Key('wgt_sg03_unit_sheet'));
    expect(sheet, findsOneWidget);
    final sized = tester.widget<SizedBox>(
      find.ancestor(of: sheet, matching: find.byType(SizedBox)).first,
    );
    expect(sized.height, closeTo(844 / 3, 0.01));
  });

  testWidgets('plus at stock calls onQuantityChanged', (tester) async {
    int? calledWith;
    await tester.pumpWidget(
      _host(
        (_) => SalesOrderLineRow(
          productName: 'Dầu tắm',
          unitPriceLabel: '95.000đ/Chai',
          quantity: 2,
          maxQuantity: 2,
          onQuantityChanged: (next) => calledWith = next,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is VIcon && w.icon == VIcons.add,
      ),
    );
    await tester.pump();
    expect(calledWith, 3);
  });
}
