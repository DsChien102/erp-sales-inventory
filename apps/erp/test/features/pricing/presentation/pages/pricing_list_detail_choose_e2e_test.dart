import 'package:erp/core/router/app_router.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/dashboard/data/default_pair_repository.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:c45_design_system/design_system.dart';

import '../../../auth/support/scripted_auth.dart';
import '../../../dashboard/presentation/fake_default_pair_repository.dart';
import '../../../partner/support/partner_router_harness.dart';
import '../../pricing_e2e_harness.dart';

void main() {
  tearDown(() async {
    await tearDownPricingE2E();
  });

  group('e2e_e02_u01 — list/search (S2)', () {
    testWidgets(
      'e2e_e02_u01_fr01_01: list loads cards from searchRulesDefault',
      (tester) async {
        await setUpPricingE2E();
        await tester.pumpWidget(buildPricingRouter());
        await tester.pumpAndSettle();

        expect(findByWgtKey('wgt_e02_u01_fr01_01'), findsOneWidget);
        expect(
          find.descendant(
            of: findByWgtKey('wgt_e02_u01_fr01_01'),
            matching: find.text('Giá riêng'),
          ),
          findsWidgets,
        );
        expect(find.byKey(const ValueKey('price_rule_row_fake-rule-1')), findsOneWidget);
        expect(find.text('Khách hàng mẫu'), findsWidgets);
      },
    );

    testWidgets(
      'e2e_e02_u01_fr01_02: empty tenant shows empty state',
      (tester) async {
        await setUpPricingE2E(
          searchScenario: FakePricingScenario.searchRulesEmpty,
        );
        await tester.pumpWidget(buildPricingRouter());
        await tester.pumpAndSettle();

        expect(find.text('Chưa có giá riêng nào'), findsOneWidget);
        expect(find.text('Tạo giá riêng để bắt đầu.'), findsOneWidget);
        expect(find.byType(VEmptyState), findsOneWidget);
      },
    );

    testWidgets(
      'e2e_add_flow_opens_detail_after_create',
      (tester) async {
        final repo = await setUpPricingE2E(
          createScenario: FakePricingScenario.createRuleOk,
          detailScenario: FakePricingScenario.ruleDetailActive,
        );
        await tester.pumpWidget(buildPricingRouter());
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('btn_create_price_rule')));
        await tester.pumpAndSettle();

        expect(findByWgtKey('wgt_e02_u04_fr01_01'), findsOneWidget);

        final cubit = tester
            .element(findByWgtKey('wgt_e02_u04_fr01_01'))
            .read<PriceRuleFormCubit>();
        cubit
          ..selectCustomer(
            customerId: 'customer-1',
            customerName: 'Khách hàng mẫu',
          )
          ..selectProduct(
            const PriceRuleProductOption(
              productId: 'product-1',
              productName: 'Vaccine mẫu',
              currencyCode: 'VND',
              units: [],
            ),
          )
          ..selectProductUnit(
            const PriceRuleUnitOption(
              productUnitId: 'unit-1',
              unitName: 'Lọ',
              isBase: true,
            ),
          )
          ..updatePrice(150000)
          ..updateDates(effectiveFrom: DateTime.utc(2026, 7, 16));

        await tester.pump();
        await cubit.submit();
        await tester.pumpAndSettle();

        expect(findByWgtKey('wgt_e02_u03_fr01_01'), findsOneWidget);

        final searchBeforeBack = repo.searchCalls;
        await tester.tap(
          find.byWidgetPredicate(
            (widget) => widget is VIcon && widget.icon == VIcons.arrowBack,
          ),
        );
        await tester.pumpAndSettle();

        expect(findByWgtKey('wgt_e02_u01_fr01_01'), findsOneWidget);
        expect(repo.searchCalls, searchBeforeBack + 1);
      },
    );

    testWidgets(
      'wgt_list_fab_hidden_without_create',
      (tester) async {
        await setUpPricingE2E(
          searchScenario: FakePricingScenario.searchRulesEmpty,
          searchAvailableActions: const [],
        );
        await tester.pumpWidget(buildPricingRouter());
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('btn_create_price_rule')), findsNothing);
        expect(find.text('Thêm giá riêng'), findsNothing);

        await setUpPricingE2E(
          searchScenario: FakePricingScenario.searchRulesEmpty,
          searchAvailableActions: const [PricingAvailableActions.createManual],
        );
        await tester.pumpWidget(
          buildPricingRouter(initialLocation: '/pricing-test-origin'),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mở Pricing'));
        await tester.pumpAndSettle();

        // T4-F1 Q15: rỗng không lọc chỉ hiện CTA giữa màn, ẩn FAB.
        expect(find.byKey(const Key('btn_create_price_rule')), findsNothing);
        expect(find.text('Thêm giá riêng'), findsOneWidget);
      },
    );

    testWidgets(
      'router_edit_without_extra_loads_by_id', // T4-F3 Q1
      (tester) async {
        await setUpPricingE2E();
        final session = loginSession(store: PartnerSessionStore(const {}));
        session.applySignedInUser('user-1');
        GetIt.instance
          ..registerSingleton<SessionController>(session)
          ..registerSingleton<DefaultPairRepository>(
            FakeDefaultPairRepository(),
          );
        addTearDown(() {
          try {
            appRouter.go('/');
          } catch (_) {}
        });

        await tester.pumpWidget(
          MaterialApp.router(theme: VTheme.lightTheme, routerConfig: appRouter),
        );
        appRouter.go('/pricing/fake-rule-1/edit');
        await tester.pumpAndSettle();

        expect(
          Uri.parse(
            appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
          ).path,
          '/pricing/fake-rule-1/edit',
        );
        expect(findByWgtKey('wgt_e02_u06_fr01_01'), findsOneWidget);
      },
    );

    test('router_pricing_removed_routes', () {
      Set<String> collectFullPaths(List<RouteBase> routes, [String prefix = '']) {
        final result = <String>{};
        for (final route in routes) {
          var nextPrefix = prefix;
          if (route is GoRoute) {
            final full = route.path.startsWith('/')
                ? route.path
                : prefix.endsWith('/')
                ? '$prefix${route.path}'
                : '$prefix/${route.path}';
            result.add(full);
            nextPrefix = full;
          }
          result.addAll(collectFullPaths(route.routes, nextPrefix));
        }
        return result;
      }

      final paths = collectFullPaths(appRouter.configuration.routes);
      expect(paths, isNot(contains('/pricing/choose-method')));
      expect(paths, isNot(contains('/pricing/import')));
      expect(paths, contains('/pricing'));
      expect(paths, contains('/pricing/new'));
    });
  });

  group('e2e_e02_u03 — detail (S3)', () {
    testWidgets(
      'e2e_e02_u03_fr01_01: list opens detail with Thao tác CTA',
      (tester) async {
        await setUpPricingE2E();
        await tester.pumpWidget(buildPricingRouter());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Khách hàng mẫu').first);
        await tester.pumpAndSettle();

        expect(findByWgtKey('wgt_e02_u03_fr01_01'), findsOneWidget);
        // T4-F5 Q8: bỏ CTA "Thao tác", nút "Sửa" hiện sẵn trên thanh.
        expect(find.byKey(const Key('btn_price_rule_detail_edit')), findsOneWidget);
      },
    );

    testWidgets(
      'e2e_e02_u03_fr01_02: not-found detail shows empty state',
      (tester) async {
        await setUpPricingE2E(
          detailScenario: FakePricingScenario.ruleDetailNotFound,
        );
        await tester.pumpWidget(
          buildPricingRouter(initialLocation: '/pricing/missing-rule'),
        );
        await tester.pumpAndSettle();

        expect(find.text('Không tìm thấy'), findsOneWidget);
      },
    );
  });
}
