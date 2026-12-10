// T2-F2 Task 6 — ảnh SP-04 / SP-21 / SP-22 để đối chiếu prototype (docs/refactor/plans/T2/img/T2-F2).
// Cập nhật: flutter test test/features/catalog/presentation/t2f2_pcc_golden_test.dart --update-goldens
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
import 'package:erp/features/catalog/data/models.dart' hide ProductChangeHistoryPage;
import 'package:erp/features/catalog/data/product_repository.dart';
import 'package:erp/features/catalog/logic/product_list_cubit.dart';
import 'package:erp/features/catalog/logic/product_list_filter.dart';
import 'package:erp/features/catalog/presentation/models/product_list_item_model.dart';
import 'package:erp/features/catalog/presentation/models/product_readiness_status.dart';
import 'package:erp/features/catalog/presentation/pages/product_catalog_tab_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_change_history_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_control_center_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_readiness_checklist_page.dart';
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
import '../support/fake_catalog_backend.dart';
import '../support/fake_catalog_repositories.dart';
import '../support/fake_catalog_scenario.dart';
import '../support/paged_product_repository.dart' show listItem;
import '../support/pcc_fixtures.dart';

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

/// `HIST` của prototype; người làm ghi tên (Q23). Giờ ICT = UTC + 7.
ProductChangeHistoryEntryDto _hist(
  int i,
  ProductChangeHistoryAction type,
  DateTime ict, {
  String actor = 'Lan Anh',
  String? before,
  String? after,
  bool masked = false,
  ProductPriceBandHistoryChangeDto? band,
}) => ProductChangeHistoryEntryDto(
  id: 'h$i',
  occurredAt: ict.subtract(const Duration(hours: 7)),
  actorDisplayName: actor,
  changeType: type,
  summary: '',
  valueBefore: before,
  valueAfter: after,
  isSensitiveMasked: masked,
  priceBandChange: band,
);

ProductPriceBandHistoryChangeDto _band(
  PriceBandSourceType from,
  int list0,
  int floor0,
  int list1,
  int floor1,
  ProductPriceBandHistoryTrigger trigger,
) => ProductPriceBandHistoryChangeDto(
  productUnitId: 'u',
  unitName: 'hộp',
  currency: 'VND',
  trigger: trigger,
  before: ProductPriceBandHistorySnapshotDto(sourceType: from, listPrice: list0, floorPrice: floor0),
  after: ProductPriceBandHistorySnapshotDto(
    sourceType: PriceBandSourceType.ruleBased,
    listPrice: list1,
    floorPrice: floor1,
  ),
);

final _history = <ProductChangeHistoryEntryDto>[
  _hist(0, ProductChangeHistoryAction.priceBandUpdated, DateTime.utc(2026, 11, 20, 15, 42),
      band: _band(PriceBandSourceType.manual, 120000, 100000, 125000, 110000,
          ProductPriceBandHistoryTrigger.direct)),
  _hist(1, ProductChangeHistoryAction.manualBasePriceSet, DateTime.utc(2026, 11, 20, 15, 40)),
  _hist(2, ProductChangeHistoryAction.profileUpdated, DateTime.utc(2026, 11, 18, 9, 12),
      before: 'Amoxicillin', after: 'Amoxicillin 500mg'),
  _hist(3, ProductChangeHistoryAction.priceBandUpdated, DateTime.utc(2026, 11, 15, 10, 3),
      band: _band(PriceBandSourceType.ruleBased, 115000, 96000, 120000, 100000,
          ProductPriceBandHistoryTrigger.basePriceChanged)),
  _hist(4, ProductChangeHistoryAction.statusChanged, DateTime.utc(2026, 11, 12, 14, 5),
      actor: 'Minh Quân', before: 'inactive', after: 'active'),
  _hist(5, ProductChangeHistoryAction.statusChanged, DateTime.utc(2026, 11, 10, 8, 30),
      actor: 'Minh Quân', before: 'active', after: 'inactive'),
  _hist(6, ProductChangeHistoryAction.customFieldValuesUpdated, DateTime.utc(2026, 11, 5, 11, 20),
      masked: true, before: 'x', after: 'y'),
  _hist(7, ProductChangeHistoryAction.created, DateTime.utc(2026, 11, 1, 8)),
];

