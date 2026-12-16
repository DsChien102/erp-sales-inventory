import 'dart:math' as math;

import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../logic/price_rule_detail_view.dart';

/// Thanh hiệu lực có mốc "Hôm nay" (`.t4md-tl*`, `t4.css:1042-1055`, T4-F5 Q15).
class PriceRuleEffectiveTimeline extends StatelessWidget {
  const PriceRuleEffectiveTimeline({
    super.key,
    required this.from,
    required this.to,
    required this.today,
    required this.off,
  });

  final DateTime from;
  final DateTime? to;
  final DateTime today;
  final bool off;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final fromText = VDateTime.date(from);
    final toText = to == null ? 'Không giới hạn' : VDateTime.date(to!);
    final pos = priceRuleTodayPosition(from: from, to: to, today: today);
    final labelStyle = VTypography.caption.copyWith(
      fontSize: 11, // t4.css:1049
      height: 14 / 11,
      fontWeight: FontWeight.w600,
      color: colors.textPrimary,
    );
    final capStyle = VTypography.caption.copyWith(
      fontSize: 11, // t4.css:1055
      height: 14 / 11,
      fontWeight: FontWeight.w500,
      color: colors.textMuted,
    );
    final dateStyle = VTypography.bodySmall.copyWith(
      fontWeight: FontWeight.w600,
      height: 18 / 13, // t4.css:1052
      color: colors.textPrimary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Semantics(
      label: 'Hiệu lực từ $fromText đến $toText',
      child: Padding(
        padding: const EdgeInsets.only(top: 16), // t4.css:1042
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final markerX = w * pos / 100.0;
                final tp = TextPainter(
                  text: TextSpan(text: 'Hôm nay', style: labelStyle),
                  textDirection: TextDirection.ltr,
                )..layout();
                final labelW = tp.width;
                final labelX = (markerX - labelW / 2.0)
                    .clamp(0.0, math.max(0.0, w - labelW))
                    .toDouble();

                final BoxDecoration barDecoration;
                if (off) {
                  barDecoration = BoxDecoration(
                    color: VColors.neutral200,
                    borderRadius: BorderRadius.circular(VRadius.pill),
                  );
                } else if (to == null) {
                  barDecoration = BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [VColors.primary200, Colors.transparent],
                      stops: [0.7, 1.0],
                    ),
                    borderRadius: BorderRadius.circular(VRadius.pill),
                  );
                } else {
                  barDecoration = BoxDecoration(
                    color: VColors.primary200,
                    borderRadius: BorderRadius.circular(VRadius.pill),
                  );
                }

                return SizedBox(
                  key: const Key('price_rule_today_marker'),
                  width: w,
                  height: 6, // t4.css:1043
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: DecoratedBox(decoration: barDecoration),
                      ),
                      if (markerX > 0)
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          width: markerX,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: off ? VColors.neutral400 : colors.primary,
                              borderRadius: BorderRadius.circular(VRadius.pill),
                            ),
                          ),
                        ),
                      Positioned(
                        left: (markerX - 1).clamp(0.0, math.max(0.0, w - 2)),
                        top: -4, // t4.css:1048
                        width: 2, // t4.css:1048
                        height: 14, // t4.css:1048
                        child: ColoredBox(color: colors.textPrimary),
                      ),
                      Positioned(
                        left: labelX,
                        top: -20, // t4.css:1049
                        child: Text('Hôm nay', style: labelStyle),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 10), // t4.css:1052
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Từ', style: capStyle),
                      Text(fromText, style: dateStyle),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Đến', style: capStyle),
                      Text(
                        toText,
                        style: dateStyle,
                        textAlign: TextAlign.end,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
