import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/logic/sales_draft_list_view.dart';
import 'package:erp/features/sales/logic/sales_order_detail_state.dart';
import 'package:erp/features/sales/logic/sales_order_detail_view.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_order_detail_vm.dart';
import 'package:flutter/material.dart';

import 'sales_order_detail_parts.dart';

/// SG-09 Chi tiết đơn hàng — bố cục iPhone (< 1024), theo `detail.js` + `t5.css:1944-2000`.
class SalesOrderDetailNarrow extends StatelessWidget {
  const SalesOrderDetailNarrow({
    super.key,
    required this.state,
    required this.selectedTab,
    required this.onTab,
    required this.onClose,
    required this.onOpenActions,
    required this.onReturnExchange,
    required this.onCancel,
    required this.onOpenPaymentDebt,
    required this.onOpenReturnList,
    required this.onOpenHistory,
    required this.onOpenReceipt,
    this.onOpenCustomerReceivable,
    this.eInvoiceSection,
    this.onOpenEInvoice,
    required this.onRetryPayment,
    required this.onRetryHistory,
    required this.onRetryCancellation,
    required this.onRetryLoad,
  });

  final SalesOrderDetailState state;
  final int selectedTab;
  final ValueChanged<int> onTab;
  final VoidCallback onClose;
  final VoidCallback onOpenActions;
  final VoidCallback onReturnExchange;
  final VoidCallback onCancel;
  final VoidCallback onOpenPaymentDebt;
  final VoidCallback onOpenReturnList;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenReceipt;
  final VoidCallback? onOpenCustomerReceivable;
  final Widget? eInvoiceSection;
  final VoidCallback? onOpenEInvoice;
  final VoidCallback onRetryPayment;
  final VoidCallback onRetryHistory;
  final VoidCallback onRetryCancellation;
  final VoidCallback onRetryLoad;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final vm = state.core;
    final isLoaded = state.status == SalesOrderDetailStatus.loaded && vm != null;

    if (!isLoaded) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: _buildAppBar(context),
        body: SalesDetailStatusView(
          status: state.status == SalesOrderDetailStatus.loaded
              ? SalesOrderDetailStatus.error
              : state.status,
          onClose: onClose,
          onRetry: onRetryLoad,
        ),
      );
    }

    final returns = state.history?.returns ?? const [];
    final hasReturns = returns.isNotEmpty;
    final effectiveTab = hasReturns ? selectedTab : 0;
    final showCurrentHoldings = effectiveTab == 1;
    final lines = (showCurrentHoldings && vm.currentItems.isNotEmpty) ? vm.currentItems : vm.items;
    final money = orderDetailMoney(
      vm: vm,
      payment: state.payment,
      showCurrentHoldings: showCurrentHoldings,
      hasReturns: hasReturns,
    );
    final actionsReady =
        state.actionsStatus != SalesOrderDetailSectionStatus.idle &&
        state.actionsStatus != SalesOrderDetailSectionStatus.loading;

    return Scaffold(
      key: const Key('wgt_sg08_order_detail_page'),
      backgroundColor: colors.background,
      appBar: _buildAppBar(context),
      bottomNavigationBar: vm.isCancelled
          ? null
          : _NarrowActionBar(
              ready: actionsReady,
              onPressed: onOpenActions,
            ),
      body: Column(
        children: [
          if (hasReturns)
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(bottom: BorderSide(color: colors.borderDefault)),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ), // t5.css:1355
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720), // Q5
                  child: _DetailSegment(
                    key: const Key('wgt_sg08_order_detail_tabs'),
                    selectedIndex: effectiveTab,
                    onChanged: onTab,
                  ),
                ),
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16), // t5.css:1359
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720), // Q5
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Band(vm: vm),
                      if (vm.isCancelled) ...[
                        SalesDetailCancelReasonBlock(
                          cancellation: state.cancellation,
                          status: state.cancellationStatus,
                          errorMessage: state.cancellationErrorMessage,
                          onRetry: onRetryCancellation,
                        ),
                        const SizedBox(height: 8), // t5.css:1367
                      ],
                      _SummaryCard(
                        vm: vm,
                        money: money,
                        paymentStatus: state.paymentStatus,
                        paymentErrorMessage: state.paymentErrorMessage,
                        onOpenCustomerReceivable: onOpenCustomerReceivable,
                        onOpenPaymentDebt: onOpenPaymentDebt,
                        onRetryPayment: onRetryPayment,
                      ),
                      const _SectionCaption(
                        text: null,
                        prefix: 'Sản phẩm',
                        count: null,
                      ).withLines(lines.length),
                      _ProductsGroup(lines: lines),
                      const _SectionCaption(text: 'Chứng từ & hóa đơn'),
                      _DocumentsGroup(
                        vm: vm,
                        historyStatus: state.historyStatus,
                        historyErrorMessage: state.historyErrorMessage,
                        returnSlips: returns,
                        eInvoiceSection: eInvoiceSection,
                        onOpenReceipt: onOpenReceipt,
                        onOpenEInvoice: onOpenEInvoice,
                        onOpenReturnList: onOpenReturnList,
                        onOpenHistory: onOpenHistory,
                        onRetryHistory: onRetryHistory,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) => salesDetailNarrowAppBar(
    context,
    title: 'Chi tiết đơn hàng',
    onBack: onClose,
    backKey: const Key('btn_order_detail_back'),
  );
}

