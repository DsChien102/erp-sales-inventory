import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_enums.dart';
import 'package:erp/features/partner/data/models/partner_list_item.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_customer_pick_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_product_pick_cubit.dart';
import 'package:erp/features/pricing/presentation/routing/pricing_subroute_page.dart';
import 'package:erp/features/pricing/presentation/widgets/pick/price_rule_pick_prompts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../partner/support/scripted_partner_repository.dart';
import '../../../support/fake_customer_price_rule_repository.dart';

const _customer = PartnerListItemDto(
  partnerId: 'c1',
  displayName: 'Công ty TNHH Thú y An Phát',
  partnerType: PartnerType.organization,
  status: PartnerStatus.active,
  roles: [PartnerRoleType.customer],
);

const _product = PriceRuleProductOption(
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
  ],
);

void main() {
  group('price_rule_pick_prompts', () {
    testWidgets('narrow opens sheets', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final partnerRepo = ScriptedPartnerRepository(
        onCall: (_, _) => const PartnerSearchResultDto(
          items: [_customer],
          page: 1,
          limit: 30,
          total: 1,
        ),
      );
      final pricingRepo = FakeCustomerPriceRuleRepository(
        productOptions: const [_product],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: PricingSubrouteScope(
            maxWidth: 640,
            isDialog: false,
            child: Scaffold(
              body: Builder(
                builder: (context) => Column(
                  children: [
                    ElevatedButton(
                      onPressed: () => pickPriceRuleCustomer(
                        context,
                        createCubit: () => PriceRuleCustomerPickCubit(
                          repository: partnerRepo,
                          debounce: Duration.zero,
                        )..load(),
                      ),
                      child: const Text('cust'),
                    ),
                    ElevatedButton(
                      onPressed: () => pickPriceRuleProductUnit(
                        context,
                        createCubit: () => PriceRuleProductPickCubit(
                          repository: pricingRepo,
                          debounce: Duration.zero,
                        )..load(),
                      ),
                      child: const Text('prod'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('cust'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('price_rule_customer_pick_sheet')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('btn_price_rule_pick_close')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('prod'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('price_rule_product_unit_pick_sheet')),
        findsOneWidget,
      );
    });

    // T4-F4 Review lần 1: sheet chiếm đúng 88 % cao màn kể cả đệm an toàn
    // đáy (SafeArea của showVBottomSheet), mép trên sheet = 0.12 × 844 ≈ 101.
    testWidgets('sheet is 88% with bottom safe area', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      tester.view.padding = const FakeViewPadding(top: 30, bottom: 34);
      tester.view.viewPadding = const FakeViewPadding(top: 30, bottom: 34);
      addTearDown(tester.view.reset);

      final partnerRepo = ScriptedPartnerRepository(
        onCall: (_, _) => const PartnerSearchResultDto(
          items: [_customer],
          page: 1,
          limit: 30,
          total: 1,
        ),
      );
      final pricingRepo = FakeCustomerPriceRuleRepository(
        productOptions: const [_product],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: PricingSubrouteScope(
            maxWidth: 640,
            isDialog: false,
            child: Scaffold(
              body: Builder(
                builder: (context) => Column(
                  children: [
                    ElevatedButton(
                      onPressed: () => pickPriceRuleCustomer(
                        context,
                        createCubit: () => PriceRuleCustomerPickCubit(
                          repository: partnerRepo,
                          debounce: Duration.zero,
                        )..load(),
                      ),
                      child: const Text('cust'),
                    ),
                    ElevatedButton(
                      onPressed: () => pickPriceRuleProductUnit(
                        context,
                        createCubit: () => PriceRuleProductPickCubit(
                          repository: pricingRepo,
                          debounce: Duration.zero,
                        )..load(),
                      ),
                      child: const Text('prod'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      // Thân (frame) nằm dưới tay nắm 20 ⇒ mép sheet = mép frame − 20.
      const expectedSheetTop = 844 * 0.12;

      await tester.tap(find.text('cust'));
      await tester.pumpAndSettle();
      final customerTop =
          tester
              .getTopLeft(
                find.byKey(const Key('price_rule_customer_pick_sheet')),
              )
              .dy -
          20;
      expect(customerTop, moreOrLessEquals(expectedSheetTop, epsilon: 2));
      await tester.tap(find.byKey(const Key('btn_price_rule_pick_close')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('prod'));
      await tester.pumpAndSettle();
      final productTop =
          tester
              .getTopLeft(
                find.byKey(const Key('price_rule_product_unit_pick_sheet')),
              )
              .dy -
          20;
      expect(productTop, moreOrLessEquals(expectedSheetTop, epsilon: 2));
    });

    testWidgets('wide opens dialogs', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final partnerRepo = ScriptedPartnerRepository(
        onCall: (_, _) => const PartnerSearchResultDto(
          items: [_customer],
          page: 1,
          limit: 30,
          total: 1,
        ),
      );
      final pricingRepo = FakeCustomerPriceRuleRepository(
        productOptions: const [_product],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (_) => PricingSubrouteScope(
                maxWidth: 640,
                isDialog: true,
                child: Scaffold(
                  body: Builder(
                    builder: (context) => Column(
                      children: [
                        ElevatedButton(
                          onPressed: () => pickPriceRuleCustomer(
                            context,
                            createCubit: () => PriceRuleCustomerPickCubit(
                              repository: partnerRepo,
                              debounce: Duration.zero,
                            )..load(),
                          ),
                          child: const Text('cust'),
                        ),
                        ElevatedButton(
                          onPressed: () => pickPriceRuleProduct(
                            context,
                            createCubit: () => PriceRuleProductPickCubit(
                              repository: pricingRepo,
                              debounce: Duration.zero,
                            )..load(),
                          ),
                          child: const Text('prod'),
                        ),
                        ElevatedButton(
                          onPressed: () => pickPriceRuleUnit(
                            context,
                            productName: 'Amoxicillin 500mg',
                            createCubit: () => PriceRuleProductPickCubit(
                              repository: pricingRepo,
                              productId: 'sp1',
                              debounce: Duration.zero,
                            )..load(),
                          ),
                          child: const Text('unit'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('cust'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('price_rule_customer_pick_dialog')),
        findsOneWidget,
      );
      Navigator.of(
        tester.element(find.byKey(const Key('price_rule_customer_pick_dialog'))),
        rootNavigator: true,
      ).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text('prod'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('price_rule_product_pick_dialog')),
        findsOneWidget,
      );
      Navigator.of(
        tester.element(find.byKey(const Key('price_rule_product_pick_dialog'))),
        rootNavigator: true,
      ).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text('unit'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('price_rule_unit_pick_dialog')),
        findsOneWidget,
      );
    });

    testWidgets('cubit closed after pick', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final partnerRepo = ScriptedPartnerRepository(
        onCall: (_, _) => const PartnerSearchResultDto(
          items: [_customer],
          page: 1,
          limit: 30,
          total: 1,
        ),
      );
      late PriceRuleCustomerPickCubit createdCubit;

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: PricingSubrouteScope(
            maxWidth: 640,
            isDialog: true,
            child: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => pickPriceRuleCustomer(
                    context,
                    createCubit: () {
                      createdCubit = PriceRuleCustomerPickCubit(
                        repository: partnerRepo,
                        debounce: Duration.zero,
                      )..load();
                      return createdCubit;
                    },
                  ),
                  child: const Text('cust'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('cust'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('price_rule_pick_customer_c1')));
      await tester.pumpAndSettle();

      expect(createdCubit.isClosed, isTrue);
    });
  });
}
