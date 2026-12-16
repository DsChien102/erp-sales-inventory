import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';
import 'package:flutter/material.dart';

/// Dải viên trạng thái có số đếm trên iPhone P1 (Q6 — `.t7pgm-pills`, `t7.css:2267-2271`).
class ProgramStatusPills extends StatelessWidget {
  const ProgramStatusPills({
    super.key,
    required this.selected,
    required this.countOf,
    required this.onSelected,
  });

  final ProgramStatus selected;
  final int Function(ProgramStatus) countOf;
  final ValueChanged<ProgramStatus> onSelected;

  static const _order = [
    ProgramStatus.active,
    ProgramStatus.reached,
    ProgramStatus.recorded,
    ProgramStatus.ended,
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < _order.length; i++) ...[
            if (i > 0) const SizedBox(width: 6), // t7.css:2267
            _Pill(
              status: _order[i],
              count: countOf(_order[i]),
              isSelected: _order[i] == selected,
              colors: colors,
              onTap: () => onSelected(_order[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.status,
    required this.count,
    required this.isSelected,
    required this.colors,
    required this.onTap,
  });

  final ProgramStatus status;
  final int count;
  final bool isSelected;
  final VColorScheme colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = isSelected ? colors.surface : colors.textSecondary;
    final countFg = isSelected
        ? colors.surface.withValues(alpha: 0.7)
        : colors.textMuted;
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16), // t7.css:2268
        child: Container(
          height: 32, // t7.css:2268
          padding: const EdgeInsets.symmetric(horizontal: 12), // t7.css:2268
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? colors.textPrimary : colors.surface,
            borderRadius: BorderRadius.circular(16), // t7.css:2268
            border: Border.all(
              color: isSelected ? colors.textPrimary : colors.borderDefault,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                programStatusLabel(status),
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13, // t7.css:2268
                  height: 1.55,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
              const SizedBox(width: 2 + 3), // t7.css:2269 margin-left: 2 + space
              Text(
                '$count',
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13, // t7.css:2269
                  height: 1.55,
                  fontWeight: FontWeight.w700,
                  color: countFg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
