import 'package:erp/features/sales/logic/sales_return_exchange_detail_state.dart';
import 'package:flutter/material.dart';

import '../models/return_exchange_order/sales_return_exchange_detail_vm.dart';
import '../support/sales_return_slip_pdf_controller.dart';
import '../support/sales_slip_pdf_generator.dart';
import '../widgets/common/sales_pdf_preview_scaffold.dart';

/// Màn hình xem trước phiếu đổi/trả dưới dạng PDF (SG-16 iPhone, T5-F8 Q17).
/// Giữ tên file vì `sales_slip_pdf_generator_test.dart` đọc trực tiếp theo đường dẫn.
class SalesSlipPreviewPage extends StatefulWidget {
  const SalesSlipPreviewPage({
    super.key,
    required this.detail,
    required this.orderNumber,
    required this.customerDisplayName,
    this.storeName,
    this.storeCode,
    this.customerPhoneNumber,
    this.controller,
    this.preview,
  });

  final SalesReturnExchangeDetailVm detail;
  final String orderNumber;
  final String customerDisplayName;
  final String? storeName;
  final String? storeCode;
  final String? customerPhoneNumber;
  final SalesReturnSlipPdfController? controller;
  final WidgetBuilder? preview;

  @override
  State<SalesSlipPreviewPage> createState() => _SalesSlipPreviewPageState();
}

class _SalesSlipPreviewPageState extends State<SalesSlipPreviewPage> {
  late final SalesReturnSlipPdfController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ??
        SalesReturnSlipPdfController(
          state: SalesReturnExchangeDetailState(
            orderId: widget.detail.salesOrderId,
            returnExchangeId: widget.detail.returnExchangeId,
            detail: widget.detail,
          ),
          generate: (_) => SalesSlipPdfGenerator.generateReturnExchange(
            detail: widget.detail,
            orderNumber: widget.orderNumber,
            customerDisplayName: widget.customerDisplayName,
            storeName: widget.storeName,
            storeCode: widget.storeCode,
            customerPhoneNumber: widget.customerPhoneNumber,
          ),
        );
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = widget.orderNumber.isNotEmpty
        ? '${widget.detail.referenceNumber} · Đơn ${widget.orderNumber}'
        : widget.detail.referenceNumber;

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final busy = _controller.busy != null;
        return SalesPdfPreviewScaffold(
          pageKey: const Key('wgt_sg13_slip_preview_page'),
          title: 'Phiếu đổi/trả',
          subtitle: subtitle,
          bytes: _controller.bytes,
          fileName: SalesSlipPdfGenerator.sanitizeFileName(
            widget.detail.referenceNumber,
          ),
          preview: widget.preview,
          shareKey: const Key('btn_slip_preview_share'),
          printKey: const Key('btn_slip_preview_print'),
          buttonsEnabled: !busy,
          onShare: () => _controller.run(context, SalesReturnSlipAction.share),
          onPrint: () => _controller.run(context, SalesReturnSlipAction.print),
        );
      },
    );
  }
}
