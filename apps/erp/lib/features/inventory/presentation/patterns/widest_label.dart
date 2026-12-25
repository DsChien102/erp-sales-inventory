import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Bề rộng cần chừa để nhãn dài nhất trong [labels] nằm trọn một dòng.
/// Dùng cho cột số trong bảng: cột cứng làm số dài bị gãy dòng ("11" / "9").
double widestLabel(
  BuildContext context,
  Iterable<String> labels,
  TextStyle style,
) {
  final base = DefaultTextStyle.of(context).style;
  final scaler = MediaQuery.textScalerOf(context);
  var width = 0.0;
  for (final label in labels.toSet()) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: base.merge(style)),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    width = math.max(width, painter.width);
    painter.dispose();
  }
  return width.ceilToDouble() + 1;
}
