import 'dart:math' as math;

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_count_state.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_recount_cubit.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_recount_state.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_recount_view.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_rules.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_segmented.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_blocks.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_decimal_formatter.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_flow_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_text_link.dart';
import 'package:erp/features/inventory/presentation/patterns/widest_label.dart';
import 'package:erp/features/inventory/presentation/stocktake/widgets/stocktake_chip.dart';
import 'package:flutter/material.dart';

/// SCR-045 Chênh lệch và đếm lại — bản web (≥ 1024) (Q13, D3 — `stocktake-recount-web.js`, `t7.css:1343-1348`).
class StocktakeRecountWide extends StatelessWidget {
  const StocktakeRecountWide({
    super.key,
    required this.state,
    required this.cubit,
    required this.controllerFor,
    required this.focusNodeFor,
    required this.onBackToList,
    required this.onReload,
    required this.onSubmit,
    required this.onCancel,
    required this.onKeepFirst,
    required this.onNextFocus,
  });

  final StocktakeRecountState state;
  final StocktakeRecountCubit cubit;
  final TextEditingController Function(String lineId) controllerFor;
  final FocusNode Function(String lineId) focusNodeFor;
  final VoidCallback onBackToList;
  final VoidCallback onReload;
  final VoidCallback onSubmit;
  final VoidCallback onCancel;
  final ValueChanged<StocktakeLine> onKeepFirst;
  final ValueChanged<String> onNextFocus;

  static const _steps = ['Tạo phiên', 'Đếm mù', 'Đếm lại', 'Ghi nhận'];

  @override
  Widget build(BuildContext context) {
    final session = state.session;
    final title = session == null ? 'Đếm lại' : 'Đếm lại · ${session.code}';
    final hasStateChange = state.stateChangeKind != null;

    Widget body;
    Widget footer;

    if (state.status == StocktakeRecountStatus.loading) {
      body = _buildLoading(context);
      footer = InventoryFlowFooter(
        actions: [
          VButton(label: 'Ghi nhận điều chỉnh', onPressed: null),
        ],
      );
    } else if (state.status == StocktakeRecountStatus.loadError ||
        session == null) {
      body = WarehouseWebCard(
        child: ReceiptCenterMessage(
          icon: VIcons.error,
          danger: true,
          title: 'Không tải được phiên kiểm kê',
          message: 'Kiểm tra kết nối rồi thử lại.',
          action: VButton(
            label: 'Thử lại',
            variant: VButtonVariant.secondary,
            onPressed: onReload,
          ),
        ),
      );
      footer = const InventoryFlowFooter(actions: []);
    } else if (hasStateChange) {
      final isLockLost =
          state.stateChangeKind == StocktakeStateChangeKind.lockLost;
      body = WarehouseWebCard(
        child: ReceiptCenterMessage(
          icon: isLockLost ? VIcons.lock : VIcons.warning,
          danger: false,
          warn: true,
          title: isLockLost
              ? 'Phiên không còn hiệu lực'
              : 'Người khác vừa nộp phiên này',
          message: isLockLost
              ? 'Phiên đã bị hủy hoặc đã mở khóa. Số đã đếm vẫn được lưu.'
              : 'Tải lại để xem bước hiện hành của phiên.',
          action: VButton(
            label: isLockLost ? 'Về kiểm kê' : 'Tải lại',
            variant: VButtonVariant.secondary,
            onPressed: isLockLost ? onBackToList : onReload,
          ),
        ),
      );
      footer = const InventoryFlowFooter(actions: []);
    } else {
      final missing = state.missingCount;
      final isBusy = state.status == StocktakeRecountStatus.submitting;
      final blocker = recountBlocker(missing) ?? '';
      final warning = state.submitError != null
          ? stocktakeRecountSubmitError(
              network: state.submitErrorIsNetwork,
              message: state.submitError!,
            )
          : null;

      body = _buildReadyCard(context, session);
      footer = InventoryFlowFooter(
        leading: InventoryTextLink(
          label: 'Hủy phiên',
          danger: true,
          onTap: isBusy ? null : onCancel,
        ),
        reason: blocker,
        warning: warning,
        actions: [
          VButton(
            label: 'Ghi nhận điều chỉnh',
            isLoading: isBusy,
            onPressed: missing == 0 && !isBusy ? onSubmit : null,
          ),
        ],
      );
    }

    return InventoryFlowPage(
      crumb: 'Kho · Kiểm kê',
      onCrumb: onBackToList,
      title: title,
      headTrailing: const InventoryFlowSteps(labels: _steps, current: 2),
      width: null,
      body: body,
      footer: footer,
    );
  }

