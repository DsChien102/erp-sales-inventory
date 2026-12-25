import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Link chữ dùng chung (Q7i — `.t7hw-link` `t7.css:544`, `.t7ln-del` `t7.css:1226`).
class InventoryTextLink extends StatelessWidget {
  const InventoryTextLink({
    super.key,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool danger;

  /// Kiểu chữ của nhãn, để nơi dùng đo trước bề rộng cần chừa.
  static TextStyle labelStyle(Color color) => VTypography.bodySmall.copyWith(
    fontSize: 13,
    height: 20 / 13, // t7.css:544
    fontWeight: FontWeight.w600,
    color: color,
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final color = danger ? colors.danger : colors.textBrand;

    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        mouseCursor: onTap == null
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: labelStyle(color),
          ),
        ),
      ),
    );
  }
}
