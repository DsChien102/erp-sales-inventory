import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_list_state.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_list_view.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_rules.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_blocks.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Tab Kiểm kê web ≥ 1024 (Q5–Q6 — `webStocktakeListPage`, `stocktake-web.js:11-45`).
/// Chiếm hết chiều cao khung cho: chỉ các dòng phiên cuộn.
class StocktakeListWide extends StatelessWidget {
  const StocktakeListWide({
    super.key,
    required this.state,
    required this.searchController,
    required this.searchFocusNode,
    required this.onQueryChanged,
    required this.onClearQuery,
    required this.onOpen,
    required this.onCreate,
    required this.onRetry,
    this.now,
  });

  final StocktakeListState state;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearQuery;
  final ValueChanged<StocktakeListRow> onOpen;
  final VoidCallback onCreate;
  final VoidCallback onRetry;
  final DateTime? now;

  bool _isEditingText() {
    final focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext == null) return false;
    if (focusContext.widget is EditableText) return true;
    return focusContext.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    if (state.status == StocktakeListStatus.ready && state.all.isEmpty) {
      return WarehouseStartCard(
        icon: VIcons.checkList,
        iconBg: colors.surfaceBrand,
        iconColor: colors.primary,
        title: 'Chưa có phiên kiểm kê',
        description: 'Tạo phiên để đếm toàn kho hoặc một nhóm hàng.',
        actionLabel: 'Tạo phiên kiểm kê',
        actionIcon: VIcons.add,
        actionVariant: VButtonVariant.primary,
        onAction: onCreate,
      );
    }

    if (state.status == StocktakeListStatus.loadError && state.all.isEmpty) {
      final desc = state.errorIsNetwork
          ? 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.'
          : (state.errorMessage ?? 'Đã có lỗi xảy ra. Vui lòng thử lại.');
      return WarehouseStartCard(
        icon: VIcons.error,
        iconBg: colors.dangerBg,
        iconColor: colors.danger,
        title: 'Không tải được danh sách kiểm kê',
        description: desc,
        actionLabel: 'Thử lại',
        actionVariant: VButtonVariant.secondary,
        onAction: onRetry,
      );
    }