  Widget _buildLoading(BuildContext context) {
    final colors = context.vColors;
    return WarehouseWebCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: VSkeleton(width: 240, height: 32, borderRadius: 6),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: VSkeleton(width: 420, height: 40, borderRadius: 8),
            ),
          ),
          for (var i = 0; i < 4; i++)
            Container(
              height: 52,
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.borderDefault)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.centerLeft,
              child: const VSkeleton(
                width: double.infinity,
                height: 16,
                borderRadius: 4,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReadyCard(BuildContext context, StocktakeSession session) {
    final colors = context.vColors;
    final varCount = state.varianceLines.length;
    final matchCount = state.matchedLines.length;
    final totalCount = session.lines.length;
    final isMatchedOnly = state.filter == StocktakeRecountFilter.matched;
    final visible = state.visibleLines;

    final selectedIdx = switch (state.filter) {
      StocktakeRecountFilter.varianceOnly => 0,
      StocktakeRecountFilter.matched => 1,
      StocktakeRecountFilter.all => 2,
    };

    return WarehouseWebCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Đầu thẻ .t7cn1-h + .t7rq-sum (t7.css:1332, 1348)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$varCount',
                          key: const Key('recount_summary_var_count'),
                          style: VTypography.headingH2.copyWith(
                            fontSize: 24,
                            height: 1.55, // shared/components.css:256
                            fontWeight: FontWeight.w700,
                            fontFamily: VTypography.monoFontFamily,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: colors.warning, // t7.css:1348
                          ),
                        ),
                        const SizedBox(width: 4), // t7.css:1348
                        Text(
                          'mặt hàng lệch',
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13,
                            height: 1.55, // shared/components.css:256
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 24), // t7.css:1348
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$matchCount',
                          style: VTypography.headingH2.copyWith(
                            fontSize: 24,
                            height: 1.55, // shared/components.css:256
                            fontWeight: FontWeight.w700,
                            fontFamily: VTypography.monoFontFamily,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'khớp sổ',
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13,
                            height: 1.55, // shared/components.css:256
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(width: 24),
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      VIcon(
                        icon: VIcons.info,
                        size: 16,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Kết quả lần đếm đầu được giữ nguyên trong lịch sử.',
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13,
                            height: 1.55, // shared/components.css:256
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Hàng công cụ .t7k-tool
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                WarehouseSegmented(
                  items: [
                    WarehouseSegment(label: 'Cần đếm lại', count: varCount),
                    WarehouseSegment(label: 'Khớp', count: matchCount),
                    WarehouseSegment(label: 'Tất cả', count: totalCount),
                  ],
                  selected: selectedIdx,
                  onSelected: (idx) {
                    const filters = [
                      StocktakeRecountFilter.varianceOnly,
                      StocktakeRecountFilter.matched,
                      StocktakeRecountFilter.all,
                    ];
                    cubit.setFilter(filters[idx]);
                  },
                ),
                if (!isMatchedOnly)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: colors.borderDefault),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Enter',
                          style: VTypography.caption.copyWith(
                            fontSize: 12,
                            height: 1.55, // shared/components.css:256
                            fontWeight: FontWeight.w600,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      Text(
                        ' sang dòng tiếp',
                        style: VTypography.caption.copyWith(
                          fontSize: 12,
                          height: 1.55, // shared/components.css:256
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          // Bảng cuộn ngang dưới 1280 (D3: tối thiểu 1054)
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = _RecountColumns.of(context, state.session?.lines ?? const []);
              final tableWidth = math.max(constraints.maxWidth, cols.minTableWidth);
              return SingleChildScrollView(
                key: const Key('recount_wide_hscroll'),
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: tableWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildTableHeader(
                        context,
                        cols: cols,
                        isMatchedOnly: isMatchedOnly,
                      ),
                      for (final line in visible)
                        _RecountTableRow(
                          key: ValueKey(line.lineId),
                          cols: cols,
                          line: line,
                          inputText: state.inputs[line.lineId] ?? '',
                          selectedReason: state.reasons[line.lineId],
                          controller: controllerFor(line.lineId),
                          focusNode: focusNodeFor(line.lineId),
                          onChanged: (v) => cubit.setCount(line.lineId, v),
                          onSubmitted: () => onNextFocus(line.lineId),
                          onKeepFirst: () => onKeepFirst(line),
                          onSelectReason: (r) => cubit.setReason(line.lineId, r),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(
    BuildContext context, {
    required _RecountColumns cols,
    required bool isMatchedOnly,
  }) {
    final colors = context.vColors;
    final thStyle = VTypography.caption.copyWith(
      fontSize: 12,
      height: 18 / 12,
      fontWeight: FontWeight.w700,
      color: colors.textSecondary,
    );
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(
          top: BorderSide(color: colors.borderDefault),
          bottom: BorderSide(color: colors.borderDefault),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 20, right: 12), // t7.css:1344
              child: Text('Sản phẩm', style: thStyle),
            ),
          ),
          SizedBox(
            width: _RecountColumns._lot,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Lô', style: thStyle),
            ),
          ),
          SizedBox(
            width: cols.book,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Theo sổ', style: thStyle, textAlign: TextAlign.right),
            ),
          ),
          SizedBox(
            width: cols.first,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Đếm đầu', style: thStyle, textAlign: TextAlign.right),
            ),
          ),
          SizedBox(
            width: _RecountColumns._variance,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Chênh lệch', style: thStyle),
            ),
          ),
          SizedBox(
            width: cols.recount,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                isMatchedOnly ? '' : 'Đếm lại',
                style: thStyle,
                textAlign: TextAlign.right,
              ),
            ),
          ),
          SizedBox(
            width: cols.reason,
            child: Padding(
              padding: const EdgeInsets.only(left: 12, right: 20), // t7.css:1344
              child: Text(isMatchedOnly ? '' : 'Lý do', style: thStyle),
            ),
          ),
        ],
      ),
    );
  }
}

