import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/logic/sales_order_detail_view.dart';
import 'package:erp/features/sales/logic/sales_order_list_view.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_order_detail_vm.dart';
import 'package:erp/features/sales/presentation/models/sales_order_settlement/sales_order_payment_vm.dart';
import 'package:erp/features/sales/presentation/navigation/sales_typed_routes.dart';
import 'package:flutter/material.dart';

import '../web/sales_form_dialog_frame.dart';
import 'sales_order_detail_parts.dart';

/// Mở SG-09b Thanh toán & công nợ (Q25).
Future<void> openSalesOrderPaymentDebt(
  BuildContext context, {
  required String orderNumber,
  required String customerName,
  required SalesOrderPaymentVm payment,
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
        child: SalesOrderPaymentDebtWide(
          orderNumber: orderNumber,
          customerName: customerName,
          payment: payment,
          onBack: () => Navigator.of(dialogCtx).pop(),
          onClose: () {
            Navigator.of(dialogCtx).pop();
            onCloseDetail?.call();
          },
          onOpenCounterpart: (counterpartId) {
            Navigator.of(dialogCtx).pop();
            SalesOrderDetailRoute(orderId: counterpartId).pushReplacement(context);
          },
        ),
      ),
    );
  }

  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SalesOrderPaymentDebtNarrow(
        orderNumber: orderNumber,
        customerName: customerName,
        payment: payment,
      ),
    ),
  );
}

/// SG-09b iPhone (← `paymentDebtPage`, `t5.css:1409-1448`).
class SalesOrderPaymentDebtNarrow extends StatelessWidget {
  const SalesOrderPaymentDebtNarrow({
    super.key,
    required this.orderNumber,
    required this.customerName,
    required this.payment,
  });

  final String orderNumber;
  final String customerName;
  final SalesOrderPaymentVm payment;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final got = payment.netPaidMinor;
    final ratio = payment.orderTotalMinor > 0
        ? (got / payment.orderTotalMinor).clamp(0.0, 1.0)
        : 1.0;
    final warn = payment.outstandingMinor > 0;
    final (Color tagBg, Color tagFg) = switch (payment.settlementStatus) {
      SalesSettlementStatus.unpaid ||
      SalesSettlementStatus.partiallyPaid => (colors.warningBg, colors.warning),
      SalesSettlementStatus.fullyPaid ||
      SalesSettlementStatus.noBalance => (colors.surfaceBrand, colors.textBrand),
      _ => (VColors.neutral100, colors.textSecondary),
    };
    final slips = payment.returnSlipBreakdowns.reversed.toList(growable: false);

