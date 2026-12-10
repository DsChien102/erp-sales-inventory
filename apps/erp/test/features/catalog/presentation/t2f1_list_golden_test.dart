// T2-F1 Task 5 — ảnh SP-01 để đối chiếu với prototype (docs/refactor/plans/T2/img/T2-F1).
// Cập nhật: flutter test test/features/catalog/presentation/t2f1_list_golden_test.dart --update-goldens
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/config/wide_layout.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/session/models/session_principal.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/core/session/session_state.dart';
import 'package:erp/core/session/session_store.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/data/product_repository.dart';
import 'package:erp/features/catalog/logic/product_list_cubit.dart';
import 'package:erp/features/catalog/logic/product_list_filter.dart';
import 'package:erp/features/catalog/presentation/pages/product_catalog_tab_page.dart';
import 'package:erp/features/catalog/presentation/product_area_shell.dart';
import 'package:erp/features/dashboard/presentation/store_shell.dart';
import 'package:erp/features/dashboard/presentation/widgets/erp_bottom_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/session/fake_session_repository.dart';
import '../../receivable/presentation/receivable_test_harness.dart' show loadInterFont, repoRoot;
import '../support/fake_catalog_backend.dart';
import '../support/fake_catalog_repositories.dart';
import '../support/fake_catalog_scenario.dart';
import '../support/paged_product_repository.dart' show listItem;

CustomFieldListValueDto _cf(String name, String value, [String type = 'text']) =>
    CustomFieldListValueDto(
      fieldId: name,
      groupId: 'g1',
      groupName: 'Thông tin',
      fieldName: name,
      fieldType: type,
      displayValue: value,
      sortOrder: 0,
    );

/// `PRODUCTS` của prototype (app/data.js).
final _products = <ProductListItemDto>[
  listItem(1, name: 'Amoxicillin 500mg', tradeName: 'Amoxi-Vet 500', unit: 'hộp', customFields: [
    _cf('Dạng bào chế', 'Viên nén'),
    _cf('Hàm lượng (mg)', '500', 'number'),
  ]),
  listItem(2, name: 'Thức ăn hạt cho chó con 1,5kg', tradeName: 'Puppy Mini', price: 289000,
      unit: 'túi', stock: 12, customFields: [_cf('Khối lượng (g)', '1500', 'number')]),
  listItem(3, name: 'Vắc-xin 5 bệnh cho chó', price: null, unit: 'lọ', stock: 0),
  listItem(4, name: 'Dầu tắm trị ve rận cho chó mèo 250ml', tradeName: 'Fleaway', price: 95000,
      unit: 'chai', stock: 40, customFields: [
    _cf('Dung tích (ml)', '250', 'number'),
    _cf('Có mùi', 'Có'),
  ]),
  listItem(5, name: 'Men tiêu hoá Bio-Pet', price: null, unit: null, stock: 0),
  listItem(6, name: 'Cát vệ sinh cho mèo 10L', tradeName: 'Cát đậu nành', price: 145000,
      unit: 'bao', stock: 0, status: ProductBusinessStatus.inactive),
  listItem(7, name: 'Thuốc nhỏ gáy trị ve mèo dưới 4kg', tradeName: 'Spot-on Cat',
      price: 1250000, unit: 'hộp', stock: 3, customFields: [_cf('Cân nặng áp dụng', 'Dưới 4kg')]),
  listItem(8, name: 'Pate cho mèo vị cá ngừ 85g', price: 18000, unit: 'lon', stock: 120),
];

/// Trả đúng số liệu prototype (48 / 31 / 17 / 3), không tính từ danh sách.
class _GoldenRepo extends FakeProductRepository {
  _GoldenRepo()
    : super(backend: FakeCatalogBackend(scenario: FakeCatalogScenario.pccReadyToSell));

  List<ProductListItemDto> items = _products;
  bool empty = false;
  bool stockCounts = false;
  Object? error;

  /// Trang đầu treo (đang tải) / trang sau treo (đang tải thêm).
  bool holdFirst = false;
  bool holdMore = false;

