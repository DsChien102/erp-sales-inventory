import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/data/sales_checkout_repository.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/data/sales_payment_repository.dart';
import 'package:erp/features/sales/data/sales_receipt_repository.dart';
import 'package:erp/features/sales/logic/sales_compose_view.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:erp/features/sales/presentation/widgets/common/sales_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

/// SG-07 — Màn kết quả bán hàng (EP-02/US-06..07).
class SalesTransactionResultPage extends StatefulWidget {
  const SalesTransactionResultPage({
    super.key,
    required this.args,
    this.receiptRepository,
  });

  final SalesCheckoutResultArgs args;
  final SalesReceiptRepository? receiptRepository;

  @override
  State<SalesTransactionResultPage> createState() => _SalesTransactionResultPageState();
}

class _SalesTransactionResultPageState extends State<SalesTransactionResultPage> {
  late final SalesTransactionResultCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = SalesTransactionResultCubit(
      idempotencyKey: widget.args.idempotencyKey,
      storeId: widget.args.storeId,
      salesOrderId: widget.args.salesOrderId,
      checkoutRepository: GetIt.instance<SalesCheckoutRepository>(),
      orderRepository: GetIt.instance<SalesOrderRepository>(),
      paymentRepository: GetIt.instance<SalesPaymentRepository>(),
      receiptRepository:
          widget.receiptRepository ?? GetIt.instance<SalesReceiptRepository>(),
    )..load();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  void _goHome() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(SalesNav.ordersList);
    }
  }

  void _createNewOrder() {
    const SalesComposeRoute().pushReplacement(context);
  }

  void _viewOrderDetail() {
    SalesOrderDetailRoute(
      orderId: widget.args.salesOrderId,
    ).pushReplacement(context);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final wide = composeUsesWebLayout(MediaQuery.sizeOf(context));

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<SalesTransactionResultCubit, SalesTransactionResultState>(
        // Q16: listener báo toast khi thao tác tạo / in / chia sẻ PDF lỗi.
        listenWhen: (previous, current) =>
            previous.receipt.status != current.receipt.status &&
            current.receipt.status == SalesReceiptOperationStatus.error,
        listener: (context, _) {
          showSalesToast(
            context,
            title: 'Thao tác PDF thất bại',
            message: 'Không tạo được phiếu bán hàng. Vui lòng thử lại.',
            type: VToastType.danger,
          );
        },
        builder: (context, state) {
          final cubit = context.read<SalesTransactionResultCubit>();
          final isFailure = state.status == SalesTransactionResultStatus.failure;

          final body = SalesTransactionResultBody(
            onViewOrderDetail: _viewOrderDetail,
            onGoHome: _goHome,
            onCreateNewOrder: _createNewOrder,
          );

          if (wide) {
            return Scaffold(
              key: const Key('wgt_sg06_result_page'),
              backgroundColor: colors.background,
              body: body,
            );
          }

          return Scaffold(
            key: const Key('wgt_sg06_result_page'),
            backgroundColor: colors.background,
            appBar: AppBar(
              backgroundColor: colors.surface,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              automaticallyImplyLeading: false,
              title: Text(
                'Kết quả bán hàng',
                style: VTypography.headingH3.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: colors.borderDefault,
                ),
              ),
            ),
            body: body,
            bottomNavigationBar: SalesTransactionResultActionBar(
              onGoHome: _goHome,
              onCreateNewOrder: _createNewOrder,
              isErrorState: isFailure,
              onRetryLoad: cubit.retryLoad,
            ),
          );
        },
      ),
    );
  }
}
