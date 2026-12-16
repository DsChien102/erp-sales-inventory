import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Nhóm dòng kiểu iOS bo 12, vạch ngăn từ trái `dividerIndent` (Q7g — `.t7gv-group`, `.t7crm-group`, `.t7cbm-group`, ...).
class InventoryInsetGroup extends StatelessWidget {
  const InventoryInsetGroup({
    super.key,
    required this.rows,
    this.dividerIndent = 16,
    this.invalid = false,
  });

  final List<Widget> rows;
  final double dividerIndent;
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: invalid ? colors.danger : colors.borderDefault,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: dividerIndent,
                  color: colors.borderDefault,
                ),
              rows[i],
            ],
          ],
        ),
      ),
    );
  }
}
