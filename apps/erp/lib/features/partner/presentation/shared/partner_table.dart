import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PartnerTableColumn {
  const PartnerTableColumn(
    this.label, {
    this.width,
    this.hideBelow,
  });

  final String label;
  final double? width;
  final double? hideBelow;
}

class PartnerTableRow {
  const PartnerTableRow({
    required this.cells,
    required this.onTap,
    required this.semanticLabel,
    this.muted = false,
    this.key,
  });

  final List<Widget> cells;
  final VoidCallback onTap;
  final String semanticLabel;
  final bool muted;
  final Key? key;
}

/// Bảng web dùng chung (`.wp-card--table`, `.wp-table`): hàng đầu cố định, thân cuộn dọc,
/// ẩn cột theo `hideBelow`, trạng thái đang tải xương, chân bảng.
class PartnerTable extends StatelessWidget {
  const PartnerTable({
    super.key,
    required this.columns,
    required this.rows,
    this.footer,
    this.loadingRows = 0,
    this.trailingSkeletonRows = 0,
    this.controller,
    this.semanticLabel,
    this.shrinkWrap = false,
    this.framed = true,
  });

  final List<PartnerTableColumn> columns;
  final List<PartnerTableRow> rows;
  final Widget? footer;
  final int loadingRows;
  final int trailingSkeletonRows;
  final ScrollController? controller;
  final String? semanticLabel;

  /// `true`: bảng cao vừa đủ số dòng (tối đa chiều cao được cấp) thay vì lấp đầy.
  final bool shrinkWrap;

  /// `false`: bảng nằm trong thẻ có sẵn viền (danh sách KH & NCC).
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Semantics(
      label: semanticLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          // Nằm trong thẻ: không tô nền để khỏi đè viền thẻ.
          color: framed ? colors.surface : null,
          border: framed ? Border.all(color: colors.borderStrong) : null,
          borderRadius: framed ? BorderRadius.circular(VRadius.card) : null,
        ),
        child: ClipRRect(
          borderRadius: framed ? BorderRadius.circular(VRadius.card) : BorderRadius.zero,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxWidth = constraints.maxWidth;
              final visibleIndices = <int>[
                for (var i = 0; i < columns.length; i++)
                  if (columns[i].hideBelow == null || maxWidth >= columns[i].hideBelow!) i,
              ];

              return Column(
                mainAxisSize: shrinkWrap ? MainAxisSize.min : MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TableHeader(
                    columns: [for (final i in visibleIndices) columns[i]],
                  ),
                  Flexible(
                    fit: shrinkWrap ? FlexFit.loose : FlexFit.tight,
                    child: loadingRows > 0
                        ? VSkeletonScope(
                            child: ListView.builder(
                              controller: controller,
                              shrinkWrap: shrinkWrap,
                              itemCount: loadingRows,
                              itemBuilder: (context, _) => _TableSkeletonRow(
                                columns: [for (final i in visibleIndices) columns[i]],
                              ),
                            ),
                          )
                        : ListView.builder(
                            controller: controller,
                            shrinkWrap: shrinkWrap,
                            itemCount: rows.length + trailingSkeletonRows,
                            itemBuilder: (context, index) {
                              if (index >= rows.length) {
                                return _TableSkeletonRow(
                                  columns: [for (final i in visibleIndices) columns[i]],
                                );
                              }
                              final row = rows[index];
                              return _TableDataRow(
                                row: row,
                                visibleIndices: visibleIndices,
                                columns: columns,
                              );
                            },
                          ),
                  ),
                  if (footer != null)
                    Container(
                      height: 44, // list-web.css:75
                      padding: const EdgeInsets.symmetric(horizontal: VSpacing.space4),
                      alignment: Alignment.centerLeft,
                      decoration: framed
                          ? null
                          : BoxDecoration(
                              border: Border(top: BorderSide(color: colors.borderDefault)),
                            ),
                      child: footer,
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader({required this.columns});

  final List<PartnerTableColumn> columns;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Container(
      height: 40, // list-web.css:61
      decoration: BoxDecoration(
        color: VColors.neutral50,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          for (final col in columns)
            _cellBox(
              width: col.width,
              child: Text(
                col.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 18 / 12,
                  color: colors.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TableDataRow extends StatefulWidget {
  const _TableDataRow({
    required this.row,
    required this.visibleIndices,
    required this.columns,
  });

  final PartnerTableRow row;
  final List<int> visibleIndices;
  final List<PartnerTableColumn> columns;

  @override
  State<_TableDataRow> createState() => _TableDataRowState();
}

class _TableDataRowState extends State<_TableDataRow> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Semantics(
      button: true,
      label: widget.row.semanticLabel,
      excludeSemantics: true,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.enter): widget.row.onTap,
        },
        child: InkWell(
          key: widget.row.key,
          onTap: widget.row.onTap,
          onFocusChange: (f) => setState(() => _focused = f),
          hoverColor: VColors.neutral50,
          child: Container(
            height: 56, // list-web.css:62
            decoration: BoxDecoration(
              border: _focused
                  ? Border.all(color: colors.focusRing, width: 2)
                  : Border(bottom: BorderSide(color: colors.borderDefault)),
            ),
            child: Row(
              children: [
                for (final i in widget.visibleIndices)
                  _cellBox(
                    width: widget.columns[i].width,
                    child: DefaultTextStyle.merge(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      child: widget.row.cells[i],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TableSkeletonRow extends StatelessWidget {
  const _TableSkeletonRow({required this.columns});

  final List<PartnerTableColumn> columns;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Container(
      height: 56,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < columns.length; i++)
            _cellBox(
              width: columns[i].width,
              child: i == 0
                  ? Row(
                      children: [
                        VSkeleton.circle(size: 32, color: VColors.neutral200),
                        const SizedBox(width: VSpacing.space3),
                        Expanded(
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: 0.46,
                            child: VSkeleton(
                              height: 12,
                              borderRadius: VRadius.r4,
                              color: VColors.neutral200,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: 0.45,
                        child: VSkeleton(
                          height: 12,
                          borderRadius: VRadius.r4,
                          color: VColors.neutral200,
                        ),
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}

Widget _cellBox({required double? width, required Widget child}) {
  final padded = Padding(
    padding: const EdgeInsets.symmetric(horizontal: VSpacing.space4),
    child: child,
  );
  if (width != null) {
    return SizedBox(width: width, child: padded);
  }
  return Expanded(child: padded);
}