TextStyle _qtyStyle(VColorScheme colors) => VTypography.bodyDefault.copyWith(
  fontSize: 14,
  height: 20 / 14,
  fontWeight: FontWeight.w400,
  fontFamily: VTypography.monoFontFamily,
  fontFeatures: const [FontFeature.tabularFigures()],
  color: colors.textPrimary,
);

/// Bề rộng các cột số: đủ cho số dài nhất nằm trọn một dòng ("1200 cái", "Vẫn 1200").
/// Phần nới thêm lấy từ chỗ dư của cột Lý do trước, rồi mới tới cột Sản phẩm.
class _RecountColumns {
  const _RecountColumns({
    required this.book,
    required this.first,
    required this.recount,
    required this.reason,
  });

  factory _RecountColumns.of(BuildContext context, List<StocktakeLine> lines) {
    final colors = context.vColors;
    // Chữ số đơn cách rộng bằng nhau nên chỉ cần đo mỗi kiểu độ dài một lần.
    String shape(num? n, String uom) =>
        stocktakeQtyUom(n ?? 0, uom).replaceAll(RegExp(r'\d'), '0');
    final qtyStyle = _qtyStyle(colors);
    final book = math.max(
      81.0,
      24 + widestLabel(context, {for (final l in lines) shape(l.bookQty, l.uom)}, qtyStyle),
    );
    final first = math.max(
      101.0,
      24 + widestLabel(context, {for (final l in lines) shape(l.firstQty, l.uom)}, qtyStyle),
    );
    final recount = math.max(
      206.0,
      24 +
          _RecountNumberInput.width +
          _keepGap +
          widestLabel(
            context,
            {
              for (final l in lines)
                if (l.needsRecount) stocktakeKeepLabel(l, web: true),
            },
            InventoryTextLink.labelStyle(colors.textBrand),
          ),
    );
    final extra = (book - 81) + (first - 101) + (recount - 206);
    return _RecountColumns(
      book: book,
      first: first,
      recount: recount,
      reason: math.max(279 - extra, _reasonMin),
    );
  }

  static const _lot = 124.0;
  static const _variance = 137.0;
  static const _keepGap = 10.0; // t7.css:1347
  static const _productMin = 100.0;

  /// Vừa đủ ba chip Thất thoát / Hỏng / Hết hạn ở cỡ thật, gồm lề ô.
  static const _reasonMin = 260.0;

  final double book;
  final double first;
  final double recount;
  final double reason;

  /// Hẹp hơn mức này thì bảng cuộn ngang (D3: tối thiểu 1054).
  double get minTableWidth => math.max(
    1054.0,
    _productMin + _lot + book + first + _variance + recount + reason,
  );
}

class _RecountTableRow extends StatefulWidget {
  const _RecountTableRow({
    super.key,
    required this.cols,
    required this.line,
    required this.inputText,
    required this.selectedReason,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    required this.onKeepFirst,
    required this.onSelectReason,
  });

  final _RecountColumns cols;
  final StocktakeLine line;
  final String inputText;
  final StocktakeLossReason? selectedReason;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final VoidCallback onKeepFirst;
  final ValueChanged<StocktakeLossReason> onSelectReason;

  @override
  State<_RecountTableRow> createState() => _RecountTableRowState();
}