    return Scaffold(
      key: const Key('wgt_sg08_payment_debt_page'),
      backgroundColor: colors.background,
      appBar: salesDetailNarrowAppBar(
        context,
        title: 'Thanh toán & công nợ',
        onBack: () => Navigator.of(context).pop(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16), // t5.css:1412
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Context row
            Padding(
              key: const Key('wgt_sg08_payment_debt_context'),
              padding: const EdgeInsets.fromLTRB(2, 2, 2, 10), // t5.css:1414
              child: Row(
                children: [
                  Expanded(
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    height: 20, // t5.css:1417
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tagBg,
                      borderRadius: BorderRadius.circular(VRadius.pill),
                    ),
                    child: Text(
                      payment.settlementLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: tagFg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Hero card
            Container(
              key: const Key('wgt_sg08_payment_debt_current_status'),
              margin: const EdgeInsets.only(bottom: 8), // t5.css:1421
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(VRadius.card),
                border: Border.all(color: colors.borderDefault),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Còn phải thu',
                    style: VTypography.caption.copyWith(
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    MoneyFormatter.formatMinor(payment.outstandingMinor),
                    style: TextStyle(
                      fontSize: 26, // t5.css:1423
                      height: 32 / 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                      color: warn ? colors.warning : colors.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(VRadius.pill),
                    child: Container(
                      height: 6, // t5.css:1425
                      color: VColors.neutral100,
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: ratio,
                        child: Container(color: colors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _MetaText('Đã thu', MoneyFormatter.formatMinor(got), colors),
                      _MetaText(
                        'Tổng đơn',
                        MoneyFormatter.formatMinor(payment.orderTotalMinor),
                        colors,
                      ),
                    ],
                  ),
                  if (payment.dueDateFormatted != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.only(top: 10),
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: colors.borderDefault)),
                      ),
                      child: Row(
                        children: [
                          VIcon(
                            icon: VIcons.calendar,
                            size: 14, // t5.css:1430
                            color: colors.warning,
                          ),
                          const SizedBox(width: 6),
                          Text.rich(
                            TextSpan(
                              style: VTypography.caption.copyWith(
                                fontWeight: FontWeight.w400,
                                color: colors.textSecondary,
                              ),
                              children: [
                                const TextSpan(text: 'Hẹn thanh toán '),
                                TextSpan(
                                  text: payment.dueDateFormatted!,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Methods group
            _GroupedCard(
              children: [
                _NarrowKvRow(
                  label: 'Tiền mặt',
                  value: MoneyFormatter.formatMinor(payment.paidCashAmountMinor),
                ),
                _NarrowKvRow(
                  label: 'Chuyển khoản',
                  value: MoneyFormatter.formatMinor(payment.paidBankAmountMinor),
                ),
                if (payment.offsetMinor > 0)
                  _NarrowKvRow(
                    key: const Key('wgt_sg09b_offset_total'),
                    label: 'Đã cấn trừ',
                    value: MoneyFormatter.formatMinor(payment.offsetMinor),
                  ),
              ],
            ),
            // Original order breakdown
            if (payment.originalOrderBreakdown != null) ...[
              const _Cap('Từ đơn hàng gốc'),
              _GroupedCard(
                key: const Key('wgt_sg08_payment_debt_original_order'),
                children: [
                  _NarrowKvRow(
                    label: 'Tổng đơn',
                    value: MoneyFormatter.formatMinor(
                      payment.originalOrderBreakdown!.orderTotalMinor,
                    ),
                  ),
                  if (payment.originalOrderBreakdown!.paidCashMinor > 0)
                    _NarrowKvRow(
                      label: 'Đã thanh toán (Tiền mặt)',
                      value: MoneyFormatter.formatMinor(
                        payment.originalOrderBreakdown!.paidCashMinor,
                      ),
                    ),
                  if (payment.originalOrderBreakdown!.paidBankMinor > 0)
                    _NarrowKvRow(
                      label: 'Đã thanh toán (Chuyển khoản)',
                      value: MoneyFormatter.formatMinor(
                        payment.originalOrderBreakdown!.paidBankMinor,
                      ),
                    ),
                  _NarrowKvRow(
                    label: 'Còn phải thu',
                    value: MoneyFormatter.formatMinor(
                      payment.originalOrderBreakdown!.outstandingMinor,
                    ),
                  ),
                ],
              ),
            ],
            // Return slips breakdown (newest first)
            for (final slip in slips) ...[
              _Cap('Từ phiếu đổi/trả ${slip.slipNumber}'),
              _GroupedCard(
                key: Key('wgt_sg08_payment_debt_return_${slip.slipNumber}'),
                children: [
                  () {
                    final line = slipMoneyLine(
                      slip.netDifferenceMinor ?? slip.customerPaysExtraMinor,
                    );
                    return _NarrowKvRow(label: line.label, value: line.amount);
                  }(),
                ],
              ),
            ],
            // Transactions
            if (payment.transactions.isNotEmpty) ...[
              _Cap('Giao dịch · ${payment.transactions.length}'),
              _GroupedCard(
                key: const Key('wgt_sg08_payment_debt_transactions'),
                children: [
                  for (final tx in payment.transactions) _NarrowTxRow(tx: tx),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _MetaText(String label, String value, VColorScheme colors) {
    return Text.rich(
      TextSpan(
        style: VTypography.caption.copyWith(
          fontWeight: FontWeight.w400,
          color: colors.textSecondary,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        children: [
          TextSpan(text: '$label '),
          TextSpan(
            text: value,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// SG-09b Web — hộp 600 (← `webPaymentDialog`, `t5.css:1249-1273`).
class SalesOrderPaymentDebtWide extends StatelessWidget {
  const SalesOrderPaymentDebtWide({
    super.key,
    required this.orderNumber,
    required this.customerName,
    required this.payment,
    required this.onBack,
    required this.onClose,
    this.onOpenCounterpart,
  });

  final String orderNumber;
  final String customerName;
  final SalesOrderPaymentVm payment;
  final VoidCallback onBack;
  final VoidCallback onClose;
  final ValueChanged<String>? onOpenCounterpart;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final cells = <({String label, String value, bool isText, bool warn, Key? key})>[
      (
        label: 'Trạng thái',
        value: payment.settlementLabel,
        isText: true,
        warn: false,
        key: null,
      ),
      (
        label: 'Tổng đơn',
        value: MoneyFormatter.formatMinor(payment.orderTotalMinor),
        isText: false,
        warn: false,
        key: null,
      ),
      if (payment.paidCashAmountMinor > 0)
        (
          label: 'Đã thanh toán (Tiền mặt)',
          value: MoneyFormatter.formatMinor(payment.paidCashAmountMinor),
          isText: false,
          warn: false,
          key: null,
        ),
      if (payment.paidBankAmountMinor > 0)
        (
          label: 'Đã thanh toán (Chuyển khoản)',
          value: MoneyFormatter.formatMinor(payment.paidBankAmountMinor),
          isText: false,
          warn: false,
          key: null,
        ),
      if (payment.paidCashAmountMinor <= 0 && payment.paidBankAmountMinor <= 0)
        (
          label: 'Đã thanh toán',
          value: MoneyFormatter.formatMinor(payment.netPaidMinor),
          isText: false,
          warn: false,
          key: null,
        ),
      if (payment.offsetMinor > 0)
        (
          label: 'Đã cấn trừ',
          value: MoneyFormatter.formatMinor(payment.offsetMinor),
          isText: false,
          warn: false,
          key: const Key('wgt_sg09b_offset_total'),
        ),
      (
        label: 'Còn phải thu',
        value: MoneyFormatter.formatMinor(payment.outstandingMinor),
        isText: false,
        warn: payment.outstandingMinor > 0,
        key: null,
      ),
      if (payment.dueDateFormatted != null)
        (
          label: 'Hẹn thanh toán',
          value: payment.dueDateFormatted!,
          isText: false,
          warn: false,
          key: null,
        ),
    ];
    final pad = (3 - (cells.length % 3)) % 3;
    final slips = payment.returnSlipBreakdowns.reversed.toList(growable: false);

    return SalesFormDialogFrame(
      key: const Key('wgt_sg08_payment_debt_page'),
      width: 600, // t5.css:1251
      title: 'Thanh toán & công nợ',
      subtitle: '#$orderNumber · $customerName',
      monoSubtitle: true,
      headerDivider: true,
      onBack: onBack,
      backKey: const Key('btn_sg09_sub_back'),
      onClose: onClose,
      closeKey: const Key('btn_sg09_sub_close'),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24), // t5.css:1255
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _WideCap('Tình trạng hiện tại', topMargin: 0),
            const SizedBox(height: 8),
            Container(
              key: const Key('wgt_sg08_payment_debt_current_status'),
              decoration: BoxDecoration(
                border: Border.all(color: colors.borderDefault),
                borderRadius: BorderRadius.circular(VRadius.card),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var row = 0; row < (cells.length + pad) ~/ 3; row++) ...[
                    if (row > 0) Divider(height: 1, thickness: 1, color: colors.borderDefault),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var col = 0; col < 3; col++) ...[
                            if (col > 0)
                              VerticalDivider(
                                width: 1,
                                thickness: 1,
                                color: colors.borderDefault,
                              ),
                            Expanded(
                              child: () {
                                final idx = row * 3 + col;
                                if (idx >= cells.length) {
                                  return const SizedBox(height: 60);
                                }
                                final c = cells[idx];
                                return Container(
                                  key: c.key,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  // Nhãn dài xuống 2 dòng: số tiền vẫn thẳng hàng ở đáy ô.
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        c.label,
                                        style: VTypography.caption.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        c.value,
                                        style:
                                            (c.isText
                                                    ? VTypography.bodyDefault
                                                    : VTypography.bodyDefaultMono.copyWith(
                                                        fontSize: 16,
                                                        height: 24 / 16,
                                                      ))
                                                .copyWith(
                                                  fontWeight: FontWeight.w700,
                                                  color: c.warn
                                                      ? colors.warning
                                                      : colors.textPrimary,
                                                ),
                                      ),
                                    ],
                                  ),
                                );
                              }(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (payment.originalOrderBreakdown != null) ...[
              const _WideCap('Từ đơn hàng gốc'),
              const SizedBox(height: 8),
              _KvTable(
                key: const Key('wgt_sg08_payment_debt_original_order'),
                rows: [
                  (
                    label: 'Tổng đơn',
                    value: MoneyFormatter.formatMinor(
                      payment.originalOrderBreakdown!.orderTotalMinor,
                    ),
                    onTap: null,
                    key: null,
                  ),
                  if (payment.originalOrderBreakdown!.paidCashMinor > 0)
                    (
                      label: 'Đã thanh toán (Tiền mặt)',
                      value: MoneyFormatter.formatMinor(
                        payment.originalOrderBreakdown!.paidCashMinor,
                      ),
                      onTap: null,
                      key: null,
                    ),
                  if (payment.originalOrderBreakdown!.paidBankMinor > 0)
                    (
                      label: 'Đã thanh toán (Chuyển khoản)',
                      value: MoneyFormatter.formatMinor(
                        payment.originalOrderBreakdown!.paidBankMinor,
                      ),
                      onTap: null,
                      key: null,
                    ),
                  (
                    label: 'Còn phải thu',
                    value: MoneyFormatter.formatMinor(
                      payment.originalOrderBreakdown!.outstandingMinor,
                    ),
                    onTap: null,
                    key: null,
                  ),
                ],
              ),
            ],
            for (final slip in slips) ...[
              _WideCap('Từ phiếu đổi/trả #${slip.slipNumber}'),
              const SizedBox(height: 8),
              _KvTable(
                key: Key('wgt_sg08_payment_debt_return_${slip.slipNumber}'),
                rows: [
                  () {
                    final line = slipMoneyLine(
                      slip.netDifferenceMinor ?? slip.customerPaysExtraMinor,
                    );
                    return (
                      label: line.label,
                      value: line.amount,
                      onTap: null,
                      key: null,
                    );
                  }(),
                ],
              ),
            ],
            if (payment.transactions.isNotEmpty) ...[
              const _WideCap('Giao dịch'),
              const SizedBox(height: 8),
              _KvTable(
                key: const Key('wgt_sg08_payment_debt_transactions'),
                rows: [
                  for (final tx in payment.transactions)
                    (
                      label: tx.kindLabel != null
                          ? '${tx.kindLabel} · ${tx.methodLabel}'
                          : tx.methodLabel,
                      value: MoneyFormatter.formatMinor(tx.amountMinor),
                      key: tx.counterpartSalesOrderId != null
                          ? Key('wgt_sg09b_offset_tx_${tx.transactionId}')
                          : null,
                      onTap: tx.counterpartSalesOrderId != null && onOpenCounterpart != null
                          ? () => onOpenCounterpart!(tx.counterpartSalesOrderId!)
                          : null,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Cap extends StatelessWidget {
  const _Cap(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 6), // t5.css:1432
      child: Text(
        text,
        style: VTypography.caption.copyWith(
          height: 16 / 12,
          fontWeight: FontWeight.w600,
          color: context.vColors.textSecondary,
        ),
      ),
    );
  }
}

class _WideCap extends StatelessWidget {
  const _WideCap(this.text, {this.topMargin = 16});
  final String text;
  final double topMargin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: topMargin),
      child: Text(
        text,
        style: VTypography.bodyDefault.copyWith(
          fontWeight: FontWeight.w700, // t5.css:1256
          color: context.vColors.textPrimary,
        ),
      ),
    );
  }
}

class _GroupedCard extends StatelessWidget {
  const _GroupedCard({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Divider(height: 1, thickness: 1, color: colors.borderDefault),
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _NarrowKvRow extends StatelessWidget {
  const _NarrowKvRow({super.key, required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40), // t5.css:1436
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: VTypography.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              value,
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NarrowTxRow extends StatelessWidget {
  const _NarrowTxRow({required this.tx});
  final SalesOrderPaymentTransactionVm tx;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isOffset = tx.counterpartSalesOrderId != null;
    final isRefund = tx.kindLabel == 'Hoàn tiền';
    final isBank = tx.methodLabel.toLowerCase().contains('chuyển khoản');
    final icon = isOffset
        ? VIcons.history
        : isBank
        ? VIcons.qrCode
        : VIcons.coins;
    final String title;
    final String subtitle;
    if (isOffset) {
      title = 'Cấn trừ';
      final parts = tx.methodLabel.split(' · ');
      subtitle = parts.length > 1
          ? parts[1].replaceFirst('từ ', 'Từ ').replaceFirst('sang ', 'Sang ')
          : tx.methodLabel;
    } else {
      title = tx.kindLabel ?? 'Giao dịch';
      subtitle = tx.methodLabel;
    }
    final amountText = '${isRefund ? '−' : '+'}${MoneyFormatter.formatMinor(tx.amountMinor)}';

    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 50), // t5.css:1438
      child: Padding(
        padding: EdgeInsets.fromLTRB(14, 6, isOffset ? 10 : 14, 6),
        child: Row(
          children: [
            Container(
              width: 30, // t5.css:1440
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isRefund ? VColors.neutral100 : colors.surfaceBrand,
                borderRadius: BorderRadius.circular(8),
              ),
              child: VIcon(
                icon: icon,
                size: 16,
                color: isRefund ? colors.textSecondary : colors.textBrand,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: VTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: VTypography.caption.copyWith(
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              amountText,
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w700,
                color: isRefund ? colors.textSecondary : colors.textBrand,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (isOffset) ...[
              const SizedBox(width: 4),
              VIcon(
                icon: VIcons.chevronRight,
                size: 16,
                color: colors.textMuted,
              ),
            ],
          ],
        ),
      ),
    );

    if (!isOffset) return content;
    return InkWell(
      key: Key('wgt_sg09b_offset_tx_${tx.transactionId}'),
      onTap: () => SalesOrderDetailRoute(orderId: tx.counterpartSalesOrderId!).push(context),
      child: content,
    );
  }
}

class _KvTable extends StatelessWidget {
  const _KvTable({super.key, required this.rows});

  final List<({String label, String value, VoidCallback? onTap, Key? key})> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: colors.borderDefault),
            () {
              final r = rows[i];
              final isLink = r.onTap != null;
              final child = Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ), // t5.css:1264
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      r.label,
                      style: VTypography.bodyDefault.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          r.value,
                          style: VTypography.bodyDefaultMono.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isLink ? colors.textBrand : colors.textPrimary,
                          ),
                        ),
                        if (isLink) ...[
                          const SizedBox(width: 4),
                          VIcon(
                            icon: VIcons.chevronRight,
                            size: 16,
                            color: colors.textBrand,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              );
              if (!isLink) return Container(key: r.key, child: child);
              return InkWell(
                key: r.key,
                onTap: r.onTap,
                child: child,
              );
            }(),
          ],
        ],
      ),
    );
  }
}