  @override
  Future<ProductSearchResultDto> search({
    ProductSearchCriteria? criteria,
    int limit = 50,
    int offset = 0,
  }) async {
    if (holdFirst || (holdMore && offset > 0)) {
      await Completer<void>().future;
    }
    if (error != null) throw error!;
    final c = criteria!;
    final filtered = c.keyword != null || c.readinessFilter != null || c.stockFilter != null;
    var rows = items;
    if (c.keyword != null) {
      rows = rows.where((i) => i.name.toLowerCase().contains(c.keyword!.toLowerCase())).toList();
    }
    if (c.stockFilter != null) {
      final wantIn = c.stockFilter == ProductStockFilter.inStock;
      rows = rows.where((i) => ((i.stockQuantity ?? 0) > 0) == wantIn).toList();
    }
    if (c.readinessFilter == ProductReadinessFilter.readyToSell) {
      rows = [_products[0], _products[1], _products[3], _products[7]];
    } else if (c.readinessFilter == ProductReadinessFilter.incomplete) {
      rows = const [];
    }
    if (c.businessStatuses.length == 1 &&
        c.businessStatuses.contains(ProductBusinessStatus.inactive)) {
      rows = [_products[5]];
    }
    return ProductSearchResultDto(
      items: offset == 0 ? rows : const [],
      totalCount: empty ? 0 : (filtered || c.businessStatuses.length == 1 ? rows.length : 48),
      readyToSellCount: empty ? 0 : 31,
      incompleteCount: empty ? 0 : 17,
      inactiveCount: empty ? 0 : 3,
      inStockCount: stockCounts ? 29 : null,
      outOfStockCount: stockCounts ? 19 : null,
    );
  }
}

/// Font icon Lucide của `VIcons` (`loadInterFont` chỉ nạp Inter).
Future<void> _loadIconFont() async {
  final configFile = File('${repoRoot()}/.dart_tool/package_config.json');
  final config = jsonDecode(await configFile.readAsString()) as Map<String, dynamic>;
  final entry = (config['packages'] as List).cast<Map<String, dynamic>>().firstWhere(
    (p) => p['name'] == 'lucide_icons_flutter',
  );
  final root = configFile.uri.resolve(entry['rootUri'] as String);
  final ttf = File.fromUri(
    Uri.parse(root.toString().endsWith('/') ? '$root' : '$root/').resolve('assets/lucide.ttf'),
  );
  final bytes = await ttf.readAsBytes();
  await (FontLoader('packages/lucide_icons_flutter/Lucide')
        ..addFont(Future.value(ByteData.view(bytes.buffer))))
      .load();

  // Icon Material của thanh điều hướng.
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot == null) return;
  final material = await File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ).readAsBytes();
  await (FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(material.buffer))))
      .load();
}

Future<void> _pump(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 350));
  }
}

