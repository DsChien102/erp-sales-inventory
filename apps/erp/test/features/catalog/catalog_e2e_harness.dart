import 'package:erp/core/di/injection.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/core/supabase/supabase_module.dart';
import 'package:erp/features/catalog/presentation/pages/product_catalog_tab_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_control_center_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_custom_field_group_edit_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_guided_create_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_manual_base_price_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_measurement_units_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_readiness_checklist_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_images_maintenance_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_profile_maintenance_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:erp/features/catalog/presentation/pages/product_price_bands_page.dart';
import 'package:erp/features/catalog/presentation/pages/edit_product_unit_price_band_page.dart';
import 'package:erp/features/catalog/presentation.dart';
import 'package:erp/features/catalog/presentation/pages/product_change_history_page.dart';

import 'support/catalog_test_registry.dart';
import 'support/fake_catalog_scenario.dart';
export 'support/fake_catalog_scenario.dart';
export 'support/fake_product_readiness_builder.dart';
export 'package:erp/features/catalog/data/models.dart' hide ProductChangeHistoryPage;

ProductListItemModel productWithBaseUnit() {
  return const ProductListItemModel(
    id: 'product-1',
    name: 'Amoxicillin 500mg',
    businessStatus: ProductBusinessStatus.active,
    readinessStatus: ProductReadinessStatus.ready,
    baseUnit: 'Hộp',
  );
}

ProductListItemModel productWithoutBaseUnit() {
  return const ProductListItemModel(
    id: 'product-6',
    name: 'Thuốc thiếu đơn vị',
    businessStatus: ProductBusinessStatus.active,
    readinessStatus: ProductReadinessStatus.needsReview,
  );
}

Widget buildMeasurementUnitsRouter(ProductListItemModel product) {
  final router = GoRouter(
    initialLocation: '/products/items/${product.id}/measurement-units',
    routes: [
      GoRoute(
        path: '/products/items/:productId/measurement-units',
        builder: (context, state) => ProductMeasurementUnitsPage(product: product),
      ),
    ],
  );

  return MaterialApp.router(routerConfig: router);
}

class FakeGoTrueClient extends Fake implements GoTrueClient {
  @override
  User? get currentUser => null;

  @override
  Stream<AuthState> get onAuthStateChange => const Stream.empty();
}

class FakeSupabaseClient extends Fake implements SupabaseClient {
  @override
  GoTrueClient get auth => FakeGoTrueClient();
}

Future<void> setUpErpCatalogE2E({
  String scenario = FakeCatalogScenario.guidedCreateOk,
}) async {
  await getIt.reset();
  await initDependencies(supabaseModule: SupabaseModule(FakeSupabaseClient()));
  registerFakeCatalog(getIt, scenario: scenario);
}

class _GuidedCreateE2ELauncher extends StatefulWidget {
  const _GuidedCreateE2ELauncher();

  @override
  State<_GuidedCreateE2ELauncher> createState() => _GuidedCreateE2ELauncherState();
}

class _GuidedCreateE2ELauncherState extends State<_GuidedCreateE2ELauncher> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _openGuidedCreate());
  }

  Future<void> _openGuidedCreate() async {
    final createdProduct = await context.push<ProductListItemModel>('/products/items/new');
    if (!mounted) return;
    if (createdProduct != null) {
      context.go(
        '/products/items/${createdProduct.id}',
        extra: ProductControlCenterRouteArgs(product: createdProduct),
      );
    }
  }

  @override
  Widget build(BuildContext context) => const Scaffold(body: SizedBox.shrink());
}

Widget buildCatalogPostCreateRouter() {
  final router = GoRouter(
    initialLocation: '/products/items',
    routes: [
      GoRoute(
        path: '/products/items',
        builder: (context, state) => const _GuidedCreateE2ELauncher(),
      ),
      GoRoute(
        path: '/products/items/new',
        builder: (context, state) => const ProductGuidedCreatePage(),
      ),
      GoRoute(
        path: '/products/items/:productId',
        builder: (context, state) {
          final args = state.extra as ProductControlCenterRouteArgs;
          return ProductControlCenterPage(
            productId: args.product.id,
            initialProduct: args.product,
          );
        },
      ),
      // SKU trùng → "Mở sản phẩm …" đi tới route xem độc lập.
      GoRoute(
        path: '/products/items/:productId/view',
        builder: (context, state) => ProductControlCenterPage(
          productId: state.pathParameters['productId']!,
          initialProduct: state.extra as ProductListItemModel?,
        ),
      ),
      GoRoute(
        path: '/products/items/:productId/checklist',
        builder: (context, state) {
          final args = state.extra as ProductReadinessChecklistRouteArgs;
          return ProductReadinessChecklistPage(
            readinessView: args.readinessView,
            product: args.product,
            customFieldGroupCards: args.customFieldGroupCards,
          );
        },
      ),
      GoRoute(
        path: '/products/items/:productId/measurement-units',
        builder: (context, state) {
          final args = state.extra as ProductMeasurementUnitsRouteArgs;
          return ProductMeasurementUnitsPage(product: args.product);
        },
      ),
      GoRoute(
        path: '/products/items/:productId/manual-base-price',
        builder: (context, state) {
          final args = state.extra as ProductManualBasePriceRouteArgs;
          return ProductManualBasePricePage(
            product: args.product,
            basePriceCard: args.basePriceCard,
          );
        },
      ),
      GoRoute(
        path: '/products/items/:productId/custom-fields/edit',
        builder: (context, state) {
          final args = state.extra as ProductCustomFieldGroupEditRouteArgs;
          return ProductCustomFieldGroupEditPage(args: args);
        },
      ),
    ],
  );

  return MaterialApp.router(routerConfig: router);
}

