import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// `--c45-v2-primary-100` (tokens.css:25); `VColors.primary100` của DS là #DDEBE0,
/// đậm hơn prototype.
const _kPctBackground = Color(0xFFE8F6EC);

/// Một dòng phép tính trong [ReportCalcHero] (`.t7gpm-calc > div`, `t7.css:2573-2576`).
class ReportCalcLine {
  const ReportCalcLine({
    required this.label,
    required this.value,
    this.badgeText,
    this.isSum = false,
  });

  final String label;
  final String value;
  final String? badgeText;
  final bool isSum;
}

/// Q14: Thẻ số lớn + phép tính (viền trên gạch đứt) trên iPhone (`.t7gpm-hero`, `t7.css:2569-2576`).
class ReportCalcHero extends StatelessWidget {
  const ReportCalcHero({
    super.key,
    required this.label,
    required this.value,
    required this.valueColor,
    required this.lines,
  });

  final String label;
  final String value;
  final Color valueColor;
  final List<ReportCalcLine> lines;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.all(16), // t7.css:2569
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(16), // t7.css:2569
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: VTypography.bodySmall.copyWith(
              fontSize: 13, // t7.css:2570
              height: 1.55,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 2), // t7.css:2571
          Text(
            value,
            style: VTypography.monoNumeric.copyWith(
              fontSize: 30, // t7.css:2571
              height: 38 / 30, // t7.css:2571
              fontWeight: FontWeight.w700, // t7.css:2571
              color: valueColor,
            ),
          ),
          const SizedBox(height: 12), // t7.css:2572
          CustomPaint(
            painter: _DashedTopBorderPainter(color: colors.borderDefault),
            child: Padding(
              padding: const EdgeInsets.only(top: 10), // t7.css:2572
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final line in lines)
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 30), // t7.css:2573
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    line.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: VTypography.bodySmall.copyWith(
                                      fontSize: 13, // t7.css:2573
                                      height: 1.55,
                                      fontWeight: line.isSum
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                      color: line.isSum
                                          ? colors.textPrimary
                                          : colors.textSecondary,
                                    ),
                                  ),
                                ),
                                if (line.badgeText != null) ...[
                                  const SizedBox(width: 8), // khoảng trắng + margin 4 (t7.css:2576)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 1,
                                    ), // t7.css:2576
                                    decoration: BoxDecoration(
                                      color: _kPctBackground, // t7.css:2576
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      line.badgeText!,
                                      style: VTypography.caption.copyWith(
                                        fontSize: 11, // t7.css:2576
                                        height: 1.55,
                                        fontWeight: FontWeight.w700,
                                        color: colors.textBrand,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8), // t7.css:2573
                          Text(
                            line.value,
                            style: VTypography.monoNumeric.copyWith(
                              fontSize: 13, // t7.css:2573-2575
                              height: 1.55,
                              fontWeight: line.isSum
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedTopBorderPainter extends CustomPainter {
  const _DashedTopBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dash = 4.0;
    const gap = 3.0;
    var x = 0.0;
    while (x < size.width) {
      final end = (x + dash).clamp(0.0, size.width);
      canvas.drawLine(Offset(x, 0.5), Offset(end, 0.5), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_DashedTopBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
