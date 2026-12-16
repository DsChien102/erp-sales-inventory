import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_count_cubit.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_count_state.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_count_view.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_mobile_blocks.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dashed_border.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_decimal_formatter.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_compact_segmented.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_more_menu.dart';
import 'package:flutter/material.dart';

/// SCR-044 Đếm mù — bản iPhone (< 1024) (Q9 — `stocktake.js:187-221`, `t7.css:1931-1966`).
class StocktakeCountNarrow extends StatefulWidget {
  const StocktakeCountNarrow({
    super.key,
    required this.state,
    required this.cubit,
    required this.searchController,
    required this.searchFocusNode,
    required this.controllerFor,
    required this.focusNodeFor,
    required this.onBackToList,
    required this.onReload,
    required this.onSubmit,
    required this.onCancel,
    required this.onOpenUnexpectedSheet,
    required this.onNextFocus,
  });

  final StocktakeCountState state;
  final StocktakeCountCubit cubit;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final TextEditingController Function(String lineId) controllerFor;
  final FocusNode Function(String lineId) focusNodeFor;
  final VoidCallback onBackToList;
  final VoidCallback onReload;
  final VoidCallback onSubmit;
  final VoidCallback onCancel;
  final VoidCallback onOpenUnexpectedSheet;
  final ValueChanged<String> onNextFocus;

  @override
  State<StocktakeCountNarrow> createState() => _StocktakeCountNarrowState();
}

class _StocktakeCountNarrowState extends State<StocktakeCountNarrow> {
  bool _searchFocused = false;

  @override
  void initState() {
    super.initState();
    widget.searchFocusNode.addListener(_onSearchFocus);
  }

