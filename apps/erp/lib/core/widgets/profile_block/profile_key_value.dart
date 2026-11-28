import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'profile_block.dart';

class ProfileKeyValueRow {
  const ProfileKeyValueRow(this.label, this.value, {this.mono = false});

  final String label;
  final String? value;
  final bool mono;
}

class ProfileKeyValueList extends StatelessWidget {
  const ProfileKeyValueList({
    super.key,
    required this.rows,
    required this.layout,
    this.hideEmpty = false,
  });

  final List<ProfileKeyValueRow> rows;
  final ProfileBlockLayout layout;
  final bool hideEmpty;

  @override
  Widget build(BuildContext context) {
    final visible = hideEmpty
        ? rows.where((r) => r.value != null && r.value!.isNotEmpty).toList()
        : rows;
    if (visible.isEmpty) return const SizedBox.shrink();

    final colors = context.vColors;

    if (layout == ProfileBlockLayout.wide) {
      final pairs = <Widget>[];
      for (var i = 0; i < visible.length; i += 2) {
        final left = visible[i];
        final right = i + 1 < visible.length ? visible[i + 1] : null;
        pairs.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _WideCell(row: left)),
              const SizedBox(width: 20),
              Expanded(child: right != null ? _WideCell(row: right) : const SizedBox.shrink()),
            ],
          ),
        );
        if (i + 2 < visible.length) {
          pairs.add(const SizedBox(height: 12));
        }
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: pairs,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < visible.length; i++) ...[
          if (i > 0) Divider(height: 1, thickness: 1, color: colors.borderDefault),
          _NarrowRow(row: visible[i]),
        ],
      ],
    );
  }
}

class _WideCell extends StatelessWidget {
  const _WideCell({required this.row});

  final ProfileKeyValueRow row;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasValue = row.value != null && row.value!.isNotEmpty;
    final valueStyle =
        (row.mono && hasValue ? VTypography.bodyDefaultMono : VTypography.bodyDefault).copyWith(
          fontWeight: FontWeight.w600,
          color: hasValue ? colors.textPrimary : colors.textMuted,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          row.label,
          style: VTypography.caption.copyWith(
            color: colors.textSecondary,
            height: 18 / 12,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          hasValue ? row.value! : '—',
          style: valueStyle,
        ),
      ],
    );
  }
}

class _NarrowRow extends StatelessWidget {
  const _NarrowRow({required this.row});

  final ProfileKeyValueRow row;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasValue = row.value != null && row.value!.isNotEmpty;
    final valueStyle =
        (row.mono && hasValue ? VTypography.bodyDefaultMono : VTypography.bodyDefault).copyWith(
          fontWeight: FontWeight.w500,
          color: hasValue ? colors.textPrimary : colors.textMuted,
        );

    // `.mdd-kv`: nhãn cố định 112 | giá trị flex 1 canh trái, khe 12, đệm 12 / 14.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              row.label,
              style: VTypography.bodySmall.copyWith(color: colors.textSecondary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              hasValue ? row.value! : '—',
              style: valueStyle,
            ),
          ),
        ],
      ),
    );
  }
}