    final hasQuery = state.query.trim().isNotEmpty;
    final groups = stocktakeGroups(state.visible);
    final last = groups.closed.lastOrNull ?? groups.open.lastOrNull;
    final refNow = now ?? DateTime.now();

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.slash): () {
          if (!_isEditingText()) {
            searchFocusNode.requestFocus();
          }
        },
      },
      child: Focus(
        child: WarehouseWebCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ), // t7.css:1058
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    WarehouseWebSearchField(
                      fieldKey: const Key('stocktake_search_field'),
                      controller: searchController,
                      focusNode: searchFocusNode,
                      width: 360, // t7.css:1088
                      hint: 'Tìm theo mã phiên, phạm vi, người đếm',
                      onChanged: onQueryChanged,
                      onClear: onClearQuery,
                    ),
                    const SizedBox(width: 16), // t7.css:1058
                    VButton(
                      label: 'Tạo phiên kiểm kê',
                      leading: VIcons.add,
                      variant: VButtonVariant.primary,
                      onPressed: onCreate,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = _TableCols.forWidth(constraints.maxWidth);
                    if (state.status == StocktakeListStatus.loading) {
                      return Column(
                        children: [
                          _TableHeader(cols: cols),
                          Expanded(
                            child: SingleChildScrollView(
                              child: _LoadingSkeletonRows(
                                key: const Key('stocktake_loading_skeleton'),
                                cols: cols,
                              ),
                            ),
                          ),
                        ],
                      );
                    }
                    if (state.visible.isEmpty) {
                      return SingleChildScrollView(
                        child: WarehouseNoResult(
                          title: 'Không tìm thấy phiên kiểm kê',
                          description: 'Thử từ khóa khác.',
                          actionLabel: 'Xóa tìm kiếm',
                          onReset: onClearQuery,
                        ),
                      );
                    }
                    Widget rowOf(StocktakeListRow row) => _StocktakeTableRow(
                      row: row,
                      now: refNow,
                      cols: cols,
                      divider: !identical(row, last),
                      onOpen: () => onOpen(row),
                    );
                    return Column(
                      children: [
                        _TableHeader(cols: cols),
                        Expanded(
                          child: ListView(
                            // Đổi từ khoá thì danh sách về lại đầu.
                            key: ValueKey(state.query),
                            padding: EdgeInsets.zero,
                            children: [
                              if (groups.open.isNotEmpty) ...[
                                _GroupHeader(
                                  label: 'CẦN LÀM',
                                  count: groups.open.length,
                                ),
                                for (final row in groups.open) rowOf(row),
                              ],
                              if (groups.closed.isNotEmpty) ...[
                                _GroupHeader(
                                  label: 'ĐÃ KẾT THÚC',
                                  count: groups.closed.length,
                                ),
                                for (final row in groups.closed) rowOf(row),
                              ],
                            ],
                          ),
                        ),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ), // t7.css:628
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: colors.borderDefault),
                            ),
                          ),
                          child: Text(
                            hasQuery
                                ? 'Hiển thị ${state.visible.length} / ${state.all.length} phiên'
                                : 'Phiên đã kết thúc giữ 30 ngày gần nhất',
                            style: VTypography.bodySmall.copyWith(
                              fontSize: 13,
                              height: 18 / 13, // t7.css:628
                              fontWeight: FontWeight.w400,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TableCols {
  const _TableCols({
    required this.code,
    required this.counter,
    required this.progress,
    required this.opened,
    required this.status,
    required this.action,
    required this.barWidth,
  });

  factory _TableCols.forWidth(double maxWidth) {
    if (maxWidth < 880) {
      return const _TableCols(
        code: 112,
        counter: 92,
        progress: 140,
        opened: 96,
        status: 90,
        action: 118,
        barWidth: 56,
      );
    }
    return const _TableCols(
      code: 136,
      counter: 120,
      progress: 176,
      opened: 126,
      status: 112,
      action: 150,
      barWidth: 96,
    );
  }

  final double code;
  final double counter;
  final double progress;
  final double opened;
  final double status;
  final double action;
  final double barWidth;

  List<double?> get asList => [
    code,
    null,
    counter,
    progress,
    opened,
    status,
    action,
  ];
}

class _TableHeader extends StatelessWidget {
  const _TableHeader({required this.cols});

  final _TableCols cols;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final style = VTypography.caption.copyWith(
      fontSize: 12,
      height: 18 / 12, // t7.css:611
      fontWeight: FontWeight.w700,
      color: colors.textSecondary,
    );

    return Container(
      height: 40, // t7.css:611
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(
          top: BorderSide(color: colors.borderDefault),
          bottom: BorderSide(color: colors.borderDefault),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: cols.code,
            child: Padding(
              padding: const EdgeInsets.only(left: 16, right: 12), // t7.css:1089
              child: Text('Phiên', style: style),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Phạm vi', style: style),
            ),
          ),
          SizedBox(
            width: cols.counter,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Người đếm', style: style),
            ),
          ),
          SizedBox(
            width: cols.progress,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Tiến độ / Kết quả', style: style),
            ),
          ),
          SizedBox(
            width: cols.opened,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Mở lúc', style: style),
            ),
          ),
          SizedBox(
            width: cols.status,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Tình trạng', style: style),
            ),
          ),
          SizedBox(width: cols.action),
        ],
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final style = VTypography.caption.copyWith(
      fontSize: 12,
      height: 18 / 12, // t7.css:1097
      fontWeight: FontWeight.w700,
      color: colors.textSecondary,
    );

    return Container(
      height: 36, // t7.css:1097
      padding: const EdgeInsets.symmetric(horizontal: 16), // t7.css:1097
      decoration: BoxDecoration(
        color: colors.background, // t7.css:1097
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: style),
          const SizedBox(width: 4), // t7.css:1097
          Text('$count', style: style),
        ],
      ),
    );
  }
}

class _StocktakeTableRow extends StatefulWidget {
  const _StocktakeTableRow({
    required this.row,
    required this.now,
    required this.cols,
    required this.divider,
    required this.onOpen,
  });

  final StocktakeListRow row;
  final DateTime now;
  final _TableCols cols;
  final bool divider;
  final VoidCallback onOpen;

  @override
  State<_StocktakeTableRow> createState() => _StocktakeTableRowState();
}