  @override
  void didUpdateWidget(covariant StocktakeCountNarrow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchFocusNode != widget.searchFocusNode) {
      oldWidget.searchFocusNode.removeListener(_onSearchFocus);
      widget.searchFocusNode.addListener(_onSearchFocus);
    }
  }

  @override
  void dispose() {
    widget.searchFocusNode.removeListener(_onSearchFocus);
    super.dispose();
  }

  void _onSearchFocus() {
    if (mounted) {
      setState(() => _searchFocused = widget.searchFocusNode.hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final state = widget.state;
    final session = state.session;
    final hasStateChange = state.stateChangeKind != null;

    Widget backButton() => IconButton(
      tooltip: 'Quay lại',
      onPressed: widget.onBackToList,
      icon: VIcon(
        icon: VIcons.arrowLeft,
        size: 20,
        color: colors.textPrimary,
      ),
    );

    if (state.status == StocktakeCountStatus.loading) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(title: 'Đếm mù', leading: backButton()),
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: InventoryLoading(
            blocks: [
              InventorySkeletonBlock.text,
              InventorySkeletonBlock.search,
              InventorySkeletonBlock.row,
              InventorySkeletonBlock.row,
            ],
          ),
        ),
      );
    }

    if (state.status == StocktakeCountStatus.loadError || session == null) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(title: 'Đếm mù', leading: backButton()),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: InventoryEmpty(
              title: 'Không tải được phiên kiểm kê',
              description: 'Kiểm tra kết nối rồi thử lại.',
              actionLabel: 'Thử lại',
              onAction: widget.onReload,
            ),
          ),
        ),
      );
    }

    if (hasStateChange) {
      final isLockLost =
          state.stateChangeKind == StocktakeStateChangeKind.lockLost;
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(
          title: 'Đếm mù',
          subtitle:
              '${session.code} · ${session.scopeLabel} · ${session.counterName}', // stocktake.js:216
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: InventoryStale(
            title: isLockLost
                ? 'Phiên không còn hiệu lực'
                : 'Người khác vừa nộp phiên này',
            description: isLockLost
                ? 'Phiên đã bị hủy. Số đã đếm vẫn được lưu.'
                : 'Tải lại để xem bước hiện hành của phiên.',
            actionLabel: isLockLost ? 'Về kiểm kê' : 'Tải lại',
            onAction: isLockLost ? widget.onBackToList : widget.onReload,
          ),
        ),
      );
    }

    final counted = state.countedCount;
    final total = state.totalCount;
    final missing = state.uncountedCount;
    final isBusy = state.status == StocktakeCountStatus.submitting;
    final progress = total > 0 ? (counted / total).clamp(0.0, 1.0) : 0.0;
    final visible = state.visibleLines;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: VAppBar(
        title: 'Đếm mù',
        subtitle: stocktakeCountMobileSubtitle(session),
        leading: backButton(),
        actions: [
          InventoryMoreMenu(
            label: 'Hủy phiên',
            enabled: !isBusy,
            onSelected: widget.onCancel,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Dải trắng cố định .t7bcm-tools (t7.css:1932-1944)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(bottom: BorderSide(color: colors.borderDefault)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  label: 'Đã đếm',
                  value: '$counted/$total',
                  child: Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3), // t7.css:1935
                          child: Container(
                            height: 6,
                            color: VColors.neutral150, // t7.css:1935
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: progress,
                              child: Container(
                                height: 6,
                                color: colors.primary, // t7.css:1936
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10), // t7.css:1933
                      Text(
                        '$counted/$total',
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          height: 18 / 13, // t7.css:1934
                          fontWeight: FontWeight.w700,
                          fontFamily: VTypography.monoFontFamily,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10), // t7.css:1932
                _buildSearchField(colors),
                const SizedBox(height: 10), // t7.css:1932
                InventoryCompactSegmented<StocktakeCountFilter>(
                  items: [
                    (StocktakeCountFilter.todo, 'Chưa đếm', missing),
                    (StocktakeCountFilter.done, 'Đã đếm', counted),
                    (StocktakeCountFilter.all, 'Tất cả', total),
                  ],
                  selected: state.filter,
                  onChanged: widget.cubit.setFilter,
                ),
              ],
            ),
          ),

          // Vùng cuộn .t7bcm-scroll (t7.css:1945-1964)
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), // t7.css:1945
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 10), // t7.css:1946
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      VIcon(
                        icon: VIcons.visibility,
                        size: 16, // t7.css:1947
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: 8), // t7.css:1946
                      Expanded(
                        child: Text(
                          'Đếm mù: số theo sổ chỉ hiện sau khi nộp lần đếm đầu.',
                          style: VTypography.caption.copyWith(
                            fontSize: 12,
                            height: 16 / 12, // t7.css:1946
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (visible.isEmpty)
                  _buildEmptyList(colors, state)
                else
                  _buildGroup(colors, visible),
                const SizedBox(height: 12), // t7.css:1959
                _buildAddButton(colors, isBusy),
              ],
            ),
          ),

          // Thanh đáy .t7bcm-bottom (t7.css:1965-1966)
          ReceiptBottomBar(
            children: [
              if (state.submitError != null) ...[
                VBanner(
                  tone: VComponentTone.warning,
                  title: stocktakeCountSubmitError(
                    network: state.submitErrorIsNetwork,
                    message: state.submitError!,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (missing > 0) ...[
                Text(
                  'Còn $missing mặt hàng chưa đếm',
                  textAlign: TextAlign.center,
                  style: VTypography.caption.copyWith(
                    fontSize: 12,
                    height: 16 / 12, // t7.css:1966
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              VButton(
                label: 'Nộp kết quả đếm',
                fullWidth: true,
                isLoading: isBusy,
                onPressed: missing == 0 && !isBusy ? widget.onSubmit : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(VColorScheme colors) {
    return Container(
      height: 40, // t7.css:1937
      padding: const EdgeInsets.fromLTRB(12, 0, 4, 0),
      decoration: BoxDecoration(
        color: _searchFocused ? colors.surface : VColors.neutral150, // t7.css:1937-1938
        border: Border.all(
          color: _searchFocused ? colors.primary : Colors.transparent,
        ),
        borderRadius: BorderRadius.circular(10), // t7.css:1937
      ),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: widget.searchController,
        builder: (context, value, _) {
          return Row(
            children: [
              VIcon(
                icon: VIcons.search,
                size: 18, // t7.css:1937
                color: colors.textSecondary,
              ),
              const SizedBox(width: 8), // t7.css:1937
              Expanded(
                child: TextField(
                  controller: widget.searchController,
                  focusNode: widget.searchFocusNode,
                  onChanged: widget.cubit.setQuery,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14,
                    height: 20 / 14, // t7.css:1939
                    fontWeight: FontWeight.w500,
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
                    hintText: 'Tìm hoặc quét sản phẩm trong phạm vi',
                    hintStyle: VTypography.bodyDefault.copyWith(
                      fontSize: 14,
                      height: 20 / 14,
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
              if (value.text.isNotEmpty)
                SizedBox(
                  width: 32, // t7.css:1940
                  height: 32,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    tooltip: 'Xoá',
                    onPressed: () {
                      widget.searchController.clear();
                      widget.cubit.setQuery('');
                    },
                    icon: VIcon(
                      icon: VIcons.close,
                      size: 16, // t7.css:1940
                      color: colors.textSecondary,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyList(VColorScheme colors, StocktakeCountState state) {
    final isAllDone =
        state.filter == StocktakeCountFilter.todo && state.query.trim().isEmpty;

    if (isAllDone) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32), // t7.css:1961
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.borderDefault),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            VIcon(
              icon: VIcons.success,
              size: 32, // t7.css:1961
              color: colors.success,
            ),
            const SizedBox(height: 4),
            Text(
              'Đã đếm hết ${state.totalCount} mặt hàng',
              textAlign: TextAlign.center,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 15,
                height: 20 / 15, // t7.css:1962
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Kiểm lại ở "Đã đếm" rồi nộp kết quả.',
              textAlign: TextAlign.center,
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                height: 18 / 13, // t7.css:1963
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return const Padding(
      padding: EdgeInsets.only(top: 32), // t7.css:1964
      child: InventoryEmpty(
        title: 'Không tìm thấy sản phẩm',
        description: 'Thử mã, tên hoặc bộ lọc khác.',
      ),
    );
  }

  Widget _buildGroup(VColorScheme colors, List<StocktakeLine> visible) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12), // t7.css:1948
        border: Border.all(color: colors.borderDefault),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Material(
          color: colors.surface,
          child: Column(
            children: [
              for (var i = 0; i < visible.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 16, // t7.css:1950
                    color: colors.borderDefault,
                  ),
                _MobileCountRow(
                  line: visible[i],
                  controller: widget.controllerFor(visible[i].lineId),
                  focusNode: widget.focusNodeFor(visible[i].lineId),
                  onChanged: (v) =>
                      widget.cubit.setCount(visible[i].lineId, v),
                  onSubmitted: () => widget.onNextFocus(visible[i].lineId),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddButton(VColorScheme colors, bool disabled) {
    return CustomPaint(
      painter: InventoryDashedBorderPainter(
        color: colors.borderStrong, // t7.css:1959
        radius: 12,
      ),
      child: InkWell(
        key: const Key('count_narrow_add_unexpected'),
        onTap: disabled ? null : widget.onOpenUnexpectedSheet,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12), // t7.css:1959
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 4,
            children: [
              VIcon(
                icon: VIcons.add,
                size: 16,
                color: colors.textBrand,
              ),
              Text(
                'Thêm hàng thực tế',
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13,
                  height: 18 / 13, // t7.css:1959
                  fontWeight: FontWeight.w600,
                  color: colors.textBrand,
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: Text(
                  'có trong kho nhưng ngoài danh sách',
                  textAlign: TextAlign.center,
                  style: VTypography.caption.copyWith(
                    fontSize: 12,
                    height: 16 / 12, // t7.css:1960
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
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

class _MobileCountRow extends StatefulWidget {
  const _MobileCountRow({
    required this.line,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
  });

  final StocktakeLine line;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  @override
  State<_MobileCountRow> createState() => _MobileCountRowState();
}

class _MobileCountRowState extends State<_MobileCountRow> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(covariant _MobileCountRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_onFocus);
      widget.focusNode.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocus);
    super.dispose();
  }

  void _onFocus() {
    if (mounted) setState(() => _focused = widget.focusNode.hasFocus);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final line = widget.line;
    final lotText = stocktakeLotText(line);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60), // t7.css:1949
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 10, 8), // t7.css:1949
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    line.productName,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 15,
                      height: 20 / 15, // t7.css:1952
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2), // t7.css:1951
                  Text.rich(
                    TextSpan(
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 18 / 13, // t7.css:1953
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                      children: [
                        TextSpan(text: lotText),
                        if (line.isExpired) ...[
                          const TextSpan(text: ' · '),
                          TextSpan(
                            text: 'Hết hạn',
                            style: TextStyle(
                              fontWeight: FontWeight.w600, // t7.css:1954
                              color: colors.danger,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (line.isUnexpected) ...[
                    const SizedBox(height: 2),
                    const VBadge(
                      label: 'Hàng thực tế',
                      tone: VComponentTone.info,
                      isSmall: true,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10), // t7.css:1949
            Semantics(
              label: 'Số đếm ${line.productName}',
              child: Container(
                key: Key('count_qty_box_${line.lineId}'),
                width: 112, // t7.css:1955
                height: 44, // t7.css:1955
                padding: EdgeInsets.symmetric(
                  horizontal: _focused ? 9 : 10, // t7.css:1955-1956
                ),
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border.all(
                    color: _focused ? colors.primary : colors.borderInput,
                    width: _focused ? 2 : 1, // t7.css:1956
                  ),
                  borderRadius: BorderRadius.circular(10), // t7.css:1955
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: Key('count_input_${line.lineId}'),
                        controller: widget.controller,
                        focusNode: widget.focusNode,
                        textAlign: TextAlign.right, // t7.css:1957
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.next,
                        inputFormatters: const [
                          InventoryDecimalInputFormatter(),
                        ],
                        onChanged: widget.onChanged,
                        onSubmitted: (_) => widget.onSubmitted(),
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 17, // t7.css:1957
                          height: 22 / 17,
                          fontWeight: FontWeight.w700,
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
                          hintStyle: VTypography.bodyDefault.copyWith(
                            fontSize: 17,
                            height: 22 / 17,
                            fontWeight: FontWeight.w700,
                            fontFamily: VTypography.monoFontFamily,
                            color: colors.textMuted,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6), // t7.css:1958
                    Text(
                      line.uom,
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 18 / 13, // t7.css:1958
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
