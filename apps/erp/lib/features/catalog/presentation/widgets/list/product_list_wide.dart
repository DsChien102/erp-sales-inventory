// SP-01 web: tiêu đề + một thẻ bảng (tab trạng thái, ô tìm, lọc tồn, bảng, chân).
// Chuẩn: prototype `app/list-web.js` + `styles/t2.css` (.t2b, .t2d-table).
import 'dart:math' as math;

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

/// Thẻ bảng hẹp hơn mốc này thì ẩn cột "Thông tin bổ sung".
const double kProductTableHideCustomFieldsBelow = 800;

const _tabular = [FontFeature.tabularFigures()];
const double _columnGap = 16;

const _statusFilters = [
  ProductListFilter.all,
  ProductListFilter.readyToSell,
  ProductListFilter.incomplete,
  ProductListFilter.inactive,
];

enum _Column { product, customFields, price, unit, stock, chevron }

/// `(flex, tối thiểu, canh phải)`; flex 0 = cột cố định.
(double, double, bool) _spec(_Column column, bool compact) => switch (column) {
  _Column.product => (compact ? 1 : 2.4, compact ? 0 : 240, false),
  _Column.customFields => (2, 170, false),
  _Column.price => (compact ? 0 : 1, compact ? 112 : 110, true),
  _Column.unit => (0, 64, false),
  _Column.stock => (compact ? 0 : 0.7, 72, true),
  _Column.chevron => (0, 20, false),
};

/// Chia bề ngang như CSS grid `minmax(min, fr)`.
List<double> _columnWidths(List<_Column> columns, double content, bool compact) {
  final specs = [for (final c in columns) _spec(c, compact)];
  final widths = [for (final s in specs) s.$1 == 0 ? s.$2 : 0.0];
  final frozen = [for (final s in specs) s.$1 == 0];
  final free = content - _columnGap * (columns.length - 1);

  while (true) {
    var used = 0.0;
    var flex = 0.0;
    for (var i = 0; i < specs.length; i++) {
      if (frozen[i]) {
        used += widths[i];
      } else {
        flex += specs[i].$1;
      }
    }
    if (flex == 0) break;
    final unit = math.max(0.0, free - used) / flex;
    var changed = false;
    for (var i = 0; i < specs.length; i++) {
      if (!frozen[i] && specs[i].$1 * unit < specs[i].$2) {
        widths[i] = specs[i].$2;
        frozen[i] = true;
        changed = true;
      }
    }
    if (changed) continue;
    for (var i = 0; i < specs.length; i++) {
      if (!frozen[i]) widths[i] = specs[i].$1 * unit;
    }
    break;
  }
  return widths;
}

class ProductListWide extends StatelessWidget {
  const ProductListWide({
    super.key,
    required this.scrollController,
    required this.onSearch,
    required this.onOpen,
    required this.onCreate,
    required this.compact,
    this.selectedId,
  });

  final ScrollController scrollController;
  final ValueChanged<String> onSearch;
  final ValueChanged<ProductListItemDto> onOpen;
  final VoidCallback onCreate;

  /// Đang mở ngăn chi tiết: 3 cột, lề hẹp.
  final bool compact;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final cubit = context.read<ProductListCubit>();

