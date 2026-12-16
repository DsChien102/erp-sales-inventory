import 'dart:typed_data';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/sales/data/return_exchange_repository.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../support/sales_return_slip_pdf_controller.dart';
import '../widgets/common/sales_pdf_preview_scaffold.dart';

/// Thin composition root — load return-exchange detail by ID rồi xem PDF (SG-16 iPhone).
class SalesReturnExchangeSlipPreviewPage extends StatefulWidget {
  const SalesReturnExchangeSlipPreviewPage({
    super.key,
    required this.orderId,
    required this.returnExchangeId,
    this.controller,
    this.preview,
  });

  final String orderId;
  final String returnExchangeId;
  final SalesReturnSlipPdfController? controller;
  final WidgetBuilder? preview;

  @override
  State<SalesReturnExchangeSlipPreviewPage> createState() =>
      _SalesReturnExchangeSlipPreviewPageState();
}

class _SalesReturnExchangeSlipPreviewPageState
    extends State<SalesReturnExchangeSlipPreviewPage> {
  late final SalesReturnExchangeDetailCubit _cubit;
  late final SalesReturnSlipPdfController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _cubit = SalesReturnExchangeDetailCubit(
      orderId: widget.orderId,
      returnExchangeId: widget.returnExchangeId,
      returnExchangeRepository: GetIt.instance<ReturnExchangeRepository>(),
      orderRepository: GetIt.instance<SalesOrderRepository>(),
      session: GetIt.instance<SessionController>(),
    )..load();
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ?? SalesReturnSlipPdfController(state: _cubit.state);
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<SalesReturnExchangeDetailCubit,
          SalesReturnExchangeDetailState>(
        builder: (context, state) {
          _controller.updateState(state);
          final detail = state.detail;
          if (state.status == SalesReturnExchangeDetailStatus.loading ||
              state.status == SalesReturnExchangeDetailStatus.initial) {
            return SalesPdfPreviewScaffold(
              pageKey: const Key('wgt_sg13_slip_preview_loading'),
              title: 'Phiếu đổi/trả',
              bytes: () async => Uint8List(0),
              fileName: 'return_exchange.pdf',
              buttonsEnabled: false,
              showBottomBar: true,
              bodyOverride: const Center(
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
              ),
            );
          }
          if (detail == null) {
            return SalesPdfPreviewScaffold(
              pageKey: const Key('wgt_sg13_slip_preview_error'),
              title: 'Phiếu đổi/trả',
              bytes: () async => Uint8List(0),
              fileName: 'return_exchange.pdf',
              showBottomBar: false,
              bodyOverride: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        state.screenError ??
                            'Không tải được phiếu đổi/trả để xem trước.',
                        textAlign: TextAlign.center,
                        style: VTypography.bodyDefault.copyWith(
                          fontWeight: FontWeight.w400,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      VButton(
                        key: const Key('btn_sg13_slip_preview_retry'),
                        label: 'Thử lại',
                        tone: VComponentTone.success,
                        onPressed: () => _cubit.refresh(),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return SalesSlipPreviewPage(
            detail: detail,
            orderNumber: state.orderNumber,
            customerDisplayName: state.customerLabel,
            storeName: state.storeDisplayName,
            storeCode: state.storeCode,
            customerPhoneNumber: state.customerPhone,
            controller: _controller,
            preview: widget.preview,
          );
        },
      ),
    );
  }
}
