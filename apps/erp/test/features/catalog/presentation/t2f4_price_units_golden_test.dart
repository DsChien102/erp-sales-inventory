// T2-F4 Task 6 — ảnh SP-09, 11, 12, 13 để đối chiếu prototype (docs/refactor/plans/T2/img/T2-F4).
// Mọi ca dựng **cả khu Sản phẩm** (StoreShell + ProductAreaShell + PCC p1, như golden T2-F2) rồi mở màn
// con bằng `ProductSubroutePage` thật: web (≥ 840) = hộp thoại trên khu, iPhone = toàn màn.
// Dữ liệu chép từ `app/sub.js` (`unitsState`, `basePriceState`, `priceBandsState`, `editBandState`).
// Cập nhật: flutter test test/features/catalog/presentation/t2f4_price_units_golden_test.dart --update-goldens
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/config/wide_layout.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/router/root_navigator_key.dart';
import 'package:erp/core/session/models/session_principal.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/core/session/session_state.dart';
import 'package:erp/core/session/session_store.dart';
import 'package:erp/features/catalog/data/measurement_unit_repository.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/data/product_price_repository.dart';
import 'package:erp/features/catalog/data/product_repository.dart';
import 'package:erp/features/catalog/logic/product_list_cubit.dart';
import 'package:erp/features/catalog/logic/product_list_filter.dart';
import 'package:erp/features/catalog/presentation/models/product_list_item_model.dart';
import 'package:erp/features/catalog/presentation/models/product_readiness_status.dart';
import 'package:erp/features/catalog/presentation/pages/edit_product_unit_price_band_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_catalog_tab_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_control_center_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_manual_base_price_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_measurement_units_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_price_bands_page.dart';
import 'package:erp/features/catalog/presentation/product_area_shell.dart';
import 'package:erp/features/catalog/presentation/routing/product_subroute_page.dart';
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
import '../support/catalog_test_registry.dart';
import '../support/fake_catalog_backend.dart';
import '../support/fake_catalog_repositories.dart';
import '../support/fake_catalog_scenario.dart';
import '../support/paged_product_repository.dart' show listItem;
import '../support/pcc_fixtures.dart';

const _name = 'Amoxicillin 500mg';

// ---------------------------------------------------------------- khu Sản phẩm phía sau

/// `PRODUCTS` của prototype (app/data.js), rút gọn như golden T2-F2.
final _products = <ProductListItemDto>[
  listItem(1, name: _name, tradeName: 'Amoxi-Vet 500', unit: 'hộp'),
  listItem(2, name: 'Thức ăn hạt cho chó con 1,5kg', tradeName: 'Puppy Mini', price: 289000, unit: 'túi', stock: 12),
  listItem(3, name: 'Vắc-xin 5 bệnh cho chó', price: null, unit: 'lọ', stock: 0),
  listItem(4, name: 'Dầu tắm trị ve rận cho chó mèo 250ml', tradeName: 'Fleaway', price: 95000, unit: 'chai', stock: 40),
  listItem(5, name: 'Men tiêu hoá Bio-Pet', price: null, unit: null, stock: 0),
  listItem(6, name: 'Cát vệ sinh cho mèo 10L', tradeName: 'Cát đậu nành', price: 145000, unit: 'bao', stock: 0,
      status: ProductBusinessStatus.inactive),
  listItem(7, name: 'Thuốc nhỏ gáy trị ve mèo dưới 4kg', tradeName: 'Spot-on Cat', price: 1250000, unit: 'hộp', stock: 3),
  listItem(8, name: 'Pate cho mèo vị cá ngừ 85g', price: 18000, unit: 'lon', stock: 120),
];

class _AreaRepo extends FakeProductRepository {
  _AreaRepo() : super(backend: FakeCatalogBackend(scenario: FakeCatalogScenario.pccReadyToSell));

  @override
  Future<ProductSearchResultDto> search({ProductSearchCriteria? criteria, int limit = 50, int offset = 0}) async =>
      ProductSearchResultDto(
        items: offset == 0 ? _products : const [],
        totalCount: 48,
        readyToSellCount: 31,
        incompleteCount: 17,
        inactiveCount: 3,
      );

