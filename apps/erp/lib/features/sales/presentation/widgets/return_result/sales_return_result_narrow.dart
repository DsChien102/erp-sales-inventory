import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/logic/sales_draft_list_view.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_detail_state.dart';
import 'package:erp/features/sales/logic/sales_return_slip_view.dart';
import 'package:flutter/material.dart';

import '../../support/sales_return_slip_pdf_controller.dart';
import '../sales_return_result_action_bar.dart';

/// SG-14 Kết quả đổi/trả — bố cục iPhone (< 1024), theo `returnview.js resultPage`
/// + `t5.css:1821-1859`, `:2221-2227`.
class SalesReturnResultNarrow extends StatelessWidget {
  const SalesReturnResultNarrow({
    super.key,
    required this.state,
    required this.controller,
    required this.onGoHome,
    required this.onViewOrderDetail,
    required this.onViewSlip,
    required this.onRetry,
    this.onViewCustomerReceivable,
  });

  final SalesReturnExchangeDetailState state;
  final SalesReturnSlipPdfController controller;
  final VoidCallback onGoHome;
  final VoidCallback onViewOrderDetail;
  final VoidCallback onViewSlip;
  final VoidCallback onRetry;
  final VoidCallback? onViewCustomerReceivable;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final width = MediaQuery.sizeOf(context).width;
    final maxContentWidth = width >= 840 ? 720.0 : null;

