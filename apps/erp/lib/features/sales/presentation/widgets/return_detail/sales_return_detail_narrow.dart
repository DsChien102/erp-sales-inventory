import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/logic/sales_draft_list_view.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_detail_state.dart';
import 'package:erp/features/sales/logic/sales_return_slip_view.dart';
import 'package:flutter/material.dart';

import '../../support/sales_return_slip_pdf_controller.dart';
import '../detail/sales_order_detail_parts.dart';

/// SG-15 Chi tiết phiếu đổi/trả — bố cục iPhone (< 1024), theo `returnview.js returnDetailPage`
/// + `t5.css:2229-2247`.
class SalesReturnDetailNarrow extends StatelessWidget {
  const SalesReturnDetailNarrow({
    super.key,
    required this.state,
    required this.controller,
    required this.onBack,
    required this.onOpenSourceOrder,
    required this.onViewSlip,
    required this.onRetry,
    this.onOpenCustomerReceivable,
  });

  final SalesReturnExchangeDetailState state;
  final SalesReturnSlipPdfController controller;
  final VoidCallback onBack;
  final VoidCallback onOpenSourceOrder;
  final VoidCallback onViewSlip;
  final VoidCallback onRetry;
  final VoidCallback? onOpenCustomerReceivable;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isLoading = state.status == SalesReturnExchangeDetailStatus.initial ||
        state.status == SalesReturnExchangeDetailStatus.loading;
    final detail = state.detail;
    final isError = !isLoading &&
        (detail == null ||
            state.status == SalesReturnExchangeDetailStatus.failure ||
            state.status == SalesReturnExchangeDetailStatus.retryableFailure ||
            state.status == SalesReturnExchangeDetailStatus.notFound);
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
    Widget? bottomBar;

    if (isLoading) {
      body = Center(
        key: const Key('wgt_sg13_detail_loading'),
        child: SizedBox(
          width: 36,
          height: 36,
          child: CircularProgressIndicator(strokeWidth: 3, color: colors.success),
        ),
      );
    } else if (isError || detail == null) {
      body = Center(
        key: const Key('wgt_sg13_detail_error'),
        child: Padding(
          padding: const EdgeInsets.all(24), // t5.css:2246
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                state.screenError ?? 'Không tải được chi tiết phiếu.',
                textAlign: TextAlign.center,
                style: VTypography.bodyDefault.copyWith(
                  fontWeight: FontWeight.w600, // t5.css:2247
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 12), // t5.css:2246
              VButton(
                key: const Key('btn_sg13_detail_retry'),
                label: 'Thử lại',
                variant: VButtonVariant.secondary,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      );
    } else {
      final statusView = returnSlipStatus(detail.status);
      final amount = returnDetailAmount(detail.settlementPlan);
      final slipTime = returnSlipTime(detail);
      final timeText = slipTime == null ? '' : _formatDotDateTime(slipTime);
      final lines = returnSlipLines(detail);
      final sourceStatus = sourceOrderStatusText(state.orderDetail?.returnStatus);
      final customerId = state.orderDetail?.customer?.customerId;
      final canTapCustomer = !state.isWalkIn &&
          customerId != null &&
          onOpenCustomerReceivable != null;
      final busySlip = statusView.busy;

      body = SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: wrapCenter(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _DetailAmountHero(
                statusView: statusView,
                amount: amount,
                referenceNumber: detail.referenceNumber,
                timeText: timeText,
                returnValueMinor: detail.valuation.returnValue.amountMinor,
                exchangeValueMinor: detail.valuation.exchangeValue.amountMinor,
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 6),
                child: Text(
                  'Hàng · ${lines.length} mặt hàng',
                  style: VTypography.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(VRadius.card),
                  border: Border.all(color: colors.borderDefault),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < lines.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: colors.borderDefault,
                        ),
                      _NarrowLineItem(line: lines[i]),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12), // t5.css:2242
              Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(VRadius.card),
                  border: Border.all(color: colors.borderDefault),
                ),
                child: Column(
                  children: [
                    if (state.orderDetail != null) ...[
                      _CustomerRow(
                        state: state,
                        onTap: canTapCustomer ? onOpenCustomerReceivable : null,
                      ),
                      Divider(height: 1, thickness: 1, color: colors.borderDefault),
                    ],
                    _SourceOrderRow(
                      orderNumber: state.orderNumber,
                      statusText: sourceStatus,
                      onTap: onOpenSourceOrder,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

      final barRow = ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final disabled = busySlip || controller.busy != null;
          return Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48, // t5.css:2245
                  child: VButton(
                    key: const Key('btn_return_action_view'),
                    label: 'Xem phiếu',
                    variant: VButtonVariant.secondary,
                    tone: VComponentTone.success,
                    fullWidth: true,
                    enabled: !disabled,
                    onPressed: disabled ? null : onViewSlip,
                  ),
                ),
              ),
              const SizedBox(width: 8), // t5.css:2244
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: VButton(
                    key: const Key('btn_return_action_share'),
                    label: 'Chia sẻ phiếu',
                    tone: VComponentTone.success,
                    fullWidth: true,
                    enabled: !disabled,
                    onPressed: disabled
                        ? null
                        : () => controller.run(
                              context,
                              SalesReturnSlipAction.share,
                            ),
                  ),
                ),
              ),
            ],
          );
        },
      );

      bottomBar = DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.borderDefault)),
        ),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: maxContentWidth == null
              ? barRow
              : Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxContentWidth),
                    child: barRow,
                  ),
                ),
        ),
      );
    }

    return Scaffold(
      key: const Key('wgt_sg13_return_detail_page'),
      backgroundColor: colors.background,
      appBar: salesDetailNarrowAppBar(
        context,
        title: 'Chi tiết phiếu đổi/trả',
        onBack: onBack,
        backKey: const Key('btn_return_detail_back'),
      ),
      body: body,
      bottomNavigationBar: bottomBar,
    );
  }
}

