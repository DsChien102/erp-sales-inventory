import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_transaction_result_cubit.dart';
import 'package:erp/features/sales/presentation/support/sales_pdf_runner.dart';
import 'package:erp/features/sales/presentation/support/sales_receipt_pdf_generator.dart';
import 'package:flutter/widgets.dart';

/// Xem phiếu bán hàng: nếu chưa có thì gọi `ensureReceipt()` rồi mới mở (T5-F4 Q15).
Future<void> viewSalesReceipt(
  BuildContext context,
  SalesTransactionResultCubit cubit, {
  required void Function(SalesReceiptDto receipt) open,
}) async {
  var receipt = cubit.state.receipt.value;
  if (receipt == null) {
    await cubit.ensureReceipt();
    if (!context.mounted) return;
    receipt = cubit.state.receipt.value;
  }
  if (receipt != null) {
    open(receipt);
  }
}

/// In phiếu bán hàng qua cubit (ghi hoạt động).
Future<void> printSalesReceipt(
  BuildContext context,
  SalesTransactionResultCubit cubit,
) {
  return cubit.printReceipt((document) async {
    final pdfBytes = await SalesReceiptPdfGenerator.generate(document);
    if (!context.mounted) return;
    await SalesPdfRunner.print(
      context: context,
      bytes: pdfBytes,
      name: SalesReceiptPdfGenerator.sanitizeFileName(document.receiptNumber),
    );
  });
}

/// Chia sẻ phiếu bán hàng qua cubit (ghi hoạt động).
Future<void> shareSalesReceipt(
  BuildContext context,
  SalesTransactionResultCubit cubit,
) {
  return cubit.shareReceipt((document) async {
    final pdfBytes = await SalesReceiptPdfGenerator.generate(document);
    if (!context.mounted) return;
    await SalesPdfRunner.share(
      context: context,
      bytes: pdfBytes,
      filename: SalesReceiptPdfGenerator.sanitizeFileName(document.receiptNumber),
    );
  });
}
