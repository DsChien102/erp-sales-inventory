import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/logic/sales_draft_list_view.dart';
import 'package:erp/features/sales/logic/sales_order_detail_state.dart';
import 'package:erp/features/sales/logic/sales_order_detail_view.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_order_detail_vm.dart';
import 'package:flutter/material.dart';

import '../web/sales_web_doc_row.dart';
import 'package:erp/core/widgets/web_list/web_list.dart';
import 'sales_order_detail_parts.dart';

/// SG-09 Chi tiết đơn hàng — bố cục web (>= 1024), hộp 900 chồng lên bảng Đơn hàng.
/// Theo `detail-web.js` + `t5.css:1183-1247`.
class SalesOrderDetailWide extends StatelessWidget {
  const SalesOrderDetailWide({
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
      return _DialogShell(
        width: 560, // t5.css:1244
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 12, 14), // t5.css:1188
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: colors.borderDefault)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Chi tiết đơn hàng',
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  _CloseButton(onClose: onClose),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 320), // t5.css:1245
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: SalesDetailStatusView(
                  status: state.status == SalesOrderDetailStatus.loaded
                      ? SalesOrderDetailStatus.error
                      : state.status,
                  onClose: onClose,
                  onRetry: onRetryLoad,
                  web: true,
                ),
              ),
            ),
          ],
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
    final foot = orderDetailFoot(state);
    final walkIn = vm.customerId == null;
    final phone = vm.customerPhone.trim();

    return _DialogShell(
      key: const Key('wgt_sg08_order_detail_page'),
      width: 900, // t5.css:1187
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 12, 14), // t5.css:1188
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.borderDefault)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '#${vm.orderNumber}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: VTypography.headingH3Mono.copyWith(
                                fontSize: 20, // t5.css:1191
                                height: 28 / 20,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                            Text(
                              vm.createdAtFormatted,
                              style: VTypography.bodySmall.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      VBadge(
                        label: vm.isCancelled ? 'Đã hủy' : 'Hoàn tất',
                        tone: vm.isCancelled ? VComponentTone.danger : VComponentTone.success,
                      ),
                    ],
                  ),
                ),
                if (hasReturns) ...[
                  _WebTabs(
                    key: const Key('wgt_sg08_order_detail_tabs'),
                    selectedIndex: effectiveTab,
                    onChanged: onTab,
                  ),
                  const SizedBox(width: 8), // t5.css:1228
                ],
                _CloseButton(onClose: onClose),
              ],
            ),
          ),
          // Body 2 columns — co theo nội dung, chỉ cuộn cột trái khi vượt
          // max-height 92% (t5.css:1300 `.t5d { max-height: 92% }`).
          Flexible(
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Left scrollable column
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 16, 20, 20), // t5.css:1194
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _ProductTable(
                            lines: lines,
                            totalMinor: money.total,
                          ),
                          const SizedBox(height: 18), // t5.css:1194
                          _WebDocuments(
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
                  // Right fixed 300px column
                  Container(
                    width: 300, // t5.css:1195
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: VColors.neutral50,
                      border: Border(left: BorderSide(color: colors.borderDefault)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Customer
                        Row(
                          children: [
                            if (walkIn)
                              Container(
                                width: 36, // t5.css:1670
                                height: 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: VColors.neutral150,
                                  shape: BoxShape.circle,
                                ),
                                child: VIcon(
                                  icon: VIcons.person,
                                  size: 18,
                                  color: colors.textSecondary,
                                ),
                              )
                            else
                              SizedBox(
                                width: 36,
                                height: 36,
                                child: FittedBox(
                                  child: WebListAvatar(
                                    initials: draftInitials(vm.customerName),
                                  ),
                                ),
                              ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    vm.customerName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: VTypography.bodyDefault.copyWith(
                                      height: 22 / 14,
                                      fontWeight: FontWeight.w700,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    phone.isEmpty ? 'Không có số điện thoại' : phone,
                                    style: VTypography.bodySmall.copyWith(
                                      height: 20 / 13,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (vm.isCancelled) ...[
                          const SizedBox(height: 16),
                          SalesDetailCancelReasonBlock(
                            cancellation: state.cancellation,
                            status: state.cancellationStatus,
                            errorMessage: state.cancellationErrorMessage,
                            onRetry: onRetryCancellation,
                            web: true,
                          ),
                        ],
                        const SizedBox(height: 16),
                        _WebPaymentBlock(
                          cancelled: vm.isCancelled,
                          money: money,
                          paymentStatus: state.paymentStatus,
                          paymentErrorMessage: state.paymentErrorMessage,
                          hasCustomer: !walkIn,
                          onOpenPaymentDebt: onOpenPaymentDebt,
                          onOpenCustomerReceivable: onOpenCustomerReceivable,
                          onRetryPayment: onRetryPayment,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Footer
          if (!vm.isCancelled)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ), // t5.css:1220
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.borderDefault)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: foot.hint != null
                        ? Text(
                            foot.hint!,
                            style: VTypography.bodySmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    height: 40, // t5.css:1223
                    child: VButton(
                      key: const Key('btn_order_action_return'),
                      label: 'Đổi/trả hàng',
                      leading: VIcons.history,
                      variant: VButtonVariant.secondary,
                      onPressed: foot.returnEnabled ? onReturnExchange : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Opacity(
                    opacity: foot.cancelEnabled ? 1.0 : 0.5, // t5.css:1225
                    child: SizedBox(
                      height: 40,
                      child: VButton(
                        key: const Key('btn_order_action_cancel'),
                        label: 'Hủy đơn',
                        leading: VIcons.fileXCorner,
                        variant: VButtonVariant.secondary,
                        tone: foot.cancelEnabled ? VComponentTone.danger : VComponentTone.neutral,
                        onPressed: foot.cancelEnabled ? onCancel : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _DialogShell extends StatelessWidget {
  const _DialogShell({super.key, required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Material(
      color: Colors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: SizedBox(
          width: width,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(VRadius.sheet), // t5.css:1187
              boxShadow: [
                BoxShadow(
                  color: VColors.neutral900.withValues(alpha: 0.16),
                  blurRadius: 32,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(VRadius.sheet),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Semantics(
      button: true,
      label: 'Đóng',
      child: InkWell(
        key: const Key('btn_order_detail_close'),
        customBorder: const CircleBorder(),
        hoverColor: VColors.neutral150,
        onTap: onClose,
        child: SizedBox(
          width: 36, // t5.css:1697
          height: 36,
          child: Center(
            child: VIcon(
              icon: VIcons.close,
              size: 20,
              color: colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _WebTabs extends StatelessWidget {
  const _WebTabs({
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
      padding: const EdgeInsets.all(3), // t5.css:1228
      decoration: BoxDecoration(
        color: VColors.neutral150,
        borderRadius: BorderRadius.circular(VRadius.input),
        border: Border.all(color: colors.borderStrong),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Semantics(
              button: true,
              selected: i == selectedIndex,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: Container(
                  height: 30, // t5.css:1229
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: i == selectedIndex
                      ? BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: VColors.neutral900.withValues(alpha: 0.08),
                              blurRadius: 2,
                              offset: const Offset(0, 1),
                            ),
                          ],
                          border: Border.all(color: colors.borderDefault),
                        )
                      : null,
                  child: Text(
                    labels[i],
                    style: VTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: i == selectedIndex ? colors.textBrand : colors.textSecondary,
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

class _ProductTable extends StatelessWidget {
  const _ProductTable({
    required this.lines,
    required this.totalMinor,
  });

  final List<SalesOrderDetailItemVm> lines;
  final int totalMinor;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      key: const Key('wgt_sg08_products_grouped'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 7,
            ), // t5.css:1203
            decoration: BoxDecoration(
              color: VColors.neutral50,
              border: Border(bottom: BorderSide(color: colors.borderDefault)),
            ),
            child: Row(
              children: [
                Expanded(child: _HeadCell('Sản phẩm', colors)),
                const SizedBox(width: 12),
                SizedBox(
                  width: 48,
                  child: _HeadCell('SL', colors, align: TextAlign.right),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 108,
                  child: _HeadCell('Đơn giá', colors, align: TextAlign.right),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 108,
                  child: _HeadCell('Thành tiền', colors, align: TextAlign.right),
                ),
              ],
            ),
          ),
          // Rows
          for (final line in lines)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ), // t5.css:1197
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: colors.borderDefault)),
              ),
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
                          style: VTypography.bodyDefault.copyWith(
                            height: 20 / 14,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          line.unitName,
                          style: VTypography.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 48,
                    child: Text(
                      '${line.quantity}',
                      textAlign: TextAlign.right,
                      style: VTypography.bodyDefault.copyWith(
                        color: colors.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 108,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (line.originalUnitPriceMinor != null &&
                            line.originalUnitPriceMinor! > line.unitPriceMinor)
                          Text(
                            MoneyFormatter.formatMinor(
                              line.originalUnitPriceMinor!,
                            ),
                            style: VTypography.bodySmallMono.copyWith(
                              fontSize: 12,
                              color: colors.textMuted,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        Text(
                          MoneyFormatter.formatMinor(line.unitPriceMinor),
                          style: VTypography.bodySmallMono.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 108,
                    child: Text(
                      MoneyFormatter.formatMinor(line.totalAmountMinor),
                      textAlign: TextAlign.right,
                      style: VTypography.bodyDefaultMono.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          // Total row
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ), // t5.css:1208
            color: colors.surfaceBrand,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tổng đơn',
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textBrand,
                  ),
                ),
                Text(
                  MoneyFormatter.formatMinor(totalMinor),
                  style: VTypography.headingH3Mono.copyWith(
                    fontSize: 18, // t5.css:1210
                    fontWeight: FontWeight.w700,
                    color: colors.textBrand,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _HeadCell(
    String text,
    VColorScheme colors, {
    TextAlign align = TextAlign.left,
  }) {
    return Text(
      text,
      textAlign: align,
      style: VTypography.caption.copyWith(
        fontWeight: FontWeight.w600,
        color: colors.textSecondary,
      ),
    );
  }
}

class _WebDocuments extends StatelessWidget {
  const _WebDocuments({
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
        SalesWebDocRow(
          key: const Key('btn_sg08_receipt'),
          icon: VIcons.receiptText,
          title: 'Phiếu bán hàng',
          subtitle: 'Xem, in hoặc gửi phiếu cho khách',
          showTopBorder: false,
          onTap: onOpenReceipt,
        ),
      );
      if (eInvoiceSection != null) {
        rows.add(eInvoiceSection!);
      } else {
        rows.add(
          SalesWebDocRow(
            key: const Key('btn_sg08_einvoice'),
            icon: VIcons.fileCheck,
            title: 'Hóa đơn điện tử',
            subtitle: 'Quản lý HĐĐT',
            trailing: const VBadge(
              label: 'Chưa phát hành',
              tone: VComponentTone.neutral,
            ),
            onTap: onOpenEInvoice,
          ),
        );
      }
    }

    if (returnSlips.isNotEmpty && historyStatus == SalesOrderDetailSectionStatus.loaded) {
      final latest = newestFirst(returnSlips).first;
      rows.add(
        SalesWebDocRow(
          key: const Key('btn_sg08_returns_entry'),
          icon: VIcons.history,
          title: 'Phiếu đổi/trả',
          subtitle: returnsSummary(returnSlips),
          showTopBorder: rows.isNotEmpty,
          trailing: Text(
            returnDiffText(latest.differenceMinor),
            style: VTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
          onTap: onOpenReturnList,
        ),
      );
    }

    rows.add(
      switch (historyStatus) {
        SalesOrderDetailSectionStatus.idle ||
        SalesOrderDetailSectionStatus.loading => const SalesDetailSectionSpinner(
          text: 'Đang tải lịch sử…',
          web: true,
        ),
        SalesOrderDetailSectionStatus.error => SalesDetailSectionMessage(
          title: 'Lịch sử',
          text: historyErrorMessage ?? 'Không tải được lịch sử.',
          web: true,
          onRetry: onRetryHistory,
        ),
        SalesOrderDetailSectionStatus.blocked => SalesDetailSectionMessage(
          title: 'Lịch sử',
          text: historyErrorMessage ?? 'Bạn không có quyền xem lịch sử.',
          web: true,
        ),
        SalesOrderDetailSectionStatus.projectionPending => SalesDetailSectionMessage(
          title: 'Lịch sử',
          text: 'Lịch sử đang đồng bộ. Thử lại sau.',
          web: true,
          onRetry: onRetryHistory,
        ),
        SalesOrderDetailSectionStatus.loaded => SalesWebDocRow(
          key: const Key('btn_sg08_history_entry'),
          icon: VIcons.history,
          title: 'Lịch sử',
          subtitle: 'Thanh toán, chứng từ và nghiệp vụ sau bán',
          showTopBorder: rows.isNotEmpty,
          onTap: onOpenHistory,
        ),
      },
    );

    return Column(
      key: const Key('wgt_sg08_documents_grouped'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Chứng từ & hóa đơn',
          style: VTypography.bodyDefault.copyWith(
            fontWeight: FontWeight.w700, // t5.css:1213
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        ...rows,
      ],
    );
  }
}

class _WebPaymentBlock extends StatelessWidget {
  const _WebPaymentBlock({
    required this.cancelled,
    required this.money,
    required this.paymentStatus,
    this.paymentErrorMessage,
    required this.hasCustomer,
    required this.onOpenPaymentDebt,
    this.onOpenCustomerReceivable,
    required this.onRetryPayment,
  });

  final bool cancelled;
  final SalesOrderDetailMoney money;
  final SalesOrderDetailSectionStatus paymentStatus;
  final String? paymentErrorMessage;
  final bool hasCustomer;
  final VoidCallback onOpenPaymentDebt;
  final VoidCallback? onOpenCustomerReceivable;
  final VoidCallback onRetryPayment;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final Widget inner = switch (paymentStatus) {
      SalesOrderDetailSectionStatus.idle ||
      SalesOrderDetailSectionStatus.loading => const SalesDetailSectionSpinner(
        text: 'Đang tải thanh toán & công nợ…',
        web: true,
      ),
      SalesOrderDetailSectionStatus.blocked => SalesDetailSectionMessage(
        title: 'Thanh toán & công nợ',
        text: paymentErrorMessage ?? 'Bạn không có quyền xem thanh toán của đơn này.',
        web: true,
      ),
      SalesOrderDetailSectionStatus.projectionPending => SalesDetailSectionMessage(
        title: 'Thanh toán & công nợ',
        text: paymentErrorMessage ?? 'Thanh toán đang đồng bộ. Thử lại sau.',
        web: true,
        onRetry: onRetryPayment,
      ),
      SalesOrderDetailSectionStatus.error => SalesDetailSectionMessage(
        title: 'Thanh toán & công nợ',
        text: paymentErrorMessage ?? 'Không tải được thanh toán & công nợ.',
        web: true,
        onRetry: onRetryPayment,
      ),
      SalesOrderDetailSectionStatus.loaded => Column(
        key: const Key('wgt_sg08_payment'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36), // .t5r-link h36
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Thanh toán & công nợ',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                InkWell(
                  onTap: cancelled ? null : onOpenPaymentDebt,
                  borderRadius: BorderRadius.circular(VRadius.input),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 8, 0), // t5.css:1194
                    child: SizedBox(
                      height: 36,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Xem',
                            style: VTypography.bodyDefault.copyWith(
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
                ),
              ],
            ),
          ),
          const SizedBox(height: 6), // margin-bottom 4 + gap 2 (t5.css:1324-1325)
          _KvRow(
            label: 'Đã thanh toán',
            value: MoneyFormatter.formatMinor(money.paid ?? 0),
          ),
          const SizedBox(height: 2), // .t5d-pay gap 2
          _KvRow(
            label: 'Còn phải thu',
            value: MoneyFormatter.formatMinor(money.outstanding ?? 0),
            warn: !cancelled && (money.outstanding ?? 0) > 0,
          ),
        ],
      ),
    };

    return Opacity(
      opacity: cancelled ? 0.45 : 1.0, // t5.css:1236
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          inner,
          if (hasCustomer && onOpenCustomerReceivable != null) ...[
            const SizedBox(height: 8), // gap 2 + .t5d-sublink margin-top 6
            Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                key: const Key('wgt_sg09_view_customer_receivable'),
                onTap: onOpenCustomerReceivable,
                child: SizedBox(
                  height: 32, // t5.css:1214
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Xem công nợ của khách',
                        style: VTypography.bodyDefault.copyWith(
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
            ),
          ],
        ],
      ),
    );
  }
}

class _KvRow extends StatelessWidget {
  const _KvRow({
    required this.label,
    required this.value,
    this.warn = false,
  });

  final String label;
  final String value;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4), // .t5c-kv padding 4 0
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: VTypography.bodyDefault.copyWith(
                height: 22 / 14, // .t5c-kv line-height 22
                color: warn ? colors.warning : colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12), // .t5c-kv gap 12
          Text(
            value,
            style: VTypography.bodyDefaultMono.copyWith(
              height: 22 / 14,
              fontWeight: FontWeight.w600,
              color: warn ? colors.warning : colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
