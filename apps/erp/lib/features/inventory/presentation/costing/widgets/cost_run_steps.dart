import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Dải 3 bước iPhone SCR-074 (Q9b, Q9c — `.t7cdm-steps`, `t7.css:2177-2182, 2187-2188`).
class CostRunSteps extends StatelessWidget {
  const CostRunSteps({
    super.key,
    this.warn = false,
  });

  final bool warn;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    const labels = ['Tính giá vốn', 'Rà soát', 'Công bố'];

    Widget step(int idx) {
      final isFirst = idx == 0;
      final isWarn = isFirst && warn;
      final circleBg = isWarn
          ? colors.warning
          : (isFirst ? colors.primary : Colors.transparent);
      final circleBorder = isWarn
          ? colors.warning
          : (isFirst ? colors.primary : colors.borderStrong);
      final numColor = isFirst ? colors.surface : colors.textMuted;
      final labelColor = isWarn
          ? colors.warning
          : (isFirst ? colors.textPrimary : colors.textMuted);

      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 22, // t7.css:2179
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: circleBg,
              shape: BoxShape.circle,
              border: Border.all(color: circleBorder, width: 1.5), // t7.css:2179
            ),
            child: Text(
              isWarn ? '!' : '${idx + 1}',
              style: VTypography.caption.copyWith(
                fontSize: 11, // t7.css:2179
                height: 1.0,
                fontWeight: FontWeight.w600,
                color: numColor,
              ),
            ),
          ),
          const SizedBox(width: 6), // t7.css:2178
          Text(
            labels[idx],
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:2178
              height: 1.55,
              fontWeight: FontWeight.w600,
              color: labelColor,
            ),
          ),
        ],
      );
    }

    Widget line() => Expanded(
          child: Container(
            height: 1.5, // t7.css:2182
            margin: const EdgeInsets.symmetric(horizontal: 6), // t7.css:2177
            color: colors.borderDefault,
          ),
        );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // t7.css:2177
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          Flexible(flex: 0, child: step(0)),
          line(),
          Flexible(flex: 0, child: step(1)),
          line(),
          Flexible(flex: 0, child: step(2)),
        ],
      ),
    );
  }
}
