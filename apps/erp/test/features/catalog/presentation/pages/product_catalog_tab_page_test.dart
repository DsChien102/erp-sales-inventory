import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/data/product_repository.dart';
import 'package:erp/features/catalog/presentation/pages/product_catalog_tab_page.dart';
import 'package:erp/features/catalog/presentation/widgets/list/product_list_narrow.dart';
import 'package:erp/features/catalog/logic/product_list_cubit.dart';
import 'package:go_router/go_router.dart';

import '../../support/catalog_test_registry.dart';
import '../../support/fake_catalog_scenario.dart';
import '../../support/recording_catalog_repositories.dart';

void main() {
  final getIt = GetIt.instance;

  setUp(() async {
    await getIt.reset();
  });

  Widget buildTestableWidget({String scenario = FakeCatalogScenario.searchEmpty}) {
    registerFakeCatalog(getIt, scenario: scenario);

    final router = GoRouter(
      initialLocation: '/products',
      routes: [
        GoRoute(
          path: '/products',
          builder: (context, state) => const ProductCatalogTabPage(),
        ),
      ],
    );

    return MaterialApp.router(
      routerConfig: router,
    );
  }

  testWidgets('wgt_e01_u01_fr01_01: Render product list page and search bar', (tester) async {
    await tester.pumpWidget(buildTestableWidget(scenario: FakeCatalogScenario.searchEmpty));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_e01_u01_fr01_01')), findsOneWidget);
    expect(
      find.text('Tìm tên, SKU, barcode, thông tin bổ sung...'),
      findsOneWidget,
    );
    expect(find.text('Chưa có sản phẩm nào được tạo'), findsOneWidget);
  });

  testWidgets('e2e_e01_u01_fr01_01: keyword search returns matching products', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestableWidget(scenario: FakeCatalogScenario.searchWithReadiness),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('input_product_search')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('input_product_search')), 'amox');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.textContaining('Amoxicillin'), findsWidgets);
  });

  group('B3', () {
    ProductSearchResultDto buildTestResult(ProductSearchCriteria _) {
      final items = [
        ProductListItemDto(
          id: 'p1',
          name: 'P1',
          businessStatus: ProductBusinessStatus.active,
          readinessSummary: const ReadinessSummaryDto(
            status: ReadinessStatus.readyToSell,
          ),
          stockQuantity: 10,
          updatedAt: DateTime(2026, 1, 1),
        ),
        ProductListItemDto(
          id: 'p2',
          name: 'P2',
          businessStatus: ProductBusinessStatus.active,
          readinessSummary: const ReadinessSummaryDto(
            status: ReadinessStatus.readyToSell,
          ),
          stockQuantity: 10,
          updatedAt: DateTime(2026, 1, 1),
        ),
        ProductListItemDto(
          id: 'p3',
          name: 'P3',
          businessStatus: ProductBusinessStatus.active,
          readinessSummary: const ReadinessSummaryDto(
            status: ReadinessStatus.readyToSell,
          ),
          stockQuantity: 10,
          updatedAt: DateTime(2026, 1, 1),
        ),
        ProductListItemDto(
          id: 'p4',
          name: 'P4',
          businessStatus: ProductBusinessStatus.active,
          readinessSummary: const ReadinessSummaryDto(
            status: ReadinessStatus.incomplete,
          ),
          stockQuantity: 10,
          updatedAt: DateTime(2026, 1, 1),
        ),
        ProductListItemDto(
          id: 'p5',
          name: 'P5',
          businessStatus: ProductBusinessStatus.active,
          readinessSummary: const ReadinessSummaryDto(
            status: ReadinessStatus.incomplete,
          ),
          stockQuantity: 0,
          updatedAt: DateTime(2026, 1, 1),
        ),
        ProductListItemDto(
          id: 'p6',
          name: 'P6',
          businessStatus: ProductBusinessStatus.inactive,
          readinessSummary: const ReadinessSummaryDto(
            status: ReadinessStatus.incomplete,
          ),
          stockQuantity: 0,
          updatedAt: DateTime(2026, 1, 1),
        ),
      ];

      return ProductSearchResultDto(
        items: items,
        totalCount: 6,
        readyToSellCount: 3,
        incompleteCount: 2,
        inactiveCount: 1,
        inStockCount: 4,
        outOfStockCount: 2,
      );
    }

    testWidgets('b3_chip_counts', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final backend = registerFakeCatalog(getIt);
      final recordingRepo = RecordingProductRepository(
        backend: backend,
        respond: buildTestResult,
      );
      getIt.unregister<ProductRepository>();
      getIt.registerSingleton<ProductRepository>(recordingRepo);

      final router = GoRouter(
        initialLocation: '/products',
        routes: [
          GoRoute(
            path: '/products',
            builder: (context, state) => const ProductCatalogTabPage(),
          ),
        ],
      );

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      for (final (filter, count) in [
        ('all', '6'),
        ('readyToSell', '3'),
        ('incomplete', '2'),
        ('inactive', '1'),
      ]) {
        expect(
          find.descendant(
            of: find.byKey(ValueKey('chip_product_$filter')),
            matching: find.text(count),
          ),
          findsOneWidget,
          reason: filter,
        );
      }
    });

    testWidgets('b3_chip_criteria', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final backend = registerFakeCatalog(getIt);
      final recordingRepo = RecordingProductRepository(
        backend: backend,
        respond: buildTestResult,
      );
      getIt.unregister<ProductRepository>();
      getIt.registerSingleton<ProductRepository>(recordingRepo);

      final router = GoRouter(
        initialLocation: '/products',
        routes: [
          GoRoute(
            path: '/products',
            builder: (context, state) => const ProductCatalogTabPage(),
          ),
        ],
      );

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Tap "Sẵn sàng bán"
      await tester.ensureVisible(find.byKey(const ValueKey('chip_product_readyToSell')));
      await tester.tap(find.byKey(const ValueKey('chip_product_readyToSell')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      var c = recordingRepo.criteria.last;
      expect(c.businessStatuses, {ProductBusinessStatus.active, ProductBusinessStatus.inactive});
      expect(c.readinessFilter, ProductReadinessFilter.readyToSell);
      expect(c.includeSoftDeleted, false);

      // Tap "Thiếu dữ liệu"
      await tester.ensureVisible(find.byKey(const ValueKey('chip_product_incomplete')));
      await tester.tap(find.byKey(const ValueKey('chip_product_incomplete')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      c = recordingRepo.criteria.last;
      expect(c.businessStatuses, {ProductBusinessStatus.active, ProductBusinessStatus.inactive});
      expect(c.readinessFilter, ProductReadinessFilter.incomplete);
      expect(c.includeSoftDeleted, false);

      // Tap "Ngừng KD"
      await tester.ensureVisible(find.byKey(const ValueKey('chip_product_inactive')));
      await tester.tap(find.byKey(const ValueKey('chip_product_inactive')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      c = recordingRepo.criteria.last;
      expect(c.businessStatuses, {ProductBusinessStatus.inactive});
      expect(c.readinessFilter, isNull);
      expect(c.includeSoftDeleted, false);

      // Tap "Còn hàng"
      await tester.tap(find.byKey(const Key('btn_product_stock_filter')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('stock_option_inStock')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(recordingRepo.criteria.last.stockFilter, ProductStockFilter.inStock);
      c = recordingRepo.criteria.last;
      expect(c.businessStatuses, {ProductBusinessStatus.active, ProductBusinessStatus.inactive});
      expect(c.readinessFilter, isNull);
      expect(c.includeSoftDeleted, false);

      // Tap "Hết hàng"
      await tester.tap(find.byKey(const Key('btn_product_stock_filter')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('stock_option_outOfStock')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(recordingRepo.criteria.last.stockFilter, ProductStockFilter.outOfStock);
      c = recordingRepo.criteria.last;
      expect(c.businessStatuses, {ProductBusinessStatus.active, ProductBusinessStatus.inactive});
      expect(c.readinessFilter, isNull);
      expect(c.includeSoftDeleted, false);

      // Tap "Tất cả"
      await tester.ensureVisible(find.byKey(const ValueKey('chip_product_all')));
      await tester.tap(find.byKey(const ValueKey('chip_product_all')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      c = recordingRepo.criteria.last;
      expect(c.businessStatuses, {ProductBusinessStatus.active, ProductBusinessStatus.inactive});
      expect(c.readinessFilter, isNull);
      expect(c.includeSoftDeleted, false);
    });
  });

  group('G2', () {
    testWidgets('selectedId highlights the selected row', (tester) async {
      registerFakeCatalog(getIt, scenario: FakeCatalogScenario.searchWithReadiness);

      await tester.pumpWidget(
        const MaterialApp(home: ProductCatalogTabPage(selectedId: 'product-1')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final rows = tester.widgetList<ProductListRowNarrow>(find.byType(ProductListRowNarrow));
      expect(rows.where((r) => r.selected).map((r) => r.item.id), ['product-1']);
      expect(find.byKey(const ValueKey('product_row_product-1')), findsOneWidget);
    });

    testWidgets('tab_page_with_cubit_does_not_fetch_or_close', (tester) async {
      final backend = registerFakeCatalog(getIt);
      final recordingRepo = RecordingProductRepository(
        backend: backend,
        respond: (_) => const ProductSearchResultDto(items: [], totalCount: 0),
      );
      getIt.unregister<ProductRepository>();
      getIt.registerSingleton<ProductRepository>(recordingRepo);

      final externalCubit = ProductListCubit(productRepository: recordingRepo);
      await externalCubit.fetchProducts();
      final criteriaCountBefore = recordingRepo.criteria.length;

      await tester.pumpWidget(
        MaterialApp(
          home: ProductCatalogTabPage(cubit: externalCubit),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Dựng trang không gọi fetch thêm (criteria không tăng)
      expect(recordingRepo.criteria.length, criteriaCountBefore);

      // Tháo trang
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await tester.pump();

      // Cubit không bị đóng vì không do trang sở hữu
      expect(externalCubit.isClosed, isFalse);
      await externalCubit.close();
    });
  });
}
