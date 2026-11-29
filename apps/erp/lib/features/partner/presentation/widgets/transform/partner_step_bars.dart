import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Thanh tiến độ 3 đoạn khổ iPhone cho PT-11 (`.mtf-prog`, Q11).
class PartnerStepBars extends StatelessWidget {
  const PartnerStepBars({
    super.key,
    required this.step,
    required this.label,
  });

  final int step;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                for (var i = 1; i <= 3; i++) ...[
                  if (i > 1) const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                      key: Key('transform_step_bar_$i'),
                      height: 4,
                      decoration: BoxDecoration(
                        color: i <= step ? colors.primary : colors.borderStrong,
                        borderRadius: BorderRadius.circular(VRadius.pill),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text.rich(
              TextSpan(
                style: VTypography.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
                children: [
                  TextSpan(
                    text: 'Bước $step/3',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  TextSpan(text: ' · $label'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