List<ProductChangeHistoryEntryDto> _preview(
  ProductChangeHistoryAction type,
  int day,
  int hour,
  int minute,
) => [_hist(0, type, DateTime.utc(2026, 11, day, hour, minute))];

const _stockWarning = 'Sản phẩm vẫn còn tồn kho hiện hành.';

ProductPriceBandCardDto _list(int list, int floor, {bool custom = false}) =>
    ProductPriceBandCardDto(
      listAfterVat: list,
      floorAfterVat: floor,
      unitName: custom ? 'lon' : null,
      sourceType: custom ? PriceBandSourceType.customConfig : PriceBandSourceType.ruleBased,
      storePriceRuleName: custom ? null : 'Khung giá mặc định',
      isCustomOverride: custom,
    );

/// `PCC` của prototype (app/pcc.js).
final _pcc = <String, ProductControlCenterDto>{
  'p1': pccDto(note: 'Hàng nhập từ NCC Thú y Sài Gòn.'),
  'p3': pccDto(
    name: 'Vắc-xin 5 bệnh cho chó',
    images: 0,
    sku: 'VX5B',
    barcode: null,
    baseUnit: 'lọ',
    stock: 0,
    basePrice: null,
    band: null,
    note: '',
    blockers: ['missing_image', 'missing_price', 'missing_price_band', 'missing_required_custom_fields'],
    groups: [pccGroup(filled: 1, missing: true)],
    history: _preview(ProductChangeHistoryAction.created, 19, 10, 15),
  ),
  'p5': pccDto(
    name: 'Men tiêu hoá Bio-Pet',
    images: 0,
    sku: null,
    barcode: null,
    baseUnit: null,
    stock: 0,
    basePrice: null,
    band: null,
    note: '',
    blockers: ['missing_base_unit', 'missing_image', 'missing_price', 'missing_price_band'],
    groups: [],
    history: [],
  ),
  'p6': pccDto(
    name: 'Cát vệ sinh cho mèo 10L',
    images: 1,
    sku: 'CAT10',
    barcode: '8936099887766',
    baseUnit: 'bao',
    stock: 0,
    basePrice: 110000,
    band: _list(145000, 125000),
    note: '',
    status: ProductBusinessStatus.inactive,
    groups: [],
    history: _preview(ProductChangeHistoryAction.statusChanged, 10, 8, 30),
  ),
  'p8': pccDto(
    name: 'Pate cho mèo vị cá ngừ 85g',
    images: 0,
    sku: 'PATE85',
    barcode: '8850006301234',
    baseUnit: 'lon',
    stock: 120,
    basePrice: 12000,
    band: _list(18000, 15000, custom: true),
    note: '',
    blockers: ['missing_image'],
    groups: [],
    history: _preview(ProductChangeHistoryAction.priceBandUpdated, 17, 16, 2),
  ),
};

const _blockerMessages = {
  'missing_base_unit': 'Thiếu đơn vị cơ sở',
  'missing_image': 'Chưa có ảnh sản phẩm',
  'missing_price': 'Thiếu giá',
  'missing_price_band': 'Thiếu khung giá bán',
  'missing_required_custom_fields': 'Thiếu thông tin bổ sung bắt buộc',
};

class _PccRepo extends _GoldenRepo {
  bool holdPcc = false;
  Object? pccError;
  bool holdCheck = false;
  bool holdDelete = false;
  bool canDelete = true;
  List<String> issues = const [];
  bool warnOnDeactivate = false;
  String historyKind = 'loaded';

