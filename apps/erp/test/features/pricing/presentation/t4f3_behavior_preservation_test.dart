import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_enums.dart';
import 'package:erp/features/partner/data/models/partner_list_item.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/presentation/pages/pricing_detail_page.dart';
import 'package:erp/features/pricing/presentation/pages/pricing_form_page.dart';
import 'package:erp/features/pricing/presentation/widgets/price_rule_save_confirm_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../partner/support/scripted_partner_repository.dart';
import '../pricing_e2e_harness.dart';

// T4-F4 Q12: dữ liệu chọn khớp tham số create cũ của T4-F3.
void _registerT4F4PickFixtures(FakeCustomerPriceRuleRepository repo) {
  final getIt = GetIt.instance;
  if (getIt.isRegistered<PartnerRepository>()) {
    getIt.unregister<PartnerRepository>();
  }
  getIt.registerSingleton<PartnerRepository>(
    ScriptedPartnerRepository(
      onCall: (_, _) => const PartnerSearchResultDto(
        items: [
          PartnerListItemDto(
            partnerId: 'cust-1',
            displayName: 'Công ty TNHH Thú y An Phát',
            partnerType: PartnerType.organization,
            status: PartnerStatus.active,
            roles: [PartnerRoleType.customer],
          ),
        ],
        page: 1,
        limit: 30,
        total: 1,
      ),
    ),
  );
  repo.productOptions = const [
    PriceRuleProductOption(
      productId: 'prod-1',
      productName: 'Amoxicillin 500mg',
      currencyCode: 'VND',
      units: [
        PriceRuleUnitOption(
          productUnitId: 'unit-1',
          unitName: 'Hộp',
          isBase: true,
          listPriceMinor: 115741,
          floorPriceMinor: 90741,
        ),
      ],
    ),
  ];
}

Widget _buildRouterApp({required GoRouter router}) {
  return MaterialApp.router(
    theme: VTheme.lightTheme,
    routerConfig: router,
  );
}

