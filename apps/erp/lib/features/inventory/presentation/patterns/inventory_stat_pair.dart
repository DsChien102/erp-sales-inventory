import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Hộp 2 ô số chia đôi trong dialog web (Q9a — `.t7cp-n`, `t7.css:1403-1404`).
class InventoryStatPair extends StatelessWidget {
  const InventoryStatPair({
    super.key,
    required this.leftLabel,
    required this.leftValue,
    required this.rightLabel,
    required this.rightValue,
    this.leftColor,
    this.rightColor,
  });

  final String leftLabel;
  final String leftValue;
  final String rightLabel;
  final String rightValue;
  final Color? leftColor;
  final Color? rightColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      margin: const EdgeInsets.only(top: 6), // t7.css:1403
      decoration: BoxDecoration(
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(10), // t7.css:1403
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _StatCell(
                label: leftLabel,
                value: leftValue,
                valueColor: leftColor,
              ),
            ),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: colors.borderDefault,
            ),
            Expanded(
              child: _StatCell(
                label: rightLabel,
                value: rightValue,
                valueColor: rightColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // t7.css:1404
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:1404
              height: 1.55,
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 2), // t7.css:1404
          Text(
            value,
            style: VTypography.monoNumeric.copyWith(
              fontSize: 20, // t7.css:1404
              height: 30 / 20,
              fontWeight: FontWeight.w600,
              color: valueColor ?? colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