    return BlocBuilder<ProductListCubit, ProductListState>(
      builder: (context, state) {
        return SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: compact
                    ? const EdgeInsets.fromLTRB(24, 20, 20, 12)
                    : const EdgeInsets.fromLTRB(32, 24, 32, 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sản phẩm',
                            // t2.css:630
                            style: VTypography.headingH3.copyWith(
                              fontSize: 28,
                              height: 40 / 28,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                              color: colors.textPrimary,
                            ),
                          ),
                          Text(
                            '${cubit.globalTotalCount ?? 0} sản phẩm trong cửa hàng',
                            style: VTypography.bodyDefault.copyWith(color: colors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    if (cubit.globalTotalCount != 0) ...[
                      const SizedBox(width: VSpacing.space4),
                      VButton(
                        key: const Key('btn_create_product'),
                        label: 'Tạo sản phẩm',
                        onPressed: onCreate,
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  margin: compact
                      ? const EdgeInsets.fromLTRB(24, 0, 16, 16)
                      : const EdgeInsets.fromLTRB(32, 0, 32, 24),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(VRadius.card),
                  ),
                  foregroundDecoration: BoxDecoration(
                    border: Border.all(color: colors.borderDefault),
                    borderRadius: BorderRadius.circular(VRadius.card),
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: LayoutBuilder(
                      builder: (context, card) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _StatusTabs(cubit: cubit, compact: compact),
                          _Tools(cubit: cubit, compact: compact, onSearch: onSearch),
                          Expanded(
                            child: _body(context, cubit, state, card.maxWidth),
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

  Widget _body(
    BuildContext context,
    ProductListCubit cubit,
    ProductListState state,
    double cardWidth,
  ) {
    if (state is ProductListError) {
      return ProductListErrorView(
        message: state.message,
        onRetry: state.canRetry ? cubit.retry : null,
      );
    }

    final loading = state is ProductListLoading ? state : null;
    final loaded = state is ProductListLoaded ? state : null;
    final firstLoad = state is ProductListInitial || (loading?.isFirstLoad ?? false);
    final items = loaded?.items ?? loading?.items ?? const <ProductListItemDto>[];

    if (items.isEmpty && loaded != null) {
      return ProductListEmptyView(
        copy: productListEmptyCopy(
          filter: cubit.filter,
          hasProducts: (cubit.globalTotalCount ?? 0) > 0,
        ),
        onCreate: onCreate,
      );
    }

    final colors = context.vColors;
    final columns = compact
        ? const [_Column.product, _Column.price, _Column.stock]
        : [
            _Column.product,
            if (cardWidth >= kProductTableHideCustomFieldsBelow) _Column.customFields,
            _Column.price,
            _Column.unit,
            _Column.stock,
            _Column.chevron,
          ];
    final padding = compact ? 16.0 : 20.0;
    final widths = _columnWidths(columns, cardWidth - padding * 2, compact);
    final layout = (columns: columns, widths: widths, padding: padding);
    final loadingMore = loading != null && !firstLoad;
    final reachedMax = loaded?.hasReachedMax ?? false;
    final noteStyle = VTypography.bodySmall.copyWith(color: colors.textSecondary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HeadRow(layout: layout),
        Expanded(
          child: firstLoad
              ? VSkeletonScope(
                  child: ListView.builder(
                    controller: scrollController,
                    padding: EdgeInsets.zero,
                    itemCount: 8,
                    itemBuilder: (context, index) => _SkeletonRow(layout: layout),
                  ),
                )
              : ListView.builder(
                  controller: scrollController,
                  padding: EdgeInsets.zero,
                  itemCount: items.length + (loadingMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= items.length) {
                      return VSkeletonScope(
                        child: Column(
                          children: [
                            for (var i = 0; i < 3; i++) _SkeletonRow(layout: layout),
                          ],
                        ),
                      );
                    }
                    final item = items[index];
                    return _ProductRow(
                      key: ValueKey('product_row_${item.id}'),
                      item: item,
                      layout: layout,
                      selected: item.id == selectedId,
                      divider: index < items.length - 1 || loadingMore,
                      onTap: () => onOpen(item),
                    );
                  },
                ),
        ),
        if (!firstLoad)
          Container(
            padding: EdgeInsets.symmetric(horizontal: padding, vertical: 10),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.borderDefault)),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: VSpacing.space4,
              children: [
                ProductShownCountText(
                  shown: items.length,
                  total: loaded?.totalCount ?? loading?.totalCount,
                  reachedMax: reachedMax,
                  style: noteStyle,
                ),
                Text(
                  loadingMore
                      ? 'Đang tải thêm...'
                      : (reachedMax ? 'Đã ở cuối danh sách' : 'Cuộn xuống để tải thêm'),
                  style: noteStyle,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _StatusTabs extends StatelessWidget {
  const _StatusTabs({required this.cubit, required this.compact});

  final ProductListCubit cubit;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final counts = <ProductListFilter, int?>{
      ProductListFilter.all: cubit.globalTotalCount,
      ProductListFilter.readyToSell: cubit.readyToSellCount,
      ProductListFilter.incomplete: cubit.incompleteCount,
      ProductListFilter.inactive: cubit.inactiveCount,
    };
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: VSpacing.space3),
        child: Row(
          children: [
            for (final (i, f) in _statusFilters.indexed) ...[
              if (i > 0) const SizedBox(width: VSpacing.space1),
              _tab(colors, f, counts[f]),
            ],
          ],
        ),
      ),
    );
  }

  Widget _tab(VColorScheme colors, ProductListFilter f, int? count) {
    final on = cubit.filter == f;
    final warn = f == ProductListFilter.incomplete;
    final gap = compact ? 6.0 : VSpacing.space2;
    return Semantics(
      key: ValueKey('tab_product_${f.name}'),
      button: true,
      selected: on,
      child: InkWell(
        onTap: () => cubit.selectFilter(f),
        child: Stack(
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: VSpacing.space12),
              padding: EdgeInsets.symmetric(
                horizontal: compact ? VSpacing.space2 : VSpacing.space3,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    f.label,
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w600,
                      color: on ? colors.textBrand : colors.textSecondary,
                    ),
                  ),
                  if (count != null) ...[
                    SizedBox(width: gap),
                    Container(
                      constraints: const BoxConstraints(minWidth: 24),
                      padding: const EdgeInsets.symmetric(horizontal: 7),
                      decoration: BoxDecoration(
                        color: on
                            ? colors.surfaceBrand
                            : (warn ? colors.warningBg : VColors.neutral150),
                        borderRadius: BorderRadius.circular(VRadius.pill),
                      ),
                      child: Text(
                        '$count',
                        textAlign: TextAlign.center,
                        style: VTypography.caption.copyWith(
                          height: 20 / 12,
                          color: on
                              ? colors.textBrand
                              : (warn ? colors.warning : colors.textSecondary),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (on)
              Positioned(
                left: VSpacing.space2,
                right: VSpacing.space2,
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

/// Ô tìm (tối đa 440) + nút phân đoạn tồn kho; thu hẹp thì xuống hai hàng.
class _Tools extends StatelessWidget {
  const _Tools({required this.cubit, required this.compact, required this.onSearch});

  final ProductListCubit cubit;
  final bool compact;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 20, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: LayoutBuilder(
        builder: (context, box) => Wrap(
          spacing: VSpacing.space2,
          runSpacing: VSpacing.space2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: compact ? box.maxWidth : math.min(440, math.max(240, box.maxWidth - 340)),
              child: ProductSearchField(
                height: VSpacing.space10,
                initial: cubit.criteria.keyword ?? '',
                onChanged: onSearch,
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _StockSegment(cubit: cubit),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StockSegment extends StatelessWidget {
  const _StockSegment({required this.cubit});

  final ProductListCubit cubit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final current = cubit.filter;
    final stockOn = current == ProductListFilter.inStock || current == ProductListFilter.outOfStock;
    final selected = stockOn ? current : ProductListFilter.all;

    Widget option(ProductListFilter value, int? count) {
      final on = value == selected;
      return Semantics(
        key: ValueKey('seg_product_${value.name}'),
        button: true,
        selected: on,
        child: InkWell(
          borderRadius: BorderRadius.circular(VRadius.r6),
          onTap: () {
            // "Tất cả" chỉ bỏ lọc tồn, không đụng tab trạng thái.
            if (value == ProductListFilter.all && !stockOn) return;
            cubit.selectFilter(value);
          },
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: VSpacing.space3),
            alignment: Alignment.center,
            decoration: on
                ? BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(VRadius.r6),
                    border: Border.all(color: colors.borderDefault),
                    // t2.css:650
                    boxShadow: const [
                      BoxShadow(color: Color(0x140E1116), blurRadius: 2, offset: Offset(0, 1)),
                    ],
                  )
                : null,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value.label,
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: on ? colors.textPrimary : colors.textSecondary,
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: VSpacing.space1),
                  Text(
                    '$count',
                    style: VTypography.caption.copyWith(
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      height: VSpacing.space10,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: VColors.neutral50,
        borderRadius: BorderRadius.circular(VRadius.input),
        border: Border.all(color: colors.borderStrong),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 6, right: 8),
            child: Text(
              'Tồn kho',
              style: VTypography.caption.copyWith(color: colors.textSecondary),
            ),
          ),
          option(ProductListFilter.all, null),
          const SizedBox(width: 2),
          option(ProductListFilter.inStock, cubit.inStockCount),
          const SizedBox(width: 2),
          option(ProductListFilter.outOfStock, cubit.outOfStockCount),
        ],
      ),
    );
  }
}

typedef _Layout = ({List<_Column> columns, List<double> widths, double padding});

/// Xếp ô theo cột đã tính.
Widget _cells(_Layout layout, Widget Function(_Column column) cell) {
  return Row(
    children: [
      for (var i = 0; i < layout.columns.length; i++) ...[
        if (i > 0) const SizedBox(width: _columnGap),
        SizedBox(
          width: layout.widths[i],
          child: Align(
            alignment: _spec(layout.columns[i], false).$3
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: cell(layout.columns[i]),
          ),
        ),
      ],
    ],
  );
}

class _HeadRow extends StatelessWidget {
  const _HeadRow({required this.layout});

  final _Layout layout;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: layout.padding, vertical: VSpacing.space2),
      decoration: BoxDecoration(
        color: VColors.neutral50,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: _cells(
        layout,
        (column) => Text(
          switch (column) {
            _Column.product => 'Sản phẩm',
            _Column.customFields => 'Thông tin bổ sung',
            _Column.price => 'Giá bán',
            _Column.unit => 'ĐVT',
            _Column.stock => 'Tồn kho',
            _Column.chevron => '',
          },
          maxLines: 1,
          style: VTypography.caption.copyWith(color: colors.textSecondary),
        ),
      ),
    );
  }
}

class _ProductRow extends StatefulWidget {
  const _ProductRow({
    super.key,
    required this.item,
    required this.layout,
    required this.selected,
    required this.divider,
    required this.onTap,
  });

  final ProductListItemDto item;
  final _Layout layout;
  final bool selected;
  final bool divider;
  final VoidCallback onTap;

  @override
  State<_ProductRow> createState() => _ProductRowState();
}

class _ProductRowState extends State<_ProductRow> {
  bool _hover = false;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final item = widget.item;
    return Semantics(
      button: true,
      selected: widget.selected,
      child: Material(
        color: widget.selected ? colors.surfaceBrand : colors.surface,
        child: InkWell(
          // Không dùng màu trong suốt / null: InkHighlight giữ độ đục của màu cũ khi màu đổi
          // lúc đang hover (bấm chọn dòng), nên `transparent` vẽ thành đen đặc.
          hoverColor: widget.selected ? colors.surfaceBrand : VColors.neutral50,
          onHover: (value) => setState(() => _hover = value),
          onFocusChange: (value) => setState(() => _focus = value),
          onTap: widget.onTap,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: widget.layout.padding, vertical: 10),
            decoration: BoxDecoration(
              border: Border(
                bottom: widget.divider ? BorderSide(color: colors.borderDefault) : BorderSide.none,
              ),
            ),
            child: _cells(widget.layout, (column) => _cell(colors, item, column)),
          ),
        ),
      ),
    );
  }

  Widget _cell(VColorScheme colors, ProductListItemDto item, _Column column) {
    final none = Text('—', style: VTypography.bodyDefault.copyWith(color: colors.textMuted));
    switch (column) {
      case _Column.product:
        final tradeName = item.tradeName;
        return Row(
          children: [
            ProductThumb(imageUrl: item.primaryImageUrl),
            const SizedBox(width: VSpacing.space3),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  if (item.businessStatus == ProductBusinessStatus.inactive)
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: ProductInactiveTag(),
                    ),
                  if (tradeName != null && tradeName.isNotEmpty)
                    Text(
                      tradeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.bodySmall.copyWith(color: colors.textSecondary),
                    ),
                ],
              ),
            ),
          ],
        );
      case _Column.customFields:
        if (item.customFieldValues.isEmpty) return none;
        return Wrap(
          spacing: VSpacing.space1,
          runSpacing: VSpacing.space1,
          children: [
            for (final cf in item.customFieldValues)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                decoration: BoxDecoration(
                  color: colors.background,
                  border: Border.all(color: colors.borderDefault),
                  borderRadius: BorderRadius.circular(VRadius.pill),
                ),
                child: Text(
                  '${cf.fieldName}: ${productCustomFieldValueText(cf)}',
                  style: VTypography.caption.copyWith(
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
              ),
          ],
        );
      case _Column.price:
        if (item.listAfterVat == null) return none;
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formatCatalogCurrency(item.listAfterVat),
            style: VTypography.bodyDefault.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: _tabular,
              color: colors.textPrimary,
            ),
          ),
        );
      case _Column.unit:
        final unit = item.baseUnit;
        if (unit == null || unit.isEmpty) return none;
        return Text(
          unit.toLowerCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: VTypography.bodySmall.copyWith(color: colors.textSecondary),
        );
      case _Column.stock:
        final stock = productStockText(item);
        if (stock == null) return const SizedBox.shrink();
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            stock.text,
            style: switch (stock.tone) {
              ProductStockTone.normal => VTypography.bodyDefault.copyWith(
                fontWeight: FontWeight.w500,
                color: colors.textPrimary,
              ),
              ProductStockTone.out => VTypography.bodyDefault.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.warning,
              ),
              ProductStockTone.muted => VTypography.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            },
          ),
        );
      case _Column.chevron:
        return Opacity(
          opacity: widget.selected || _hover || _focus ? 1 : 0,
          child: VIcon(icon: VIcons.chevronRight, size: 18, color: colors.textMuted),
        );
    }
  }
}

class _LeftSkeleton extends StatelessWidget {
  const _LeftSkeleton({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Align(
        alignment: Alignment.centerLeft,
        child: VSkeleton(width: width, height: 14),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow({required this.layout});

  final _Layout layout;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: layout.padding, vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.vColors.borderDefault)),
      ),
      child: _cells(
        layout,
        (column) => switch (column) {
          _Column.product => const Row(
            children: [
              VSkeleton(width: 40, height: 40, borderRadius: VRadius.r8),
              SizedBox(width: VSpacing.space3),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VSkeleton(width: 180, height: 14),
                    SizedBox(height: 6),
                    VSkeleton(width: 110, height: 12),
                  ],
                ),
              ),
            ],
          ),
          _Column.customFields => const VSkeleton(width: 120, height: 18, borderRadius: 9),
          // Khung xương nằm sát trái cả ở cột số.
          _Column.price => const _LeftSkeleton(width: 80),
          _Column.unit => const VSkeleton(width: 32, height: 12),
          _Column.stock => const _LeftSkeleton(width: 28),
          _Column.chevron => const SizedBox.shrink(),
        },
      ),
    );
  }
}
