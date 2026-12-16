import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_cubit.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_state.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_view.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_line_rules.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_mobile_blocks.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_product_sheet.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dashed_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Bước 2 lập phiếu trên iPhone < 1024 (Q14 — `mReceiptLines`, `receipt-mobile.js:56-77`).
class ReceiptLinesNarrow extends StatelessWidget {
  const ReceiptLinesNarrow({
    super.key,
    required this.state,
    required this.onBack,
    required this.onEditLine,
    required this.onContinue,
  });

  final ReceiptDraftState state;
  final VoidCallback onBack;
  final ValueChanged<String> onEditLine;
  final Future<void> Function() onContinue;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final cubit = context.read<ReceiptDraftCubit>();
    final lines = state.draft.lines;
    final knownLots = state.options?.lots ?? const [];
    final todo = linesTodoCount(lines, knownLots);
    final reason = linesFooterReason(lines, knownLots);
    final totalPurchase = lines.fold<int>(
      0,
      (sum, l) => sum + (l.unitPriceVnd > 0 && l.totalQuantity > 0 ? draftPurchase(l) : 0),
    );

    return ReceiptFlowScaffold(
      title: 'Nhận hàng',
      subtitle: draftSubtitle(state.draft),
      leading: IconButton(
        tooltip: 'Quay lại',
        onPressed: onBack,
        icon: VIcon(
          icon: VIcons.arrowBack,
          size: 20,
          color: colors.textPrimary,
        ),
      ),
      step: 1,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), // t7.css:1777
        children: [
          ReceiptSearchBox(
            hintText: 'Thêm sản phẩm: tên, mã, mã vạch',
            readOnly: true,
            onTap: () {
              showReceiptProductSheet(
                context,
                products: state.options?.products ?? const [],
                onSelected: (picked) {
                  final (productId, unitId) = picked;
                  final key = cubit.addProduct(productId, unitId);
                  onEditLine(key);
                },
              );
            },
          ),
          if (lines.isEmpty) ...[
            const SizedBox(height: 16), // t7.css:1806
            CustomPaint(
              painter: InventoryDashedBorderPainter(color: colors.borderStrong),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 32,
                ), // t7.css:1806
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VIcon(
                      icon: VIcons.inventory,
                      size: 28, // t7.css:1807
                      color: colors.textSecondary,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Chưa có mặt hàng nào',
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 15,
                        height: 20 / 15, // t7.css:1808
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tìm sản phẩm ở trên để thêm.',
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 18 / 13,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            ReceiptSectionHeader(
              title: '${lines.length} mặt hàng',
              trailing: todo > 0 ? '$todo cần bổ sung' : 'Đủ thông tin',
            ),
            ReceiptGroupedCard(
              children: [
                for (final l in lines)
                  _NarrowDraftLineRow(
                    line: l,
                    invalidReason: lineInvalidReason(l, knownLots: knownLots),
                    onTap: () => onEditLine(l.key),
                  ),
              ],
            ),
          ],
        ],
      ),
      bottom: ReceiptBottomBar(
        children: [
          ReceiptWhy(reason),
          ReceiptTotalRow(
            label: 'Giá mua',
            value: '${MoneyFormatter.formatMinorPlain(totalPurchase)} đ',
          ),
          VButton(
            label: 'Tiếp tục',
            variant: VButtonVariant.primary,
            fullWidth: true,
            onPressed: reason == null ? onContinue : null,
          ),
        ],
      ),
    );
  }
}

class _NarrowDraftLineRow extends StatelessWidget {
  const _NarrowDraftLineRow({
    required this.line,
    required this.invalidReason,
    required this.onTap,
  });

  final dynamic line;
  final String? invalidReason;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasAmount = line.unitPriceVnd > 0 && line.totalQuantity > 0;
    final amountText = hasAmount
        ? '${MoneyFormatter.formatMinorPlain(draftPurchase(line))} đ'
        : '—';

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52), // t7.css:1791
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10), // t7.css:1791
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
                        height: 20 / 15, // t7.css:1797
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2), // t7.css:1796
                    Text(
                      draftLotsMeta(line),
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 18 / 13, // t7.css:1798
                        color: colors.textSecondary,
                      ),
                    ),
                    if (invalidReason != null) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          VIcon(
                            icon: VIcons.warning,
                            size: 14, // t7.css:1799
                            color: colors.warning,
                          ),
                          const SizedBox(width: 4), // t7.css:1799
                          Flexible(
                            child: Text(
                              invalidReason!,
                              style: VTypography.caption.copyWith(
                                fontSize: 12,
                                height: 16 / 12, // t7.css:1799
                                fontWeight: FontWeight.w600,
                                color: colors.warning,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                amountText,
                style: VTypography.bodyDefault.copyWith(
                  fontFamily: VTypography.monoFontFamily,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  fontSize: 15,
                  height: 20 / 15, // t7.css:1795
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
