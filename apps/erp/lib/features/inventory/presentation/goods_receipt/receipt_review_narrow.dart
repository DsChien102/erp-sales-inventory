import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_cost_rules.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_state.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_view.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_line_rules.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_line_sheet.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/dot_money_input_formatter.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_mobile_blocks.dart';
import 'package:flutter/material.dart';

/// Bước 3 rà soát trên iPhone < 1024 (Q14 — `mReceiptReview`, `receipt-mobile.js:107-122`).
class ReceiptReviewNarrow extends StatelessWidget {
  const ReceiptReviewNarrow({
    super.key,
    required this.state,
    required this.breakdown,
    required this.freightController,
    required this.discountController,
    required this.onFreightChanged,
    required this.onDiscountChanged,
    required this.onBack,
    required this.onSubmit,
  });

  final ReceiptDraftState state;
  final ReceiptCostBreakdown breakdown;
  final TextEditingController freightController;
  final TextEditingController discountController;
  final ValueChanged<String> onFreightChanged;
  final ValueChanged<String> onDiscountChanged;
  final VoidCallback onBack;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final draft = state.draft;
    final attentions = reviewAttention(draft.lines);
    final tooLarge = breakdown.discountTooLarge;
    final isSubmitting = state.submit == ReceiptSubmitStatus.submitting;
    final canSubmit = !tooLarge && draft.lines.isNotEmpty && !isSubmitting;

    return ReceiptFlowScaffold(
      title: 'Nhận hàng',
      subtitle: draftSubtitle(draft),
      leading: IconButton(
        tooltip: 'Quay lại',
        onPressed: isSubmitting ? null : onBack,
        icon: VIcon(
          icon: VIcons.arrowBack,
          size: 20,
          color: colors.textPrimary,
        ),
      ),
      step: 2,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), // t7.css:1777
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final att in attentions) ...[
              VBanner(
                tone: VComponentTone.info,
                title: att.title,
                description: att.message,
              ),
              const SizedBox(height: 12),
            ],
            if (state.submitNetworkError) ...[
              VBanner(
                tone: VComponentTone.danger,
                title: 'Chưa ghi nhận được do mất kết nối.',
                footer: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: VButton(
                    label: 'Thử lại',
                    size: VButtonSize.small,
                    onPressed: onSubmit,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ] else if (state.submitError != null) ...[
              VBanner(
                tone: VComponentTone.danger,
                title: inventoryErrorMessage(
                  AppException(state.submitError!),
                  fallback: state.submitError!,
                ),
              ),
              const SizedBox(height: 12),
            ],
            // Dải 3 số
            Row(
              children: [
                Expanded(
                  child: ReceiptStripTile(
                    label: 'Giá mua',
                    amount: breakdown.purchaseTotal,
                  ),
                ),
                const SizedBox(width: 8), // t7.css:1841
                Expanded(
                  child: ReceiptStripTile(
                    label: 'Chi phí (+)',
                    amount: draft.freightVnd,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ReceiptStripTile(
                    label: 'Chiết khấu (−)',
                    amount: draft.discountVnd,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ReceiptFlowField(
                    fieldKey: const Key('receipt_freight_cost'),
                    label: 'Chi phí thu mua',
                    isNumber: true,
                    suffix: 'đ',
                    controller: freightController,
                    hintText: '0',
                    keyboardType: TextInputType.number,
                    inputFormatters: const [DotMoneyInputFormatter()],
                    onChanged: onFreightChanged,
                  ),
                ),
                const SizedBox(width: 10), // t7.css:1819
                Expanded(
                  child: ReceiptFlowField(
                    fieldKey: const Key('receipt_trade_discount'),
                    label: 'Chiết khấu thương mại',
                    isNumber: true,
                    suffix: 'đ',
                    errorText:
                        tooLarge ? 'Lớn hơn tổng giá mua và chi phí' : null,
                    controller: discountController,
                    hintText: '0',
                    keyboardType: TextInputType.number,
                    inputFormatters: const [DotMoneyInputFormatter()],
                    onChanged: onDiscountChanged,
                  ),
                ),
              ],
            ),
            const ReceiptSectionHeader(
              title: 'Giá gốc từng mặt hàng',
              trailing: 'đã phân bổ',
            ),
            ReceiptGroupedCard(
              children: [
                for (var i = 0; i < draft.lines.length; i++)
                  _NarrowReviewLineRow(
                    line: draft.lines[i],
                    costLine:
                        i < breakdown.lines.length ? breakdown.lines[i] : null,
                    tooLarge: tooLarge,
                    onTap: () => ReceiptLineSheet.show(context, draft.lines[i]),
                  ),
              ],
            ),
          ],
        ),
      ),
      bottom: ReceiptBottomBar(
        children: [
          if (tooLarge)
            const ReceiptWhy(
              'Chiết khấu không được lớn hơn tổng giá mua và chi phí',
            ),
          ReceiptTotalRow(
            label: 'Tổng giá gốc',
            value: tooLarge
                ? '—'
                : '${MoneyFormatter.formatMinorPlain(breakdown.landedTotal)} đ',
          ),
          VButton(
            label: isSubmitting ? 'Đang ghi nhận' : 'Ghi nhận và tăng tồn',
            variant: VButtonVariant.primary,
            fullWidth: true,
            isLoading: isSubmitting,
            onPressed: canSubmit ? onSubmit : null,
          ),
        ],
      ),
    );
  }
}

class _NarrowReviewLineRow extends StatelessWidget {
  const _NarrowReviewLineRow({
    required this.line,
    required this.costLine,
    required this.tooLarge,
    required this.onTap,
  });

  final dynamic line;
  final ReceiptCostLine? costLine;
  final bool tooLarge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final offer = draftOfferText(line);
    final unitCostStr = tooLarge || costLine == null
        ? '—'
        : '${MoneyFormatter.formatMinorPlain(costLine!.landedUnitCost.round())} đ/${line.product.baseUom}';
    final metaParts = <String>[
      '${formatQuantity(line.totalQuantity.toDouble())} ${line.unit.name}',
      unitCostStr,
      ?offer,
    ];
    final landedStr = tooLarge || costLine == null
        ? '—'
        : '${MoneyFormatter.formatMinorPlain(costLine!.landed)} đ';

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.product.name,
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 15,
                        height: 20 / 15,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      metaParts.join(' · '),
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 18 / 13,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                landedStr,
                style: VTypography.bodyDefault.copyWith(
                  fontFamily: VTypography.monoFontFamily,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  fontSize: 15,
                  height: 20 / 15,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              VIcon(
                icon: VIcons.chevronRight,
                size: 18,
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
