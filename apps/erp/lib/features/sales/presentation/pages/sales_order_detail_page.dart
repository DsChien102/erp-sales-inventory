import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/einvoice/data/einvoice_configuration_repository.dart';
import 'package:erp/features/einvoice/data/einvoice_repository.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/presentation/widgets/order_einvoice_section.dart';
import 'package:erp/features/receivable/presentation/receivable_navigation.dart';
import 'package:erp/features/sales/data/return_exchange_repository.dart';
import 'package:erp/features/sales/data/sales_cancellation_repository.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/data/sales_payment_repository.dart';
import 'package:erp/features/sales/data/sales_receipt_repository.dart';
import 'package:erp/features/sales/logic/sales_order_list_view.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:erp/features/sales/presentation/support/order_einvoice_payable.dart';
import 'package:erp/features/sales/presentation/support/sales_order_detail_original_receipt_actions.dart';
import 'package:erp/features/sales/presentation/widgets/common/sales_toast.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_cancel_dialog.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_detail_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_detail_wide.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_history_view.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_payment_debt_view.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_return_list_view.dart';
import 'package:erp/features/sales/presentation/widgets/result/sales_receipt_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

/// SG-09 — Chi tiết đơn hàng (`/orders/:orderId`).
/// Rẽ khổ theo `ordersUseWebLayout`: rộng ≥ 1024 → `SalesOrderDetailWide`, hẹp → `SalesOrderDetailNarrow`.
class SalesOrderDetailPage extends StatefulWidget {
  const SalesOrderDetailPage({
    super.key,
    required this.orderId,
    this.showHistory = true,
  });

  final String orderId;
  final bool showHistory;

  @override
  State<SalesOrderDetailPage> createState() => _SalesOrderDetailPageState();
}

class _SalesOrderDetailPageState extends State<SalesOrderDetailPage> {
  late final SalesOrderDetailCubit _cubit;
  int _selectedTabIndex = 1;

