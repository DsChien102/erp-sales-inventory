import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../logic/price_rule_history_filter.dart';

/// Nút chuyển lọc nhanh 3 ô (T4-F6 Q12).
class PriceRuleHistoryQuickSegment extends StatelessWidget {
  const PriceRuleHistoryQuickSegment({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.wide,
    this.counts,
  });

  final PriceRuleHistoryQuick selected;
  final ValueChanged<PriceRuleHistoryQuick> onChanged;
  final bool wide;
  final Map<PriceRuleHistoryQuick, int>? counts;

  String _label(PriceRuleHistoryQuick q) => switch (q) {
    PriceRuleHistoryQuick.all => 'Tất cả',
    PriceRuleHistoryQuick.priceEdit => wide ? 'Sửa giá' : 'Đổi giá',
    PriceRuleHistoryQuick.toggle => 'Bật / tắt',
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    if (wide) {
      return Container(
        height: 40, // t4.css:761
        padding: const EdgeInsets.all(3), // t4.css:761
        decoration: BoxDecoration(
          color: VColors.neutral50, // t4.css:761
          borderRadius: BorderRadius.circular(VRadius.input),
          border: Border.all(color: colors.borderStrong), // t4.css:761
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < PriceRuleHistoryQuick.values.length; i++) ...[
              if (i > 0) const SizedBox(width: 2), // t4.css:761
              _buildWideOption(context, PriceRuleHistoryQuick.values[i]),
            ],
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(top: 12), // t4.css:1086
      padding: const EdgeInsets.all(3), // t4.css:1086
      decoration: BoxDecoration(
        color: VColors.neutral150, // t4.css:1086
        borderRadius: BorderRadius.circular(10), // t4.css:1086
      ),
      child: Row(
        children: [
          for (var i = 0; i < PriceRuleHistoryQuick.values.length; i++) ...[
            if (i > 0) const SizedBox(width: 2), // t4.css:1086
            Expanded(
              child: _buildNarrowOption(
                context,
                PriceRuleHistoryQuick.values[i],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWideOption(BuildContext context, PriceRuleHistoryQuick q) {
    final colors = context.vColors;
    final isSelected = q == selected;
    final label = _label(q);

    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: isSelected,
      label: label,
      child: InkWell(
        key: Key('price_rule_history_quick_${q.name}'),
        onTap: () => onChanged(q),
        borderRadius: BorderRadius.circular(6), // t4.css:762
        child: Container(
          height: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12), // t4.css:762
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? colors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(6), // t4.css:762
            border: isSelected
                ? Border.all(color: colors.borderDefault) // t4.css:763
                : null,
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      offset: const Offset(0, 1), // t4.css:763
                      blurRadius: 2,
                      color: VColors.neutral900.withValues(alpha: 0.08),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: VTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w600, // t4.css:762
              color: isSelected ? colors.textPrimary : colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNarrowOption(BuildContext context, PriceRuleHistoryQuick q) {
    final colors = context.vColors;
    final isSelected = q == selected;
    final label = _label(q);
    final count = counts?[q] ?? 0;

    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: isSelected,
      label: '$label $count',
      child: InkWell(
        key: Key('price_rule_history_quick_${q.name}'),
        onTap: () => onChanged(q),
        borderRadius: BorderRadius.circular(8), // t4.css:1087
        child: Container(
          constraints: const BoxConstraints(minHeight: 36), // t4.css:1087
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? colors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(8), // t4.css:1087
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      offset: const Offset(0, 1), // t4.css:1088
                      blurRadius: 2,
                      color: VColors.neutral900.withValues(alpha: 0.08),
                    ),
                  ]
                : null,
          ),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: label,
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600, // t4.css:1087
                    color: isSelected ? colors.textPrimary : colors.textSecondary,
                  ),
                ),
                TextSpan(
                  text: ' $count',
                  style: VTypography.caption.copyWith(
                    fontSize: 11, // t4.css:1089
                    height: 14 / 11,
                    color: colors.textMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
