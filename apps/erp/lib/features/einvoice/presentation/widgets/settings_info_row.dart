import 'package:flutter/material.dart';
import 'package:c45_design_system/design_system.dart';

class SettingsInfoRow extends StatelessWidget {
  const SettingsInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.maxLines,
    this.overflow,
    this.trailing,
    this.labelSize = 13,
    this.padding = const EdgeInsets.symmetric(vertical: VSpacing.space2),
    this.minHeight,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final int? maxLines;
  final TextOverflow? overflow;
  final Widget? trailing;
  final double labelSize;
  final EdgeInsetsGeometry padding;
  final double? minHeight;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    final row = Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: VTypography.bodySmall.copyWith(
              fontSize: labelSize,
              height: 20 / labelSize,
              fontWeight: FontWeight.w500, // t8.css:289 / 347
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(width: 16), // t8.css:288
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    maxLines: maxLines,
                    overflow: overflow,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 14,
                      height: 22 / 14,
                      fontWeight: FontWeight.w600, // t8.css:291
                      color: valueColor ?? colors.textPrimary,
                    ),
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8), // t8.css:488
                  trailing!,
                ],
              ],
            ),
          ),
        ],
      ),
    );

    if (minHeight != null) {
      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight!),
        child: row,
      );
    }
    return row;
  }
}
