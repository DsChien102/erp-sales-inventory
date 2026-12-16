import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_paper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f4_samples.dart';

void main() {
  Widget wrapPaper(ReceiptDetail detail) {
    return MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(
        body: SingleChildScrollView(
          child: Center(
            child: SizedBox(
              width: 912,
              child: ReceiptPaper(detail: detail),
            ),
          ),
        ),
      ),
    );
  }

  group('ReceiptPaper & ReceiptDialogFrame', () {
    testWidgets('paper_head_pn01', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1000, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(wrapPaper(t7f4DetailPn01));

      expect(find.text('Công ty TNHH Thú y An Việt'), findsOneWidget);
      expect(find.text('Số phiếu'), findsOneWidget);
      expect(find.text('PN-261201-01'), findsOneWidget);
      expect(find.text('Số chứng từ'), findsOneWidget);
      expect(find.text('HĐ 0001498'), findsOneWidget);
      expect(find.text('Ngày nhập'), findsOneWidget);
      expect(find.text('01/12/2026'), findsOneWidget);
      expect(find.text('Kho'), findsOneWidget);
      expect(find.text('Kho chính'), findsOneWidget);
      expect(find.text('Người nhận'), findsOneWidget);
      expect(find.text('Phạm Thu Hà'), findsOneWidget);

      // Vạch dưới đầu dày 2 màu textPrimary
      final topHeader = tester.widget<Container>(
        find.byKey(const Key('receipt_paper_top')),
      );
      final dec = topHeader.decoration! as BoxDecoration;
      expect(dec.border?.bottom.width, 2);
      expect(dec.border?.bottom.color, VColorScheme.light.textPrimary);
    });

    testWidgets('paper_rows_pn01', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1000, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(wrapPaper(t7f4DetailPn01));

      expect(find.text('Nobivac DHPPi'), findsOneWidget);
      expect(find.text('35 hộp'), findsOneWidget);
      expect(find.text('6.300.000'), findsOneWidget);
      expect(find.text('+168.867'), findsOneWidget);
      expect(find.text('0'), findsNWidgets(3));
      expect(find.text('6.468.867'), findsOneWidget);
      expect(find.text('184.825'), findsOneWidget);
      expect(find.text('/ hộp'), findsOneWidget);
      expect(
        find.text(
          'SP-000184 · Tính vào Chiết khấu đạt mốc · An Việt 2026',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(
        find.text('DH2507 · HSD 30/11/2027 · 35 hộp', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Không theo lô'), findsOneWidget);
      expect(
        find.text('TY2511 · HSD 11/2027 · 3 lọ', findRichText: true),
        findsOneWidget,
      );

      // Màu success cho cột chiết khấu "0"
      final zeroTexts = tester.widgetList<Text>(find.text('0')).toList();
      final successColor = VColorScheme.light.success;
      expect(zeroTexts.every((t) => t.style?.color == successColor), isTrue);

      // Giá gốc w700
      final landedText = tester.widget<Text>(find.text('6.468.867'));
      expect(landedText.style?.fontWeight, FontWeight.w700);
    });

    testWidgets('paper_totals_pn01', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1000, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(wrapPaper(t7f4DetailPn01));

      expect(find.text('9.588.000 đ'), findsOneWidget);
      expect(find.text('+257.000 đ'), findsOneWidget);
      expect(find.text('0 đ'), findsOneWidget);
      expect(find.text('Tổng giá gốc'), findsOneWidget);
      expect(find.text('9.845.000 đ'), findsOneWidget);

      final totalVal = tester.widget<Text>(find.text('9.845.000 đ'));
      expect(totalVal.style?.fontSize, 18);
      expect(totalVal.style?.fontWeight, FontWeight.w700);
    });

    testWidgets('paper_pn02_two_lots', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1000, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(wrapPaper(t7f4DetailPn02));

      expect(
        find.text('DH2602 · HSD 28/02/2028 · 40 hộp', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.text('DH2604 · HSD 30/04/2028 · 20 hộp', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('−116.984'), findsOneWidget);
    });

    testWidgets('paper_free_qty_note', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1000, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final detail = ReceiptDetail(
        header: t7f4DetailPn01.header,
        lines: [
          ReceiptDetailLine(
            lineId: 'l-free',
            lineNo: 1,
            productId: 'p1',
            productName: 'Frontline',
            productCode: 'SP-203',
            baseUom: 'tuýp',
            unitName: 'tuýp',
            conversionRate: 1,
            paidQty: 10,
            freeQty: 2,
            unitPriceVnd: 125000,
            grossAmountVnd: 1250000,
            tierDiscountVnd: 0,
            purchaseAmountVnd: 1250000,
            allocatedFreightVnd: 0,
            allocatedDiscountVnd: 0,
            landedAmountVnd: 1250000,
            landedUnitCost: 104167,
            lots: const [ReceiptDetailLot(quantity: 12)],
          ),
        ],
      );

      await tester.pumpWidget(wrapPaper(detail));

      expect(find.text('12 tuýp'), findsOneWidget);
      expect(find.text('gồm 2 tặng'), findsOneWidget);
    });

    testWidgets('paper_unit_vs_base_uom', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1000, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final detail = ReceiptDetail(
        header: t7f4DetailPn01.header,
        lines: [
          ReceiptDetailLine(
            lineId: 'l-unit',
            lineNo: 1,
            productId: 'p1',
            productName: 'Thuốc A',
            productCode: 'SP-999',
            baseUom: 'hộp',
            unitName: 'thùng',
            conversionRate: 20,
            paidQty: 2,
            freeQty: 0,
            unitPriceVnd: 1000000,
            grossAmountVnd: 2000000,
            tierDiscountVnd: 0,
            purchaseAmountVnd: 2000000,
            allocatedFreightVnd: 0,
            allocatedDiscountVnd: 0,
            landedAmountVnd: 2000000,
            landedUnitCost: 50000,
            lots: const [ReceiptDetailLot(quantity: 2)],
          ),
        ],
      );

      await tester.pumpWidget(wrapPaper(detail));

      expect(find.text('2 thùng'), findsOneWidget);
      expect(find.text('50.000'), findsOneWidget);
      expect(find.text('/ hộp'), findsOneWidget);
    });

    testWidgets('paper_no_doc_dash', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1000, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final detail = ReceiptDetail(
        header: ReceiptHeader(
          receiptId: kReceiptR3,
          receiptNo: 'PN-261124-01',
          supplierId: kSupPn,
          supplierName: 'Công ty CP Dược thú y Phương Nam',
          supplierIsSystem: false,
          supplierDocNo: null,
          businessDate: '2026-11-24',
          warehouseName: 'Kho chính',
          freightCostVnd: 0,
          tradeDiscountVnd: 0,
          purchaseTotalVnd: 1488000,
          landedTotalVnd: 1488000,
          lineCount: 1,
          lotCount: 0,
          createdByName: 'Lê Quốc Bảo',
          createdAt: '2026-11-24T10:15:00Z',
        ),
        lines: [t7f4DetailPn01.lines[1]],
      );

      await tester.pumpWidget(wrapPaper(detail));

      expect(find.text('—'), findsOneWidget);
    });

    testWidgets('dialog_frame_layout', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1000, 700));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      var closed = false;
      final colors = VColorScheme.light;

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 960,
                child: ReceiptDialogFrame(
                  title: const Text('Phiếu nhận PN-261201-01'),
                  subtitle: 'Công ty TNHH Thú y An Việt',
                  body: const [Text('Nội dung phiếu')],
                  footer: const Text('Chân hộp'),
                  onClose: () => closed = true,
                ),
              ),
            ),
          ),
        ),
      );

      final head = tester.widget<Container>(
        find.byKey(const Key('receipt_dialog_head')),
      );
      expect((head.decoration! as BoxDecoration).color, colors.surface);
      expect(head.padding, const EdgeInsets.fromLTRB(24, 20, 24, 16));

      final bodyScroll = tester.widget<SingleChildScrollView>(
        find.byKey(const Key('receipt_dialog_body_scroll')),
      );
      expect(
        bodyScroll.padding,
        const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      );

      final foot = tester.widget<Container>(
        find.byKey(const Key('receipt_dialog_foot')),
      );
      final footDec = foot.decoration! as BoxDecoration;
      expect(footDec.color, colors.surface);
      expect(footDec.border?.top.width, 1);

      await tester.tap(find.byTooltip('Đóng'));
      expect(closed, isTrue);
    });
  });
}
