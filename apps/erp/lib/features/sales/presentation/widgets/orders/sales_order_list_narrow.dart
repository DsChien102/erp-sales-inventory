import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/logic/sales_order_list_item_vm.dart';
import 'package:erp/features/sales/logic/sales_order_list_state.dart';
import 'package:erp/features/sales/logic/sales_order_list_view.dart';
import 'package:erp/features/sales/logic/sales_order_saved_search_preset.dart';
import 'package:flutter/material.dart';

import 'sales_order_list_parts.dart';

/// SG-08 Đơn hàng bố cục iPhone (← `app/orders.js`, `styles/t5.css:1894-1928`).
class SalesOrderListNarrow extends StatelessWidget {
  const SalesOrderListNarrow({
    super.key,
    required this.state,
    required this.now,
    required this.searchController,
    required this.onSearchChanged,
    required this.onSearchSubmitted,
    required this.onClearSearch,
    required this.onPreset,
    required this.onOpenFilters,
    required this.onRefresh,
    required this.onRetry,
    required this.onLoadMore,
    required this.onClearFilters,
    required this.onOpenOrder,
    required this.onCreateOrder,
    required this.onBlockedBack,
  });

  final SalesOrderListState state;
  final DateTime now;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onSearchSubmitted;
  final VoidCallback onClearSearch;
  final ValueChanged<SalesOrderSavedSearchPreset> onPreset;
  final VoidCallback onOpenFilters;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;
  final VoidCallback onClearFilters;
  final ValueChanged<SalesOrderListItemVm> onOpenOrder;
  final VoidCallback onCreateOrder;
  final VoidCallback onBlockedBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final branch = orderListBodyBranch(state);
    final isBlocked = branch == SalesOrderListBodyBranch.blocked;
    final showCount =
        branch != SalesOrderListBodyBranch.skeleton &&
        branch != SalesOrderListBodyBranch.error &&
        branch != SalesOrderListBodyBranch.blocked &&
        state.totalMatching > 0;

