import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Khung thẻ web nền trắng, viền `borderDefault`, bo `VRadius.card` (← `.t5c-panel`).
class SalesWebPanel extends StatelessWidget {
  const SalesWebPanel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}

/// Dòng nhãn – giá trị trong thẻ web (← `.t5c-kv`).
class SalesWebKvRow extends StatelessWidget {
  const SalesWebKvRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.labelColor,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final Color? labelColor;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final resolvedLabelColor =
        labelColor ?? (emphasized ? colors.textPrimary : colors.textSecondary);
    final resolvedValueColor = valueColor ?? colors.textPrimary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3), // t5.css:1235
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(
              label,
              style: VTypography.bodyDefault.copyWith(
                fontWeight: emphasized ? FontWeight.w600 : FontWeight.w400,
                color: resolvedLabelColor,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: VTypography.bodyDefaultMono.copyWith(
              fontWeight: emphasized ? FontWeight.w700 : FontWeight.w600,
              color: resolvedValueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
