import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:erp/features/sales/presentation/widgets/compose/sales_compose_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/compose/sales_compose_wide.dart';
import 'package:erp/features/sales/presentation/widgets/web/sales_confirm_dialog_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../support/compose_test_harness.dart';

SalesComposeLineVm _line({
  required String id,
  required String name,
  required String unit,
  required int price,
  required int list,
  required int qty,
  required int stock,
}) {
  return SalesComposeLineVm.composed(
    identity: ComposeLineIdentity(
      lineId: id,
      productId: 'p-$id',
      productUnitId: 'u-$id',
      productName: name,
      unitLabel: unit,
      catalogUnitPrice: MoneyDto(amountMinor: list, currencyCode: 'VND'),
    ),
    input: ComposeLineUserInput(quantity: qty),
    pricing: ComposeLinePricingReady(
      contextVersion: 1,
      amounts: ComposePricedAmounts(
        listUnitPrice: MoneyDto(amountMinor: list, currencyCode: 'VND'),
        appliedUnitPrice: MoneyDto(amountMinor: price, currencyCode: 'VND'),
        unitDiscount: MoneyDto(amountMinor: list - price, currencyCode: 'VND'),
        lineTotal: MoneyDto(amountMinor: price * qty, currencyCode: 'VND'),
        floorUnitPrice: const MoneyDto(amountMinor: 10000, currencyCode: 'VND'),
      ),
      meta: ComposePricingMeta(
        sourceCode: price < list ? 'CUSTOMER_PRICE' : 'LIST',
      ),
    ),
    stock: ComposeLineStockHint(availableQuantity: stock),
  );
}

List<SalesComposeLineVm> _protoLines() => [
      _line(
        id: 'l1',
        name: 'Amoxicillin 500mg',
        unit: 'Hộp',
        price: 125000,
        list: 125000,
        qty: 2,
        stock: 42,
      ),
      _line(
        id: 'l2',
        name: 'Pate cho mèo vị cá ngừ 85g',
        unit: 'Lon',
        price: 16000,
        list: 18000,
        qty: 6,
        stock: 120,
      ),
      _line(
        id: 'l3',
        name: 'Dầu tắm trị ve rận cho chó mèo 250ml',
        unit: 'Chai',
        price: 95000,
        list: 95000,
        qty: 1,
        stock: 2,
      ),
    ];

const _hung = SalesComposeCustomerVm(
  partnerId: 'c1',
  displayName: 'Nguyễn Văn Hùng',
  phone: '0912345678',
);

const _orgNoTax = SalesComposeCustomerVm(
  partnerId: 'c-org',
  displayName: 'Công ty CP Dược Thú y Sài Gòn',
  isOrganization: true,
);

SalesComposeState _state({
  SalesComposeCustomerVm customer = _hung,
  List<SalesComposeLineVm>? lines,
}) {
  return SalesComposeLoaded(
    draftId: SalesComposeDraftRef.newDraft,
    customer: customer,
    lines: lines ?? _protoLines(),
  );
}

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _wrapWide(
  SalesComposeState state, {
  int? draftCount = 4,
  ValueChanged<SalesComposeLineVm>? onDiscount,
  ValueChanged<String>? onDeleteLine,
  ValueChanged<SalesComposeLineVm>? onChangeUnit,
  String? Function(String lineId, int quantity)? onQuantityChanged,
  double textScale = 1.0,
}) {
  return MaterialApp(
    theme: VTheme.lightTheme,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
      ),
      child: child!,
    ),
    home: Scaffold(
      body: SalesComposeWide(
        state: state,
        draftCount: draftCount,
        onBack: () {},
        onOpenDrafts: () {},
        onSelectCustomer: () {},
        onCreateCustomer: () {},
        onSelectProduct: (_) {},
        onQuantityChanged: onQuantityChanged ?? (_, _) => null,
        onDiscount: onDiscount ?? (_) {},
        onDeleteLine: onDeleteLine ?? (_) {},
        onChangeUnit: onChangeUnit ?? (_) {},
        onStockExceeded: () {},
        onNoteChanged: (_) {},
        onSaveDraft: () {},
        onCheckout: () {},
        searchProducts: (_, {limit = 4}) async => const [],
        resolveBarcode: (_) async => const [],
      ),
    ),
  );
}

