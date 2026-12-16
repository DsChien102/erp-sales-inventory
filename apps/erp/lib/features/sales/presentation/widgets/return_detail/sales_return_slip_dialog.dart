import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_detail_state.dart';
import 'package:flutter/material.dart';

import '../../support/sales_return_slip_pdf_controller.dart';
import '../web/sales_pdf_preview_dialog.dart';

/// SG-16b Hộp xem trước phiếu đổi/trả 900px trên web (T5-F8 Q18, ← `webSlipDialog`).
Future<void> showSalesReturnSlipDialog(
  BuildContext context, {
  required SalesReturnExchangeDetailState state,
  required SalesReturnSlipPdfController controller,
  WidgetBuilder? preview,
  bool buttonsEnabled = true,
}) {
  final detail = state.detail;
  final slipTime = detail?.confirmedAt ?? detail?.completedAt ?? detail?.createdAt;
  final timeText = slipTime == null ? '—' : _formatDotDateTime(slipTime);
  final customer = state.customerLabel.isNotEmpty ? state.customerLabel : 'Khách lẻ';

  return showSalesPdfPreviewDialog(
    context,
    dialogKey: const Key('wgt_sg16b_slip_dialog'),
    closeKey: const Key('btn_slip_dialog_close'),
    printKey: const Key('btn_slip_dialog_print'),
    shareKey: const Key('btn_slip_dialog_share'),
    title: 'Phiếu đổi/trả',
    meta: [
      ('Số phiếu', detail?.referenceNumber ?? '—'),
      ('Đơn hàng', state.orderNumber.isNotEmpty ? state.orderNumber : '—'),
      ('Ngày xác nhận', timeText),
      ('Khách hàng', customer),
    ],
    bytes: controller.bytes,
    fileName: controller.fileName,
    onPrint: (dialogContext) async {
      await controller.run(dialogContext, SalesReturnSlipAction.print);
    },
    onShare: (dialogContext) async {
      await controller.run(dialogContext, SalesReturnSlipAction.share);
    },
    onRetry: controller.resetCache,
    errorMessage: 'Không tải được phiếu đổi/trả để xem trước.',
    preview: preview,
    buttonsEnabled: detail != null && buttonsEnabled,
    listenable: controller,
    isBusy: () => controller.busy != null,
  );
}

String _formatDotDateTime(DateTime value) {
  final ict = VDateTime.toIct(value);
  final dd = ict.day.toString().padLeft(2, '0');
  final mm = ict.month.toString().padLeft(2, '0');
  final hh = ict.hour.toString().padLeft(2, '0');
  final min = ict.minute.toString().padLeft(2, '0');
  return '$dd/$mm/${ict.year} · $hh:$min';
}
