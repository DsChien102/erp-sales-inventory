import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/receivable/presentation/receivable_navigation.dart';
import 'package:erp/features/sales/data/return_exchange_repository.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/logic/sales_compose_view.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../support/sales_return_slip_pdf_controller.dart';
import '../widgets/return_result/sales_return_result_narrow.dart';
import '../widgets/return_result/sales_return_result_wide.dart';

/// SG-14 — Kết quả đổi/trả (thin composition root, identity-only route).
class SalesReturnExchangeResultPage extends StatefulWidget {
  const SalesReturnExchangeResultPage({
    super.key,
    required this.orderId,
    required this.returnExchangeId,
    this.pdfController,
  });

  final String orderId;
  final String returnExchangeId;
  final SalesReturnSlipPdfController? pdfController;

  @override
  State<SalesReturnExchangeResultPage> createState() =>
      _SalesReturnExchangeResultPageState();
}

class _SalesReturnExchangeResultPageState
    extends State<SalesReturnExchangeResultPage> {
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

  void _goHome() {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.popUntil((route) => route.isFirst);
    } else {
      context.go(SalesNav.ordersList);
    }
  }

  void _viewOrderDetail() {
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

  void _viewSlipDetail() {
    SalesReturnDetailRoute(
      orderId: widget.orderId,
      returnExchangeId: widget.returnExchangeId,
    ).push(context);
  }

  void _viewSlipPreview() {
    SalesReturnPreviewRoute(
      orderId: widget.orderId,
      returnExchangeId: widget.returnExchangeId,
    ).push(context);
  }

  @override
  Widget build(BuildContext context) {
    final wide = composeUsesWebLayout(MediaQuery.sizeOf(context));

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goHome();
      },
      child: BlocProvider.value(
        value: _cubit,
        child: BlocBuilder<SalesReturnExchangeDetailCubit,
            SalesReturnExchangeDetailState>(
          builder: (context, state) {
            _pdfController.updateState(state);
            final customerId = state.orderDetail?.customer?.customerId;
            final onViewReceivable = customerId == null
                ? null
                : () => openCustomerReceivable(context, customerId);

            if (wide) {
              return SalesReturnResultWide(
                state: state,
                onGoHome: _goHome,
                onViewOrderDetail: _viewOrderDetail,
                onViewSlipDetail: _viewSlipDetail,
                onRetry: () => _cubit.refresh(),
                onViewCustomerReceivable: onViewReceivable,
              );
            }
            return SalesReturnResultNarrow(
              state: state,
              controller: _pdfController,
              onGoHome: _goHome,
              onViewOrderDetail: _viewOrderDetail,
              onViewSlip: _viewSlipPreview,
              onRetry: () => _cubit.refresh(),
              onViewCustomerReceivable: onViewReceivable,
            );
          },
        ),
      ),
    );
  }
}
