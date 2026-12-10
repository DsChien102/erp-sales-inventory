// T2-F2 Task 1 — checklist / lịch sử: route con ở navigator gốc (web hộp thoại, iPhone toàn màn).
import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/catalog/data/models.dart' hide ProductChangeHistoryPage;
import 'package:erp/features/catalog/data/product_repository.dart';
import 'package:erp/features/catalog/presentation.dart';
import 'package:erp/features/catalog/presentation/pages/product_catalog_tab_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_change_history_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_control_center_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_readiness_checklist_page.dart';
import 'package:erp/features/catalog/presentation/widgets/pcc/product_route_dialog.dart';
import 'package:erp/features/dashboard/presentation/store_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/catalog_router_harness.dart';
import '../../support/fake_catalog_backend.dart';
import '../../support/fake_catalog_repositories.dart';
import '../../support/fake_catalog_scenario.dart';
import '../../support/fake_product_readiness_builder.dart';

const _wide = Size(1280, 800);
const _narrow = Size(390, 844);
const _model = ProductListItemModel(
  id: 'product-1',
  name: 'Amoxicillin 500mg',
  businessStatus: ProductBusinessStatus.active,
  readinessStatus: ProductReadinessStatus.ready,
  baseUnit: 'Hộp',
);
const _historyPath = '/products/items/product-1/change-history';

class _LongHistoryRepository extends FakeProductRepository {
  _LongHistoryRepository({required super.backend});

  int historyCalls = 0;

  @override
  Future<ProductChangeHistoryResultDto> getChangeHistory({
    required String productId,
    int limit = 50,
    int offset = 0,
    List<String>? changeCategories,
  }) async {
    historyCalls++;
    final all = [
      for (var i = 0; i < 25; i++)
        ProductChangeHistoryEntryDto(
          id: 'h$i',
          occurredAt: DateTime.utc(2026, 11, 20).subtract(Duration(hours: i)),
          actorDisplayName: 'Lan Anh',
          changeType: null,
          summary: 'Mục $i',
        ),
    ];
    return ProductChangeHistoryResultDto(
      productId: productId,
      items: all.skip(offset).take(limit).toList(),
      totalCount: all.length,
    );
  }
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _open(WidgetTester tester, Size size, {String location = '/products/items/product-1'}) async {
  await pumpCatalogApp(tester, size: size, location: location);
  await _settle(tester);
}

Future<void> _pushHistory(WidgetTester tester, [String path = _historyPath]) async {
  appRouter.push(path, extra: _model);
  await _settle(tester);
}

Future<void> _tapHistoryRow(WidgetTester tester) async {
  final row = find.text('Lịch sử thay đổi');
  await tester.ensureVisible(row);
  await tester.pump();
  await tester.tap(row);
  await _settle(tester);
}

int _calls(String name) =>
    (getIt<ProductRepository>() as FakeProductRepository).calls.where((c) => c == name).length;

Finder _allOf(Type type) => find.byType(type, skipOffstage: false);

ProductReadinessViewDto _readiness() => FakeProductReadinessBuilder.build(
  productId: 'product-1',
  productName: 'Amoxicillin 500mg',
  hasBaseUnit: false,
  hasImages: true,
  hasStock: true,
  hasBasePrice: true,
  hasPriceBand: true,
  hasRequiredCustomFields: true,
);

void main() {
  setUp(setUpCatalogRouterTest);
  tearDown(tearDownCatalogRouterTest);

  testWidgets('subroute_dialog_over_area_at_1280', (tester) async {
    await _open(tester, _wide);
    await _pushHistory(tester);

    expect(find.byType(ProductRouteDialog), findsOneWidget);
    expect(
      find.descendant(of: find.byType(ProductRouteDialog), matching: find.text('Lịch sử thay đổi')),
      findsOneWidget,
    );
    expect(_allOf(ProductCatalogTabPage), findsOneWidget);
    expect(_allOf(ProductControlCenterPage), findsOneWidget);
    expect(_allOf(StoreShell), findsOneWidget);
    expect(tester.getSize(find.byType(ProductRouteDialog)).width, 880);
  });

  testWidgets('subroute_full_page_at_390', (tester) async {
    await _open(tester, _narrow);
    await _pushHistory(tester);

    expect(find.byType(ProductRouteDialog), findsNothing);
    expect(tester.getSize(find.byType(ProductChangeHistoryPage)), _narrow);
    expect(
      find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.arrowBack).hitTestable(),
      findsOneWidget,
    );
    expect(find.text('Thêm').hitTestable(), findsNothing);
  });

  testWidgets('subroute_back_closes_dialog_only', (tester) async {
    await _open(tester, _wide);
    await _pushHistory(tester);

    appRouter.go('/products/items/product-1');
    await _settle(tester);

    expect(find.byType(ProductRouteDialog), findsNothing);
    expect(find.byType(ProductControlCenterPage), findsOneWidget);
    expect(catalogCurrentPath, '/products/items/product-1');
  });

