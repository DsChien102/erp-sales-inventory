import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

enum ProfileBlockTone { success, warning, danger, info }

class ProfileBlockTag extends StatelessWidget {
  const ProfileBlockTag({
    super.key,
    required this.label,
    this.tone = ProfileBlockTone.info,
  });

  final String label;
  final ProfileBlockTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final (bg, fg) = switch (tone) {
      ProfileBlockTone.success => (colors.successBg, colors.success),
      ProfileBlockTone.warning => (colors.warningBg, colors.warning),
      ProfileBlockTone.danger => (colors.dangerBg, colors.danger),
      ProfileBlockTone.info => (colors.infoBg, colors.info),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
