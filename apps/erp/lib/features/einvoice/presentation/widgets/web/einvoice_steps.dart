import 'dart:math' as math;

import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

enum EInvoiceStepDotState { todo, current, locked, done }

/// Ordered step list for web HD-07 / HD-09 dialogs (`.t5hdw-steps`, einvoice.css:46-57, 83).
class EInvoiceStepList extends StatelessWidget {
  const EInvoiceStepList({
    super.key,
    required this.steps,
  });

  final List<EInvoiceStep> steps;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 20), // einvoice.css:46
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: colors.borderDefault),
            steps[i],
          ],
        ],
      ),
    );
  }
}

class EInvoiceStep extends StatelessWidget {
  const EInvoiceStep({
    super.key,
    required this.dotState,
    this.number,
    required this.title,
    this.titleTrailing,
    required this.subtitle,
    this.trailing,
    this.trailingAlignTop = false,
  });

  final EInvoiceStepDotState dotState;
  final int? number;
  final String title;
  final Widget? titleTrailing;
  final Widget subtitle;
  final Widget? trailing;

  /// Badge bên phải canh sát trên (`.t5-badge { align-self: flex-start }`, t5.css:120);
  /// nút bên phải giữ canh giữa (`.t5hdw-step { align-items: center }`, einvoice.css:47).
  final bool trailingAlignTop;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isLocked = dotState == EInvoiceStepDotState.locked;

    final row = Row(
      crossAxisAlignment: trailingAlignTop ? CrossAxisAlignment.stretch : CrossAxisAlignment.center,
      children: [
        if (trailingAlignTop)
          Center(
            child: _StepDot(state: dotState, number: number),
          )
        else
          _StepDot(state: dotState, number: number),
        const SizedBox(width: 14), // einvoice.css:47
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (titleTrailing == null)
                Text(
                  title,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14,
                    height: 22 / 14,
                    fontWeight: FontWeight.w600, // einvoice.css:54
                    color: isLocked ? colors.textSecondary : colors.textPrimary, // einvoice.css:57
                  ),
                )
              else
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8, // einvoice.css:89
                  runSpacing: 4,
                  children: [
                    Text(
                      title,
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 14,
                        height: 22 / 14,
                        fontWeight: FontWeight.w600, // einvoice.css:54
                        color: isLocked ? colors.textSecondary : colors.textPrimary,
                      ),
                    ),
                    titleTrailing!,
                  ],
                ),
              const SizedBox(height: 2), // einvoice.css:53
              subtitle,
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 14), // einvoice.css:47
          if (trailingAlignTop)
            Align(alignment: Alignment.topCenter, child: trailing)
          else
            trailing!,
        ],
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14), // einvoice.css:47
      child: trailingAlignTop ? IntrinsicHeight(child: row) : row,
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.state, this.number});

  final EInvoiceStepDotState state;
  final int? number;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    const size = 28.0; // einvoice.css:49

    return switch (state) {
      EInvoiceStepDotState.current => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.primary, // einvoice.css:51
          border: Border.all(color: colors.primary),
        ),
        child: Text(
          '${number ?? ''}',
          style: VTypography.bodySmallMono.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w700, // einvoice.css:49
            color: colors.textInverse,
          ),
        ),
      ),
      EInvoiceStepDotState.done => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.successBg, // einvoice.css:77
        ),
        child: VIcon(
          icon: VIcons.check,
          size: 14, // einvoice.css:50
          color: colors.primary, // einvoice.css:77
        ),
      ),
      EInvoiceStepDotState.locked => CustomPaint(
        painter: _DashedCirclePainter(color: colors.borderStrong),
        child: SizedBox(
          width: size,
          height: size,
          child: Center(
            child: VIcon(
              icon: VIcons.lock,
              size: 14, // einvoice.css:50
              color: colors.textMuted, // einvoice.css:52
            ),
          ),
        ),
      ),
      EInvoiceStepDotState.todo => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.surface,
          border: Border.all(color: colors.borderStrong),
        ),
        child: Text(
          '${number ?? ''}',
          style: VTypography.bodySmallMono.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w700, // einvoice.css:49
            color: colors.textSecondary,
          ),
        ),
      ),
    };
  }
}

class _DashedCirclePainter extends CustomPainter {
  const _DashedCirclePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final radius = (math.min(size.width, size.height) - 1) / 2;
    final center = Offset(size.width / 2, size.height / 2);
    const dashCount = 12;
    const sweep = (2 * math.pi) / dashCount;
    for (var i = 0; i < dashCount; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sweep,
        sweep * 0.55,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter oldDelegate) => oldDelegate.color != color;
}
