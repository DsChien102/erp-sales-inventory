import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Nút icon 32×32 trên dòng bảng người liên hệ web (`.wcn-ib`).
class PartnerRowIconButton extends StatelessWidget {
  const PartnerRowIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.danger = false,
    required this.onPressed,
  });

  final VIcons icon;
  final String tooltip;
  final bool danger;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return SizedBox(
      width: 32,
      height: 32,
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 32, height: 32),
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VRadius.button),
          ),
          hoverColor: danger ? colors.dangerBg : VColors.neutral50,
          foregroundColor: danger ? colors.danger : colors.textSecondary,
        ),
        icon: VIcon(
          icon: icon,
          size: 16,
          color: danger ? colors.danger : colors.textSecondary,
        ),
      ),
    );
  }
}
