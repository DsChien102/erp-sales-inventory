import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/logic/sales_checkout_state.dart';
import 'package:erp/features/sales/logic/sales_checkout_view.dart';
import 'package:erp/features/sales/logic/sales_draft_list_view.dart';
import 'package:erp/features/sales/logic/sales_transfer_account_cubit.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_checkout_draft_args.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_checkout_vm.dart';
import 'package:flutter/material.dart';

import '../transfer_qr/sales_transfer_qr.dart';
import 'sales_checkout_status.dart';
import 'sales_percent_segment.dart';

const String kCheckoutOverTotalMessage =
    'Số tiền thanh toán không được vượt quá tổng cần trả.';

/// SG-06 Thanh toán — bố cục iPhone (< 1024), theo `checkout.js` + `t5.css:1752-1791`.
class SalesCheckoutNarrow extends StatelessWidget {
  const SalesCheckoutNarrow({
    super.key,
    required this.state,
    required this.args,
    required this.now,
    required this.transactionCodeController,
    required this.onMode,
    required this.onCashChanged,
    required this.onBankChanged,
    required this.onEditAmount,
    required this.onPercent,
    required this.onCodeChanged,
    required this.onDueDate,
    required this.onContinue,
    required this.onRetryPrecheck,
    required this.onCheckAgain,
    required this.onBackToCompose,
    required this.onBack,
  });

  final SalesCheckoutState state;
  final SalesCheckoutDraftArgs args;
  final DateTime now;
  final TextEditingController transactionCodeController;
  final ValueChanged<SalesPaymentMode> onMode;
  final ValueChanged<int> onCashChanged;
  final ValueChanged<int> onBankChanged;
  final void Function({required bool isCash}) onEditAmount;
  final ValueChanged<int> onPercent;
  final ValueChanged<String> onCodeChanged;
  final ValueChanged<DateTime> onDueDate;
  final VoidCallback onContinue;
  final VoidCallback onRetryPrecheck;
  final VoidCallback onCheckAgain;
  final VoidCallback onBackToCompose;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final branch = checkoutBodyBranch(state);
    final vm = state.vm;
    final isSubmitting = state.attemptStatus == SalesCheckoutAttemptStatus.submitting;
    final isRecovering = branch == SalesCheckoutBodyBranch.recovering;
    final isStatusPage = branch == SalesCheckoutBodyBranch.recovering ||
        branch == SalesCheckoutBodyBranch.unknown ||
        branch == SalesCheckoutBodyBranch.blocked;
    final isPrecheckError = branch == SalesCheckoutBodyBranch.precheckError;
    final backDisabled = isSubmitting || isRecovering;
    final busy = isSubmitting ||
        isRecovering ||
        state.status == SalesCheckoutStatus.prechecking;
    final canFinalize = state.status == SalesCheckoutStatus.ready &&
        state.attemptStatus == SalesCheckoutAttemptStatus.idle &&
        vm.canFinalizePayment &&
        !isPrecheckError;

