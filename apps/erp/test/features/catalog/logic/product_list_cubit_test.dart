import 'dart:async';

import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/logic/catalog_error_messages.dart';
import 'package:erp/features/catalog/logic/product_list_cubit.dart';
import 'package:erp/features/catalog/logic/product_list_filter.dart';
import 'package:erp/features/catalog/logic/product_list_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_catalog_backend.dart';
import '../support/fake_catalog_repositories.dart';
import '../support/fake_catalog_scenario.dart';
import '../support/paged_product_repository.dart';

class _PaginatedProductRepository extends FakeProductRepository {
  _PaginatedProductRepository({required super.backend});

  int searchCalls = 0;

  @override
  Future<ProductSearchResultDto> search({
    ProductSearchCriteria? criteria,
    int limit = 50,
    int offset = 0,
  }) async {
    searchCalls++;
    calls.add('search');
    final dummyItem = ProductListItemDto(
      id: 'prod-$offset',
      name: 'Thuốc $offset',
      sku: 'SKU$offset',
      businessStatus: ProductBusinessStatus.active,
      readinessSummary: const ReadinessSummaryDto(
        status: ReadinessStatus.readyToSell,
      ),
      stockQuantity: 10,
      updatedAt: DateTime.utc(2026, 11, 3),
    );

    if (offset == 0) {
      return ProductSearchResultDto(
        items: List.generate(limit, (i) => dummyItem),
        totalCount: limit + 5,
        readyToSellCount: limit + 5,
        incompleteCount: 0,
        inactiveCount: 0,
      );
    } else {
      return ProductSearchResultDto(
        items: List.generate(5, (i) => dummyItem),
        totalCount: limit + 5,
        readyToSellCount: limit + 5,
        incompleteCount: 0,
        inactiveCount: 0,
      );
    }
  }
}

