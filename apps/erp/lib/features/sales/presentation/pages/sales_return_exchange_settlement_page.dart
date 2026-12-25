import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/iam/data/payment_account_repository.dart';
import 'package:erp/features/sales/data/return_exchange_repository.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/logic/sales_compose_view.dart';
import 'package:erp/features/sales/logic/sales_transfer_account_cubit.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_view.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:erp/features/sales/presentation/widgets/sales_receivable_changed_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../widgets/return_exchange/sales_return_settle_narrow.dart';
import '../widgets/return_exchange/sales_return_settle_wide.dart';

/// SG-13 — Quyết toán chênh lệch đổi/trả (thin composition root, T5-F7 Q1, Q16, Q21, Q22, Q25).
class SalesReturnExchangeSettlementPage extends StatefulWidget {
  const SalesReturnExchangeSettlementPage({
    super.key,
    required this.orderId,
    required this.returnExchangeId,
  });

  final String orderId;
  final String returnExchangeId;

  @override
  State<SalesReturnExchangeSettlementPage> createState() =>
      _SalesReturnExchangeSettlementPageState();
}

class _SalesReturnExchangeSettlementPageState
    extends State<SalesReturnExchangeSettlementPage> {
  late final SalesReturnExchangeSettlementCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = SalesReturnExchangeSettlementCubit(
      orderId: widget.orderId,
      returnExchangeId: widget.returnExchangeId,
      returnExchangeRepository: GetIt.instance<ReturnExchangeRepository>(),
      orderRepository: GetIt.instance<SalesOrderRepository>(),
      session: GetIt.instance<SessionController>(),
    )..loadAndEvaluate();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _handleConfirmSettlement(bool wide) async {
    final settlement = _cubit.state.effectiveSettlement;
    if (settlement == null) return;

    final copy = returnConfirmCopy(_cubit.state, wide: wide);
    final confirm = await showSalesReturnConfirmSettlement(
      context,
      copy: copy,
    );
    if (confirm != true || !mounted) return;

    final outcome = await _cubit.confirm();
    if (!mounted || outcome == null) return;

    if (outcome.kind == SalesReturnExchangeResultKind.confirmed ||
        outcome.kind == SalesReturnExchangeResultKind.processing) {
      SalesReturnResultRoute(
        orderId: widget.orderId,
        returnExchangeId: widget.returnExchangeId,
      ).pushReplacement(context);
    }
  }

  Future<void> _showReceivableChanged(String message) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SalesReceivableChangedDialog(title: message),
    );
    if (mounted) _cubit.loadAndEvaluate();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _cubit.state.paymentDueDate ?? today,
      firstDate: today,
      lastDate: DateTime(today.year + 2, today.month, today.day),
    );
    if (picked != null && mounted) {
      _cubit.updatePaymentDueDate(picked);
    }
  }

  void _handleSettledNowChanged(int? minor) {
    if (minor == null) return;
    _cubit.updateSettledNow(minor);
    final s = _cubit.state.effectiveSettlement;
    if (s != null &&
        minor >= s.customerCollectMinor &&
        _cubit.state.paymentDueDate != null) {
      _cubit.updatePaymentDueDate(null);
    }
  }

  bool _showConfirmBar(SalesReturnExchangeSettlementStatus status) {
    return status == SalesReturnExchangeSettlementStatus.ready ||
        status == SalesReturnExchangeSettlementStatus.stale ||
        status == SalesReturnExchangeSettlementStatus.retryableFailure ||
        status == SalesReturnExchangeSettlementStatus.confirming;
  }

  @override
  Widget build(BuildContext context) {
    final wide = composeUsesWebLayout(MediaQuery.sizeOf(context));

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _cubit),
        // Lười: chỉ đọc tài khoản khi khung QR hiện ra lần đầu.
        BlocProvider(
          create: (_) => SalesTransferAccountCubit(
            repository: GetIt.instance<PaymentAccountRepository>(),
            canSetUp: GetIt.instance<SessionController>().isOwner,
          )..load(),
        ),
      ],
      child: BlocConsumer<SalesReturnExchangeSettlementCubit,
          SalesReturnExchangeSettlementState>(
        listenWhen: (a, b) => !a.receivableChanged && b.receivableChanged,
        listener: (context, state) => _showReceivableChanged(
          state.screenError ?? 'Công nợ của khách vừa thay đổi. Hãy tải lại quyết toán.',
        ),
        builder: (context, state) {
          final isConfirming =
              state.status == SalesReturnExchangeSettlementStatus.confirming;
          final showBar = state.effectiveSettlement != null && _showConfirmBar(state.status);

          return PopScope(
            canPop: !isConfirming,
            child: wide
                ? SalesReturnSettleWide(
                    state: state,
                    onBack: () => Navigator.maybePop(context),
                    onBackToReturn: () => Navigator.of(context).pop(true),
                    onReload: _cubit.loadAndEvaluate,
                    onSettledNowChanged: _handleSettledNowChanged,
                    onPaymentMethodChanged: _cubit.updatePaymentMethod,
                    onDueDateChanged: _cubit.updatePaymentDueDate,
                    onToggleOffsetTarget: _cubit.toggleOffsetTarget,
                    onConfirm: () => _handleConfirmSettlement(true),
                  )
                : SalesReturnSettleNarrow(
                    state: state,
                    showConfirmBar: showBar,
                    onBack: () => Navigator.maybePop(context),
                    onBackToReturn: () => Navigator.of(context).pop(true),
                    onReload: _cubit.loadAndEvaluate,
                    onSettledNowChanged: _handleSettledNowChanged,
                    onPaymentMethodChanged: _cubit.updatePaymentMethod,
                    onPickDueDate: _pickDueDate,
                    onToggleOffsetTarget: _cubit.toggleOffsetTarget,
                    onConfirm: () => _handleConfirmSettlement(false),
                  ),
          );
        },
      ),
    );
  }
}
