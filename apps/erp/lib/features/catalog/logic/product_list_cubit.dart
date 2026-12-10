import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../data/models.dart';
import '../data/product_repository.dart';
import 'catalog_error_messages.dart';
import 'product_list_filter.dart';
import 'product_list_state.dart';

class ProductListCubit extends Cubit<ProductListState> {
  ProductListCubit({
    required ProductRepository productRepository,
  }) : _productRepository = productRepository,
       super(const ProductListInitial());

  final ProductRepository _productRepository;

  static const int pageSize = 20;

  int? globalTotalCount;
  int? readyToSellCount;
  int? incompleteCount;
  int? inactiveCount;
  int? inStockCount;
  int? outOfStockCount;

  /// Tiêu chí đang áp, giữ qua mọi trạng thái (một nguồn sự thật cho bộ lọc).
  ProductSearchCriteria _criteria = productListCriteria(ProductListFilter.all);

  /// Số thứ tự lời gọi: kết quả của lời gọi cũ về muộn bị bỏ.
  int _request = 0;

  ProductSearchCriteria get criteria => _criteria;

  ProductListFilter get filter => productListFilterOf(_criteria);

  Future<void> fetchProducts({
    ProductSearchCriteria? criteria,
    bool isRefresh = false,
  }) async {
    final currentState = state;
    if (!isRefresh && currentState is ProductListLoading) return;

    final previous = !isRefresh && currentState is ProductListLoaded ? currentState : null;
    if (criteria == null && previous != null && previous.hasReachedMax) return;

    final currentCriteria = criteria ?? _criteria;
    _criteria = currentCriteria;
    final currentItems = previous?.items ?? const <ProductListItemDto>[];
    final request = ++_request;

    try {
      emit(
        ProductListLoading(
          criteria: currentCriteria,
          items: currentItems,
          isFirstLoad: currentItems.isEmpty,
          totalCount: previous?.totalCount,
        ),
      );

      final result = await _productRepository.search(
        criteria: currentCriteria,
        limit: pageSize,
        offset: currentItems.length,
      );
      if (request != _request || isClosed) return;

      if (_isUnfiltered(currentCriteria)) {
        globalTotalCount = result.totalCount;
        readyToSellCount = result.readyToSellCount ?? readyToSellCount;
        incompleteCount = result.incompleteCount ?? incompleteCount;
        inactiveCount = result.inactiveCount ?? inactiveCount;
        inStockCount = result.inStockCount ?? inStockCount;
        outOfStockCount = result.outOfStockCount ?? outOfStockCount;
      }

      final newItems = [...currentItems, ...result.items];
      emit(
        ProductListLoaded(
          criteria: currentCriteria,
          items: newItems,
          totalCount: result.totalCount,
          hasReachedMax: newItems.length >= result.totalCount || result.items.isEmpty,
        ),
      );
    } catch (e) {
      if (request != _request || isClosed) return;
      final message = catalogErrorMessage(e);
      if (previous != null && previous.items.isNotEmpty) {
        emit(
          ProductListLoaded(
            criteria: previous.criteria,
            items: previous.items,
            totalCount: previous.totalCount,
            hasReachedMax: previous.hasReachedMax,
            loadMoreError: message,
          ),
        );
        return;
      }
      emit(
        ProductListError(
          message,
          canRetry: !(e is AppException && e.isNoPermission),
        ),
      );
    }
  }

  Future<void> selectFilter(ProductListFilter f) async {
    if (f == filter) return;
    await fetchProducts(
      criteria: productListCriteria(f, keyword: _criteria.keyword),
      isRefresh: true,
    );
  }

  Future<void> retry() => fetchProducts(criteria: _criteria, isRefresh: true);

  void clearLoadMoreError() {
    final current = state;
    if (current is! ProductListLoaded || current.loadMoreError == null) return;
    emit(
      ProductListLoaded(
        criteria: current.criteria,
        items: current.items,
        totalCount: current.totalCount,
        hasReachedMax: current.hasReachedMax,
      ),
    );
  }

  void searchByKeyword(String keyword) {
    final trimmed = keyword.trim();
    fetchProducts(
      criteria: _criteria.copyWith(
        keyword: () => trimmed.isEmpty ? null : trimmed,
        sortOrder: trimmed.isEmpty
            ? ProductSortOrder.updatedAtDesc
            : ProductSortOrder.relevanceDesc,
      ),
      isRefresh: true,
    );
  }

  static bool _isUnfiltered(ProductSearchCriteria c) =>
      c.keyword == null &&
      c.readinessFilter == null &&
      c.stockFilter == null &&
      c.customFieldFilters.isEmpty &&
      !c.includeSoftDeleted &&
      c.businessStatuses.length == 2 &&
      c.businessStatuses.contains(ProductBusinessStatus.active) &&
      c.businessStatuses.contains(ProductBusinessStatus.inactive);
}
