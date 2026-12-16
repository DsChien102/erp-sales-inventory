import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Khung bảng nổi bộ lọc web dùng chung cho PR-02 và PR-10 (`.t4wf*`, T4-F6 Q21).
class PricingFilterPanelFrame extends StatelessWidget {
  const PricingFilterPanelFrame({
    super.key,
    this.panelKey,
    required this.width,
    required this.labelWidth,
    required this.rows,
    required this.activeCount,
    required this.onReset,
    required this.onApply,
    this.resetButtonKey,
    this.applyButtonKey,
    this.semanticLabel = 'Bộ lọc',
  });

  final Key? panelKey;
  final double width;
  final double labelWidth;
  final List<(String, Widget)> rows;
  final int activeCount;
  final VoidCallback onReset;
  final VoidCallback onApply;
  final Key? resetButtonKey;
  final Key? applyButtonKey;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Focus(
      autofocus: true,
      child: Container(
        key: panelKey,
        width: width,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(VRadius.card),
          border: Border.all(color: colors.borderDefault),
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 4),
              blurRadius: 12,
              color: VColors.neutral900.withValues(alpha: 0.08), // t4.css:520
            ),
            BoxShadow(
              offset: const Offset(0, 16),
              blurRadius: 40,
              color: VColors.neutral900.withValues(alpha: 0.12), // t4.css:520
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Semantics(
            container: true,
            label: semanticLabel,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20, // t4.css:523
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < rows.length; i++)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 10, // t4.css:524
                          ),
                          decoration: i < rows.length - 1
                              ? BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: colors.borderDefault,
                                    ),
                                  ),
                                )
                              : null,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: labelWidth, // t4.css:524, 788
                                child: Text(
                                  rows[i].$1,
                                  style: VTypography.bodyDefault.copyWith(
                                    height: 20 / 14,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12), // t4.css:524
                              Expanded(
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: rows[i].$2,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20, // t4.css:531
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: colors.borderDefault),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Đang chọn $activeCount bộ lọc',
                          style: VTypography.bodySmall.copyWith(
                            height: 20 / 12,
                            fontWeight: FontWeight.w500,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8), // t4.css:531
                      SizedBox(
                        height: 40, // t4.css:533
                        child: VButton(
                          key: resetButtonKey,
                          label: 'Đặt lại',
                          variant: VButtonVariant.tertiary,
                          onPressed: onReset,
                        ),
                      ),
                      const SizedBox(width: 8), // t4.css:531
                      SizedBox(
                        height: 40, // t4.css:533
                        child: VButton(
                          key: applyButtonKey,
                          label: 'Áp dụng',
                          onPressed: onApply,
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
    );
  }
}
