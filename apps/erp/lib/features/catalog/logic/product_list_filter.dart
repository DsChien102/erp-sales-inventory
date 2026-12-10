import '../data/models.dart';

/// Bộ lọc SP-01 (chip / tab trạng thái + tồn). Suy ra từ [ProductSearchCriteria].
enum ProductListFilter {
  all('Tất cả'),
  readyToSell('Sẵn sàng bán'),
  incomplete('Thiếu dữ liệu'),
  inactive('Ngừng KD'),
  inStock('Còn hàng'),
  outOfStock('Hết hàng');

  const ProductListFilter(this.label);

  final String label;
}

ProductListFilter productListFilterOf(ProductSearchCriteria c) {
  switch (c.stockFilter) {
    case ProductStockFilter.inStock:
      return ProductListFilter.inStock;
    case ProductStockFilter.outOfStock:
      return ProductListFilter.outOfStock;
    case null:
      break;
  }
  switch (c.readinessFilter) {
    case ProductReadinessFilter.readyToSell:
      return ProductListFilter.readyToSell;
    case ProductReadinessFilter.incomplete:
      return ProductListFilter.incomplete;
    case null:
      break;
  }
  if (c.businessStatuses.length == 1 &&
      c.businessStatuses.contains(ProductBusinessStatus.inactive)) {
    return ProductListFilter.inactive;
  }
  return ProductListFilter.all;
}

ProductSearchCriteria productListCriteria(ProductListFilter f, {String? keyword}) {
  return ProductSearchCriteria(
    keyword: keyword,
    businessStatuses: f == ProductListFilter.inactive
        ? {ProductBusinessStatus.inactive}
        : {ProductBusinessStatus.active, ProductBusinessStatus.inactive},
    readinessFilter: switch (f) {
      ProductListFilter.readyToSell => ProductReadinessFilter.readyToSell,
      ProductListFilter.incomplete => ProductReadinessFilter.incomplete,
      _ => null,
    },
    stockFilter: switch (f) {
      ProductListFilter.inStock => ProductStockFilter.inStock,
      ProductListFilter.outOfStock => ProductStockFilter.outOfStock,
      _ => null,
    },
  );
}
