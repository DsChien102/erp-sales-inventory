import 'dart:math' as math;

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/logic/sales_draft_list_view.dart';
import 'package:erp/features/sales/logic/sales_order_list_filters.dart';
import 'package:erp/features/sales/logic/sales_order_list_item_vm.dart';
import 'package:erp/features/sales/logic/sales_order_list_state.dart';
import 'package:erp/features/sales/logic/sales_order_list_view.dart';
import 'package:erp/features/sales/logic/sales_order_saved_search_preset.dart';
import 'package:flutter/material.dart';

import '../web/sales_web_table.dart';
import 'sales_order_filter_panel.dart';
import 'sales_order_list_parts.dart';

/// SG-08 Đơn hàng bố cục web (`>= 1024`, ← `app/orders-web.js`, `styles/t5.css:1259-1295`).
class SalesOrderListWide extends StatefulWidget {
  const SalesOrderListWide({
    super.key,
    required this.state,
    required this.now,
    required this.searchController,
    required this.onSearchChanged,
    required this.onSearchSubmitted,
    required this.onClearSearch,
    required this.onPreset,
    required this.onOpenFilters,
    this.onApplyFilters,
    required this.onRefresh,
    required this.onRetry,
    required this.onLoadMore,
    required this.onClearFilters,
    required this.onOpenOrder,
    required this.onCreateOrder,
    required this.onBlockedBack,
    this.initiallyShowFilterPanel = false,
  });

  final SalesOrderListState state;
  final DateTime now;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onSearchSubmitted;
  final VoidCallback onClearSearch;
  final ValueChanged<SalesOrderSavedSearchPreset> onPreset;
  final VoidCallback onOpenFilters;
  final ValueChanged<SalesOrderListFilters>? onApplyFilters;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;
  final VoidCallback onClearFilters;
  final ValueChanged<SalesOrderListItemVm> onOpenOrder;
  final VoidCallback onCreateOrder;
  final VoidCallback onBlockedBack;
  final bool initiallyShowFilterPanel;

  @override
  State<SalesOrderListWide> createState() => _SalesOrderListWideState();
}

