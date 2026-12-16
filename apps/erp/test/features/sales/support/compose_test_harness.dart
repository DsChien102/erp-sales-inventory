import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/data/product_repository.dart';
import 'package:erp/features/iam/data/account_repository.dart';
import 'package:erp/features/iam/data/models/my_account.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/pricing/data/models.dart' as pricing;
import 'package:erp/features/pricing/data/sales_pricing_repository.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/data/sales_checkout_repository.dart';
import 'package:erp/features/sales/data/sales_draft_repository.dart';
import 'package:erp/features/sales/presentation/orchestration/sales_draft_list_scope.dart';
import 'package:erp/features/sales/presentation/pages/sales_order_compose_page.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../iam/support/iam_test_session.dart';
import '../../partner/support/scripted_partner_repository.dart';
import 'fake_sales_checkout_repository.dart';
import 'fake_sales_draft_repository.dart';
import 'recording_sales_pricing_repository.dart';

const composeTestUnitBox = SellableProductUnitDto(
  productUnitId: 'unit-box',
  unitCode: 'HOP',
  unitName: 'Hộp',
  barcode: '8930001',
  isDefault: true,
  isActive: true,
  isSellable: true,
  blockReason: null,
  listPriceMinor: 125000,
  floorPriceMinor: 98000,
  availableStockMicros: 42000000,
);

const composeTestUnitBlister = SellableProductUnitDto(
  productUnitId: 'unit-blister',
  unitCode: 'VI',
  unitName: 'Vỉ',
  barcode: '8930002',
  isDefault: false,
  isActive: true,
  isSellable: true,
  blockReason: null,
  listPriceMinor: 13000,
  floorPriceMinor: 10000,
  availableStockMicros: 420000000,
);

const composeTestProductMultiUnit = SellableProductDto(
  productId: 'product-amox',
  sku: 'AMOX-500',
  displayName: 'Amoxicillin 500mg',
  isSellable: true,
  blockReason: null,
  currencyCode: 'VND',
  listPriceMinor: 125000,
  floorPriceMinor: 98000,
  availableStockMicros: 42000000,
  units: [composeTestUnitBox, composeTestUnitBlister],
);

const composeTestUnitBottleLowStock = SellableProductUnitDto(
  productUnitId: 'unit-bottle',
  unitCode: 'CHAI',
  unitName: 'Chai',
  barcode: '8930003',
  isDefault: true,
  isActive: true,
  isSellable: true,
  blockReason: null,
  listPriceMinor: 95000,
  floorPriceMinor: 82000,
  availableStockMicros: 2000000,
);

const composeTestProductLowStock = SellableProductDto(
  productId: 'product-shampoo',
  sku: 'SHAMP-250',
  displayName: 'Dầu tắm trị ve rận cho chó mèo 250ml',
  isSellable: true,
  blockReason: null,
  currencyCode: 'VND',
  listPriceMinor: 95000,
  floorPriceMinor: 82000,
  availableStockMicros: 2000000,
  units: [composeTestUnitBottleLowStock],
);

final class ComposeTestProductRepository implements ProductRepository {
  ComposeTestProductRepository({
    List<SellableProductDto>? products,
    Map<String, List<SellableProductUnitDto>>? unitsByProductId,
  }) : products = products ??
            const [composeTestProductMultiUnit, composeTestProductLowStock],
       unitsByProductId = unitsByProductId ??
           const {
             'product-amox': [composeTestUnitBox, composeTestUnitBlister],
             'product-shampoo': [composeTestUnitBottleLowStock],
           };

  List<SellableProductDto> products;
  Map<String, List<SellableProductUnitDto>> unitsByProductId;
  Object? searchError;
  bool hangSearch = false;