void main() {
  tearDown(() async {
    await GetIt.instance.reset();
  });

  testWidgets('head and drafts ghost button', (tester) async {
    _setViewport(tester, const Size(1280, 800));
    await tester.pumpWidget(_wrapWide(_state(), draftCount: 4));
    await tester.pumpAndSettle();

    final title = tester.widget<Text>(find.text('Tạo đơn hàng'));
    expect(title.style?.fontSize, 24);
    expect(find.text('Đơn nháp (4)'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.fileText),
      findsOneWidget,
    );

    await tester.pumpWidget(_wrapWide(_state(), draftCount: null));
    await tester.pump();
    final sk = find.byKey(const Key('btn_compose_open_drafts_loading'));
    expect(sk, findsOneWidget);
    expect(tester.getSize(sk), const Size(132, 40));
  });

  testWidgets('table cells', (tester) async {
    _setViewport(tester, const Size(1280, 800));
    await tester.pumpWidget(_wrapWide(_state()));
    await tester.pumpAndSettle();

    expect(find.text('Sản phẩm'), findsOneWidget);
    expect(find.text('Đơn giá'), findsOneWidget);
    expect(find.text('Số lượng'), findsOneWidget);
    expect(find.text('Thành tiền'), findsOneWidget);

    expect(find.text('16.000đ'), findsOneWidget);
    final strike = tester.widget<Text>(find.text('18.000đ'));
    expect(strike.style?.decoration, TextDecoration.lineThrough);
    expect(find.text('/Lon'), findsOneWidget);
    expect(find.text('96.000đ'), findsOneWidget);

    // Amoxicillin không giảm giá → không gạch
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Text &&
            w.data == '125.000đ' &&
            w.style?.decoration == TextDecoration.lineThrough,
      ),
      findsNothing,
    );
  });

  testWidgets('row actions visible and work', (tester) async {
    _setViewport(tester, const Size(1280, 800));
    SalesComposeLineVm? discounted;
    String? deleted;
    await tester.pumpWidget(
      _wrapWide(
        _state(),
        onDiscount: (l) => discounted = l,
        onDeleteLine: (id) => deleted = id,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_compose_line_discount_l2')));
    await tester.pump();
    expect(discounted?.identity.lineId, 'l2');

    await tester.tap(find.byKey(const Key('btn_compose_line_delete_l1')));
    await tester.pump();
    expect(deleted, 'l1');
  });

  testWidgets('product cell opens unit change', (tester) async {
    _setViewport(tester, const Size(1280, 800));
    SalesComposeLineVm? changed;
    await tester.pumpWidget(
      _wrapWide(_state(), onChangeUnit: (l) => changed = l),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pate cho mèo vị cá ngừ 85g'));
    await tester.pump();
    expect(changed?.identity.lineId, 'l2');
  });

  testWidgets('qty field commit rules', (tester) async {
    _setViewport(tester, const Size(1280, 800));
    final calls = <(String, int)>[];
    await tester.pumpWidget(
      _wrapWide(
        _state(),
        onQuantityChanged: (lineId, qty) {
          calls.add((lineId, qty));
          return null;
        },
      ),
    );
    await tester.pumpAndSettle();

    final field = find.byKey(const Key('input_compose_qty_l1'));
    await tester.enterText(field, '3');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(calls, [('l1', 3)]);

    calls.clear();
    await tester.enterText(field, '');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(calls, isEmpty);
    expect(
      tester.widget<TextField>(field).controller?.text,
      '2',
    );

    await tester.enterText(field, '0');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(calls, isEmpty);

    await tester.enterText(field, '99');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(calls, isEmpty);
    expect(tester.widget<TextField>(field).controller?.text, '2');
  });

  testWidgets('qty over stock reverts with toast', (tester) async {
    _setViewport(tester, const Size(1280, 800));
    final harness = await ComposeTestHarness.register();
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

    await tester.pumpWidget(buildComposeRouterApp());
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('input_compose_product_search')),
      'dầu tắm',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('card_compose_suggest_product-shampoo')));
    await tester.pumpAndSettle();

    final field = find.byType(TextField).last;
    await tester.enterText(field, '5');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('Số lượng vượt quá tồn khả dụng'), findsOneWidget);
    expect(tester.widget<TextField>(field).controller?.text, '1');
  });

  testWidgets('side panel summary', (tester) async {
    _setViewport(tester, const Size(1280, 800));
    await tester.pumpWidget(_wrapWide(_state()));
    await tester.pumpAndSettle();

    expect(find.text('Khách phải trả'), findsOneWidget);
    final due = tester.widget<Text>(find.text('441.000đ'));
    expect(due.style?.fontSize, 24);

    final pay = find.byKey(const Key('btn_compose_checkout'));
    final save = find.byKey(const Key('btn_compose_save_draft'));
    expect(tester.getSize(pay).height, 52);
    expect(tester.getSize(save).height, 44);
    expect(tester.getTopLeft(pay).dy, lessThan(tester.getTopLeft(save).dy));

    final summaryCard = find.byKey(const Key('card_compose_payment_summary'));
    expect(
      find.descendant(of: summaryCard, matching: find.text('Thành tiền')),
      findsNothing,
    );
  });

  testWidgets('org banner on web', (tester) async {
    _setViewport(tester, const Size(1280, 800));
    await tester.pumpWidget(_wrapWide(_state(customer: _orgNoTax)));
    await tester.pumpAndSettle();

    expect(find.byType(VBanner), findsOneWidget);
    expect(find.text('Khách tổ chức chưa có mã số thuế'), findsOneWidget);
  });

  testWidgets('empty cart', (tester) async {
    _setViewport(tester, const Size(1280, 800));
    await tester.pumpWidget(_wrapWide(_state(lines: const [])));
    await tester.pumpAndSettle();

    expect(find.text('Chưa có sản phẩm trong đơn'), findsOneWidget);
    expect(
      find.text('Tìm theo tên, SKU hoặc quét barcode bằng máy quét.'),
      findsOneWidget,
    );
    expect(
      tester.widget<VButton>(find.byKey(const Key('btn_compose_checkout'))).onPressed,
      isNull,
    );
    expect(
      tester.widget<VButton>(find.byKey(const Key('btn_compose_save_draft'))).onPressed,
      isNull,
    );
  });

  testWidgets('1180, 1024 and 840', (tester) async {
    _setViewport(tester, const Size(1180, 800));
    await tester.pumpWidget(_wrapWide(_state()));
    await tester.pumpAndSettle();
    expect(find.text('Thành tiền'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('compose_side_panel'))).width,
      320,
    );

    _setViewport(tester, const Size(1024, 800));
    await tester.pumpWidget(_wrapWide(_state()));
    await tester.pumpAndSettle();
    expect(find.text('Thành tiền'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_wrapWide(_state(), textScale: 1.3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    _setViewport(tester, const Size(1280, 800));
    await tester.pumpWidget(_wrapWide(_state(), textScale: 1.3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    _setViewport(tester, const Size(840, 800));
    final harness = await ComposeTestHarness.register();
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
    await tester.pumpWidget(buildComposeRouterApp());
    await tester.pumpAndSettle();
    expect(find.byType(SalesComposeWide), findsNothing);
    expect(find.byType(SalesComposeNarrow), findsOneWidget);
  });

  testWidgets('leave and unit use dialogs on web', (tester) async {
    _setViewport(tester, const Size(1280, 800));
    final harness = await ComposeTestHarness.register();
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

    await tester.pumpWidget(buildComposeRouterApp());
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('input_compose_product_search')),
      'amox',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('card_compose_suggest_product-amox')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_sg03_unit_confirm')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_compose_back')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<SalesConfirmDialogFrame>(
        find.byType(SalesConfirmDialogFrame),
      ).width,
      460,
    );
    await tester.tap(find.byKey(const Key('btn_compose_leave_close')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Amoxicillin 500mg'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<SalesConfirmDialogFrame>(
        find.byType(SalesConfirmDialogFrame),
      ).width,
      440,
    );
  });

  testWidgets('toast centered 560', (tester) async {
    _setViewport(tester, const Size(1280, 800));
    final harness = await ComposeTestHarness.register();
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

    await tester.pumpWidget(buildComposeRouterApp());
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('input_compose_product_search')),
      'dầu tắm',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('card_compose_suggest_product-shampoo')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_compose_save_draft')));
    await tester.pumpAndSettle();

    final snack = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snack.width, 560 + 2 * VSpacing.space4);
  });
}
