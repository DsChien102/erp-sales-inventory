import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/presentation/widgets/sales_order_line_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../support/compose_test_harness.dart';

Future<void> _pumpCompose(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  bool startOnHome = false,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(buildComposeRouterApp(startOnHome: startOnHome));
  await tester.pumpAndSettle();
  if (startOnHome) {
    await tester.tap(find.text('OPEN_COMPOSE'));
    await tester.pumpAndSettle();
  }
}

Future<void> _addProduct(
  WidgetTester tester, {
  required String keyword,
  required String productId,
}) async {
  await tester.enterText(
    find.byKey(const Key('input_compose_product_search')),
    keyword,
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('card_compose_suggest_$productId')));
  await tester.pumpAndSettle();
  if (find.byKey(const Key('btn_sg03_unit_confirm')).evaluate().isNotEmpty) {
    await tester.tap(find.byKey(const Key('btn_sg03_unit_confirm')));
    await tester.pumpAndSettle();
  }
}

void main() {
  late ComposeTestHarness harness;

  setUp(() async {
    harness = await ComposeTestHarness.register();
    harness.pricing.previewResponder = ({
      required String storeId,
      String? customerId,
      required String currencyCode,
      required int contextVersion,
      required DateTime effectiveAt,
      required List lines,
    }) async {
      return composeTestPricingPreview(
        storeId: storeId,
        customerId: customerId,
        currencyCode: currencyCode,
        contextVersion: contextVersion,
        effectiveAt: effectiveAt,
        lines: lines.cast(),
      );
    };
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  testWidgets('t0_back_empty_leaves_directly', (tester) async {
    await _pumpCompose(tester, startOnHome: true);

    await tester.tap(find.byKey(const Key('btn_compose_back')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg02_compose_page')), findsNothing);
    expect(find.text('Đơn có thay đổi chưa lưu'), findsNothing);
    expect(find.text('OPEN_COMPOSE'), findsOneWidget);
  });

  testWidgets('t0_back_with_lines_asks', (tester) async {
    await _pumpCompose(tester);
    await _addProduct(tester, keyword: 'amox', productId: 'product-amox');

    await tester.tap(find.byKey(const Key('btn_compose_back')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg02_leave_sheet')), findsOneWidget);
    expect(find.text('Lưu nháp và đóng'), findsOneWidget);
    expect(find.text('Tiếp tục soạn đơn'), findsOneWidget);
    expect(find.text('Bỏ thay đổi và đóng'), findsOneWidget);
  });

  testWidgets('t0_system_back_asks', (tester) async {
    await _pumpCompose(tester, startOnHome: true);
    await _addProduct(tester, keyword: 'amox', productId: 'product-amox');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg02_leave_sheet')), findsOneWidget);
  });

  testWidgets('t0_leave_discard_closes', (tester) async {
    await _pumpCompose(tester, startOnHome: true);
    await _addProduct(tester, keyword: 'amox', productId: 'product-amox');

    await tester.tap(find.byKey(const Key('btn_compose_back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_compose_leave_discard')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg02_compose_page')), findsNothing);
    expect(find.text('OPEN_COMPOSE'), findsOneWidget);
    expect(harness.drafts.saveCalls, isEmpty);
  });

  testWidgets('t0_leave_continue_stays', (tester) async {
    await _pumpCompose(tester);
    await _addProduct(tester, keyword: 'amox', productId: 'product-amox');

    await tester.tap(find.byKey(const Key('btn_compose_back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_compose_leave_continue')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg02_compose_page')), findsOneWidget);
    expect(find.text('Amoxicillin 500mg'), findsOneWidget);
  });

  testWidgets('t0_keypad_sets_quantity', (tester) async {
    await _pumpCompose(tester);
    await _addProduct(tester, keyword: 'amox', productId: 'product-amox');

    await tester.tap(find.text('1').first);
    await tester.pumpAndSettle();
    expect(find.text('Nhập số lượng'), findsOneWidget);

    await tester.tap(find.text('⌫'));
    await tester.pump();
    await tester.tap(find.text('3').last);
    await tester.pump();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('t0_keypad_over_stock_toasts', (tester) async {
    await _pumpCompose(tester);
    await _addProduct(tester, keyword: 'dầu tắm', productId: 'product-shampoo');

    await tester.tap(find.text('1').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('5').last);
    await tester.pump();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.text('Số lượng vượt quá tồn khả dụng'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('t0_swipe_delete_removes_line', (tester) async {
    await _pumpCompose(tester);
    await _addProduct(tester, keyword: 'amox', productId: 'product-amox');

    final row = find.byType(SalesOrderLineRow).first;
    await tester.drag(row, const Offset(-140, 0));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Xóa'));
    await tester.pumpAndSettle();

    expect(find.text('Amoxicillin 500mg'), findsNothing);
    expect(find.text('Chưa có sản phẩm trong đơn'), findsOneWidget);
  });

  testWidgets('t0_swipe_discount_opens_price_sheet', (tester) async {
    await _pumpCompose(tester);
    await _addProduct(tester, keyword: 'amox', productId: 'product-amox');

    final row = find.byType(SalesOrderLineRow).first;
    await tester.drag(row, const Offset(-140, 0));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Chiết khấu'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg02_price_adjust_sheet')), findsOneWidget);
  });

  testWidgets('t0_tap_line_opens_unit_sheet', (tester) async {
    await _pumpCompose(tester);
    await _addProduct(tester, keyword: 'amox', productId: 'product-amox');

    await tester.tap(find.text('Amoxicillin 500mg'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_sg03_unit_sheet')), findsOneWidget);

    final blister = find.byKey(const Key('action_sg03_unit_unit-blister'));
    await tester.ensureVisible(blister);
    await tester.pumpAndSettle();
    await tester.tap(blister);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_sg03_unit_confirm')));
    await tester.pumpAndSettle();

    expect(find.textContaining('13.000'), findsWidgets);
  });

  testWidgets('t0_checkout_blocked_toasts', (tester) async {
    harness.checkout.precheckResult = CheckoutPrecheckDto(
      canFinalize: false,
      blockers: const [
        SalesBlockerDto(
          code: 'PRODUCT_NOT_SELLABLE',
          message: 'Sản phẩm đã ngừng bán. Vui lòng quay lại đơn.',
        ),
      ],
      monetarySummary: const CheckoutMonetarySummaryDto(
        subtotal: MoneyDto(amountMinor: 125000, currencyCode: 'VND'),
        discountTotal: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
        grandTotal: MoneyDto(amountMinor: 125000, currencyCode: 'VND'),
      ),
      receivableRequirement: const ReceivableRequirementDto(
        isRequired: false,
        amount: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
      ),
    );

    await _pumpCompose(tester);
    await _addProduct(tester, keyword: 'amox', productId: 'product-amox');

    await tester.tap(find.byKey(const Key('btn_compose_checkout')));
    await tester.pumpAndSettle();

    expect(
      find.text('Sản phẩm đã ngừng bán. Vui lòng quay lại đơn.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('wgt_sg02_compose_page')), findsOneWidget);
  });

  testWidgets('t0_note_edit_sets_note', (tester) async {
    await _pumpCompose(tester);

    await tester.tap(find.byKey(const Key('btn_compose_order_note')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('input_compose_order_note')),
      'Giao trước 16:00',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_compose_order_note')));
    await tester.pumpAndSettle();

    expect(find.text('Giao trước 16:00'), findsOneWidget);
  });

  testWidgets('t0_customer_buttons_open_pickers', (tester) async {
    await _pumpCompose(tester);

    await tester.tap(find.byKey(const Key('btn_compose_select_customer')));
    await tester.pumpAndSettle();
    expect(find.text('Chọn khách hàng'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_compose_create_customer')));
    await tester.pumpAndSettle();
    expect(find.text('Tạo nhanh khách hàng'), findsOneWidget);
  });
}
