import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Một dòng trong [ReportInsetGroup] (`.t7gpm-group > li`, `t7.css:2580-2591`).
class ReportInsetRow {
  const ReportInsetRow({
    required this.title,
    required this.subtitles,
    required this.trailingValue,
    required this.trailingColor,
    this.trailingSub,
    required this.onTap,
  });

  final Widget title;
  final List<Widget> subtitles;
  final String trailingValue;
  final Color trailingColor;
  final String? trailingSub;
  final VoidCallback onTap;
}

/// Q15: Tiêu đề nhóm + thẻ nhóm iOS trên iPhone (`.t7gpm-sec` + `.t7gpm-group`, `t7.css:2577-2591`).
class ReportInsetGroup extends StatelessWidget {
  const ReportInsetGroup({
    super.key,
    required this.title,
    required this.count,
    required this.rows,
  });

  final String title;
  final int count;
  final List<ReportInsetRow> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 8), // t7.css:2577
          child: Row(
            children: [
              Text(
                title,
                style: VTypography.caption.copyWith(
                  fontSize: 12, // t7.css:2577
                  height: 16 / 12, // t7.css:2577
                  fontWeight: FontWeight.w700, // t7.css:2577
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6), // t7.css:2578
                decoration: BoxDecoration(
                  color: VColors.neutral150, // t7.css:2578
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$count',
                  style: VTypography.caption.copyWith(
                    fontSize: 12,
                    height: 16 / 12,
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.borderDefault),
            borderRadius: BorderRadius.circular(12), // t7.css:2579
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 16, // t7.css:2581
                    color: colors.borderDefault,
                  ),
                _InsetRowTile(row: rows[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _InsetRowTile extends StatelessWidget {
  const _InsetRowTile({required this.row});

  final ReportInsetRow row;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return InkWell(
      onTap: row.onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58), // t7.css:2580
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10), // t7.css:2580
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    row.title,
                    if (row.subtitles.isNotEmpty) ...[
                      const SizedBox(height: 3), // t7.css:2583
                      for (var i = 0; i < row.subtitles.length; i++) ...[
                        if (i > 0) const SizedBox(height: 3), // t7.css:2583
                        row.subtitles[i],
                      ],
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10), // t7.css:2580
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    row.trailingValue,
                    style: VTypography.monoNumeric.copyWith(
                      fontSize: 15, // t7.css:2585
                      height: 1.55,
                      fontWeight: FontWeight.w700, // t7.css:2585
                      color: row.trailingColor,
                    ),
                  ),
                  if (row.trailingSub != null) ...[
                    const SizedBox(height: 2), // t7.css:2584
                    Text(
                      row.trailingSub!,
                      style: VTypography.monoNumeric.copyWith(
                        fontSize: 12, // t7.css:2586
                        height: 1.55,
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(width: 10), // t7.css:2580
              VIcon(
                icon: VIcons.chevronRight,
                size: 18, // t7.css:2582
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
