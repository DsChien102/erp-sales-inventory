import 'package:erp/core/di/injection.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_cost_rules.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_list_narrow.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_list_wide.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_result_page.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_mobile_blocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_router_harness.dart';
import '../../support/t7f4_samples.dart';
import '../../support/t7f5_samples.dart';

class _FlowReceiptRepo extends T7f5FakeGoodsReceiptRepository {
  _FlowReceiptRepo() : super(options: t7f5FormOptions());

  final List<Map<String, dynamic>> recordedPayloads = [];
  ReceiptListRow? _createdRow;

  @override
  Future<List<ReceiptListRow>> list({
    String? supplierId,
    int limit = 100,
  }) async {
    final base = <ReceiptListRow>[];
    if (_createdRow == null) return base;
    return [_createdRow!, ...base];
  }

  @override
  Future<RecordReceiptResult> record({
    required String idempotencyKey,
    required Map<String, dynamic> payload,
  }) async {
    recordedPayloads.add(payload);
    _createdRow = const ReceiptListRow(
      receiptId: 'rc-flow-01',
      receiptNo: 'PN-261201-99',
      supplierId: kSupAv,
      supplierName: 'Công ty TNHH Thú y An Việt',
      supplierIsSystem: false,
      supplierDocNo: 'HĐ 0001523',
      businessDate: '2026-12-01',
      lineCount: 3,
      lotCount: 3,
      landedTotalVnd: 13998000,
      createdByName: 'Kho chính',
      createdAt: '2026-12-01T10:00:00Z',
    );
    emitRecorded(t7f4ResultPn02Success.receiptId);
    return t7f4ResultPn02Success;
  }
}

Finder _flowFieldInput(String label, {int at = 0}) {
  final field = find
      .ancestor(of: find.text(label), matching: find.byType(ReceiptFlowField))
      .at(at);
  return find.descendant(of: field, matching: find.byType(TextField));
}

Future<void> _addWideProduct(
  WidgetTester tester,
  String query,
  String productName,
) async {
  await tester.enterText(
    find.byKey(const Key('add_product_search')),
    query,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text(productName).last);
  await tester.pumpAndSettle();
}

