import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/costing/valuation_view.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';
import 'package:flutter/material.dart';

/// Ô "Ưu đãi / tiến độ" trên bảng web (Q7c — `.t7vl-prog`, `t7.css:1109-1112`).
class ProgramProgressCell extends StatelessWidget {
  const ProgramProgressCell({
    super.key,
    required this.program,
  });

  final ProgramRow program;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    if (program.kind == ProgramKind.volumeRebate) {
      final prog = programProgress(program);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 140, // t7.css:1110
            height: 6, // t7.css:1110
            decoration: BoxDecoration(
              color: VColors.neutral200, // t7.css:1110
              borderRadius: BorderRadius.circular(999),
            ),
            clipBehavior: Clip.antiAlias,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: prog.fraction,
              child: Container(
                height: 6,
                color: colors.info, // t7.css:1111
              ),
            ),
          ),
          const SizedBox(height: 4), // t7.css:1109
          Text(
            prog.label,
            style: VTypography.monoNumeric.copyWith(
              fontSize: 12, // t7.css:1112
              height: 1.55,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
        ],
      );
    }
    return Text(
      programSummary(program),
      style: VTypography.caption.copyWith(
        fontSize: 12, // t7.css:1104
        height: 16 / 12,
        fontWeight: FontWeight.w400,
        color: colors.textSecondary,
      ),
    );
  }
}
