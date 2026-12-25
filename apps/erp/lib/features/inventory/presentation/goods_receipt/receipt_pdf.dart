import 'dart:typed_data';

import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_view.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_meta_text.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_pdf_fonts.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

typedef ReceiptPdfRowData = ({
  String name,
  String code,
  String? offer,
  List<String> lots,
  String qty,
  String? freeNote,
  String purchase,
  String freight,
  String discount,
  String landed,
  String unitCost,
  String unitSuffix,
});

typedef ReceiptPdfData = ({
  List<ReceiptPdfRowData> rows,
  String purchaseTotal,
  String freightTotal,
  String discountTotal,
  String landedTotal,
});

/// Dựng dữ liệu bảng thuần để in PDF & kiểm thử nội dung (Task 8).
ReceiptPdfData receiptPdfRows(ReceiptDetail detail) {
  final h = detail.header;
  final rows = detail.lines.map((l) {
    final lots = l.isLotTracked
        ? l.lots
              .map(
                (z) => [
                  z.lotCode ?? '',
                  if (z.expiryLabel != null) 'HSD ${z.expiryLabel}',
                  '${formatQuantity(z.quantity)} ${l.unitName}',
                ].join(' · '),
              )
              .toList()
        : const ['Không theo lô'];
    return (
      name: l.productName,
      code: l.productCode,
      offer: receiptOfferText(l),
      lots: lots,
      qty: '${formatQuantity(l.receivedQty)} ${l.unitName}',
      freeNote: l.freeQty > 0 ? 'gồm ${formatQuantity(l.freeQty)} tặng' : null,
      purchase: MoneyFormatter.formatMinorPlain(l.purchaseAmountVnd),
      freight: signedAmount(l.allocatedFreightVnd, '+'),
      discount: signedAmount(l.allocatedDiscountVnd, '−'),
      landed: MoneyFormatter.formatMinorPlain(l.landedAmountVnd),
      unitCost: MoneyFormatter.formatMinorPlain(l.landedUnitCost.round()),
      unitSuffix: '/ ${l.baseUom}',
    );
  }).toList();

  return (
    rows: rows,
    purchaseTotal: '${MoneyFormatter.formatMinorPlain(h.purchaseTotalVnd)} đ',
    freightTotal: '${signedAmount(h.freightCostVnd, '+')} đ',
    discountTotal: '${signedAmount(h.tradeDiscountVnd, '−')} đ',
    landedTotal: '${MoneyFormatter.formatMinorPlain(h.landedTotalVnd)} đ',
  );
}