  @override
  Future<ProductControlCenterDto> getControlCenter(String productId) async => pccDto();

  @override
  Future<ProductReadinessViewDto> getReadiness(String productId) async => ProductReadinessViewDto(
    productId: productId,
    productName: _name,
    readinessSummary: const ReadinessSummaryDto(status: ReadinessStatus.readyToSell),
  );
}

// ---------------------------------------------------------------- SP-09 đơn vị (← unitsState)

const _hop = ProductUnitDto(id: 'u-hop', name: 'hộp', conversionRateToBase: 1, isBaseUnit: true, isActive: true);
const _thung = ProductUnitDto(id: 'u-thung', name: 'thùng', conversionRateToBase: 20, isBaseUnit: false, isActive: true);
const _loc = ProductUnitDto(id: 'u-loc', name: 'lốc', conversionRateToBase: 5, isBaseUnit: false, isActive: true);
const _ket = ProductUnitDto(id: 'u-ket', name: 'két', conversionRateToBase: 24, isBaseUnit: false, isActive: false);
const _allConv = [_thung, _loc, _ket];

class _UnitsRepo extends FakeMeasurementUnitRepository {
  _UnitsRepo({this.base = 'hộp', this.conv = _allConv, this.fail = false, this.deleteBlocked = false})
    : super(backend: FakeCatalogBackend());

  String base;
  List<ProductUnitDto> conv;
  final bool fail;
  final bool deleteBlocked;

  @override
  Future<List<TenantMeasurementUnitDto>> listTenantUnits({String? keyword, int limit = 50}) async => const [];

  @override
  Future<ProductUnitsDto> listProductUnits(String productId, {bool includeInactive = false}) async {
    if (fail) throw Exception('boom');
    return ProductUnitsDto(
      productId: productId,
      baseUnitName: base,
      units: [if (base.isNotEmpty) _hop, ...conv],
    );
  }

  @override
  Future<void> addConversionUnit({
    required String productId,
    required String unitName,
    required double conversionRateToBase,
  }) async {
    conv = _allConv;
  }

  @override
  Future<void> deleteConversionUnit({required String productId, required String productUnitId}) async {
    if (deleteBlocked) {
      throw const AppException(
        CatalogErrorCodes.conversionUnitDeleteBlocked,
        serverMessage: 'Không thể xóa đơn vị này vì đã có dữ liệu phụ thuộc. '
            'Hãy dùng "Tắt đơn vị" để bảo toàn lịch sử.',
      );
    }
  }
}

// ---------------------------------------------------------------- SP-11…13 giá (← basePriceState, priceBandsState, editBandState)

const _suggestion = ProductUnitPriceSuggestionDto(
  productId: 'p1',
  productUnitId: 'u-hop',
  basePrice: 80000,
  currency: 'VND',
  canSuggest: true,
  suggestedListBeforeVat: 102400,
  suggestedFloorBeforeVat: 91200,
  storePriceRuleId: 'r1',
  storePriceRuleName: 'Khung giá mặc định',
);

const _noBaseSuggestion = ProductUnitPriceSuggestionDto(
  productId: 'p1',
  productUnitId: 'u-hop',
  basePrice: 0,
  currency: 'VND',
  canSuggest: false,
  storePriceRuleId: 'r1',
);

const _bandsDefault = ProductUnitPriceBandsDto(
  productId: 'p1',
  baseUnitName: 'hộp',
  basePrice: 80000,
  rows: [
    ProductUnitPriceBandRowDto(
      productUnitId: 'u-hop',
      unitName: 'hộp',
      isBaseUnit: true,
      isActive: true,
      isMissing: false,
      basePrice: 80000,
      sourceType: PriceBandSourceType.manual,
      listAfterVat: 125000,
      floorAfterVat: 110000,
    ),
    ProductUnitPriceBandRowDto(
      productUnitId: 'u-thung',
      unitName: 'thùng',
      isBaseUnit: false,
      isActive: true,
      isMissing: true,
      basePrice: 1600000,
    ),
    ProductUnitPriceBandRowDto(
      productUnitId: 'u-ket',
      unitName: 'két',
      isBaseUnit: false,
      isActive: false,
      isMissing: true,
    ),
  ],
);