class _DetailSegment extends StatelessWidget {
  const _DetailSegment({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    const labels = ['Đơn gốc', 'Sau đổi/trả'];
    return Container(
      padding: const EdgeInsets.all(2), // t5.css:1356
      decoration: BoxDecoration(
        color: VColors.neutral100,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Expanded(
              child: Semantics(
                button: true,
                selected: i == selectedIndex,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(i),
                  child: Container(
                    height: 30, // t5.css:1357
                    alignment: Alignment.center,
                    decoration: i == selectedIndex
                        ? BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(7),
                            boxShadow: [
                              BoxShadow(
                                color: VColors.neutral900.withValues(alpha: 0.12),
                                blurRadius: 2,
                                offset: const Offset(0, 1),
                              ),
                              BoxShadow(
                                color: VColors.neutral900.withValues(alpha: 0.04),
                                blurRadius: 1,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          )
                        : null,
                    child: Text(
                      labels[i],
                      style: VTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                        color: i == selectedIndex ? colors.textPrimary : colors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Band extends StatelessWidget {
  const _Band({required this.vm});

  final SalesOrderDetailVm vm;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final cancelled = vm.isCancelled;
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 2, 2, 10), // t5.css:1361
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                vm.orderNumber,
                style: TextStyle(
                  fontSize: 20, // t5.css:1362
                  height: 26 / 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: colors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 20, // t5.css:1363
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: cancelled ? colors.dangerBg : colors.surfaceBrand,
                  borderRadius: BorderRadius.circular(VRadius.pill),
                ),
                child: Text(
                  cancelled ? 'Đã hủy' : 'Hoàn tất',
                  style: TextStyle(
                    fontSize: 11, // t5.css:1363
                    fontWeight: FontWeight.w600,
                    color: cancelled ? colors.danger : colors.textBrand,
                  ),
                ),
              ),
            ],
          ),
          Text(
            orderDetailAtLabel(vm.createdAtFormatted),
            style: VTypography.caption.copyWith(
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.vm,
    required this.money,
    required this.paymentStatus,
    this.paymentErrorMessage,
    this.onOpenCustomerReceivable,
    required this.onOpenPaymentDebt,
    required this.onRetryPayment,
  });

  final SalesOrderDetailVm vm;
  final SalesOrderDetailMoney money;
  final SalesOrderDetailSectionStatus paymentStatus;
  final String? paymentErrorMessage;
  final VoidCallback? onOpenCustomerReceivable;
  final VoidCallback onOpenPaymentDebt;
  final VoidCallback onRetryPayment;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final walkIn = vm.customerId == null;
    final phone = vm.customerPhone.trim();
    final cancelled = vm.isCancelled;

    final Widget moneyBody = switch (paymentStatus) {
      SalesOrderDetailSectionStatus.idle ||
      SalesOrderDetailSectionStatus.loading => const SalesDetailSectionSpinner(
        text: 'Đang tải thanh toán & công nợ…',
      ),
      SalesOrderDetailSectionStatus.blocked => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MoneyRow(
            label: 'Tổng đơn',
            value: MoneyFormatter.formatMinor(money.total),
            isTotal: true,
            muted: cancelled,
          ),
          SalesDetailSectionMessage(
            text: paymentErrorMessage ?? 'Bạn không có quyền xem thanh toán của đơn này.',
          ),
        ],
      ),
      SalesOrderDetailSectionStatus.projectionPending => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MoneyRow(
            label: 'Tổng đơn',
            value: MoneyFormatter.formatMinor(money.total),
            isTotal: true,
            muted: cancelled,
          ),
          SalesDetailSectionMessage(
            text: paymentErrorMessage ?? 'Thanh toán đang đồng bộ. Thử lại sau.',
            onRetry: onRetryPayment,
          ),
        ],
      ),
      SalesOrderDetailSectionStatus.error => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MoneyRow(
            label: 'Tổng đơn',
            value: MoneyFormatter.formatMinor(money.total),
            isTotal: true,
            muted: cancelled,
          ),
          SalesDetailSectionMessage(
            text: paymentErrorMessage ?? 'Không tải được thanh toán & công nợ.',
            onRetry: onRetryPayment,
          ),
        ],
      ),
      SalesOrderDetailSectionStatus.loaded => Column(
        key: const Key('wgt_sg08_payment'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MoneyRow(
            label: 'Tổng đơn',
            value: MoneyFormatter.formatMinor(money.total),
            isTotal: true,
            muted: cancelled,
          ),
          _MoneyRow(
            label: 'Đã thanh toán',
            value: MoneyFormatter.formatMinor(money.paid ?? 0),
            muted: cancelled,
          ),
          _MoneyRow(
            label: 'Còn phải thu',
            value: MoneyFormatter.formatMinor(money.outstanding ?? 0),
            muted: cancelled,
            warn: !cancelled && (money.outstanding ?? 0) > 0,
          ),
          if (!cancelled)
            InkWell(
              onTap: onOpenPaymentDebt,
              child: SizedBox(
                height: 34, // t5.css:1386
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Chi tiết thanh toán & công nợ',
                      style: VTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.textBrand,
                      ),
                    ),
                    const SizedBox(width: 2),
                    VIcon(
                      icon: VIcons.chevronRight,
                      size: 16,
                      color: colors.textBrand,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 4), // t5.css:1371
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52), // t5.css:1374
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 36, // t5.css:1375
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: walkIn ? colors.surface : colors.surfaceBrand,
                      shape: BoxShape.circle,
                      border: walkIn ? Border.all(color: colors.primary) : null,
                    ),
                    child: walkIn
                        ? VIcon(
                            icon: VIcons.person,
                            size: 18,
                            color: colors.textBrand,
                          )
                        : Text(
                            draftInitials(vm.customerName),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: colors.textBrand,
                            ),
                          ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          vm.customerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15, // t5.css:1378
                            height: 20 / 15,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          phone.isEmpty ? 'Không có số điện thoại' : phone,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.caption.copyWith(
                            fontWeight: FontWeight.w400,
                            height: 16 / 12,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!walkIn && onOpenCustomerReceivable != null) ...[
                    const SizedBox(width: 8),
                    InkWell(
                      key: const Key('wgt_sg09_view_customer_receivable'),
                      borderRadius: BorderRadius.circular(VRadius.pill),
                      onTap: onOpenCustomerReceivable,
                      child: Container(
                        height: 28, // t5.css:1381
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(VRadius.pill),
                          border: Border.all(color: colors.borderDefault),
                        ),
                        child: Text(
                          'Công nợ ›',
                          style: VTypography.caption.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.textBrand,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SalesDashedDivider(color: colors.borderStrong),
          const SizedBox(height: 6),
          moneyBody,
        ],
      ),
    );
  }
}

