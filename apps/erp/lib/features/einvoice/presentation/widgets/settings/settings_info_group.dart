import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Nhóm trắng kiểu iOS cho HD-02 / HD-04 iPhone (`t8.css:343-347, 361-366`).
/// Các dòng cách nhau bởi vạch ngang thụt trái 16.
class SettingsInfoGroup extends StatelessWidget {
  const SettingsInfoGroup({
    super.key,
    required this.children,
  });

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(12), // t8.css:343 / 361
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: 16, // t8.css:346 / 366
                color: colors.borderDefault,
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Nhãn nhóm xám 13/18 w600 (`t8.css:342, 360, 371`).
class SettingsSectionLabel extends StatelessWidget {
  const SettingsSectionLabel(
    this.text, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(4, 4, 4, 8), // t8.css:342 / 371
  });

  final String text;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: padding,
      child: Text(
        text,
        style: VTypography.bodySmall.copyWith(
          fontSize: 13, // t8.css:342
          height: 18 / 13,
          fontWeight: FontWeight.w600,
          color: colors.textSecondary,
        ),
      ),
    );
  }
}
