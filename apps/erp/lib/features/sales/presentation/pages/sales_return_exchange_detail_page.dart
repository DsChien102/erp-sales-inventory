import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/receivable/presentation/receivable_navigation.dart';
import 'package:erp/features/sales/data/return_exchange_repository.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/logic/sales_order_list_view.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../support/sales_return_slip_pdf_controller.dart';
import '../widgets/return_detail/sales_return_detail_narrow.dart';
import '../widgets/return_detail/sales_return_detail_wide.dart';
import '../widgets/return_detail/sales_return_slip_dialog.dart';

/// SG-15 — Chi tiết phiếu đổi/trả (thin composition root, identity-only route).
class SalesReturnExchangeDetailPage extends StatefulWidget {
  const SalesReturnExchangeDetailPage({
    super.key,
    required this.orderId,
    required this.returnExchangeId,
    this.pdfController,
    this.slipPreview,
  });

  final String orderId;
  final String returnExchangeId;
  final SalesReturnSlipPdfController? pdfController;
  final WidgetBuilder? slipPreview;

  @override
  State<SalesReturnExchangeDetailPage> createState() =>
      _SalesReturnExchangeDetailPageState();
}

class _SalesReturnExchangeDetailPageState
    extends State<SalesReturnExchangeDetailPage> {
  late final SalesReturnExchangeDetailCubit _cubit;
  late final SalesReturnSlipPdfController _pdfController;
  late final bool _ownsPdfController;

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
    _ownsPdfController = widget.pdfController == null;
    _pdfController =
        widget.pdfController ?? SalesReturnSlipPdfController(state: _cubit.state);
  }

  @override
  void dispose() {
    if (_ownsPdfController) {
      _pdfController.dispose();
    }
    _cubit.close();
    super.dispose();
  }

  void _back() {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.maybePop();
    } else {
      SalesOrderDetailRoute(orderId: widget.orderId).go(context);
    }
  }

  void _close() {
    final nav = Navigator.of(context);
    if (SalesNav.hasOrderDetailInStack(context, widget.orderId)) {
      var popped = false;
      nav.popUntil((route) {
        if (SalesNav.isOrderDetailRoute(route, widget.orderId)) {
          popped = true;
          return true;
        }
        return route.isFirst;
      });
      if (!popped) {
        SalesOrderDetailRoute(orderId: widget.orderId).go(context);
      }
      return;
    }
    if (nav.canPop()) {
      nav.pop();
    } else {
      SalesOrderDetailRoute(orderId: widget.orderId).go(context);
    }
  }

  void _openSourceOrder() {
    final nav = Navigator.of(context);
    var popped = false;
    if (nav.canPop()) {
      nav.popUntil((route) {
        if (SalesNav.isOrderDetailRoute(route, widget.orderId)) {
          popped = true;
          return true;
        }
        return route.isFirst;
      });
    }
    if (!popped) {
      SalesOrderDetailRoute(orderId: widget.orderId).go(context);
    }
  }

  void _viewSlipPreview() {
    SalesReturnPreviewRoute(
      orderId: widget.orderId,
      returnExchangeId: widget.returnExchangeId,
    ).push(context);
  }

  void _openSlipDialog(SalesReturnExchangeDetailState state) {
    showSalesReturnSlipDialog(
      context,
      state: state,
      controller: _pdfController,
      preview: widget.slipPreview,
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = ordersUseWebLayout(MediaQuery.sizeOf(context));

    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<SalesReturnExchangeDetailCubit,
          SalesReturnExchangeDetailState>(
        builder: (context, state) {
          _pdfController.updateState(state);
          final customerId = state.orderDetail?.customer?.customerId;
          final onOpenReceivable = customerId == null
              ? null
              : () => openCustomerReceivable(context, customerId);

          if (wide) {
            return SalesReturnDetailWide(
              state: state,
              controller: _pdfController,
              onBack: _back,
              onClose: _close,
              onOpenSourceOrder: _openSourceOrder,
              onOpenSlipDialog: () => _openSlipDialog(state),
              onRetry: () => _cubit.refresh(),
            );
          }
          return SalesReturnDetailNarrow(
            state: state,
            controller: _pdfController,
            onBack: _back,
            onOpenSourceOrder: _openSourceOrder,
            onViewSlip: _viewSlipPreview,
            onRetry: () => _cubit.refresh(),
            onOpenCustomerReceivable: onOpenReceivable,
          );
        },
      ),
    );
  }
}