  testWidgets('subroute_scrim_and_close_pop', (tester) async {
    await _open(tester, _wide);

    await _pushHistory(tester);
    await tester.tapAt(const Offset(20, 20));
    await _settle(tester);
    expect(find.byType(ProductRouteDialog), findsNothing);
    expect(catalogCurrentPath, '/products/items/product-1');

    await _pushHistory(tester);
    await tester.tap(
      find.descendant(of: find.byType(ProductRouteDialog), matching: find.byTooltip('Đóng')),
    );
    await _settle(tester);
    expect(find.byType(ProductRouteDialog), findsNothing);

    await _pushHistory(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _settle(tester);
    expect(find.byType(ProductRouteDialog), findsNothing);
    expect(catalogCurrentPath, '/products/items/product-1');
  });

  testWidgets('subroute_resize_keeps_state', (tester) async {
    final repo = _LongHistoryRepository(
      backend: FakeCatalogBackend(scenario: FakeCatalogScenario.guidedCreateOk),
    );
    await pumpCatalogApp(
      tester,
      size: _wide,
      location: '/products/items/product-1',
      backend: repo.backend,
      productRepository: repo,
    );
    await _settle(tester);
    await _pushHistory(tester);
    expect(repo.historyCalls, 1);

    ProductChangeHistoryCubit cubit() => tester
        .element(find.descendant(
          of: find.byType(ProductChangeHistoryPage),
          matching: find.text('Lịch sử thay đổi'),
        ))
        .read<ProductChangeHistoryCubit>();
    final before = cubit();

    tester.view.physicalSize = const Size(700, 800);
    await _settle(tester);
    expect(find.byType(ProductRouteDialog), findsNothing);
    expect(cubit(), same(before));
    expect(cubit().state.items, hasLength(20));
    expect(repo.historyCalls, 1);

    tester.view.physicalSize = _wide;
    await _settle(tester);
    expect(find.byType(ProductRouteDialog), findsOneWidget);
    expect(cubit(), same(before));
    expect(repo.historyCalls, 1);
  });

  testWidgets('subroute_without_extra_redirects', (tester) async {
    await _open(tester, _wide, location: '/products/items/product-1/checklist');
    expect(catalogCurrentPath, '/products/items/product-1');
  });

  for (final size in [_narrow, _wide]) {
    testWidgets('subroute_pushed_from_ui_single_pcc ${size.width.toInt()}', (tester) async {
      await _open(tester, size, location: '/products/items');
      await tester.tap(find.byKey(const ValueKey('product_row_product-1')));
      await _settle(tester);
      final loads = _calls('getControlCenter');

      await _tapHistoryRow(tester);

      expect(catalogCurrentPath, _historyPath);
      expect(find.byType(ProductChangeHistoryPage), findsOneWidget);
      expect(_allOf(ProductControlCenterPage), findsOneWidget);
      expect(_allOf(StoreShell), findsOneWidget);
      expect(_calls('getControlCenter'), loads);
    });
  }

  testWidgets('subroute_from_view_stays_on_view', (tester) async {
    await _open(tester, _narrow, location: '/products/items');
    appRouter.push('/products/items/product-1/view');
    await _settle(tester);
    final shells = _allOf(StoreShell).evaluate().length;

    await _tapHistoryRow(tester);
    expect(catalogCurrentPath, '/products/items/product-1/view/change-history');
    expect(_allOf(StoreShell).evaluate().length, shells);

    appRouter.pop();
    await _settle(tester);
    expect(catalogCurrentPath, '/products/items/product-1/view');
  });

  testWidgets('subroute_view_without_extra_redirects_to_view', (tester) async {
    await _open(tester, _narrow, location: '/products/items/product-1/view/checklist');
    expect(catalogCurrentPath, '/products/items/product-1/view');
  });

  testWidgets('subroute_dialog_built_once', (tester) async {
    await _open(tester, _wide);
    appRouter.push(
      '/products/items/product-1/checklist',
      extra: ProductReadinessChecklistRouteArgs(readinessView: _readiness(), product: _model),
    );
    await _settle(tester);

    expect(find.byType(ProductRouteDialog), findsOneWidget);
    expect(find.byKey(const Key('wgt_e02_u03_checklist')), findsOneWidget);
    expect(tester.getSize(find.byType(ProductRouteDialog)).width, 560);
  });

  for (final page in <String, Widget>{
    'checklist': ProductReadinessChecklistPage(readinessView: _readiness(), product: _model),
    'history': const ProductChangeHistoryPage(productId: 'product-1', productName: 'Amoxicillin'),
  }.entries) {
    testWidgets('subroute_page_without_scope_is_full_page ${page.key}', (tester) async {
      await pumpCatalogApp(tester, size: _wide);
      await tester.pumpWidget(MaterialApp(theme: VTheme.lightTheme, home: page.value));
      await _settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(ProductRouteDialog), findsNothing);
      expect(find.byType(VPageScaffold), findsOneWidget);
    });
  }
}
