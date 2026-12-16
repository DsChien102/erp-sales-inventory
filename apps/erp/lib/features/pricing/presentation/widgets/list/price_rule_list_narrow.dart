import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/formatting/money_formatter.dart';
import '../../../data/models.dart';
import '../../../logic/price_rule_list_cubit.dart';
import '../../../logic/price_rule_list_filters.dart';
import '../../../logic/price_rule_list_state.dart';
import '../../../logic/price_rule_list_view.dart';
import '../filter/price_rule_sort_menu.dart';
import 'price_rule_list_parts.dart';

const _quickOptions = [
  (CustomerPriceRuleQuickFilter.all, 'Tất cả'),
  (CustomerPriceRuleQuickFilter.applying, 'Đang áp dụng'),
  (CustomerPriceRuleQuickFilter.belowFloor, 'Dưới giá sàn'),
];

/// PR-01 Danh sách giá riêng — bố cục iPhone (`app/list.js`, `.t4m*`).
class PriceRuleListNarrow extends StatelessWidget {
  const PriceRuleListNarrow({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.scrollController,
    required this.onOpen,
    required this.onCreate,
    required this.onFilter,
    required this.onSortSelected,
    required this.onBack,
    required this.onRefresh,
    required this.onClearQuery,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final ScrollController scrollController;
  final ValueChanged<String> onOpen;
  final VoidCallback onCreate;
  final VoidCallback onFilter;
  final ValueChanged<PriceRuleSortOption> onSortSelected;
  final VoidCallback onBack;
  final Future<void> Function() onRefresh;
  final VoidCallback onClearQuery;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return BlocBuilder<PriceRuleListCubit, PriceRuleListState>(
      builder: (context, state) {
        final branch = priceRuleListBodyBranch(state);
        final isInitialError = branch == PriceRuleListBodyBranch.pageError;
        final isEmptyWithAction = branch == PriceRuleListBodyBranch.empty;
        final showFab = !isInitialError && state.canCreate && !isEmptyWithAction;
        final overallCount = state.overallCount ?? 0;

        return ColoredBox(
          color: colors.background,
          child: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _NarrowHeader(
                      overallCount: overallCount,
                      onBack: onBack,
                    ),
                    if (isInitialError)
                      Expanded(
                        child: Center(
                          child: PriceRuleListErrorView(
                            onRetry: () =>
                                context.read<PriceRuleListCubit>().refresh(),
                          ),
                        ),
                      )
                    else ...[
                      _NarrowToolsRow(
                        searchController: searchController,
                        onSearchChanged: onSearchChanged,
                        onClearQuery: onClearQuery,
                        activeFilterCount: state.advancedFilter.activeCount,
                        onFilter: onFilter,
                      ),
                      _NarrowQuickChips(
                        state: state,
                        onSelect: (f) => context
                            .read<PriceRuleListCubit>()
                            .applyQuickFilter(f),
                      ),
                      if (state.advancedFilter.activeCount > 0)
                        _NarrowActiveFilterBar(
                          labels: activeFilterLabels(state.advancedFilter),
                          onClear: () =>
                              context.read<PriceRuleListCubit>().clearFilters(),
                        ),
                      Expanded(
                        child: _NarrowBody(
                          state: state,
                          branch: branch,
                          scrollController: scrollController,
                          onOpen: onOpen,
                          onCreate: onCreate,
                          onSortSelected: onSortSelected,
                          onRefresh: onRefresh,
                          onClearQuery: onClearQuery,
                        ),
                      ),
                    ],
                  ],
                ),
                if (showFab)
                  Positioned(
                    right: 16, // t4.css:857
                    bottom: 16,
                    child: _CreateFab(onPressed: onCreate),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NarrowHeader extends StatelessWidget {
  const _NarrowHeader({required this.overallCount, required this.onBack});

  final int overallCount;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      color: colors.surface,
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 4), // t4.css:800
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PriceRuleBackMoreButton(onPressed: onBack),
          Text(
            'Giá riêng',
            style: VTypography.headingH2.copyWith(
              fontSize: 22, // t4.css:801
              height: 32 / 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: colors.textPrimary,
            ),
          ),
          Text(
            '$overallCount giá riêng',
            style: VTypography.caption.copyWith(
              height: 16 / 12,
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _NarrowToolsRow extends StatelessWidget {
  const _NarrowToolsRow({
    required this.searchController,
    required this.onSearchChanged,
    required this.onClearQuery,
    required this.activeFilterCount,
    required this.onFilter,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearQuery;
  final int activeFilterCount;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      color: colors.surface,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10), // t4.css:806
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 44, // t4.css:807
              child: VSearchBar(
                key: const Key('input_price_rule_search'),
                controller: searchController,
                hintText: 'Tìm khách hàng, sản phẩm...',
                onChanged: onSearchChanged,
                onClear: onClearQuery,
              ),
            ),
          ),
          const SizedBox(width: VSpacing.space2), // t4.css:806
          _NarrowFilterButton(
            activeCount: activeFilterCount,
            onPressed: onFilter,
          ),
        ],
      ),
    );
  }
}

class _NarrowFilterButton extends StatelessWidget {
  const _NarrowFilterButton({
    required this.activeCount,
    required this.onPressed,
  });

  final int activeCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isOn = activeCount > 0;
    final label = isOn ? 'Lọc · $activeCount' : 'Lọc';
    final semantic = isOn
        ? 'Lọc giá riêng, đang lọc $activeCount'
        : 'Lọc giá riêng';

    return Semantics(
      button: true,
      label: semantic,
      child: Material(
        color: isOn ? colors.surfaceBrand : colors.surface,
        borderRadius: BorderRadius.circular(VRadius.input),
        child: InkWell(
          key: const Key('btn_price_rule_filter'),
          onTap: onPressed,
          borderRadius: BorderRadius.circular(VRadius.input),
          child: Container(
            height: 44, // t4.css:808
            padding: const EdgeInsets.symmetric(horizontal: 12), // t4.css:808
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(VRadius.input),
              border: Border.all(
                color: isOn ? colors.borderBrand : colors.borderStrong,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                VIcon(
                  icon: VIcons.tune,
                  size: 18, // t4.css:809
                  color: isOn ? colors.textBrand : colors.textSecondary,
                ),
                const SizedBox(width: 6), // t4.css:808
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isOn ? colors.textBrand : colors.textPrimary,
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

class _NarrowQuickChips extends StatelessWidget {
  const _NarrowQuickChips({required this.state, required this.onSelect});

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
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10), // t4.css:812
        child: Row(
          children: [
            for (var i = 0; i < _quickOptions.length; i++) ...[
              if (i > 0) const SizedBox(width: 6), // t4.css:812
              _NarrowQuickChip(
                filter: _quickOptions[i].$1,
                label: _quickOptions[i].$2,
                count: counts?.of(_quickOptions[i].$1),
                selected: state.quickFilter == _quickOptions[i].$1,
                onTap: () => onSelect(_quickOptions[i].$1),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NarrowQuickChip extends StatelessWidget {
  const _NarrowQuickChip({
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
    final countColor = selected
        ? VColors.primary100
        : isDanger
        ? colors.danger
        : colors.textMuted;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.primary : colors.surface,
        borderRadius: BorderRadius.circular(VRadius.pill),
        child: InkWell(
          key: ValueKey('price_rule_quick_${filter.name}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(VRadius.pill),
          child: Container(
            constraints: const BoxConstraints(minHeight: 34), // t4.css:814
            padding: const EdgeInsets.fromLTRB(12, 0, 10, 0), // t4.css:814
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(VRadius.pill),
              border: Border.all(
                color: selected ? colors.primary : colors.borderStrong,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: selected ? colors.textInverse : colors.textPrimary,
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: 6), // t4.css:814
                  Text(
                    '$count',
                    style: VTypography.caption.copyWith(
                      color: countColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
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

class _NarrowActiveFilterBar extends StatelessWidget {
  const _NarrowActiveFilterBar({required this.labels, required this.onClear});

  final List<String> labels;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 2, 8, 2), // t4.css:819
      decoration: BoxDecoration(
        color: colors.surfaceBrand,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                style: VTypography.caption.copyWith(
                  height: 16 / 12,
                  color: colors.textSecondary,
                ),
                children: [
                  const TextSpan(text: 'Đang lọc: '),
                  TextSpan(
                    text: labels.join(' · '),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8), // t4.css:819
          InkWell(
            onTap: onClear,
            borderRadius: BorderRadius.circular(VRadius.r8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40), // t4.css:822
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Center(
                  child: Text(
                    'Xóa lọc',
                    style: VTypography.caption.copyWith(
                      height: 16 / 12,
                      fontWeight: FontWeight.w600,
                      color: colors.textBrand,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NarrowBody extends StatelessWidget {
  const _NarrowBody({
    required this.state,
    required this.branch,
    required this.scrollController,
    required this.onOpen,
    required this.onCreate,
    required this.onSortSelected,
    required this.onRefresh,
    required this.onClearQuery,
  });

  final PriceRuleListState state;
  final PriceRuleListBodyBranch branch;
  final ScrollController scrollController;
  final ValueChanged<String> onOpen;
  final VoidCallback onCreate;
  final ValueChanged<PriceRuleSortOption> onSortSelected;
  final Future<void> Function() onRefresh;
  final VoidCallback onClearQuery;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    switch (branch) {
      case PriceRuleListBodyBranch.skeleton:
        return ListView(
          padding: const EdgeInsets.only(top: 4, bottom: 96),
          children: [
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.symmetric(
                  horizontal: BorderSide(color: colors.borderDefault),
                ),
              ),
              child: VSkeletonScope(
                child: Column(
                  children: [
                    for (var i = 0; i < 7; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 68, // t4.css:832
                          color: colors.borderDefault,
                        ),
                      _NarrowSkeletonRow(
                        key: ValueKey('price_rule_skeleton_row_$i'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      case PriceRuleListBodyBranch.noPermission:
        return const Center(child: PriceRuleListNoPermissionView());
      case PriceRuleListBodyBranch.noResult:
        return Center(
          child: PriceRuleNoResultView(
            query: state.query,
            onClearQuery: onClearQuery,
            onClearFilters: () =>
                context.read<PriceRuleListCubit>().clearFilters(),
          ),
        );
      case PriceRuleListBodyBranch.empty:
        return Center(
          child: PriceRuleListEmptyView(
            onCreate: state.canCreate ? onCreate : null,
          ),
        );
      case PriceRuleListBodyBranch.pageError:
        return Center(
          child: PriceRuleListErrorView(
            onRetry: () => context.read<PriceRuleListCubit>().refresh(),
          ),
        );
      case PriceRuleListBodyBranch.list:
        final isLoadMoreError = state is PriceRuleListError;
        final showLoadMoreSkel = !isLoadMoreError && !state.hasReachedMax;
        final items = state.items;
        final hasTail = isLoadMoreError || state.hasReachedMax;
        // 0: meta, 1..items.length: rows, + (showLoadMoreSkel ? 1 : 0), + (hasTail ? 1 : 0)
        final totalCount =
            1 + items.length + (showLoadMoreSkel ? 1 : 0) + (hasTail ? 1 : 0);

        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView.builder(
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 96), // t4.css:823
            itemCount: totalCount,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4), // t4.css:830
                  child: _NarrowMetaRow(
                    shownCount: items.length,
                    totalCount: state.totalCount,
                    hasReachedMax: state.hasReachedMax,
                    sortOption: state.sortOption,
                    onSortSelected: onSortSelected,
                  ),
                );
              }
              final itemIdx = index - 1;
              if (itemIdx < items.length) {
                final isFirst = itemIdx == 0;
                final isLast = itemIdx == items.length - 1 && !showLoadMoreSkel;
                return DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border(
                      top: isFirst
                          ? BorderSide(color: colors.borderDefault)
                          : BorderSide.none,
                      bottom: isLast
                          ? BorderSide(color: colors.borderDefault)
                          : BorderSide.none,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!isFirst)
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 68, // t4.css:832
                          color: colors.borderDefault,
                        ),
                      _NarrowRuleRow(
                        rule: items[itemIdx],
                        onTap: () => onOpen(items[itemIdx].id),
                      ),
                    ],
                  ),
                );
              }
              if (showLoadMoreSkel && itemIdx == items.length) {
                return DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border(
                      bottom: BorderSide(color: colors.borderDefault),
                    ),
                  ),
                  child: VSkeletonScope(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < 2; i++) ...[
                          Divider(
                            height: 1,
                            thickness: 1,
                            indent: 68,
                            color: colors.borderDefault,
                          ),
                          const _NarrowSkeletonRow(),
                        ],
                      ],
                    ),
                  ),
                );
              }
              if (isLoadMoreError) {
                return PriceRuleLoadMoreError(
                  wide: false,
                  onRetry: () =>
                      context.read<PriceRuleListCubit>().fetchRules(),
                );
              }
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ), // t4.css:855
                child: Text(
                  'Đã ở cuối danh sách',
                  textAlign: TextAlign.center,
                  style: VTypography.caption.copyWith(
                    height: 16 / 12,
                    color: colors.textMuted,
                  ),
                ),
              );
            },
          ),
        );
    }
  }
}

class _NarrowMetaRow extends StatelessWidget {
  const _NarrowMetaRow({
    required this.shownCount,
    required this.totalCount,
    required this.hasReachedMax,
    required this.sortOption,
    required this.onSortSelected,
  });

  final int shownCount;
  final int totalCount;
  final bool hasReachedMax;
  final PriceRuleSortOption sortOption;
  final ValueChanged<PriceRuleSortOption> onSortSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 8, 2), // t4.css:825
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text.rich(
              TextSpan(
                style: VTypography.caption.copyWith(
                  height: 16 / 12,
                  color: colors.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                children: [
                  const TextSpan(text: 'Hiển thị '),
                  TextSpan(
                    text: '$shownCount',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  if (!hasReachedMax) TextSpan(text: ' / $totalCount'),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8), // t4.css:825
          Flexible(
            child: Align(
              alignment: Alignment.centerRight,
              child: PriceRuleSortMenu(
                selected: sortOption,
                onSelected: onSortSelected,
                style: PriceRuleSortMenuStyle.narrow,
                builder: (context, controller) => InkWell(
                  key: const Key('btn_price_rule_sort'),
                  onTap: () => controller.isOpen
                      ? controller.close()
                      : controller.open(),
                  borderRadius: BorderRadius.circular(VRadius.r8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 36), // t4.css:827
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          VIcon(
                            icon: VIcons.swapVert,
                            size: 16, // t4.css:829
                            color: colors.textBrand,
                          ),
                          const SizedBox(width: 4), // t4.css:827
                          Flexible(
                            child: Text(
                              sortOption.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: VTypography.caption.copyWith(
                                height: 16 / 12,
                                fontWeight: FontWeight.w600,
                                color: colors.textBrand,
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
          ),
        ],
      ),
    );
  }
}

class _NarrowRuleRow extends StatelessWidget {
  const _NarrowRuleRow({required this.rule, required this.onTap});

  final CustomerPriceRuleListItemDto rule;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final off = isRuleOff(rule);
    final below = isBelowFloor(rule);
    final listMinor = rule.validationOutcome.listPrice?.amountMinor;
    final pct = percentVsList(rule.price.amountMinor, listMinor);
    final priceText = MoneyFormatter.format(
      amountMinor: rule.price.amountMinor,
      currencyCode: rule.price.currencyCode,
    );

    Widget wrapOff(Widget child) => off ? Opacity(opacity: 0.6, child: child) : child;

    return Semantics(
      button: true,
      label: '${rule.customer.displayName}, ${rule.productUnit.productName}',
      child: InkWell(
        key: ValueKey('price_rule_row_${rule.id}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // t4.css:831
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              wrapOff(
                VAvatar(
                  name: rule.customer.displayName,
                  size: 40,
                  textSize: 14,
                  backgroundColor: colors.successBg,
                  foregroundColor: colors.primary,
                ),
              ),
              const SizedBox(width: 12), // t4.css:831
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    wrapOff(
                      Text(
                        rule.customer.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.bodyDefault.copyWith(
                          height: 20 / 14,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2), // t4.css:834
                    Text(
                      '${rule.productUnit.productName} · ${rule.productUnit.unitName}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.bodySmall.copyWith(
                        height: 18 / 13,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6), // gap 2 + margin-top 4 (t4.css:837)
                    Wrap(
                      spacing: 8, // t4.css:837
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        PriceRuleStatusDot(status: rule.derivedStatus),
                        Text(
                          effectiveShort(rule.effectivePeriod),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.caption.copyWith(
                            height: 16 / 12,
                            color: colors.textMuted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12), // t4.css:831
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: Padding(
                  padding: const EdgeInsets.only(top: 1), // t4.css:847
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      wrapOff(
                        Text(
                          priceText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.bodyDefaultMono.copyWith(
                            fontSize: 15, // t4.css:848
                            height: 20 / 15,
                            fontWeight: FontWeight.w700,
                            color: below ? colors.danger : colors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2), // t4.css:847
                      if (below)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            VIcon(
                              icon: VIcons.warning,
                              size: 13, // t4.css:853
                              color: colors.danger,
                            ),
                            const SizedBox(width: 4), // t4.css:852
                            Flexible(
                              child: Text(
                                'Dưới giá sàn',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: VTypography.caption.copyWith(
                                  height: 16 / 12,
                                  fontWeight: FontWeight.w600,
                                  color: colors.danger,
                                ),
                              ),
                            ),
                          ],
                        )
                      else if (pct != null && listMinor != null)
                        Text.rich(
                          TextSpan(
                            style: VTypography.caption.copyWith(
                              height: 16 / 12,
                              color: colors.textMuted,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                            children: [
                              TextSpan(
                                text: MoneyFormatter.format(
                                  amountMinor: listMinor,
                                  currencyCode: rule.price.currencyCode,
                                ),
                                style: const TextStyle(
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: VColors.neutral400,
                                ),
                              ),
                              TextSpan(text: ' ${pct > 0 ? '+$pct' : '$pct'}%'),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      else
                        Text(
                          'Chưa có giá niêm yết',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.caption.copyWith(
                            height: 16 / 12,
                            color: colors.textMuted,
                          ),
                        ),
                    ],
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

class _NarrowSkeletonRow extends StatelessWidget {
  const _NarrowSkeletonRow({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VSkeleton.circle(size: 40),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VSkeleton(width: 170, height: 14, borderRadius: 4),
                SizedBox(height: 6),
                VSkeleton(width: 130, height: 12, borderRadius: 4),
                SizedBox(height: 8),
                VSkeleton(width: 96, height: 12, borderRadius: 4),
              ],
            ),
          ),
          SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              VSkeleton(width: 76, height: 14, borderRadius: 4),
              SizedBox(height: 6),
              VSkeleton(width: 56, height: 12, borderRadius: 4),
            ],
          ),
        ],
      ),
    );
  }
}

class _CreateFab extends StatelessWidget {
  const _CreateFab({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Semantics(
      button: true,
      label: 'Thêm giá riêng',
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(VRadius.r16), // t4.css:857
          boxShadow: VShadows.e2,
        ),
        child: Material(
          color: colors.primary,
          borderRadius: BorderRadius.circular(VRadius.r16),
          child: InkWell(
            key: const Key('btn_create_price_rule'),
            onTap: onPressed,
            borderRadius: BorderRadius.circular(VRadius.r16),
            child: SizedBox(
              width: 56, // t4.css:857
              height: 56,
              child: Center(
                child: VIcon(
                  icon: VIcons.add,
                  size: 26, // t4.css:857
                  color: colors.textInverse,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
