import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_settlement_state.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_view.dart';
import 'package:erp/features/sales/logic/sales_transfer_account_cubit.dart';
import 'package:flutter/material.dart';

import '../sales_return_entitled_settlement.dart';
import '../transfer_qr/sales_transfer_qr.dart';
import '../web/sales_money_field.dart';
import '../web/sales_web_panel.dart';
import 'package:erp/core/widgets/web_list/web_list.dart';

/// SG-13 web ≥ 1024 — hai cột (T5-F7 Q1, Q13–Q17, Q19, Q25, ← `webSettlePage`).
class SalesReturnSettleWide extends StatelessWidget {
  const SalesReturnSettleWide({
    super.key,
    required this.state,
    required this.onBack,
    required this.onBackToReturn,
    required this.onReload,
    required this.onSettledNowChanged,
    required this.onPaymentMethodChanged,
    required this.onDueDateChanged,
    required this.onToggleOffsetTarget,
    required this.onConfirm,
    this.today,
  });

  final SalesReturnExchangeSettlementState state;
  final VoidCallback onBack;
  final VoidCallback onBackToReturn;
  final VoidCallback onReload;
  final ValueChanged<int?> onSettledNowChanged;
  final ValueChanged<SalesPaymentMethod> onPaymentMethodChanged;
  final ValueChanged<DateTime?> onDueDateChanged;
  final ValueChanged<String> onToggleOffsetTarget;
  final VoidCallback onConfirm;
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isConfirming = state.status == SalesReturnExchangeSettlementStatus.confirming;
    final subtitle = state.customerDisplayName.isNotEmpty
        ? '${state.orderNumber} · ${state.customerDisplayName}'
        : state.orderNumber;

