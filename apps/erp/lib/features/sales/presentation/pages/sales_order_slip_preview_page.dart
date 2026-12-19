import 'package:erp/core/config/wide_layout.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:flutter/material.dart';

import '../models/sales_order/sales_order_detail_vm.dart';
import '../models/sales_receipt/sales_receipt_device_action.dart';
import '../support/sales_pdf_runner.dart';
import '../support/sales_receipt_pdf_generator.dart';
import 'sales_receipt_preview_page.dart';

/// Backward-compatible route entry for sales slip preview, now receipt-based.
class SalesOrderSlipPreviewPage extends StatelessWidget {
  const SalesOrderSlipPreviewPage({
    super.key,
    required this.orderId,
    this.orderNumber,
    this.orderVm,
    this.receipt,
    this.onPrint,
    this.onShare,
  });

  final String orderId;
  final String? orderNumber;
  final SalesOrderDetailVm? orderVm;
  final SalesReceiptDto? receipt;
  final SalesReceiptDeviceAction? onPrint;
  final SalesReceiptDeviceAction? onShare;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final resolvedReceipt = receipt;
    if (resolvedReceipt == null) {
      return Scaffold(
        key: const Key('wgt_sales_order_slip_invalid_entry'),
        backgroundColor: colors.background,
        appBar: AppBar(
          backgroundColor: colors.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: hidesBackButton(context) ? null : IconButton(
            tooltip: 'Quay lại',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: VIcon(icon: VIcons.chevronLeft, color: colors.textPrimary),
          ),
          title: Text(
            'Phiếu bán hàng',
            style: VTypography.headingH4.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Divider(height: 1, thickness: 1, color: colors.borderDefault),
          ),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: VEmptyState(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const VEmptyHeader(
                    children: [
                      VEmptyMedia(child: VIcon(icon: VIcons.receiptText, size: 32)),
                      VEmptyTitle('Không xem trước được phiếu'),
                      VEmptyDescription('Thiếu dữ liệu phiếu bán hàng hợp lệ.'),
                    ],
                  ),
                  VEmptyContent(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: VButton(
                        label: 'Quay lại',
                        variant: VButtonVariant.secondary,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return SalesReceiptPreviewPage(
      key: const Key('wgt_sales_order_slip_preview_page'),
      document: resolvedReceipt.document,
      onPrint: onPrint ?? (document) => _print(context, document),
      onShare: onShare ?? (document) => _share(context, document),
    );
  }

  Future<void> _print(
    BuildContext context,
    SalesReceiptDocumentDto document,
  ) async {
    final bytes = await SalesReceiptPdfGenerator.generate(document);
    if (!context.mounted) return;
    await SalesPdfRunner.print(
      context: context,
      bytes: bytes,
      name: SalesReceiptPdfGenerator.sanitizeFileName(document.receiptNumber),
    );
  }

  Future<void> _share(
    BuildContext context,
    SalesReceiptDocumentDto document,
  ) async {
    final bytes = await SalesReceiptPdfGenerator.generate(document);
    if (!context.mounted) return;
    await SalesPdfRunner.share(
      context: context,
      bytes: bytes,
      filename: SalesReceiptPdfGenerator.sanitizeFileName(document.receiptNumber),
    );
  }
}
