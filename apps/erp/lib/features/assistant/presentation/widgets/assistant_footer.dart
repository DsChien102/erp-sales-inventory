import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

const assistantFooterText =
    'Trợ lý AI có thể hiểu nhầm câu hỏi. Số liệu trong bảng lấy trực tiếp từ dữ liệu cửa hàng.';

/// Hiện số lượt còn lại khi ≤ [remainingThreshold].
class AssistantFooter extends StatelessWidget {
  const AssistantFooter({super.key, this.remaining, this.wide = false});

  static const remainingThreshold = 10;

  final int? remaining;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final showRemaining = remaining != null && remaining! <= remainingThreshold;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showRemaining)
          VText(
            'Còn $remaining câu hỏi hôm nay.',
            variant: VTextVariant.caption,
            color: c.textSecondary,
            textAlign: TextAlign.center,
          ),
        Text(
          assistantFooterText,
          textAlign: TextAlign.center,
          style: VTypography.caption.copyWith(
            fontWeight: wide ? FontWeight.w500 : FontWeight.w600,
            color: wide ? c.textSecondary : c.textMuted,
          ),
        ),
      ],
    );

    if (wide) return content;
    return Container(
      color: c.surface,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(VSpacing.md, 0, VSpacing.md, VSpacing.sm),
      child: content,
    );
  }
}
