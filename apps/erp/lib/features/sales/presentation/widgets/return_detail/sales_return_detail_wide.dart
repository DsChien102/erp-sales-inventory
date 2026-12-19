import 'package:erp/core/config/wide_layout.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/logic/sales_draft_list_view.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_detail_state.dart';
import 'package:erp/features/sales/logic/sales_return_slip_view.dart';
import 'package:flutter/material.dart';

import '../../support/sales_return_slip_pdf_controller.dart';
import '../web/sales_web_panel.dart';
import 'package:erp/core/widgets/web_list/web_list.dart';

/// SG-15 Chi tiết phiếu đổi/trả — bố cục web hộp 640 (`returnview-web.js webReturnDetailDialog`
/// + `t5.css:1540-1554`).
class SalesReturnDetailWide extends StatelessWidget {
  const SalesReturnDetailWide({
    super.key,
    required this.state,
    required this.controller,
    required this.onBack,
    required this.onClose,
    required this.onOpenSourceOrder,
    required this.onOpenSlipDialog,
    required this.onRetry,
  });

  final SalesReturnExchangeDetailState state;
  final SalesReturnSlipPdfController controller;
  final VoidCallback onBack;
  final VoidCallback onClose;
  final VoidCallback onOpenSourceOrder;
  final VoidCallback onOpenSlipDialog;
  final VoidCallback onRetry;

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

