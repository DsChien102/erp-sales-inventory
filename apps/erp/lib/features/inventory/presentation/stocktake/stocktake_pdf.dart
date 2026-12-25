import 'dart:typed_data';

import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_result_view.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_rules.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_pdf_fonts.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Tạo PDF biên bản kiểm kê khổ A4 (D2).
Future<Uint8List> buildStocktakePdf(
  StocktakeSession session, {
  DateTime? now,
}) async {
  final fonts = await loadInventoryPdfFonts();
  final refNow = now ?? DateTime.now();
  final outcome = stocktakeOutcome(session);
  final facts = stocktakeWebFacts(session, now: refNow);
  final adjustedLines = stocktakeAdjustedLines(session);

  final doc = pw.Document();
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      theme: pw.ThemeData.withFont(
        base: fonts.regular,
        bold: fonts.bold,
      ),
      build: (ctx) => [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'BIÊN BẢN KIỂM KÊ',
                  style: pw.TextStyle(font: fonts.bold, fontSize: 16),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  session.code,
                  style: pw.TextStyle(
                    font: fonts.mono,
                    fontSize: 10,
                    color: PdfColors.grey700,
                  ),
                ),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                for (final (k, v, m) in facts)
                  pw.Text(
                    '$k: $v',
                    style: pw.TextStyle(
                      font: m ? fonts.mono : fonts.regular,
                      fontSize: 9,
                    ),
                  ),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Divider(thickness: 1.5, color: PdfColors.black),
        pw.SizedBox(height: 12),
        if (outcome == StocktakeOutcome.cancelled)
          pw.Text(
            'Phiên đã hủy, không tạo điều chỉnh. Toàn bộ lịch sử đếm (${stocktakeCountedAtCancel(session)}/${session.lines.length} mặt hàng) được giữ.',
            style: pw.TextStyle(font: fonts.regular, fontSize: 10),
          )
        else if (outcome == StocktakeOutcome.matched)
          pw.Text(
            'Kết quả thực tế khớp số sổ. Không cần tạo điều chỉnh. ${session.lines.length} mặt hàng khớp.',
            style: pw.TextStyle(font: fonts.regular, fontSize: 10),
          )
        else ...[
          pw.Text(
            'ĐIỀU CHỈNH VÀO TỒN KHO (${adjustedLines.length})',
            style: pw.TextStyle(font: fonts.bold, fontSize: 10),
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: const [
              'Sản phẩm',
              'Lô',
              'Sổ',
              'Đếm đầu',
              'Đếm lại',
              'Chênh lệch',
              'Lý do',
              'Giá trị',
            ],
            data: [
              for (final line in adjustedLines)
                [
                  [
                    line.productName,
                    if (line.productCode.trim().isNotEmpty) line.productCode,
                  ].join('\n'),
                  line.lotCode ?? 'Không theo lô',
                  formatQuantity((line.bookQty ?? 0).toDouble()),
                  formatQuantity((line.firstQty ?? 0).toDouble()),
                  formatQuantity(
                    (line.recountQty ?? line.firstQty ?? 0).toDouble(),
                  ),
                  varianceLabel(line.adjustQty ?? 0, line.uom),
                  stocktakeLossReasonLabel(line.lossReason),
                  stocktakeWebMoney(line.adjustValueVnd),
                ],
            ],
            headerStyle: pw.TextStyle(font: fonts.bold, fontSize: 9),
            cellStyle: pw.TextStyle(font: fonts.regular, fontSize: 9),
            cellAlignments: const {
              2: pw.Alignment.centerRight,
              3: pw.Alignment.centerRight,
              4: pw.Alignment.centerRight,
              7: pw.Alignment.centerRight,
            },
          ),
          pw.SizedBox(height: 12),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                '${session.lines.length - adjustedLines.length} mặt hàng khớp sổ, không điều chỉnh.',
                style: pw.TextStyle(font: fonts.regular, fontSize: 9),
              ),
              pw.Text(
                'Giá trị điều chỉnh: ${stocktakeWebMoney(session.adjustmentValueVnd, unit: true)}',
                style: pw.TextStyle(font: fonts.bold, fontSize: 11),
              ),
            ],
          ),
        ],
      ],
    ),
  );

  return doc.save();
}
