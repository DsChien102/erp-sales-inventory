import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/stock/stock_models.dart';
import '../../logic/inventory_format.dart';
import '../../logic/stock/stock_list_cubit.dart';
import '../../logic/stock/stock_list_rules.dart';
import '../../logic/stock/stock_list_state.dart';
import '../patterns/inventory_layout.dart';
import '../patterns/inventory_states.dart';
import 'stock_mobile_card.dart';

/// Màn Tồn kho iPhone (< 1024) — Q14 (stock.js:115-136, t7.css:1601-1610).
class StockListNarrow extends StatefulWidget {
  const StockListNarrow({
    super.key,
    required this.cubit,
    required this.state,
    required this.searchController,
    required this.searchFocusNode,
    required this.onBack,
    required this.onOpenDetail,
  });

  final StockListCubit cubit;
  final StockListState state;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final VoidCallback onBack;
  final ValueChanged<StockOverviewItem> onOpenDetail;

  @override
  State<StockListNarrow> createState() => _StockListNarrowState();
}

class _StockListNarrowState extends State<StockListNarrow> {
  bool _searchFocused = false;

  @override
  void initState() {
    super.initState();
    _searchFocused = widget.searchFocusNode.hasFocus;
    widget.searchFocusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(covariant StockListNarrow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchFocusNode != widget.searchFocusNode) {
      oldWidget.searchFocusNode.removeListener(_onFocusChange);
      widget.searchFocusNode.addListener(_onFocusChange);
      _searchFocused = widget.searchFocusNode.hasFocus;
    }
  }

  @override
  void dispose() {
    widget.searchFocusNode.removeListener(_onFocusChange);
    super.dispose();
  }

  void _onFocusChange() {
    if (!mounted) return;
    setState(() => _searchFocused = widget.searchFocusNode.hasFocus);
  }

  @override
  Widget build(BuildContext context) {
    final vColors = context.vColors;
    final state = widget.state;
    final data = state.data;
    final subtitle = data != null
        ? '${data.warehouseName} · Dữ liệu đến ${formatStockContextAsOf(data.asOf)}'
        : null;

    return Scaffold(
      backgroundColor: vColors.background,
      appBar: VAppBar(
        title: 'Tồn kho',
        subtitle: subtitle,
        showBackButton: false,
        leading: IconButton(
          icon: const VIcon(icon: VIcons.arrowLeft),
          tooltip: 'Quay về Kho',
          onPressed: widget.onBack,
        ),
      ),
      body: _buildBody(context, vColors),
    );
  }