  @override
  Future<ProductControlCenterDto> getControlCenter(String productId) async {
    if (holdPcc) await Completer<void>().future;
    if (pccError != null) throw pccError!;
    return _pcc[productId]!;
  }

  @override
  Future<ProductReadinessViewDto> getReadiness(String productId) async {
    final data = _pcc[productId]!;
    return ProductReadinessViewDto(
      productId: productId,
      productName: data.profile.name,
      readinessSummary: ReadinessSummaryDto(
        status: data.readinessSummary.status,
        blockers: [
          for (final b in data.readinessSummary.blockers)
            ReadinessBlockerDto(code: b.code, message: _blockerMessages[b.code]!),
        ],
      ),
    );
  }

  @override
  Future<ProductDeletionEligibilityDto> checkDeletionEligibility(String productId) async {
    if (holdCheck) await Completer<void>().future;
    return ProductDeletionEligibilityDto.fromRow({
      'product_id': productId,
      'can_delete': canDelete,
      'issues': [
        for (final message in issues) {'code': 'x', 'message': message},
      ],
    });
  }

  @override
  Future<void> delete({
    required String productId,
    int? expectedVersion,
    String? reason,
    bool confirmAcknowledgeWarnings = false,
  }) async {
    if (holdDelete) await Completer<void>().future;
  }

  @override
  Future<void> deactivate({
    required String productId,
    int? expectedVersion,
    String? reason,
    bool confirmAcknowledgeWarnings = false,
  }) async {
    if (warnOnDeactivate && !confirmAcknowledgeWarnings) {
      throw const AppException(
        CatalogErrorCodes.statusWarningsRequireAck,
        details: {
          'warnings': [
            <String, dynamic>{'code': 'hasStock', 'message': _stockWarning},
          ],
        },
      );
    }
  }

  @override
  Future<void> reactivate({required String productId, int? expectedVersion, String? reason}) async {}

  @override
  Future<ProductChangeHistoryResultDto> getChangeHistory({
    required String productId,
    List<String>? changeCategories,
    int limit = 50,
    int offset = 0,
  }) async {
    if (historyKind == 'loading' || (historyKind == 'more' && offset > 0)) {
      await Completer<void>().future;
    }
    if (historyKind == 'error') throw const AppException(AppErrorCode.unknown);
    final items = historyKind == 'empty'
        ? <ProductChangeHistoryEntryDto>[]
        : historyKind == 'more'
        ? [for (var i = 0; i < 20; i++) _history[i % _history.length]]
        : _history;
    return ProductChangeHistoryResultDto(productId: productId, items: items, totalCount: items.length);
  }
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
  String id = 'p1',
  _PccRepo? repo,
  bool deeplink = false,
  Future<void> Function(_PccRepo repo)? act,
}) async {
  final narrow = width == 390;
  tester.view.physicalSize = Size(width.toDouble(), narrow ? 844 : 800);
  tester.view.devicePixelRatio = 1.0;
  if (narrow) {
    tester.view.padding = const FakeViewPadding(top: 30, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 30, bottom: 34);
  }
  addTearDown(tester.view.reset);

  final fake = repo ?? _PccRepo();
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

  final name0 = _pcc[id]!.profile.name;
  final model = ProductListItemModel(
    id: id,
    name: deeplink ? '' : name0,
    businessStatus: _pcc[id]!.profile.businessStatus,
    readinessStatus: ProductReadinessStatus.ready,
  );

  List<RouteBase> subroutes() => [
    GoRoute(
      path: 'checklist',
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (context, state) {
        final args = state.extra! as ProductReadinessChecklistRouteArgs;
        return ProductSubroutePage<void>(
          key: state.pageKey,
          maxWidth: 560,
          child: ProductReadinessChecklistPage(
            readinessView: args.readinessView,
            product: args.product,
            customFieldGroupCards: args.customFieldGroupCards,
          ),
        );
      },
    ),
    GoRoute(
      path: 'change-history',
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (context, state) => ProductSubroutePage<void>(
        key: state.pageKey,
        maxWidth: 880,
        child: ProductChangeHistoryPage(productId: id, productName: name0),
      ),
    ),
  ];

  final key = GlobalKey();
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/products/items/$id',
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
                  GoRoute(
                    path: ':productId',
                    builder: (_, _) => ProductControlCenterPage(
                      productId: id,
                      initialProduct: deeplink ? null : model,
                    ),
                    routes: subroutes(),
                  ),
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
    await act(fake);
    await _pump(tester);
  }
  await expectLater(
    find.byKey(key),
    matchesGoldenFile('${repoRoot()}/docs/refactor/plans/T2/img/T2-F2/flutter-$name-$width.png'),
  );
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await _pump(tester);
  await tester.tap(finder);
  await _pump(tester);
}

