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
import '../web/sales_money_field.dart';
import '../web/sales_web_panel.dart';
import 'package:erp/core/widgets/web_list/web_list.dart';
import 'sales_checkout_narrow.dart' show kCheckoutOverTotalMessage;
import 'sales_checkout_status.dart';
import 'sales_percent_segment.dart';

/// SG-06 Thanh toán — bố cục web (≥ 1024), theo `checkout-web.js` + `t5.css:1126-1170`.
class SalesCheckoutWide extends StatelessWidget {
  const SalesCheckoutWide({
    super.key,
    required this.state,
    required this.args,
    required this.now,
    required this.transactionCodeController,
    required this.onMode,
    required this.onCashChanged,
    required this.onBankChanged,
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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WebListPageHead(
            dense: true,
            title: 'Thanh toán',
            backKey: const Key('btn_sg05_back'),
            onBack: backDisabled ? null : onBack,
          ),
          Expanded(
            child: isStatusPage
                ? SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(32, 48, 32, 32), // t5.css:1167
                    child: Center(
                      child: SizedBox(
                        width: 520, // t5.css:1168
                        child: SalesWebPanel(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 32, // t5.css:1196
                          ),
                          child: SalesCheckoutStatusBody(
                            branch: branch,
                            state: state,
                            fill: false,
                            onCheckAgain: onCheckAgain,
                            onBackToCompose: onBackToCompose,
                          ),
                        ),
                      ),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.fromLTRB(32, 0, 32, 24), // t5.css:656
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: IgnorePointer(
                            ignoring: isSubmitting,
                            child: Opacity(
                              opacity: isSubmitting ? 0.55 : 1.0, // t5.css:2335
                              child: SalesWebPanel(
                                child: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      if (isPrecheckError)
                                        _WebSection(
                                          child: KeyedSubtree(
                                            key: const Key('wgt_sg05_precheck_error'),
                                            child: VBanner(
                                              status: VBannerStatus.error,
                                              title: 'Không kiểm tra được thanh toán',
                                              description:
                                                  state.errorMessage ?? 'Vui lòng thử lại.',
                                              footer: VButton(
                                                key: const Key('btn_sg05_retry_precheck'),
                                                label: 'Thử lại',
                                                variant: VButtonVariant.secondary,
                                                size: VButtonSize.small,
                                                onPressed: onRetryPrecheck,
                                              ),
                                            ),
                                          ),
                                        ),
                                      _WebSection(child: _WebCustomerRow(vm: vm)),
                                      _WebSection(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Phương thức',
                                              style: VTypography.bodyDefault.copyWith(
                                                height: 20 / 14, // t5.css:1129
                                                fontWeight: FontWeight.w600,
                                                color: colors.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 10), // t5.css:1129
                                            _WebMethodSegmented(
                                              selected: vm.paymentMode,
                                              onSelected: busy ? (_) {} : onMode,
                                            ),
                                          ],
                                        ),
                                      ),
                                      _WebSection(
                                        child: _WebPayInputs(
                                          vm: vm,
                                          busy: busy,
                                          transactionCodeController: transactionCodeController,
                                          onCashChanged: onCashChanged,
                                          onBankChanged: onBankChanged,
                                          onPercent: onPercent,
                                          onCodeChanged: onCodeChanged,
                                        ),
                                      ),
                                      _WebSection(
                                        isLast: true,
                                        child: _WebReceivableSection(
                                          vm: vm,
                                          now: now,
                                          enabled: !busy,
                                          onDueDate: onDueDate,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16), // t5.css:656
                        SizedBox(
                          width: 380, // t5.css:656
                          child: _WebOrderPanel(
                            args: args,
                            vm: vm,
                            isSubmitting: isSubmitting,
                            busy: busy,
                            canFinalize: canFinalize,
                            onContinue: onContinue,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _WebSection extends StatelessWidget {
  const _WebSection({required this.child, this.isLast = false});

  final Widget child;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18), // t5.css:1127
      decoration: isLast
          ? null
          : BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.borderDefault)),
            ),
      child: child,
    );
  }
}

class _WebCustomerRow extends StatelessWidget {
  const _WebCustomerRow({required this.vm});

  final SalesCheckoutVm vm;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final phone = (vm.customerPhone ?? '').trim();
    final subtitle = vm.isWalkIn
        ? 'Không bắt buộc thông tin'
        : (phone.isEmpty ? 'Chưa có số điện thoại' : phone);

    return Row(
      children: [
        if (vm.isWalkIn)
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: colors.primary),
            ),
            child: VIcon(icon: VIcons.person, size: 18, color: colors.textBrand),
          )
        else
          WebListAvatar(initials: draftInitials(vm.customerName ?? '')),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                vm.isWalkIn ? 'Khách lẻ' : (vm.customerName ?? 'Khách lẻ'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.bodyDefault.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: VTypography.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WebMethodSegmented extends StatelessWidget {
  const _WebMethodSegmented({
    required this.selected,
    required this.onSelected,
  });

  final SalesPaymentMode selected;
  final ValueChanged<SalesPaymentMode> onSelected;

  static const _methods = [
    (mode: SalesPaymentMode.cash, icon: VIcons.coins, label: 'Tiền mặt'),
    (mode: SalesPaymentMode.bankTransfer, icon: VIcons.send, label: 'Chuyển khoản'),
    (mode: SalesPaymentMode.mixed, icon: VIcons.layers, label: 'Kết hợp'),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.all(3), // t5.css:1130
      decoration: BoxDecoration(
        color: VColors.neutral150, // t5.css:1130
        borderRadius: BorderRadius.circular(VRadius.input),
        border: Border.all(color: colors.borderStrong),
      ),
      child: Row(
        children: [
          for (var i = 0; i < _methods.length; i++) ...[
            if (i > 0) const SizedBox(width: 2), // t5.css:1130
            Expanded(
              child: _WebMethodButton(
                key: Key('card_sg05_method_${_methods[i].mode.name}'),
                icon: _methods[i].icon,
                label: _methods[i].label,
                selected: selected == _methods[i].mode,
                onTap: () => onSelected(_methods[i].mode),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _WebMethodButton extends StatelessWidget {
  const _WebMethodButton({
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
          height: 38, // t5.css:1131
          decoration: selected
              ? BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(6), // t5.css:1131
                  border: Border.all(color: colors.borderDefault),
                  boxShadow: [
                    BoxShadow(
                      color: VColors.neutral900.withValues(alpha: 0.08), // t5.css:1133
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                )
              : null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              VIcon(icon: icon, size: 18, color: fg), // t5.css:1132
              const SizedBox(width: 8), // t5.css:1131
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WebPayInputs extends StatelessWidget {
  const _WebPayInputs({
    required this.vm,
    required this.busy,
    required this.transactionCodeController,
    required this.onCashChanged,
    required this.onBankChanged,
    required this.onPercent,
    required this.onCodeChanged,
  });

  final SalesCheckoutVm vm;
  final bool busy;
  final TextEditingController transactionCodeController;
  final ValueChanged<int> onCashChanged;
  final ValueChanged<int> onBankChanged;
  final ValueChanged<int> onPercent;
  final ValueChanged<String> onCodeChanged;

  @override
  Widget build(BuildContext context) {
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
    // Trả vượt tổng thì không hiện mã, tránh khách quét sai số tiền.
    final showQr = showBank && vm.bankPaidMinor > 0 && !vm.isOverPaid;

    final fields = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showCash) ...[
          _WebFieldBlock(
            label: mixed ? 'Tiền mặt' : 'Số tiền mặt',
            hint: mixed
                ? 'Nhập phần khách trả bằng tiền mặt.'
                : (vm.canEditCashAmount
                      ? 'Có thể nhập số tiền khác.'
                      : 'Tự động bằng tổng đơn.'),
            child: SalesWebMoneyField(
              key: const Key('input_sg05_cash_amount'),
              amountMinor: vm.cashPaidMinor,
              readOnly: busy || !vm.canEditCashAmount,
              invalid: vm.isOverPaid,
              onChanged: onCashChanged,
            ),
          ),
          const SizedBox(height: 14), // t5.css:1159
        ],
        if (showBank) ...[
          _WebFieldBlock(
            label: mixed ? 'Chuyển khoản' : 'Số tiền chuyển khoản',
            hint: mixed
                ? 'Nhập phần khách trả bằng chuyển khoản.'
                : (vm.canEditBankAmount
                      ? 'Có thể nhập số tiền khác.'
                      : 'Tự động bằng tổng đơn.'),
            child: SalesWebMoneyField(
              key: const Key('input_sg05_bank_amount'),
              amountMinor: vm.bankPaidMinor,
              readOnly: busy || !vm.canEditBankAmount,
              invalid: vm.isOverPaid,
              onChanged: onBankChanged,
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (!mixed) ...[
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320), // t5.css:1134
            child: SalesPercentSegment(
              selectedIndex: percentIdx,
              lowDisabled: vm.isWalkIn,
              onSelect: busy ? null : onPercent,
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (vm.paymentMode != SalesPaymentMode.cash) ...[
          _WebFieldBlock(
            label: 'Mã giao dịch',
            hint: 'Không bắt buộc.',
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320), // t5.css:1138
              child: VTextField(
                key: const Key('input_sg05_transaction_code'),
                controller: transactionCodeController,
                hintText: 'Nhập mã giao dịch',
                onChanged: busy ? null : onCodeChanged,
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (vm.isOverPaid)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: VIcon(icon: VIcons.error, size: 16, color: colors.danger),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  kCheckoutOverTotalMessage,
                  style: VTypography.caption.copyWith(
                    height: 18 / 12,
                    color: colors.danger,
                  ),
                ),
              ),
            ],
          ),
      ],
    );

    return SalesTransferQrLayout(
      fields: fields,
      qr: showQr
          ? SalesTransferQrPanel(
              amountMinor: vm.bankPaidMinor,
              content: checkoutTransferContent(
                isWalkIn: vm.isWalkIn,
                phone: vm.customerPhone,
              ),
            )
          : null,
    );
  }
}

class _WebFieldBlock extends StatelessWidget {
  const _WebFieldBlock({
    required this.label,
    required this.hint,
    required this.child,
  });

  final String label;
  final String hint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: VTypography.bodyDefault.copyWith(
            height: 20 / 14, // t5.css:1136
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 6), // t5.css:1136
        child,
        const SizedBox(height: 6), // t5.css:1137
        Text(
          hint,
          style: VTypography.bodySmall.copyWith(
            height: 20 / 13, // t5.css:1137
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _WebReceivableSection extends StatelessWidget {
  const _WebReceivableSection({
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), // t5.css:1147
          decoration: BoxDecoration(
            color: colors.successBg, // t5.css:1147
            borderRadius: BorderRadius.circular(VRadius.input),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  'Công nợ phát sinh',
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w600, // t5.css:1148
                    color: colors.textBrand,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              VText(
                MoneyFormatter.formatMinor(vm.remainingReceivableMinor),
                key: const Key('txt_sg05_receivable_amount'),
                variant: VTextVariant.headingH4Mono,
                style: TextStyle(
                  fontWeight: FontWeight.w700, // t5.css:1149
                  color: colors.textBrand,
                ),
              ),
            ],
          ),
        ),
        if (hasReceivable) ...[
          const SizedBox(height: 14), // t5.css:1165
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320), // t5.css:1165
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
                const SizedBox(height: 4), // t5.css:1166
                Text(
                  'Bắt buộc khi phát sinh công nợ.',
                  style: VTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          const SizedBox(height: 6), // t5.css:1150
          Text(
            'Không phát sinh công nợ.',
            style: VTypography.bodySmall.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

class _WebOrderPanel extends StatelessWidget {
  const _WebOrderPanel({
    required this.args,
    required this.vm,
    required this.isSubmitting,
    required this.busy,
    required this.canFinalize,
    required this.onContinue,
  });

  final SalesCheckoutDraftArgs args;
  final SalesCheckoutVm vm;
  final bool isSubmitting;
  final bool busy;
  final bool canFinalize;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final totals = args.totals;
    final showTotals =
        totals != null && totals.netAmountMinor == vm.displayedTotalAmountMinor;
    final lines = args.commercialSnapshot.lines;

    return SalesWebPanel(
      padding: const EdgeInsets.all(20), // t5.css:656
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Đơn hàng',
            style: VTypography.headingH4.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          if (showTotals) ...[
            for (var i = 0; i < lines.length; i++) ...[
              if (i > 0) const SizedBox(height: 10), // t5.css:1151
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lines[i].product.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.bodyDefault.copyWith(
                            height: 20 / 14, // t5.css:1154
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          '${_qtyLabel(lines[i].quantity.quantityMicros)} × ${MoneyFormatter.formatMinor(lines[i].unitPrice.amountMinor)}',
                          style: VTypography.bodySmallMono.copyWith(
                            height: 20 / 13, // t5.css:1155
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12), // t5.css:1152
                  Text(
                    MoneyFormatter.formatMinor(lines[i].lineTotal.amountMinor),
                    style: VTypography.bodyDefaultMono.copyWith(
                      fontWeight: FontWeight.w600, // t5.css:1156
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12), // t5.css:1157
              child: Divider(height: 1, thickness: 1, color: colors.borderDefault),
            ),
            SalesWebKvRow(
              label: 'Tổng tiền hàng (${totals.itemCount} sản phẩm)',
              value: MoneyFormatter.formatMinor(totals.merchandiseAmountMinor),
            ),
            SalesWebKvRow(
              label: 'Giảm giá',
              value: '-${MoneyFormatter.formatMinor(totals.discountMinor)}',
              valueColor: colors.danger,
            ),
            const SizedBox(height: 10),
          ],
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), // t5.css:656
            decoration: BoxDecoration(
              color: colors.successBg,
              borderRadius: BorderRadius.circular(VRadius.input),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Khách phải trả',
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textBrand,
                    ),
                  ),
                ),
                Text(
                  MoneyFormatter.formatMinor(vm.displayedTotalAmountMinor),
                  style: VTypography.headingH3Mono.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.textBrand,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 52, // t5.css:1158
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
        ],
      ),
    );
  }

  String _qtyLabel(int quantityMicros) {
    final whole = quantityMicros ~/ 1000000;
    if (quantityMicros % 1000000 == 0) return '$whole';
    return (quantityMicros / 1000000).toString();
  }
}
