import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_order_detail_view.dart';
import 'package:erp/features/sales/logic/sales_order_list_view.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_order_detail_vm.dart';
import 'package:flutter/material.dart';

import '../web/sales_form_dialog_frame.dart';
import 'sales_order_detail_parts.dart';

/// Mở SG-09d Phiếu đổi/trả (Q29).
Future<void> openSalesOrderReturnList(
  BuildContext context, {
  required String orderId,
  required String orderNumber,
  required String customerName,
  required List<SalesReturnExchangeSlipItemVm> returns,
  required ValueChanged<String> onOpenReturnDetail,
  VoidCallback? onCloseDetail,
}) {
  final wide = ordersUseWebLayout(MediaQuery.sizeOf(context));
  if (wide) {
    return showDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierColor: VColors.neutral900.withValues(alpha: 0.48),
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.all(16),
        child: SalesOrderReturnListWide(
          orderId: orderId,
          orderNumber: orderNumber,
          customerName: customerName,
          returns: returns,
          onOpenReturnDetail: onOpenReturnDetail,
          onBack: () => Navigator.of(dialogCtx).pop(),
          onClose: () {
            Navigator.of(dialogCtx).pop();
            onCloseDetail?.call();
          },
        ),
      ),
    );
  }

  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SalesOrderReturnListNarrow(
        orderId: orderId,
        orderNumber: orderNumber,
        customerName: customerName,
        returns: returns,
        onOpenReturnDetail: onOpenReturnDetail,
      ),
    ),
  );
}

/// SG-09d iPhone (← `returnListPage`, `t5.css:1471-1495`).
class SalesOrderReturnListNarrow extends StatelessWidget {
  const SalesOrderReturnListNarrow({
    super.key,
    required this.orderId,
    required this.orderNumber,
    required this.customerName,
    required this.returns,
    required this.onOpenReturnDetail,
  });

  final String orderId;
  final String orderNumber;
  final String customerName;
  final List<SalesReturnExchangeSlipItemVm> returns;
  final ValueChanged<String> onOpenReturnDetail;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final slips = newestFirst(returns);
    final net = cumulativeDifference(slips);
    final Color netColor = net > 0
        ? colors.textBrand
        : net < 0
        ? colors.warning
        : colors.textPrimary;