Future<void> _openDanger(WidgetTester tester) =>
    _tapVisible(tester, find.byKey(const Key('btn_product_lifecycle_danger_toggle')));

Future<void> _openAction(WidgetTester tester, String label) async {
  await _openDanger(tester);
  await _tapVisible(tester, find.text(label));
}

void main() {
  setUpAll(() async {
    await loadInterFont();
    await _loadIconFont();
  });

  Future<void> pcc(WidgetTester tester, String state, int width) {
    final repo = _PccRepo();
    var id = 'p1';
    var deeplink = false;
    Future<void> Function(_PccRepo)? act;
    switch (state) {
      case 'ready-no-image':
        id = 'p8';
      case 'incomplete':
        id = 'p3';
      case 'no-unit':
        id = 'p5';
      case 'inactive':
        id = 'p6';
      case 'loading':
        repo.holdPcc = true;
      case 'loading-deeplink':
        repo.holdPcc = true;
        deeplink = true;
      case 'error':
        repo.pccError = const AppException(CatalogErrorCodes.productNotFound);
      case 'danger-open':
        act = (_) async {
          await _openDanger(tester);
          await tester.ensureVisible(find.text('Xoá sản phẩm'));
        };
      case 'danger-open-inactive':
        id = 'p6';
        act = (_) async {
          await _openDanger(tester);
          await tester.ensureVisible(find.text('Xoá sản phẩm'));
        };
      case 'toast-status':
        id = 'p6';
        act = (_) async {
          await _openAction(tester, 'Kinh doanh lại');
          await tester.tap(find.text('Kinh doanh lại').last);
        };
      case 'toast-created':
        act = (_) async => VToast.show(
          tester.element(find.byKey(const Key('wgt_e01_u02_fr01_01'))),
          title: 'Thành công',
          message: 'Sản phẩm đã được khởi tạo!',
          type: VToastType.success,
        );
    }
    return _capture(
      tester,
      name: 'pcc__$state',
      width: width,
      id: id,
      repo: repo,
      deeplink: deeplink,
      act: act,
    );
  }

  Future<void> sheet(WidgetTester tester, String state, int width) {
    final repo = _PccRepo();
    var id = 'p1';
    Future<void> Function(_PccRepo) act = (_) => _openAction(tester, 'Xoá sản phẩm');
    switch (state) {
      case 'deactivate':
        act = (_) => _openAction(tester, 'Ngừng kinh doanh');
      case 'deactivate-warning':
        repo.warnOnDeactivate = true;
        act = (_) async {
          await _openAction(tester, 'Ngừng kinh doanh');
          await tester.tap(find.text('Ngừng kinh doanh').last);
        };
      case 'reactivate':
        id = 'p6';
        act = (_) => _openAction(tester, 'Kinh doanh lại');
      case 'delete-checking':
        repo.holdCheck = true;
      case 'delete':
        id = 'p3';
      case 'delete-warning':
        repo.issues = [_stockWarning];
      case 'delete-blocked':
        repo
          ..canDelete = false
          ..issues = ['Sản phẩm đang có trong đơn hàng chưa hoàn tất.'];
      case 'deleting':
        repo.holdDelete = true;
        act = (_) async {
          await _openAction(tester, 'Xoá sản phẩm');
          await tester.tap(find.text('Xoá sản phẩm').last);
        };
      case 'toast-deleted':
        act = (_) async {
          await _openAction(tester, 'Xoá sản phẩm');
          await tester.tap(find.text('Xoá sản phẩm').last);
        };
    }
    return _capture(tester, name: 'pcc-sheet__$state', width: width, id: id, repo: repo, act: act);
  }

  Future<void> checklist(WidgetTester tester, String state, int width) {
    final id = switch (state) {
      'blockers' => 'p3',
      'no-unit-toast' => 'p5',
      _ => 'p1',
    };
    return _capture(
      tester,
      name: 'checklist__$state',
      width: width,
      id: id,
      act: (repo) async {
        // Ca rỗng không có banner: mở thẳng route.
        if (state == 'empty') {
          final context = tester.element(find.byKey(const Key('wgt_e01_u02_fr01_01')));
          unawaited(
            context.push(
              '/products/items/$id/checklist',
              extra: ProductReadinessChecklistRouteArgs(
                readinessView: await repo.getReadiness(id),
                product: ProductListItemModel(
                  id: id,
                  name: _pcc[id]!.profile.name,
                  businessStatus: ProductBusinessStatus.active,
                  readinessStatus: ProductReadinessStatus.ready,
                ),
              ),
            ),
          );
        } else {
          await _tapVisible(tester, find.byKey(const Key('btn_readiness_checklist_banner')));
        }
        if (state == 'no-unit-toast') {
          await _pump(tester);
          await tester.tap(find.text('Thiết lập giá cơ sở'));
        }
      },
    );
  }

  Future<void> history(WidgetTester tester, String state, int width) => _capture(
    tester,
    name: 'history__$state',
    width: width,
    repo: _PccRepo()..historyKind = state,
    act: (_) async {
      await _tapVisible(tester, find.byKey(const Key('pcc_row_history')));
      if (state == 'more') {
        final list = tester.widget<ListView>(find.byType(ListView).last);
        list.controller!.jumpTo(list.controller!.position.maxScrollExtent);
        await _pump(tester);
        list.controller!.jumpTo(list.controller!.position.maxScrollExtent);
      }
    },
  );

  for (final width in [390, 1280]) {
    group('$width', () {
      for (final state in [
        'ready', 'ready-no-image', 'incomplete', 'no-unit', 'inactive', 'loading',
        'loading-deeplink', 'error', 'danger-open', 'danger-open-inactive', 'toast-status',
        'toast-created',
      ]) {
        testWidgets('pcc__$state', (t) => pcc(t, state, width));
      }
      for (final state in [
        'deactivate', 'deactivate-warning', 'reactivate', 'delete-checking', 'delete',
        'delete-warning', 'delete-blocked', 'deleting', 'toast-deleted',
      ]) {
        testWidgets('pcc-sheet__$state', (t) => sheet(t, state, width));
      }
      for (final state in ['blockers', 'no-unit-toast', 'empty']) {
        testWidgets('checklist__$state', (t) => checklist(t, state, width));
      }
      for (final state in ['loaded', 'more', 'loading', 'empty', 'error']) {
        testWidgets('history__$state', (t) => history(t, state, width));
      }
    });
  }

  testWidgets('840 history__loaded', (t) => history(t, 'loaded', 840));
  testWidgets('840 pcc__ready', (t) => pcc(t, 'ready', 840));
  testWidgets('900 pcc__ready', (t) => pcc(t, 'ready', 900));
  testWidgets('900 pcc-sheet__deactivate', (t) => sheet(t, 'deactivate', 900));
  testWidgets('900 checklist__blockers', (t) => checklist(t, 'blockers', 900));
  testWidgets('900 history__loaded', (t) => history(t, 'loaded', 900));
}
