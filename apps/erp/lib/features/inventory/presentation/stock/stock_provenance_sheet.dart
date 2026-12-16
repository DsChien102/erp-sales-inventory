import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/stock/stock_detail_view.dart';
import 'package:flutter/material.dart';

String _formatDateDdMmYyyy(DateTime date) {
  final dd = date.day.toString().padLeft(2, '0');
  final mo = date.month.toString().padLeft(2, '0');
  final yyyy = date.year.toString();
  return '$dd/$mo/$yyyy';
}

/// Sheet Nguồn và thời điểm cập nhật iPhone (Q16; `stock.js:317-328`).
class StockProvenanceSheet extends StatelessWidget {
  final StockDetail detail;
  final VoidCallback? onOpenReceipt;
  final VoidCallback? onOpenStockCard;

  const StockProvenanceSheet({
    super.key,
    required this.detail,
    this.onOpenReceipt,
    this.onOpenStockCard,
  });

  static Future<void> show({
    required BuildContext context,
    required StockDetail detail,
    VoidCallback? onOpenReceipt,
    VoidCallback? onOpenStockCard,
  }) {
    return showVAdaptiveSheet<void>(
      context: context,
      title: 'Nguồn và thời điểm cập nhật',
      child: StockProvenanceSheet(
        detail: detail,
        onOpenReceipt: onOpenReceipt,
        onOpenStockCard: onOpenStockCard,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final mv = detail.latestMovement;
    final canOpenReceipt = onOpenReceipt != null &&
        mv != null &&
        mv.kind == 'RECEIPT' &&
        mv.intentType == 'GOODS_RECEIPT';

    final mvLabel = mv != null ? '${mv.label} gần nhất' : 'Biến động gần nhất';
    final mvValue = mv == null
        ? 'Chưa có biến động'
        : '${_formatDateDdMmYyyy(mv.businessDate)} · ${mv.delta > 0 ? '+' : ''}${formatStockQuantity(mv.delta, detail.uom)}';

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${detail.name} · ${detail.warehouseName}',
            style: VTypography.bodySmall.copyWith(
              fontSize: 13,
              height: 20 / 13,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.borderDefault),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Material(
                color: colors.surface,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'Dữ liệu đến',
                              style: VTypography.bodyDefault.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              formatStockAsOfDot(detail.asOf),
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontFamily: VTypography.monoFontFamily,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Divider(height: 1, thickness: 1, color: colors.borderDefault),
                    ),
                    if (canOpenReceipt)
                      Semantics(
                        button: true,
                        label: 'Mở phiếu nhận gần nhất',
                        child: InkWell(
                          key: const Key('provenance_open_receipt'),
                          onTap: () {
                            final cb = onOpenReceipt!;
                            Navigator.of(context).pop();
                            cb();
                          },
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    mvLabel,
                                    style: VTypography.bodyDefault.copyWith(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  mvValue,
                                  style: TextStyle(
                                    fontFamily: VTypography.monoFontFamily,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const VIcon(
                                  icon: VIcons.chevronRight,
                                  size: 18,
                                  color: VColors.neutral400, // tokens.css:79 icon-muted
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                mvLabel,
                                style: VTypography.bodyDefault.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              mvValue,
                              style: (mv != null
                                      ? const TextStyle(fontFamily: VTypography.monoFontFamily)
                                      : VTypography.bodyDefault)
                                  .copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                                fontFeatures: mv != null
                                    ? const [FontFeature.tabularFigures()]
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (onOpenStockCard != null) ...[
            const SizedBox(height: 12),
            VButton(
              label: 'Xem thẻ kho và lịch sử',
              variant: VButtonVariant.secondary,
              leading: VIcons.history,
              fullWidth: true,
              onPressed: () {
                final cb = onOpenStockCard!;
                Navigator.of(context).pop();
                cb();
              },
            ),
          ],
        ],
      ),
    );
  }
}
