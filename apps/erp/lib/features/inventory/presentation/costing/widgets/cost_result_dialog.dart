import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/logic/costing/cost_result_view.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_icon_box.dart';
import 'package:flutter/material.dart';

/// Hộp thoại 560 Kết quả công bố giá vốn web (Q10a — `cost-result-web.js`, `t7.css:1427-1431`).
class CostResultDialog extends StatelessWidget {
  const CostResultDialog({
    super.key,
    required this.loading,
    required this.error,
    required this.run,
    required this.onClose,
    required this.onRetry,
    required this.onGrossProfit,
    required this.onStockReport,
  });

  final bool loading;
  final bool error;
  final CostRunView? run;
  final VoidCallback onClose;
  final VoidCallback onRetry;
  final VoidCallback onGrossProfit;
  final VoidCallback onStockReport;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    if (loading) {
      return InventoryDialogFrame(
        width: 560,
        bare: true,
        footerStart: true,
        leading: const InventoryIconBox(icon: VIcons.coins),
        title: 'Kết quả công bố giá vốn',
        onClose: onClose,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 76,
              decoration: BoxDecoration(
                color: VColors.neutral150,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 10),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: 0.7,
              child: Container(
                height: 18,
                decoration: BoxDecoration(
                  color: VColors.neutral150,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 10),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: 0.55,
              child: Container(
                height: 18,
                decoration: BoxDecoration(
                  color: VColors.neutral150,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ],
        ),
        footer: [
          const Spacer(),
          VButton(
            label: 'Đóng',
            variant: VButtonVariant.primary,
            onPressed: onClose,
          ),
        ],
      );
    }

    if (error || run == null) {
      return InventoryDialogFrame(
        width: 560,
        bare: true,
        footerStart: true,
        leading: const InventoryIconBox(
          icon: VIcons.error,
          tone: InventoryIconTone.danger,
        ),
        title: 'Không tải được kết quả công bố giá vốn',
        subtitle: 'Kiểm tra kết nối rồi thử lại.',
        onClose: onClose,
        body: null,
        footer: [
          const Spacer(),
          VButton(
            label: 'Đóng',
            variant: VButtonVariant.secondary,
            onPressed: onClose,
          ),
          VButton(
            label: 'Thử lại',
            variant: VButtonVariant.primary,
            onPressed: onRetry,
          ),
        ],
      );
    }

    final current = run!;
    final isPublished = current.status == CostRunStatus.published;
    final meta = resultMeta(current);

    return InventoryDialogFrame(
      width: 560,
      bare: true,
      footerStart: true,
      leading: InventoryIconBox(
        icon: isPublished ? VIcons.check : VIcons.warning,
        tone: isPublished ? InventoryIconTone.brand : InventoryIconTone.warn,
      ),
      title: isPublished
          ? 'Đã công bố giá vốn ${periodLabel(current.periodMonth)}'
          : 'Chưa công bố giá vốn',
      subtitle: isPublished
          ? 'Phần chênh lệch đã được ghi; giá vốn chính thức mới đã có hiệu lực.'
          : 'Không có điều chỉnh hoặc phiên bản giá vốn mới.',
      onClose: onClose,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isPublished) ...[
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10), // t7.css:1403
                border: Border.all(color: colors.borderDefault),
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Điều chỉnh giá vốn xuất',
                              style: VTypography.caption.copyWith(
                                fontSize: 12,
                                height: 1.55,
                                fontWeight: FontWeight.w600,
                                color: colors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              signedMoney(current.totals.cogsAdjust),
                              style: VTypography.monoNumeric.copyWith(
                                fontSize: 20,
                                height: 30 / 20,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(width: 1, color: colors.borderDefault),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Điều chỉnh giá trị tồn',
                              style: VTypography.caption.copyWith(
                                fontSize: 12,
                                height: 1.55,
                                fontWeight: FontWeight.w600,
                                color: colors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              signedMoney(current.totals.valueAdjust),
                              style: VTypography.monoNumeric.copyWith(
                                fontSize: 20,
                                height: 30 / 20,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          for (final (label, value, mono) in meta)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 9), // t7.css:1429
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: colors.borderDefault),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 1.55,
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  Text(
                    value,
                    textAlign: TextAlign.right,
                    style: (mono
                            ? VTypography.monoNumeric
                            : VTypography.bodySmall)
                        .copyWith(
                      fontSize: 13,
                      height: 1.55,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      footer: isPublished
          ? [
              VButton(
                label: 'Xem báo cáo lãi gộp',
                variant: VButtonVariant.tertiary,
                onPressed: onGrossProfit,
              ),
              VButton(
                label: 'Xem báo cáo tồn',
                variant: VButtonVariant.tertiary,
                onPressed: onStockReport,
              ),
              const Spacer(),
              VButton(
                label: 'Đóng',
                variant: VButtonVariant.primary,
                onPressed: onClose,
              ),
            ]
          : [
              const Spacer(),
              VButton(
                label: 'Đóng',
                variant: VButtonVariant.primary,
                onPressed: onClose,
              ),
            ],
    );
  }
}
