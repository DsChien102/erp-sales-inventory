import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

enum PartnerPillTone { success, warning, danger, neutral }

/// Chấm trạng thái trên bảng web (`.wp-status`): chấm đặc xanh / vòng rỗng cam.
class PartnerStatusDot extends StatelessWidget {
  const PartnerStatusDot({super.key, required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final color = active ? colors.success : colors.warning;
    final label = active ? 'Đang hoạt động' : 'Ngừng hoạt động';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8, // list-web.css:47
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? color : Colors.transparent,
            border: active ? null : Border.all(color: color, width: 2),
          ),
        ),
        const SizedBox(width: 6), // list-web.css:46
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: VTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
              height: 20 / 13,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

/// Nhãn viên trạng thái (`.mp-off`, nhãn trạng thái ở chi tiết).
class PartnerStatusPill extends StatelessWidget {
  const PartnerStatusPill({
    super.key,
    required this.label,
    this.tone = PartnerPillTone.warning,
  });

  final String label;
  final PartnerPillTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final (bg, fg) = switch (tone) {
      PartnerPillTone.success => (colors.successBg, colors.success),
      PartnerPillTone.warning => (colors.warningBg, colors.warning),
      PartnerPillTone.danger => (colors.dangerBg, colors.danger),
      PartnerPillTone.neutral => (VColors.neutral150, colors.textSecondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: VSpacing.space2), // list-mobile.css:47
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(VRadius.pill),
      ),
      child: Text(
        label,
        style: VTypography.caption.copyWith(
          fontWeight: FontWeight.w600,
          height: 18 / 12,
          color: fg,
        ),
      ),
    );
  }
}