class _StocktakeTableRowState extends State<_StocktakeTableRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final row = widget.row;
    final badge = stocktakeStatusBadge(row.status);
    final action = stocktakeRowAction(row.status);
    final webResult = stocktakeWebResult(row);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        key: Key('stocktake_row_${row.id}'),
        onTap: widget.onOpen,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: _hovered ? colors.background : colors.surface,
            border: widget.divider
                ? Border(bottom: BorderSide(color: colors.borderDefault))
                : null,
          ),
          child: Row(
            children: [
              SizedBox(
                width: widget.cols.code,
                child: Padding(
                  padding: const EdgeInsets.only(left: 16, right: 12), // t7.css:1089
                  child: Text(
                    row.code,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.monoNumeric.copyWith(
                      fontSize: 14,
                      height: 20 / 14,
                      fontWeight: FontWeight.w600, // t7.css:1090
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    row.scopeLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 14,
                      height: 20 / 14,
                      fontWeight: FontWeight.w400,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: widget.cols.counter,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    row.counterName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 14,
                      height: 20 / 14,
                      fontWeight: FontWeight.w400,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: widget.cols.progress,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: webResult == null
                      ? Row(
                          children: [
                            Text(
                              '${row.countedCount}/${row.lineCount}',
                              style: VTypography.monoNumeric.copyWith(
                                fontSize: 14,
                                height: 20 / 14,
                                fontWeight: FontWeight.w400,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 8), // t7.css:1091
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999), // t7.css:1092
                              child: SizedBox(
                                width: widget.cols.barWidth, // t7.css:1099
                                height: 6, // t7.css:1092
                                child: ColoredBox(
                                  color: VColors.neutral200, // t7.css:1092
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: FractionallySizedBox(
                                      widthFactor: stocktakeProgress(row),
                                      heightFactor: 1,
                                      child: ColoredBox(
                                        color: colors.info, // t7.css:1093
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Text(
                          webResult.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.bodyDefault.copyWith(
                            fontSize: 14,
                            height: 20 / 14,
                            fontWeight: webResult.tone ==
                                    StocktakeResultTone.warning
                                ? FontWeight.w600 // t7.css:1094
                                : FontWeight.w400, // t7.css:1095
                            color: webResult.tone == StocktakeResultTone.warning
                                ? colors.warning // t7.css:1094
                                : colors.textSecondary, // t7.css:1095
                          ),
                        ),
                ),
              ),
              SizedBox(
                width: widget.cols.opened,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    stocktakeOpenedLabel(row.openedAt, now: widget.now),
                    maxLines: 1,
                    style: VTypography.monoNumeric.copyWith(
                      fontSize: 14,
                      height: 20 / 14,
                      fontWeight: FontWeight.w400,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: widget.cols.status,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: VBadge(label: badge.$1, tone: badge.$2),
                  ),
                ),
              ),
              SizedBox(
                width: widget.cols.action,
                child: Padding(
                  padding: const EdgeInsets.only(left: 12, right: 16), // t7.css:1098
                  child: Align(
                    alignment: Alignment.centerRight,
                    // Nút 36 (controlHeightSmall) không đệm vùng chạm 48 của
                    // Material: dòng = 12 + 36 + 12 như ảnh (t7.css:1098).
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: VButton(
                        key: Key('stocktake_action_${row.id}'),
                        label: action.label,
                        variant: action.primaryLike
                            ? VButtonVariant.secondary
                            : VButtonVariant.tertiary,
                        size: VButtonSize.small,
                        onPressed: widget.onOpen,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingSkeletonRows extends StatelessWidget {
  const _LoadingSkeletonRows({super.key, required this.cols});

  final _TableCols cols;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    const widths = [110.0, 120.0, 90.0, 80.0, 80.0, 70.0, 90.0];
    final colWidths = cols.asList;

    return Column(
      children: [
        for (var r = 0; r < 5; r++)
          Container(
            height: 56,
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.borderDefault)),
            ),
            child: Row(
              children: [
                for (var c = 0; c < widths.length; c++)
                  if (colWidths[c] == null)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _SkeletonBar(width: widths[c]),
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      width: colWidths[c],
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: c == 0 ? 16 : 12,
                          right: c == widths.length - 1 ? 16 : 12,
                        ),
                        child: Align(
                          alignment: c == widths.length - 1
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: _SkeletonBar(width: widths[c]),
                        ),
                      ),
                    ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 14,
      decoration: BoxDecoration(
        color: VColors.neutral150,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