class _MoneyRow extends StatelessWidget {
  const _MoneyRow({
    required this.label,
    required this.value,
    this.isTotal = false,
    this.warn = false,
    this.muted = false,
  });

  final String label;
  final String value;
  final bool isTotal;
  final bool warn;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final Color valueColor = muted
        ? colors.textMuted
        : warn
        ? colors.warning
        : colors.textPrimary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3), // t5.css:1382
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: VTypography.bodySmall.copyWith(
              height: 18 / 13,
              color: colors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 16 : 13, // t5.css:1384
              height: 18 / (isTotal ? 16 : 13),
              fontWeight: (isTotal || warn) ? FontWeight.w700 : FontWeight.w600,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCaption extends StatelessWidget {
  const _SectionCaption({
    this.text,
    this.prefix,
    this.count,
  });

  final String? text;
  final String? prefix;
  final int? count;

  Widget withLines(int n) => _SectionCaption(
    text: '${prefix ?? 'Sản phẩm'} · $n mặt hàng',
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 6), // t5.css:1390
      child: Text(
        text ?? '',
        style: VTypography.caption.copyWith(
          height: 16 / 12,
          fontWeight: FontWeight.w600,
          color: colors.textSecondary,
        ),
      ),
    );
  }
}

class _ProductsGroup extends StatelessWidget {
  const _ProductsGroup({required this.lines});

