import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/assistant/data.dart' hide TableRow;
import 'package:erp/features/assistant/data.dart' as data show TableRow;
import 'package:erp/features/assistant/logic.dart';
import 'package:flutter/material.dart' hide TableRow;
import 'package:go_router/go_router.dart';

import '../assistant_cell_format.dart';
import '../assistant_open_target.dart';

String? _location(data.TableRow row) {
  final open = row.open;
  return open == null ? null : assistantOpenLocation(open);
}

/// Bảng kết quả iPhone (< 1024): danh sách gọn hoặc bảng xếp hạng 2 cột.
/// Sát mép ngang bong bóng; khi [isLast] thì sát luôn đáy bong bóng.
class AssistantResultList extends StatelessWidget {
  const AssistantResultList({
    super.key,
    required this.block,
    this.isLast = true,
  });

  final TableBlock block;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    if (!isDrawable(block)) return const SizedBox.shrink();
    final c = context.vColors;
    final rank = isRankTable(block.columns);
    final borderBottom = !isLast ? Border(bottom: BorderSide(color: c.borderDefault)) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (block.title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(VSpacing.cozy, 0, VSpacing.cozy, VSpacing.sm),
            child: VText(block.title, variant: VTextVariant.headingH4),
          ),
        Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: c.borderDefault),
              bottom: borderBottom?.bottom ?? BorderSide.none,
            ),
          ),
          child: rank ? _RankList(block: block) : _CompactList(block: block),
        ),
        if (!isLast) const SizedBox(height: VSpacing.cozy),
      ],
    );
  }
}

class _CompactList extends StatelessWidget {
  const _CompactList({required this.block});

  final TableBlock block;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final first = block.columns.first;
    final cols = listColumns(block.columns);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < block.rows.length; i++) ...[
          if (i > 0) Divider(height: 1, thickness: 1, color: c.borderDefault),
          _CompactRow(
            first: first,
            middle: cols.middle,
            end: cols.end,
            row: block.rows[i],
          ),
        ],
      ],
    );
  }
}

class _CompactRow extends StatelessWidget {
  const _CompactRow({
    required this.first,
    required this.middle,
    required this.end,
    required this.row,
  });

  final TableColumn first;
  final List<TableColumn> middle;
  final TableColumn? end;
  final data.TableRow row;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final location = _location(row);
    final open = location != null;

    final body = LayoutBuilder(
      builder: (context, constraints) {
        final maxEndWidth = constraints.hasBoundedWidth ? constraints.maxWidth * 0.45 : double.infinity;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: VSpacing.cozy, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formatAssistantCell(first.kind, row.cells[first.key]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.headingH4.copyWith(
                        color: open ? c.textBrand : c.textPrimary,
                      ),
                    ),
                    if (middle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text.rich(
                        TextSpan(
                          children: [
                            for (var i = 0; i < middle.length; i++) ...[
                              if (i > 0) const TextSpan(text: ' · '),
                              TextSpan(text: '${middle[i].name} '),
                              TextSpan(
                                text: formatAssistantCell(middle[i].kind, row.cells[middle[i].key]),
                                style: VTypography.caption.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ],
                        ),
                        style: VTypography.caption.copyWith(
                          fontWeight: FontWeight.w500,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (end != null) ...[
                const SizedBox(width: VSpacing.cozy),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxEndWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        end!.name,
                        textAlign: TextAlign.right,
                        style: VTypography.labelSmall.copyWith(color: c.textSecondary),
                      ),
                      Text(
                        formatAssistantCell(end!.kind, row.cells[end!.key]),
                        textAlign: TextAlign.right,
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 18,
                          height: 24 / 18,
                          fontWeight: FontWeight.w700,
                          color: c.textBrand,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (open) ...[
                const SizedBox(width: VSpacing.sm),
                VIcon(icon: VIcons.chevronRight, size: 16, color: c.textMuted),
              ],
            ],
          ),
        );
      },
    );

    if (!open) return body;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(location),
        child: body,
      ),
    );
  }
}

class _RankList extends StatelessWidget {
  const _RankList({required this.block});

  final TableBlock block;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final first = block.columns[0];
    final numCol = block.columns.last;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: VSpacing.cozy, vertical: 6),
          decoration: BoxDecoration(
            color: c.background,
            border: Border(bottom: BorderSide(color: c.borderDefault)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(first.name, style: VTypography.labelSmall.copyWith(color: c.textSecondary)),
              Text(numCol.name, style: VTypography.labelSmall.copyWith(color: c.textSecondary)),
            ],
          ),
        ),
        for (var i = 0; i < block.rows.length; i++) ...[
          if (i > 0) Divider(height: 1, thickness: 1, color: c.borderDefault),
          _RankRow(
            rank: i + 1,
            first: first,
            numCol: numCol,
            row: block.rows[i],
          ),
        ],
      ],
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({
    required this.rank,
    required this.first,
    required this.numCol,
    required this.row,
  });

  final int rank;
  final TableColumn first;
  final TableColumn numCol;
  final data.TableRow row;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final location = _location(row);
    final open = location != null;
    final isTop = rank == 1;

    final body = Padding(
      padding: const EdgeInsets.symmetric(horizontal: VSpacing.cozy, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: isTop ? c.surfaceBrand : c.background,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '$rank',
              style: VTypography.caption.copyWith(
                fontWeight: FontWeight.w700,
                height: 1,
                color: isTop ? c.textBrand : c.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              formatAssistantCell(first.kind, row.cells[first.key]),
              style: VTypography.headingH4.copyWith(
                color: open ? c.textBrand : c.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            [
              formatAssistantCell(numCol.kind, row.cells[numCol.key]),
              ?row.cells[unitColumnKey],
            ].join(' '),
            style: VTypography.headingH4.copyWith(
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (open) ...[
            const SizedBox(width: VSpacing.sm),
            VIcon(icon: VIcons.chevronRight, size: 16, color: c.textMuted),
          ],
        ],
      ),
    );

    if (!open) return body;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(location),
        child: body,
      ),
    );
  }
}