    return ColoredBox(
      key: const Key('wgt_sg12_return_settlement_page'),
      color: colors.background,
      child: Material(
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WebListPageHead(
              dense: true,
              title: 'Quyết toán đổi/trả',
              subtitle: subtitle.isNotEmpty ? subtitle : null,
              onBack: isConfirming ? null : onBack,
              backKey: const Key('btn_sg12_back'),
            ),
            Expanded(child: _buildBody(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final state = this.state;
    switch (state.status) {
      case SalesReturnExchangeSettlementStatus.initial:
      case SalesReturnExchangeSettlementStatus.loading:
        return const Center(
          key: Key('wgt_sg12_loading'),
          child: SizedBox(
            width: 36,
            height: 36,
            child: CircularProgressIndicator(),
          ),
        );
      case SalesReturnExchangeSettlementStatus.blocked:
        final desc = state.blockers.map((b) => b.message).join(' ');
        return _WebSettleStateCard(
          key: const Key('wgt_sg12_blocked'),
          title: 'Không thể quyết toán',
          message: desc.isNotEmpty ? desc : 'Không thể quyết toán.',
        );
      case SalesReturnExchangeSettlementStatus.failure:
      case SalesReturnExchangeSettlementStatus.stale:
      case SalesReturnExchangeSettlementStatus.retryableFailure:
        if (state.effectiveSettlement == null) {
          return _WebSettleStateCard(
            key: const Key('wgt_sg12_failure'),
            title: 'Không tải được quyết toán',
            message: state.screenError ?? 'Không quyết toán được phiếu đổi/trả. Vui lòng thử lại.',
            buttonKey: Key(
              state.priceChanged ? 'btn_sg12_back_to_return' : 'btn_sg12_retry',
            ),
            buttonLabel: state.priceChanged ? 'Quay lại đổi/trả' : 'Thử lại',
            onPressed: state.priceChanged ? onBackToReturn : onReload,
          );
        }
        return _buildGrid(context);
      case SalesReturnExchangeSettlementStatus.ready:
      case SalesReturnExchangeSettlementStatus.confirming:
      case SalesReturnExchangeSettlementStatus.processing:
      case SalesReturnExchangeSettlementStatus.success:
        if (state.effectiveSettlement == null) {
          return _WebSettleStateCard(
            key: const Key('wgt_sg12_failure'),
            title: 'Không tải được quyết toán',
            message: 'Thiếu kế hoạch quyết toán.',
            buttonKey: const Key('btn_sg12_retry'),
            buttonLabel: 'Thử lại',
            onPressed: onReload,
          );
        }
        return _buildGrid(context);
    }
  }

  Widget _buildGrid(BuildContext context) {
    final colors = context.vColors;
    final settlement = state.effectiveSettlement!;
    final isConfirming = state.status == SalesReturnExchangeSettlementStatus.confirming;
    final preview = state.offsetPreview;
    final returnMinor = state.valuation?.returnValue.amountMinor ?? 0;
    final exchangeMinor = state.valuation?.exchangeValue.amountMinor ?? 0;
    final diffMinor = exchangeMinor - returnMinor;

    final (totalLabel, totalAmount, totalBg, totalFg) = preview != null
        ? (
            'Khách được hưởng',
            preview.reduceOwnDebtMinor + preview.distributableMinor,
            colors.successBg,
            colors.success,
          )
        : settlement.customerCollectMinor > 0
        ? (
            'Phải thu thêm',
            settlement.customerCollectMinor,
            colors.warningBg,
            colors.warning,
          )
        : (
            'Không chênh lệch',
            0,
            VColors.neutral50,
            colors.textPrimary,
          );

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            // returns-web.js: thẻ trái cao hết khung (.t5c-main), tự cuộn bên trong.
            child: SizedBox(
              height: double.infinity,
              child: SalesWebPanel(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.screenError != null && !state.receivableChanged) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          child: VBanner(
                            key: const Key('wgt_sg12_screen_error'),
                            status: VBannerStatus.warning,
                            title: state.screenError!,
                            trailing: VButton(
                              key: Key(
                                state.priceChanged ? 'btn_sg12_back_to_return' : 'btn_sg12_retry',
                              ),
                              label: state.priceChanged ? 'Quay lại đổi/trả' : 'Tải lại',
                              variant: VButtonVariant.secondary,
                              size: VButtonSize.small,
                              onPressed: isConfirming
                                  ? null
                                  : (state.priceChanged ? onBackToReturn : onReload),
                            ),
                          ),
                        ),
                        Divider(height: 1, color: colors.borderDefault),
                      ],
                      if (preview != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 8, 4, 16), // t5.css:1508
                          child: SalesReturnEntitledSettlement(
                            orderCode: state.orderNumber,
                            customerDisplayName: state.customerDisplayName,
                            entitledMinor: preview.reduceOwnDebtMinor + preview.distributableMinor,
                            returnValueMinor: returnMinor,
                            exchangeValueMinor: exchangeMinor,
                            preview: preview,
                            candidates:
                                state.valuation?.settlementPlan.offsetCandidates ?? const [],
                            selectedIds: state.selectedOffsetOrderIds,
                            onToggle: isConfirming ? null : onToggleOffsetTarget,
                            method: state.paymentMethod,
                            onMethodChanged: isConfirming ? null : onPaymentMethodChanged,
                            today: today,
                            showContextLine: false,
                          ),
                        )
                      else if (settlement.customerCollectMinor > 0)
                        _buildCollectLeft(
                          context,
                          colors,
                          collectMinor: settlement.customerCollectMinor,
                          isConfirming: isConfirming,
                        )
                      else
                        _buildZeroLeft(colors),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 380,
            child: SalesWebPanel(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Tóm tắt đổi/trả',
                    style: VTypography.headingH3.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Column(
                    key: const Key('wgt_sg12_plan_breakdown'),
                    children: [
                      SalesWebKvRow(
                        label: 'Giá trị hàng trả',
                        value: MoneyFormatter.formatMinor(returnMinor),
                      ),
                      SalesWebKvRow(
                        label: 'Giá trị hàng đổi',
                        value: MoneyFormatter.formatMinor(exchangeMinor),
                      ),
                      SalesWebKvRow(
                        label: 'Chênh lệch',
                        value: signedMoneyWeb(diffMinor),
                        valueColor: diffMinor > 0
                            ? colors.warning
                            : diffMinor < 0
                            ? colors.success
                            : colors.textPrimary,
                        // returns-web.js: nhãn cùng tông với số khi có chênh lệch.
                        labelColor: diffMinor > 0
                            ? colors.warning
                            : diffMinor < 0
                            ? colors.success
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12), // t5.css:1502
                    decoration: BoxDecoration(
                      color: totalBg,
                      borderRadius: BorderRadius.circular(VRadius.input),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Text(
                            totalLabel,
                            style: VTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.w600,
                              color: totalFg,
                            ),
                          ),
                        ),
                        Text(
                          MoneyFormatter.formatMinor(totalAmount),
                          style: VTypography.headingH3Mono.copyWith(
                            fontSize: 24,
                            height: 32 / 24,
                            fontWeight: FontWeight.w700,
                            color: totalFg,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 52, // t5.css:1471
                    child: VButton(
                      key: const Key('btn_sg12_confirm_settlement'),
                      label: isConfirming ? 'Đang xử lý...' : 'Xác nhận đổi/trả',
                      fullWidth: true,
                      onPressed: state.canConfirm && !isConfirming ? onConfirm : null,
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

  Widget _buildCollectLeft(
    BuildContext context,
    VColorScheme colors, {
    required int collectMinor,
    required bool isConfirming,
  }) {
    final settled = state.settledNowMinor ?? collectMinor;
    final outstanding = state.outstandingCollectMinor;
    final showQr = state.paymentMethod == SalesPaymentMethod.manualBankTransfer &&
        settled > 0 &&
        settled <= collectMinor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Container(
            key: const Key('wgt_sg12_primary_amount'),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), // t5.css:1494
            decoration: BoxDecoration(
              color: colors.warningBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    'Phải thu thêm',
                    style: VTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.warning,
                    ),
                  ),
                ),
                Text(
                  MoneyFormatter.formatMinor(collectMinor),
                  style: VTypography.headingH3Mono.copyWith(
                    fontSize: 24,
                    height: 32 / 24,
                    fontWeight: FontWeight.w700,
                    color: colors.warning,
                  ),
                ),
              ],
            ),
          ),
        ),
        Divider(height: 1, color: colors.borderDefault),
        Padding(
          padding: const EdgeInsets.all(20),
          child: SalesTransferQrLayout(
            qr: showQr
                ? SalesTransferQrPanel(
                    amountMinor: settled,
                    content: returnTransferContent(state.orderNumber),
                  )
                : null,
            fields: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Khách thanh toán ngay',
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                SalesWebMoneyField(
                  key: const Key('txt_sg12_settlement_amount'),
                  amountMinor: settled,
                  readOnly: state.isWalkIn || isConfirming,
                  onChanged: (value) => onSettledNowChanged(value),
                ),
                if (state.isWalkIn) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Thu đủ, không phát sinh công nợ.',
                    style: VTypography.caption.copyWith(color: colors.textSecondary),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  'Phương thức thu',
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320 /* bằng ô tiền, returns-web.js */),
                  child: _WebMethodSegmented(
                    key: const Key('seg_sg12_settlement_method'),
                    selected: state.paymentMethod,
                    onChanged: isConfirming ? null : onPaymentMethodChanged,
                  ),
                ),
                const SizedBox(height: 16),
                // returns-web.js: nhãn | số trải hai đầu trong cột 320, số màu chữ chính.
                SizedBox(
                  width: 320,
                  child: Row(
                    children: [
                      Text(
                        'Công nợ phát sinh',
                        style: VTypography.bodyDefault.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        MoneyFormatter.formatMinor(outstanding),
                        style: VTypography.bodyDefaultMono.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (outstanding > 0) ...[
                  const SizedBox(height: 14), // t5.css:1165
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: VDatePicker(
                      key: const Key('fld_sg12_due_date'),
                      label: 'Ngày hẹn thanh toán',
                      required: true,
                      hintText: 'Chọn ngày hẹn',
                      value: state.paymentDueDate,
                      firstDate: DateTime(
                        (today ?? DateTime.now()).year,
                        (today ?? DateTime.now()).month,
                        (today ?? DateTime.now()).day,
                      ),
                      lastDate: DateTime((today ?? DateTime.now()).year + 2),
                      onChanged: isConfirming ? null : onDueDateChanged,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildZeroLeft(VColorScheme colors) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            key: const Key('wgt_sg12_primary_amount'),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: VColors.neutral50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    'Không phát sinh chênh lệch',
                    style: VTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  MoneyFormatter.formatMinor(0),
                  style: VTypography.headingH3Mono.copyWith(
                    fontSize: 24,
                    height: 32 / 24,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Không cần thu thêm, hoàn tiền hoặc ghi nhận công nợ.',
            style: VTypography.bodyDefault.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _WebMethodSegmented extends StatelessWidget {
  const _WebMethodSegmented({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final SalesPaymentMethod selected;
  final ValueChanged<SalesPaymentMethod>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final items = [
      (mode: SalesPaymentMethod.cash, icon: VIcons.coins, label: 'Tiền mặt'),
      (mode: SalesPaymentMethod.manualBankTransfer, icon: VIcons.send, label: 'Chuyển khoản'),
    ];
    return Container(
      padding: const EdgeInsets.all(3), // t5.css:1130
      decoration: BoxDecoration(
        color: VColors.neutral150,
        borderRadius: BorderRadius.circular(VRadius.input),
        border: Border.all(color: colors.borderStrong),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Expanded(
              child: _WebMethodTab(
                icon: items[i].icon,
                label: items[i].label,
                selected: selected == items[i].mode,
                onTap: onChanged == null ? null : () => onChanged!(items[i].mode),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _WebMethodTab extends StatelessWidget {
  const _WebMethodTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final VIcons icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final fg = selected ? colors.textBrand : colors.textSecondary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 36,
        decoration: BoxDecoration(
          color: selected ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: VColors.neutral900.withValues(alpha: 0.08),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            VIcon(icon: icon, size: 16, color: fg),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WebSettleStateCard extends StatelessWidget {
  const _WebSettleStateCard({
    super.key,
    required this.title,
    required this.message,
    this.buttonKey,
    this.buttonLabel,
    this.onPressed,
  });

  final String title;
  final String message;
  final Key? buttonKey;
  final String? buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48), // t5.css:1167
        child: SizedBox(
          width: 520,
          child: SalesWebPanel(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  style: VTypography.bodyDefault.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                if (buttonLabel != null && onPressed != null) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 40,
                    child: VButton(
                      key: buttonKey,
                      label: buttonLabel!,
                      variant: VButtonVariant.secondary,
                      onPressed: onPressed,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