class _DetailAmountHero extends StatelessWidget {
  const _DetailAmountHero({
    required this.statusView,
    required this.amount,
    required this.referenceNumber,
    required this.timeText,
    required this.returnValueMinor,
    required this.exchangeValueMinor,
  });

  final ReturnSlipStatusView statusView;
  final ReturnDetailAmount amount;
  final String referenceNumber;
  final String timeText;
  final int returnValueMinor;
  final int exchangeValueMinor;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final tagBg = switch (statusView.tone) {
      ReturnSlipTone.success => colors.successBg,
      ReturnSlipTone.danger => colors.dangerBg,
      _ => VColors.neutral100,
    };
    final tagFg = switch (statusView.tone) {
      ReturnSlipTone.success => colors.success,
      ReturnSlipTone.danger => colors.danger,
      _ => colors.textSecondary,
    };
    final amountColor = switch (amount.kind) {
      ReturnDetailAmountKind.collect => colors.warning, // t5.css:2233
      ReturnDetailAmountKind.refund => colors.textBrand, // t5.css:2234
      ReturnDetailAmountKind.entitled ||
      ReturnDetailAmountKind.zero => colors.textPrimary, // t5.css:2232
    };

    return Container(
      key: const Key('wgt_sg15_amount'),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14), // t5.css:2230
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: tagBg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              statusView.label,
              style: VTypography.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: tagFg,
              ),
            ),
          ),
          const SizedBox(height: 10), // t5.css:2231
          Text(
            amount.label,
            style: VTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
          Text(
            MoneyFormatter.formatMinor(amount.amountMinor),
            style: VTypography.headingH1.copyWith(
              fontSize: 32, // t5.css:2232
              height: 38 / 32,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: amountColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2), // t5.css:2235
          Text(
            timeText.isEmpty ? referenceNumber : '$referenceNumber · $timeText',
            key: const Key('wgt_sg13_detail_reference'),
            style: VTypography.caption.copyWith(
              fontWeight: FontWeight.w400, // Global Constraints: .t5rv-m
              color: colors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 12), // t5.css:2236
          CustomPaint(
            size: const Size(double.infinity, 1),
            painter: _DashedPainter(colors.borderStrong),
          ),
          const SizedBox(height: 10), // t5.css:2236
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        'Trả',
                        style: VTypography.caption.copyWith(
                          fontWeight: FontWeight.w400, // Global Constraints: .t5rv-split
                          color: colors.textSecondary,
                        ),
                      ),
                      Text(
                        MoneyFormatter.formatMinor(returnValueMinor),
                        style: VTypography.bodyDefault.copyWith(
                          fontWeight: FontWeight.w700, // t5.css:2238
                          color: colors.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: colors.borderDefault, // t5.css:2237
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        'Đổi',
                        style: VTypography.caption.copyWith(
                          fontWeight: FontWeight.w400, // Global Constraints: .t5rv-split
                          color: colors.textSecondary,
                        ),
                      ),
                      Text(
                        MoneyFormatter.formatMinor(exchangeValueMinor),
                        style: VTypography.bodyDefault.copyWith(
                          fontWeight: FontWeight.w700, // t5.css:2238
                          color: colors.textPrimary,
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
      ),
    );
  }
}

class _NarrowLineItem extends StatelessWidget {
  const _NarrowLineItem({required this.line});

  final ReturnSlipLineView line;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isExchange = line.kind == ReturnSlipLineKind.exc;
    final tagBg = isExchange ? colors.surfaceBrand : VColors.neutral150; // t5.css:2239-2240
    final tagFg = isExchange ? colors.textBrand : colors.textSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9), // t5.css:1986
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center, // t5.css:1986 align-items: center
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6), // t5.css:2239
                      decoration: BoxDecoration(
                        color: tagBg,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        isExchange ? 'Đổi' : 'Trả',
                        style: VTypography.caption.copyWith(
                          fontSize: 11, // t5.css:2239
                          height: 16 / 11,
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
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13, // t5.css:1988
                          height: 18 / 13,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  '${line.qtyText} ${line.unitName} × ${MoneyFormatter.formatMinor(line.unitPriceMinor)}',
                  style: VTypography.caption.copyWith(
                    height: 16 / 12, // t5.css:1989
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            MoneyFormatter.formatMinor(line.totalMinor),
            style: VTypography.bodySmall.copyWith(
              fontSize: 13, // t5.css:1991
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

class _CustomerRow extends StatelessWidget {
  const _CustomerRow({required this.state, this.onTap});

  final SalesReturnExchangeDetailState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isWalkIn = state.isWalkIn;
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          Container(
            width: 30, // t5.css:2243
            height: 30,
            decoration: BoxDecoration(
              color: isWalkIn ? colors.surface : colors.surfaceBrand,
              shape: BoxShape.circle,
              border: isWalkIn ? Border.all(color: colors.borderBrand) : null,
            ),
            child: Center(
              child: isWalkIn
                  ? VIcon(icon: VIcons.person, size: 15, color: colors.textBrand)
                  : Text(
                      draftInitials(state.customerLabel),
                      style: VTypography.caption.copyWith(
                        fontSize: 11, // t5.css:2243
                        fontWeight: FontWeight.w700,
                        color: colors.textBrand,
                      ),
                    ),
            ),
          ),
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
                  style: VTypography.caption.copyWith(
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            VIcon(icon: VIcons.chevronRight, size: 18, color: colors.textMuted),
        ],
      ),
    );
    if (onTap == null) return row;
    return InkWell(
      key: const Key('btn_return_detail_customer'),
      onTap: onTap,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(VRadius.card)),
      child: row,
    );
  }
}

class _SourceOrderRow extends StatelessWidget {
  const _SourceOrderRow({
    required this.orderNumber,
    required this.statusText,
    required this.onTap,
  });

  final String orderNumber;
  final String? statusText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return InkWell(
      key: const Key('btn_return_detail_source_order'),
      onTap: onTap,
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(VRadius.card)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: colors.surfaceBrand,
                borderRadius: BorderRadius.circular(VRadius.input),
              ),
              child: Center(
                child: VIcon(
                  icon: VIcons.receiptText,
                  size: 16,
                  color: colors.textBrand,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Đơn hàng nguồn $orderNumber',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  if (statusText != null)
                    Text(
                      statusText!,
                      style: VTypography.caption.copyWith(
                        fontWeight: FontWeight.w400,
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
    );
  }
}

class _DashedPainter extends CustomPainter {
  const _DashedPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dashWidth = 4.0;
    const dashSpace = 3.0;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, 0),
        Offset((x + dashWidth).clamp(0, size.width), 0),
        paint,
      );
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedPainter oldDelegate) =>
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
