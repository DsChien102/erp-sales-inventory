import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Thanh tồn kẻ sọc iPhone (SCR-056 — `.t7mvm-meter`, `t7.css:2545-2547, 2557-2558`).
class MovementMeter extends StatelessWidget {
  const MovementMeter({
    super.key,
    required this.keep,
    required this.isOut,
  });

  /// Tỷ lệ phần giữ nguyên (0..1).
  final double keep;

  /// `true` ⇒ giảm (sọc đỏ `danger`); `false` ⇒ tăng (sọc xanh `success`).
  final bool isOut;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(5), // t7.css:2545
      child: SizedBox(
        height: 10, // t7.css:2545
        width: double.infinity,
        child: CustomPaint(
          painter: MovementMeterPainter(
            keep: keep.clamp(0.0, 1.0),
            trackColor: VColors.neutral150, // t7.css:2545
            keepColor: colors.primary, // t7.css:2546
            stripeColor: isOut ? colors.danger : colors.success, // t7.css:2547, 2558
          ),
        ),
      ),
    );
  }
}

class MovementMeterPainter extends CustomPainter {
  const MovementMeterPainter({
    required this.keep,
    required this.trackColor,
    required this.keepColor,
    required this.stripeColor,
  });

  final double keep;
  final Color trackColor;
  final Color keepColor;
  final Color stripeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final trackPaint = Paint()..color = trackColor;
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), trackPaint);

    final keepW = w * keep;
    if (keepW > 0) {
      final keepPaint = Paint()..color = keepColor;
      canvas.drawRect(Rect.fromLTWH(0, 0, keepW, h), keepPaint);
    }

    final changeW = w - keepW;
    if (changeW > 0) {
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(keepW, 0, changeW, h));
      final stripePaint = Paint()
        ..color = stripeColor.withValues(alpha: 0.45) // t7.css:2547 opacity: .45
        ..strokeWidth = 4; // t7.css:2547 0..4px
      // repeating-linear-gradient(45deg, color 0 4px, transparent 4px 8px)
      const step = 8.0;
      for (double x = keepW - h - step; x < w + h + step; x += step) {
        canvas.drawLine(Offset(x, h), Offset(x + h, 0), stripePaint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant MovementMeterPainter oldDelegate) =>
      oldDelegate.keep != keep ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.keepColor != keepColor ||
      oldDelegate.stripeColor != stripeColor;
}
