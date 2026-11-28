import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../logic/partner_list_view.dart';

/// Avatar chữ tắt của đối tác (36 trên iPhone, 32 trên bảng web).
class PartnerInitialsAvatar extends StatelessWidget {
  const PartnerInitialsAvatar({
    super.key,
    required this.name,
    this.size = 36,
    this.muted = false,
  });

  final String name;
  final double size;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final bgColor = muted ? VColors.neutral150 : colors.successBg;
    final fgColor = muted ? colors.textSecondary : (size <= 32 ? colors.textBrand : colors.primary);
    final fontSize = size <= 32 ? 12.0 : 13.0;
    final fontWeight = size <= 32 ? FontWeight.w700 : FontWeight.w600;

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bgColor,
          shape: BoxShape.circle,
        ),
        child: Text(
          partnerInitials(name),
          style: TextStyle(
            color: fgColor,
            fontSize: fontSize,
            fontWeight: fontWeight,
            height: 1,
          ),
        ),
      ),
    );
  }
}