const _bandsPending = ProductUnitPriceBandsDto(
  productId: 'p1',
  baseUnitName: 'hộp',
  rows: [
    ProductUnitPriceBandRowDto(
      productUnitId: 'u-hop',
      unitName: 'hộp',
      isBaseUnit: true,
      isActive: true,
      isMissing: false,
      sourceType: PriceBandSourceType.customConfig,
      listAfterVat: 0,
      floorAfterVat: 0,
      listMarkupRatio: 0.35,
      floorMarkupRatio: 0.15,
    ),
    ProductUnitPriceBandRowDto(
      productUnitId: 'u-thung',
      unitName: 'thùng',
      isBaseUnit: false,
      isActive: true,
      isMissing: true,
    ),
  ],
);

const _manualBand = ProductUnitPriceBandRowDto(
  productUnitId: 'u-hop',
  unitName: 'hộp',
  isBaseUnit: true,
  isActive: true,
  isMissing: false,
  basePrice: 80000,
  sourceType: PriceBandSourceType.manual,
  listAfterVat: 125000,
  floorAfterVat: 110000,
);

const _storeBand = ProductUnitPriceBandRowDto(
  productUnitId: 'u-hop',
  unitName: 'hộp',
  isBaseUnit: true,
  isActive: true,
  isMissing: false,
  basePrice: 80000,
  sourceType: PriceBandSourceType.ruleBased,
  listAfterVat: 102400,
  floorAfterVat: 91200,
);

class _PriceRepo extends FakeProductPriceRepository {
  _PriceRepo({this.bands, this.bandsError, this.holdBands = false, this.suggestion = _suggestion, this.holdSave = false})
    : super(backend: FakeCatalogBackend());

  final ProductUnitPriceBandsDto? bands;
  final Object? bandsError;
  final bool holdBands;
  final ProductUnitPriceSuggestionDto suggestion;
  final bool holdSave;

  @override
  Future<ProductUnitPriceBandsDto> listUnitPriceBands(String productId) async {
    if (holdBands) await Completer<void>().future;
    if (bandsError != null) throw bandsError!;
    return bands ?? _bandsDefault;
  }

  @override
  Future<ProductUnitPriceSuggestionDto> suggestUnitPrice({required String productId, String? productUnitId}) async =>
      suggestion;

  @override
  Future<void> setManualBasePrice({required String productId, required double basePrice, String currency = 'VND'}) async {
    if (holdSave) await Completer<void>().future;
  }

  @override
  Future<void> applyStorePriceRule({
    required String productId,
    String? productUnitId,
    String? storePriceRuleId,
    int? basePriceVersion,
    bool confirmOverwrite = false,
  }) async {
    if (!confirmOverwrite) {
      throw const AppException(
        CatalogErrorCodes.priceBandOverwriteRequired,
        details: {'existing_list_after_vat': 125000, 'existing_floor_after_vat': 110000},
      );
    }
  }
}

// ---------------------------------------------------------------- chụp

Future<void> _pump(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 350));
  }
}