    return Scaffold(
      key: const Key('wgt_sg08_return_list_page'),
      backgroundColor: colors.background,
      appBar: salesDetailNarrowAppBar(
        context,
        title: 'Phiếu đổi/trả',
        onBack: () => Navigator.of(context).pop(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16), // t5.css:1474
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 2, 2, 4), // t5.css:1476
              child: Text.rich(
                TextSpan(
                  style: VTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                  children: [
                    TextSpan(
                      text: orderNumber,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    TextSpan(text: ' · $customerName'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _SumTile(
                    label: 'Số lần đổi/trả',
                    value: '${slips.length}',
                    valueColor: colors.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SumTile(
                    label: 'Chênh lệch cộng dồn',
                    value: signedMoney(net),
                    valueColor: netColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(VRadius.card),
                border: Border.all(color: colors.borderDefault),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var i = 0; i < slips.length; i++) ...[
                    if (i > 0)
                      Padding(
                        padding: const EdgeInsets.only(left: 14),
                        child: Divider(
                          height: 1,
                          thickness: 1,
                          color: colors.borderDefault,
                        ),
                      ),
                    _NarrowSlipRow(
                      slip: slips[i],
                      onTap: slips[i].returnExchangeId.isEmpty
                          ? null
                          : () => onOpenReturnDetail(slips[i].returnExchangeId),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SumTile extends StatelessWidget {
  const _SumTile({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), // t5.css:1479
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: VTypography.caption.copyWith(
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 18, // t5.css:1481
              height: 24 / 18,
              fontWeight: FontWeight.w700,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _NarrowSlipRow extends StatelessWidget {
  const _NarrowSlipRow({required this.slip, this.onTap});
  final SalesReturnExchangeSlipItemVm slip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final enabled = onTap != null;
    final diff = slip.differenceMinor;
    final diffColor = diff > 0
        ? colors.textBrand
        : diff < 0
        ? colors.warning
        : colors.textPrimary;
    final subLabel = diff > 0
        ? 'Khách trả thêm'
        : diff < 0
        ? 'Hoàn lại khách'
        : 'Không chênh lệch';

    final content = Opacity(
      opacity: enabled ? 1.0 : 0.5, // t5.css:1488
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56), // t5.css:1487
        child: Padding(
          padding: EdgeInsets.fromLTRB(14, 8, enabled ? 10 : 14, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          slip.slipNumber,
                          style: VTypography.bodyDefault.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          signedMoney(diff),
                          style: VTypography.bodyDefault.copyWith(
                            fontWeight: FontWeight.w700,
                            color: diffColor,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          orderDetailAtLabel(slip.dateFormatted),
                          style: VTypography.caption.copyWith(
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          subLabel,
                          style: VTypography.caption.copyWith(
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (enabled) ...[
                const SizedBox(width: 8),
                VIcon(
                  icon: VIcons.chevronRight,
                  size: 16,
                  color: colors.textMuted,
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (!enabled) {
      return Semantics(
        enabled: false,
        child: Container(
          key: Key('card_sg09d_slip_${slip.returnExchangeId}'),
          child: content,
        ),
      );
    }
    return InkWell(
      key: Key('card_sg09d_slip_${slip.returnExchangeId}'),
      onTap: onTap,
      child: content,
    );
  }
}

/// SG-09d Web — hộp 600 dạng bảng (← `webReturnListDialog`, `t5.css:1287-1300`).
class SalesOrderReturnListWide extends StatelessWidget {
  const SalesOrderReturnListWide({
    super.key,
    required this.orderId,
    required this.orderNumber,
    required this.customerName,
    required this.returns,
    required this.onOpenReturnDetail,
    required this.onBack,
    required this.onClose,
  });

  final String orderId;
  final String orderNumber;
  final String customerName;
  final List<SalesReturnExchangeSlipItemVm> returns;
  final ValueChanged<String> onOpenReturnDetail;
  final VoidCallback onBack;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final slips = newestFirst(returns);

    return SalesFormDialogFrame(
      key: const Key('wgt_sg08_return_list_page'),
      width: 600, // t5.css:1287
      title: 'Phiếu đổi/trả',
      subtitle: 'Đơn $orderNumber · $customerName',
      monoSubtitle: true,
      headerDivider: true,
      onBack: onBack,
      backKey: const Key('btn_sg09_sub_back'),
      onClose: onClose,
      closeKey: const Key('btn_sg09_sub_close'),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Các lần đổi/trả (${slips.length})',
              style: VTypography.bodyDefault.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: colors.borderDefault),
                borderRadius: BorderRadius.circular(VRadius.card),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ), // t5.css:1295
                    color: VColors.neutral50,
                    child: Row(
                      children: [
                        SizedBox(width: 96, child: _HeadCell('Số phiếu', colors)),
                        const SizedBox(width: 10),
                        SizedBox(width: 120, child: _HeadCell('Thời gian', colors)),
                        const SizedBox(width: 10),
                        SizedBox(width: 92, child: _HeadCell('Trạng thái', colors)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _HeadCell(
                            'Chênh lệch',
                            colors,
                            align: TextAlign.right,
                          ),
                        ),
                        const SizedBox(width: 24),
                      ],
                    ),
                  ),
                  for (final slip in slips) ...[
                    Divider(height: 1, thickness: 1, color: colors.borderDefault),
                    () {
                      final enabled = slip.returnExchangeId.isNotEmpty;
                      final diff = slip.differenceMinor;
                      final diffColor = diff > 0
                          ? colors.primary
                          : diff < 0
                          ? colors.warning
                          : colors.textSecondary;
                      final row = Opacity(
                        opacity: enabled ? 1.0 : 0.55, // t5.css:1298
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ), // t5.css:1293
                          child: Row(
                            children: [
                              SizedBox(
                                width: 96,
                                child: Text(
                                  slip.slipNumber,
                                  style: VTypography.bodySmallMono.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                width: 120,
                                child: Text(
                                  slip.dateFormatted,
                                  style: VTypography.bodySmall.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                width: 92,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: VBadge(
                                    label: slip.statusText,
                                    tone: VComponentTone.success,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  returnDiffText(diff),
                                  textAlign: TextAlign.right,
                                  style: VTypography.bodySmall.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: diffColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 16,
                                child: enabled
                                    ? VIcon(
                                        icon: VIcons.chevronRight,
                                        size: 16,
                                        color: colors.textMuted,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      );
                      if (!enabled) {
                        return Container(
                          key: Key('card_sg09d_slip_${slip.returnExchangeId}'),
                          child: row,
                        );
                      }
                      return InkWell(
                        key: Key('card_sg09d_slip_${slip.returnExchangeId}'),
                        onTap: () => onOpenReturnDetail(slip.returnExchangeId),
                        child: row,
                      );
                    }(),
                  ],
                ],
              ),
            ),
          ],
        ),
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
