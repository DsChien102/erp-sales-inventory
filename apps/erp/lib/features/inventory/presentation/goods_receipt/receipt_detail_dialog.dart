import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_detail_state.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_view.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_paper.dart';
import 'package:flutter/material.dart';

/// Hộp phiếu nhận đã ghi 960 trên web (Q10 — `webReceiptDetail`, `receipt-view-web.js:56-69`).
class ReceiptDetailDialog extends StatelessWidget {
  const ReceiptDetailDialog({
    super.key,
    required this.state,
    this.initialNo,
    required this.onRetry,
    required this.onClose,
    this.onPrint,
  });

  final ReceiptDetailState state;
  final String? initialNo;
  final VoidCallback onRetry;
  final VoidCallback onClose;
  final VoidCallback? onPrint;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isReady = state.status == ReceiptDetailStatus.ready && state.receipt != null;
    final no = isReady ? state.receipt!.header.receiptNo : initialNo;

    final title = no != null && no.isNotEmpty
        ? Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Phiếu nhận '),
                TextSpan(
                  text: no,
                  style: const TextStyle(
                    fontFamily: VTypography.monoFontFamily,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          )
        : const Text('Phiếu nhận hàng');

    String? subtitle;
    if (isReady) {
      final h = state.receipt!.header;
      subtitle = [
        h.supplierName,
        if (h.supplierDocNo != null && h.supplierDocNo!.isNotEmpty)
          h.supplierDocNo!,
        receiptDateLabel(h.businessDate),
      ].join(' · ');
    }

    final List<Widget> body;
    switch (state.status) {
      case ReceiptDetailStatus.loading:
        final skelColor = colors.borderDefault.withValues(alpha: 0.5);
        body = [
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: skelColor,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: skelColor,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ];
      case ReceiptDetailStatus.notFound:
        body = [
          const ReceiptCenterMessage(
            icon: VIcons.inbox,
            danger: false,
            title: 'Không tìm thấy phiếu nhận hàng.',
            message: 'Phiếu có thể đã bị xoá hoặc đường dẫn không đúng.',
          ),
        ];
      case ReceiptDetailStatus.loadError:
        body = [
          ReceiptCenterMessage(
            icon: VIcons.error,
            danger: true,
            title: 'Đã có lỗi xảy ra khi tải phiếu nhận.',
            message: 'Kiểm tra kết nối rồi thử lại.',
            action: VButton(
              label: 'Thử lại',
              variant: VButtonVariant.secondary,
              onPressed: onRetry,
            ),
          ),
        ];
      case ReceiptDetailStatus.ready:
        body = [ReceiptPaper(detail: state.receipt!)];
    }

    return ReceiptDialogFrame(
      title: title,
      subtitle: subtitle,
      body: body,
      onClose: onClose,
      footer: Row(
        children: [
          VButton(
            label: 'In phiếu',
            variant: VButtonVariant.tertiary,
            onPressed: isReady ? onPrint : null,
          ),
          const Spacer(),
          VButton(
            label: 'Đóng',
            variant: VButtonVariant.secondary,
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}