class _SalesOrderListWideState extends State<SalesOrderListWide> {
  final OverlayPortalController _panelController = OverlayPortalController();
  final GlobalKey _filterBtnKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    if (widget.initiallyShowFilterPanel) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_panelController.isShowing) {
          _panelController.show();
        }
      });
    }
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
    if (s is! SalesOrderListLoaded) return;
    // Q24: không tự gọi lại khi đang có loadMoreError.
    if (!s.hasMore || s.isLoadingMore || s.loadMoreError != null) return;
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      widget.onLoadMore();
    }
  }

  void _togglePanel() {
    if (_panelController.isShowing) {
      _panelController.hide();
    } else {
      _panelController.show();
    }
  }

  Widget _buildOverlayPanel(BuildContext context) {
    final overlay = Overlay.of(context);
    final overlayBox = overlay.context.findRenderObject() as RenderBox?;
    final btnBox = _filterBtnKey.currentContext?.findRenderObject() as RenderBox?;

    double left = 16;
    double top = 160;
    double maxHeight = 560;
    if (overlayBox != null && btnBox != null && overlayBox.hasSize && btnBox.hasSize) {
      final btnTopLeft = btnBox.localToGlobal(Offset.zero, ancestor: overlayBox);
      final btnBottomLeft = btnBox.localToGlobal(
        Offset(0, btnBox.size.height),
        ancestor: overlayBox,
      );
      const panelWidth = 660.0;
      const edgePad = 16.0;
      // Q21: giữ bảng lọc trong biên overlay (1024 → overlay 940 ⇒ dời trái về 264).
      left = math.max(
        edgePad,
        math.min(btnTopLeft.dx, overlayBox.size.width - edgePad - panelWidth),
      );
      top = btnBottomLeft.dy + 6;
      maxHeight = math.max(200.0, overlayBox.size.height - top - edgePad);
    }

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _panelController.hide,
          ),
        ),
        Positioned(
          left: left,
          top: top,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Material(
              type: MaterialType.transparency,
              child: SalesOrderFilterPanel(
                initial: widget.state.filters,
                onDismiss: _panelController.hide,
                onApply: (filters) {
                  _panelController.hide();
                  widget.onApplyFilters?.call(filters);
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final state = widget.state;
    final branch = orderListBodyBranch(state);
    final isBlocked = branch == SalesOrderListBodyBranch.blocked;
    final isInitialError = branch == SalesOrderListBodyBranch.error;
    final isSkeleton = branch == SalesOrderListBodyBranch.skeleton;

    if (isBlocked) {
      return Scaffold(
        key: const Key('wgt_e03_u01_page'),
        backgroundColor: colors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SalesWebPageHead(
              title: 'Đơn hàng',
              leftPadding: 32, // t5.css:1259
            ),
            SalesWebCard(
              children: [
                SalesWebCenter(
                  key: const Key('wgt_e03_u01_scn07_blocked'),
                  child: VEmptyState(
                    tone: VComponentTone.warning,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const VEmptyHeader(
                          children: [
                            VEmptyMedia(icon: VIcons.warning),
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
                            onPressed: widget.onBlockedBack,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // Q9: web tải lần đầu → "Đang tải…"; lỗi / không quyền → ẩn; còn lại kể cả 0 → "N đơn hàng".
    final subtitle = isInitialError
        ? null
        : (state is SalesOrderListInitial ||
              (state is SalesOrderListLoading && state.isFirstLoad && state.totalMatching == 0))
        ? 'Đang tải…'
        : '${state.totalMatching} đơn hàng';

    final tabCounts = (isSkeleton && state.tabCounts == null) ? null : state.tabCounts;

    return Scaffold(
      key: const Key('wgt_e03_u01_page'),
      backgroundColor: colors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SalesWebPageHead(
            title: 'Đơn hàng',
            subtitle: subtitle,
            leftPadding: 32, // t5.css:1259
            action: SizedBox(
              height: 40,
              child: VButton(
                key: const Key('btn_sales_create_order'),
                label: 'Tạo đơn bán hàng',
                leading: VIcons.add,
                onPressed: widget.onCreateOrder,
              ),
            ),
          ),
          SalesWebCard(
            children: [
              if (!isInitialError) ...[
                SalesWebTabs(
                  tabs: [
                    for (final preset in SalesOrderSavedSearchPreset.values)
                      SalesWebTab(
                        key: Key('chip_sales_saved_search_${preset.name}'),
                        label: preset.label,
                        count: isSkeleton && state is SalesOrderListInitial ? null : tabCounts?.of(preset),
                      ),
                  ],
                  selected: SalesOrderSavedSearchPreset.values.indexOf(state.preset),
                  onSelected: (i) => widget.onPreset(SalesOrderSavedSearchPreset.values[i]),
                ),
                SalesWebTools(
                  child: Row(
                    children: [
                      Flexible(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440), // t5.css:826
                          child: OrderSearchField(
                            key: const Key('input_sales_order_search'),
                            controller: widget.searchController,
                            hintText: 'Tìm đơn hàng, khách hàng, SĐT',
                            dense: false,
                            onChanged: widget.onSearchChanged,
                            onSubmitted: widget.onSearchSubmitted,
                            onClear: widget.onClearSearch,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8), // t5.css:1260
                      OverlayPortal(
                        controller: _panelController,
                        overlayChildBuilder: _buildOverlayPanel,
                        child: _FilterToolButton(
                          key: _filterBtnKey,
                          activeCount: state.activeFilterCount,
                          onTap: widget.onApplyFilters != null ? _togglePanel : widget.onOpenFilters,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              ..._buildBody(context, branch),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBody(BuildContext context, SalesOrderListBodyBranch branch) {
    final state = widget.state;
    return switch (branch) {
      SalesOrderListBodyBranch.skeleton => [
        _buildHeadRow(),
        Expanded(
          child: VSkeletonScope(
            child: ListView.builder(
              itemCount: 7,
              itemBuilder: (_, i) => _WideOrderSkeletonRow(
                key: Key('card_sales_order_skeleton_$i'),
              ),
            ),
          ),
        ),
      ],
      SalesOrderListBodyBranch.error => [
        SalesWebCenter(
          key: const Key('wgt_e03_u01_error'),
          child: VEmptyState(
            tone: VComponentTone.danger,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                VEmptyHeader(
                  children: [
                    const VEmptyMedia(icon: VIcons.error),
                    const VEmptyTitle(
                      'Không thể tải danh sách',
                      tone: VComponentTone.danger,
                    ),
                    VEmptyDescription(
                      state is SalesOrderListError ? state.message : 'Không thể tải danh sách đơn hàng.',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                VEmptyContent(
                  child: VButton(
                    label: 'Thử lại',
                    variant: VButtonVariant.tertiary,
                    tone: VComponentTone.danger,
                    onPressed: widget.onRetry,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
      SalesOrderListBodyBranch.empty => const [
        SalesWebCenter(
          key: Key('wgt_e03_u01_scn05_empty'),
          child: VEmptyState(
            child: VEmptyHeader(
              children: [
                VEmptyMedia(icon: VIcons.info),
                VEmptyTitle('Chưa có đơn hàng'),
                VEmptyDescription('Đơn hàng hoàn tất sẽ xuất hiện tại đây.'),
              ],
            ),
          ),
        ),
      ],
      SalesOrderListBodyBranch.noResultQuery || SalesOrderListBodyBranch.noResultFilter => [
        SalesWebCenter(
          key: const Key('wgt_e03_u01_scn06_no_result'),
          child: VEmptyState(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                VEmptyHeader(
                  children: [
                    const VEmptyMedia(icon: VIcons.search),
                    const VEmptyTitle('Không tìm thấy đơn hàng'),
                    VEmptyDescription(
                      noResultDescription(state.query, lineBreak: true),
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
                            widget.searchController.clear();
                            widget.onClearSearch();
                          }
                        : widget.onClearFilters,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
      SalesOrderListBodyBranch.blocked => const [],
      SalesOrderListBodyBranch.list => () {
        final loaded = state as SalesOrderListLoaded;
        final items = loaded.items;
        final hasTail = loaded.isLoadingMore || loaded.loadMoreError != null;
        return [
          _buildHeadRow(),
          Expanded(
            child: ListView.builder(
              key: const Key('list_sales_orders'),
              controller: _scrollController,
              itemCount: items.length + (hasTail ? 1 : 0),
              itemBuilder: (_, index) {
                if (index >= items.length) {
                  if (loaded.isLoadingMore) {
                    return VSkeletonScope(child: const _WideOrderSkeletonRow());
                  }
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), // t5.css:1274
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: context.vColors.borderDefault),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Không thể tải thêm đơn hàng. Vui lòng thử lại.',
                          style: VTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w400, // CSS không ghi đậm — t5.css:1274
                            color: context.vColors.danger,
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          height: 32,
                          child: VButton(
                            key: const Key('btn_sales_order_list_retry_load_more'),
                            label: 'Thử lại',
                            variant: VButtonVariant.secondary,
                            size: VButtonSize.small,
                            onPressed: widget.onLoadMore,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                final item = items[index];
                return _buildOrderRow(context, item);
              },
            ),
          ),
          SalesWebTableFoot(
            text: TextSpan(
              children: [
                const TextSpan(text: 'Hiển thị '),
                TextSpan(
                  text: '${items.length}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: context.vColors.textPrimary,
                  ),
                ),
                TextSpan(text: ' / ${loaded.totalMatching} đơn hàng'),
              ],
            ),
          ),
        ];
      }(),
    };
  }

  // Q18: Số đơn 120 · Khách hàng flex (min 220) · Tổng tiền 130 phải · Thanh toán 130 · Trạng thái 110 · › 28.
  SalesWebTableHeadRow _buildHeadRow() {
    return const SalesWebTableHeadRow(
      cells: [
        SalesWebCell(width: 120, child: Text('Số đơn')),
        SalesWebCell(child: Text('Khách hàng')),
        SalesWebCell(width: 130, alignEnd: true, child: Text('Tổng tiền')),
        SalesWebCell(width: 130, child: Text('Thanh toán')),
        SalesWebCell(width: 110, child: Text('Trạng thái')),
        SalesWebCell(width: 28, child: SizedBox.shrink()),
      ],
    );
  }

  Widget _buildOrderRow(BuildContext context, SalesOrderListItemVm item) {
    final colors = context.vColors;
    final tag = orderSettlementTag(item);
    final time = orderTimeLabel(item.completedAt, now: widget.now);
    final hasPhone = (item.customerPhone ?? '').trim().isNotEmpty;
    final phoneText = hasPhone ? item.customerPhone!.trim() : 'Không có số điện thoại';
    final initials = item.customerLabel == 'Khách Lẻ' ? 'KL' : draftInitials(item.customerLabel);
    final total = MoneyFormatter.format(
      amountMinor: item.total.amountMinor,
      currencyCode: item.total.currencyCode,
    );

    final settleColor = switch (tag?.tone) {
      SalesOrderTagTone.success => colors.success,
      SalesOrderTagTone.warning => colors.warning,
      SalesOrderTagTone.danger => colors.danger,
      SalesOrderTagTone.muted || null => colors.textMuted,
    };

    return Semantics(
      button: true,
      label: item.orderNumber,
      child: SalesWebTableRow(
        key: Key('card_sales_order_${item.salesOrderId}'),
        onOpen: () => widget.onOpenOrder(item),
        cells: (_) => [
          SalesWebCell(
            width: 120,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.orderNumber,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.bodySmall.copyWith(
                    fontFamily: VTypography.monoFontFamily,
                    height: 20 / 13,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  time,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.bodySmall.copyWith(
                    height: 18 / 13,
                    fontWeight: FontWeight.w400, // CSS không ghi đậm — t5.css:1295
                    color: colors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          SalesWebCell(
            child: Row(
              children: [
                SalesWebAvatar(initials: initials),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.customerLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.bodyDefault.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        phoneText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.bodySmall.copyWith(
                          color: hasPhone ? colors.textSecondary : colors.textMuted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SalesWebCell(
            width: 130,
            alignEnd: true,
            child: Text(
              total,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: VTypography.bodyDefault.copyWith(
                fontFamily: VTypography.monoFontFamily,
                fontWeight: FontWeight.w700,
                color: item.isCancelled ? colors.textMuted : colors.textPrimary,
                decoration: item.isCancelled ? TextDecoration.lineThrough : null,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          SalesWebCell(
            width: 130,
            child: Text(
              tag?.label ?? '—',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                color: settleColor,
              ),
            ),
          ),
          SalesWebCell(
            width: 110,
            child: VBadge(
              label: item.lifecycleLabel,
              tone: item.isCancelled ? VComponentTone.danger : VComponentTone.success,
              isSmall: true,
            ),
          ),
          SalesWebCell(
            width: 28,
            alignEnd: true,
            child: VIcon(
              icon: VIcons.chevronRight,
              size: 16,
              color: colors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterToolButton extends StatelessWidget {
  const _FilterToolButton({
    super.key,
    required this.activeCount,
    required this.onTap,
  });

  final int activeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isActive = activeCount > 0;
    return Semantics(
      button: true,
      label: 'Lọc đơn hàng',
      child: Material(
        color: isActive ? colors.surfaceBrand : colors.surface,
        borderRadius: BorderRadius.circular(VRadius.input),
        child: InkWell(
          key: const Key('btn_sales_order_filter'),
          borderRadius: BorderRadius.circular(VRadius.input),
          hoverColor: isActive ? colors.surfaceBrand : VColors.neutral50,
          onTap: onTap,
          child: Container(
            height: 40, // t5.css:1261
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(VRadius.input),
              border: Border.all(
                color: isActive ? colors.borderBrand : colors.borderInput,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                VIcon(
                  icon: VIcons.tune,
                  size: 18,
                  color: isActive ? colors.primary : colors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Bộ lọc',
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isActive ? colors.textBrand : colors.textPrimary,
                  ),
                ),
                if (isActive) ...[
                  const SizedBox(width: 6),
                  Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    height: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$activeCount',
                      style: VTypography.caption.copyWith(
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: colors.surface,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WideOrderSkeletonRow extends StatelessWidget {
  const _WideOrderSkeletonRow({super.key});

  @override
  Widget build(BuildContext context) {
    final bone = VColors.neutral150;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.vColors.borderDefault)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VSkeleton(width: 84, height: 14, borderRadius: 4, color: bone),
                const SizedBox(height: 4),
                VSkeleton(width: 40, height: 12, borderRadius: 4, color: bone),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Row(
              children: [
                VSkeleton(width: 32, height: 32, borderRadius: 16, color: bone),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VSkeleton(width: 150, height: 14, borderRadius: 4, color: bone),
                    const SizedBox(height: 4),
                    VSkeleton(width: 90, height: 12, borderRadius: 4, color: bone),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 130,
            child: Align(
              alignment: Alignment.centerRight,
              child: VSkeleton(width: 84, height: 14, borderRadius: 4, color: bone),
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 130,
            child: Align(
              alignment: Alignment.centerLeft,
              child: VSkeleton(width: 80, height: 12, borderRadius: 4, color: bone),
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 110,
            child: Align(
              alignment: Alignment.centerLeft,
              child: VSkeleton(width: 72, height: 20, borderRadius: 10, color: bone),
            ),
          ),
          const SizedBox(width: 16),
          const SizedBox(width: 28),
        ],
      ),
    );
  }
}