class _RecountTableRowState extends State<_RecountTableRow> {
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(covariant _RecountTableRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_onFocusChange);
      widget.focusNode.addListener(_onFocusChange);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    super.dispose();
  }

  void _onFocusChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final line = widget.line;
    final focused = widget.focusNode.hasFocus;
    final bg = focused
        ? colors.surfaceBrand
        : (_hovered ? colors.background : Colors.transparent);

    final mono14 = _qtyStyle(colors);

    final needsReason =
        line.needsRecount && stocktakeNeedsReason(line, widget.inputText);
    final activeReason = widget.selectedReason ?? defaultLossReason(line);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Container(
        key: Key('recount_row_${line.lineId}'),
        constraints: const BoxConstraints(minHeight: 52), // t7.css:1335
        padding: const EdgeInsets.symmetric(vertical: 8), // t7.css:610
        decoration: BoxDecoration(
          color: bg,
          border: Border(bottom: BorderSide(color: colors.borderDefault)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 20, right: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.productName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 14,
                        height: 1.55, // shared/components.css:256
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    if (line.productCode.trim().isNotEmpty)
                      Text(
                        line.productCode,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.caption.copyWith(
                          fontSize: 12,
                          height: 1.55, // shared/components.css:256
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: _RecountColumns._lot,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: line.lotCode != null
                    ? Text(line.lotCode!, style: mono14)
                    : Text(
                        'Không theo lô',
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 14,
                          height: 1.55, // shared/components.css:256
                          fontWeight: FontWeight.w400,
                          color: colors.textMuted,
                        ),
                      ),
              ),
            ),
            SizedBox(
              width: widget.cols.book,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  stocktakeQtyUom(line.bookQty ?? 0, line.uom),
                  style: mono14,
                  textAlign: TextAlign.right,
                ),
              ),
            ),
            SizedBox(
              width: widget.cols.first,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  stocktakeQtyUom(line.firstQty ?? 0, line.uom),
                  style: mono14,
                  textAlign: TextAlign.right,
                ),
              ),
            ),
            SizedBox(
              width: _RecountColumns._variance,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: line.needsRecount
                      ? VBadge(
                          label: varianceLabel(line.variance ?? 0, line.uom),
                          tone: VComponentTone.warning,
                          isSmall: true,
                        )
                      : const VBadge(
                          label: 'Khớp',
                          tone: VComponentTone.success,
                          isSmall: true,
                        ),
                ),
              ),
            ),
            SizedBox(
              width: widget.cols.recount,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: line.needsRecount
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _RecountNumberInput(
                            lineId: line.lineId,
                            uom: line.uom,
                            controller: widget.controller,
                            focusNode: widget.focusNode,
                            focused: focused,
                            onChanged: widget.onChanged,
                            onSubmitted: widget.onSubmitted,
                          ),
                          const SizedBox(width: _RecountColumns._keepGap),
                          Flexible(
                            child: InventoryTextLink(
                              label: stocktakeKeepLabel(line, web: true),
                              onTap: widget.onKeepFirst,
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ),
            SizedBox(
              width: widget.cols.reason,
              child: Padding(
                padding: const EdgeInsets.only(left: 12, right: 20),
                child: needsReason
                    ? Semantics(
                        inMutuallyExclusiveGroup: true,
                        label: 'Lý do',
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (var i = 0; i < StocktakeLossReason.values.length; i++) ...[
                                if (i > 0) const SizedBox(width: 4), // t7.css:1346
                                StocktakeChip(
                                  label: switch (StocktakeLossReason.values[i]) {
                                    StocktakeLossReason.loss => 'Thất thoát',
                                    StocktakeLossReason.damaged => 'Hỏng',
                                    StocktakeLossReason.expired => 'Hết hạn',
                                  },
                                  selected:
                                      activeReason == StocktakeLossReason.values[i],
                                  onTap: () => widget.onSelectReason(
                                    StocktakeLossReason.values[i],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecountNumberInput extends StatelessWidget {
  const _RecountNumberInput({
    required this.lineId,
    required this.uom,
    required this.controller,
    required this.focusNode,
    required this.focused,
    required this.onChanged,
    required this.onSubmitted,
  });

  static const width = 120.0; // t7.css:1345

  final String lineId;
  final String uom;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool focused;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      width: width,
      height: 36, // t7.css:1214
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(
          color: focused ? colors.primary : colors.borderInput,
        ),
        borderRadius: BorderRadius.circular(8),
        boxShadow: focused
            ? [
                BoxShadow(
                  color: colors.surfaceBrand,
                  spreadRadius: 3,
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: Key('recount_input_$lineId'),
              controller: controller,
              focusNode: focusNode,
              textAlign: TextAlign.right,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
              inputFormatters: const [InventoryDecimalInputFormatter()],
              onChanged: onChanged,
              onSubmitted: (_) => onSubmitted(),
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                height: 18 / 13,
                fontWeight: FontWeight.w400,
                fontFamily: VTypography.monoFontFamily,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: colors.textPrimary,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: '—',
                hintStyle: VTypography.bodySmall.copyWith(
                  fontSize: 13,
                  height: 18 / 13,
                  fontWeight: FontWeight.w400,
                  fontFamily: VTypography.monoFontFamily,
                  color: colors.textMuted,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            uom,
            style: VTypography.caption.copyWith(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
