import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

const assistantGreeting = 'Chào bạn! Mình giúp bạn xem nhanh số liệu cửa hàng. Thử hỏi:';
const assistantSuggestions = <String>[
  'Hôm nay bán được bao nhiêu?',
  'Hàng nào sắp hết, nên nhập bao nhiêu?',
  'Khách nào đang nợ?',
  '5 mặt hàng bán chạy tháng này?',
];

/// Dải câu gợi ý ở màn trống: web `Wrap` khe 8, iPhone cuộn ngang nền xanh nhạt.
class AssistantSuggestionChips extends StatelessWidget {
  const AssistantSuggestionChips({
    super.key,
    required this.onPick,
    this.wide = false,
  });

  final ValueChanged<String> onPick;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    if (wide) {
      return Wrap(
        spacing: VSpacing.sm,
        runSpacing: VSpacing.sm,
        children: [
          for (final s in assistantSuggestions)
            _SuggestionChip(
              label: s,
              background: c.surface,
              border: c.borderStrong,
              textColor: c.textPrimary,
              fontWeight: FontWeight.w500,
              hoverBackground: c.surfaceBrand,
              hoverBorder: c.borderBrand,
              onTap: () => onPick(s),
            ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.borderDefault)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(VSpacing.md, 10, VSpacing.md, 2),
        child: Row(
          children: [
            for (var i = 0; i < assistantSuggestions.length; i++) ...[
              if (i > 0) const SizedBox(width: VSpacing.sm),
              _SuggestionChip(
                label: assistantSuggestions[i],
                background: c.surfaceBrand,
                border: c.borderBrand,
                textColor: c.textBrand,
                fontWeight: FontWeight.w600,
                paddingHorizontal: 14,
                onTap: () => onPick(assistantSuggestions[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({
    required this.label,
    required this.background,
    required this.border,
    required this.textColor,
    required this.fontWeight,
    required this.onTap,
    this.paddingHorizontal = VSpacing.cozy,
    this.hoverBackground,
    this.hoverBorder,
  });

  final String label;
  final Color background;
  final Color border;
  final Color textColor;
  final FontWeight fontWeight;
  final VoidCallback onTap;
  final double paddingHorizontal;
  final Color? hoverBackground;
  final Color? hoverBorder;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(VRadius.pill);
    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: border),
      ),
      child: InkWell(
        borderRadius: radius,
        hoverColor: hoverBackground,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: EdgeInsets.symmetric(horizontal: paddingHorizontal, vertical: VSpacing.xs),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: VTypography.bodySmall.copyWith(
                  fontWeight: fontWeight,
                  color: textColor,
                  height: 18 / 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
