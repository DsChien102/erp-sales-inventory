import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_list_state.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_list_view.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/presentation/stocktake/widgets/stocktake_session_tile.dart';
import 'package:flutter/material.dart';

/// Sổ phiên iPhone < 1024 (Q7 — `mobileStocktakeList`, `stocktake.js:62-88`).
class StocktakeListNarrow extends StatefulWidget {
  const StocktakeListNarrow({
    super.key,
    required this.state,
    required this.searchController,
    required this.searchFocusNode,
    required this.onQueryChanged,
    required this.onClearQuery,
    required this.onOpen,
    required this.onCreate,
    required this.onRetry,
    this.onBack,
    this.onRefresh,
  });

  final StocktakeListState state;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearQuery;
  final ValueChanged<StocktakeListRow> onOpen;
  final VoidCallback onCreate;
  final VoidCallback onRetry;
  final VoidCallback? onBack;
  final Future<void> Function()? onRefresh;

  @override
  State<StocktakeListNarrow> createState() => _StocktakeListNarrowState();
}

class _StocktakeListNarrowState extends State<StocktakeListNarrow> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    widget.searchFocusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(covariant StocktakeListNarrow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchFocusNode != widget.searchFocusNode) {
      oldWidget.searchFocusNode.removeListener(_onFocusChange);
      widget.searchFocusNode.addListener(_onFocusChange);
    }
  }

  void _onFocusChange() {
    if (!mounted) return;
    setState(() => _focused = widget.searchFocusNode.hasFocus);
  }

  @override
  void dispose() {
    widget.searchFocusNode.removeListener(_onFocusChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final state = widget.state;
    final isReady = state.status == StocktakeListStatus.ready;
    final hasSessions = isReady && state.all.isNotEmpty;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: VAppBar(
        title: 'Kiểm kê kho',
        subtitle: hasSessions ? stocktakeListHeadline(state.all) : null,
        leading: widget.onBack == null
            ? null
            : IconButton(
                tooltip: 'Quay về Kho',
                onPressed: widget.onBack,
                icon: VIcon(
                  icon: VIcons.arrowLeft,
                  size: 20,
                  color: colors.textPrimary,
                ),
              ),
        actions: isReady
            ? [
                Padding(
                  padding: const EdgeInsets.only(right: 4), // t7.css:1861
                  child: Tooltip(
                    message: 'Tạo phiên kiểm kê',
                    child: Material(
                      shape: const CircleBorder(),
                      color: colors.primary, // t7.css:1861
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: widget.onCreate,
                        child: SizedBox(
                          width: 40, // t7.css:1861
                          height: 40,
                          child: Center(
                            child: VIcon(
                              icon: VIcons.add,
                              size: 22, // t7.css:1861
                              color: colors.surface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ]
            : null,
      ),
      body: Column(
        children: [
          if (hasSessions)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ), // t7.css:1862
              decoration: BoxDecoration(
                color: colors.surface, // t7.css:1862
                border: Border(
                  bottom: BorderSide(color: colors.borderDefault),
                ),
              ),
              child: Container(
                height: 40, // t7.css:1863
                padding: const EdgeInsets.symmetric(horizontal: 12), // t7.css:1863
                decoration: BoxDecoration(
                  color: _focused
                      ? colors.surface
                      : VColors.neutral150, // t7.css:1863-1864
                  border: Border.all(
                    color: _focused
                        ? colors.primary
                        : Colors.transparent, // t7.css:1863-1864
                  ),
                  borderRadius: BorderRadius.circular(10), // t7.css:1863
                ),
                child: Row(
                  children: [
                    VIcon(
                      icon: VIcons.search,
                      size: 18, // t7.css:1863
                      color: colors.textSecondary,
                    ),
                    const SizedBox(width: 8), // t7.css:1863
                    Expanded(
                      child: TextField(
                        key: const Key('stocktake_search_field'),
                        controller: widget.searchController,
                        focusNode: widget.searchFocusNode,
                        onChanged: widget.onQueryChanged,
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 14,
                          height: 20 / 14, // t7.css:1865
                          fontWeight: FontWeight.w500,
                          color: colors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          hintText: 'Mã phiên, phạm vi, người đếm',
                          hintStyle: VTypography.bodyDefault.copyWith(
                            fontSize: 14,
                            height: 20 / 14,
                            fontWeight: FontWeight.w500,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    if (widget.searchController.text.isNotEmpty)
                      SizedBox(
                        width: 36,
                        height: 36,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          tooltip: 'Xoá tìm kiếm',
                          onPressed: widget.onClearQuery,
                          icon: VIcon(
                            icon: VIcons.close,
                            size: 20,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          Expanded(child: _buildBody(context)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final colors = context.vColors;
    final state = widget.state;

    if (state.status == StocktakeListStatus.loading) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Semantics(
          label: 'Đang tải',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < 3; i++) ...[
                Container(
                  height: 64,
                  decoration: BoxDecoration(
                    color: VColors.neutral200, // t7.css:484
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                if (i < 2) const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      );
    }

    Widget scrollContent;
    if (state.status == StocktakeListStatus.loadError) {
      final desc = state.errorIsNetwork
          ? 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.'
          : (state.errorMessage ?? 'Đã có lỗi xảy ra. Vui lòng thử lại.');
      scrollContent = SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 52, 16, 24), // t7.css:1866-1867
        child: InventoryEmpty(
          title: 'Không tải được danh sách kiểm kê',
          description: desc,
          actionLabel: 'Thử lại',
          onAction: widget.onRetry,
        ),
      );
    } else if (state.all.isEmpty) {
      scrollContent = SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 52, 16, 24), // t7.css:1866-1867
        child: InventoryEmpty(
          title: 'Chưa có phiên kiểm kê',
          description: 'Bấm + để đếm toàn kho, một sản phẩm hoặc một lô.',
          actionLabel: 'Tạo phiên kiểm kê',
          onAction: widget.onCreate,
        ),
      );
    } else if (state.visible.isEmpty) {
      scrollContent = SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 52, 16, 24), // t7.css:1866-1867
        child: InventoryEmpty(
          title: 'Không tìm thấy phiên kiểm kê',
          description: 'Thử mã phiên, phạm vi hoặc người đếm khác.',
          actionLabel: 'Xoá tìm kiếm',
          onAction: widget.onClearQuery,
        ),
      );
    } else {
      scrollContent = SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), // t7.css:1866
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 8), // t7.css:1868
              child: Text(
                '${state.visible.length} phiên · mới nhất trước',
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13,
                  height: 18 / 13, // t7.css:1868
                  fontWeight: FontWeight.w400,
                  color: colors.textSecondary,
                ),
              ),
            ),
            DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: Border.all(color: colors.borderDefault), // t7.css:1869
                borderRadius: BorderRadius.circular(12), // t7.css:1869
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Material(
                  color: colors.surface,
                  child: Column(
                    children: [
                      for (var i = 0; i < state.visible.length; i++) ...[
                        if (i > 0)
                          Divider(
                            height: 1,
                            thickness: 1,
                            indent: 16, // t7.css:1871
                            color: colors.borderDefault,
                          ),
                        StocktakeSessionTile(
                          row: state.visible[i],
                          onTap: () => widget.onOpen(state.visible[i]),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (widget.onRefresh == null) return scrollContent;
    return RefreshIndicator(
      onRefresh: widget.onRefresh!,
      child: scrollContent,
    );
  }
}
