// T4-F4 Task 6 — ảnh PR-05…07 để đối chiếu với prototype (apps/erp/test/goldens/T4/T4-F4).
// Cập nhật: cd apps/erp && flutter test test/features/pricing/presentation/t4f4_pick_golden_test.dart --update-goldens
import 'dart:async';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/session/models/session_principal.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/core/session/session_state.dart';
import 'package:erp/core/session/session_store.dart';
import 'package:erp/features/dashboard/data/default_pair_repository.dart';
import 'package:erp/features/dashboard/presentation/store_shell.dart';
import 'package:erp/features/partner/data/models/partner_enums.dart';
import 'package:erp/features/partner/data/models/partner_list_item.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/pricing/data/customer_price_rule_repository.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_customer_pick_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_form_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_form_view.dart';
import 'package:erp/features/pricing/logic/price_rule_list_filters.dart';
import 'package:erp/features/pricing/logic/price_rule_product_pick_cubit.dart';
import 'package:erp/features/pricing/presentation/pages/pricing_form_page.dart';
import 'package:erp/features/pricing/presentation/pages/pricing_list_page.dart';
import 'package:erp/features/pricing/presentation/routing/pricing_leave_guard.dart';
import 'package:erp/features/pricing/presentation/routing/pricing_subroute_page.dart';
import 'package:erp/features/pricing/presentation/widgets/pick/price_rule_pick_prompts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/session/fake_session_repository.dart';
import '../../dashboard/presentation/fake_default_pair_repository.dart';
import '../../partner/support/scripted_partner_repository.dart';
import '../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont, repoRoot;
import '../support/fake_customer_price_rule_repository.dart';
import '../support/t4f1_sample_rules.dart';

const _customers = [
  PartnerListItemDto(
    partnerId: 'c1',
    displayName: 'Công ty TNHH Thú y An Phát',
    partnerType: PartnerType.organization,
    status: PartnerStatus.active,
    roles: [PartnerRoleType.customer, PartnerRoleType.supplier],
    email: 'muahang@anphatvet.vn',
  ),
  PartnerListItemDto(
    partnerId: 'c2',
    displayName: 'Nguyễn Văn Hùng',
    partnerType: PartnerType.person,
    status: PartnerStatus.active,
    roles: [PartnerRoleType.customer],
    phone: '0912 345 678',
  ),
  PartnerListItemDto(
    partnerId: 'c3',
    displayName: 'Đại lý Thuốc thú y Minh Tâm',
    partnerType: PartnerType.organization,
    status: PartnerStatus.active,
    roles: [PartnerRoleType.customer],
    phone: '0292 373 1188',
  ),
  PartnerListItemDto(
    partnerId: 'c4',
    displayName: 'Trần Thị Mai',
    partnerType: PartnerType.person,
    status: PartnerStatus.active,
    roles: [PartnerRoleType.customer],
    phone: '0987 654 321',
  ),
  PartnerListItemDto(
    partnerId: 'c5',
    displayName: 'Lê Hoàng Phúc',
    partnerType: PartnerType.person,
    status: PartnerStatus.active,
    roles: [PartnerRoleType.customer],
    phone: '0903 112 233',
  ),
];

const _unitsSp1 = [
  PriceRuleUnitOption(
    productUnitId: 'u1',
    unitName: 'Hộp',
    isBase: true,
    listPriceMinor: 115741,
    floorPriceMinor: 90741,
  ),
  PriceRuleUnitOption(
    productUnitId: 'u2',
    unitName: 'Vỉ',
    isBase: false,
    listPriceMinor: 12500,
  ),
  PriceRuleUnitOption(
    productUnitId: 'u3',
    unitName: 'Viên',
    isBase: false,
    floorPriceMinor: 4000,
  ),
  PriceRuleUnitOption(
    productUnitId: 'u5',
    unitName: 'Gói dùng thử',
    isBase: false,
  ),
  PriceRuleUnitOption(
    productUnitId: 'u4',
    unitName: 'Thùng (20 hộp)',
    isBase: false,
    listPriceMinor: 2200000,
    floorPriceHidden: true,
  ),
];