    return Scaffold(
      key: const Key('wgt_sg05_checkout_page'),
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          key: const Key('btn_sg05_back'),
          tooltip: 'Quay lại',
          onPressed: backDisabled ? null : onBack,
          icon: VIcon(
            icon: VIcons.chevronLeft,
            color: backDisabled ? colors.textMuted : colors.textPrimary,
          ),
        ),
        title: Text(
          'Thanh toán',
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
      body: isStatusPage
          ? SalesCheckoutStatusBody(
              branch: branch,
              state: state,
              onCheckAgain: onCheckAgain,
              onBackToCompose: onBackToCompose,
            )
          : IgnorePointer(
              ignoring: isSubmitting,
              child: Opacity(
                opacity: isSubmitting ? 0.55 : 1.0, // t5.css:2335
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16), // t5.css:1754
                  children: [
                    if (isPrecheckError) ...[
                      Padding(
                        key: const Key('wgt_sg05_precheck_error'),
                        padding: const EdgeInsets.only(bottom: 16), // t5.css:2336
                        child: VBanner(
                          status: VBannerStatus.error,
                          title: 'Không kiểm tra được thanh toán',
                          description: state.errorMessage ?? 'Vui lòng thử lại.',
                          footer: VButton(
                            key: const Key('btn_sg05_retry_precheck'),
                            label: 'Thử lại',
                            variant: VButtonVariant.secondary,
                            size: VButtonSize.small,
                            onPressed: onRetryPrecheck,
                          ),
                        ),
                      ),
                    ],
                    _NarrowCustomerRow(vm: vm),
                    const SizedBox(height: 12), // t5.css:1754
                    _NarrowMethodTiles(
                      selected: vm.paymentMode,
                      onSelected: busy ? (_) {} : onMode,
                    ),
                    const SizedBox(height: 12),
                    ..._buildInputs(context, vm, busy),
                    const SizedBox(height: 12),
                    _NarrowReceiptCard(
                      vm: vm,
                      now: now,
                      enabled: !busy,
                      onDueDate: onDueDate,
                    ),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: isStatusPage
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(top: BorderSide(color: colors.borderDefault)),
              ),
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(16, 12, 16, 12), // t5.css:1788
                child: SizedBox(
                  height: 48, // t5.css:1790
                  child: VButton(
                    key: const Key('btn_sg05_finalize'),
                    label: isSubmitting ? 'Đang hoàn tất...' : 'Tiếp tục',
                    tone: VComponentTone.success,
                    fullWidth: true,
                    isLoading: busy,
                    enabled: canFinalize,
                    onPressed: (canFinalize && !busy) ? onContinue : null,
                  ),
                ),
              ),
            ),
    );
  }

  List<Widget> _buildInputs(
    BuildContext context,
    SalesCheckoutVm vm,
    bool busy,
  ) {
    final colors = context.vColors;
    final mixed = vm.paymentMode == SalesPaymentMode.mixed;
    final showCash = vm.paymentMode == SalesPaymentMode.cash || mixed;
    final showBank = vm.paymentMode == SalesPaymentMode.bankTransfer || mixed;
    final paidForPercent = vm.paymentMode == SalesPaymentMode.cash
        ? vm.cashPaidMinor
        : vm.bankPaidMinor;
    final percentIdx = checkoutPercentIndex(
      paidMinor: paidForPercent,
      totalMinor: vm.displayedTotalAmountMinor,
      isWalkIn: vm.isWalkIn,
    );

    return [
      if (showCash) ...[
        _NarrowAmountField(
          fieldKey: const Key('input_sg05_cash_amount'),
          label: mixed ? 'Tiền mặt' : 'Số tiền mặt',
          amountMinor: vm.cashPaidMinor,
          invalid: vm.isOverPaid,
          hint: mixed
              ? 'Nhập phần khách trả bằng tiền mặt.'
              : (vm.canEditCashAmount
                    ? 'Có thể nhập số tiền khác.'
                    : 'Tự động bằng tổng đơn.'),
          onTap: busy || !vm.canEditCashAmount
              ? null
              : () => onEditAmount(isCash: true),
        ),
        const SizedBox(height: 12),
      ],
      if (showBank) ...[
        _NarrowAmountField(
          fieldKey: const Key('input_sg05_bank_amount'),
          label: mixed ? 'Chuyển khoản' : 'Số tiền chuyển khoản',
          amountMinor: vm.bankPaidMinor,
          invalid: vm.isOverPaid,
          hint: mixed
              ? 'Nhập phần khách trả bằng chuyển khoản.'
              : (vm.canEditBankAmount
                    ? 'Có thể nhập số tiền khác.'
                    : 'Tự động bằng tổng đơn.'),
          onTap: busy || !vm.canEditBankAmount
              ? null
              : () => onEditAmount(isCash: false),
        ),
        const SizedBox(height: 12),
      ],
      if (vm.isOverPaid) ...[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1), // t5.css:2332
              child: VIcon(
                icon: VIcons.error,
                size: 16, // t5.css:2332
                color: colors.danger,
              ),
            ),
            const SizedBox(width: 6), // t5.css:2331
            Expanded(
              child: Text(
                kCheckoutOverTotalMessage,
                style: VTypography.caption.copyWith(
                  height: 18 / 12, // t5.css:2331
                  color: colors.danger,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
      if (!mixed) ...[
        SalesPercentSegment(
          selectedIndex: percentIdx,
          lowDisabled: vm.isWalkIn,
          onSelect: busy ? null : onPercent,
        ),
        const SizedBox(height: 12),
      ],
      if (vm.paymentMode != SalesPaymentMode.cash) ...[
        if (mixed || (vm.bankPaidMinor > 0 && !vm.isOverPaid)) ...[
          SalesTransferQrCard(
            // Trả vượt tổng thì không hiện mã, tránh khách quét sai số tiền.
            amountMinor: vm.isOverPaid ? 0 : vm.bankPaidMinor,
            content: checkoutTransferContent(
              isWalkIn: vm.isWalkIn,
              phone: vm.customerPhone,
            ),
          ),
          const SizedBox(height: 12),
        ],
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mã giao dịch',
              style: VTypography.bodySmall.copyWith(
                height: 18 / 13, // t5.css:1769
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 6), // t5.css:1768
            VTextField(
              key: const Key('input_sg05_transaction_code'),
              controller: transactionCodeController,
              hintText: 'Nhập mã giao dịch',
              onChanged: busy ? null : onCodeChanged,
            ),
            const SizedBox(height: 6),
            Text(
              'Không bắt buộc.',
              style: VTypography.caption.copyWith(
                height: 16 / 12, // t5.css:1770
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    ];
  }
}

class _NarrowCustomerRow extends StatelessWidget {
  const _NarrowCustomerRow({required this.vm});

  final SalesCheckoutVm vm;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final phone = (vm.customerPhone ?? '').trim();
    final subtitle = vm.isWalkIn
        ? 'Không bắt buộc thông tin'
        : (phone.isEmpty ? 'Chưa có số điện thoại' : phone);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2), // t5.css:1757
      child: Row(
        children: [
          Container(
            width: 40, // t5.css:1758
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: vm.isWalkIn ? colors.surface : colors.successBg,
              shape: BoxShape.circle,
              border: vm.isWalkIn
                  ? Border.all(color: colors.primary) // t5.css:1759
                  : null,
            ),
            child: vm.isWalkIn
                ? VIcon(icon: VIcons.person, size: 20, color: colors.textBrand)
                : Text(
                    draftInitials(vm.customerName ?? ''),
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 14, // t5.css:1758
                      fontWeight: FontWeight.w700,
                      color: colors.textBrand,
                    ),
                  ),
          ),
          const SizedBox(width: 12), // t5.css:1757
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vm.isWalkIn ? 'Khách lẻ' : (vm.customerName ?? 'Khách lẻ'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 15, // t5.css:1761
                    height: 20 / 15,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: VTypography.caption.copyWith(
                    height: 16 / 12, // t5.css:1762
                    color: colors.textSecondary,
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

class _NarrowMethodTiles extends StatelessWidget {
  const _NarrowMethodTiles({
    required this.selected,
    required this.onSelected,
  });

  final SalesPaymentMode selected;
  final ValueChanged<SalesPaymentMode> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MethodTile(
            key: const Key('card_sg05_method_cash'),
            icon: VIcons.coins,
            label: 'Tiền mặt',
            selected: selected == SalesPaymentMode.cash,
            onTap: () => onSelected(SalesPaymentMode.cash),
          ),
        ),
        const SizedBox(width: 8), // t5.css:1763
        Expanded(
          child: _MethodTile(
            key: const Key('card_sg05_method_bankTransfer'),
            icon: VIcons.qrCode,
            label: 'Chuyển khoản',
            selected: selected == SalesPaymentMode.bankTransfer,
            onTap: () => onSelected(SalesPaymentMode.bankTransfer),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MethodTile(
            key: const Key('card_sg05_method_mixed'),
            icon: VIcons.accountBalanceWallet,
            label: 'Kết hợp',
            selected: selected == SalesPaymentMode.mixed,
            onTap: () => onSelected(SalesPaymentMode.mixed),
          ),
        ),
      ],
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final VIcons icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final fg = selected ? colors.textBrand : colors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 72, // t5.css:1764
          decoration: BoxDecoration(
            color: selected ? colors.successBg : colors.surface, // t5.css:1766
            borderRadius: BorderRadius.circular(VRadius.card),
            border: Border.all(
              color: selected ? colors.primary : colors.borderDefault, // t5.css:1766
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              VIcon(icon: icon, size: 22, color: fg), // t5.css:1764
              const SizedBox(height: 6), // t5.css:1764
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.caption.copyWith(
                  height: 16 / 12, // t5.css:1765
                  fontWeight: FontWeight.w600,
                  color: selected ? colors.textBrand : colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NarrowAmountField extends StatelessWidget {
  const _NarrowAmountField({
    required this.fieldKey,
    required this.label,
    required this.amountMinor,
    required this.invalid,
    required this.hint,
    this.onTap,
  });

  final Key fieldKey;
  final String label;
  final int amountMinor;
  final bool invalid;
  final String hint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: VTypography.bodySmall.copyWith(
            height: 18 / 13, // t5.css:1769
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 6), // t5.css:1768
        GestureDetector(
          key: fieldKey,
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            height: 48, // t5.css:1771
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: onTap == null ? VColors.neutral50 : colors.surface,
              borderRadius: BorderRadius.circular(VRadius.input),
              border: Border.all(
                color: invalid ? colors.danger : colors.borderInput,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    formatCheckoutDigitsDot(amountMinor),
                    style: VTypography.headingH3.copyWith(
                      fontSize: 18, // t5.css:1772
                      fontWeight: FontWeight.w600,
                      color: invalid ? colors.danger : colors.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                Text(
                  'đ',
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w600, // t5.css:1773
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          hint,
          style: VTypography.caption.copyWith(
            height: 16 / 12, // t5.css:1770
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _NarrowReceiptCard extends StatelessWidget {
  const _NarrowReceiptCard({
    required this.vm,
    required this.now,
    required this.enabled,
    required this.onDueDate,
  });

  final SalesCheckoutVm vm;
  final DateTime now;
  final bool enabled;
  final ValueChanged<DateTime> onDueDate;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasReceivable = vm.remainingReceivableMinor > 0;
    final today = DateTime(now.year, now.month, now.day);
    final lastDate = DateTime(now.year + 5, now.month, now.day);

    return Container(
      padding: const EdgeInsets.all(14), // t5.css:1780
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ReceiptRow(
            label: 'Khách phải trả',
            value: MoneyFormatter.formatMinor(vm.displayedTotalAmountMinor),
            isTotal: true,
          ),
          const SizedBox(height: 6), // t5.css:1780
          _ReceiptRow(
            label: 'Khách trả',
            value: MoneyFormatter.formatMinor(vm.paidAmountMinor),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8), // t5.css:1785
            child: _DashedLine(color: colors.borderStrong),
          ),
          _ReceiptRow(
            label: 'Công nợ phát sinh',
            value: MoneyFormatter.formatMinor(vm.remainingReceivableMinor),
            valueKey: const Key('txt_sg05_receivable_amount'),
            isWarning: hasReceivable,
          ),
          if (hasReceivable) ...[
            const SizedBox(height: 8), // t5.css:1787
            Container(
              padding: const EdgeInsets.only(top: 12), // t5.css:1787
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.borderDefault)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VDatePicker(
                    key: const Key('input_sg05_receivable_due_date'),
                    label: 'Ngày hẹn thanh toán',
                    required: true,
                    hintText: 'Chọn ngày hẹn',
                    value: vm.dueDate,
                    firstDate: today,
                    lastDate: lastDate,
                    enabled: enabled,
                    onChanged: onDueDate,
                  ),
                  const SizedBox(height: 4), // t5.css:1787
                  Text(
                    'Bắt buộc khi phát sinh công nợ.',
                    style: VTypography.caption.copyWith(
                      height: 16 / 12, // t5.css:1786
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            const SizedBox(height: 6),
            Text(
              'Không phát sinh công nợ.',
              style: VTypography.caption.copyWith(
                height: 16 / 12, // t5.css:1786
                color: colors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.value,
    this.valueKey,
    this.isTotal = false,
    this.isWarning = false,
  });

  final String label;
  final String value;
  final Key? valueKey;
  final bool isTotal;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final valueColor = isWarning ? colors.warning : colors.textPrimary;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: VTypography.bodyDefault.copyWith(
              height: 20 / 14, // t5.css:1781
              color: colors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 12), // t5.css:1781
        VText(
          value,
          key: valueKey,
          variant: isTotal ? VTextVariant.headingH4 : VTextVariant.bodyDefault,
          style: TextStyle(
            fontSize: isTotal ? 17 : 14, // t5.css:1783
            fontWeight: (isTotal || isWarning) ? FontWeight.w700 : FontWeight.w600,
            color: valueColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 4.0;
        const dashGap = 4.0;
        final count = (constraints.maxWidth / (dashWidth + dashGap)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => SizedBox(
              width: dashWidth,
              height: 1,
              child: DecoratedBox(decoration: BoxDecoration(color: color)),
            ),
          ),
        );
      },
    );
  }
}
