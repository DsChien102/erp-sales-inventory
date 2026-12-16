import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/assistant/data.dart' hide TableRow;
import 'package:erp/features/assistant/data.dart' as data show TableRow;
import 'package:erp/features/assistant/logic.dart';
import 'package:flutter/material.dart' hide TableRow;
import 'package:flutter/material.dart' as material show TableRow;
import 'package:go_router/go_router.dart';

import '../assistant_cell_format.dart';
import '../assistant_open_target.dart';

String? _location(data.TableRow row) {
  final open = row.open;
  return open == null ? null : assistantOpenLocation(open);
}

/// Bảng kết quả web (≥ 1024): khối riêng dưới bong bóng chữ.
class AssistantResultTable extends StatelessWidget {
  const AssistantResultTable({super.key, required this.block});

  final TableBlock block;

  @override
  Widget build(BuildContext context) {
    if (!isDrawable(block)) return const SizedBox.shrink();
    final c = context.vColors;
    final colCount = block.columns.length;

    final columnWidths = <int, TableColumnWidth>{
      for (var i = 0; i < colCount; i++)
        i: i == 0
            ? const FlexColumnWidth()
            : isNumericKind(block.columns[i].kind) || block.columns[i].kind == ColumnKind.ngay
                ? const IntrinsicColumnWidth()
                : const MinColumnWidth(IntrinsicColumnWidth(), FractionColumnWidth(0.35)),
      colCount: const FixedColumnWidth(40),
    };

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.borderDefault),
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(VRadius.card - 1),
        child: Theme(
          data: Theme.of(context).copyWith(hoverColor: c.surfaceBrand),
          child: Material(
          color: c.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (block.title.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: VSpacing.md,
                    vertical: VSpacing.cozy,
                  ),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: c.borderDefault)),
                  ),
                  child: VText(block.title, variant: VTextVariant.headingH4),
                ),
              Table(
                columnWidths: columnWidths,
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  material.TableRow(
                    decoration: BoxDecoration(
                      color: c.surfaceHover,
                      border: Border(bottom: BorderSide(color: c.borderDefault)),
                    ),
                    children: [
                      for (var i = 0; i < colCount; i++)
                        Padding(
                          // +1 đáy: gạch dưới của TableRow vẽ đè, không chiếm chỗ như CSS.
                          padding: const EdgeInsets.fromLTRB(
                            VSpacing.md,
                            VSpacing.sm,
                            VSpacing.md,
                            VSpacing.sm + 1,
                          ),
                          child: Text(
                            block.columns[i].name,
                            textAlign: isNumericKind(block.columns[i].kind)
                                ? TextAlign.right
                                : TextAlign.left,
                            style: VTypography.caption.copyWith(
                              color: c.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      const SizedBox.shrink(),
                    ],
                  ),
                  for (var r = 0; r < block.rows.length; r++)
                    _buildRow(context, block.rows[r], isLast: r == block.rows.length - 1),
                ],
              ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  material.TableRow _buildRow(
    BuildContext context,
    data.TableRow row, {
    required bool isLast,
  }) {
    final c = context.vColors;
    final location = _location(row);
    final open = location != null;
    final colCount = block.columns.length;

    Widget wrapCell(int index, Widget child) {
      if (!open) return child;
      final tap = TableRowInkWell(
        onTap: () => context.push(location),
        child: child,
      );
      return index == 0 ? tap : ExcludeFocus(child: tap);
    }

    return material.TableRow(
      decoration: isLast
          ? null
          : BoxDecoration(border: Border(bottom: BorderSide(color: c.borderDefault))),
      children: [
        for (var i = 0; i < colCount; i++)
          wrapCell(
            i,
            Padding(
              padding: EdgeInsets.fromLTRB(
                VSpacing.md,
                VSpacing.cozy,
                VSpacing.md,
                isLast ? VSpacing.cozy : VSpacing.cozy + 1,
              ),
              child: Text(
                formatAssistantCell(block.columns[i].kind, row.cells[block.columns[i].key]),
                textAlign:
                    isNumericKind(block.columns[i].kind) ? TextAlign.right : TextAlign.left,
                softWrap: block.columns[i].kind == ColumnKind.chu || i == 0,
                style: VTypography.bodyDefault.copyWith(
                  color: i == 0 && open ? c.textBrand : c.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        wrapCell(
          colCount,
          Padding(
            padding: const EdgeInsets.only(right: VSpacing.cozy, top: VSpacing.cozy, bottom: VSpacing.cozy),
            child: Align(
              alignment: Alignment.centerRight,
              child: open
                  ? VIcon(icon: VIcons.chevronRight, size: 16, color: c.textMuted)
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }
}
