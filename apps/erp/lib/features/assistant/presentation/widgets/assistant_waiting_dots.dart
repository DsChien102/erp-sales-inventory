import 'dart:math' as math;

import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 3 chấm chờ 6×6, khe 4, chu kỳ 1,2 giây, lệch nhau 0,15 giây, nhô 3.
class AssistantWaitingDots extends StatefulWidget {
  const AssistantWaitingDots({super.key});

  @override
  State<AssistantWaitingDots> createState() => _AssistantWaitingDotsState();
}

class _AssistantWaitingDotsState extends State<AssistantWaitingDots>
    with SingleTickerProviderStateMixin {
  static const _period = Duration(milliseconds: 1200);
  static const _dotSize = 6.0;
  static const _gap = 4.0;
  static const _rise = 3.0;
  static const _delays = [0.0, 0.15 / 1.2, 0.30 / 1.2];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _period,
  );
  bool _animating = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disabled = MediaQuery.disableAnimationsOf(context);
    if (disabled && _animating) {
      _controller.stop();
      _animating = false;
    } else if (!disabled && !_animating) {
      _controller.repeat();
      _animating = true;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _wave(double t) {
    // 0..0.3: 0 → 1; 0.3..0.6: 1 → 0; 0.6..1.0: 0
    if (t < 0.3) return math.sin((t / 0.3) * (math.pi / 2));
    if (t < 0.6) return math.cos(((t - 0.3) / 0.3) * (math.pi / 2));
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final disabled = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < _delays.length; i++) ...[
                if (i > 0) const SizedBox(width: _gap),
                Builder(
                  builder: (context) {
                    final double opacity;
                    final double dy;
                    if (disabled) {
                      opacity = 0.6;
                      dy = 0.0;
                    } else {
                      final t = (_controller.value - _delays[i]) % 1.0;
                      final w = _wave(t);
                      opacity = 0.3 + 0.7 * w;
                      dy = -_rise * w;
                    }
                    return Transform.translate(
                      offset: Offset(0, dy),
                      child: Opacity(
                        opacity: opacity,
                        child: const SizedBox(
                          width: _dotSize,
                          height: _dotSize,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: VColors.primary400,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
