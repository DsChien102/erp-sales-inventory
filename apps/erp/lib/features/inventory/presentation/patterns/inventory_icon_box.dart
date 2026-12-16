import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

enum InventoryIconTone { brand, warn, danger, neutral }

/// Ô biểu tượng 36×36 bo 8 cho thẻ / hộp web (Q7d — `.t7hw-ic`, `t7.css:546-547, 572`).
class InventoryIconBox extends StatelessWidget {
  const InventoryIconBox({
    super.key,
    required this.icon,
    this.tone = InventoryIconTone.brand,
    this.size = 36, // t7.css:546
    this.iconSize = 20, // t7.css:546
  });

  final VIcons icon;
  final InventoryIconTone tone;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final (bg, fg) = switch (tone) {
      InventoryIconTone.brand => (colors.surfaceBrand, colors.primary),
      InventoryIconTone.warn => (colors.warningBg, colors.warning),
      InventoryIconTone.danger => (colors.dangerBg, colors.danger),
      InventoryIconTone.neutral => (VColors.neutral150, colors.textSecondary),
    };
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8), // t7.css:546
      ),
      child: VIcon(
        icon: icon,
        size: iconSize,
        color: fg,
      ),
    );
  }
}
