import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_cost_rules.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_state.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_view.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_line_rules.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_view.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_cost_table.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/dot_money_input_formatter.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_inline_field.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_flow_page.dart';
import 'package:flutter/material.dart';

/// Bước 3 rà soát trên web ≥ 1024 (Q11 — `webReceiptReviewPage`, `receipt-review-web.js:18-49`).
class ReceiptReviewWide extends StatelessWidget {
  const ReceiptReviewWide({
    super.key,
    required this.state,
    required this.breakdown,
    required this.freightController,
    required this.discountController,
    required this.onFreightChanged,
    required this.onDiscountChanged,
    required this.onCrumb,
    required this.onEditLines,
    required this.onBack,
    required this.onSubmit,
  });

  final ReceiptDraftState state;
  final ReceiptCostBreakdown breakdown;
  final TextEditingController freightController;
  final TextEditingController discountController;
  final ValueChanged<String> onFreightChanged;
  final ValueChanged<String> onDiscountChanged;
  final VoidCallback onCrumb;
  final VoidCallback onEditLines;
  final VoidCallback onBack;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final draft = state.draft;
    final options = state.options;
    final doc = draft.docNo.trim();
    final attentions = reviewAttention(draft.lines);
    final lotCount = draftLotCount(draft.lines);
    final capLabel = lotCount > 0
        ? '${draft.lines.length} mặt hàng · $lotCount lô'
        : '${draft.lines.length} mặt hàng · không theo lô';
    final tooLarge = breakdown.discountTooLarge;
    final isSubmitting = state.submit == ReceiptSubmitStatus.submitting;
    final canSubmit = !tooLarge && draft.lines.isNotEmpty && !isSubmitting;

