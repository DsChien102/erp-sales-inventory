import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/core/session/session_store.dart';
import 'package:erp/features/dashboard/data/default_pair_repository.dart';
import 'package:erp/features/partner/data/models/partner_enums.dart';
import 'package:erp/features/partner/data/models/partner_list_item.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/pricing/data/customer_price_rule_repository.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_form_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../auth/support/scripted_auth.dart';
import '../../../dashboard/presentation/fake_default_pair_repository.dart';
import '../../../partner/support/scripted_partner_repository.dart';
import '../../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont;
import '../../pricing_e2e_harness.dart';

base class _AllowAllSessionStore extends SessionStore {
  @override
  bool hasPermission(String code) => true;

  @override
  bool get isOwner => true;

  @override
  String? get tenantId => 'tenant-test';
}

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
];

const _products = [
  PriceRuleProductOption(
    productId: 'sp1',
    productName: 'Amoxicillin 500mg',
    currencyCode: 'VND',
    units: [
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
    ],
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
];

Future<FakeCustomerPriceRuleRepository> _pumpApp(
  WidgetTester tester, {
  Size size = const Size(1280, 800),
  String location = '/pricing/new',
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await getIt.reset();
  final session = loginSession(store: _AllowAllSessionStore());
  session.applySignedInUser('user-1');
  final repo = FakeCustomerPriceRuleRepository(productOptions: _products);
  final partnerRepo = ScriptedPartnerRepository(
    onCall: (_, _) => const PartnerSearchResultDto(
      items: _customers,
      page: 1,
      limit: 30,
      total: 2,
    ),
  );
  getIt
    ..registerSingleton<SessionController>(session)
    ..registerSingleton<DefaultPairRepository>(FakeDefaultPairRepository())
    ..registerSingleton<CustomerPriceRuleRepository>(repo)
    ..registerSingleton<PartnerRepository>(partnerRepo);

  appRouter.go(location);
  await tester.pumpWidget(
    MaterialApp.router(theme: VTheme.lightTheme, routerConfig: appRouter),
  );
  await tester.pumpAndSettle();
  return repo;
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
    try {
      appRouter.go('/');
    } catch (_) {}
    await getIt.reset();
  });

  testWidgets('iPhone picks customer then product-unit', (tester) async {
    await _pumpApp(tester, size: const Size(390, 844));

    await tester.tap(find.byKey(const Key('btn_price_rule_pick_customer')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('price_rule_pick_customer_c1')));
    await tester.pumpAndSettle();
    expect(find.text('Công ty TNHH Thú y An Phát'), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_price_rule_pick_product_unit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('price_rule_pick_unit_u1')));
    await tester.pumpAndSettle();
    expect(find.text('Amoxicillin 500mg · Hộp'), findsOneWidget);
    expect(find.text('115.741đ'), findsOneWidget);
  });

  testWidgets('web picks customer, product, unit', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800));

    expect(find.text('Chọn sản phẩm trước'), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_price_rule_pick_customer')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('price_rule_pick_customer_c1')));
    await tester.pumpAndSettle();
    expect(find.text('Công ty TNHH Thú y An Phát'), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_price_rule_pick_product')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('price_rule_pick_product_sp1')));
    await tester.pumpAndSettle();
    expect(find.text('Chọn đơn vị bán...'), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_price_rule_pick_unit')));
    await tester.pumpAndSettle();
    expect(find.text('Amoxicillin 500mg'), findsNWidgets(2)); // form + subtitle
    await tester.tap(find.byKey(const ValueKey('price_rule_pick_unit_u1')));
    await tester.pumpAndSettle();
    expect(find.text('Hộp'), findsOneWidget);
  });

  testWidgets('web repick same product keeps unit', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800));

    await tester.tap(find.byKey(const Key('btn_price_rule_pick_product')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('price_rule_pick_product_sp1')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_price_rule_pick_unit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('price_rule_pick_unit_u1')));
    await tester.pumpAndSettle();
    expect(find.text('Hộp'), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_price_rule_pick_product')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('price_rule_pick_product_sp1')));
    await tester.pumpAndSettle();
    expect(find.text('Hộp'), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_price_rule_pick_product')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('price_rule_pick_product_sp2')));
    await tester.pumpAndSettle();
    expect(find.text('Chọn đơn vị bán...'), findsOneWidget);
  });

  testWidgets('double tap keeps form', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800));

    await tester.enterText(
      find.byKey(const Key('input_price_rule_price')),
      '99000',
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('btn_price_rule_pick_customer')));
    await tester.pumpAndSettle();
    final c2 = find.byKey(const ValueKey('price_rule_pick_customer_c2'));
    await tester.tap(c2);
    await tester.pump(Duration.zero);
    await tester.tap(c2, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('price_rule_form_wide')), findsOneWidget);
    expect(find.text('99.000'), findsOneWidget);
  });

  testWidgets('picker over dialog', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800));

    await tester.tap(find.byKey(const Key('btn_price_rule_pick_customer')));
    await tester.pumpAndSettle();

    final dialog = find.byKey(const Key('price_rule_customer_pick_dialog'));
    expect(dialog.hitTestable(), findsOneWidget);
    expect(find.byKey(const Key('price_rule_form_wide')), findsOneWidget);
  });

  testWidgets('old pick urls redirect to new form', (tester) async {
    for (final url in [
      '/pricing/pick-customer',
      '/pricing/pick-product',
      '/pricing/pick-unit/sp1',
    ]) {
      final repo = await _pumpApp(tester, size: const Size(1280, 800), location: url);
      expect(find.byKey(const Key('price_rule_form_wide')), findsOneWidget);
      expect(appRouter.routerDelegate.currentConfiguration.uri.path, '/pricing/new');
      expect(repo.getDetailCalls, 0);
    }

    final repo = await _pumpApp(
      tester,
      size: const Size(390, 844),
      location: '/pricing/pick-customer',
    );
    expect(find.byKey(const Key('price_rule_form_narrow')), findsOneWidget);
    expect(appRouter.routerDelegate.currentConfiguration.uri.path, '/pricing/new');
    expect(repo.getDetailCalls, 0);
  });

  testWidgets('dismiss keeps form values', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800));

    await tester.tap(find.byKey(const Key('btn_price_rule_pick_customer')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('price_rule_pick_customer_c1')));
    await tester.pumpAndSettle();
    expect(find.text('Công ty TNHH Thú y An Phát'), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_price_rule_pick_customer')));
    await tester.pumpAndSettle();
    await tester.tap(
      find
          .descendant(
            of: find.byKey(const Key('price_rule_customer_pick_dialog')),
            matching: find.byType(InkWell),
          )
          .first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Công ty TNHH Thú y An Phát'), findsOneWidget);
  });
}
