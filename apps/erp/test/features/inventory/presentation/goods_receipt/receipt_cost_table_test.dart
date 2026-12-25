import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_cost_rules.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_cubit.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_view.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_cost_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f5_samples.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(
        body: SingleChildScrollView(
          child: SizedBox(width: 960, child: child),
        ),
      ),
    );
  }

  group('ReceiptCostTable & ReceiptPaperHead', () {
    testWidgets('cost_table_from_draft_tier_note', (tester) async {
      final cubit = ReceiptDraftCubit(
        repository: T7f5FakeGoodsReceiptRepository(),
        programs: T7f5FakeSupplierProgramRepository(),
      );
      await seedT7f5Draft(cubit, 'editor_untracked');
      final lines = cubit.state.draft.lines;
      final cost = computeReceiptCost(
        [
          ReceiptCostLineInput(
            paidQty: lines[0].paidQuantity,
            freeQty: lines[0].freeQty,
            rate: lines[0].unit.rate,
            unitPriceVnd: lines[0].unitPriceVnd,
            tierPercent: lines[0].tierPercent,
            lotQuantities: [for (final lot in lines[0].lots) lot.quantity],
          ),
        ],
        freightVnd: 0,
        discountVnd: 0,
      );
      final rows = rowsFromDraft(lines, cost);
      await tester.pumpWidget(wrap(ReceiptCostTable(rows: rows)));

      expect(find.text('đã giảm 342.000'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('cost_table_null_landed_dash', (tester) async {
      const rows = [
        ReceiptCostRowView(
          name: 'Amox 500',
          code: 'SP-000066',
          lotLines: [],
          qtyLabel: '24 hộp',
          purchase: 2208000,
          freight: 0,
          discount: 99000000,
          landed: null,
          unitCost: null,
          baseUom: 'hộp',
        ),
      ];
      await tester.pumpWidget(wrap(const ReceiptCostTable(rows: rows)));
      expect(find.text('—'), findsNWidgets(2));
    });

    testWidgets('cost_table_without_code', (tester) async {
      ReceiptCostRowView row(String name, {required String code, String? offer}) =>
          ReceiptCostRowView(
            name: name,
            code: code,
            offer: offer,
            lotLines: const [],
            qtyLabel: '60 cái',
            purchase: 600000,
            freight: 0,
            discount: 0,
            landed: 600000,
            unitCost: 10000,
            baseUom: 'cái',
          );
      await tester.pumpWidget(
        wrap(
          ReceiptCostTable(
            rows: [
              row('Vòng cổ', code: ''),
              row('Bát ăn', code: '', offer: 'Mua 10 tặng 1'),
              row('Dây dắt', code: 'DD-01', offer: 'Mua 5 tặng 1'),
            ],
          ),
        ),
      );

      // Không mã, không ưu đãi: "Không theo lô" nằm ngay dưới tên.
      expect(
        tester.getTopLeft(find.text('Không theo lô').first).dy,
        tester.getBottomLeft(find.text('Vòng cổ')).dy + 2,
      );
      expect(find.text('Mua 10 tặng 1', findRichText: true), findsOneWidget);
      expect(find.text('DD-01 · Mua 5 tặng 1', findRichText: true), findsOneWidget);
    });

    testWidgets('paper_head_two_columns', (tester) async {
      await tester.pumpWidget(
        wrap(
          const ReceiptPaperHead(
            supplierName: 'Công ty TNHH Thú y An Việt',
            facts: [
              ('Số chứng từ', 'HĐ 0001523', true),
              ('Ngày nhập', '01/12/2026', true),
              ('Kho', 'Kho chính', false),
            ],
            columns: 2,
          ),
        ),
      );

      expect(find.text('Công ty TNHH Thú y An Việt'), findsOneWidget);
      expect(find.text('Số chứng từ'), findsOneWidget);
      expect(find.text('HĐ 0001523'), findsOneWidget);
      expect(find.text('Ngày nhập'), findsOneWidget);
      expect(find.text('01/12/2026'), findsOneWidget);
      expect(find.text('Kho'), findsOneWidget);
      expect(find.text('Kho chính'), findsOneWidget);
    });
  });
}