Future<void> _addNarrowProduct(
  WidgetTester tester,
  String productName, {
  String? unitName,
}) async {
  await tester.tap(find.text('Thêm sản phẩm: tên, mã, mã vạch'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(productName).last);
  await tester.pumpAndSettle();
  if (unitName != null) {
    await tester.tap(find.text(unitName).last);
    await tester.pumpAndSettle();
  }
}

Future<void> _completeFlowWide(WidgetTester tester) async {
  await pumpInventoryApp(
    tester,
    size: const Size(1280, 800),
    location: '/warehouse/receipts',
  );
  await tester.pumpAndSettle();

  expect(find.byType(ReceiptListWide), findsOneWidget);
  await tester.tap(find.text('Lập phiếu nhận'));
  await tester.pumpAndSettle();

  // Step 1: Select An Việt + enter HĐ 0001523
  await tester.tap(find.text('Công ty TNHH Thú y An Việt'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('receipt_doc_no')), 'HĐ 0001523');
  await tester.pumpAndSettle();
  await tester.tap(find.text('Tiếp tục: Hàng thực nhận'));
  await tester.pumpAndSettle();

  // Step 2: Nobivac (2 lots), Amox (untracked), Tylosin (1 lot)
  await _addWideProduct(tester, 'Nobivac', 'Nobivac DHPPi');
  await tester.enterText(
    find.byKey(const Key('drawer_lot_code_lot_1')),
    'DH2602',
  );
  await tester.enterText(
    find.byKey(const Key('drawer_lot_expiry_lot_1')),
    '28/02/2028',
  );
  await tester.enterText(
    find.byKey(const Key('drawer_lot_qty_lot_1')),
    '40',
  );
  await tester.tap(find.text('Thêm lô khác'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('drawer_lot_code_lot_2')),
    'DH2603',
  );
  await tester.enterText(
    find.byKey(const Key('drawer_lot_expiry_lot_2')),
    '15/06/2028',
  );
  await tester.enterText(
    find.byKey(const Key('drawer_lot_qty_lot_2')),
    '20',
  );
  await tester.enterText(
    find.byKey(const Key('drawer_price_line_1')),
    '180000',
  );
  await tester.pumpAndSettle();

  await _addWideProduct(tester, 'Amox', 'Amox 500');
  await tester.enterText(
    find.byKey(const Key('drawer_untracked_qty_line_2')),
    '120',
  );
  await tester.enterText(
    find.byKey(const Key('drawer_price_line_2')),
    '19000',
  );
  await tester.pumpAndSettle();

  await _addWideProduct(tester, 'Tylosin', 'Tylosin 20%');
  await tester.enterText(
    find.byKey(const Key('drawer_lot_code_lot_4')),
    'TY2608',
  );
  await tester.enterText(
    find.byKey(const Key('drawer_lot_expiry_lot_4')),
    '10/08/2028',
  );
  await tester.enterText(
    find.byKey(const Key('drawer_lot_qty_lot_4')),
    '12',
  );
  await tester.enterText(
    find.byKey(const Key('drawer_price_line_3')),
    '64000',
  );
  await tester.pumpAndSettle();

  await tester.tap(find.text('Tiếp tục: Rà soát'));
  await tester.pumpAndSettle();

  // Step 3: Freight 300.000, Discount 150.000
  await tester.enterText(
    find.byKey(const Key('receipt_freight_cost')),
    '300000',
  );
  await tester.enterText(
    find.byKey(const Key('receipt_trade_discount')),
    '150000',
  );
  await tester.pumpAndSettle();

  expect(find.text('13.998.000 đ'), findsAtLeastNWidgets(1));

  await tester.tap(find.text('Ghi nhận'));
  await tester.pumpAndSettle();
}

void main() {
  late _FlowReceiptRepo repo;
  late T7f5FakeSupplierProgramRepository programs;

  setUp(() async {
    await setUpInventoryRouterTest();
    repo = _FlowReceiptRepo();
    programs = T7f5FakeSupplierProgramRepository();
    getIt.unregister<GoodsReceiptRepository>();
    getIt.registerSingleton<GoodsReceiptRepository>(repo);
    getIt.unregister<SupplierProgramRepository>();
    getIt.registerSingleton<SupplierProgramRepository>(programs);
  });

  tearDown(() async {
    await tearDownInventoryRouterTest();
  });

  group('GoodsReceiptFlow', () {
    testWidgets('flow_end_to_end_wide', (tester) async {
      await _completeFlowWide(tester);

      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/warehouse/receipts/${t7f4ResultPn02Success.receiptId}/result',
      );
      expect(find.byType(ReceiptResultPage), findsOneWidget);
      expect(find.byType(ReceiptListWide), findsOneWidget);
      expect(find.text('PN-261201-99'), findsAtLeastNWidgets(1));
      expect(find.textContaining('Đã ghi nhận'), findsAtLeastNWidgets(1));
    });

    testWidgets('flow_end_to_end_narrow', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      expect(find.byType(ReceiptListNarrow), findsOneWidget);
      await tester.tap(find.byTooltip('Nhận hàng'));
      await tester.pumpAndSettle();

      // Step 1
      await tester.tap(find.text('Công ty TNHH Thú y An Việt'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('receipt_doc_no')),
        'HĐ 0001523',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();

      // Step 2: Nobivac (2 lots)
      await _addNarrowProduct(tester, 'Nobivac DHPPi', unitName: 'hộp');
      await tester.enterText(_flowFieldInput('Mã lô *', at: 0), 'DH2602');
      await tester.enterText(
        _flowFieldInput('Hạn dùng *', at: 0),
        '28/02/2028',
      );
      await tester.enterText(_flowFieldInput('Số lượng nhận *', at: 0), '40');
      await tester.ensureVisible(find.text('+ Thêm lô khác'));
      await tester.tap(find.text('+ Thêm lô khác'));
      await tester.pumpAndSettle();
      await tester.enterText(_flowFieldInput('Mã lô *', at: 1), 'DH2603');
      await tester.enterText(
        _flowFieldInput('Hạn dùng *', at: 1),
        '15/06/2028',
      );
      await tester.enterText(_flowFieldInput('Số lượng nhận *', at: 1), '20');
      await tester.ensureVisible(_flowFieldInput('Giá mua / hộp *'));
      await tester.enterText(_flowFieldInput('Giá mua / hộp *'), '180000');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xong'));
      await tester.pumpAndSettle();

      // Amox (untracked)
      await _addNarrowProduct(tester, 'Amox 500', unitName: 'hộp');
      await tester.enterText(_flowFieldInput('Số lượng nhận *'), '120');
      await tester.enterText(_flowFieldInput('Giá mua / hộp *'), '19000');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xong'));
      await tester.pumpAndSettle();

      // Tylosin (1 lot)
      await _addNarrowProduct(tester, 'Tylosin 20%');
      await tester.enterText(_flowFieldInput('Mã lô *'), 'TY2608');
      await tester.enterText(_flowFieldInput('Hạn dùng *'), '10/08/2028');
      await tester.enterText(_flowFieldInput('Số lượng nhận *'), '12');
      await tester.ensureVisible(_flowFieldInput('Giá mua / lọ *'));
      await tester.enterText(_flowFieldInput('Giá mua / lọ *'), '64000');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xong'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();

      // Step 3
      await tester.enterText(
        find.byKey(const Key('receipt_freight_cost')),
        '300000',
      );
      await tester.enterText(
        find.byKey(const Key('receipt_trade_discount')),
        '150000',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ghi nhận và tăng tồn'));
      await tester.pumpAndSettle();

      expect(find.text('Đã nhận hàng'), findsOneWidget);
      expect(repo.recordedPayloads, hasLength(1));
    });

    testWidgets('flow_review_numbers_equal_recorded', (tester) async {
      await _completeFlowWide(tester);

      expect(repo.recordedPayloads, hasLength(1));
      final payload = repo.recordedPayloads.single;
      expect(payload['freight_cost_vnd'], 300000);
      expect(payload['trade_discount_vnd'], 150000);

      final lines = (payload['lines'] as List).cast<Map<String, dynamic>>();
      expect(lines, hasLength(3));
      final nobLots = (lines[0]['lots'] as List).cast<Map<String, dynamic>>();
      expect(nobLots, hasLength(2));
      expect(nobLots[0]['lot_code'], 'DH2602');
      expect(nobLots[0]['expiry_precision'], 'DAY');
      expect(nobLots[1]['lot_code'], 'DH2603');
      expect(nobLots[1]['expiry_precision'], 'DAY');
      final amoxLots = (lines[1]['lots'] as List).cast<Map<String, dynamic>>();
      expect(amoxLots[0]['lot_code'], isNull);

      final inputs = [
        const ReceiptCostLineInput(
          paidQty: 60,
          freeQty: 0,
          rate: 1,
          unitPriceVnd: 180000,
          lotQuantities: [40, 20],
        ),
        const ReceiptCostLineInput(
          paidQty: 120,
          freeQty: 0,
          rate: 1,
          unitPriceVnd: 19000,
          lotQuantities: [120],
        ),
        const ReceiptCostLineInput(
          paidQty: 12,
          freeQty: 0,
          rate: 1,
          unitPriceVnd: 64000,
          lotQuantities: [12],
        ),
      ];
      final cost = computeReceiptCost(
        inputs,
        freightVnd: payload['freight_cost_vnd'] as int,
        discountVnd: payload['trade_discount_vnd'] as int,
      );
      final sumLanded = cost.lines.fold<int>(0, (s, l) => s + l.landed);
      expect(sumLanded, 13998000);
      expect(cost.landedTotal, 13998000);
    });

    testWidgets('flow_change_supplier_refetches_hints', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Công ty TNHH Thú y An Việt'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tiếp tục: Hàng thực nhận'));
      await tester.pumpAndSettle();

      await _addWideProduct(tester, 'Nobivac', 'Nobivac DHPPi');
      await tester.enterText(
        find.byKey(const Key('drawer_lot_qty_lot_1')),
        '40',
      );
      await tester.enterText(
        find.byKey(const Key('drawer_price_line_1')),
        '180000',
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Tính vào Chiết khấu đạt mốc · An Việt 2026'),
        findsAtLeastNWidgets(1),
      );

      // Go back to Step 1 and switch to Minh Dũng
      await tester.tap(find.text('Quay lại'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Đại lý Thuốc thú y Minh Dũng'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tiếp tục: Hàng thực nhận'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Tính vào Chiết khấu đạt mốc · An Việt 2026'),
        findsNothing,
      );
    });
  });
}
