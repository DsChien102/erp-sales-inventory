import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/presentation/models/shared/sales_sellable_product_vm.dart';
import 'package:erp/features/sales/presentation/widgets/return_exchange/sales_exchange_search_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

SalesProductSelection _item(String id, String name, {int? stock = 3}) =>
    SalesProductSelection(
      productId: 'p-$id',
      productUnitId: id,
      productName: name,
      sku: 'SKU-$id',
      unitLabel: 'Tuýp',
      unitPrice: const MoneyDto(amountMinor: 148000, currencyCode: 'VND'),
      stockQuantity: stock,
    );

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: SizedBox(width: 500, child: child),
    ),
  ),
);

void main() {
  testWidgets('menu opens on focus and lists results', (tester) async {
    await tester.pumpWidget(
      _wrap(
        SalesExchangeSearchMenu(
          enabled: true,
          searchProducts: (_) async => [
            _item('u1', 'Frontline Plus cho chó 10–20kg', stock: 3),
            _item('u2', 'Thức ăn hạt cho chó con 1,5kg', stock: 15),
          ],
          onSelected: (_) {},
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('input_exchange_product_search')));
    await tester.pumpAndSettle();

    expect(find.text('Chạm sản phẩm để thêm vào phiếu.'), findsOneWidget);
    expect(find.text('Frontline Plus cho chó 10–20kg'), findsOneWidget);
    expect(find.text('Còn 3'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
  });

  testWidgets('tap result adds, closes and clears', (tester) async {
    SalesProductSelection? picked;
    await tester.pumpWidget(
      _wrap(
        SalesExchangeSearchMenu(
          enabled: true,
          searchProducts: (_) async => [
            _item('u1', 'Frontline Plus cho chó 10–20kg', stock: 3),
          ],
          onSelected: (item) => picked = item,
        ),
      ),
    );

    final searchField = find.byKey(const Key('input_exchange_product_search'));
    await tester.tap(searchField);
    await tester.pumpAndSettle();
    await tester.enterText(searchField, 'front');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_select_exchange_u1')));
    await tester.pumpAndSettle();

    expect(picked?.productUnitId, 'u1');
    expect(find.text('Chạm sản phẩm để thêm vào phiếu.'), findsNothing);
    final field = tester.widget<TextField>(
      find.descendant(of: searchField, matching: find.byType(TextField)),
    );
    expect(field.controller?.text, isEmpty);
  });

  testWidgets('disabled when no return line', (tester) async {
    var called = false;
    await tester.pumpWidget(
      _wrap(
        SalesExchangeSearchMenu(
          enabled: false,
          searchProducts: (_) async {
            called = true;
            return const [];
          },
          onSelected: (_) {},
        ),
      ),
    );

    await tester.tap(
      find.byKey(const Key('input_exchange_product_search')),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();

    expect(called, isFalse);
    expect(find.text('Chạm sản phẩm để thêm vào phiếu.'), findsNothing);
  });
}