    return Scaffold(
      key: const Key('wgt_e03_u01_page'),
      backgroundColor: colors.background,
      floatingActionButton: isBlocked
          ? null
          : VFloatingActionButton(
              key: const Key('btn_sales_create_order'),
              icon: VIcons.add,
              backgroundColor: colors.primary,
              semanticLabel: 'Tạo đơn bán hàng',
              onTap: onCreateOrder,
            ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // .t5ol-head (t5.css:1896-1909)
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(bottom: BorderSide(color: colors.borderDefault)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8), // t5.css:1897
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Semantics(
                            header: true,
                            child: Text(
                              'Đơn hàng',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 28, // t5.css:1898
                                height: 36 / 28,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.5,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        if (showCount) ...[
                          const SizedBox(width: 12), // t5.css:1897
                          Text(
                            '${state.totalMatching} đơn hàng',
                            style: VTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.w400, // CSS không ghi đậm — t5.css:1899
                              color: colors.textSecondary,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (!isBlocked) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), // t5.css:1900
                      child: Row(
                        children: [
                          Expanded(
                            child: OrderSearchField(
                              key: const Key('input_sales_order_search'),
                              controller: searchController,
                              hintText: 'Tìm đơn, khách hàng, SĐT',
                              dense: true,
                              onChanged: onSearchChanged,
                              onSubmitted: onSearchSubmitted,
                              onClear: onClearSearch,
                            ),
                          ),
                          const SizedBox(width: 8), // t5.css:1900
                          _NarrowFilterButton(
                            activeCount: state.activeFilterCount,
                            onTap: onOpenFilters,
                          ),
                        ],
                      ),
                    ),
                    _PresetChips(
                      selected: state.preset,
                      onSelected: onPreset,
                    ),
                  ],
                ],
              ),
            ),
            // .t5ol-body
            Expanded(
              child: _buildBody(context, branch),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SalesOrderListBodyBranch branch) {
    final colors = context.vColors;
    return switch (branch) {
      SalesOrderListBodyBranch.skeleton => VSkeletonScope(
        child: ListView.separated(
          padding: const EdgeInsets.only(bottom: 88), // t5.css:1912
          itemCount: 8,
          separatorBuilder: (_, _) => Divider(
            height: 1,
            thickness: 1,
            indent: 16,
            color: colors.borderDefault,
          ),
          itemBuilder: (_, i) => _OrderRowSkeleton(
            key: Key('card_sales_order_skeleton_$i'),
          ),
        ),
      ),
      SalesOrderListBodyBranch.blocked => Center(
        key: const Key('wgt_e03_u01_scn07_blocked'),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: VEmptyState(
            tone: VComponentTone.warning,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const VEmptyHeader(
                  children: [
                    VEmptyMedia(icon: VIcons.lock),
                    VEmptyTitle(
                      'Không có quyền xem đơn hàng',
                      tone: VComponentTone.warning,
                    ),
                    VEmptyDescription(
                      'Tài khoản của bạn không có quyền truy cập danh sách đơn hàng trong phạm vi này.',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                VEmptyContent(
                  child: VButton(
                    label: 'Quay lại',
                    variant: VButtonVariant.tertiary,
                    tone: VComponentTone.warning,
                    onPressed: onBlockedBack,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      SalesOrderListBodyBranch.error => Center(
        key: const Key('wgt_e03_u01_error'),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: VEmptyState(
            tone: VComponentTone.danger,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const VEmptyHeader(
                  children: [
                    VEmptyMedia(icon: VIcons.error),
                    VEmptyTitle(
                      'Không thể tải danh sách',
                      tone: VComponentTone.danger,
                    ),
                    VEmptyDescription('Kiểm tra kết nối rồi thử lại.'),
                  ],
                ),
                const SizedBox(height: 8),
                VEmptyContent(
                  child: VButton(
                    label: 'Thử lại',
                    variant: VButtonVariant.tertiary,
                    tone: VComponentTone.danger,
                    onPressed: onRetry,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      SalesOrderListBodyBranch.empty => const Center(
        key: Key('wgt_e03_u01_scn05_empty'),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: VEmptyState(
            child: VEmptyHeader(
              children: [
                VEmptyMedia(icon: VIcons.receiptText),
                VEmptyTitle('Chưa có đơn hàng'),
                VEmptyDescription(
                  'Đơn hàng hoàn tất sẽ xuất hiện tại đây. Bấm + để tạo đơn.',
                ),
              ],
            ),
          ),
        ),
      ),
      SalesOrderListBodyBranch.noResultQuery || SalesOrderListBodyBranch.noResultFilter => Center(
        key: const Key('wgt_e03_u01_scn06_no_result'),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: VEmptyState(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                VEmptyHeader(
                  children: [
                    const VEmptyMedia(icon: VIcons.search),
                    const VEmptyTitle('Không tìm thấy đơn hàng'),
                    VEmptyDescription(
                      noResultDescription(state.query, lineBreak: false),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                VEmptyContent(
                  child: VButton(
                    label: branch == SalesOrderListBodyBranch.noResultQuery ? 'Xóa tìm kiếm' : 'Xóa bộ lọc',
                    variant: VButtonVariant.tertiary,
                    onPressed: branch == SalesOrderListBodyBranch.noResultQuery
                        ? () {
                            searchController.clear();
                            onClearSearch();
                          }
                        : onClearFilters,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      SalesOrderListBodyBranch.list => _OrderListView(
        state: state as SalesOrderListLoaded,
        now: now,
        onRefresh: onRefresh,
        onLoadMore: onLoadMore,
        onOpenOrder: onOpenOrder,
      ),
    };
  }
}

class _OrderListView extends StatefulWidget {
  const _OrderListView({
    required this.state,
    required this.now,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onOpenOrder,
  });

  final SalesOrderListLoaded state;
  final DateTime now;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final ValueChanged<SalesOrderListItemVm> onOpenOrder;

  @override
  State<_OrderListView> createState() => _OrderListViewState();
}

class _OrderListViewState extends State<_OrderListView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    final s = widget.state;
    // Q24: không tự gọi lại khi đang có loadMoreError.
    if (!s.hasMore || s.isLoadingMore || s.loadMoreError != null) return;
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      widget.onLoadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final items = widget.state.items;
    final hasFooter = widget.state.isLoadingMore || widget.state.loadMoreError != null;
    final totalCount = items.length + (hasFooter ? 1 : 0);

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView.separated(
        key: const Key('list_sales_orders'),
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 88), // t5.css:1912
        itemCount: totalCount,
        separatorBuilder: (_, _) => Divider(
          height: 1,
          thickness: 1,
          indent: 16, // t5.css:1914
          color: colors.borderDefault,
        ),
        itemBuilder: (_, index) {
          if (index >= items.length) {
            if (widget.state.isLoadingMore) {
              return Container(
                height: 52, // t5.css:1924
                color: colors.surface,
                alignment: Alignment.center,
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.primary,
                  ),
                ),
              );
            }
            return Container(
              color: colors.surface,
              padding: const EdgeInsets.symmetric(horizontal: 72, vertical: 12), // t5.css:1925
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Không thể tải thêm đơn hàng.',
                    textAlign: TextAlign.center,
                    style: VTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w400, // CSS không ghi đậm — t5.css:1926
                      color: colors.danger,
                    ),
                  ),
                  const SizedBox(height: 2),
                  VButton(
                    key: const Key('btn_sales_order_list_retry_load_more'),
                    label: 'Thử lại',
                    variant: VButtonVariant.tertiary,
                    size: VButtonSize.small,
                    onPressed: widget.onLoadMore,
                  ),
                ],
              ),
            );
          }

          final item = items[index];
          return _OrderRow(
            item: item,
            now: widget.now,
            onTap: () => widget.onOpenOrder(item),
          );
        },
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({
    required this.item,
    required this.now,
    required this.onTap,
  });

  final SalesOrderListItemVm item;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final tag = orderRowTag(item);
    final time = orderTimeLabel(item.completedAt, now: now);
    final total = MoneyFormatter.format(
      amountMinor: item.total.amountMinor,
      currencyCode: item.total.currencyCode,
    );

    return Semantics(
      button: true,
      label: item.orderNumber,
      child: Material(
        color: colors.surface,
        child: InkWell(
          key: Key('card_sales_order_${item.salesOrderId}'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // t5.css:1913
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        item.customerLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16, // t5.css:1916
                          height: 22 / 16,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      total,
                      style: TextStyle(
                        fontSize: 16, // t5.css:1917
                        height: 22 / 16,
                        fontWeight: FontWeight.w700,
                        color: item.isCancelled ? colors.textMuted : colors.textPrimary,
                        decoration: item.isCancelled ? TextDecoration.lineThrough : null,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4), // t5.css:1913
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        '${item.orderNumber} · $time',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.bodySmall.copyWith(
                          height: 18 / 13, // t5.css:1918
                          fontWeight: FontWeight.w400, // CSS không ghi đậm
                          color: colors.textSecondary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    if (tag != null) ...[
                      const SizedBox(width: 12),
                      OrderRowTag(tag: tag),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NarrowFilterButton extends StatelessWidget {
  const _NarrowFilterButton({
    required this.activeCount,
    required this.onTap,
  });

  final int activeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isOn = activeCount > 0;
    return Semantics(
      button: true,
      label: 'Lọc đơn hàng',
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: isOn ? colors.surfaceBrand : VColors.neutral100, // t5.css:1903-1904
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              key: const Key('btn_sales_order_filter'),
              borderRadius: BorderRadius.circular(10),
              onTap: onTap,
              child: SizedBox(
                width: 40,
                height: 40,
                child: Center(
                  child: VIcon(
                    icon: VIcons.tune,
                    size: 18,
                    color: isOn ? colors.textBrand : colors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          if (isOn)
            Positioned(
              top: -5, // t5.css:1905
              right: -5,
              child: Container(
                constraints: const BoxConstraints(minWidth: 18),
                height: 18,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$activeCount',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.0,
                    fontWeight: FontWeight.w700,
                    color: colors.surface,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PresetChips extends StatelessWidget {
  const _PresetChips({
    required this.selected,
    required this.onSelected,
  });

  final SalesOrderSavedSearchPreset selected;
  final ValueChanged<SalesOrderSavedSearchPreset> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10), // t5.css:1906
      child: Row(
        children: [
          for (var i = 0; i < SalesOrderSavedSearchPreset.values.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Builder(
              builder: (_) {
                final preset = SalesOrderSavedSearchPreset.values[i];
                final isOn = preset == selected;
                return Semantics(
                  button: true,
                  selected: isOn,
                  child: GestureDetector(
                    key: Key('chip_sales_saved_search_${preset.name}'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelected(preset),
                    child: Container(
                      height: 32, // t5.css:1908
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isOn ? colors.textPrimary : colors.surface, // t5.css:1909
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isOn ? colors.textPrimary : colors.borderDefault,
                        ),
                      ),
                      child: Text(
                        preset.label,
                        style: VTypography.bodySmall.copyWith(
                          height: 1.0,
                          fontWeight: FontWeight.w600,
                          color: isOn ? colors.surface : colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _OrderRowSkeleton extends StatelessWidget {
  const _OrderRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final bone = VColors.neutral150;
    return Container(
      color: context.vColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // t5.css:1913
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              VSkeleton(width: 160, height: 20, borderRadius: 4, color: bone),
              VSkeleton(width: 80, height: 20, borderRadius: 4, color: bone),
            ],
          ),
          const SizedBox(height: 8), // t5.css:1923
          VSkeleton(width: 120, height: 16, borderRadius: 4, color: bone),
        ],
      ),
    );
  }
}
