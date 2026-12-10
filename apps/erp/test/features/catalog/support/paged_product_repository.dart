import 'package:erp/features/catalog/data/models.dart';

import 'fake_catalog_backend.dart';
import 'fake_catalog_repositories.dart';
import 'fake_catalog_scenario.dart';

/// Dòng danh sách mẫu cho test SP-01.
ProductListItemDto listItem(
  int i, {
  String? id,
  String? name,
  String? tradeName,
  ProductBusinessStatus status = ProductBusinessStatus.active,
  ReadinessStatus readiness = ReadinessStatus.readyToSell,
  int? price = 125000,
  String? unit = 'Hộp',
  int? stock = 24,
  String? imageUrl,
  List<CustomFieldListValueDto> customFields = const [],
}) {
  return ProductListItemDto(
    id: id ?? 'p$i',
    name: name ?? 'Sản phẩm $i',
    tradeName: tradeName,
    primaryImageUrl: imageUrl,
    businessStatus: status,
    readinessSummary: ReadinessSummaryDto(status: readiness),
    listAfterVat: price,
    baseUnit: unit,
    stockQuantity: stock,
    stockLabel: stock?.toString(),
    customFieldValues: customFields,
    updatedAt: DateTime.utc(2026, 1, 1),
  );
}

/// Repo danh sách phân trang trên một tập dòng cố định, lọc như RPC `search_products`.
/// Ghi lại tiêu chí + offset của từng lời gọi; [failWhen] cho phép ném lỗi.
class PagedProductRepository extends FakeProductRepository {
  PagedProductRepository(this.items, {FakeCatalogBackend? backend})
    : super(
        backend: backend ?? FakeCatalogBackend(scenario: FakeCatalogScenario.pccReadyToSell),
      );

  List<ProductListItemDto> items;
  final List<ProductSearchCriteria> criteria = [];
  final List<int> offsets = [];
  Object? Function(ProductSearchCriteria criteria, int offset)? failWhen;

  /// Đặt thì mọi lời gọi chờ future này trước khi trả (để giữ trạng thái đang tải).
  Future<void>? gate;

  @override
  Future<ProductSearchResultDto> search({
    ProductSearchCriteria? criteria,
    int limit = 50,
    int offset = 0,
  }) async {
    calls.add('search');
    final c = criteria ?? ProductSearchCriteria();
    this.criteria.add(c);
    offsets.add(offset);
    if (gate != null) await gate;
    final error = failWhen?.call(c, offset);
    if (error != null) throw error;

    final stocked = items.where((item) => _matches(item, c)).toList();
    bool inStock(ProductListItemDto i) => (i.stockQuantity ?? 0) > 0;
    final matched = stocked.where((i) {
      return switch (c.stockFilter) {
        ProductStockFilter.inStock => inStock(i),
        ProductStockFilter.outOfStock => !inStock(i),
        null => true,
      };
    }).toList();
    final page = matched.skip(offset).take(limit).toList();

    bool ready(ProductListItemDto i) => i.readinessSummary.status == ReadinessStatus.readyToSell;
    return ProductSearchResultDto(
      items: page,
      totalCount: matched.length,
      readyToSellCount: matched
          .where((i) => i.businessStatus == ProductBusinessStatus.active && ready(i))
          .length,
      incompleteCount: matched
          .where((i) => i.businessStatus == ProductBusinessStatus.active && !ready(i))
          .length,
      inactiveCount: matched
          .where((i) => i.businessStatus == ProductBusinessStatus.inactive)
          .length,
      inStockCount: stocked.where(inStock).length,
      outOfStockCount: stocked.where((i) => !inStock(i)).length,
    );
  }

  bool _matches(ProductListItemDto item, ProductSearchCriteria c) {
    if (!c.businessStatuses.contains(item.businessStatus)) return false;
    final keyword = c.keyword?.toLowerCase();
    if (keyword != null && !item.name.toLowerCase().contains(keyword)) return false;
    final isReady = item.readinessSummary.status == ReadinessStatus.readyToSell;
    return switch (c.readinessFilter) {
      ProductReadinessFilter.readyToSell => isReady,
      ProductReadinessFilter.incomplete => !isReady,
      null => true,
    };
  }
}
