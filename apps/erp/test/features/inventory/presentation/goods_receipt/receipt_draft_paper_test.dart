import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_state.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_draft_paper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_test_surface.dart';
import '../../support/t7f8_test_fonts.dart';

/// Dùng font thật để đo đúng chỗ xuống dòng của cột Lô.
void main() {
  setUpAll(loadT7F8Fonts);

  const unit = ReceiptUnitOption(id: 'u', name: 'lọ', rate: 1, isBase: true);
  const product = ReceiptProductOption(
    id: 'p',
    name: 'Nobivac',
    code: '',
    baseUom: 'lọ',
    isLotTracked: true,
    expiryRequired: true,
    units: [unit],
  );

  ReceiptLotEntry lot(String key, String code, String expiry, num qty) =>
      ReceiptLotEntry(
        key: key,
        code: code,
        expiryText: expiry,
        manufactureText: '',
        quantity: qty,
      );

  Future<void> pumpPaper(
    WidgetTester tester, {
    required double width,
    required List<ReceiptLotEntry> lots,
  }) async {
    useInventoryTestSurface(const Size(1280, 800));
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: ReceiptDraftPaper(
                  state: ReceiptDraftState(
                    status: ReceiptDraftStatus.ready,
                    draft: ReceiptDraft(
                      lines: [
                        ReceiptLineDraft(
                          key: 'l',
                          product: product,
                          unit: unit,
                          unitPriceVnd: 10000,
                          lots: lots,
                        ),
                      ],
                    ),
                  ),
                  addSearchFocus: focus,
                  onSelectLine: (_) {},
                  onPickProduct: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  for (final width in [600.0, 680.0, 1000.0]) {
    testWidgets('each_lot_on_one_line_${width.toInt()}', (tester) async {
      await pumpPaper(
        tester,
        width: width,
        lots: [
          lot('1', 'NB01', '30/06/2027', 100),
          lot('2', 'NB02', '31/12/2027', 40),
        ],
      );
      for (final text in ['NB01 · 30/06/2027 · 100', 'NB02 · 31/12/2027 · 40']) {
        expect(tester.getSize(find.text(text)).height, 20); // một dòng
      }
    });
  }

  testWidgets('missing_lot_info_on_one_line', (tester) async {
    await pumpPaper(tester, width: 680, lots: [lot('1', '', '', 0)]);
    expect(
      tester.getSize(find.text('Thiếu mã lô · Thiếu hạn dùng · —')).height,
      20,
    );
  });

  testWidgets('very_long_lot_code_keeps_room_for_product', (tester) async {
    await pumpPaper(
      tester,
      width: 680,
      lots: [lot('1', 'LOT-2027-NOBIVAC-000123456', '30/06/2027', 100)],
    );
    // Quá dài thì xuống dòng, tên hàng vẫn đủ chỗ.
    expect(tester.getSize(find.text('Nobivac')).height, 20);
  });
}