Future<void> _capture(
  WidgetTester tester, {
  required String name,
  required int width,
  _GoldenRepo? repo,
  String location = '/products/items',
  Future<void> Function(ProductListCubit cubit, _GoldenRepo repo)? act,
}) async {
  final narrow = width == 390;
  tester.view.physicalSize = Size(width.toDouble(), narrow ? 844 : 800);
  tester.view.devicePixelRatio = 1.0;
  if (narrow) {
    tester.view.padding = const FakeViewPadding(top: 30, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 30, bottom: 34);
  }
  addTearDown(tester.view.reset);

  final fake = repo ?? _GoldenRepo();
  await GetIt.instance.reset();
  final store = SessionStore()
    ..apply(
      const SessionPrincipal(
        userId: 'u1',
        tenantId: 't1',
        role: 'owner',
        isOwner: true,
        permissions: [],
      ),
    );
  GetIt.instance
    ..registerSingleton<SessionController>(
      SessionController(repository: FakeSessionRepository(), store: store),
    )
    ..registerSingleton<ProductRepository>(fake);

  final cubit = ProductListCubit(productRepository: fake)
    ..fetchProducts(criteria: productListCriteria(ProductListFilter.all));
  addTearDown(cubit.close);

  final key = GlobalKey();
  final router = GoRouter(
    initialLocation: location,
    routes: [
      ShellRoute(
        builder: (context, state, child) => StoreShell(
          repository: FakeSessionRepository(),
          autoBootstrap: false,
          initialState: const SessionState(
            authStatus: AuthStatus.signedIn,
            status: TenantLoadStatus.ready,
            userDisplayName: 'Lan',
          ),
          child: child,
        ),
        routes: [
          ShellRoute(
            builder: (context, state, child) {
              final area = ProductAreaShell(
                cubit: cubit,
                selectedId: state.pathParameters['productId'],
                child: child,
              );
              // Như ErpTabScaffold: dưới 1024 có thanh tab dưới.
              if (MediaQuery.sizeOf(context).width >= VBreakpoints.desktop) return area;
              return Scaffold(
                body: area,
                bottomNavigationBar: ErpBottomNavigation(
                  currentIndex: ErpTab.values.indexOf(ErpTab.products),
                  onTap: (_) {},
                ),
              );
            },
            routes: [
              GoRoute(
                path: '/products/items',
                builder: (context, state) => isWideLayout(context)
                    ? const SizedBox.shrink()
                    : ProductCatalogTabPage(cubit: context.read<ProductListCubit>()),
                routes: [
                  // Nội dung ngăn là T2-F2: ở đây chỉ so khung.
                  GoRoute(path: ':productId', builder: (_, _) => const Scaffold()),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  await tester.pumpWidget(
    MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: VTheme.lightTheme,
      builder: (context, child) => RepaintBoundary(key: key, child: child),
      routerConfig: router,
    ),
  );
  await _pump(tester);
  if (act != null) {
    await act(cubit, fake);
    await _pump(tester);
  }
  await expectLater(
    find.byKey(key),
    matchesGoldenFile(
      '${repoRoot()}/docs/refactor/plans/T2/img/T2-F1/flutter-$name-$width.png',
    ),
  );
}

Future<void> _search(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const Key('input_product_search')), text);
  await tester.pump(const Duration(milliseconds: 400));
  FocusManager.instance.primaryFocus?.unfocus();
}

Future<void> _scrollToEnd(WidgetTester tester) async {
  final list = find.byWidgetPredicate(
    (w) => w is ListView && w.scrollDirection == Axis.vertical,
  );
  final controller = tester.widget<ListView>(list.first).controller!;
  controller.jumpTo(controller.position.maxScrollExtent);
  await _pump(tester);
  controller.jumpTo(controller.position.maxScrollExtent);
}

void main() {
  setUpAll(() async {
    await loadInterFont();
    await _loadIconFont();
  });

  for (final width in [390, 1280]) {
    group('$width', () {
      testWidgets('list__loaded', (tester) async {
        await _capture(tester, name: 'list__loaded', width: width);
      });
      testWidgets('list__loading', (tester) async {
        await _capture(
          tester,
          name: 'list__loading',
          width: width,
          repo: _GoldenRepo()..holdFirst = true,
        );
      });
      testWidgets('list__search', (tester) async {
        await _capture(
          tester,
          name: 'list__search',
          width: width,
          act: (_, _) => _search(tester, 'amox'),
        );
      });
      for (final (name, filter) in const [
        ('list__chip-ready', ProductListFilter.readyToSell),
        ('list__chip-inactive', ProductListFilter.inactive),
        ('list__chip-in-stock', ProductListFilter.inStock),
        ('list__chip-out-of-stock', ProductListFilter.outOfStock),
        ('list__empty-filter', ProductListFilter.incomplete),
      ]) {
        testWidgets(name, (tester) async {
          await _capture(
            tester,
            name: name,
            width: width,
            act: (cubit, _) async => unawaited(cubit.selectFilter(filter)),
          );
        });
      }
      testWidgets('list__end', (tester) async {
        await _capture(
          tester,
          name: 'list__end',
          width: width,
          repo: _GoldenRepo()
            ..items = _products.sublist(2)
            ..stockCounts = true,
          act: (_, _) => _scrollToEnd(tester),
        );
      });
      testWidgets('list__more', (tester) async {
        await _capture(
          tester,
          name: 'list__more',
          width: width,
          repo: _GoldenRepo()
            ..items = _products.sublist(2)
            ..holdMore = true,
          act: (_, _) => _scrollToEnd(tester),
        );
      });
      testWidgets('list__empty', (tester) async {
        await _capture(
          tester,
          name: 'list__empty',
          width: width,
          repo: _GoldenRepo()
            ..items = const []
            ..empty = true,
        );
      });
      testWidgets('list__no-result', (tester) async {
        await _capture(
          tester,
          name: 'list__no-result',
          width: width,
          act: (_, _) => _search(tester, 'xyz'),
        );
      });
      testWidgets('list__error', (tester) async {
        await _capture(
          tester,
          name: 'list__error',
          width: width,
          act: (cubit, repo) async {
            repo.error = const AppException(AppErrorCode.unknown);
            unawaited(cubit.retry());
          },
        );
      });
      testWidgets('list__error-permission', (tester) async {
        await _capture(
          tester,
          name: 'list__error-permission',
          width: width,
          repo: _GoldenRepo()..error = const AppException(AppErrorCode.noPermission),
        );
      });
    });
  }

  testWidgets('390 list__stock-sheet', (tester) async {
    await _capture(
      tester,
      name: 'list__stock-sheet',
      width: 390,
      repo: _GoldenRepo()
        ..items = _products.sublist(2)
        ..stockCounts = true,
      act: (_, _) => tester.tap(find.byKey(const Key('btn_product_stock_filter'))),
    );
  });

  for (final width in [840, 900]) {
    testWidgets('$width list__loaded', (tester) async {
      await _capture(tester, name: 'list__loaded', width: width);
    });
  }

  testWidgets('900 area__pane', (tester) async {
    await _capture(tester, name: 'area__pane', width: 900, location: '/products/items/p1');
  });
}