    if (isLoading) {
      return Material(
        key: const Key('wgt_sg13_return_detail_page'),
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.sheet),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DetailDialogHead(
              title: 'Chi tiết phiếu đổi/trả',
              onBack: onBack,
              onClose: onClose,
            ),
            SizedBox(
              key: const Key('wgt_sg13_detail_loading'),
              height: 280,
              child: Center(
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(strokeWidth: 3, color: colors.success),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (isError || detail == null) {
      return Material(
        key: const Key('wgt_sg13_return_detail_page'),
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.sheet),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DetailDialogHead(
              title: 'Chi tiết phiếu đổi/trả',
              onBack: onBack,
              onClose: onClose,
            ),
            Padding(
              key: const Key('wgt_sg13_detail_error'),
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    state.screenError ?? 'Không tải được chi tiết phiếu.',
                    textAlign: TextAlign.center,
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w400, // Global Constraints: .t5rd-err p
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16), // t5.css:1552
                  VButton(
                    key: const Key('btn_sg13_detail_retry'),
                    label: 'Thử lại',
                    tone: VComponentTone.success,
                    onPressed: onRetry,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final statusView = returnSlipStatus(detail.status);
    final amount = returnDetailAmount(detail.settlementPlan);
    final slipTime = returnSlipTime(detail);
    final timeText = slipTime == null ? '' : _formatSpaceDateTime(slipTime);
    final lines = returnSlipLines(detail);
    final sourceStatus = sourceOrderStatusText(state.orderDetail?.returnStatus);
    final busySlip = statusView.busy;

    final badgeTone = switch (statusView.tone) {
      ReturnSlipTone.success => VComponentTone.success,
      ReturnSlipTone.danger => VComponentTone.danger,
      ReturnSlipTone.info => VComponentTone.info,
      ReturnSlipTone.primary => VComponentTone.info,
      ReturnSlipTone.neutral => VComponentTone.neutral,
    };

    return Material(
      key: const Key('wgt_sg13_return_detail_page'),
      color: colors.surface,
      borderRadius: BorderRadius.circular(VRadius.sheet),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DetailDialogHead(
            title: detail.referenceNumber,
            monoTitle: true,
            titleKey: const Key('wgt_sg13_detail_reference'),
            subtitle: timeText,
            badge: VBadge(
              label: statusView.label,
              tone: badgeTone,
              variant: VBadgeVariant.soft,
            ),
            onBack: onBack,
            onClose: onClose,
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: state.orderDetail == null
                            ? const SizedBox.shrink()
                            : Row(
                                children: [
                                  if (state.isWalkIn)
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: colors.surface,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: colors.borderBrand,
                                        ),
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
                                    WebListAvatar(
                                      initials: draftInitials(state.customerLabel),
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
                                          style: VTypography.bodySmall.copyWith(
                                            fontWeight: FontWeight.w400,
                                            color: colors.textSecondary,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                      ),
                      const SizedBox(width: 12), // t5.css:1542
                      Expanded(
                        child: _DetailAmountBox(amount: amount),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _SourceOrderCard(
                    orderNumber: state.orderNumber,
                    statusText: sourceStatus,
                    onTap: onOpenSourceOrder,
                  ),
                  const SizedBox(height: 14),
                  _SlipTableWide(lines: lines),
                  const SizedBox(height: 10),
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
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.borderDefault)),
            ),
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final disabled = busySlip || controller.busy != null;
                return Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    SizedBox(
                      height: 40,
                      child: VButton(
                        key: const Key('btn_return_action_share'),
                        label: 'Chia sẻ phiếu',
                        leading: VIcons.share2,
                        variant: VButtonVariant.secondary,
                        size: VButtonSize.small,
                        enabled: !disabled,
                        onPressed: disabled
                            ? null
                            : () => controller.run(
                                  context,
                                  SalesReturnSlipAction.share,
                                ),
                      ),
                    ),
                    SizedBox(
                      height: 40,
                      child: VButton(
                        key: const Key('btn_return_action_print'),
                        label: 'In phiếu',
                        leading: VIcons.printer,
                        variant: VButtonVariant.secondary,
                        size: VButtonSize.small,
                        enabled: !disabled,
                        onPressed: disabled
                            ? null
                            : () => controller.run(
                                  context,
                                  SalesReturnSlipAction.print,
                                ),
                      ),
                    ),
                    SizedBox(
                      height: 40,
                      child: VButton(
                        key: const Key('btn_return_action_view'),
                        label: 'Xem trước phiếu',
                        leading: VIcons.visibility,
                        tone: VComponentTone.success,
                        size: VButtonSize.small,
                        enabled: !disabled,
                        onPressed: disabled ? null : onOpenSlipDialog,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailDialogHead extends StatelessWidget {
  const _DetailDialogHead({
    required this.title,
    this.monoTitle = false,
    this.titleKey,
    this.subtitle,
    this.badge,
    required this.onBack,
    required this.onClose,
  });

  final String title;
  final bool monoTitle;
  final Key? titleKey;
  final String? subtitle;
  final Widget? badge;
  final VoidCallback onBack;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12), // t5.css:1252
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          if (!hidesBackButton(context)) ...[
          Semantics(
            button: true,
            label: 'Quay lại',
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                key: const Key('btn_return_detail_back'),
                customBorder: const CircleBorder(),
                hoverColor: VColors.neutral150,
                onTap: onBack,
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: Center(
                    child: VIcon(
                      icon: VIcons.arrowLeft,
                      size: 20,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ],
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        key: titleKey,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: (monoTitle
                                ? VTypography.bodyDefaultMono.copyWith(
                                    fontSize: 20,
                                  )
                                : VTypography.headingH3)
                            .copyWith(
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty)
                        Text(
                          subtitle!,
                          style: VTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w400, // Global Constraints: .t5d-at
                            color: colors.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                    ],
                  ),
                ),
                if (badge != null) ...[
                  const SizedBox(width: 10),
                  badge!,
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Semantics(
            button: true,
            label: 'Đóng',
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                key: const Key('btn_return_detail_close'),
                customBorder: const CircleBorder(),
                hoverColor: VColors.neutral150,
                onTap: onClose,
                child: SizedBox(
                  width: 36,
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
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailAmountBox extends StatelessWidget {
  const _DetailAmountBox({required this.amount});

  final ReturnDetailAmount amount;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final (bg, fg) = switch (amount.kind) {
      ReturnDetailAmountKind.collect => (colors.warningBg, colors.warning), // t5.css:1543-1545
      ReturnDetailAmountKind.refund ||
      ReturnDetailAmountKind.entitled => (colors.successBg, colors.success), // t5.css:1546-1547
      ReturnDetailAmountKind.zero => (VColors.neutral50, colors.textPrimary), // Q14
    };

    return Container(
      key: const Key('wgt_sg15_amount'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), // t5.css:1543
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(
              amount.label,
              style: VTypography.bodyDefault.copyWith(
                fontWeight: FontWeight.w700, // t5.css:1544
                color: fg,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            MoneyFormatter.formatMinor(amount.amountMinor),
            style: VTypography.bodyDefaultMono.copyWith(
              fontSize: 20, // t5.css:1545
              fontWeight: FontWeight.w700,
              color: fg,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceOrderCard extends StatelessWidget {
  const _SourceOrderCard({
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
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(VRadius.card),
      child: InkWell(
        key: const Key('btn_return_detail_source_order'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(VRadius.card),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), // t5.css:1548
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(VRadius.card),
            border: Border.all(color: colors.borderDefault),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: VColors.neutral150,
                  borderRadius: BorderRadius.circular(VRadius.input),
                ),
                child: Center(
                  child: VIcon(
                    icon: VIcons.receipt,
                    size: 18,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Đơn hàng nguồn $orderNumber',
                      style: VTypography.bodyDefault.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    if (statusText != null)
                      Text(
                        statusText!,
                        style: VTypography.bodySmall.copyWith(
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
      ),
    );
  }
}

class _SlipTableWide extends StatelessWidget {
  const _SlipTableWide({required this.lines});

  final List<ReturnSlipLineView> lines;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: VColors.neutral50,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(VRadius.card),
              ),
              border: Border(bottom: BorderSide(color: colors.borderDefault)),
            ),
            child: Row(
              children: [
                const SizedBox(width: 44), // t5.css:1550
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Sản phẩm',
                    style: VTypography.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                SizedBox(
                  width: 40,
                  child: Text(
                    'SL',
                    textAlign: TextAlign.right,
                    style: VTypography.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 100,
                  child: Text(
                    'Đơn giá',
                    textAlign: TextAlign.right,
                    style: VTypography.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 110,
                  child: Text(
                    'Thành tiền',
                    textAlign: TextAlign.right,
                    style: VTypography.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < lines.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: colors.borderDefault),
            _TableLineRow(line: lines[i]),
          ],
        ],
      ),
    );
  }
}

class _TableLineRow extends StatelessWidget {
  const _TableLineRow({required this.line});

  final ReturnSlipLineView line;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isRet = line.kind == ReturnSlipLineKind.ret;
    final tagBg = isRet ? colors.successBg : colors.infoBg; // t5.css:1526-1527
    final tagFg = isRet ? colors.success : colors.info;
    final prefix = isRet ? '-' : '+';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 44, // t5.css:1550
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7),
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
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  line.unitName,
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              line.qtyText,
              textAlign: TextAlign.right,
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w400,
                color: colors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 100,
            child: Text(
              MoneyFormatter.formatMinor(line.unitPriceMinor),
              textAlign: TextAlign.right,
              style: VTypography.bodySmallMono.copyWith(
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 110,
            child: Text(
              '$prefix${MoneyFormatter.formatMinor(line.totalMinor)}',
              textAlign: TextAlign.right,
              style: VTypography.bodyDefaultMono.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _formatSpaceDateTime(DateTime value) {
  final ict = VDateTime.toIct(value);
  final dd = ict.day.toString().padLeft(2, '0');
  final mm = ict.month.toString().padLeft(2, '0');
  final hh = ict.hour.toString().padLeft(2, '0');
  final min = ict.minute.toString().padLeft(2, '0');
  return '$dd/$mm/${ict.year} $hh:$min';
}