  Widget _buildBody(BuildContext context, VColorScheme vColors) {
    final state = widget.state;
    final cubit = widget.cubit;

    if (state.status == StockListStatus.denied) {
      return Center(
        child: InventoryDenied(
          what: 'xem tồn kho',
          next:
              'Bạn chưa được cấp quyền xem tồn kho. Liên hệ chủ cửa hàng nếu cần.',
          onExit: () => context.go('/warehouse'),
        ),
      );
    }

    if (state.status == StockListStatus.loading && state.data == null) {
      return const SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 32), // t7.css:1609
        child: InventoryLoading(
          blocks: [
            InventorySkeletonBlock.search,
            InventorySkeletonBlock.row,
            InventorySkeletonBlock.row,
            InventorySkeletonBlock.row,
            InventorySkeletonBlock.row,
          ],
        ),
      );
    }

    if (state.status == StockListStatus.loadError && state.data == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          child: InventoryEmpty(
            title: 'Không thể tải dữ liệu tồn kho',
            description: state.error?.userMessage() ??
                'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.',
            actionLabel: 'Thử lại',
            onAction: cubit.load,
          ),
        ),
      );
    }

    final data = state.data;
    if (data == null || data.products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          child: InventoryEmpty(
            title: 'Chưa có dữ liệu tồn kho',
            description:
                'Kho chưa có hàng. Lập phiếu nhận đầu tiên để bắt đầu theo dõi tồn kho.',
            actionLabel: 'Lập phiếu nhận',
            onAction: () => context.push('/warehouse/receipts/new'),
          ),
        ),
      );
    }

    final visible = state.visible;

    final tools = Container(
      padding: const EdgeInsets.symmetric(vertical: 12), // t7.css:1601
      decoration: BoxDecoration(
        color: vColors.surface, // t7.css:1601
        border: Border(
          bottom: BorderSide(color: vColors.borderDefault), // t7.css:1601
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16), // t7.css:1601
            child: _buildSearchBox(vColors),
          ),
          const SizedBox(height: 10), // t7.css:1601
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16), // t7.css:1602
            child: K7FilterChips(
              items: [
                for (final f in StockFilter.values)
                  K7Filter(
                    key: f.name,
                    label: f.label,
                    count: filterCount(data.products, f),
                  ),
              ],
              selected: state.filter.name,
              onSelected: (k) => cubit.setFilter(
                StockFilter.values.firstWhere((f) => f.name == k),
              ),
            ),
          ),
        ],
      ),
    );

    final staleWidget = state.stale
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InventoryStale(
                title: 'Dữ liệu có thể đã cũ',
                description: 'Hãy làm mới trước khi sử dụng.',
                actionLabel: 'Làm mới',
                onAction: cubit.refresh,
              ),
              const SizedBox(height: 12), // stock.js:131
            ],
          )
        : null;

    if (visible.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          tools,
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32), // t7.css:1609
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ?staleWidget,
                  InventoryEmpty(
                    title: 'Không có kết quả phù hợp',
                    description: 'Thử tên, mã sản phẩm hoặc chọn bộ lọc khác.',
                    actionLabel: 'Xóa tìm kiếm và bộ lọc',
                    onAction: () {
                      widget.searchController.clear();
                      cubit.clearSearchAndFilter();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        tools,
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32), // t7.css:1609
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?staleWidget,
                for (var i = 0; i < visible.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8), // t7.css:1610
                  StockMobileCard(
                    key: Key('stock_row_${visible[i].productId}'),
                    item: visible[i],
                    filter: state.filter,
                    onTap: () => widget.onOpenDetail(visible[i]),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBox(VColorScheme vColors) {
    final hasText = widget.searchController.text.isNotEmpty;
    return Container(
      height: 40, // t7.css:1603
      padding: const EdgeInsets.fromLTRB(12, 0, 2, 0), // t7.css:1603
      decoration: BoxDecoration(
        color: _searchFocused
            ? vColors.surface // t7.css:1604
            : VColors.neutral150, // t7.css:1603
        borderRadius: BorderRadius.circular(10), // t7.css:1603
        border: Border.all(
          color: _searchFocused ? vColors.primary : Colors.transparent, // t7.css:1604
        ),
      ),
      child: Row(
        children: [
          VIcon(
            icon: VIcons.search,
            size: 18, // t7.css:1603
            color: vColors.textSecondary,
          ),
          const SizedBox(width: 8), // t7.css:1603
          Expanded(
            child: TextField(
              key: const Key('stock_search_field'),
              controller: widget.searchController,
              focusNode: widget.searchFocusNode,
              textInputAction: TextInputAction.search,
              onChanged: widget.cubit.setQuery,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14, // t7.css:1605 --sh-fs-md
                height: 20 / 14, // t7.css:1605
                fontWeight: FontWeight.w500, // t7.css:1605
                color: vColors.textPrimary,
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
                hintText: 'Tên, mã sản phẩm hoặc mã vạch',
                hintStyle: VTypography.bodyDefault.copyWith(
                  fontSize: 14,
                  height: 20 / 14,
                  fontWeight: FontWeight.w400,
                  color: vColors.textMuted,
                ),
              ),
            ),
          ),
          if (hasText)
            IconButton(
              constraints: const BoxConstraints.tightFor(width: 36, height: 36), // t7.css:1607
              padding: EdgeInsets.zero,
              tooltip: 'Xóa tìm kiếm',
              icon: VIcon(
                icon: VIcons.close,
                size: 20, // t7.css:1607
                color: vColors.textSecondary, // t7.css:1608
              ),
              onPressed: () {
                widget.searchController.clear();
                widget.cubit.setQuery('');
              },
            ),
        ],
      ),
    );
  }
}