  final List<SalesOrderDetailItemVm> lines;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      key: const Key('wgt_sg08_products_grouped'),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        children: [
          for (var i = 0; i < lines.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.only(left: 14), // t5.css:1393
                child: Divider(height: 1, thickness: 1, color: colors.borderDefault),
              ),
            _ProductRow(line: lines[i]),
          ],
        ],
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.line});

  final SalesOrderDetailItemVm line;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasDiscount =
        line.originalUnitPriceMinor != null && line.originalUnitPriceMinor! > line.unitPriceMinor;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9), // t5.css:1394
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.productName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.bodySmall.copyWith(
                    height: 18 / 13,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                Text.rich(
                  TextSpan(
                    style: VTypography.caption.copyWith(
                      fontWeight: FontWeight.w400,
                      height: 16 / 12,
                      color: colors.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    children: [
                      TextSpan(text: '${line.quantity} ${line.unitName} × '),
                      if (hasDiscount) ...[
                        TextSpan(
                          text: MoneyFormatter.formatMinor(
                            line.originalUnitPriceMinor!,
                          ),
                          style: TextStyle(
                            color: colors.textMuted,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        const TextSpan(text: ' '),
                      ],
                      TextSpan(
                        text: MoneyFormatter.formatMinor(line.unitPriceMinor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            MoneyFormatter.formatMinor(line.totalAmountMinor),
            style: VTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentsGroup extends StatelessWidget {
  const _DocumentsGroup({
    required this.vm,
    required this.historyStatus,
    this.historyErrorMessage,
    required this.returnSlips,
    this.eInvoiceSection,
    required this.onOpenReceipt,
    this.onOpenEInvoice,
    required this.onOpenReturnList,
    required this.onOpenHistory,
    required this.onRetryHistory,
  });

  final SalesOrderDetailVm vm;
  final SalesOrderDetailSectionStatus historyStatus;
  final String? historyErrorMessage;
  final List<SalesReturnExchangeSlipItemVm> returnSlips;
  final Widget? eInvoiceSection;
  final VoidCallback onOpenReceipt;
  final VoidCallback? onOpenEInvoice;
  final VoidCallback onOpenReturnList;
  final VoidCallback onOpenHistory;
  final VoidCallback onRetryHistory;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final rows = <Widget>[];

    if (!vm.isCancelled) {
      rows.add(
        SalesDetailDocRow(
          key: const Key('btn_sg08_receipt'),
          icon: VIcons.receiptText,
          title: 'Phiếu bán hàng',
          subtitle: 'Xem, in hoặc gửi phiếu cho khách',
          onTap: onOpenReceipt,
        ),
      );
      if (eInvoiceSection != null) {
        rows.add(eInvoiceSection!);
      } else {
        rows.add(
          SalesDetailDocRow(
            key: const Key('btn_sg08_einvoice'),
            icon: VIcons.fileCheck,
            title: 'Hóa đơn điện tử',
            subtitle: 'Quản lý HĐĐT',
            extra: const VBadge(
              label: 'Chưa phát hành',
              tone: VComponentTone.neutral,
            ),
            onTap: onOpenEInvoice,
          ),
        );
      }
    }

    final showReturns =
        (returnSlips.isNotEmpty || vm.isCancelled) &&
        (historyStatus != SalesOrderDetailSectionStatus.loaded || returnSlips.isNotEmpty);
    if (showReturns) {
      rows.add(
        switch (historyStatus) {
          SalesOrderDetailSectionStatus.idle ||
          SalesOrderDetailSectionStatus.loading => const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: SalesDetailSectionSpinner(
              text: 'Đang tải phiếu đổi/trả…',
            ),
          ),
          SalesOrderDetailSectionStatus.error => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: SalesDetailSectionMessage(
              text: historyErrorMessage ?? 'Không tải được phiếu đổi/trả.',
              onRetry: onRetryHistory,
            ),
          ),
          SalesOrderDetailSectionStatus.blocked => const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: SalesDetailSectionMessage(
              text: 'Bạn không có quyền xem phiếu đổi/trả.',
            ),
          ),
          SalesOrderDetailSectionStatus.projectionPending => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: SalesDetailSectionMessage(
              text: 'Phiếu đổi/trả đang đồng bộ. Thử lại sau.',
              onRetry: onRetryHistory,
            ),
          ),
          SalesOrderDetailSectionStatus.loaded => SalesDetailDocRow(
            key: const Key('btn_sg08_returns_entry'),
            icon: VIcons.receiptText,
            title: 'Phiếu đổi/trả',
            subtitle: returnsSummary(returnSlips),
            onTap: onOpenReturnList,
          ),
        },
      );
    }

    rows.add(
      switch (historyStatus) {
        SalesOrderDetailSectionStatus.idle ||
        SalesOrderDetailSectionStatus.loading => const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: SalesDetailSectionSpinner(text: 'Đang tải lịch sử…'),
        ),
        SalesOrderDetailSectionStatus.error => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: SalesDetailSectionMessage(
            text: historyErrorMessage ?? 'Không tải được lịch sử.',
            onRetry: onRetryHistory,
          ),
        ),
        SalesOrderDetailSectionStatus.blocked => const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: SalesDetailSectionMessage(
            text: 'Bạn không có quyền xem lịch sử.',
          ),
        ),
        SalesOrderDetailSectionStatus.projectionPending => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: SalesDetailSectionMessage(
            text: 'Lịch sử đang đồng bộ. Thử lại sau.',
            onRetry: onRetryHistory,
          ),
        ),
        SalesOrderDetailSectionStatus.loaded => SalesDetailDocRow(
          key: const Key('btn_sg08_history_entry'),
          icon: VIcons.history,
          title: 'Lịch sử',
          subtitle: 'Thanh toán, chứng từ và nghiệp vụ sau bán',
          onTap: onOpenHistory,
        ),
      },
    );

    return Container(
      key: const Key('wgt_sg08_documents_grouped'),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.only(left: 14), // t5.css:1393
                child: Divider(height: 1, thickness: 1, color: colors.borderDefault),
              ),
            rows[i],
          ],
        ],
      ),
    );
  }
}

class _NarrowActionBar extends StatelessWidget {
  const _NarrowActionBar({
    required this.ready,
    required this.onPressed,
  });

  final bool ready;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ), // t5.css:1405
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720), // Q5
              child: SizedBox(
                height: 44, // t5.css:1407
                child: VButton(
                  key: const Key('btn_sg08_actions'),
                  label: 'Thao tác',
                  trailing: VIcons.chevronUp,
                  fullWidth: true,
                  onPressed: ready ? onPressed : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
