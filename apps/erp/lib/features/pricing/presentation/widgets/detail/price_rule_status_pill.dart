import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models.dart';
import '../../../logic/price_rule_list_view.dart';

/// Viên pill trạng thái của màn chi tiết iPhone (`.t4md-stat`, `t4.css:1007-1015`, T4-F5 Q13).
class PriceRuleStatusPill extends StatelessWidget {
  const PriceRuleStatusPill({super.key, required this.status});

  final CustomerPriceRuleDerivedStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final look = priceRuleStatusLook(status);
    final (bg, fg, dot) = switch (look.tone) {
      PriceRuleStatusTone.success => (
        colors.surfaceBrand,
        colors.textBrand,
        colors.success,
      ),
      PriceRuleStatusTone.info => (VColors.blue50, colors.info, colors.info),
      PriceRuleStatusTone.warning => (
        VColors.yellow50,
        colors.warning,
        VColors.yellow400,
      ),
      PriceRuleStatusTone.neutral => (
        VColors.neutral150,
        colors.textSecondary,
        VColors.neutral400,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8, // t4.css:1007
        vertical: 2, // t4.css:1007
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(VRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6, // t4.css:1008
            height: 6, // t4.css:1008
            decoration: BoxDecoration(
              color: dot,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5), // t4.css:1007
          Text(
            look.label,
            style: VTypography.caption.copyWith(
              fontWeight: FontWeight.w600,
              height: 18 / 12, // t4.css:1007
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
