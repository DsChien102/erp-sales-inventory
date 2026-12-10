import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/core/session/session_store.dart';
import 'package:erp/features/dashboard/data/default_pair_repository.dart';
import 'package:erp/features/dashboard/presentation/widgets/erp_side_navigation.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/pricing/data/customer_price_rule_repository.dart';
import 'package:erp/features/pricing/presentation/pages/pricing_pick_customer_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../auth/support/scripted_auth.dart';
import '../../dashboard/presentation/fake_default_pair_repository.dart';
import '../../partner/support/fake_partner_repository.dart';
import '../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont;
import '../pricing_e2e_harness.dart';

base class _PricingSessionStore extends SessionStore {
  @override
  bool hasPermission(String code) => true;

  @override
  bool get isOwner => true;

  @override
  String? get tenantId => 'tenant-test';
}

Future<FakeCustomerPriceRuleRepository> _pumpPricingApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  String location = '/pricing',
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await getIt.reset();
  final session = loginSession(store: _PricingSessionStore());
  session.applySignedInUser('user-1');
  final repo = FakeCustomerPriceRuleRepository();
  getIt
    ..registerSingleton<SessionController>(session)
    ..registerSingleton<DefaultPairRepository>(FakeDefaultPairRepository())
    ..registerSingleton<CustomerPriceRuleRepository>(repo)
    ..registerSingleton<PartnerRepository>(FakePartnerRepository());

  appRouter.go(location);
  await tester.pumpWidget(
    MaterialApp.router(theme: VTheme.lightTheme, routerConfig: appRouter),
  );
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  setUpAll(loadInterFont);

  tearDown(() async {
    try {
      appRouter.go('/');
    } catch (_) {}
    await getIt.reset();
  });

  testWidgets('deep link detail builds list below', (tester) async {
    final repo = await _pumpPricingApp(
      tester,
      location: '/pricing/rule-1',
    );

    expect(findByWgtKey('wgt_e02_u03_fr01_01'), findsOneWidget);
    expect(repo.searchCalls, 1);
    expect(
      find.byKey(const Key('wgt_e02_u01_fr01_01'), skipOffstage: false),
      findsOneWidget,
    );

    Navigator.of(tester.element(findByWgtKey('wgt_e02_u03_fr01_01'))).pop();
    await tester.pumpAndSettle();

    expect(findByWgtKey('wgt_e02_u01_fr01_01'), findsOneWidget);
  });

  testWidgets('named routes still resolve', (tester) async {
    expect(
      appRouter.namedLocation(
        'pricing.history',
        pathParameters: {'ruleId': 'r1'},
      ),
      '/pricing/r1/history',
    );
    expect(
      appRouter.namedLocation(
        'pricing.edit',
        pathParameters: {'ruleId': 'r1'},
      ),
      '/pricing/r1/edit',
    );
    expect(
      appRouter.namedLocation(
        'pricing.pick-unit',
        pathParameters: {'productId': 'p1'},
      ),
      '/pricing/pick-unit/p1',
    );
  });

  testWidgets('pick routes are not captured by :ruleId', (tester) async {
    await _pumpPricingApp(
      tester,
      location: '/pricing/pick-customer',
    );

    expect(find.byType(PricingPickCustomerPage), findsOneWidget);
    expect(findByWgtKey('wgt_e02_u03_fr01_01'), findsNothing);
  });

  testWidgets('web keeps sidebar and full width', (tester) async {
    await _pumpPricingApp(
      tester,
      size: const Size(1280, 800),
      location: '/pricing',
    );

    expect(find.byType(ErpSideNavigation), findsOneWidget);
    final card = find.byKey(const Key('pricing_wide_card'));
    expect(card, findsOneWidget);
    expect(tester.getSize(card).width, greaterThan(1120 - 64));
  });

  testWidgets('resize keeps query and filter', (tester) async {
    final repo = await _pumpPricingApp(
      tester,
      size: const Size(1280, 800),
      location: '/pricing',
    );

    await tester.enterText(
      find.byKey(const Key('input_price_rule_search')),
      'an',
    );
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('price_rule_quick_applying')));
    await tester.pumpAndSettle();

    final callsBeforeResize = repo.searchCalls;

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();

    expect(repo.searchCalls, callsBeforeResize);
    final tf = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('input_price_rule_search')),
        matching: find.byType(TextField),
      ),
    );
    expect(tf.controller?.text, 'an');
    final applyingChip = find.byKey(
      const ValueKey('price_rule_quick_applying'),
    );
    expect(applyingChip, findsOneWidget);
    final sem = tester.widget<Semantics>(
      find
          .ancestor(
            of: applyingChip,
            matching: find.byWidgetPredicate(
              (w) => w is Semantics && w.properties.selected == true,
            ),
          )
          .first,
    );
    expect(sem.properties.selected, isTrue);
  });
}