  @override
  Future<List<SellableProductDto>> searchSellable({
    required String storeId,
    String? keyword,
    int? limit,
    int? offset,
  }) async {
    if (hangSearch) {
      await Future<void>.delayed(const Duration(days: 1));
    }
    if (searchError != null) throw searchError!;
    final q = (keyword ?? '').trim().toLowerCase();
    if (q.isEmpty) return products;
    return products
        .where(
          (p) =>
              p.displayName.toLowerCase().contains(q) ||
              (p.sku ?? '').toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Future<List<SellableProductDto>> resolveSellableBarcode({
    required String storeId,
    required String barcode,
  }) async {
    return const <SellableProductDto>[];
  }

  @override
  Future<List<SellableProductUnitDto>> listSellableUnits({
    required String storeId,
    required String productId,
  }) async {
    return unitsByProductId[productId] ?? const [];
  }

  @override
  Future<List<SellableProductResolutionDto>> resolveSellable({
    required String storeId,
    required List<String> productIds,
  }) async {
    return [
      for (final productId in productIds)
        if (products.any((p) => p.productId == productId))
          SellableProductResolutionDto(
            productId: productId,
            resolution: SellableProductResolution.sellable,
            product: products.firstWhere((p) => p.productId == productId),
          )
        else
          SellableProductResolutionDto(
            productId: productId,
            resolution: SellableProductResolution.notFound,
          ),
    ];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class ComposeTestAccountRepository implements AccountRepository {
  @override
  Future<MyAccount> getMyAccount() async {
    return const MyAccount(
      userId: 'user-demo',
      givenName: 'An',
      familyName: 'Nguyễn',
      email: 'an@example.com',
      phone: '0900000000',
      emailVerified: true,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class ComposeTestHarness {
  ComposeTestHarness._({
    required this.catalog,
    required this.drafts,
    required this.pricing,
    required this.checkout,
  });

  final ComposeTestProductRepository catalog;
  final FakeSalesDraftRepository drafts;
  final RecordingSalesPricingRepository pricing;
  final FakeSalesCheckoutRepository checkout;

  static Future<ComposeTestHarness> register({
    List<SellableProductDto>? products,
    Map<String, List<SellableProductUnitDto>>? unitsByProductId,
    CheckoutPrecheckDto? precheckResult,
  }) async {
    await GetIt.instance.reset();
    final catalog = ComposeTestProductRepository(
      products: products,
      unitsByProductId: unitsByProductId,
    );
    final drafts = FakeSalesDraftRepository();
    final pricingRepo = RecordingSalesPricingRepository();
    final checkoutRepo = FakeSalesCheckoutRepository(
      precheckResult: precheckResult ??
          CheckoutPrecheckDto(
            canFinalize: true,
            blockers: const [],
            monetarySummary: const CheckoutMonetarySummaryDto(
              subtotal: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
              discountTotal: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
              grandTotal: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
            ),
            receivableRequirement: const ReceivableRequirementDto(
              isRequired: false,
              amount: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
            ),
          ),
    );
    GetIt.instance.registerSingleton<ProductRepository>(catalog);
    GetIt.instance.registerSingleton<SalesDraftRepository>(drafts);
    GetIt.instance.registerSingleton<SalesPricingRepository>(pricingRepo);
    GetIt.instance.registerSingleton<SalesCheckoutRepository>(checkoutRepo);
    GetIt.instance.registerSingleton<AccountRepository>(
      ComposeTestAccountRepository(),
    );
    GetIt.instance.registerSingleton<PartnerRepository>(
      ScriptedPartnerRepository(onCall: composeTestPartnerScript),
    );
    GetIt.instance.registerSingleton<SessionController>(
      testSessionController(
        tenantId: 'tenant-demo',
        userId: 'user-demo',
        activeStoreId: 'store-demo',
        activeStoreCode: 'STORE-01',
        activeStoreDisplayName: 'Cửa hàng Demo',
      ),
    );
    return ComposeTestHarness._(
      catalog: catalog,
      drafts: drafts,
      pricing: pricingRepo,
      checkout: checkoutRepo,
    );
  }
}

Object? composeTestPartnerScript(String method, Map<String, Object?> args) {
  if (method == 'create') {
    return const CreatePartnerResult(partnerId: 'partner-created');
  }
  if (method == 'search') {
    return const PartnerSearchResultDto(
      items: [
        PartnerListItemDto(
          partnerId: 'partner-hung',
          displayName: 'Nguyễn Văn Hùng',
          partnerType: PartnerType.person,
          status: PartnerStatus.active,
          roles: [PartnerRoleType.customer],
          phone: '0912345678',
        ),
      ],
      page: 1,
      limit: 40,
      total: 1,
    );
  }
  if (method == 'checkDuplicates') {
    return const <PartnerDuplicateMatchDto>[];
  }
  if (method == 'getDetail') {
    final partnerId = args['partnerId'] as String;
    return PartnerDetailDto(
      partnerId: partnerId,
      partnerType: PartnerType.person,
      status: PartnerStatus.active,
      displayName: 'Nguyễn Văn Hùng',
      roles: const [PartnerRoleType.customer],
      availableActions: const [],
      expectedVersion: 1,
      personProfile: const PersonProfileDto(
        fullName: 'Nguyễn Văn Hùng',
        phone: '0912345678',
      ),
    );
  }
  throw StateError('Unexpected partner call $method');
}

Widget buildComposeRouterApp({String? draftId, bool startOnHome = false}) {
  final router = GoRouter(
    initialLocation: startOnHome ? '/home' : '/sales/compose',
    routes: [
      GoRoute(
        path: '/home',
        builder: (context, state) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => context.push('/sales/compose'),
              child: const Text('OPEN_COMPOSE'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/sales/orders',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('HOME_ORDERS_LIST')),
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => SalesDraftListScope(child: child),
        routes: [
          GoRoute(
            path: '/sales/compose',
            builder: (context, state) => SalesOrderComposePage(draftId: draftId),
          ),
        ],
      ),
    ],
  );
  return MaterialApp.router(
    theme: VTheme.lightTheme,
    routerConfig: router,
  );
}

pricing.SalesWorkingStatePricingPreviewDto composeTestPricingPreview({
  required String storeId,
  String? customerId,
  required String currencyCode,
  required int contextVersion,
  required DateTime effectiveAt,
  required List<pricing.SalesPricingLineInput> lines,
}) {
  return pricing.SalesWorkingStatePricingPreviewDto(
    contextVersion: contextVersion,
    previewToken: 'tok-preview',
    currencyCode: currencyCode,
    lines: [
      for (final line in lines)
        () {
          final isBlister = line.productUnitId == 'unit-blister';
          final isBottle = line.productUnitId == 'unit-bottle';
          final unitPrice = isBlister ? 13000 : (isBottle ? 95000 : 125000);
          final floor = isBlister ? 10000 : (isBottle ? 82000 : 98000);
          final qty = (line.quantityMicros ~/ 1000000).clamp(1, 999);
          return pricing.SalesPricingLinePreviewDto(
            localLineId: line.localLineId,
            appliedUnitPriceMinor: unitPrice,
            discountMinor: 0,
            lineTotalMinor: unitPrice * qty,
            sourceCode: 'LIST',
            listPriceMinor: unitPrice,
            floorPriceMinor: floor,
            warningCodes: const [],
            blockingCodes: const [],
          );
        }(),
    ],
  );
}
