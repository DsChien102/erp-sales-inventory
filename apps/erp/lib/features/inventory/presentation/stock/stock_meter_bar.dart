import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../logic/inventory_format.dart';
import '../../logic/stock/stock_list_view.dart';

/// Thước tồn dùng chung thẻ danh sách iPhone và chi tiết tồn iPhone (Q16; stock.js:84-99, t7.css:1620-1626).
class StockMeterBar extends StatelessWidget {
  const StockMeterBar({
    super.key,
    required this.view,
    required this.uom,
  });

  final StockMeterView view;
  final String uom;

  @override
  Widget build(BuildContext context) {
    final vColors = context.vColors;
    final scaleStyle = VTypography.caption.copyWith(
      fontSize: 12, // t7.css:1626 --sh-fs-xs
      height: 16 / 12, // t7.css:1626
      fontWeight: FontWeight.w400, // t7.css:1626
      color: vColors.textSecondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    if (!view.hasPolicy) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            height: 6, // t7.css:1620
            child: CustomPaint(
              painter: _DashedMeterPainter(color: VColors.neutral200),
            ),
          ),
          const SizedBox(height: 4), // khe 8 - marginTop -4 (t7.css:1626)
          Text('Chưa có ngưỡng tồn', style: scaleStyle),
        ],
      );
    }

    final fillColor = switch (view.tone) {
      StockMeterTone.ok => vColors.primary, // t7.css:1621
      StockMeterTone.warning => const Color(0xFFE5A41F), // t7.css:1622 warning-400
      StockMeterTone.danger => const Color(0xFFB53232), // t7.css:1623 danger-500
    };

    final thresholdStr = formatQuantity((view.threshold ?? 0).toDouble());
    final capStr = formatStockQuantity(view.cap ?? 0, uom);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3), // chỗ cho vạch nhô ±3 (t7.css:1625)
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final fillWidth = (width * view.fill).clamp(0.0, width);
              final tickLeft = (width * view.tick - 1).clamp(0.0, width - 2);
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 6, // t7.css:1620
                    decoration: BoxDecoration(
                      color: VColors.neutral200, // t7.css:1620
                      borderRadius: BorderRadius.circular(3), // t7.css:1620
                    ),
                  ),
                  if (fillWidth > 0)
                    Container(
                      width: fillWidth,
                      height: 6, // t7.css:1621
                      decoration: BoxDecoration(
                        color: fillColor,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  Positioned(
                    left: tickLeft,
                    top: -3, // t7.css:1625
                    bottom: -3, // t7.css:1625
                    child: Container(
                      width: 2, // t7.css:1625
                      decoration: BoxDecoration(
                        color: vColors.textPrimary, // t7.css:1625
                        borderRadius: BorderRadius.circular(1), // t7.css:1625
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 1),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Ngưỡng $thresholdStr', style: scaleStyle),
            Text('Mục tiêu $capStr', style: scaleStyle),
          ],
        ),
      ],
    );
  }
}

class _DashedMeterPainter extends CustomPainter {
  const _DashedMeterPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    const dash = 6.0; // t7.css:1624
    const gap = 4.0; // t7.css:1624 (10 - 6)
    var x = 0.0;
    while (x < size.width) {
      final w = (x + dash > size.width) ? size.width - x : dash;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 0, w, size.height),
          const Radius.circular(3),
        ),
        paint,
      );
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedMeterPainter oldDelegate) =>
      oldDelegate.color != color;
}
