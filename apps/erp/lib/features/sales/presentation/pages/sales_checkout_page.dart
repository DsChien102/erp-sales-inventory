import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/iam/data/payment_account_repository.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/data/sales_checkout_repository.dart';
import 'package:erp/features/sales/logic/sales_compose_view.dart';
import 'package:erp/features/sales/logic/sales_transfer_account_cubit.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:erp/features/sales/presentation/support/sales_checkout_exit_guard.dart';
import 'package:erp/features/sales/presentation/widgets/checkout/sales_checkout_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/checkout/sales_checkout_wide.dart';
import 'package:erp/features/sales/presentation/widgets/common/sales_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

/// SG-06 — Thanh toán (Group D finalize + D-04…D-09 uncertain-result recovery).
class SalesCheckoutPage extends StatefulWidget {
  const SalesCheckoutPage({
    super.key,
    required this.args,
    this.now,
  });

  final SalesCheckoutDraftArgs args;

  /// Mốc "hôm nay" của date picker để golden test không trôi (T5-F4 Q12).
  final DateTime Function()? now;

  @override
  State<SalesCheckoutPage> createState() => _SalesCheckoutPageState();
}

class _SalesCheckoutPageState extends State<SalesCheckoutPage> {
  late final SalesCheckoutCubit _cubit;
  final TextEditingController _transactionCodeController = TextEditingController();
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _cubit = SalesCheckoutCubit(
      args: widget.args,
      repository: GetIt.instance<SalesCheckoutRepository>(),
      session: GetIt.instance<SessionController>(),
      activeStoreContext: _SalesCheckoutActiveStoreAdapter(
        GetIt.instance<SessionController>(),
      ),
    )..load();
    _syncCodeController(_cubit.state.vm);
    SalesCheckoutExitGuard.isLocked = _isExitLocked;
  }

  @override
  void dispose() {
    if (SalesCheckoutExitGuard.isLocked == _isExitLocked) {
      SalesCheckoutExitGuard.isLocked = null;
    }
    _transactionCodeController.dispose();
    _cubit.close();
    super.dispose();
  }

  bool _isExitLocked() {
    if (_leaving) return false;
    final attempt = _cubit.state.attemptStatus;
    return attempt == SalesCheckoutAttemptStatus.submitting ||
        attempt == SalesCheckoutAttemptStatus.recovering ||
        attempt == SalesCheckoutAttemptStatus.unknown;
  }

  void _syncCodeController(SalesCheckoutVm vm) {
    final value = vm.transactionCode ?? '';
    if (_transactionCodeController.text == value) return;
    _transactionCodeController.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  Future<void> _openMoneyKeypad({required bool isCash}) async {
    final vm = _cubit.state.vm;
    final currentAmountMinor = isCash ? vm.cashPaidMinor : vm.bankPaidMinor;
    final raw = await showVNumericKeypadSheet(
      context: context,
      mode: VNumericKeypadMode.money,
      initialRaw: currentAmountMinor.toString(),
      title: isCash ? 'Nhập số tiền mặt' : 'Nhập số tiền chuyển khoản',
      unitLabel: 'Đơn vị: VND',
      allowDecimal: false,
      tone: VComponentTone.success,
    );
    if (!mounted || raw == null) return;
    final amount = int.tryParse(raw) ?? 0;
    if (isCash) {
      _cubit.updateCashAmount(amount);
    } else {
      _cubit.updateBankAmount(amount);
    }
  }

  void _returnToCompose() {
    _leaving = true;
    if (context.canPop()) {
      context.pop();
    } else {
      const SalesComposeRoute().go(context);
    }
  }

  void _goToOrders() {
    _leaving = true;
    context.go(SalesNav.ordersList);
  }

  void _handleBack() {
    final attempt = _cubit.state.attemptStatus;
    if (attempt == SalesCheckoutAttemptStatus.submitting ||
        attempt == SalesCheckoutAttemptStatus.recovering) {
      return;
    }
    if (attempt == SalesCheckoutAttemptStatus.unknown) {
      _goToOrders();
      return;
    }
    _returnToCompose();
  }

  Future<void> _confirmFinalize() async {
    final action = await showSalesCheckoutFinalizeSheet(context);
    if (!mounted || action != SalesCheckoutFinalizeAction.confirm) return;
    await _cubit.finalizeCheckout();
  }

  void _openResult(SalesCheckoutState state) {
    final result = state.checkoutResult;
    if (result == null || result.salesOrderId.isEmpty) return;
    _leaving = true;
    SalesResultRoute(
      orderId: result.salesOrderId,
      $extra: SalesCheckoutResultArgs(result: result, storeId: state.attempt!.request.storeId),
    ).go(context);
  }

  /// Surfaces precheck/attempt outcomes. D-04 (`precheckError`) and D-09 (`blocked`)
  /// render inline instead of as toasts (T5-F4 Q6, Q7).
  void _handleStateFeedback(BuildContext context, SalesCheckoutState state) {
    switch (state.attemptStatus) {
      case SalesCheckoutAttemptStatus.succeeded:
        _openResult(state);
        return;
      case SalesCheckoutAttemptStatus.failure:
        showSalesToast(
          context,
          title: 'Chưa hoàn tất được đơn',
          message: state.attemptErrorMessage ?? 'Không thể hoàn tất đơn.',
          type: VToastType.danger,
          onTap: _cubit.checkAttemptAgain,
        );
        return;
      case SalesCheckoutAttemptStatus.conflict:
        showSalesToast(
          context,
          title: 'Yêu cầu bị xung đột',
          message: state.attemptErrorMessage ?? 'Vui lòng tải lại đơn.',
          type: VToastType.danger,
          onTap: _returnToCompose,
        );
        return;
      case SalesCheckoutAttemptStatus.blocked:
      case SalesCheckoutAttemptStatus.unknown:
        // D-08 / D-09 thay cả thân màn, không hiện toast (Q7).
        return;
      case SalesCheckoutAttemptStatus.idle ||
          SalesCheckoutAttemptStatus.submitting ||
          SalesCheckoutAttemptStatus.recovering:
        break;
    }
    switch (state.status) {
      case SalesCheckoutStatus.blocked:
        showSalesToast(
          context,
          title: 'Chưa đủ điều kiện thanh toán',
          message: _blockerMessage(state),
          type: VToastType.danger,
        );
      case SalesCheckoutStatus.failure:
        // D-04: banner đỏ + nút "Thử lại" đầu thân, không toast (Q6).
        break;
      case SalesCheckoutStatus.initial ||
          SalesCheckoutStatus.prechecking ||
          SalesCheckoutStatus.ready:
        break;
    }
  }

  String _blockerMessage(SalesCheckoutState state) {
    final blockers = state.precheck?.blockers ?? const <SalesBlockerDto>[];
    if (blockers.isEmpty) {
      return state.errorMessage ?? 'Đơn chưa đủ điều kiện thanh toán.';
    }
    return blockers.map(_localizedBlockerMessage).join('\n');
  }

  String _localizedBlockerMessage(SalesBlockerDto blocker) {
    return switch (blocker.code) {
      'PRODUCT_NOT_SELLABLE' => 'Sản phẩm đã ngừng bán. Vui lòng quay lại đơn.',
      _ => switch (blocker.message) {
        'Paid amount cannot exceed the checkout total.' =>
          'Số tiền thanh toán không được vượt quá tổng cần trả.',
        _ => blocker.message,
      },
    };
  }

  @override
  Widget build(BuildContext context) {
    final now = (widget.now ?? DateTime.now)();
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
      child: BlocConsumer<SalesCheckoutCubit, SalesCheckoutState>(
        listenWhen: (previous, current) =>
            previous.status != current.status ||
            previous.attemptStatus != current.attemptStatus,
        listener: _handleStateFeedback,
        builder: (context, state) {
          _syncCodeController(state.vm);
          final attempt = state.attemptStatus;
          final blockPop = attempt == SalesCheckoutAttemptStatus.submitting ||
              attempt == SalesCheckoutAttemptStatus.recovering ||
              attempt == SalesCheckoutAttemptStatus.unknown;

          return PopScope(
            canPop: !blockPop,
            onPopInvokedWithResult: (didPop, _) {
              if (didPop) return;
              if (attempt == SalesCheckoutAttemptStatus.unknown) {
                _goToOrders();
              }
            },
            child: wide
                ? SalesCheckoutWide(
                    state: state,
                    args: widget.args,
                    now: now,
                    transactionCodeController: _transactionCodeController,
                    onMode: _cubit.selectPaymentMode,
                    onCashChanged: _cubit.updateCashAmount,
                    onBankChanged: _cubit.updateBankAmount,
                    onPercent: _cubit.selectPercent,
                    onCodeChanged: _cubit.updateTransactionCode,
                    onDueDate: _cubit.updateDueDate,
                    onContinue: _confirmFinalize,
                    onRetryPrecheck: _cubit.retryPrecheck,
                    onCheckAgain: _cubit.checkAttemptAgain,
                    onBackToCompose: _returnToCompose,
                    onBack: _handleBack,
                  )
                : SalesCheckoutNarrow(
                    state: state,
                    args: widget.args,
                    now: now,
                    transactionCodeController: _transactionCodeController,
                    onMode: _cubit.selectPaymentMode,
                    onCashChanged: _cubit.updateCashAmount,
                    onBankChanged: _cubit.updateBankAmount,
                    onEditAmount: _openMoneyKeypad,
                    onPercent: _cubit.selectPercent,
                    onCodeChanged: _cubit.updateTransactionCode,
                    onDueDate: _cubit.updateDueDate,
                    onContinue: _confirmFinalize,
                    onRetryPrecheck: _cubit.retryPrecheck,
                    onCheckAgain: _cubit.checkAttemptAgain,
                    onBackToCompose: _returnToCompose,
                    onBack: _handleBack,
                  ),
          );
        },
      ),
    );
  }
}

final class _SalesCheckoutActiveStoreAdapter implements ISalesActiveStoreContext {
  const _SalesCheckoutActiveStoreAdapter(this._inner);

  final SessionController _inner;

  @override
  String? get activeStoreId => _inner.activeStoreId;

  @override
  Future<String> requireActiveStoreId() => _inner.requireActiveStoreId();
}
