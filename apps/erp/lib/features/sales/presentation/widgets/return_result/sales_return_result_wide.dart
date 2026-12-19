import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/logic/sales_draft_list_view.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_detail_state.dart';
import 'package:erp/features/sales/logic/sales_return_slip_view.dart';
import 'package:flutter/material.dart';

import '../web/sales_web_panel.dart';
import 'package:erp/core/widgets/web_list/web_list.dart';

/// SG-14 Kết quả đổi/trả — bố cục web (≥ 1024), theo `returnview-web.js webReturnResultPage`
/// + `t5.css:1525-1538`.
class SalesReturnResultWide extends StatelessWidget {
  const SalesReturnResultWide({
    super.key,
    required this.state,
    required this.onGoHome,
    required this.onViewOrderDetail,
    required this.onViewSlipDetail,
    required this.onRetry,
    this.onViewCustomerReceivable,
  });

  final SalesReturnExchangeDetailState state;
  final VoidCallback onGoHome;
  final VoidCallback onViewOrderDetail;
  final VoidCallback onViewSlipDetail;
  final VoidCallback onRetry;
  final VoidCallback? onViewCustomerReceivable;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final detail = state.detail;
    final plan = detail?.settlementPlan;
    final customerId = state.orderDetail?.customer?.customerId;
    final showReceivable = state.status == SalesReturnExchangeDetailStatus.loaded &&
        detail != null &&
        plan != null &&
        plan.offsetAmountMinor > 0 &&
        customerId != null &&
        onViewCustomerReceivable != null;