    return InventoryFlowPage(
      crumb: 'Kho · Nhận hàng',
      onCrumb: onCrumb,
      title: 'Lập phiếu nhận',
      headTrailing: const InventoryFlowSteps(
        labels: ['Thông tin phiếu', 'Hàng thực nhận', 'Rà soát'],
        current: 2,
      ),
      width: null,
      body: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1056), // t7.css:1282-1283
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Banners
              if (attentions.isNotEmpty ||
                  state.submitNetworkError ||
                  state.submitError != null) ...[
                for (final att in attentions) ...[
                  VBanner(
                    tone: VComponentTone.info,
                    title: att.title,
                    description: att.message,
                  ),
                  const SizedBox(height: 8), // t7.css:1283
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
                  const SizedBox(height: 8),
                ] else if (state.submitError != null) ...[
                  VBanner(
                    tone: VComponentTone.danger,
                    title: inventoryErrorMessage(
                      AppException(state.submitError!),
                      fallback: state.submitError!,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 8), // total 16 gap before paper
              ],
              // Paper
              Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border.all(color: colors.borderDefault),
                  borderRadius: BorderRadius.circular(12), // t7.css:1232
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 24,
                ), // t7.css:1232
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ReceiptPaperHead(
                      supplierName: draft.supplier?.name ?? '',
                      columns: 2,
                      facts: [
                        ('Số chứng từ', doc.isEmpty ? '—' : doc, true),
                        (
                          'Ngày nhập',
                          receiptDateLabel(options?.today ?? ''),
                          true,
                        ),
                        ('Kho', options?.warehouseName ?? '', false),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 12), // t7.css:1284
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            capLabel,
                            style: VTypography.bodySmall.copyWith(
                              fontSize: 13,
                              height: 18 / 13, // t7.css:1284
                              color: colors.textSecondary,
                            ),
                          ),
                          InkWell(
                            onTap: onEditLines,
                            mouseCursor: SystemMouseCursors.click,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                VIcon(
                                  icon: VIcons.edit,
                                  size: 16,
                                  color: colors.textBrand,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Sửa hàng thực nhận',
                                  style: VTypography.bodySmall.copyWith(
                                    fontSize: 13,
                                    height: 18 / 13, // t7.css:544, 1285
                                    fontWeight: FontWeight.w600,
                                    color: colors.textBrand,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    ReceiptCostTable(
                      rows: rowsFromDraft(draft.lines, breakdown),
                      columnWidths: const ReceiptCostColumnWidths(
                        sl: 84,
                        purchase: 112,
                        freight: 92,
                        discount: 95,
                        landed: 111,
                        unitCost: 103,
                      ),
                    ),
                    const SizedBox(height: 16), // t7.css:1290
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              VIcon(
                                icon: VIcons.info,
                                size: 16, // t7.css:1223
                                color: colors.textSecondary,
                              ),
                              const SizedBox(width: 6), // t7.css:1222
                              Flexible(
                                child: Text(
                                  'Chi phí và chiết khấu chia cho từng dòng theo tỷ lệ giá mua.',
                                  style: VTypography.bodySmall.copyWith(
                                    fontSize: 13,
                                    height: 20 / 13, // t7.css:1222
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24), // t7.css:1290
                        SizedBox(
                          width: 380, // t7.css:1291
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Giá mua (sau ưu đãi)',
                                      style: VTypography.bodySmall.copyWith(
                                        fontSize: 13,
                                        height: 18 / 13,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        '${MoneyFormatter.formatMinorPlain(breakdown.purchaseTotal)} đ',
                                        style: VTypography.bodySmall.copyWith(
                                          fontFamily:
                                              VTypography.monoFontFamily,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8), // t7.css:1291
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Chi phí thu mua',
                                          style: VTypography.bodySmall.copyWith(
                                            fontSize: 13,
                                            color: colors.textSecondary,
                                          ),
                                        ),
                                        Text(
                                          'vận chuyển, bốc xếp',
                                          style: VTypography.caption.copyWith(
                                            fontSize: 12,
                                            color: colors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  SizedBox(
                                    width: 160, // t7.css:1289
                                    child: ReceiptInlineField(
                                      fieldKey:
                                          const Key('receipt_freight_cost'),
                                      controller: freightController,
                                      hintText: '0',
                                      textAlign: TextAlign.right,
                                      suffix: 'đ',
                                      keyboardType: TextInputType.number,
                                      inputFormatters: const [
                                        DotMoneyInputFormatter(),
                                      ],
                                      onChanged: onFreightChanged,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Chiết khấu thương mại',
                                          style: VTypography.bodySmall.copyWith(
                                            fontSize: 13,
                                            color: colors.textSecondary,
                                          ),
                                        ),
                                        Text(
                                          'trên hoá đơn',
                                          style: VTypography.caption.copyWith(
                                            fontSize: 12,
                                            color: colors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  SizedBox(
                                    width: 160, // t7.css:1289
                                    child: ReceiptInlineField(
                                      fieldKey:
                                          const Key('receipt_trade_discount'),
                                      controller: discountController,
                                      hintText: '0',
                                      textAlign: TextAlign.right,
                                      suffix: 'đ',
                                      isBad: tooLarge,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: const [
                                        DotMoneyInputFormatter(),
                                      ],
                                      onChanged: onDiscountChanged,
                                    ),
                                  ),
                                ],
                              ),
                              if (tooLarge) ...[
                                const SizedBox(height: 4), // t7.css:1294
                                Text(
                                  'Chiết khấu không được lớn hơn tổng giá mua và chi phí',
                                  textAlign: TextAlign.right,
                                  style: VTypography.caption.copyWith(
                                    fontSize: 12,
                                    color: colors.danger,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.only(top: 10), // t7.css:1296
                                decoration: BoxDecoration(
                                  border: Border(
                                    top: BorderSide(
                                      width: 2,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        'Tổng giá gốc',
                                        style: VTypography.bodySmall.copyWith(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerRight,
                                        child: Text(
                                          tooLarge
                                              ? '—'
                                              : '${MoneyFormatter.formatMinorPlain(breakdown.landedTotal)} đ',
                                          style: VTypography.headingH2.copyWith(
                                            fontFamily:
                                                VTypography.monoFontFamily,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                            fontSize: 20, // t7.css:1297
                                            fontWeight: FontWeight.w700,
                                            color: colors.textPrimary,
                                          ),
                                        ),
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
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      footer: InventoryFlowFooter(
        reason: tooLarge
            ? ''
            : 'Ghi nhận xong: tăng tồn kho và cập nhật giá vốn theo giá gốc.',
        actions: [
          VButton(
            label: 'Quay lại',
            variant: VButtonVariant.secondary,
            onPressed: isSubmitting ? null : onBack,
          ),
          VButton(
            label: 'Ghi nhận',
            variant: VButtonVariant.primary,
            isLoading: isSubmitting,
            onPressed: canSubmit ? onSubmit : null,
          ),
        ],
      ),
    );
  }
}
