// SP-01 iPhone (chốt 2026-12-03): hàng phẳng, nút "Tồn kho", chip có số riêng.
// Chuẩn: prototype `app/list.js` + `styles/t2.css` (.t2l).
import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models.dart';
import '../../../logic/product_list_cubit.dart';
import '../../../logic/product_list_filter.dart';
import '../../../logic/product_list_state.dart';
import '../../../logic/product_list_view.dart';
import '../../utils/catalog_currency_formatters.dart';
import 'product_list_parts.dart';

const _statusFilters = [
  ProductListFilter.all,
  ProductListFilter.readyToSell,
  ProductListFilter.incomplete,
  ProductListFilter.inactive,
];

const _tabular = [FontFeature.tabularFigures()];

class ProductListNarrow extends StatelessWidget {
  const ProductListNarrow({
    super.key,
    required this.scrollController,
    required this.onSearch,
    required this.onOpen,
    required this.onCreate,
    required this.onRefresh,
    required this.onStockFilter,
    this.selectedId,
  });

  final ScrollController scrollController;
  final ValueChanged<String> onSearch;
  final ValueChanged<ProductListItemDto> onOpen;
  final VoidCallback onCreate;
  final Future<void> Function() onRefresh;
  final VoidCallback onStockFilter;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final cubit = context.read<ProductListCubit>();