/// Back-compat alias for US-01 E2E (same routes; checklist route unused).
Widget buildGuidedCreateRouter() => buildCatalogPostCreateRouter();

Widget buildCatalogDiscoveryRouter() {
  final router = GoRouter(
    initialLocation: '/products/items',
    routes: [
      GoRoute(
        path: '/products/items',
        builder: (context, state) => const ProductCatalogTabPage(),
      ),
      GoRoute(
        path: '/products/items/new',
        builder: (context, state) => const ProductGuidedCreatePage(),
      ),
      GoRoute(
        path: '/products/items/:productId',
        builder: (context, state) {
          final args = state.extra as ProductControlCenterRouteArgs;
          return ProductControlCenterPage(
            productId: args.product.id,
            initialProduct: args.product,
          );
        },
      ),
      GoRoute(
        path: '/products/items/:productId/checklist',
        builder: (context, state) {
          final args = state.extra as ProductReadinessChecklistRouteArgs;
          return ProductReadinessChecklistPage(
            readinessView: args.readinessView,
            product: args.product,
            customFieldGroupCards: args.customFieldGroupCards,
          );
        },
      ),
      GoRoute(
        path: '/products/items/:productId/measurement-units',
        builder: (context, state) {
          final args = state.extra as ProductMeasurementUnitsRouteArgs;
          return ProductMeasurementUnitsPage(product: args.product);
        },
      ),
      GoRoute(
        path: '/products/items/:productId/manual-base-price',
        builder: (context, state) {
          final args = state.extra as ProductManualBasePriceRouteArgs;
          return ProductManualBasePricePage(
            product: args.product,
            basePriceCard: args.basePriceCard,
          );
        },
      ),
      GoRoute(
        path: '/products/items/:productId/price-bands',
        builder: (context, state) {
          final args = state.extra as ProductPriceBandsRouteArgs;
          return ProductPriceBandsPage(
            args: args,
          );
        },
      ),
      GoRoute(
        path: '/products/items/:productId/price-bands/edit',
        builder: (context, state) {
          final args = state.extra as EditProductUnitPriceBandRouteArgs;
          return EditProductUnitPriceBandPage(
            args: args,
          );
        },
      ),
      GoRoute(
        path: '/products/items/:productId/profile-maintenance',
        builder: (context, state) {
          final product = state.extra as ProductListItemModel;
          return ProductProfileMaintenancePage(product: product);
        },
      ),
      GoRoute(
        path: '/products/items/:productId/images-maintenance',
        builder: (context, state) {
          final product = state.extra as ProductListItemModel;
          return ProductImagesMaintenancePage(product: product);
        },
      ),
      GoRoute(
        path: '/products/items/:productId/custom-fields/edit',
        builder: (context, state) {
          final args = state.extra as ProductCustomFieldGroupEditRouteArgs;
          return ProductCustomFieldGroupEditPage(args: args);
        },
      ),
      GoRoute(
        path: '/products/items/:productId/change-history',
        builder: (context, state) {
          final product = state.extra as ProductListItemModel;
          return ProductChangeHistoryPage(
            productId: product.id,
            productName: product.name,
          );
        },
      ),
    ],
  );

  return MaterialApp.router(routerConfig: router);
}

Widget buildCustomFieldSettingsRouter() {
  final navKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: navKey,
    initialLocation: '/more/product-settings/custom-fields',
    routes: productSettingsRoutes(parentNavigatorKey: navKey),
  );

  return MaterialApp.router(routerConfig: router);
}

Future<void> tapEditProfile(WidgetTester tester) async {
  final row = find.byKey(const Key('pcc_row_profile'));
  await tester.ensureVisible(row);
  await tester.tap(row);
  await tester.pumpAndSettle();
}

Future<void> tapEditImages(WidgetTester tester) async {
  final row = find.byKey(const Key('pcc_row_images'));
  await tester.ensureVisible(row);
  await tester.tap(row);
  await tester.pumpAndSettle();
}