void main() {
  group('ProductListCubit (H1)', () {
    test('fetches page 1 and page 2 with pagination and appends items', () async {
      final backend = FakeCatalogBackend(scenario: FakeCatalogScenario.guidedCreateOk);
      final repo = _PaginatedProductRepository(backend: backend);
      final cubit = ProductListCubit(productRepository: repo);

      // Page 1
      await cubit.fetchProducts();
      expect(cubit.state, isA<ProductListLoaded>());
      final state1 = cubit.state as ProductListLoaded;
      expect(state1.items.length, ProductListCubit.pageSize);
      expect(state1.hasReachedMax, isFalse);

      // Page 2 (with append)
      await cubit.fetchProducts();
      expect(cubit.state, isA<ProductListLoaded>());
      final state2 = cubit.state as ProductListLoaded;
      expect(state2.items.length, ProductListCubit.pageSize + 5);
      expect(state2.hasReachedMax, isTrue);
      expect(repo.searchCalls, 2);
    });

    test('counts groups and stock when catalog list is unfiltered', () async {
      final backend = FakeCatalogBackend(scenario: FakeCatalogScenario.guidedCreateOk);
      final repo = FakeProductRepository(backend: backend);
      final cubit = ProductListCubit(productRepository: repo);

      // Unfiltered list requires active and inactive statuses
      final unfilteredCriteria = ProductSearchCriteria(
        businessStatuses: {ProductBusinessStatus.active, ProductBusinessStatus.inactive},
      );

      await cubit.fetchProducts(criteria: unfilteredCriteria);

      expect(cubit.globalTotalCount, isNotNull);
      expect(cubit.readyToSellCount, isNotNull);
      expect(cubit.incompleteCount, isNotNull);
      expect(cubit.inactiveCount, isNotNull);
      expect(cubit.inStockCount, isNotNull);
      expect(cubit.outOfStockCount, isNotNull);
    });

    test('passes businessStatuses filter criteria to repository', () async {
      final backend = FakeCatalogBackend(scenario: FakeCatalogScenario.guidedCreateOk);
      final repo = FakeProductRepository(backend: backend);
      final cubit = ProductListCubit(productRepository: repo);

      final filterCriteria = ProductSearchCriteria(
        businessStatuses: {ProductBusinessStatus.active},
      );

      await cubit.fetchProducts(criteria: filterCriteria);

      expect(cubit.state, isA<ProductListLoaded>());
      final loaded = cubit.state as ProductListLoaded;
      expect(loaded.criteria.businessStatuses, {ProductBusinessStatus.active});
    });

    test('emits ProductListError with permission denied message on AppException', () async {
      final backend = FakeCatalogBackend(scenario: FakeCatalogScenario.scnContractE06U04PermissionDenied);
      final repo = FakeProductRepository(backend: backend);
      final cubit = ProductListCubit(productRepository: repo);

      await cubit.fetchProducts();

      expect(cubit.state, isA<ProductListError>());
      final errorState = cubit.state as ProductListError;
      expect(
        errorState.message,
        catalogErrorMessage(const AppException(AppErrorCode.noPermission, serverMessage: 'Permission denied')),
      );
    });
  });

  group('ProductListCubit (T2-F1)', () {
    List<ProductListItemDto> items() => [
      for (var i = 1; i <= 29; i++) listItem(i),
      for (var i = 30; i <= 48; i++) listItem(i, stock: 0),
    ];

    Future<(ProductListCubit, PagedProductRepository)> loaded() async {
      final repo = PagedProductRepository(items());
      final cubit = ProductListCubit(productRepository: repo);
      await cubit.fetchProducts(criteria: productListCriteria(ProductListFilter.all));
      return (cubit, repo);
    }

    test('selectFilter outOfStock sends server stock filter and keeps keyword', () async {
      final (cubit, repo) = await loaded();
      await cubit.fetchProducts(
        criteria: productListCriteria(ProductListFilter.all, keyword: 'sản'),
        isRefresh: true,
      );

      await cubit.selectFilter(ProductListFilter.outOfStock);

      expect(repo.criteria.last.stockFilter, ProductStockFilter.outOfStock);
      expect(repo.criteria.last.keyword, 'sản');
      expect(cubit.filter, ProductListFilter.outOfStock);
    });

    test('selectFilter same filter does nothing', () async {
      final (cubit, repo) = await loaded();
      final calls = repo.criteria.length;

      await cubit.selectFilter(ProductListFilter.all);

      expect(repo.criteria.length, calls);
    });

    test('counts only from unfiltered list, incl. stock', () async {
      final (cubit, _) = await loaded();
      expect(cubit.inStockCount, 29);
      expect(cubit.outOfStockCount, 19);
      expect(cubit.globalTotalCount, 48);

      await cubit.selectFilter(ProductListFilter.inStock);

      expect(cubit.inStockCount, 29);
      expect(cubit.outOfStockCount, 19);
      expect(cubit.globalTotalCount, 48);
    });

    test('filter survives error and retry uses same criteria', () async {
      final (cubit, repo) = await loaded();
      repo.failWhen = (_, _) => Exception('mất mạng');

      await cubit.selectFilter(ProductListFilter.inactive);
      expect(cubit.state, isA<ProductListError>());
      expect(cubit.filter, ProductListFilter.inactive);

      repo.failWhen = null;
      await cubit.retry();
      expect(repo.criteria.last.businessStatuses, {ProductBusinessStatus.inactive});
      expect(cubit.state, isA<ProductListLoaded>());
    });

    test('refresh while loading keeps criteria', () async {
      final (cubit, repo) = await loaded();
      final gate = Completer<void>();
      repo.gate = gate.future;

      final first = cubit.selectFilter(ProductListFilter.inactive);
      final second = cubit.fetchProducts(isRefresh: true);
      gate.complete();
      await Future.wait([first, second]);

      expect(repo.criteria.last.businessStatuses, {ProductBusinessStatus.inactive});
    });

    test('permission error cannot retry', () async {
      final repo = PagedProductRepository(items())
        ..failWhen = (_, _) => const AppException(AppErrorCode.noPermission);
      final cubit = ProductListCubit(productRepository: repo);

      await cubit.fetchProducts();

      expect((cubit.state as ProductListError).canRetry, isFalse);
    });

    test('first load without criteria uses active and inactive', () async {
      final repo = PagedProductRepository(items());
      final cubit = ProductListCubit(productRepository: repo);

      await cubit.fetchProducts();

      expect(repo.criteria.last.businessStatuses, {
        ProductBusinessStatus.active,
        ProductBusinessStatus.inactive,
      });
    });

    test('load-more failure keeps page and sets loadMoreError', () async {
      final (cubit, repo) = await loaded();
      repo.failWhen = (_, offset) => offset > 0 ? Exception('mất mạng') : null;

      await cubit.fetchProducts();

      final state = cubit.state as ProductListLoaded;
      expect(state.items.length, 20);
      expect(state.loadMoreError, isNotNull);

      repo.failWhen = null;
      await cubit.fetchProducts();
      expect((cubit.state as ProductListLoaded).items.length, 40);
      expect((cubit.state as ProductListLoaded).loadMoreError, isNull);
    });

    test('load more ignored while loading', () async {
      final (cubit, repo) = await loaded();
      final gate = Completer<void>();
      repo.gate = gate.future;
      final calls = repo.criteria.length;

      final first = cubit.fetchProducts();
      final second = cubit.fetchProducts();
      gate.complete();
      await Future.wait([first, second]);

      expect(repo.criteria.length, calls + 1);
    });

    test('search while loading keeps filter and stock', () async {
      final (cubit, repo) = await loaded();
      final gate = Completer<void>();
      repo.gate = gate.future;

      final first = cubit.selectFilter(ProductListFilter.outOfStock);
      cubit.searchByKeyword('amox');
      gate.complete();
      await first;
      await Future<void>.delayed(Duration.zero);

      final c = repo.criteria.last;
      expect(c.businessStatuses, {ProductBusinessStatus.active, ProductBusinessStatus.inactive});
      expect(c.stockFilter, ProductStockFilter.outOfStock);
      expect(c.keyword, 'amox');
      expect(c.sortOrder, ProductSortOrder.relevanceDesc);
    });

    test('clearLoadMoreError emits state without error', () async {
      final (cubit, repo) = await loaded();
      repo.failWhen = (_, offset) => offset > 0 ? Exception('mất mạng') : null;
      await cubit.fetchProducts();

      final states = <ProductListState>[];
      final sub = cubit.stream.listen(states.add);
      cubit.clearLoadMoreError();
      await Future<void>.delayed(Duration.zero);

      expect(states, hasLength(1));
      expect((states.single as ProductListLoaded).loadMoreError, isNull);
      await sub.cancel();
    });
  });
}