    Widget wrapCenter(Widget child) {
      if (maxContentWidth == null) return child;
      return Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxContentWidth),
          child: child,
        ),
      );
    }

    Widget body;
    switch (state.status) {
      case SalesReturnExchangeDetailStatus.initial:
      case SalesReturnExchangeDetailStatus.loading:
        body = Center(
          key: const Key('wgt_sg13_loading'),
          child: SizedBox(
            width: 36,
            height: 36,
            child: CircularProgressIndicator(strokeWidth: 3, color: colors.success),
          ),
        );
      case SalesReturnExchangeDetailStatus.notFound:
        body = wrapCenter(
          _ResultMessage(
            key: const Key('wgt_sg13_not_found'),
            title: 'Không tìm thấy phiếu đổi/trả',
            message: state.screenError ?? 'Phiếu không tồn tại.',
          ),
        );
      case SalesReturnExchangeDetailStatus.projectionPending:
        body = wrapCenter(
          _ResultMessage(
            key: const Key('wgt_sg13_projection_pending'),
            title: 'Đang đồng bộ dữ liệu',
            message: state.screenError ?? 'Phiếu đang được cập nhật.',
            onRetry: onRetry,
          ),
        );
      case SalesReturnExchangeDetailStatus.failure:
      case SalesReturnExchangeDetailStatus.retryableFailure:
        body = wrapCenter(
          _ResultMessage(
            key: const Key('wgt_sg13_failure'),
            title: 'Không tải được kết quả đổi/trả',
            message: state.screenError ?? 'Không tải được chi tiết phiếu.',
            onRetry: onRetry,
          ),
        );
      case SalesReturnExchangeDetailStatus.blocked:
      case SalesReturnExchangeDetailStatus.loaded:
        final detail = state.detail;
        if (detail == null) {
          body = wrapCenter(
            _ResultMessage(
              key: const Key('wgt_sg13_failure'),
              title: 'Thiếu dữ liệu phiếu',
              message: 'Không có chi tiết đổi/trả.',
              onRetry: onRetry,
            ),
          );
        } else {
          final statusView = returnSlipStatus(detail.status);
          final slipTime = returnSlipTime(detail);
          final timeText = slipTime == null ? '' : _formatDotDateTime(slipTime);
          final plan = detail.settlementPlan;
          final settlementLines = returnResultSettlementLines(plan, wide: false);
          final hasCustomerSection = state.orderDetail != null;
          final customerId = state.orderDetail?.customer?.customerId;
          final showReceivable = plan.offsetAmountMinor > 0 &&
              customerId != null &&
              onViewCustomerReceivable != null;
          final disabled = statusView.busy;

          body = SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20), // t5.css:1825
            child: wrapCenter(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _StatusStrip(
                    statusView: statusView,
                    meta: timeText.isEmpty
                        ? detail.referenceNumber
                        : '${detail.referenceNumber} · $timeText',
                  ),
                  const SizedBox(height: 12),
                  _ReceiptCard(
                    state: state,
                    hasCustomer: hasCustomerSection,
                    returnValueMinor: detail.valuation.returnValue.amountMinor,
                    exchangeValueMinor: detail.valuation.exchangeValue.amountMinor,
                    netDifferenceMinor: plan.netDifferenceMinor,
                    settlementLines: settlementLines,
                  ),
                  if (showReceivable) ...[
                    const SizedBox(height: 12),
                    _ReceivableRow(
                      customerName: state.customerLabel,
                      onTap: onViewCustomerReceivable!,
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4), // t5.css:1844
                          child: Text(
                            'Phiếu đổi/trả',
                            style: VTypography.caption.copyWith(
                              height: 16 / 12, // t5.css:1844
                              fontWeight: FontWeight.w600,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      Opacity(
                        opacity: disabled ? 0.45 : 1.0,
                        child: GestureDetector(
                          key: const Key('btn_sg13_view_slip'),
                          behavior: HitTestBehavior.opaque,
                          onTap: disabled ? null : onViewSlip,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              'Xem phiếu',
                              style: VTypography.bodySmall.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colors.textBrand,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) {
                      final busyAction = controller.busy;
                      final tilesDisabled = disabled || busyAction != null;
                      return Row(
                        children: [
                          Expanded(
                            child: _ActionTile(
                              key: const Key('btn_sg13_print_slip'),
                              icon: VIcons.printer,
                              title: busyAction == SalesReturnSlipAction.print
                                  ? 'Đang tạo phiếu…'
                                  : 'In phiếu',
                              subtitle: 'Phiếu đổi/trả',
                              loading: busyAction == SalesReturnSlipAction.print,
                              disabled: tilesDisabled,
                              onTap: () => controller.run(
                                context,
                                SalesReturnSlipAction.print,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ActionTile(
                              key: const Key('btn_sg13_share_slip'),
                              icon: VIcons.share2,
                              title: busyAction == SalesReturnSlipAction.share
                                  ? 'Đang tạo phiếu…'
                                  : 'Gửi phiếu',
                              subtitle: 'Qua ứng dụng khác',
                              loading: busyAction == SalesReturnSlipAction.share,
                              disabled: tilesDisabled,
                              onTap: () => controller.run(
                                context,
                                SalesReturnSlipAction.share,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  if (state.screenError != null) ...[
                    const SizedBox(height: 12),
                    VBanner(
                      key: const Key('wgt_sg13_screen_error'),
                      title: state.screenError!,
                      status: VBannerStatus.warning,
                    ),
                  ],
                ],
              ),
            ),
          );
        }
    }

    return Scaffold(
      key: const Key('wgt_sg13_return_result_page'),
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 56, // Global Constraints / t5.css:38-43
        automaticallyImplyLeading: false,
        centerTitle: false,
        titleSpacing: 16,
        title: Text(
          'Kết quả đổi/trả',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: VTypography.headingH3.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.textPrimary,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: colors.borderDefault),
        ),
      ),
      body: body,
      bottomNavigationBar: SalesReturnResultActionBar(
        onGoHome: onGoHome,
        onViewOrderDetail: onViewOrderDetail,
        maxContentWidth: maxContentWidth,
      ),
    );
  }
}

class _StatusStrip extends StatelessWidget {
  const _StatusStrip({required this.statusView, required this.meta});

  final ReturnSlipStatusView statusView;
  final String meta;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final ok = statusView.ok;
    final bg = ok ? colors.surfaceBrand : VColors.yellow50; // t5.css:2222
    final border = ok ? colors.borderBrand : VColors.yellow200; // t5.css:2222
    final iconBg = ok ? colors.success : VColors.yellow600; // t5.css:2223
    final titleColor = ok ? colors.success : colors.warning; // t5.css:2224
    final iconData = ok
        ? VIcons.check
        : switch (statusView.tone) {
            ReturnSlipTone.primary => VIcons.history,
            ReturnSlipTone.neutral => VIcons.info,
            _ => VIcons.warning,
          };

    return Container(
      key: const Key('wgt_sg13_status_card'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), // t5.css:1826
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: VIcon(
                icon: iconData,
                size: 20, // t5.css:1832
                color: colors.surface,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusView.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 17, // t5.css:1833
                    height: 22 / 17,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.caption.copyWith(
                    height: 16 / 12,
                    fontWeight: FontWeight.w400, // Global Constraints: .t5rs-t span
                    color: colors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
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

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({
    required this.state,
    required this.hasCustomer,
    required this.returnValueMinor,
    required this.exchangeValueMinor,
    required this.netDifferenceMinor,
    required this.settlementLines,
  });

  final SalesReturnExchangeDetailState state;
  final bool hasCustomer;
  final int returnValueMinor;
  final int exchangeValueMinor;
  final int netDifferenceMinor;
  final List<ReturnResultSettlementLine> settlementLines;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isWalkIn = state.isWalkIn;
    final customerName = state.customerLabel;
    final phone = state.customerPhone.isNotEmpty
        ? state.customerPhone
        : 'Không có số điện thoại';

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 12), // t5.css:1835 .t5rs-rcpt
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasCustomer) ...[
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56), // t5.css:1836
              child: Row(
              key: const Key('wgt_sg13_customer_card'),
              children: [
                Container(
                  width: 40, // t5.css:1837
                  height: 40,
                  decoration: BoxDecoration(
                    color: isWalkIn ? colors.surface : colors.surfaceBrand,
                    shape: BoxShape.circle,
                    border: isWalkIn ? Border.all(color: colors.borderBrand) : null,
                  ),
                  child: Center(
                    child: isWalkIn
                        ? VIcon(icon: VIcons.person, size: 20, color: colors.textBrand) // t5.css:1838
                        : Text(
                            draftInitials(customerName),
                            style: VTypography.bodyDefault.copyWith(
                              fontSize: 14, // t5.css:1837
                              fontWeight: FontWeight.w700,
                              color: colors.textBrand,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 12), // t5.css:1836
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 15, // t5.css:1829
                          height: 20 / 15,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        phone,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.caption.copyWith(
                          height: 16 / 12,
                          fontWeight: FontWeight.w400, // Global Constraints: .t5rs-t span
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
            const _DashedRule(),
          ],
          Column(
            key: const Key('wgt_sg13_summary_card'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ReceiptLine(
                label: 'Giá trị hàng trả',
                value: MoneyFormatter.formatMinor(returnValueMinor),
              ),
              _ReceiptLine(
                label: 'Giá trị hàng đổi',
                value: MoneyFormatter.formatMinor(exchangeValueMinor),
              ),
              _ReceiptLine(
                label: 'Chênh lệch',
                value: signedMinusNarrow(netDifferenceMinor),
                isTotal: true,
              ),
            ],
          ),
          const _DashedRule(),
          Column(
            key: const Key('wgt_sg13_settlement_card'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final line in settlementLines)
                _ReceiptLine(
                  label: line.label,
                  value: line.value,
                  isWarn: line.warn,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReceiptLine extends StatelessWidget {
  const _ReceiptLine({
    required this.label,
    required this.value,
    this.isTotal = false,
    this.isWarn = false,
  });

  final String label;
  final String value;
  final bool isTotal;
  final bool isWarn;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    // t5.css:1840-1843 — nhãn luôn w400 textSecondary (kể cả "Chênh lệch");
    // .is-total chỉ phóng số (17 w700), .is-warn tô số vàng w700.
    final base = VTypography.bodyDefault.copyWith(
      fontSize: 14, // --sh-fs-md
      height: 20 / 14,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final labelStyle = base.copyWith(
      fontWeight: FontWeight.w400,
      color: colors.textSecondary,
    );
    final valueStyle = base.copyWith(
      fontSize: isTotal ? 17 : 14,
      height: isTotal ? 22 / 17 : 20 / 14,
      fontWeight: isTotal || isWarn ? FontWeight.w700 : FontWeight.w600,
      color: isWarn ? colors.warning : colors.textPrimary,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4), // t5.css:1840
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(child: Text(label, style: labelStyle)),
          const SizedBox(width: 12),
          Text(value, style: valueStyle),
        ],
      ),
    );
  }
}

class _ReceivableRow extends StatelessWidget {
  const _ReceivableRow({required this.customerName, required this.onTap});

  final String customerName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(VRadius.card),
      child: InkWell(
        key: const Key('btn_return_result_view_receivable'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(VRadius.card),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56), // t5.css:1853
          padding: const EdgeInsets.fromLTRB(14, 8, 12, 8), // t5.css:1853
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(VRadius.card),
            border: Border.all(color: colors.borderDefault),
          ),
          child: Row(
            children: [
              Container(
                width: 32, // t5.css:1854
                height: 32,
                decoration: BoxDecoration(
                  color: colors.surfaceBrand,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: VIcon(
                    icon: VIcons.accountBalanceWallet,
                    size: 18,
                    color: colors.textBrand,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Xem công nợ của khách',
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 15, // t5.css:1829
                        height: 20 / 15,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      'Các đơn còn nợ của $customerName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.caption.copyWith(
                        height: 16 / 12,
                        fontWeight: FontWeight.w400, // Global Constraints: .t5rs-t span
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              VIcon(icon: VIcons.chevronRight, size: 18, color: colors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.loading,
    required this.disabled,
    required this.onTap,
  });

  final VIcons icon;
  final String title;
  final String subtitle;
  final bool loading;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Opacity(
      opacity: disabled ? 0.6 : 1.0, // t5.css:1850
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        child: InkWell(
          onTap: disabled ? null : onTap,
          borderRadius: BorderRadius.circular(VRadius.card),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), // t5.css:1847
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(VRadius.card),
              border: Border.all(color: colors.borderDefault),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 3), // t5.css:1851
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                else
                  VIcon(icon: icon, size: 22, color: colors.textBrand), // t5.css:1847
                const SizedBox(height: 8), // gap 2 + margin-top 6, t5.css:1847-1848
                Text(
                  title,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 15, // t5.css:1848
                    height: 20 / 15,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: VTypography.caption.copyWith(
                    height: 16 / 12,
                    fontWeight: FontWeight.w400, // Global Constraints: .t5rs-tile span
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultMessage extends StatelessWidget {
  const _ResultMessage({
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24), // t5.css:2225
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: VTypography.headingH4.copyWith(
                fontSize: 17, // t5.css:2226
                height: 22 / 17,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 6), // t5.css:2225
            Text(
              message,
              textAlign: TextAlign.center,
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w400, // Global Constraints: .t5rs-msg p
                color: colors.textSecondary,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16), // t5.css:2227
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
    );
  }
}

class _DashedRule extends StatelessWidget {
  const _DashedRule();

  @override
  Widget build(BuildContext context) {
    final color = context.vColors.borderStrong;
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8), // t5.css:1839 hr
      child: CustomPaint(
        size: const Size(double.infinity, 1),
        painter: _DashedLinePainter(color),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dashWidth = 4.0;
    const dashSpace = 3.0;
    var startX = 0.0;
    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, 0),
        Offset((startX + dashWidth).clamp(0, size.width), 0),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}

String _formatDotDateTime(DateTime value) {
  final ict = VDateTime.toIct(value);
  final dd = ict.day.toString().padLeft(2, '0');
  final mm = ict.month.toString().padLeft(2, '0');
  final hh = ict.hour.toString().padLeft(2, '0');
  final min = ict.minute.toString().padLeft(2, '0');
  return '$dd/$mm/${ict.year} · $hh:$min';
}
