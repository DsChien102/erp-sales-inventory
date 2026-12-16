import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:erp/features/sales/presentation/widgets/compose/sales_compose_narrow.dart';
import 'package:flutter/material.dart';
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
  int floor = 10000,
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
        floorUnitPrice: MoneyDto(amountMinor: floor, currencyCode: 'VND'),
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
  SalesComposePricingStatus pricingStatus = SalesComposePricingStatus.ready,
  String? pricingMessage,
  String? orderNote,
}) {
  return SalesComposeLoaded(
    draftId: SalesComposeDraftRef.newDraft,
    customer: customer,
    lines: lines ?? _protoLines(),
    orderNote: orderNote,
    pricing: SalesComposePricingSlice(
      status: pricingStatus,
      message: pricingMessage,
    ),
  );
}

void _setPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _wrapNarrow(
  SalesComposeState state, {
  int? draftCount = 4,
}) {
  return MaterialApp(
    theme: VTheme.lightTheme,
    home: SalesComposeNarrow(
      state: state,
      draftCount: draftCount,
      onBack: () {},
      onOpenDrafts: () {},
      onSelectCustomer: () {},
      onCreateCustomer: () {},
      onSelectProduct: (_) {},
      onQuantityChanged: (_, _) => null,
      onDiscount: (_) {},
      onDeleteLine: (_) {},
      onChangeUnit: (_) {},
      onStockExceeded: () {},
      onNoteChanged: (_) {},
      onSaveDraft: () {},
      onCheckout: () {},
      searchProducts: (_, {limit = 4}) async => const [],
      resolveBarcode: (_) async => const [],
    ),
  );
}

