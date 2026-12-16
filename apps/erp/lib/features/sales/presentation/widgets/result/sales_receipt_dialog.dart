import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:flutter/material.dart';

import '../../support/sales_receipt_pdf_generator.dart';
import '../web/sales_pdf_preview_dialog.dart';

/// Hộp xem trước phiếu bán hàng 900px trên web (T5-F4 Q20, ← `webReceiptDialog`, `t5.css:1240-1257`).
Future<void> showSalesReceiptDialog(
  BuildContext context, {
  required SalesReceiptDocumentDto document,
  required Future<void> Function() onPrint,
  required Future<void> Function() onShare,
  WidgetBuilder? preview,
}) {
  final customerName = document.customer?.displayName ?? 'Khách lẻ';
  final soldAt = VDateTime.dateTime(document.soldAt);

  return showSalesPdfPreviewDialog(
    context,
    title: 'Phiếu bán hàng',
    meta: [
      ('Số phiếu', document.receiptNumber),
      ('Đơn hàng', document.orderNumber),
      ('Ngày bán', soldAt),
      ('Khách hàng', customerName),
    ],
    bytes: () => SalesReceiptPdfGenerator.generate(document),
    fileName: SalesReceiptPdfGenerator.sanitizeFileName(document.receiptNumber),
    onPrint: (_) => onPrint(),
    onShare: (_) => onShare(),
    note: 'Phiếu bán hàng nội bộ — không phải hóa đơn điện tử',
    preview: preview,
    closeKey: const Key('btn_receipt_dialog_close'),
    printKey: const Key('btn_receipt_dialog_print'),
    shareKey: const Key('btn_receipt_dialog_share'),
  );
}