Future<void> _capture(
  WidgetTester tester, {
  required String name,
  required int width,
  required Widget page,
  double maxWidth = 600,
  bool hideWhenCovered = false,
  _UnitsRepo? units,
  _PriceRepo? prices,
  Future<void> Function()? act,
}) async {
  final narrow = width < 840;
  tester.view.physicalSize = Size(width.toDouble(), narrow ? 844 : 800);
  tester.view.devicePixelRatio = 1.0;
  if (narrow) {
    tester.view.padding = const FakeViewPadding(top: 30, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 30, bottom: 34);
  }
  addTearDown(tester.view.reset);

  final getIt = GetIt.instance;
  await getIt.reset();
  registerFakeCatalog(getIt, scenario: FakeCatalogScenario.pccReadyToSell, registerExecutionContext: false);
  final area = _AreaRepo();
  final store = SessionStore()
    ..apply(
      const SessionPrincipal(userId: 'u1', tenantId: 't1', role: 'owner', isOwner: true, permissions: []),
    );
  getIt
    ..unregister<ProductRepository>()
    ..registerSingleton<ProductRepository>(area)
    ..unregister<MeasurementUnitRepository>()
    ..registerSingleton<MeasurementUnitRepository>(units ?? _UnitsRepo())
    ..unregister<ProductPriceRepository>()
    ..registerSingleton<ProductPriceRepository>(prices ?? _PriceRepo())
    ..registerSingleton<SessionController>(SessionController(repository: FakeSessionRepository(), store: store));

  final cubit = ProductListCubit(productRepository: area)
    ..fetchProducts(criteria: productListCriteria(ProductListFilter.all));
  addTearDown(cubit.close);

  const model = ProductListItemModel(
    id: 'p1',
    name: _name,
    baseUnit: 'hộp',
    version: 1,
    businessStatus: ProductBusinessStatus.active,
    readinessStatus: ProductReadinessStatus.ready,
  );

  final key = GlobalKey();
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/products/items/p1/sub',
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
              final area = ProductAreaShell(cubit: cubit, selectedId: state.pathParameters['productId'], child: child);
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
                  GoRoute(
                    path: ':productId',
                    builder: (_, _) => const ProductControlCenterPage(productId: 'p1', initialProduct: model),
                    routes: [
                      GoRoute(
                        path: 'sub',
                        parentNavigatorKey: rootNavigatorKey,
                        pageBuilder: (context, state) => ProductSubroutePage<void>(
                          key: state.pageKey,
                          maxWidth: maxWidth,
                          hideWhenCovered: hideWhenCovered,
                          child: page,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  // flutter_test vẽ bóng `elevation` thành viền cứng; tắt để ảnh giống app thật (menu ⋮, hộp thoại).
  // Phải trả lại trong thân test (kiểm bất biến của binding chạy trước `addTearDown`).
  debugDisableShadows = false;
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
    await act();
    await _pump(tester);
  }
  await expectLater(
    find.byKey(key),
    matchesGoldenFile('${repoRoot()}/docs/refactor/plans/T2/img/T2-F4/flutter-$name-$width.png'),
  );
  // Toast tự tắt bằng Timer: cho chạy hết trước khi gỡ cây.
  await tester.pump(const Duration(seconds: 10));
  debugDisableShadows = true;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _pump(tester);
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  final field = find.byKey(Key(key));
  final editable = find.descendant(of: field, matching: find.byType(EditableText));
  await tester.enterText(editable.evaluate().isEmpty ? field : editable, text);
  await tester.pump();
}

// ---------------------------------------------------------------- ca

ProductMeasurementUnitsPage _unitsPage({bool hasBase = true}) => ProductMeasurementUnitsPage(
  product: ProductListItemModel(
    id: 'p1',
    name: _name,
    baseUnit: hasBase ? 'hộp' : null,
    version: 1,
    businessStatus: ProductBusinessStatus.active,
    readinessStatus: ProductReadinessStatus.ready,
  ),
);

ProductManualBasePricePage _basePricePage({bool hasUnit = true, double? amount = 80000}) => ProductManualBasePricePage(
  product: ProductListItemModel(
    id: 'p1',
    name: _name,
    baseUnit: hasUnit ? 'hộp' : null,
    version: 1,
    businessStatus: ProductBusinessStatus.active,
    readinessStatus: ProductReadinessStatus.ready,
  ),
  basePriceCard: ProductBasePriceCardDto(
    mode: BasePriceMode.manual,
    sourceLabel: 'Nhập thủ công',
    baseUnitName: hasUnit ? 'hộp' : null,
    amount: amount,
  ),
);

EditProductUnitPriceBandPage _editPage(ProductUnitPriceBandRowDto row) => EditProductUnitPriceBandPage(
  args: EditProductUnitPriceBandRouteArgs(row: row, productId: 'p1', productName: _name),
);

final _bandsPage = ProductPriceBandsPage(args: ProductPriceBandsRouteArgs(productId: 'p1', productName: _name));

Future<void> _units(WidgetTester tester, String state, int width) {
  var repo = _UnitsRepo();
  var page = _unitsPage();
  Future<void> Function()? act;
  Future<void> openMenu(String id) => _tap(tester, find.byKey(Key('btn_expand_conversion_unit_$id')));
  switch (state) {
    case 'no-base':
      repo = _UnitsRepo(base: '', conv: const []);
      page = _unitsPage(hasBase: false);
    case 'edit-base':
      repo = _UnitsRepo(base: '', conv: const []);
      page = _unitsPage(hasBase: false);
      act = () async {
        await _tap(tester, find.text('Thiết lập đơn vị cơ sở').last);
        await _type(tester, 'input_base_unit_name', 'Hộp');
      };
    case 'no-conv':
      repo = _UnitsRepo(conv: const []);
    case 'adding':
      repo = _UnitsRepo(conv: const [_loc, _ket]);
      act = () async {
        await _tap(tester, find.byKey(const Key('btn_add_conversion_unit')));
        await _type(tester, 'input_conversion_unit_name', 'Thùng');
        await _type(tester, 'input_conversion_unit_rate', '20');
      };
    case 'expanded':
      act = () => openMenu('u-thung');
    case 'expanded-off':
      act = () => openMenu('u-ket');
    case 'toast-added':
      repo = _UnitsRepo(conv: const [_loc, _ket]);
      act = () async {
        await _tap(tester, find.byKey(const Key('btn_add_conversion_unit')));
        await _type(tester, 'input_conversion_unit_name', 'thùng');
        await _type(tester, 'input_conversion_unit_rate', '20');
        await _tap(tester, find.byKey(const Key('btn_submit_conversion_unit')));
      };
    case 'toast-error':
      act = () async {
        await _tap(tester, find.byKey(const Key('btn_add_conversion_unit')));
        await _type(tester, 'input_conversion_unit_name', 'hộp');
        await _type(tester, 'input_conversion_unit_rate', '1');
        await _tap(tester, find.byKey(const Key('btn_submit_conversion_unit')));
      };
    case 'error':
      repo = _UnitsRepo(fail: true);
    // Sheet xác nhận (`units-sheet__*`).
    case 'deactivate':
      act = () async {
        await openMenu('u-thung');
        await _tap(tester, find.byKey(const Key('btn_toggle_conversion_unit_u-thung')));
      };
    case 'reactivate':
      act = () async {
        await openMenu('u-ket');
        await _tap(tester, find.byKey(const Key('btn_toggle_conversion_unit_u-ket')));
      };
    case 'delete':
      act = () async {
        await openMenu('u-thung');
        await _tap(tester, find.byKey(const Key('btn_delete_conversion_unit_u-thung')));
      };
    case 'delete-blocked':
      repo = _UnitsRepo(deleteBlocked: true);
      act = () async {
        await openMenu('u-thung');
        await _tap(tester, find.byKey(const Key('btn_delete_conversion_unit_u-thung')));
        await _tap(tester, find.byKey(const Key('btn_confirm_delete_conversion_unit')));
      };
  }
  const sheets = {'deactivate', 'reactivate', 'delete', 'delete-blocked'};
  return _capture(
    tester,
    name: '${sheets.contains(state) ? 'units-sheet' : 'units'}__$state',
    width: width,
    page: page,
    units: repo,
    act: act,
  );
}

Future<void> _basePrice(WidgetTester tester, String state, int width) {
  var page = _basePricePage();
  var prices = _PriceRepo();
  Future<void> Function()? act;
  switch (state) {
    case 'dirty':
      act = () => _type(tester, 'input_base_price_amount', '85000');
    case 'empty':
      page = _basePricePage(amount: null);
    case 'no-unit':
      page = _basePricePage(hasUnit: false, amount: null);
    case 'saving':
      prices = _PriceRepo(holdSave: true);
      act = () async {
        await _type(tester, 'input_base_price_amount', '85000');
        await tester.tap(find.byKey(const Key('btn_manual_base_price_save')));
        await tester.pump();
      };
  }
  return _capture(tester, name: 'base-price__$state', width: width, page: page, prices: prices, act: act);
}

Future<void> _priceBands(WidgetTester tester, String state, int width) {
  final prices = switch (state) {
    'loading' => _PriceRepo(holdBands: true),
    'no-unit' => _PriceRepo(bandsError: const AppException(CatalogErrorCodes.missingBaseUnit)),
    'error' => _PriceRepo(bandsError: Exception('boom')),
    'pending' => _PriceRepo(bands: _bandsPending),
    _ => _PriceRepo(),
  };
  return _capture(
    tester,
    name: 'price-bands__$state',
    width: width,
    page: _bandsPage,
    maxWidth: 760,
    hideWhenCovered: true,
    prices: prices,
  );
}

Future<void> _editBand(WidgetTester tester, String state, int width) {
  final web = width >= 840;
  String label(String full, String short) => web ? full : short;
  Future<void> select(String full, String short) => _tap(tester, find.text(label(full, short)));
  var row = _manualBand;
  var prices = _PriceRepo();
  Future<void> Function()? act;
  switch (state) {
    case 'store':
      row = _storeBand;
    case 'custom':
      act = () async {
        await select('Tự động riêng theo cấu hình', 'Tự động riêng');
        await _type(tester, 'input_custom_list_margin', '35');
        await _type(tester, 'input_custom_floor_margin', '15');
      };
    case 'manual':
      break;
    case 'floor-error':
      act = () => _type(tester, 'input_manual_floor_price', '130000');
    case 'store-unavailable':
      prices = _PriceRepo(suggestion: _noBaseSuggestion);
      act = () => select('Theo khung giá cửa hàng', 'Giá cửa hàng');
    case 'overwrite':
      act = () async {
        await select('Theo khung giá cửa hàng', 'Giá cửa hàng');
        await _tap(tester, find.byKey(const Key('btn_price_band_save')));
      };
  }
  return _capture(
    tester,
    name: 'edit-band__$state',
    width: width,
    page: _editPage(row),
    maxWidth: 680,
    prices: prices,
    act: act,
  );
}

void main() {
  setUpAll(() async {
    await loadInterFont();
    await _loadIconFonts();
  });
  tearDown(() async => GetIt.instance.reset());

  for (final width in [390, 1280]) {
    for (final s in [
      'default', 'no-base', 'edit-base', 'no-conv', 'adding', 'expanded', 'expanded-off', //
      'toast-added', 'toast-error', 'error', 'deactivate', 'reactivate', 'delete', 'delete-blocked',
    ]) {
      testWidgets('units $s $width', (tester) => _units(tester, s, width));
    }
    for (final s in ['default', 'dirty', 'empty', 'no-unit', 'saving']) {
      testWidgets('base-price $s $width', (tester) => _basePrice(tester, s, width));
    }
    for (final s in ['default', 'loading', 'no-unit', 'error', 'pending']) {
      testWidgets('price-bands $s $width', (tester) => _priceBands(tester, s, width));
    }
    for (final s in ['store', 'custom', 'manual', 'floor-error', 'store-unavailable', 'overwrite']) {
      testWidgets('edit-band $s $width', (tester) => _editBand(tester, s, width));
    }
  }
  // Bề ngang 900: hộp thoại trên ngăn PCC đè (dưới 1024).
  testWidgets('units default 900', (tester) => _units(tester, 'default', 900));
  testWidgets('price-bands default 900', (tester) => _priceBands(tester, 'default', 900));
  testWidgets('edit-band store 900', (tester) => _editBand(tester, 'store', 900));
}

/// Font icon Lucide của `VIcons` + Material của thanh điều hướng (`loadInterFont` chỉ nạp Inter).
Future<void> _loadIconFonts() async {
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
  await (FontLoader('packages/lucide_icons_flutter/Lucide')..addFont(Future.value(ByteData.view(bytes.buffer))))
      .load();

  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot == null) return;
  final material = await File('$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf').readAsBytes();
  await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.view(material.buffer)))).load();
}
