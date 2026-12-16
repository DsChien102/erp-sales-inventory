import 'dart:typed_data';

import 'package:erp/features/sales/data/models.dart';
import 'package:flutter/material.dart';

import '../models/sales_receipt/sales_receipt_device_action.dart';
import '../support/sales_receipt_pdf_generator.dart';
import '../widgets/common/sales_pdf_preview_scaffold.dart';

/// SG-16 Xem trước phiếu bán hàng trên iPhone (← `receiptPreviewPage`, `t5.css:1877-1891`).
class SalesReceiptPreviewPage extends StatelessWidget {
  const SalesReceiptPreviewPage({
    super.key,
    required this.document,
    required this.onPrint,
    required this.onShare,
    this.preview,
    this.pdfFuture,
  });

  final SalesReceiptDocumentDto document;
  final SalesReceiptDeviceAction onPrint;
  final SalesReceiptDeviceAction onShare;

  /// Tuỳ chọn thay thế `PdfPreview` trong test / golden (T5-F4 Task 7).
  final WidgetBuilder? preview;

  /// Tuỳ chọn truyền sẵn future PDF (ví dụ test trạng thái đang tạo).
  final Future<Uint8List>? pdfFuture;

  @override
  Widget build(BuildContext context) {
    return SalesPdfPreviewScaffold(
      key: ValueKey('${document.receiptNumber}:${pdfFuture.hashCode}'),
      pageKey: const Key('wgt_sales_receipt_preview_page'),
      title: 'Phiếu bán hàng',
      subtitle: '${document.receiptNumber} · Đơn ${document.orderNumber}',
      bytes: () => pdfFuture ?? SalesReceiptPdfGenerator.generate(document),
      fileName: SalesReceiptPdfGenerator.sanitizeFileName(document.receiptNumber),
      preview: preview,
      shareKey: const Key('btn_sales_receipt_preview_share'),
      printKey: const Key('btn_sales_receipt_preview_print'),
      onShare: () => onShare(document),
      onPrint: () => onPrint(document),
      leadingWidth: 56,
      subtitleFontWeight: FontWeight.w600,
    );
  }
}