Widget buildPccMaintenanceRouter(ProductListItemModel product) {
  final router = GoRouter(
    initialLocation: '/products/items/${product.id}',
    routes: [
      GoRoute(
        path: '/products/items/:productId',
        builder: (context, state) => ProductControlCenterPage(
          productId: product.id,
          initialProduct: product,
        ),
      ),
      GoRoute(
        path: '/products/items/:productId/profile-maintenance',
        builder: (context, state) {
          final maintenanceProduct = state.extra as ProductListItemModel;
          return ProductProfileMaintenancePage(product: maintenanceProduct);
        },
      ),
      GoRoute(
        path: '/products/items/:productId/images-maintenance',
        builder: (context, state) {
          final maintenanceProduct = state.extra as ProductListItemModel;
          return ProductImagesMaintenancePage(product: maintenanceProduct);
        },
      ),
      GoRoute(
        path: '/products/items/:productId/checklist',
        builder: (context, state) {
          final args = state.extra as ProductReadinessChecklistRouteArgs;
          return ProductReadinessChecklistPage(
            readinessView: args.readinessView,
            product: args.product,
            customFieldGroupCards: args.customFieldGroupCards,
          );
        },
      ),
      GoRoute(
        path: '/products/items/:productId/custom-fields/edit',
        builder: (context, state) {
          final args = state.extra as ProductCustomFieldGroupEditRouteArgs;
          return ProductCustomFieldGroupEditPage(args: args);
        },
      ),
      GoRoute(
        path: '/products/items/:productId/change-history',
        builder: (context, state) {
          final historyProduct = state.extra as ProductListItemModel;
          return ProductChangeHistoryPage(
            productId: historyProduct.id,
            productName: historyProduct.name,
          );
        },
      ),
    ],
  );

  return MaterialApp.router(routerConfig: router);
}

Future<void> tapEditStock(WidgetTester tester) async {
  final row = find.byKey(const Key('pcc_row_stock'));
  await tester.ensureVisible(row);
  await tester.tap(row);
  await tester.pumpAndSettle();
}

Future<void> tapEditBasePrice(WidgetTester tester) async {
  final row = find.byKey(const Key('pcc_row_basePrice'));
  await tester.ensureVisible(row);
  await tester.tap(row);
  await tester.pumpAndSettle();
}

Future<void> tapEditPriceBand(WidgetTester tester) async {
  final row = find.byKey(const Key('pcc_row_priceBand'));
  await tester.ensureVisible(row);
  await tester.tap(row);
  await tester.pumpAndSettle();
}

Future<void> tapEditCustomFieldGroup(WidgetTester tester, String groupName) async {
  final row = find.text(groupName);
  await tester.ensureVisible(row);
  await tester.tap(row);
  await tester.pumpAndSettle();
}

Future<void> openPriceBandEditor(WidgetTester tester) async {
  await tapEditPriceBand(tester);
  // Nút "Thiết lập khung giá" / "Sửa khung giá" của đơn vị đầu tiên (T2-F4).
  final edit = find.byWidgetPredicate(
    (w) => w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('btn_price_band_edit_'),
  );
  await tester.ensureVisible(edit.first);
  await tester.tap(edit.first);
  await tester.pumpAndSettle();
}

Widget buildPccPriceBandRouter(ProductListItemModel product) {
  final router = GoRouter(
    initialLocation: '/products/items/${product.id}',
    routes: [
      GoRoute(
        path: '/products/items/:productId',
        builder: (context, state) => ProductControlCenterPage(
          productId: product.id,
          initialProduct: product,
        ),
      ),
      GoRoute(
        path: '/products/items/:productId/price-bands',
        builder: (context, state) {
          final args = state.extra as ProductPriceBandsRouteArgs;
          return ProductPriceBandsPage(
            args: args,
          );
        },
      ),
      GoRoute(
        path: '/products/items/:productId/price-bands/edit',
        builder: (context, state) {
          final args = state.extra as EditProductUnitPriceBandRouteArgs;
          return EditProductUnitPriceBandPage(
            args: args,
          );
        },
      ),
    ],
  );

  return MaterialApp.router(routerConfig: router);
}

Future<void> goToGuidedStep(WidgetTester tester, int index) async {
  final navFinder = find.byKey(Key('guided_nav_$index'));
  if (navFinder.evaluate().isNotEmpty) {
    await tester.tap(navFinder);
    await tester.pumpAndSettle();
    return;
  }

  for (var guard = 0; guard < 15; guard++) {
    if (find.textContaining('Bước ${index + 1}/').evaluate().isNotEmpty) {
      return;
    }
    final priceNext = find.byKey(const Key('btn_guided_price_band_confirm'));
    final stepNext = find.byKey(const Key('btn_guided_step_next'));
    final target = priceNext.evaluate().isNotEmpty ? priceNext : stepNext;
    if (target.evaluate().isEmpty) return;
    await tester.tap(target);
    await tester.pumpAndSettle();
  }
}

Future<void> createMinimalProduct(
  WidgetTester tester, {
  String name = 'Amoxicillin 100ml',
  String? baseUnit,
}) async {
  await tester.enterText(find.byKey(const Key('input_guided_name')), name);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();

  if (baseUnit != null) {
    await goToGuidedStep(tester, 2);
    await tester.enterText(
      find.byKey(const Key('input_guided_base_unit')),
      baseUnit,
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  await tester.tap(find.byKey(const Key('btn_guided_save')));
  await tester.pumpAndSettle();
}

/// Chữ [text] nằm trong dòng PCC [row] (`pcc_row_<row>`).
Finder pccRowText(String row, String text) => find.descendant(
  of: find.byKey(Key('pcc_row_$row')),
  matching: find.text(text),
);