  @override
  void initState() {
    super.initState();
    _cubit = SalesOrderDetailCubit(
      orderId: widget.orderId,
      orderRepository: GetIt.instance<SalesOrderRepository>(),
      receiptRepository: GetIt.instance<SalesReceiptRepository>(),
      paymentRepository: GetIt.instance<SalesPaymentRepository>(),
      cancellationRepository: GetIt.instance<SalesCancellationRepository>(),
      returnExchangeRepository: GetIt.instance<ReturnExchangeRepository>(),
      session: GetIt.instance<SessionController>(),
      eInvoiceRepository: GetIt.instance.isRegistered<EInvoiceRepository>()
          ? GetIt.instance<EInvoiceRepository>()
          : null,
    )..load();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _openActionsSheet(SalesOrderDetailVm vm) async {
    final state = _cubit.state;
    final actions = state.actions;
    if (state.actionsStatus != SalesOrderDetailSectionStatus.loaded ||
        actions == null) {
      showSalesToast(
        context,
        title: 'Không thể tải thao tác',
        message: state.actionsErrorMessage ?? 'Vui lòng thử lại sau.',
        type: VToastType.warning,
      );
      return;
    }
    final hasCollectedPayment = (state.payment?.paidTotalMinor ?? 0) > 0;

    final action = await showSalesOrderActionsSheet(
      context,
      canReturnExchange: actions.canReturnExchange,
      canCancel: actions.canCancel && !hasCollectedPayment,
      cancelDisabledReason: hasCollectedPayment
          ? 'Đơn đã có thanh toán, vui lòng đổi/trả'
          : null,
    );
    if (!mounted || action == null) return;

    switch (action) {
      case SalesOrderSheetAction.returnExchange:
        await _navigateAfterPrecheck(_cubit.requestReturnExchange);
      case SalesOrderSheetAction.cancel:
        await _startCancelFlow(vm);
    }
  }

  Future<void> _startCancelFlow(SalesOrderDetailVm vm) async {
    final state = _cubit.state;
    if (state.actionsStatus != SalesOrderDetailSectionStatus.loaded ||
        state.actions == null) {
      showSalesToast(
        context,
        title: 'Không thể tải thao tác',
        message: state.actionsErrorMessage ?? 'Vui lòng thử lại sau.',
        type: VToastType.warning,
      );
      return;
    }
    final intent = await _cubit.requestCancel();
    if (!mounted) return;
    if (intent == null) {
      _surfacePostSaleFeedback();
      return;
    }
    final cancelled = await showSalesOrderCancelDialog(
      context,
      vm: vm,
      onConfirm: (note) => _cubit.confirmCancellation(note: note),
    );
    if (!mounted || cancelled != true) return;
    await _cubit.refresh();
  }

  Future<void> _startReturnExchangeFlow() async {
    final state = _cubit.state;
    if (state.actionsStatus != SalesOrderDetailSectionStatus.loaded ||
        state.actions == null) {
      showSalesToast(
        context,
        title: 'Không thể tải thao tác',
        message: state.actionsErrorMessage ?? 'Vui lòng thử lại sau.',
        type: VToastType.warning,
      );
      return;
    }
    await _navigateAfterPrecheck(_cubit.requestReturnExchange);
  }

  Future<void> _navigateAfterPrecheck(
    Future<SalesPostSaleNavigationIntent?> Function() request,
  ) async {
    final intent = await request();
    if (!mounted) return;
    if (intent == null) {
      _surfacePostSaleFeedback();
      return;
    }

    switch (intent) {
      case SalesPostSaleNavigationIntent.cancel:
        final core = _cubit.state.core;
        if (core == null) return;
        final cancelled = await showSalesOrderCancelDialog(
          context,
          vm: core,
          onConfirm: (note) => _cubit.confirmCancellation(note: note),
        );
        if (!mounted || cancelled != true) return;
        await _cubit.refresh();
      case SalesPostSaleNavigationIntent.returnExchange:
        await SalesReturnNewRoute(orderId: widget.orderId).push(context);
        if (!mounted) return;
        await _cubit.refresh();
    }
  }

  void _surfacePostSaleFeedback() {
    final message = _cubit.state.postSaleFeedbackMessage;
    if (message == null || message.isEmpty) return;
    showSalesToast(
      context,
      title: 'Không thể tiếp tục',
      message: message,
      type: VToastType.warning,
    );
  }

  Future<void> _openReceipt() async {
    final isWide = ordersUseWebLayout(MediaQuery.sizeOf(context));
    final returns = _cubit.state.history?.returns ?? const [];
    final isOriginalTab = returns.isNotEmpty && _selectedTabIndex == 0;

    if (isWide) {
      await _openReceiptWide(isOriginalTab: isOriginalTab);
      return;
    }

    final vm = _cubit.state.core;
    final receiptNumber = _cubit.state.receipt.value?.document.receiptNumber;
    final subtitle = vm == null
        ? null
        : (receiptNumber != null && receiptNumber.trim().isNotEmpty)
            ? '$receiptNumber · Đơn ${vm.orderNumber}'
            : 'Đơn ${vm.orderNumber}';

    final sheetAction = await showSalesResultReceiptSheet(
      context,
      subtitle: subtitle,
    );
    if (!mounted || sheetAction == null) return;

    if (isOriginalTab) {
      await SalesOrderDetailOriginalReceiptActions.open(
        context: context,
        cubit: _cubit,
        action: sheetAction,
        issueMessage: _receiptIssueMessage,
      );
      return;
    }

    try {
      if (sheetAction == SalesResultReceiptAction.view) {
        final receipt = await _cubit.viewReceipt();
        if (!mounted) return;
        if (_surfaceReceiptFeedback()) return;
        if (receipt == null) return;
        await SalesOrderPreviewRoute(
          orderId: widget.orderId,
          $extra: receipt,
        ).push(context);
        return;
      }
      if (sheetAction == SalesResultReceiptAction.print) {
        await _printReceipt();
        return;
      }
      if (sheetAction == SalesResultReceiptAction.share) {
        await _shareReceipt();
      }
    } catch (_) {
      if (!mounted) return;
      showSalesToast(
        context,
        title: 'Thao tác phiếu thất bại',
        message: 'Không tạo được phiếu bán hàng. Vui lòng thử lại.',
        type: VToastType.danger,
      );
    }
  }

  Future<void> _openReceiptWide({required bool isOriginalTab}) async {
    try {
      if (isOriginalTab) {
        final receipt = await _cubit.viewOriginalReceipt();
        if (!mounted) return;
        if (_surfaceReceiptFeedback()) return;
        await showSalesReceiptDialog(
          context,
          document: receipt,
          onPrint: () => SalesOrderDetailOriginalReceiptActions.open(
            context: context,
            cubit: _cubit,
            action: SalesResultReceiptAction.print,
            issueMessage: _receiptIssueMessage,
          ),
          onShare: () => SalesOrderDetailOriginalReceiptActions.open(
            context: context,
            cubit: _cubit,
            action: SalesResultReceiptAction.share,
            issueMessage: _receiptIssueMessage,
          ),
        );
        return;
      }

      final receipt = await _cubit.viewReceipt();
      if (!mounted) return;
      if (_surfaceReceiptFeedback()) return;
      if (receipt == null) return;
      await showSalesReceiptDialog(
        context,
        document: receipt.document,
        onPrint: _printReceipt,
        onShare: _shareReceipt,
      );
    } catch (_) {
      if (!mounted) return;
      showSalesToast(
        context,
        title: 'Thao tác phiếu thất bại',
        message: 'Không tạo được phiếu bán hàng. Vui lòng thử lại.',
        type: VToastType.danger,
      );
    }
  }

  Future<void> _printReceipt() async {
    await _cubit.printReceipt((document) async {
      final pdfBytes = await SalesReceiptPdfGenerator.generate(document);
      if (!mounted) return;
      await SalesPdfRunner.print(
        context: context,
        bytes: pdfBytes,
        name: SalesReceiptPdfGenerator.sanitizeFileName(document.receiptNumber),
      );
    });
    if (!mounted) return;
    _surfaceReceiptFeedback();
  }

  Future<void> _shareReceipt() async {
    await _cubit.shareReceipt((document) async {
      final pdfBytes = await SalesReceiptPdfGenerator.generate(document);
      if (!mounted) return;
      await SalesPdfRunner.share(
        context: context,
        bytes: pdfBytes,
        filename: SalesReceiptPdfGenerator.sanitizeFileName(document.receiptNumber),
      );
    });
    if (!mounted) return;
    _surfaceReceiptFeedback();
  }

  Future<void> _openEInvoice(SalesOrderDetailVm vm) async {
    if (!GetIt.instance.isRegistered<EInvoiceRepository>()) {
      showSalesToast(
        context,
        title: 'Không thể mở hóa đơn điện tử',
        message: 'Chức năng hóa đơn điện tử chưa được cấu hình.',
        type: VToastType.warning,
      );
      return;
    }
    await _cubit.refresh();
  }

  bool _surfaceReceiptFeedback() {
    final receipt = _cubit.state.receipt;
    if (receipt.status == SalesReceiptOperationStatus.error) {
      showSalesToast(
        context,
        title: 'Thao tác phiếu thất bại',
        message: _receiptIssueMessage(receipt.issue),
        type: VToastType.danger,
      );
      return true;
    }
    if (receipt.status == SalesReceiptOperationStatus.activityWarning) {
      showSalesToast(
        context,
        title: 'Đã xử lý trên thiết bị',
        message: 'Cần đồng bộ hoạt động phiếu. Bạn có thể thử lại.',
        type: VToastType.warning,
      );
      return true;
    }
    return false;
  }

  String _receiptIssueMessage(SalesTransactionResultIssue? issue) {
    return switch (issue) {
      SalesTransactionResultIssue.permissionDenied =>
        'Bạn không có quyền thao tác phiếu bán hàng.',
      SalesTransactionResultIssue.projectionPending =>
        'Dữ liệu phiếu đang đồng bộ. Vui lòng thử lại sau.',
      SalesTransactionResultIssue.staleVersion =>
        'Đơn hàng đã thay đổi. Hãy tải lại chi tiết rồi thử lại.',
      SalesTransactionResultIssue.dependencyUnavailable =>
        'Dịch vụ phiếu tạm thời không khả dụng. Vui lòng thử lại.',
      SalesTransactionResultIssue.contextInvalid =>
        'Thiếu ngữ cảnh đơn hàng để tạo phiếu.',
      _ => 'Không thể hoàn tất thao tác phiếu. Vui lòng thử lại.',
    };
  }

  void _openPaymentDebt(SalesOrderDetailVm vm, SalesOrderPaymentVm payment) {
    openSalesOrderPaymentDebt(
      context,
      orderNumber: vm.orderNumber,
      customerName: vm.customerName,
      payment: payment,
      onCloseDetail: _handleBack,
    );
  }

  void _openHistory(SalesOrderDetailVm vm, SalesOrderHistoryVm history) {
    openSalesOrderHistory(
      context,
      orderNumber: vm.orderNumber,
      customerName: vm.customerName,
      history: history,
      fallbackActorName: vm.sellerName,
      onCloseDetail: _handleBack,
    );
  }

  void _openReturnList(
    SalesOrderDetailVm vm,
    List<SalesReturnExchangeSlipItemVm> returns,
  ) {
    openSalesOrderReturnList(
      context,
      orderId: vm.orderId,
      orderNumber: vm.orderNumber,
      customerName: vm.customerName,
      returns: returns,
      onOpenReturnDetail: (returnExchangeId) {
        SalesReturnDetailRoute(
          orderId: vm.orderId,
          returnExchangeId: returnExchangeId,
        ).push(context);
      },
      onCloseDetail: _handleBack,
    );
  }

  void _handleBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go(SalesNav.ordersList);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = ordersUseWebLayout(MediaQuery.sizeOf(context));
    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<SalesOrderDetailCubit, SalesOrderDetailState>(
        builder: (context, state) {
          final vm = state.core;
          final returns = state.history?.returns ?? const [];
          final effectiveTab = returns.isEmpty ? 0 : _selectedTabIndex;
          final eInvoiceSection = vm != null &&
                  GetIt.instance.isRegistered<EInvoiceRepository>() &&
                  GetIt.instance.isRegistered<EInvoiceConfigurationRepository>()
              ? OrderEInvoiceSection(
                  key: const Key('btn_sg08_einvoice'),
                  salesOrderId: vm.orderId,
                  orderVersion: vm.orderVersion,
                  orderCode: vm.orderNumber,
                  orderTotalFormatted: MoneyFormatter.formatMinor(
                    OrderEInvoicePayable.minor(
                      originalTotalMinor: vm.totalAmountMinor,
                      currentPayableMinor: state.payment?.orderTotalMinor,
                      currentHoldingTotals: [
                        for (final item in vm.currentItems) item.totalAmountMinor,
                      ],
                      hasReturnOrExchange: returns.isNotEmpty,
                    ),
                  ),
                  customerLabel: vm.customerName,
                  initialProjection:
                      state.eInvoiceProjection ??
                      OrderInvoiceProjectionDto(
                        salesOrderId: vm.orderId,
                        issuanceDisplayState: IssuanceDisplayState.notIssued,
                        actions: const [],
                      ),
                  hasLoadedInitialProjection: state.eInvoiceProjection != null,
                  repository: GetIt.instance<EInvoiceRepository>(),
                  configurationRepository:
                      GetIt.instance<EInvoiceConfigurationRepository>(),
                  buyerPartnerId: vm.customerId,
                  rowBuilder: (ctx, view, onTap) {
                    final colors = ctx.vColors;
                    if (wide) {
                      return SalesWebDocRow(
                        icon: VIcons.fileCheck,
                        title: view.title,
                        subtitle: view.subtitle,
                        subtitleColor: view.subtitleWarn ? colors.warning : null,
                        trailing: VBadge(
                          label: view.badgeLabel,
                          tone: view.badgeTone,
                          isSmall: true,
                        ),
                        onTap: onTap,
                      );
                    }
                    return SalesDetailDocRow(
                      icon: VIcons.fileCheck,
                      title: view.title,
                      subtitle: view.subtitle,
                      subtitleColor: view.subtitleWarn ? colors.warning : null,
                      extra: VBadge(
                        label: view.badgeLabel,
                        tone: view.badgeTone,
                      ),
                      onTap: onTap,
                    );
                  },
                )
              : null;

          final onOpenCustomerReceivable = vm == null || vm.customerId == null
              ? null
              : () async {
                  await openCustomerReceivable(context, vm.customerId!);
                  if (mounted) await _cubit.refresh();
                };

          final body = wide
              ? SalesOrderDetailWide(
                  state: state,
                  selectedTab: effectiveTab,
                  onTab: (index) => setState(() => _selectedTabIndex = index),
                  onClose: _handleBack,
                  onOpenActions: () {
                    if (vm != null) _openActionsSheet(vm);
                  },
                  onReturnExchange: _startReturnExchangeFlow,
                  onCancel: () {
                    if (vm != null) _startCancelFlow(vm);
                  },
                  onOpenPaymentDebt: () {
                    final payment = state.payment;
                    if (vm == null || payment == null) return;
                    _openPaymentDebt(vm, payment);
                  },
                  onOpenReturnList: () {
                    if (vm == null || returns.isEmpty) return;
                    _openReturnList(vm, returns);
                  },
                  onOpenHistory: () {
                    final history = state.history;
                    if (vm == null || history == null) return;
                    _openHistory(vm, history);
                  },
                  onOpenReceipt: _openReceipt,
                  onOpenCustomerReceivable: onOpenCustomerReceivable,
                  eInvoiceSection: eInvoiceSection,
                  onOpenEInvoice: vm == null ? null : () => _openEInvoice(vm),
                  onRetryPayment: _cubit.retryPaymentSection,
                  onRetryHistory: _cubit.retryHistorySection,
                  onRetryCancellation: _cubit.retryCancellationSection,
                  onRetryLoad: _cubit.load,
                )
              : SalesOrderDetailNarrow(
                  state: state,
                  selectedTab: effectiveTab,
                  onTab: (index) => setState(() => _selectedTabIndex = index),
                  onClose: _handleBack,
                  onOpenActions: () {
                    if (vm != null) _openActionsSheet(vm);
                  },
                  onReturnExchange: _startReturnExchangeFlow,
                  onCancel: () {
                    if (vm != null) _startCancelFlow(vm);
                  },
                  onOpenPaymentDebt: () {
                    final payment = state.payment;
                    if (vm == null || payment == null) return;
                    _openPaymentDebt(vm, payment);
                  },
                  onOpenReturnList: () {
                    if (vm == null || returns.isEmpty) return;
                    _openReturnList(vm, returns);
                  },
                  onOpenHistory: () {
                    final history = state.history;
                    if (vm == null || history == null) return;
                    _openHistory(vm, history);
                  },
                  onOpenReceipt: _openReceipt,
                  onOpenCustomerReceivable: onOpenCustomerReceivable,
                  eInvoiceSection: eInvoiceSection,
                  onOpenEInvoice: vm == null ? null : () => _openEInvoice(vm),
                  onRetryPayment: _cubit.retryPaymentSection,
                  onRetryHistory: _cubit.retryHistorySection,
                  onRetryCancellation: _cubit.retryCancellationSection,
                  onRetryLoad: _cubit.load,
                );

          return PopScope(
            canPop: Navigator.of(context).canPop(),
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) context.go(SalesNav.ordersList);
            },
            child: body,
          );
        },
      ),
    );
  }
}