void main() {
  tearDown(() async {
    await GetIt.instance.reset();
  });

  testWidgets('nav, title, drafts count', (tester) async {
    _setPhone(tester);
    await tester.pumpWidget(_wrapNarrow(_state(), draftCount: 4));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('btn_compose_back')), findsOneWidget);
    expect(find.text('Tạo đơn hàng'), findsOneWidget);
    expect(find.text('Đơn nháp (4)'), findsOneWidget);

    await tester.pumpWidget(_wrapNarrow(_state(), draftCount: null));
    await tester.pump();
    final sk = find.byKey(const Key('btn_compose_open_drafts_loading'));
    expect(sk, findsOneWidget);
    final size = tester.getSize(sk);
    expect(size.width, 100);
    expect(size.height, 32);
  });

  testWidgets('customer row', (tester) async {
    _setPhone(tester);
    await tester.pumpWidget(_wrapNarrow(_state()));
    await tester.pumpAndSettle();

    expect(find.text('Nguyễn Văn Hùng'), findsOneWidget);
    expect(find.text('0912345678'), findsOneWidget);
    expect(find.text('Đổi KH'), findsOneWidget);
    expect(find.text('Tạo KH'), findsOneWidget);

    await tester.pumpWidget(
      _wrapNarrow(_state(customer: SalesComposeCustomerVm.walkIn())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Khách lẻ'), findsOneWidget);
    expect(find.text('Không bắt buộc thông tin'), findsOneWidget);
    expect(find.text('Chọn KH'), findsOneWidget);
  });

  testWidgets('org without tax shows compact line', (tester) async {
    _setPhone(tester);
    await tester.pumpWidget(_wrapNarrow(_state(customer: _orgNoTax)));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('banner_org_no_tax_code')), findsOneWidget);
    expect(find.textContaining('Chưa có mã số thuế'), findsOneWidget);
    expect(find.byType(VBanner), findsNothing);
  });

  testWidgets('empty middle', (tester) async {
    _setPhone(tester);
    await tester.pumpWidget(_wrapNarrow(_state(lines: const [])));
    await tester.pumpAndSettle();

    expect(find.text('Chưa có sản phẩm trong đơn'), findsOneWidget);
    expect(
      find.text('Tìm theo tên, SKU hoặc quét barcode bằng máy quét.'),
      findsOneWidget,
    );
    final saveBtn = tester.widget<VButton>(
      find.byKey(const Key('btn_compose_save_draft')),
    );
    final payBtn = tester.widget<VButton>(
      find.byKey(const Key('btn_compose_checkout')),
    );
    expect(saveBtn.onPressed, isNull);
    expect(payBtn.onPressed, isNull);
  });

  testWidgets('lines and flat summary', (tester) async {
    _setPhone(tester);
    await tester.pumpWidget(_wrapNarrow(_state()));
    await tester.pumpAndSettle();

    expect(find.text('125.000đ/Hộp'), findsOneWidget);
    expect(find.text('Chỉ còn 2 Chai'), findsOneWidget);
    expect(find.text('Tổng tiền hàng (3 sản phẩm)'), findsOneWidget);
    expect(find.text('453.000đ'), findsOneWidget);
    expect(find.text('-12.000đ'), findsOneWidget);
    expect(find.text('Thành tiền'), findsOneWidget);
    expect(find.text('441.000đ'), findsNWidgets(2));
  });

  testWidgets('foot buttons ratio and height', (tester) async {
    _setPhone(tester);
    await tester.pumpWidget(_wrapNarrow(_state()));
    await tester.pumpAndSettle();

    final saveSize = tester.getSize(find.byKey(const Key('btn_compose_save_draft')));
    final paySize = tester.getSize(find.byKey(const Key('btn_compose_checkout')));
    expect(saveSize.height, 48);
    expect(paySize.height, 48);
    expect(paySize.width / saveSize.width, closeTo(1.6, 0.02));
  });

  testWidgets('refreshing skeleton and loading', (tester) async {
    _setPhone(tester);
    await tester.pumpWidget(
      _wrapNarrow(_state(pricingStatus: SalesComposePricingStatus.refreshing)),
    );
    await tester.pump();

    final sk = find.byKey(const Key('skeleton_compose_summary_total'));
    expect(sk, findsOneWidget);
    expect(tester.getSize(sk), const Size(96, 22));
    final saveBtn = tester.widget<VButton>(
      find.byKey(const Key('btn_compose_save_draft')),
    );
    final payBtn = tester.widget<VButton>(
      find.byKey(const Key('btn_compose_checkout')),
    );
    expect(saveBtn.onPressed, isNull);
    expect(payBtn.isLoading, isTrue);
  });

  testWidgets('search menu dims list', (tester) async {
    _setPhone(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: SalesComposeNarrow(
          state: _state(),
          draftCount: 4,
          onBack: () {},
          onOpenDrafts: () {},
          onSelectCustomer: () {},
          onCreateCustomer: () {},
          onSelectProduct: (_) {},
          onQuantityChanged: (_, _) => null,
          onDiscount: (_) {},
          onDeleteLine: (_) {},
          onChangeUnit: (_) {},
          onStockExceeded: () {},
          onNoteChanged: (_) {},
          onSaveDraft: () {},
          onCheckout: () {},
          searchProducts: (_, {limit = 4}) async => const [
            SalesSellableProductVm(
              productId: 'p1',
              sku: 'AMOX',
              displayName: 'Amoxicillin 500mg',
              units: [
                SalesProductUnitVm(
                  productUnitId: 'u1',
                  unitCode: 'HOP',
                  unitName: 'Hộp',
                  unitPrice: MoneyDto(amountMinor: 125000, currencyCode: 'VND'),
                  isDefault: true,
                ),
              ],
            ),
          ],
          resolveBarcode: (_) async => const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('input_compose_product_search')),
      'amox',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    final opacity = tester.widget<AnimatedOpacity>(
      find.ancestor(
        of: find.byKey(const Key('row_compose_line_l1')),
        matching: find.byType(AnimatedOpacity),
      ).first,
    );
    expect(opacity.opacity, 0.3);
  });

  testWidgets('toast floats above foot', (tester) async {
    _setPhone(tester);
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

    // Tồn 2: bấm + lần 1 -> SL 2, lần 2 -> vượt tồn -> toast
    final plus = find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.add);
    await tester.tap(plus);
    await tester.pumpAndSettle();
    await tester.tap(plus);
    await tester.pumpAndSettle();

    expect(find.text('Số lượng vượt quá tồn khả dụng'), findsOneWidget);
    final snackBottom = tester.getBottomLeft(find.byType(SnackBar)).dy;
    final saveTop =
        tester.getTopLeft(find.byKey(const Key('btn_compose_save_draft'))).dy;
    expect(snackBottom, lessThanOrEqualTo(saveTop - 12));
  });

  testWidgets('plus at stock toasts', (tester) async {
    _setPhone(tester);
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

    final plus = find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.add);
    await tester.tap(plus);
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);

    await tester.tap(plus);
    await tester.pumpAndSettle();
    expect(find.text('Số lượng vượt quá tồn khả dụng'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('loading keeps large title', (tester) async {
    _setPhone(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: SalesComposeLoadingNarrow(onBack: () {}),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('wgt_sg02_compose_loading')), findsOneWidget);
    expect(find.text('Tạo đơn hàng'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byKey(const Key('btn_compose_save_draft')), findsNothing);
    expect(find.byKey(const Key('btn_compose_checkout')), findsNothing);
  });
}
