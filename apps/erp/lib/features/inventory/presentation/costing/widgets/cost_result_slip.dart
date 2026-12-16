import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/logic/costing/cost_result_view.dart';
import 'package:erp/features/inventory/logic/costing/cost_run_view.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_mobile_blocks.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_slip.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:flutter/material.dart';

/// Biên lai Kết quả công bố giá vốn iPhone (Q10b — `costing.js:409-423`, `t7.css:2253-2261`).
class CostResultSlip extends StatelessWidget {
  const CostResultSlip({
    super.key,
    required this.loading,
    required this.error,
    required this.run,
    required this.onClose,
    required this.onRetry,
    required this.onToCosting,
    required this.onGrossProfit,
    required this.onStockReport,
  });

  final bool loading;
  final bool error;
  final CostRunView? run;
  final VoidCallback onClose;
  final VoidCallback onRetry;
  final VoidCallback onToCosting;
  final VoidCallback onGrossProfit;
  final VoidCallback onStockReport;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final closeBtn = IconButton(
      icon: const VIcon(icon: VIcons.close),
      tooltip: 'Đóng',
      onPressed: onClose,
    );

    if (loading) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(title: 'Kết quả công bố giá vốn', leading: closeBtn),
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: InventoryLoading(
            blocks: [
              InventorySkeletonBlock.heading,
              InventorySkeletonBlock.card,
              InventorySkeletonBlock.row,
            ],
          ),
        ),
      );
    }

    if (error || run == null) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(title: 'Kết quả công bố giá vốn', leading: closeBtn),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: InventoryEmpty(
              title: 'Không tải được kết quả công bố giá vốn',
              description: 'Kiểm tra kết nối rồi thử lại.',
              actionLabel: 'Thử lại',
              onAction: onRetry,
            ),
          ),
        ),
      );
    }

    final current = run!;
    final isPublished = current.status == CostRunStatus.published;
    final adj = adjustedLines(current.lines);
    final meta = resultMeta(current);

    final amountWidget = isPublished
        ? InventorySlipStatPair(
            leftLabel: 'Điều chỉnh giá vốn xuất',
            leftValue: signedMoney(current.totals.cogsAdjust),
            leftWarn: current.totals.cogsAdjust < 0,
            rightLabel: 'Điều chỉnh giá trị tồn',
            rightValue: signedMoney(current.totals.valueAdjust),
            rightWarn: current.totals.valueAdjust < 0,
          )
        : null;

    final middleWidget = isPublished
        ? Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${adj.length} sản phẩm có điều chỉnh',
                  style: VTypography.caption.copyWith(
                    fontSize: 12,
                    height: 1.55,
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                for (final l in adj)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.name,
                                style: VTypography.bodySmall.copyWith(
                                  fontSize: 13,
                                  height: 1.55,
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                              Text(
                                oldToNew(l),
                                style: VTypography.monoNumeric.copyWith(
                                  fontSize: 12, // t7.css:2258
                                  height: 1.55,
                                  fontWeight: FontWeight.w400,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          signedMoney(l.lineAdjust),
                          style: VTypography.monoNumeric.copyWith(
                            fontSize: 15, // t7.css:2259
                            height: 1.55,
                            fontWeight: FontWeight.w700,
                            color: l.lineAdjust < 0
                                ? colors.warning // t7.css:2253
                                : colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          )
        : null;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: VAppBar(title: 'Kết quả công bố giá vốn', leading: closeBtn),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InventorySlip(
              icon: isPublished ? VIcons.check : VIcons.warning,
              warn: !isPublished,
              title: isPublished
                  ? 'Đã công bố giá vốn ${periodLabel(current.periodMonth)}'
                  : 'Chưa công bố giá vốn',
              desc: isPublished
                  ? 'Phần chênh lệch đã được ghi và giá vốn chính thức mới đã có hiệu lực.'
                  : 'Không có điều chỉnh hoặc phiên bản giá vốn mới.',
              amount: amountWidget,
              middle: middleWidget,
              meta: meta,
            ),
            if (isPublished)
              SizedBox(
                height: 44, // t7.css:2260
                child: TextButton(
                  onPressed: onGrossProfit,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Xem báo cáo lãi gộp',
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          height: 1.55,
                          fontWeight: FontWeight.w600,
                          color: colors.textBrand,
                        ),
                      ),
                      const SizedBox(width: 2),
                      VIcon(
                        icon: VIcons.chevronRight,
                        size: 16, // t7.css:2261
                        color: colors.textBrand,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: ReceiptBottomBar(
        children: [
          if (isPublished)
            Row(
              children: [
                Expanded(
                  child: VButton(
                    label: 'Về giá vốn',
                    variant: VButtonVariant.secondary,
                    fullWidth: true,
                    onPressed: onToCosting,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: VButton(
                    label: 'Xem báo cáo tồn',
                    variant: VButtonVariant.primary,
                    fullWidth: true,
                    onPressed: onStockReport,
                  ),
                ),
              ],
            )
          else
            VButton(
              label: 'Về giá vốn',
              variant: VButtonVariant.primary,
              fullWidth: true,
              onPressed: onToCosting,
            ),
        ],
      ),
    );
  }
}