const _products = [
  PriceRuleProductOption(
    productId: 'sp1',
    productName: 'Amoxicillin 500mg',
    currencyCode: 'VND',
    units: _unitsSp1,
  ),
  PriceRuleProductOption(
    productId: 'sp2',
    productName: 'Thức ăn hạt cho chó con 1,5kg',
    currencyCode: 'VND',
    units: [
      PriceRuleUnitOption(
        productUnitId: 'sp2-base',
        unitName: 'Túi',
        isBase: true,
        listPriceMinor: 267593,
      ),
    ],
  ),
  PriceRuleProductOption(
    productId: 'sp3',
    productName: 'Vắc-xin 5 bệnh cho chó',
    currencyCode: 'VND',
    units: [
      PriceRuleUnitOption(
        productUnitId: 'sp3-base',
        unitName: 'Lọ',
        isBase: true,
      ),
    ],
  ),
  PriceRuleProductOption(
    productId: 'sp4',
    productName: 'Dầu tắm trị ve rận cho chó mèo 250ml',
    currencyCode: 'VND',
    units: [
      PriceRuleUnitOption(
        productUnitId: 'sp4-base',
        unitName: 'Chai',
        isBase: true,
        listPriceMinor: 87963,
      ),
    ],
  ),
  PriceRuleProductOption(
    productId: 'sp5',
    productName: 'Men tiêu hoá Bio-Pet',
    currencyCode: 'VND',
    units: [],
  ),
  PriceRuleProductOption(
    productId: 'sp8',
    productName: 'Pate cho mèo vị cá ngừ 85g',
    currencyCode: 'VND',
    units: [
      PriceRuleUnitOption(
        productUnitId: 'sp8-base',
        unitName: 'Lon',
        isBase: true,
        listPriceMinor: 16667,
      ),
    ],
  ),
];

class _GoldenRepo extends FakeCustomerPriceRuleRepository {
  _GoldenRepo() : super(productOptions: _products);

  @override
  Future<CustomerPriceRuleSearchResultDto> search({
    required DateTime businessDate,
    String? q,
    CustomerPriceRuleQuickFilter quickFilter = CustomerPriceRuleQuickFilter.all,
    List<CustomerPriceRuleDerivedStatus> statuses = const [],
    List<CustomerPriceRuleSourceType> sources = const [],
    String? customerId,
    String? productId,
    String? cursor,
    int limit = 20,
    PriceRuleSortOption sort = PriceRuleSortOption.updatedAtDesc,
    PriceRuleUpdatedWithin? updatedWithin,
  }) async {
    return CustomerPriceRuleSearchResultDto(
      page: CursorPageDto(items: t4f1SampleRules(), hasMore: false),
      availableActions: const [PricingAvailableActions.createManual],
      totalCount: 24,
      quickCounts: t4f1SampleQuickCounts,
      overallCount: 24,
    );
  }
}

Future<void> _pump(WidgetTester tester, [int n = 4]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 80));
  }
}

