import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_count_view.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_result_state.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_result_view.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_rules.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_mobile_blocks.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_slip.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:flutter/material.dart';

/// SCR-047 Kết quả kiểm kê — bản iPhone (< 1024) (Q16 — `mobileStocktakeResult`, `stocktake.js:300-326`, `t7.css:2031-2064`).
class StocktakeResultNarrow extends StatelessWidget {
  const StocktakeResultNarrow({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onBackToList,
    required this.onViewStock,
  });

  final StocktakeResultState state;
  final VoidCallback onRetry;
  final VoidCallback onBackToList;
  final VoidCallback onViewStock;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final session = state.session;

    final closeButton = IconButton(
      tooltip: 'Đóng',
      onPressed: onBackToList,
      icon: VIcon(
        icon: VIcons.close,
        size: 20,
        color: colors.textPrimary,
      ),
    );

    if (state.status == StocktakeResultLoadStatus.loading) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(title: 'Kết quả kiểm kê', leading: closeButton),
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: InventoryLoading(
            blocks: [
              InventorySkeletonBlock.text,
              InventorySkeletonBlock.card,
              InventorySkeletonBlock.row,
            ],
          ),
        ),
      );
    }

    if (state.status == StocktakeResultLoadStatus.error || session == null) {
      final desc = state.errorIsNetwork
          ? 'Kiểm tra kết nối rồi thử lại.'
          : (state.errorMessage ?? 'Kiểm tra kết nối rồi thử lại.');
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(title: 'Kết quả kiểm kê', leading: closeButton),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: InventoryEmpty(
              title: 'Không tải được kết quả kiểm kê',
              description: desc,
              actionLabel: 'Thử lại',
              onAction: onRetry,
            ),
          ),
        ),
      );
    }

    final outcome = stocktakeOutcome(session);
    final isCancelled = outcome == StocktakeOutcome.cancelled;
    final head = stocktakeMobileHead(outcome);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: VAppBar(title: 'Kết quả kiểm kê', leading: closeButton),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16), // t7.css:2041
              child: InventorySlip(
                icon: isCancelled ? VIcons.warning : VIcons.check,
                warn: isCancelled,
                title: head.title,
                desc: head.desc,
                amount: outcome == StocktakeOutcome.adjusted
                    ? InventorySlipAmount(
                        label: 'Giá trị điều chỉnh',
                        value: stocktakeMobileMoney(session.adjustmentValueVnd),
                        caption: stocktakeMobileAdjSummary(session),
                      )
                    : null,
                middle: outcome == StocktakeOutcome.adjusted
                    ? _buildChanges(colors, stocktakeStockChanges(session))
                    : null,
                meta: stocktakeMobileMeta(session),
              ),
            ),
          ),
          ReceiptBottomBar(
            children: [
              if (isCancelled)
                VButton(
                  label: 'Về kiểm kê',
                  fullWidth: true,
                  onPressed: onBackToList,
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: VButton(
                        label: 'Về kiểm kê',
                        variant: VButtonVariant.secondary,
                        fullWidth: true,
                        onPressed: onBackToList,
                      ),
                    ),
                    const SizedBox(width: 8), // t7.css:2032
                    Expanded(
                      child: VButton(
                        label: 'Xem tồn kho',
                        fullWidth: true,
                        onPressed: onViewStock,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChanges(
    VColorScheme colors,
    List<({dynamic line, num before, num after})> changes,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4), // t7.css:2055
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4), // t7.css:2056
            child: Text(
              'Tồn kho đã đổi',
              style: VTypography.caption.copyWith(
                fontSize: 12,
                height: 16 / 12, // t7.css:2056
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
              ),
            ),
          ),
          for (var i = 0; i < changes.length; i++) ...[
            if (i > 0)
              Divider(height: 1, thickness: 1, color: colors.borderDefault),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10), // t7.css:2058
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          changes[i].line.productName as String,
                          style: VTypography.bodyDefault.copyWith(
                            fontSize: 15,
                            height: 20 / 15, // t7.css:2034
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2), // t7.css:2033
                        Text(
                          stocktakeLotText(changes[i].line),
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13,
                            height: 18 / 13, // t7.css:2035
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10), // t7.css:2058
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Semantics(
                        label:
                            '${formatQuantity(changes[i].before.toDouble())} thành ${formatStockQuantity(changes[i].after, changes[i].line.uom)}',
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              formatQuantity(changes[i].before.toDouble()),
                              style: VTypography.bodyDefault.copyWith(
                                fontSize: 15,
                                height: 20 / 15, // t7.css:2037
                                fontWeight: FontWeight.w400,
                                fontFamily: VTypography.monoFontFamily,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                                color: colors.textSecondary,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: colors.textMuted, // t7.css:2038
                              ),
                            ),
                            const SizedBox(width: 4), // t7.css:2037
                            VIcon(
                              icon: VIcons.arrowRight,
                              size: 14, // t7.css:2039
                              color: colors.textMuted,
                            ),
                            const SizedBox(width: 4),
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: formatQuantity(
                                      changes[i].after.toDouble(),
                                    ),
                                    style: VTypography.bodyDefault.copyWith(
                                      fontSize: 15,
                                      height: 20 / 15,
                                      fontWeight: FontWeight.w700, // t7.css:2040
                                      fontFamily: VTypography.monoFontFamily,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ' ${changes[i].line.uom}',
                                    style: VTypography.bodyDefault.copyWith(
                                      fontSize: 15,
                                      height: 20 / 15,
                                      fontWeight: FontWeight.w400,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4), // t7.css:2036
                      VBadge(
                        label: varianceLabel(
                          changes[i].after - changes[i].before,
                          changes[i].line.uom,
                        ),
                        tone: VComponentTone.warning,
                        isSmall: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
