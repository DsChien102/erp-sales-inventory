import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:flutter/material.dart';

import '../price_rule_history_shared.dart';

/// Chấm tròn 28px biểu thị loại hoạt động (T4-F5, T4-F6 Q14).
class PriceRuleActivityDot extends StatelessWidget {
  const PriceRuleActivityDot(this.activityType, {super.key});

  final CustomerPriceRuleActivityType activityType;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final tone = PriceRuleHistoryShared.activityTone(activityType);
    final (dotBg, dotFg) = switch (tone) {
      VComponentTone.primary || VComponentTone.success => (colors.surfaceBrand, colors.textBrand),
      VComponentTone.danger => (colors.dangerBg, colors.danger),
      VComponentTone.info => (VColors.blue50, colors.info),
      _ => (VColors.neutral150, colors.textSecondary),
    };

    return Container(
      width: 28, // t4.css:1049
      height: 28, // t4.css:1049
      decoration: BoxDecoration(
        color: dotBg,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: VIcon(
          icon: PriceRuleHistoryShared.activityIcon(activityType),
          size: 14, // t4.css:1049
          color: dotFg,
        ),
      ),
    );
  }
}