    Widget content;
    switch (state.status) {
      case SalesReturnExchangeDetailStatus.initial:
      case SalesReturnExchangeDetailStatus.loading:
        content = SizedBox(
          key: const Key('wgt_sg13_loading'),
          height: 360, // t5.css:1229
          child: Center(
            child: SizedBox(
              width: 36,
              height: 36,
              child: CircularProgressIndicator(strokeWidth: 3, color: colors.success),
            ),
          ),
        );
      case SalesReturnExchangeDetailStatus.notFound:
        content = _WideStateMessage(
          key: const Key('wgt_sg13_not_found'),
          title: 'Không tìm thấy phiếu đổi/trả',
          message: state.screenError ?? 'Phiếu không tồn tại.',
        );
      case SalesReturnExchangeDetailStatus.projectionPending:
        content = _WideStateMessage(
          key: const Key('wgt_sg13_projection_pending'),
          title: 'Đang đồng bộ dữ liệu',
          message: state.screenError ?? 'Phiếu đang được cập nhật.',
          onRetry: onRetry,
        );
      case SalesReturnExchangeDetailStatus.failure:
      case SalesReturnExchangeDetailStatus.retryableFailure:
        content = _WideStateMessage(
          key: const Key('wgt_sg13_failure'),
          title: 'Không tải được kết quả đổi/trả',
          message: state.screenError ?? 'Không tải được chi tiết phiếu.',
          onRetry: onRetry,
        );
      case SalesReturnExchangeDetailStatus.blocked:
      case SalesReturnExchangeDetailStatus.loaded:
        if (detail == null) {
          content = _WideStateMessage(
            key: const Key('wgt_sg13_failure'),
            title: 'Thiếu dữ liệu phiếu',
            message: 'Không có chi tiết đổi/trả.',
            onRetry: onRetry,
          );
        } else {
          final statusView = returnSlipStatus(detail.status);
          final slipTime = returnSlipTime(detail);
          final lines = returnSlipLines(detail);
          final settlementLines = returnResultSettlementLines(
            detail.settlementPlan,
            wide: true,
          );
          final net = detail.settlementPlan.netDifferenceMinor;
          final netColor = net > 0
              ? colors.warning
              : net < 0
              ? colors.success
              : colors.textPrimary;

          content = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ResultWideTop(
                statusView: statusView,
                referenceNumber: detail.referenceNumber,
                timeText: slipTime == null ? '' : _formatDotDateTime(slipTime),
                onViewSlipDetail: onViewSlipDetail,
              ),
              if (state.orderDetail != null) ...[
                Container(
                  key: const Key('wgt_sg13_customer_card'),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: colors.borderDefault)),
                  ),
                  child: Row(
                    children: [
                      if (state.isWalkIn)
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: colors.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: colors.borderBrand),
                          ),
                          child: Center(
                            child: VIcon(
                              icon: VIcons.person,
                              size: 16,
                              color: colors.textBrand,
                            ),
                          ),
                        )
                      else
                        WebListAvatar(initials: draftInitials(state.customerLabel)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.customerLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: VTypography.bodyDefault.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                            Text(
                              state.customerPhone.isNotEmpty
                                  ? state.customerPhone
                                  : 'Không có số điện thoại',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: VTypography.bodySmall.copyWith(
                                fontWeight: FontWeight.w400,
                                color: colors.textSecondary,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              Container(
                key: const Key('wgt_sg13_summary_card'),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: colors.borderDefault)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < lines.length; i++) ...[
                      if (i > 0) const SizedBox(height: 10), // t5.css:1151
                      _WideLineRow(line: lines[i]),
                    ],
                    if (lines.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12), // t5.css:1157
                        child: Divider(height: 1, thickness: 1, color: colors.borderDefault),
                      ),
                    SalesWebKvRow(
                      label: 'Giá trị hàng trả',
                      value: MoneyFormatter.formatMinor(
                        detail.valuation.returnValue.amountMinor,
                      ),
                    ),
                    SalesWebKvRow(
                      label: 'Giá trị hàng đổi',
                      value: MoneyFormatter.formatMinor(
                        detail.valuation.exchangeValue.amountMinor,
                      ),
                    ),
                    SalesWebKvRow(
                      label: 'Chênh lệch',
                      value: MoneyFormatter.formatMinor(net),
                      emphasized: net != 0,
                      labelColor: net != 0 ? netColor : null,
                      valueColor: net != 0 ? netColor : null,
                    ),
                  ],
                ),
              ),
              Container(
                key: const Key('wgt_sg13_settlement_card'),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: colors.borderDefault)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Quyết toán phiếu',
                      style: VTypography.bodyDefault.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: VColors.neutral150, // t5.css:1532
                            borderRadius: BorderRadius.circular(VRadius.input),
                          ),
                          child: Center(
                            child: VIcon(
                              icon: VIcons.accountBalanceWallet,
                              size: 16, // t5.css:1533
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10), // t5.css:1531
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (var i = 0; i < settlementLines.length; i++) ...[
                                if (i > 0) const SizedBox(height: 2), // t5.css:1534
                                Text(
                                  settlementLines[i].label,
                                  style: VTypography.bodyDefault.copyWith(
                                    height: 22 / 14, // t5.css:1534
                                    fontWeight: settlementLines[i].warn
                                        ? FontWeight.w600 // t5.css:1535
                                        : FontWeight.w400, // Global Constraints: .t5rr-settle p
                                    color: settlementLines[i].warn
                                        ? colors.warning
                                        : colors.textSecondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (state.screenError != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
                  child: VBanner(
                    key: const Key('wgt_sg13_screen_error'),
                    title: state.screenError!,
                    status: VBannerStatus.warning,
                  ),
                ),
            ],
          );
        }
    }

    return Scaffold(
      key: const Key('wgt_sg13_return_result_page'),
      backgroundColor: colors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const WebListPageHead(
              dense: true,
              title: 'Kết quả đổi/trả',
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: SalesWebPanel(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(VRadius.card),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          content,
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(color: colors.borderDefault),
                              ),
                            ),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final rightGroup = Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      height: 44, // t5.css:1211 (như SG-07 web)
                                      child: VButton(
                                        key: const Key('btn_return_result_go_home'),
                                        label: 'Về trang chủ',
                                        variant: VButtonVariant.secondary,
                                        tone: VComponentTone.success,
                                        onPressed: onGoHome,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    SizedBox(
                                      height: 44, // t5.css:1211 (như SG-07 web)
                                      child: VButton(
                                        key: const Key('btn_return_result_view_detail'),
                                        label: 'Xem chi tiết đơn',
                                        tone: VComponentTone.success,
                                        onPressed: onViewOrderDetail,
                                      ),
                                    ),
                                  ],
                                );
                                if (!showReceivable) {
                                  return Align(
                                    alignment: Alignment.centerRight,
                                    child: rightGroup,
                                  );
                                }
                                final receivableBtn = SizedBox(
                                  height: 44, // t5.css:1211 (như SG-07 web)
                                  child: VButton(
                                    key: const Key('btn_return_result_view_receivable'),
                                    label: 'Xem công nợ của khách',
                                    variant: VButtonVariant.secondary,
                                    onPressed: onViewCustomerReceivable,
                                  ),
                                );
                                return SizedBox(
                                  width: constraints.maxWidth,
                                  child: Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    runAlignment: WrapAlignment.center,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [receivableBtn, rightGroup],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultWideTop extends StatelessWidget {
  const _ResultWideTop({
    required this.statusView,
    required this.referenceNumber,
    required this.timeText,
    required this.onViewSlipDetail,
  });

  final ReturnSlipStatusView statusView;
  final String referenceNumber;
  final String timeText;
  final VoidCallback onViewSlipDetail;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final ok = statusView.ok;
    final bg = ok ? colors.surfaceBrand : colors.warningBg; // t5.css:1529
    final iconBg = ok ? colors.success : VColors.yellow400; // t5.css:1530
    final iconData = ok
        ? VIcons.success
        : switch (statusView.tone) {
            ReturnSlipTone.primary => VIcons.history,
            ReturnSlipTone.neutral => VIcons.info,
            _ => VIcons.warning,
          };
    final disabled = statusView.busy;

    return Container(
      key: const Key('wgt_sg13_status_card'),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 18),
      color: bg,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: VIcon(icon: iconData, size: 28, color: colors.surface),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            statusView.title,
            textAlign: TextAlign.center,
            style: VTypography.headingH2.copyWith(
              fontSize: 22,
              height: 30 / 22,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Phiếu #$referenceNumber',
            style: VTypography.bodyDefaultMono.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          if (timeText.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              timeText,
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
          const SizedBox(height: 6), // t5.css:1528
          Opacity(
            opacity: disabled ? 0.45 : 1.0,
            child: TextButton.icon(
              key: const Key('btn_sg13_view_slip'),
              onPressed: disabled ? null : onViewSlipDetail,
              style: TextButton.styleFrom(
                foregroundColor: colors.textBrand,
                disabledForegroundColor: colors.textBrand,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              ),
              icon: VIcon(icon: VIcons.receiptText, size: 16, color: colors.textBrand),
              label: Text(
                'Xem phiếu đổi/trả',
                style: VTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.textBrand,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WideLineRow extends StatelessWidget {
  const _WideLineRow({required this.line});

  final ReturnSlipLineView line;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isRet = line.kind == ReturnSlipLineKind.ret;
    final tagBg = isRet ? colors.successBg : colors.infoBg; // t5.css:1526-1527
    final tagFg = isRet ? colors.success : colors.info;
    final prefix = isRet ? '-' : '+';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7), // t5.css:1525
                    decoration: BoxDecoration(
                      color: tagBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      isRet ? 'Trả' : 'Đổi',
                      style: VTypography.caption.copyWith(
                        height: 18 / 12,
                        fontWeight: FontWeight.w600,
                        color: tagFg,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      line.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.bodyDefault.copyWith(
                        height: 20 / 14, // t5.css:1154
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 1),
              Text(
                '${line.qtyText} ${line.unitName} × ${MoneyFormatter.formatMinor(line.unitPriceMinor)}',
                style: VTypography.bodySmallMono.copyWith(
                  height: 20 / 13, // t5.css:1155
                  fontWeight: FontWeight.w400,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12), // t5.css:1152
        Text(
          '$prefix${MoneyFormatter.formatMinor(line.totalMinor)}',
          style: VTypography.bodyDefaultMono.copyWith(
            fontWeight: FontWeight.w600, // t5.css:1156
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _WideStateMessage extends StatelessWidget {
  const _WideStateMessage({
    super.key,
    required this.title,
    required this.message,
    this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 360), // t5.css:1229
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: VTypography.headingH3.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: VTypography.bodyDefault.copyWith(
                  fontWeight: FontWeight.w400,
                  color: colors.textSecondary,
                ),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 16),
                VButton(
                  key: const Key('btn_sg13_retry'),
                  label: 'Thử lại',
                  variant: VButtonVariant.secondary,
                  onPressed: onRetry,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _formatDotDateTime(DateTime value) {
  final ict = VDateTime.toIct(value);
  final dd = ict.day.toString().padLeft(2, '0');
  final mm = ict.month.toString().padLeft(2, '0');
  final hh = ict.hour.toString().padLeft(2, '0');
  final min = ict.minute.toString().padLeft(2, '0');
  return '$dd/$mm/${ict.year} · $hh:$min';
}
