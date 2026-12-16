import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Tờ biên lai dùng chung trên iPhone (Q7f, Q16 — `.t7kq-*`, `t7.css:2042-2064`).
class InventorySlip extends StatelessWidget {
  const InventorySlip({
    super.key,
    required this.icon,
    this.warn = false,
    required this.title,
    required this.desc,
    this.amount,
    this.middle,
    required this.meta,
    this.metaFooter,
  });

  final VIcons icon;
  final bool warn;
  final String title;
  final String desc;
  final Widget? amount;
  final Widget? middle;
  final List<(String, String, bool)> meta;
  final Widget? metaFooter;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(16), // t7.css:2042
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0E1116), // 0 2px 8px rgba(14,17,22,0.06)
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20), // t7.css:2043
            child: Column(
              children: [
                Container(
                  key: const Key('inventory_slip_icon'),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: warn ? colors.warning : colors.success, // t7.css:2044, 2064
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: VIcon(
                    icon: icon,
                    size: 24, // t7.css:2044
                    color: colors.surface,
                  ),
                ),
                const SizedBox(height: 12), // t7.css:2045
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: VTypography.headingH3.copyWith(
                    fontSize: 18,
                    height: 24 / 18, // t7.css:2045
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4), // t7.css:2046
                Text(
                  desc,
                  textAlign: TextAlign.center,
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 18 / 13, // t7.css:2046
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
                if (amount != null) ...[
                  const SizedBox(height: 16), // t7.css:2047
                  amount!,
                ],
              ],
            ),
          ),
          if (middle != null) ...[
            const InventorySlipCut(),
            middle!,
          ],
          Container(
            key: const Key('inventory_slip_meta'),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16), // t7.css:2060
            decoration: BoxDecoration(
              color: VColors.neutral50, // t7.css:2060
              border: Border(top: BorderSide(color: colors.borderDefault)),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(15),
              ),
            ),
            child: Column(
              children: [
                for (final (label, value, mono) in meta)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3), // t7.css:2061
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          label,
                          style: VTypography.caption.copyWith(
                            fontSize: 12,
                            height: 18 / 12, // t7.css:2061
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            value,
                            textAlign: TextAlign.right,
                            style: VTypography.caption.copyWith(
                              fontSize: 12,
                              height: 18 / 12, // t7.css:2063
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                              fontFamily: mono
                                  ? VTypography.monoFontFamily
                                  : null,
                              fontFeatures: mono
                                  ? const [FontFeature.tabularFigures()]
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ?metaFooter,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Hai ô số cạnh nhau nền `neutral150` trong biên lai iPhone (Q9b — `.t7kgm-two`, `t7.css:2254-2257`).
class InventorySlipStatPair extends StatelessWidget {
  const InventorySlipStatPair({
    super.key,
    required this.leftLabel,
    required this.leftValue,
    this.leftWarn = false,
    required this.rightLabel,
    required this.rightValue,
    this.rightWarn = false,
  });

  final String leftLabel;
  final String leftValue;
  final bool leftWarn;
  final String rightLabel;
  final String rightValue;
  final bool rightWarn;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _InventorySlipStatBox(
              label: leftLabel,
              value: leftValue,
              warn: leftWarn,
            ),
          ),
          const SizedBox(width: 8), // t7.css:2254
          Expanded(
            child: _InventorySlipStatBox(
              label: rightLabel,
              value: rightValue,
              warn: rightWarn,
            ),
          ),
        ],
      ),
    );
  }
}

class _InventorySlipStatBox extends StatelessWidget {
  const _InventorySlipStatBox({
    required this.label,
    required this.value,
    this.warn = false,
  });

  final String label;
  final String value;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), // t7.css:2255
      decoration: BoxDecoration(
        color: VColors.neutral150, // t7.css:2255
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:2256
              height: 16 / 12,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: VTypography.monoNumeric.copyWith(
              fontSize: 20, // t7.css:2257
              height: 26 / 20,
              fontWeight: FontWeight.w700,
              color: warn ? colors.warning : colors.textPrimary, // t7.css:2253
            ),
          ),
        ],
      ),
    );
  }
}

class InventorySlipAmount extends StatelessWidget {
  const InventorySlipAmount({
    super.key,
    required this.label,
    required this.value,
    required this.caption,
  });

  final String label;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      children: [
        Text(
          label,
          style: VTypography.caption.copyWith(
            fontSize: 12,
            height: 16 / 12, // t7.css:2048
            fontWeight: FontWeight.w400,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 2), // t7.css:2047
        Text(
          value,
          style: VTypography.headingH1.copyWith(
            fontSize: 28,
            height: 34 / 28, // t7.css:2049
            fontWeight: FontWeight.w700,
            fontFamily: VTypography.monoFontFamily,
            fontFeatures: const [FontFeature.tabularFigures()],
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          caption,
          style: VTypography.caption.copyWith(
            fontSize: 12,
            height: 16 / 12, // t7.css:2050
            fontWeight: FontWeight.w400,
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Đường cắt biên lai có hai nửa vòng 16 px ở hai mép (`.t7kq-cut`, `t7.css:2051-2054`).
class InventorySlipCut extends StatelessWidget {
  const InventorySlipCut({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return SizedBox(
      height: 18,
      child: CustomPaint(
        painter: _SlipCutPainter(
          dashColor: colors.borderStrong,
          notchBg: colors.background,
          notchBorder: colors.borderDefault,
        ),
      ),
    );
  }
}

class _SlipCutPainter extends CustomPainter {
  _SlipCutPainter({
    required this.dashColor,
    required this.notchBg,
    required this.notchBorder,
  });

  final Color dashColor;
  final Color notchBg;
  final Color notchBorder;

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final dashPaint = Paint()
      ..color = dashColor
      ..strokeWidth = 1;
    const dash = 4.0;
    const gap = 4.0;
    var x = 16.0;
    final endX = size.width - 16.0;
    while (x < endX) {
      final nx = (x + dash).clamp(0.0, endX);
      canvas.drawLine(Offset(x, cy), Offset(nx, cy), dashPaint);
      x += dash + gap;
    }

    const r = 8.0; // đường kính 16 px (t7.css:2052)
    final fillPaint = Paint()..color = notchBg;
    final borderPaint = Paint()
      ..color = notchBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Nửa vòng trái
    canvas.drawArc(
      Rect.fromCircle(center: Offset(0, cy), radius: r),
      -1.5707963,
      3.1415926,
      true,
      fillPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(0, cy), radius: r),
      -1.5707963,
      3.1415926,
      false,
      borderPaint,
    );

    // Nửa vòng phải
    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.width, cy), radius: r),
      1.5707963,
      3.1415926,
      true,
      fillPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.width, cy), radius: r),
      1.5707963,
      3.1415926,
      false,
      borderPaint,
    );
  }

  @override
  bool shouldRepaint(_SlipCutPainter oldDelegate) =>
      dashColor != oldDelegate.dashColor ||
      notchBg != oldDelegate.notchBg ||
      notchBorder != oldDelegate.notchBorder;
}
