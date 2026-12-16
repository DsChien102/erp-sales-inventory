import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/formatting/money_formatter.dart';
import '../../../data/models.dart';
import '../../../logic/price_rule_list_cubit.dart';
import '../../../logic/price_rule_list_filters.dart';
import '../../../logic/price_rule_list_state.dart';
import '../../../logic/price_rule_list_view.dart';
import '../filter/price_rule_filter_panel.dart';
import '../filter/price_rule_sort_menu.dart';
import '../price_rule_status_badge.dart';
import 'price_rule_list_parts.dart';

const _wideTabs = [
  (CustomerPriceRuleQuickFilter.all, 'Tất cả'),
  (CustomerPriceRuleQuickFilter.applying, 'Đang áp dụng'),
  (CustomerPriceRuleQuickFilter.belowFloor, 'Dưới giá sàn'),
];

const _colPriceW = 128.0;
const _colListW = 112.0;
const _colEffW = 188.0;
const _colStatusW = 128.0;
const _colChevronW = 20.0;
const _colGap = 16.0;

/// PR-01 Danh sách giá riêng — bố cục web (`app/list-web.js`, `.t4w*`).
class PriceRuleListWide extends StatelessWidget {
  const PriceRuleListWide({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.scrollController,
    required this.onOpen,
    required this.onCreate,
    required this.onFilterApplied,
    required this.onSortSelected,
    required this.onClearQuery,
    required this.onBack,
    this.selectedId,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final ScrollController scrollController;
  final ValueChanged<String> onOpen;
  final VoidCallback onCreate;
  final ValueChanged<PriceRuleAdvancedFilter> onFilterApplied;
  final ValueChanged<PriceRuleSortOption> onSortSelected;
  final VoidCallback onClearQuery;
  final VoidCallback onBack;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final showBackMore = MediaQuery.sizeOf(context).width < 1024; // Q16

    return BlocBuilder<PriceRuleListCubit, PriceRuleListState>(
      builder: (context, state) {
        final branch = priceRuleListBodyBranch(state);
        final initialError = branch == PriceRuleListBodyBranch.pageError;
        final emptyCta = branch == PriceRuleListBodyBranch.empty;
        final showHeadCreate = state.canCreate && !initialError && !emptyCta;
        final overallCount = state.overallCount ?? 0;

        return ColoredBox(
          color: colors.background,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _WideHeader(
                overallCount: overallCount,
                showCreate: showHeadCreate,
                showBackMore: showBackMore,
                onCreate: onCreate,
                onBack: onBack,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 0, 32, 24), // t4.css:456
                  child: Container(
                    key: const Key('pricing_wide_card'),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(VRadius.card),
                      border: Border.all(color: colors.borderDefault),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(VRadius.card - 1),
                      child: initialError
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32), // t4.css:507
                                child: PriceRuleListErrorView(
                                  onRetry: () => context
                                      .read<PriceRuleListCubit>()
                                      .refresh(),
                                ),
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _WideTabs(
                                  state: state,
                                  onSelect: (f) => context
                                      .read<PriceRuleListCubit>()
                                      .applyQuickFilter(f),
                                ),
                                _WideToolsRow(
                                  searchController: searchController,
                                  onSearchChanged: onSearchChanged,
                                  onClearQuery: onClearQuery,
                                  advancedFilter: state.advancedFilter,
                                  sortOption: state.sortOption,
                                  onFilterApplied: onFilterApplied,
                                  onSortSelected: onSortSelected,
                                ),
                                Expanded(
                                  child: _WideTableArea(
                                    state: state,
                                    branch: branch,
                                    scrollController: scrollController,
                                    selectedId: selectedId,
                                    onOpen: onOpen,
                                    onCreate: onCreate,
                                    onClearQuery: onClearQuery,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WideHeader extends StatelessWidget {
  const _WideHeader({
    required this.overallCount,
    required this.showCreate,
    required this.showBackMore,
    required this.onCreate,
    required this.onBack,
  });

  final int overallCount;
  final bool showCreate;
  final bool showBackMore;
  final VoidCallback onCreate;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 16), // t4.css:451
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showBackMore) PriceRuleBackMoreButton(onPressed: onBack),
                Text(
                  'Giá riêng',
                  style: VTypography.headingH1.copyWith(
                    fontSize: 28, // t4.css:452
                    height: 40 / 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  '$overallCount giá riêng',
                  style: VTypography.bodyDefault.copyWith(
                    height: 22 / 14,
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          if (showCreate) ...[
            const SizedBox(width: 16), // t4.css:451
            SizedBox(
              height: 40, // t4.css:454
              child: VButton(
                key: const Key('btn_create_price_rule'),
                label: 'Thêm giá riêng',
                leading: VIcons.add,
                onPressed: onCreate,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _WideTabs extends StatelessWidget {
  const _WideTabs({required this.state, required this.onSelect});

  final PriceRuleListState state;
  final ValueChanged<CustomerPriceRuleQuickFilter> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final counts =
        // Q7: chỉ ẩn khi không quyền; lần tải đầu `quickCounts` vốn null. Làm mới giữ số cũ (review R2).
        state is PriceRuleListNoPermission ? null : state.quickCounts;

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12), // t4.css:457
        child: Row(
          children: [
            for (var i = 0; i < _wideTabs.length; i++) ...[
              if (i > 0) const SizedBox(width: 4), // t4.css:457
              _WideTabItem(
                filter: _wideTabs[i].$1,
                label: _wideTabs[i].$2,
                count: counts?.of(_wideTabs[i].$1),
                selected: state.quickFilter == _wideTabs[i].$1,
                onTap: () => onSelect(_wideTabs[i].$1),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WideTabItem extends StatelessWidget {
  const _WideTabItem({
    required this.filter,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final CustomerPriceRuleQuickFilter filter;
  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isDanger = filter == CustomerPriceRuleQuickFilter.belowFloor;
    final badgeBg = selected
        ? colors.surfaceBrand
        : isDanger
        ? colors.dangerBg
        : VColors.neutral150;
    final badgeFg = selected
        ? colors.textBrand
        : isDanger
        ? colors.danger
        : colors.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        key: ValueKey('price_rule_quick_${filter.name}'),
        onTap: onTap,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: 48), // t4.css:458
              padding: const EdgeInsets.symmetric(horizontal: 12), // t4.css:458
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w600,
                      color: selected ? colors.textBrand : colors.textSecondary,
                    ),
                  ),
                  if (count != null) ...[
                    const SizedBox(width: 8), // t4.css:458
                    Container(
                      constraints: const BoxConstraints(
                        minWidth: 24,
                        minHeight: 20,
                      ), // t4.css:460
                      padding: const EdgeInsets.symmetric(horizontal: 7),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(VRadius.pill),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$count',
                        style: VTypography.caption.copyWith(
                          height: 20 / 12,
                          fontWeight: FontWeight.w600,
                          color: badgeFg,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (selected)
              Positioned(
                left: 8, // t4.css:464
                right: 8,
                bottom: 0,
                child: Container(
                  height: 2,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WideToolsRow extends StatelessWidget {
  const _WideToolsRow({
    required this.searchController,
    required this.onSearchChanged,
    required this.onClearQuery,
    required this.advancedFilter,
    required this.sortOption,
    required this.onFilterApplied,
    required this.onSortSelected,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearQuery;
  final PriceRuleAdvancedFilter advancedFilter;
  final PriceRuleSortOption sortOption;
  final ValueChanged<PriceRuleAdvancedFilter> onFilterApplied;
  final ValueChanged<PriceRuleSortOption> onSortSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), // t4.css:465
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          // `.t4w-search { flex: 1; max-width: 440 }` + `.t4w-grow { flex: 1 }` (t4.css:473-475):
          // ô tìm và khoảng trống chia 1 : 1; khi ô tìm bị kẹp 440, phần dư nằm trong `Row`
          // con nên nút sắp xếp vẫn sát mép phải (review R1).
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440), // t4.css:473
                    child: SizedBox(
                      height: 40, // t4.css:474
                      child: VSearchBar(
                        key: const Key('input_price_rule_search'),
                        controller: searchController,
                        hintText: 'Tìm theo khách hàng, SĐT, sản phẩm...',
                        onChanged: onSearchChanged,
                        onClear: onClearQuery,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8), // t4.css:472
                PriceRuleFilterPanelAnchor(
                  applied: advancedFilter,
                  onApply: onFilterApplied,
                  builder: (context, controller) => _WideFilterButton(
                    activeCount: advancedFilter.activeCount,
                    onPressed: () => controller.isOpen
                        ? controller.close()
                        : controller.open(),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
          const SizedBox(width: 8), // t4.css:472
          PriceRuleSortMenu(
            selected: sortOption,
            onSelected: onSortSelected,
            style: PriceRuleSortMenuStyle.wide,
            builder: (context, controller) => _WideSortButton(
              sortOption: sortOption,
              onPressed: () =>
                  controller.isOpen ? controller.close() : controller.open(),
            ),
          ),
        ],
      ),
    );
  }
}

class _WideFilterButton extends StatelessWidget {
  const _WideFilterButton({
    required this.activeCount,
    required this.onPressed,
  });

  final int activeCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isActive = activeCount > 0;
    return Semantics(
      button: true,
      label: 'Lọc quy tắc giá',
      child: Material(
        color: isActive ? colors.surfaceBrand : colors.surface,
        borderRadius: BorderRadius.circular(VRadius.input),
        child: InkWell(
          key: const Key('btn_price_rule_filter'),
          onTap: onPressed,
          hoverColor: isActive ? colors.surfaceBrand : VColors.neutral50,
          borderRadius: BorderRadius.circular(VRadius.input),
          child: Container(
            constraints: const BoxConstraints(minHeight: 40), // t4.css:469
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
                  size: 18, // t4.css:471
                  color: isActive ? colors.primary : colors.textSecondary,
                ),
                const SizedBox(width: 6), // t4.css:469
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
                    constraints: const BoxConstraints(
                      minWidth: 20,
                      minHeight: 20,
                    ), // t4.css:474
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(VRadius.pill),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$activeCount',
                      style: VTypography.caption.copyWith(
                        height: 20 / 12,
                        fontWeight: FontWeight.w600,
                        color: colors.textInverse,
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

class _WideSortButton extends StatelessWidget {
  const _WideSortButton({required this.sortOption, required this.onPressed});

  final PriceRuleSortOption sortOption;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(VRadius.input),
      child: InkWell(
        key: const Key('btn_price_rule_sort'),
        onTap: onPressed,
        hoverColor: VColors.neutral50,
        borderRadius: BorderRadius.circular(VRadius.input),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40), // t4.css:469
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(VRadius.input),
            border: Border.all(color: colors.borderInput),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              VIcon(
                icon: VIcons.swapVert,
                size: 18, // t4.css:471
                color: colors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                'Sắp xếp: ${sortOption.label}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.bodyDefault.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(width: 6),
              VIcon(
                icon: VIcons.chevronDown,
                size: 18,
                color: colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WideTableArea extends StatelessWidget {
  const _WideTableArea({
    required this.state,
    required this.branch,
    required this.scrollController,
    required this.selectedId,
    required this.onOpen,
    required this.onCreate,
    required this.onClearQuery,
  });

  final PriceRuleListState state;
  final PriceRuleListBodyBranch branch;
  final ScrollController scrollController;
  final String? selectedId;
  final ValueChanged<String> onOpen;
  final VoidCallback onCreate;
  final VoidCallback onClearQuery;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    switch (branch) {
      case PriceRuleListBodyBranch.noPermission:
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: PriceRuleListNoPermissionView(),
          ),
        );
      case PriceRuleListBodyBranch.noResult:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: PriceRuleNoResultView(
              query: state.query,
              onClearQuery: onClearQuery,
              onClearFilters: () =>
                  context.read<PriceRuleListCubit>().clearFilters(),
            ),
          ),
        );
      case PriceRuleListBodyBranch.empty:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: PriceRuleListEmptyView(
              onCreate: state.canCreate ? onCreate : null,
            ),
          ),
        );
      case PriceRuleListBodyBranch.pageError:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: PriceRuleListErrorView(
              onRetry: () => context.read<PriceRuleListCubit>().refresh(),
            ),
          ),
        );
      case PriceRuleListBodyBranch.skeleton:
        return LayoutBuilder(
          builder: (context, constraints) {
            final layout = priceRuleTableLayout(constraints.maxWidth - 40);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _WideTableHeader(layout: layout),
                Expanded(
                  child: VSkeletonScope(
                    child: ListView.builder(
                      itemCount: 8,
                      itemBuilder: (_, i) => _WideSkeletonRow(
                        layout: layout,
                        isLast: i == 7,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      case PriceRuleListBodyBranch.list:
        final items = state.items;
        final isLoadMoreError = state is PriceRuleListError;
        final showLoadMoreSkel = !isLoadMoreError && !state.hasReachedMax;
        final extraRow = isLoadMoreError || showLoadMoreSkel ? 1 : 0;

        return LayoutBuilder(
          builder: (context, constraints) {
            final layout = priceRuleTableLayout(constraints.maxWidth - 40);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _WideTableHeader(layout: layout),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: items.length + extraRow,
                    itemBuilder: (context, index) {
                      if (index < items.length) {
                        final rule = items[index];
                        final isLast = index == items.length - 1 && extraRow == 0;
                        return _PriceRuleTableRow(
                          rule: rule,
                          layout: layout,
                          selected: selectedId == rule.id,
                          isLast: isLast,
                          onTap: () => onOpen(rule.id),
                        );
                      }
                      if (isLoadMoreError) {
                        return PriceRuleLoadMoreError(
                          wide: true,
                          onRetry: () =>
                              context.read<PriceRuleListCubit>().fetchRules(),
                        );
                      }
                      return VSkeletonScope(
                        child: _WideSkeletonRow(layout: layout, isLast: true),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ), // t4.css:502
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: colors.borderDefault),
                    ),
                  ),
                  child: Text.rich(
                    TextSpan(
                      style: VTypography.bodySmall.copyWith(
                        height: 20 / 13,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      children: [
                        const TextSpan(text: 'Hiển thị '),
                        TextSpan(
                          text: '${items.length}',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        TextSpan(text: ' / ${state.totalCount} giá riêng'),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
    }
  }
}

class _WideTableHeader extends StatelessWidget {
  const _WideTableHeader({required this.layout});

  final PriceRuleTableLayout layout;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final style = VTypography.caption.copyWith(
      height: 18 / 12,
      fontWeight: FontWeight.w600,
      color: colors.textSecondary,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8), // t4.css:480
      decoration: BoxDecoration(
        color: VColors.neutral50,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: layout.customerWidth,
            child: Text('Khách hàng', style: style),
          ),
          const SizedBox(width: _colGap),
          SizedBox(
            width: layout.productWidth,
            child: Text('Sản phẩm', style: style),
          ),
          const SizedBox(width: _colGap),
          SizedBox(
            width: _colPriceW,
            child: Text('Giá riêng', textAlign: TextAlign.right, style: style),
          ),
          if (layout.showListPrice) ...[
            const SizedBox(width: _colGap),
            SizedBox(
              width: _colListW,
              child: Text(
                'Giá niêm yết',
                textAlign: TextAlign.right,
                style: style,
              ),
            ),
          ],
          if (layout.showEffective) ...[
            const SizedBox(width: _colGap),
            SizedBox(
              width: _colEffW,
              child: Text('Hiệu lực', style: style),
            ),
          ],
          const SizedBox(width: _colGap),
          SizedBox(
            width: _colStatusW,
            child: Text('Trạng thái', style: style),
          ),
          const SizedBox(width: _colGap),
          const SizedBox(width: _colChevronW),
        ],
      ),
    );
  }
}

class _PriceRuleTableRow extends StatefulWidget {
  const _PriceRuleTableRow({
    required this.rule,
    required this.layout,
    required this.selected,
    required this.isLast,
    required this.onTap,
  });

  final CustomerPriceRuleListItemDto rule;
  final PriceRuleTableLayout layout;
  final bool selected;
  final bool isLast;
  final VoidCallback onTap;

  @override
  State<_PriceRuleTableRow> createState() => _PriceRuleTableRowState();
}

class _PriceRuleTableRowState extends State<_PriceRuleTableRow> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final rule = widget.rule;
    final layout = widget.layout;
    final below = isBelowFloor(rule);
    final listPrice = rule.validationOutcome.listPrice;

    final bgColor = widget.selected
        ? colors.surfaceBrand
        : _hovered
        ? VColors.neutral50
        : Colors.transparent;

    return Semantics(
      button: true,
      label: '${rule.customer.displayName}, ${rule.productUnit.productName}',
      child: FocusableActionDetector(
        key: ValueKey('price_rule_row_${rule.id}'),
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: bgColor,
                border: widget.isLast
                    ? null
                    : Border(bottom: BorderSide(color: colors.borderDefault)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ), // t4.css:477
                child: Row(
                  children: [
                    SizedBox(
                      width: layout.customerWidth,
                      child: Row(
                        children: [
                          VAvatar(
                            name: rule.customer.displayName,
                            size: 32,
                            textSize: 12,
                            backgroundColor: colors.successBg,
                            foregroundColor: colors.primary,
                          ),
                          const SizedBox(width: 10), // t4.css:490
                          Expanded(
                            child: Text(
                              rule.customer.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: VTypography.bodyDefault.copyWith(
                                height: 22 / 14,
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: _colGap),
                    SizedBox(
                      width: layout.productWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rule.productUnit.productName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VTypography.bodyDefault.copyWith(
                              height: 22 / 14,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                          Text(
                            'Đơn vị: ${rule.productUnit.unitName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VTypography.bodySmall.copyWith(
                              height: 20 / 13,
                              fontWeight: FontWeight.w500,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: _colGap),
                    SizedBox(
                      width: _colPriceW,
                      child: Text(
                        MoneyFormatter.format(
                          amountMinor: rule.price.amountMinor,
                          currencyCode: rule.price.currencyCode,
                        ),
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.bodyDefaultMono.copyWith(
                          height: 22 / 14,
                          fontWeight: FontWeight.w600,
                          color: below ? colors.danger : colors.textPrimary,
                        ),
                      ),
                    ),
                    if (layout.showListPrice) ...[
                      const SizedBox(width: _colGap),
                      SizedBox(
                        width: _colListW,
                        child: Text(
                          listPrice != null
                              ? MoneyFormatter.format(
                                  amountMinor: listPrice.amountMinor,
                                  currencyCode: listPrice.currencyCode,
                                )
                              : '—',
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.bodyDefaultMono.copyWith(
                            height: 22 / 14,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                    if (layout.showEffective) ...[
                      const SizedBox(width: _colGap),
                      SizedBox(
                        width: _colEffW,
                        child: Text(
                          effectiveText(rule.effectivePeriod),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.bodySmall.copyWith(
                            height: 22 / 13,
                            color: colors.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: _colGap),
                    SizedBox(
                      width: _colStatusW,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PriceRuleStatusBadge(status: rule.derivedStatus),
                          if (below) ...[
                            const SizedBox(height: 4), // t4.css:508
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                VIcon(
                                  icon: VIcons.warning,
                                  size: 14, // t4.css:510
                                  color: colors.danger,
                                ),
                                const SizedBox(width: 4), // t4.css:509
                                Flexible(
                                  child: Text(
                                    'Dưới giá sàn',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: VTypography.caption.copyWith(
                                      height: 18 / 12,
                                      fontWeight: FontWeight.w600,
                                      color: colors.danger,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: _colGap),
                    SizedBox(
                      width: _colChevronW,
                      child: Opacity(
                        opacity: _hovered || _focused ? 1 : 0,
                        child: VIcon(
                          icon: VIcons.chevronRight,
                          size: 18, // t4.css:500
                          color: colors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WideSkeletonRow extends StatelessWidget {
  const _WideSkeletonRow({required this.layout, required this.isLast});

  final PriceRuleTableLayout layout;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: layout.customerWidth,
              child: const Row(
                children: [
                  VSkeleton.circle(size: 32),
                  SizedBox(width: 10),
                  Flexible(
                    child: VSkeleton(width: 140, height: 14, borderRadius: 4),
                  ),
                ],
              ),
            ),
            const SizedBox(width: _colGap),
            SizedBox(
              width: layout.productWidth,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VSkeleton(width: 160, height: 14, borderRadius: 4),
                  SizedBox(height: 6),
                  VSkeleton(width: 72, height: 12, borderRadius: 4),
                ],
              ),
            ),
            const SizedBox(width: _colGap),
            const SizedBox(
              width: _colPriceW,
              child: Align(
                alignment: Alignment.centerRight,
                child: VSkeleton(width: 80, height: 14, borderRadius: 4),
              ),
            ),
            if (layout.showListPrice) ...[
              const SizedBox(width: _colGap),
              const SizedBox(
                width: _colListW,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: VSkeleton(width: 72, height: 14, borderRadius: 4),
                ),
              ),
            ],
            if (layout.showEffective) ...[
              const SizedBox(width: _colGap),
              const SizedBox(
                width: _colEffW,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: VSkeleton(width: 150, height: 12, borderRadius: 4),
                ),
              ),
            ],
            const SizedBox(width: _colGap),
            const SizedBox(
              width: _colStatusW,
              child: Align(
                alignment: Alignment.centerLeft,
                child: VSkeleton(width: 90, height: 20, borderRadius: 10),
              ),
            ),
            const SizedBox(width: _colGap),
            const SizedBox(width: _colChevronW),
          ],
        ),
      ),
    );
  }
}