/// Dựng file PDF A4 phiếu nhận hàng (D1).
Future<Uint8List> buildReceiptPdf(ReceiptDetail detail) async {
  final fonts = await loadInventoryPdfFonts();
  final data = receiptPdfRows(detail);
  final h = detail.header;

  final doc = pw.Document();
  final theme = pw.ThemeData.withFont(
    base: fonts.regular,
    bold: fonts.bold,
  );

  final labelStyle = pw.TextStyle(
    font: fonts.regular,
    fontSize: 9,
    color: PdfColors.grey700,
  );
  final valueStyle = pw.TextStyle(
    font: fonts.bold,
    fontSize: 9,
    color: PdfColors.black,
  );
  final monoStyle = pw.TextStyle(
    font: fonts.mono,
    fontSize: 9,
    color: PdfColors.black,
  );
  final monoBoldStyle = pw.TextStyle(
    font: fonts.monoBold,
    fontSize: 9,
    color: PdfColors.black,
  );

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(24),
      theme: theme,
      build: (context) => [
        pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 12),
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              bottom: pw.BorderSide(width: 1.5, color: PdfColors.black),
            ),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'PHIẾU NHẬN HÀNG',
                      style: pw.TextStyle(
                        font: fonts.bold,
                        fontSize: 14,
                        color: PdfColors.black,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      h.supplierName,
                      style: pw.TextStyle(
                        font: fonts.bold,
                        fontSize: 11,
                        color: PdfColors.black,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(width: 16),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  _metaLine('Số phiếu: ', h.receiptNo, labelStyle, monoBoldStyle),
                  _metaLine(
                    'Số chứng từ: ',
                    h.supplierDocNo ?? '—',
                    labelStyle,
                    monoStyle,
                  ),
                  _metaLine(
                    'Ngày nhập: ',
                    receiptDateLabel(h.businessDate),
                    labelStyle,
                    monoStyle,
                  ),
                  _metaLine('Kho: ', h.warehouseName, labelStyle, valueStyle),
                  _metaLine(
                    'Người nhận: ',
                    h.createdByName,
                    labelStyle,
                    valueStyle,
                  ),
                ],
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Table(
          border: const pw.TableBorder(
            bottom: pw.BorderSide(color: PdfColors.grey400, width: 0.5),
            horizontalInside: pw.BorderSide(
              color: PdfColors.grey300,
              width: 0.5,
            ),
          ),
          columnWidths: const {
            0: pw.FlexColumnWidth(3),
            1: pw.FixedColumnWidth(52),
            2: pw.FixedColumnWidth(62),
            3: pw.FixedColumnWidth(54),
            4: pw.FixedColumnWidth(56),
            5: pw.FixedColumnWidth(64),
            6: pw.FixedColumnWidth(58),
          },
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(color: PdfColors.grey700, width: 0.8),
                ),
              ),
              children: [
                _th('Hàng hoá · Lô', fonts.bold, pw.TextAlign.left),
                _th('SL nhận', fonts.bold, pw.TextAlign.right),
                _th('Giá mua', fonts.bold, pw.TextAlign.right),
                _th('Chi phí', fonts.bold, pw.TextAlign.right),
                _th('Chiết khấu', fonts.bold, pw.TextAlign.right),
                _th('Giá gốc', fonts.bold, pw.TextAlign.right),
                _th('Đơn giá gốc', fonts.bold, pw.TextAlign.right),
              ],
            ),
            for (final r in data.rows)
              pw.TableRow(
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          r.name,
                          style: pw.TextStyle(font: fonts.bold, fontSize: 9),
                        ),
                        if (r.code.isNotEmpty || r.offer != null)
                          pw.Text(
                            joinMeta([r.code, r.offer ?? '']),
                            style: pw.TextStyle(
                              font: fonts.regular,
                              fontSize: 8,
                              color: PdfColors.grey700,
                            ),
                          ),
                        for (final lot in r.lots)
                          pw.Text(
                            lot,
                            style: pw.TextStyle(
                              font: fonts.regular,
                              fontSize: 8,
                              color: PdfColors.grey700,
                            ),
                          ),
                      ],
                    ),
                  ),
                  _td(
                    r.freeNote != null ? '${r.qty}\n${r.freeNote}' : r.qty,
                    monoStyle,
                  ),
                  _td(r.purchase, monoStyle),
                  _td(r.freight, monoStyle),
                  _td(r.discount, monoStyle),
                  _td(r.landed, monoBoldStyle),
                  _td('${r.unitCost}\n${r.unitSuffix}', monoStyle),
                ],
              ),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.SizedBox(
            width: 220,
            child: pw.Column(
              children: [
                _totalLine('Giá mua', data.purchaseTotal, labelStyle, monoBoldStyle),
                pw.SizedBox(height: 4),
                _totalLine(
                  'Chi phí thu mua',
                  data.freightTotal,
                  labelStyle,
                  monoBoldStyle,
                ),
                pw.SizedBox(height: 4),
                _totalLine(
                  'Chiết khấu thương mại',
                  data.discountTotal,
                  labelStyle,
                  monoBoldStyle,
                ),
                pw.SizedBox(height: 6),
                pw.Container(
                  padding: const pw.EdgeInsets.only(top: 6),
                  decoration: const pw.BoxDecoration(
                    border: pw.Border(
                      top: pw.BorderSide(width: 1.5, color: PdfColors.black),
                    ),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Tổng giá gốc',
                        style: pw.TextStyle(font: fonts.regular, fontSize: 10),
                      ),
                      pw.Text(
                        data.landedTotal,
                        style: pw.TextStyle(
                          font: fonts.monoBold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  return doc.save();
}

pw.Widget _metaLine(
  String label,
  String value,
  pw.TextStyle labelStyle,
  pw.TextStyle valueStyle,
) {
  return pw.Row(
    mainAxisSize: pw.MainAxisSize.min,
    children: [
      pw.Text(label, style: labelStyle),
      pw.Text(value, style: valueStyle),
    ],
  );
}

pw.Widget _th(String label, pw.Font font, pw.TextAlign align) {
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 4),
    child: pw.Text(
      label,
      textAlign: align,
      style: pw.TextStyle(font: font, fontSize: 8.5, color: PdfColors.grey700),
    ),
  );
}

pw.Widget _td(String text, pw.TextStyle style) {
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 4),
    child: pw.Text(text, textAlign: pw.TextAlign.right, style: style),
  );
}

pw.Widget _totalLine(
  String label,
  String value,
  pw.TextStyle labelStyle,
  pw.TextStyle valueStyle,
) {
  return pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [
      pw.Text(label, style: labelStyle),
      pw.Text(value, style: valueStyle),
    ],
  );
}