GoRouter _createRouter() {
  return GoRouter(
    initialLocation: '/origin',
    routes: [
      GoRoute(
        path: '/origin',
        builder: (context, state) => const Scaffold(body: Text('origin')),
      ),
      GoRoute(
        path: '/pricing',
        builder: (context, state) => const Scaffold(body: Text('pricing-list')),
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) => const PricingFormPage(),
          ),
          GoRoute(
            path: ':ruleId',
            // T4-F5 Review 1: chi tiết nhận `extra` để báo toast thay form.
            builder: (context, state) => PricingDetailPage(
              ruleId: state.pathParameters['ruleId']!,
              arrival: switch (state.extra) {
                final PricingDetailArrival a => a,
                _ => null,
              },
            ),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (context, state) => PricingFormPage(
                  initialRule: state.extra as CustomerPriceRuleDetailDto?,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

CustomerPriceRuleDetailDto _editDto({DateTime? effectiveTo}) {
  final now = DateTime.now();
  final todayUtc = DateTime.utc(now.year, now.month, now.day);
  return CustomerPriceRuleDetailDto(
    id: 'r1',
    customer: const CustomerRefDto(
      customerId: 'cust-1',
      displayName: 'Công ty TNHH Thú y An Phát',
      status: 'active',
    ),
    productUnit: const ProductUnitRefDto(
      productId: 'prod-1',
      productName: 'Amoxicillin 500mg',
      productUnitId: 'unit-1',
      unitName: 'Hộp',
      sellableStatus: 'active',
    ),
    price: const MoneyDto(amountMinor: 105000, currencyCode: 'VND'),
    effectivePeriod: EffectivePeriodDto(
      effectiveFrom: todayUtc,
      effectiveTo: effectiveTo,
    ),
    ruleType: CustomerPriceRuleType.specialPrice,
    sourceType: CustomerPriceRuleSourceType.manual,
    persistedStatus: CustomerPriceRuleStatus.active,
    derivedStatus: CustomerPriceRuleDerivedStatus.applying,
    validationOutcome: const RuleValidationOutcomeDto(
      outcome: 'valid',
      warningCodes: [],
      blockingCodes: [],
      floorPriceHidden: false,
      floorPrice: MoneyDto(amountMinor: 90741, currencyCode: 'VND'),
      listPrice: MoneyDto(amountMinor: 115741, currencyCode: 'VND'),
    ),
    referenceHealth: const CustomerPriceRuleReferenceHealthDto(
      customerState: CustomerPriceRuleReferenceState.valid,
      productUnitState: CustomerPriceRuleReferenceState.valid,
      priceBandState: CustomerPriceRulePriceBandState.current,
      issueCodes: [],
      usedStoredPriceBandSnapshot: false,
    ),
    sourceTrace: const CustomerPriceRuleSourceTraceDto(hidden: false),
    createdBy: 'u1',
    createdAt: DateTime.utc(2026, 10, 5, 10, 21),
    updatedBy: 'u1',
    updatedAt: DateTime.utc(2026, 10, 5, 10, 21),
    updatedByName: 'Nguyễn Thị Lan',
    version: 3,
    availableActions: const [
      CustomerPriceRuleAvailableActions.edit,
      CustomerPriceRuleAvailableActions.disable,
      CustomerPriceRuleAvailableActions.history,
    ],
  );
}

Future<void> _setPhoneSize(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pickAllCreateFields(
  WidgetTester tester, {
  required String priceText,
}) async {
  // T4-F4 Q12: sheet chọn khách + sheet gộp sản phẩm & đơn vị.
  await tester.tap(find.byKey(const Key('btn_price_rule_pick_customer')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('price_rule_pick_customer_cust-1')));
  await tester.pumpAndSettle();

  await tester.tap(find.byKey(const Key('btn_price_rule_pick_product_unit')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('price_rule_pick_unit_unit-1')));
  await tester.pumpAndSettle();

  // Nhập giá
  final priceField = find.byKey(const Key('input_price_rule_price'));
  await tester.ensureVisible(priceField);
  await tester.enterText(priceField, priceText);
  await tester.pump();

  // Chọn Từ ngày (chọn lại ngày hôm nay trong date picker)
  final fromPicker = find.byKey(const Key('btn_price_rule_effective_from'));
  await tester.ensureVisible(fromPicker);
  await tester.tap(fromPicker);
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

void main() {
  tearDown(() async {
    await tearDownPricingE2E();
  });

  testWidgets('t0_create_sends_payload', (tester) async {
    await _setPhoneSize(tester);
    final repo = await setUpPricingE2E(
      createScenario: FakePricingScenario.createRuleOk,
      detailScenario: FakePricingScenario.ruleDetailActive,
    );
    _registerT4F4PickFixtures(repo);
    final router = _createRouter();
    await tester.pumpWidget(_buildRouterApp(router: router));
    await tester.pumpAndSettle();

    router.push('/pricing/new');
    await tester.pumpAndSettle();

    await _pickAllCreateFields(tester, priceText: '105000');

    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    final createCalls = repo.calls.where((c) => c.method == 'create').toList();
    expect(createCalls, hasLength(1));
    final args = createCalls.first.args;
    expect(args['customerId'], 'cust-1');
    expect(args['productId'], 'prod-1');
    expect(args['productUnitId'], 'unit-1');
    expect(args['rulePriceMinor'], 105000);
    expect(args['acknowledgeOverwrite'], false);
    expect(find.text('Đã tạo giá riêng thành công'), findsOneWidget);
  });

  testWidgets('t0_duplicate_then_overwrite', (tester) async {
    await _setPhoneSize(tester);
    final repo = await setUpPricingE2E(
      createScenario: FakePricingScenario.createRuleDuplicate,
      detailScenario: FakePricingScenario.ruleDetailActive,
    );
    _registerT4F4PickFixtures(repo);
    final router = _createRouter();
    await tester.pumpWidget(_buildRouterApp(router: router));
    await tester.pumpAndSettle();

    router.push('/pricing/new');
    await tester.pumpAndSettle();

    await _pickAllCreateFields(tester, priceText: '105000');

    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.text('Tự động ghi đè giá trùng?'), findsOneWidget);

    repo.createScenario = FakePricingScenario.createRuleOk;
    await tester.tap(find.text('Ghi đè & Lưu'));
    await tester.pumpAndSettle();

    final createCalls = repo.calls.where((c) => c.method == 'create').toList();
    expect(createCalls, hasLength(2));
    expect(createCalls[0].args['acknowledgeOverwrite'], false);
    expect(createCalls[1].args['acknowledgeOverwrite'], true);
    expect(
      createCalls[1].args['idempotencyKey'],
      createCalls[0].args['idempotencyKey'],
    );
  });

  testWidgets('t0_edit_reason_goes_to_update', (tester) async {
    await _setPhoneSize(tester);
    final repo = await setUpPricingE2E(
      updateScenario: FakePricingScenario.updateRuleOk,
    );
    final router = _createRouter();
    await tester.pumpWidget(_buildRouterApp(router: router));
    await tester.pumpAndSettle();

    final dto = _editDto();
    router.push('/pricing/r1/edit', extra: dto);
    await tester.pumpAndSettle();

    final priceField = find.byKey(const Key('input_price_rule_price'));
    await tester.ensureVisible(priceField);
    await tester.enterText(priceField, '99000');
    await tester.pump();

    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.text('Lưu thay đổi?'), findsOneWidget);
    await tester.enterText(
      find.descendant(
        of: find.byType(PriceRuleSaveConfirmSheet),
        matching: find.byType(TextField),
      ),
      'HĐ Q3',
    );
    await tester.pump();

    await tester.tap(find.text('Lưu thay đổi'));
    await tester.pumpAndSettle();

    final updateCalls = repo.calls.where((c) => c.method == 'update').toList();
    expect(updateCalls, hasLength(1));
    expect(updateCalls.first.args['changeReason'], 'HĐ Q3');
    expect(updateCalls.first.args['expectedVersion'], dto.version);
  });

  testWidgets('t0_edit_date_change_acknowledges', (tester) async {
    await _setPhoneSize(tester);
    final repo = await setUpPricingE2E(
      updateScenario: FakePricingScenario.updateRuleOk,
    );
    final router = _createRouter();
    await tester.pumpWidget(_buildRouterApp(router: router));
    await tester.pumpAndSettle();

    final dto = _editDto(effectiveTo: DateTime.utc(2026, 12, 31));
    router.push('/pricing/r1/edit', extra: dto);
    await tester.pumpAndSettle();

    final toPicker = find.byKey(const Key('btn_price_rule_effective_to'));
    await tester.ensureVisible(toPicker);
    await tester.tap(toPicker);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Không giới hạn'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lưu thay đổi'));
    await tester.pumpAndSettle();

    final updateCalls = repo.calls.where((c) => c.method == 'update').toList();
    expect(updateCalls, hasLength(1));
    expect(updateCalls.first.args['acknowledgeOverwrite'], true);
  });

  testWidgets('t0_dirty_back_asks', (tester) async {
    await _setPhoneSize(tester);
    await setUpPricingE2E();
    final router = _createRouter();
    await tester.pumpWidget(_buildRouterApp(router: router));
    await tester.pumpAndSettle();

    router.push('/pricing/new');
    await tester.pumpAndSettle();

    final priceField = find.byKey(const Key('input_price_rule_price'));
    await tester.ensureVisible(priceField);
    await tester.enterText(priceField, '105000');
    await tester.pump();

    await tester.tap(find.byKey(const Key('btn_price_rule_form_back')));
    await tester.pumpAndSettle();

    expect(find.text('Rời khỏi màn hình?'), findsOneWidget);
    await tester.tap(find.text('Ở lại chỉnh sửa'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_e02_u04_fr01_01')), findsOneWidget);
  });

  testWidgets('t0_below_floor_ack', (tester) async {
    await _setPhoneSize(tester);
    final repo = await setUpPricingE2E(
      createScenario: FakePricingScenario.createRuleFloorWarning,
      detailScenario: FakePricingScenario.ruleDetailActive,
    );
    _registerT4F4PickFixtures(repo);
    final router = _createRouter();
    await tester.pumpWidget(_buildRouterApp(router: router));
    await tester.pumpAndSettle();

    router.push('/pricing/new');
    await tester.pumpAndSettle();

    await _pickAllCreateFields(tester, priceText: '85000');

    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    final createCalls = repo.calls.where((c) => c.method == 'create').toList();
    expect(createCalls, hasLength(1));
    expect(createCalls.first.args['acknowledgeFloorWarning'], true);
  });
}
