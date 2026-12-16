import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Q8: Chân thẻ báo cáo web dùng chung (`.t7rr-foot`, `t7.css:1127-1128`).
/// Không có viền trên; nét ngăn là viền dưới của ô cuối bảng.
class ReportWebFoot extends StatelessWidget {
  const ReportWebFoot({
    super.key,
    required this.left,
    this.right,
    this.rightWidget,
  });

  final String left;
  final String? right;
  final Widget? rightWidget;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final style = VTypography.bodySmall.copyWith(
      fontSize: 13, // t7.css:1127 (--sh-fs-sm)
      height: 1.55,
      fontWeight: FontWeight.w400,
      color: colors.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // t7.css:1127
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(left, style: style)),
          if (rightWidget != null) ...[
            const SizedBox(width: 16), // t7.css:1127
            rightWidget!,
          ] else if (right != null) ...[
            const SizedBox(width: 16), // t7.css:1127
            Text(right!, style: style),
          ],
        ],
      ),
    );
  }
}