    return BlocBuilder<ProductListCubit, ProductListState>(
      builder: (context, state) {
        return ColoredBox(
          color: colors.surface,
          child: SafeArea(
            bottom: false,
            child: ColoredBox(
              color: colors.background,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(total: cubit.globalTotalCount ?? 0),
                  ColoredBox(
                    color: colors.surface,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        VSpacing.space4,
                        0,
                        VSpacing.space4,
                        VSpacing.space2,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: ProductSearchField(
                              initial: cubit.criteria.keyword ?? '',
                              onChanged: onSearch,
                            ),
                          ),
                          const SizedBox(width: VSpacing.space2),
                          _StockFilterButton(filter: cubit.filter, onTap: onStockFilter),
                        ],
                      ),
                    ),
                  ),
                  _StatusChips(cubit: cubit),
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(child: _body(context, cubit, state)),
                        Positioned(
                          right: VSpacing.space4,
                          bottom: VSpacing.space4,
                          child: _CreateFab(onTap: onCreate),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, ProductListCubit cubit, ProductListState state) {
    if (state is ProductListError) {
      return ProductListErrorView(
        message: state.message,
        onRetry: state.canRetry ? cubit.retry : null,
      );
    }

    final loading = state is ProductListLoading ? state : null;
    if (state is ProductListInitial || (loading != null && loading.isFirstLoad)) {
      return VSkeletonScope(
        child: ListView.builder(
          controller: scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: 8,
          itemBuilder: (context, index) => _RowFrame(
            isFirst: index == 0,
            isLast: index == 7,
            child: const ProductListRowSkeleton(),
          ),
        ),
      );
    }

    final loaded = state is ProductListLoaded ? state : null;
    final items = loaded?.items ?? loading!.items;
    if (items.isEmpty && loaded != null) {
      return ProductListEmptyView(
        copy: productListEmptyCopy(
          filter: cubit.filter,
          hasProducts: (cubit.globalTotalCount ?? 0) > 0,
        ),
        onCreate: onCreate,
      );
    }

    final loadingMore = loading != null;
    final reachedMax = loaded?.hasReachedMax ?? false;
    final tail = loadingMore || reachedMax ? 1 : 0;
    final colors = context.vColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(VSpacing.space4, 10, VSpacing.space4, 6),
          child: ProductShownCountText(
            shown: items.length,
            total: loaded?.totalCount ?? loading?.totalCount,
            reachedMax: reachedMax,
            style: VTypography.caption.copyWith(
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            displacement: VSpacing.space2,
            child: ListView.builder(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 88), // t2.css:1147
              itemCount: items.length + tail,
              itemBuilder: (context, index) {
                if (index >= items.length) {
                  // Chỉ khung xương mới có hoạt ảnh; danh sách đứng yên khi không tải.
                  if (loadingMore) {
                    return VSkeletonScope(
                      child: Column(
                        children: [
                          for (var i = 0; i < 3; i++)
                            _RowFrame(
                              isFirst: false,
                              isLast: i == 2,
                              child: const ProductListRowSkeleton(),
                            ),
                        ],
                      ),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: VSpacing.space4),
                    child: Text(
                      'Đã ở cuối danh sách',
                      textAlign: TextAlign.center,
                      style: VTypography.bodySmall.copyWith(color: colors.textSecondary),
                    ),
                  );
                }
                final item = items[index];
                return _RowFrame(
                  isFirst: index == 0,
                  isLast: index == items.length - 1 && !loadingMore,
                  child: ProductListRowNarrow(
                    key: ValueKey('product_row_${item.id}'),
                    item: item,
                    selected: item.id == selectedId,
                    onTap: () => onOpen(item),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      color: colors.surface,
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: VSpacing.space4),
      alignment: Alignment.centerLeft,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sản phẩm',
            style: VTypography.headingH3.copyWith(
              fontWeight: FontWeight.w700,
              height: 24 / 18,
              color: colors.textPrimary,
            ),
          ),
          Text(
            '$total sản phẩm',
            style: VTypography.caption.copyWith(height: 16 / 12, color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// Đang lọc tồn → nhãn bộ lọc, nền brand.
class _StockFilterButton extends StatelessWidget {
  const _StockFilterButton({required this.filter, required this.onTap});

  final ProductListFilter filter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final on = filter == ProductListFilter.inStock || filter == ProductListFilter.outOfStock;
    final radius = BorderRadius.circular(VRadius.input);
    return Material(
      color: on ? colors.surfaceBrand : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: on ? colors.borderBrand : colors.borderStrong),
      ),
      child: InkWell(
        key: const Key('btn_product_stock_filter'),
        borderRadius: radius,
        onTap: onTap,
        child: Semantics(
          button: true,
          child: Container(
            constraints: const BoxConstraints(minHeight: VSpacing.minTouchTarget, maxWidth: 140),
            padding: const EdgeInsets.symmetric(horizontal: VSpacing.space3),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                VIcon(
                  icon: VIcons.tune,
                  size: 18,
                  color: on ? colors.textBrand : colors.textSecondary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    on ? filter.label : 'Tồn kho',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: on ? colors.textBrand : colors.textPrimary,
                    ),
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

class _StatusChips extends StatelessWidget {
  const _StatusChips({required this.cubit});

  final ProductListCubit cubit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final counts = <ProductListFilter, int?>{
      ProductListFilter.all: cubit.globalTotalCount,
      ProductListFilter.readyToSell: cubit.readyToSellCount,
      ProductListFilter.incomplete: cubit.incompleteCount,
      ProductListFilter.inactive: cubit.inactiveCount,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(VSpacing.space4, 0, VSpacing.space4, 10),
        child: Row(
          children: [
            for (final (i, f) in _statusFilters.indexed) ...[
              if (i > 0) const SizedBox(width: 6),
              _StatusChip(
                key: ValueKey('chip_product_${f.name}'),
                filter: f,
                count: counts[f],
                selected: cubit.filter == f,
                onTap: () => cubit.selectFilter(f),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    super.key,
    required this.filter,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final ProductListFilter filter;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final countColor = selected
        ? VColors.primary100
        : (filter == ProductListFilter.incomplete ? colors.warning : colors.textMuted);
    final radius = BorderRadius.circular(VRadius.pill);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.primary : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: selected ? colors.primary : colors.borderStrong),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: VSpacing.controlCompact),
            padding: const EdgeInsets.only(left: 12, right: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  filter.label,
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: selected ? colors.textInverse : colors.textPrimary,
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: 6),
                  Text('$count', style: VTypography.caption.copyWith(color: countColor)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Khối danh sách: nền trắng, viền trên / dưới, vạch giữa thụt sau ảnh.
class _RowFrame extends StatelessWidget {
  const _RowFrame({required this.isFirst, required this.isLast, required this.child});

  final bool isFirst;
  final bool isLast;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final line = ColoredBox(color: colors.borderDefault, child: const SizedBox(height: 1));
    return ColoredBox(
      color: colors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isFirst) line else Padding(padding: const EdgeInsets.only(left: 68), child: line),
          child,
          if (isLast) line,
        ],
      ),
    );
  }
}

class ProductListRowNarrow extends StatelessWidget {
  const ProductListRowNarrow({
    super.key,
    required this.item,
    required this.onTap,
    this.selected = false,
  });

  final ProductListItemDto item;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final off = item.businessStatus != ProductBusinessStatus.active;
    final inactive = item.businessStatus == ProductBusinessStatus.inactive;
    final subtitle = productListSubtitle(item);
    final stock = productStockTextNarrow(item);
    Widget dim(Widget child) => off ? Opacity(opacity: 0.6, child: child) : child;

    return Semantics(
      button: true,
      selected: selected,
      label: item.name,
      child: Material(
        color: selected ? colors.surfaceBrand : colors.surface,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 63), // 64 tính cả viền dưới
            padding: const EdgeInsets.symmetric(horizontal: VSpacing.space4, vertical: 10),
            child: LayoutBuilder(
              builder: (context, box) => Row(
                children: [
                  dim(ProductThumb(imageUrl: item.primaryImageUrl)),
                  const SizedBox(width: VSpacing.space3),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LayoutBuilder(
                          builder: (context, line) => Row(
                            children: [
                              Flexible(
                                child: dim(
                                  Text(
                                    item.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: VTypography.bodyDefault.copyWith(
                                      fontWeight: FontWeight.w600,
                                      height: 20 / 14,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                              if (inactive) ...[
                                const SizedBox(width: 6),
                                ConstrainedBox(
                                  constraints: BoxConstraints(maxWidth: line.maxWidth * 0.6),
                                  child: const FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: ProductInactiveTag(),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (subtitle.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VTypography.caption.copyWith(
                              fontWeight: FontWeight.w400,
                              height: 17 / 12,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: VSpacing.space3),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth * 0.42),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        FittedBox(fit: BoxFit.scaleDown, child: _price(colors)),
                        if (stock != null) ...[
                          const SizedBox(height: 2),
                          FittedBox(fit: BoxFit.scaleDown, child: _stock(colors, stock)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _price(VColorScheme colors) {
    if (item.listAfterVat == null) {
      return Text(
        'Chưa có giá',
        style: VTypography.caption.copyWith(fontWeight: FontWeight.w500, color: colors.textMuted),
      );
    }
    return Text(
      formatCatalogCurrency(item.listAfterVat),
      style: VTypography.bodyDefault.copyWith(
        fontWeight: FontWeight.w700,
        height: 20 / 14,
        fontFeatures: _tabular,
        color: colors.textPrimary,
      ),
    );
  }

  Widget _stock(VColorScheme colors, ProductStockText stock) {
    final out = stock.tone == ProductStockTone.out;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: switch (stock.tone) {
              ProductStockTone.normal => colors.success,
              ProductStockTone.out => VColors.yellow400,
              ProductStockTone.muted => VColors.neutral300,
            },
          ),
        ),
        const SizedBox(width: 5),
        Text(
          stock.text,
          style: VTypography.caption.copyWith(
            fontWeight: out ? FontWeight.w600 : FontWeight.w500,
            height: 17 / 12,
            fontFeatures: _tabular,
            color: out ? colors.warning : colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Dòng khung khi đang tải.
class ProductListRowSkeleton extends StatelessWidget {
  const ProductListRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.vColors.surface,
      constraints: const BoxConstraints(minHeight: 63), // 64 tính cả viền dưới
      padding: const EdgeInsets.symmetric(horizontal: VSpacing.space4, vertical: 10),
      child: const Row(
        children: [
          VSkeleton(width: 40, height: 40, borderRadius: VRadius.r8),
          SizedBox(width: VSpacing.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VSkeleton(width: 170, height: 14),
                SizedBox(height: 6),
                VSkeleton(width: 110, height: 12),
              ],
            ),
          ),
          SizedBox(width: VSpacing.space3),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              VSkeleton(width: 72, height: 14),
              SizedBox(height: 6),
              VSkeleton(width: 44, height: 12),
            ],
          ),
        ],
      ),
    );
  }
}

class _CreateFab extends StatelessWidget {
  const _CreateFab({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final radius = BorderRadius.circular(VRadius.r16);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: radius, boxShadow: VShadows.e2),
      child: Material(
        color: colors.primary,
        shape: RoundedRectangleBorder(borderRadius: radius),
        child: Semantics(
          button: true,
          label: 'Tạo sản phẩm',
          child: InkWell(
            key: const Key('btn_create_product'),
            borderRadius: radius,
            onTap: onTap,
            child: SizedBox(
              width: 56,
              height: 56,
              child: Center(
                child: VIcon(icon: VIcons.add, size: 26, color: colors.textInverse),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