Future<void> _capture(
  WidgetTester tester, {
  required String fileName,
  required double width,
  required Future<void> Function(
    BuildContext context,
    PriceRuleFormCubit cubit,
  )
  act,
  PartnerRepository? partnerRepo,
  _GoldenRepo? pricingRepo,
  String? prefillCustomerName,
  bool prefillProduct = false,
  Future<void> Function(WidgetTester)? afterOpen,
}) async {
  final height = width < 840 ? 844.0 : 800.0;
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  if (width < 840) {
    tester.view.padding = const FakeViewPadding(top: 30, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 30, bottom: 34);
  }
  addTearDown(tester.view.reset);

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
  final fakePricing = pricingRepo ?? _GoldenRepo();
  final fakePartner =
      partnerRepo ??
      ScriptedPartnerRepository(
        onCall: (_, _) => const PartnerSearchResultDto(
          items: _customers,
          page: 1,
          limit: 30,
          total: 5,
        ),
      );

  GetIt.instance
    ..registerSingleton<SessionController>(
      SessionController(repository: FakeSessionRepository(), store: store),
    )
    ..registerSingleton<DefaultPairRepository>(FakeDefaultPairRepository())
    ..registerSingleton<CustomerPriceRuleRepository>(fakePricing)
    ..registerSingleton<PartnerRepository>(fakePartner);

  final rootNavKey = GlobalKey<NavigatorState>();
  final captureKey = GlobalKey();
  final router = GoRouter(
    navigatorKey: rootNavKey,
    initialLocation: '/pricing',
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
          GoRoute(
            path: '/pricing',
            builder: (context, state) => const PricingListPage(),
            routes: [
              GoRoute(
                path: 'new',
                parentNavigatorKey: rootNavKey,
                onExit: PricingLeaveGuard.onExit,
                pageBuilder: (context, state) => PricingSubroutePage<void>(
                  key: state.pageKey,
                  maxWidth: 640,
                  maxHeightFactor: 0.92,
                  hideWhenCovered: true,
                  child: const PricingFormPage(),
                ),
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
      builder: (context, child) =>
          RepaintBoundary(key: captureKey, child: child),
      routerConfig: router,
    ),
  );
  await _pump(tester);

  router.push('/pricing/new');
  await _pump(tester, 4);

  final formFinder = find.byType(PricingFormPage);
  final innerFinder = find.descendant(
    of: formFinder,
    matching: find.byWidgetPredicate(
      (w) => w.key == const Key('wgt_e02_u04_fr01_01'),
    ),
  );
  final targetCtx = tester.element(innerFinder);
  final cubit = targetCtx.read<PriceRuleFormCubit>();

  if (prefillCustomerName != null) {
    cubit.selectCustomer(
      customerId: 'c1',
      customerName: prefillCustomerName,
      customerRoleLabel: 'KH & NCC',
    );
  }
  if (prefillProduct) {
    cubit.selectProduct(_products.first);
  }
  await _pump(tester, 2);

  unawaited(act(targetCtx, cubit));
  await _pump(tester, 6);
  if (afterOpen != null) {
    await afterOpen(tester);
    await _pump(tester, 4);
  }

  if (autoUpdateGoldenFiles) {
    final out = File('${repoRoot()}/apps/erp/test/goldens/T4/T4-F4/$fileName')
      ..parent.createSync(recursive: true);
    await expectLater(find.byKey(captureKey), matchesGoldenFile(out.path));
  }
}

void main() {
  late DateTime Function() origToday;

  setUpAll(loadInterFont);

  setUp(() {
    origToday = priceRuleToday;
    priceRuleToday = () => DateTime.utc(2026, 11, 22);
  });

  tearDown(() async {
    priceRuleToday = origToday;
    await GetIt.instance.reset();
  });

  for (final width in [390.0, 1280.0]) {
    final w = width.toInt();

    testWidgets('$w pick-customer__loaded', (tester) async {
      await _capture(
        tester,
        fileName: 'flutter-pick-customer__loaded-$w.png',
        width: width,
        act: (ctx, _) => pickPriceRuleCustomer(
          ctx,
          createCubit: () => PriceRuleCustomerPickCubit(
            repository: GetIt.instance<PartnerRepository>(),
            debounce: Duration.zero,
          )..load(),
        ),
      );
    });

    testWidgets('$w pick-customer__selected', (tester) async {
      await _capture(
        tester,
        fileName: 'flutter-pick-customer__selected-$w.png',
        width: width,
        prefillCustomerName: 'Công ty TNHH Thú y An Phát',
        act: (ctx, _) => pickPriceRuleCustomer(
          ctx,
          selectedId: 'c1',
          createCubit: () => PriceRuleCustomerPickCubit(
            repository: GetIt.instance<PartnerRepository>(),
            debounce: Duration.zero,
          )..load(),
        ),
      );
    });

    testWidgets('$w pick-customer__loading', (tester) async {
      final completer = Completer<PartnerSearchResultDto>();
      await _capture(
        tester,
        fileName: 'flutter-pick-customer__loading-$w.png',
        width: width,
        partnerRepo: ScriptedPartnerRepository(onCall: (_, _) => completer.future),
        act: (ctx, _) => pickPriceRuleCustomer(
          ctx,
          createCubit: () => PriceRuleCustomerPickCubit(
            repository: GetIt.instance<PartnerRepository>(),
            debounce: Duration.zero,
          )..load(),
        ),
      );
    });

    testWidgets('$w pick-customer__empty', (tester) async {
      await _capture(
        tester,
        fileName: 'flutter-pick-customer__empty-$w.png',
        width: width,
        partnerRepo: ScriptedPartnerRepository(
          onCall: (_, _) => const PartnerSearchResultDto(
            items: [],
            page: 1,
            limit: 30,
            total: 0,
          ),
        ),
        act: (ctx, _) => pickPriceRuleCustomer(
          ctx,
          createCubit: () => PriceRuleCustomerPickCubit(
            repository: GetIt.instance<PartnerRepository>(),
            debounce: Duration.zero,
          )..load(),
        ),
        afterOpen: (tester) => tester.enterText(
          find.byKey(const Key('input_price_rule_pick_search')),
          'hoàng long',
        ),
      );
    });

    testWidgets('$w pick-customer__error', (tester) async {
      await _capture(
        tester,
        fileName: 'flutter-pick-customer__error-$w.png',
        width: width,
        partnerRepo: ScriptedPartnerRepository(
          onCall: (_, _) => throw const AppException('SYSTEM_ERROR'),
        ),
        act: (ctx, _) => pickPriceRuleCustomer(
          ctx,
          createCubit: () => PriceRuleCustomerPickCubit(
            repository: GetIt.instance<PartnerRepository>(),
            debounce: Duration.zero,
          )..load(),
        ),
      );
    });
  }

  // 840 extra: pick-customer__loaded
  testWidgets('840 pick-customer__loaded', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-pick-customer__loaded-840.png',
      width: 840,
      act: (ctx, _) => pickPriceRuleCustomer(
        ctx,
        createCubit: () => PriceRuleCustomerPickCubit(
          repository: GetIt.instance<PartnerRepository>(),
          debounce: Duration.zero,
        )..load(),
      ),
    );
  });

  // 390 product-unit sheet
  testWidgets('390 pick-product__loaded', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-pick-product__loaded-390.png',
      width: 390,
      prefillCustomerName: 'Công ty TNHH Thú y An Phát',
      act: (ctx, _) => pickPriceRuleProductUnit(
        ctx,
        createCubit: () => PriceRuleProductPickCubit(
          repository: GetIt.instance<CustomerPriceRuleRepository>(),
          debounce: Duration.zero,
        )..load(),
      ),
    );
  });

  testWidgets('390 pick-product__selected', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-pick-product__selected-390.png',
      width: 390,
      prefillCustomerName: 'Công ty TNHH Thú y An Phát',
      act: (ctx, _) => pickPriceRuleProductUnit(
        ctx,
        selectedUnitId: 'u1',
        createCubit: () => PriceRuleProductPickCubit(
          repository: GetIt.instance<CustomerPriceRuleRepository>(),
          debounce: Duration.zero,
        )..load(),
      ),
    );
  });

  testWidgets('390 pick-product__loading', (tester) async {
    final completer = Completer<List<PriceRuleProductOption>>();
    final repo = _GoldenRepo()
      ..productOptionsResolver = ({keyword, productId, limit = 30}) =>
          completer.future;
    await _capture(
      tester,
      fileName: 'flutter-pick-product__loading-390.png',
      width: 390,
      pricingRepo: repo,
      act: (ctx, _) => pickPriceRuleProductUnit(
        ctx,
        createCubit: () => PriceRuleProductPickCubit(
          repository: GetIt.instance<CustomerPriceRuleRepository>(),
          debounce: Duration.zero,
        )..load(),
      ),
    );
  });

  testWidgets('390 pick-product__empty', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-pick-product__empty-390.png',
      width: 390,
      act: (ctx, _) => pickPriceRuleProductUnit(
        ctx,
        createCubit: () => PriceRuleProductPickCubit(
          repository: GetIt.instance<CustomerPriceRuleRepository>(),
          debounce: Duration.zero,
        )..load(),
      ),
      afterOpen: (tester) => tester.enterText(
        find.byKey(const Key('input_price_rule_pick_search')),
        'xyz',
      ),
    );
  });

  testWidgets('390 pick-product__error', (tester) async {
    final repo = _GoldenRepo()
      ..productOptionsError = const AppException('SYSTEM_ERROR');
    await _capture(
      tester,
      fileName: 'flutter-pick-product__error-390.png',
      width: 390,
      pricingRepo: repo,
      act: (ctx, _) => pickPriceRuleProductUnit(
        ctx,
        createCubit: () => PriceRuleProductPickCubit(
          repository: GetIt.instance<CustomerPriceRuleRepository>(),
          debounce: Duration.zero,
        )..load(),
      ),
    );
  });

  // 1280 product dialog
  testWidgets('1280 pick-product__loaded', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-pick-product__loaded-1280.png',
      width: 1280,
      prefillCustomerName: 'Công ty TNHH Thú y An Phát',
      act: (ctx, _) => pickPriceRuleProduct(
        ctx,
        createCubit: () => PriceRuleProductPickCubit(
          repository: GetIt.instance<CustomerPriceRuleRepository>(),
          debounce: Duration.zero,
        )..load(),
      ),
    );
  });

  testWidgets('1280 pick-product__selected', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-pick-product__selected-1280.png',
      width: 1280,
      prefillCustomerName: 'Công ty TNHH Thú y An Phát',
      act: (ctx, _) => pickPriceRuleProduct(
        ctx,
        selectedId: 'sp1',
        createCubit: () => PriceRuleProductPickCubit(
          repository: GetIt.instance<CustomerPriceRuleRepository>(),
          debounce: Duration.zero,
        )..load(),
      ),
    );
  });

  testWidgets('1280 pick-product__loading', (tester) async {
    final completer = Completer<List<PriceRuleProductOption>>();
    final repo = _GoldenRepo()
      ..productOptionsResolver = ({keyword, productId, limit = 30}) =>
          completer.future;
    await _capture(
      tester,
      fileName: 'flutter-pick-product__loading-1280.png',
      width: 1280,
      pricingRepo: repo,
      prefillCustomerName: 'Công ty TNHH Thú y An Phát',
      act: (ctx, _) => pickPriceRuleProduct(
        ctx,
        createCubit: () => PriceRuleProductPickCubit(
          repository: GetIt.instance<CustomerPriceRuleRepository>(),
          debounce: Duration.zero,
        )..load(),
      ),
    );
  });

  testWidgets('1280 pick-product__empty', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-pick-product__empty-1280.png',
      width: 1280,
      prefillCustomerName: 'Công ty TNHH Thú y An Phát',
      act: (ctx, _) => pickPriceRuleProduct(
        ctx,
        createCubit: () => PriceRuleProductPickCubit(
          repository: GetIt.instance<CustomerPriceRuleRepository>(),
          debounce: Duration.zero,
        )..load(),
      ),
      afterOpen: (tester) => tester.enterText(
        find.byKey(const Key('input_price_rule_pick_search')),
        'xyz',
      ),
    );
  });

  testWidgets('1280 pick-product__error', (tester) async {
    final repo = _GoldenRepo()
      ..productOptionsError = const AppException('SYSTEM_ERROR');
    await _capture(
      tester,
      fileName: 'flutter-pick-product__error-1280.png',
      width: 1280,
      pricingRepo: repo,
      prefillCustomerName: 'Công ty TNHH Thú y An Phát',
      act: (ctx, _) => pickPriceRuleProduct(
        ctx,
        createCubit: () => PriceRuleProductPickCubit(
          repository: GetIt.instance<CustomerPriceRuleRepository>(),
          debounce: Duration.zero,
        )..load(),
      ),
    );
  });

  // 1280 unit dialog
  testWidgets('1280 pick-unit__loaded', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-pick-unit__loaded-1280.png',
      width: 1280,
      prefillCustomerName: 'Công ty TNHH Thú y An Phát',
      prefillProduct: true,
      act: (ctx, _) => pickPriceRuleUnit(
        ctx,
        productName: 'Amoxicillin 500mg',
        createCubit: () => PriceRuleProductPickCubit(
          repository: GetIt.instance<CustomerPriceRuleRepository>(),
          productId: 'sp1',
          debounce: Duration.zero,
        )..load(),
      ),
    );
  });

  testWidgets('1280 pick-unit__selected', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-pick-unit__selected-1280.png',
      width: 1280,
      prefillCustomerName: 'Công ty TNHH Thú y An Phát',
      prefillProduct: true,
      act: (ctx, _) => pickPriceRuleUnit(
        ctx,
        productName: 'Amoxicillin 500mg',
        selectedId: 'u1',
        createCubit: () => PriceRuleProductPickCubit(
          repository: GetIt.instance<CustomerPriceRuleRepository>(),
          productId: 'sp1',
          debounce: Duration.zero,
        )..load(),
      ),
    );
  });

  testWidgets('1280 pick-unit__loading', (tester) async {
    final completer = Completer<List<PriceRuleProductOption>>();
    final repo = _GoldenRepo()
      ..productOptionsResolver = ({keyword, productId, limit = 30}) =>
          completer.future;
    await _capture(
      tester,
      fileName: 'flutter-pick-unit__loading-1280.png',
      width: 1280,
      pricingRepo: repo,
      prefillCustomerName: 'Công ty TNHH Thú y An Phát',
      prefillProduct: true,
      act: (ctx, _) => pickPriceRuleUnit(
        ctx,
        productName: 'Amoxicillin 500mg',
        createCubit: () => PriceRuleProductPickCubit(
          repository: GetIt.instance<CustomerPriceRuleRepository>(),
          productId: 'sp1',
          debounce: Duration.zero,
        )..load(),
      ),
    );
  });

  testWidgets('1280 pick-unit__empty', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-pick-unit__empty-1280.png',
      width: 1280,
      prefillCustomerName: 'Công ty TNHH Thú y An Phát',
      prefillProduct: true,
      act: (ctx, _) => pickPriceRuleUnit(
        ctx,
        productName: 'Men tiêu hoá Bio-Pet',
        createCubit: () => PriceRuleProductPickCubit(
          repository: GetIt.instance<CustomerPriceRuleRepository>(),
          productId: 'sp5',
          debounce: Duration.zero,
        )..load(),
      ),
    );
  });

  testWidgets('1280 pick-unit__error', (tester) async {
    final repo = _GoldenRepo()
      ..productOptionsError = const AppException('SYSTEM_ERROR');
    await _capture(
      tester,
      fileName: 'flutter-pick-unit__error-1280.png',
      width: 1280,
      pricingRepo: repo,
      prefillCustomerName: 'Công ty TNHH Thú y An Phát',
      prefillProduct: true,
      act: (ctx, _) => pickPriceRuleUnit(
        ctx,
        productName: 'Amoxicillin 500mg',
        createCubit: () => PriceRuleProductPickCubit(
          repository: GetIt.instance<CustomerPriceRuleRepository>(),
          productId: 'sp1',
          debounce: Duration.zero,
        )..load(),
      ),
    );
  });
}
