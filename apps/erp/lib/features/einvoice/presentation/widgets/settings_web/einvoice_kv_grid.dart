import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Một ô khoá – giá trị của [EInvoiceKvGrid] (`overview-web.css:27-30`).
class EInvoiceKvEntry {
  const EInvoiceKvEntry({
    required this.label,
    required this.value,
    this.valueColor,
    this.mono = false,
    this.trailing,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool mono;
  final Widget? trailing;
}

/// Lưới 2 cột khoá – giá trị dùng cho HD-02 web (`overview-web.css:27-30, 44-48`).
class EInvoiceKvGrid extends StatelessWidget {
  const EInvoiceKvGrid({
    super.key,
    required this.entries,
  });

  final List<EInvoiceKvEntry> entries;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final rows = <Widget>[];
    for (var i = 0; i < entries.length; i += 2) {
      if (i > 0) {
        rows.add(const SizedBox(height: 12)); // overview-web.css:27
      }
      final left = entries[i];
      final right = i + 1 < entries.length ? entries[i + 1] : null;
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _KvCell(entry: left)),
            const SizedBox(width: 12), // overview-web.css:27
            Expanded(
              child: right != null ? _KvCell(entry: right) : const SizedBox.shrink(),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), // overview-web.css:27
      decoration: BoxDecoration(
        color: colors.background, // overview-web.css:27
        borderRadius: BorderRadius.circular(10), // overview-web.css:27
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      ),
    );
  }
}

class _KvCell extends StatelessWidget {
  const _KvCell({required this.entry});

  final EInvoiceKvEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final valueStyle = VTypography.bodyDefault.copyWith(
      fontSize: 14, // overview-web.css:29
      height: 22 / 14,
      fontWeight: FontWeight.w600,
      color: entry.valueColor ?? colors.textPrimary,
      fontFamily: entry.mono ? VTypography.bodySmallMono.fontFamily : null, // overview-web.css:30
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          entry.label,
          style: VTypography.caption.copyWith(
            fontSize: 12, // overview-web.css:28
            height: 18 / 12,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 2), // overview-web.css:29
        if (entry.trailing == null)
          Text(entry.value, style: valueStyle)
        else
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: Text(entry.value, style: valueStyle)),
              const SizedBox(width: 6), // overview-web.css:48
              entry.trailing!,
            ],
          ),
      ],
    );
  }
}
