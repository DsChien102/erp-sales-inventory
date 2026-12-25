import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/partner/data/models/partner_enums.dart';
import 'package:erp/features/partner/data/models/partner_list_item.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_customer_pick_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_product_pick_cubit.dart';
import 'package:erp/features/pricing/presentation/widgets/pick/price_rule_customer_pick_sheet.dart';
import 'package:erp/features/pricing/presentation/widgets/pick/price_rule_product_unit_pick_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../partner/support/scripted_partner_repository.dart';
import '../../../support/fake_customer_price_rule_repository.dart';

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
    ],
  ),
  PriceRuleProductOption(
    productId: 'sp5',
    productName: 'Men tiêu hoá Bio-Pet',
    currencyCode: 'VND',
    units: [],
  ),
];

class _PopObserver extends NavigatorObserver {
  int popCount = 0;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    popCount += 1;
  }
}

Widget _hostApp({
  required Future<void> Function(BuildContext context) onOpen,
  Size size = const Size(390, 844),
  double viewInsetsBottom = 0,
  double textScale = 1.0,
  NavigatorObserver? observer,
}) {
  return MediaQuery(
    data: MediaQueryData(
      size: size,
      viewInsets: EdgeInsets.only(bottom: viewInsetsBottom),
      textScaler: TextScaler.linear(textScale),
    ),
    child: MaterialApp(
      theme: VTheme.lightTheme,
      navigatorObservers: [?observer],
      home: Scaffold(
        body: Builder(
          builder: (context) => Column(
            children: [
              const Text('form'),
              ElevatedButton(
                onPressed: () => onOpen(context),
                child: const Text('open'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('PriceRuleCustomerPickSheet', () {
    testWidgets('customer: title, autofocus search, rows', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final partnerRepo = ScriptedPartnerRepository(
        onCall: (_, _) => const PartnerSearchResultDto(
          items: _customers,
          page: 1,
          limit: 30,
          total: 2,
        ),
      );
      final cubit = PriceRuleCustomerPickCubit(
        repository: partnerRepo,
        debounce: Duration.zero,
      )..load();

      await tester.pumpWidget(
        _hostApp(
          onOpen: (context) => showVBottomSheet<PartnerListItemDto>(
            context: context,
            semanticLabel: 'Chọn khách hàng',
            child: BlocProvider.value(
              value: cubit,
              child: const PriceRuleCustomerPickSheet(),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('price_rule_customer_pick_sheet')), findsOneWidget);
      expect(find.text('Chọn khách hàng'), findsOneWidget);
      expect(find.text('Tìm tên hoặc số điện thoại'), findsOneWidget);
      expect(find.text('muahang@anphatvet.vn · Cũng là NCC'), findsOneWidget);

      final searchField = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const Key('input_price_rule_pick_search')),
          matching: find.byType(EditableText),
        ),
      );
      expect(searchField.focusNode.hasFocus, isTrue);

      final sheetBox = tester.getRect(
        find.byKey(const Key('price_rule_customer_pick_sheet')),
      );
      expect(sheetBox.height, closeTo(0.88 * 844 - 20, 2.5));

      await cubit.close();
    });

    testWidgets('customer: selected row', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final partnerRepo = ScriptedPartnerRepository(
        onCall: (_, _) => const PartnerSearchResultDto(
          items: _customers,
          page: 1,
          limit: 30,
          total: 2,
        ),
      );
      final cubit = PriceRuleCustomerPickCubit(
        repository: partnerRepo,
        debounce: Duration.zero,
      )..load();

      await tester.pumpWidget(
        _hostApp(
          onOpen: (context) => showVBottomSheet<PartnerListItemDto>(
            context: context,
            semanticLabel: 'Chọn khách hàng',
            child: BlocProvider.value(
              value: cubit,
              child: const PriceRuleCustomerPickSheet(selectedId: 'c1'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final rowFinder = find.byKey(const ValueKey('price_rule_pick_customer_c1'));
      final material = tester.widget<Material>(rowFinder);
      final colors = tester.element(rowFinder).vColors;
      expect(material.color, colors.surfaceBrand);
      expect(
        find.descendant(of: rowFinder, matching: find.byType(VIcon)),
        findsOneWidget,
      );

      await cubit.close();
    });

    testWidgets('customer: tap pops partner', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final partnerRepo = ScriptedPartnerRepository(
        onCall: (_, _) => const PartnerSearchResultDto(
          items: _customers,
          page: 1,
          limit: 30,
          total: 2,
        ),
      );
      final cubit = PriceRuleCustomerPickCubit(
        repository: partnerRepo,
        debounce: Duration.zero,
      )..load();
      PartnerListItemDto? picked;

      await tester.pumpWidget(
        _hostApp(
          onOpen: (context) async {
            picked = await showVBottomSheet<PartnerListItemDto>(
              context: context,
              semanticLabel: 'Chọn khách hàng',
              child: BlocProvider.value(
                value: cubit,
                child: const PriceRuleCustomerPickSheet(),
              ),
            );
          },
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('price_rule_pick_customer_c2')));
      await tester.pumpAndSettle();

      expect(picked?.displayName, 'Nguyễn Văn Hùng');

      await cubit.close();
    });

    testWidgets('double tap pops once', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final observer = _PopObserver();
      final partnerRepo = ScriptedPartnerRepository(
        onCall: (_, _) => const PartnerSearchResultDto(
          items: _customers,
          page: 1,
          limit: 30,
          total: 2,
        ),
      );
      final cubit = PriceRuleCustomerPickCubit(
        repository: partnerRepo,
        debounce: Duration.zero,
      )..load();

      await tester.pumpWidget(
        _hostApp(
          observer: observer,
          onOpen: (context) => showVBottomSheet<PartnerListItemDto>(
            context: context,
            semanticLabel: 'Chọn khách hàng',
            child: BlocProvider.value(
              value: cubit,
              child: const PriceRuleCustomerPickSheet(),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final row = find.byKey(const ValueKey('price_rule_pick_customer_c2'));
      await tester.tap(row);
      await tester.pump(Duration.zero);
      await tester.tap(row, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(observer.popCount, 1);
      expect(find.text('form'), findsOneWidget);

      await cubit.close();
    });

    testWidgets('customer: empty, error retry, skeleton', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final loadingCompleter = Completer<PartnerSearchResultDto>();
      var mode = 'loading';
      final partnerRepo = ScriptedPartnerRepository(
        onCall: (_, _) {
          if (mode == 'loading') return loadingCompleter.future;
          if (mode == 'error') throw const AppException('SYSTEM_ERROR');
          if (mode == 'empty') {
            return const PartnerSearchResultDto(
              items: [],
              page: 1,
              limit: 30,
              total: 0,
            );
          }
          return const PartnerSearchResultDto(
            items: _customers,
            page: 1,
            limit: 30,
            total: 2,
          );
        },
      );
      final cubit = PriceRuleCustomerPickCubit(
        repository: partnerRepo,
        debounce: Duration.zero,
      )..load();

      await tester.pumpWidget(
        _hostApp(
          onOpen: (context) => showVBottomSheet<PartnerListItemDto>(
            context: context,
            semanticLabel: 'Chọn khách hàng',
            child: BlocProvider.value(
              value: cubit,
              child: const PriceRuleCustomerPickSheet(),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const Key('price_rule_pick_skeleton')), findsOneWidget);

      loadingCompleter.complete(
        const PartnerSearchResultDto(
          items: [],
          page: 1,
          limit: 30,
          total: 0,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Không tìm thấy khách hàng'), findsOneWidget);

      mode = 'error';
      await cubit.retry();
      await tester.pumpAndSettle();
      expect(find.text('Không tải được danh sách khách hàng.'), findsOneWidget);

      mode = 'loaded';
      await tester.tap(find.byKey(const Key('btn_price_rule_pick_retry')));
      await tester.pumpAndSettle();
      expect(find.text('Nguyễn Văn Hùng'), findsOneWidget);

      await cubit.close();
    });
  });

  group('PriceRuleProductUnitPickSheet', () {
    testWidgets('product-unit: groups and rows', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final repo = FakeCustomerPriceRuleRepository(productOptions: _products);
      final cubit = PriceRuleProductPickCubit(
        repository: repo,
        debounce: Duration.zero,
      )..load();

      await tester.pumpWidget(
        _hostApp(
          onOpen: (context) => showVBottomSheet<PriceRuleProductUnitPickResult>(
            context: context,
            semanticLabel: 'Chọn sản phẩm & đơn vị',
            child: BlocProvider.value(
              value: cubit,
              child: const PriceRuleProductUnitPickSheet(),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Chọn sản phẩm & đơn vị'), findsOneWidget);
      expect(
        find.text('Chạm một dòng để chọn cả sản phẩm và đơn vị'),
        findsOneWidget,
      );
      expect(find.text('Amoxicillin 500mg'), findsOneWidget);
      expect(find.text('5 đơn vị'), findsOneWidget);
      expect(find.text('Hộp'), findsOneWidget);
      expect(find.text('Cơ bản'), findsOneWidget);
      expect(find.text('Giá sàn 90.741đ'), findsOneWidget);
      expect(find.text('Vỉ'), findsOneWidget);
      expect(find.text('Không có giá sàn'), findsNWidgets(2));
      expect(find.text('Viên'), findsOneWidget);
      expect(find.text('Chưa có khung giá'), findsNWidgets(2));
      expect(find.text('Thùng (20 hộp)'), findsOneWidget);

      // Thùng (20 hộp) có floorPriceHidden: true -> không có dòng giá sàn
      final barrelRow = find.byKey(const ValueKey('price_rule_pick_unit_u4'));
      expect(
        find.descendant(
          of: barrelRow,
          matching: find.textContaining('giá sàn'),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: barrelRow,
          matching: find.textContaining('Giá sàn'),
        ),
        findsNothing,
      );

      expect(find.text('Men tiêu hoá Bio-Pet'), findsOneWidget);
      expect(find.text('Chưa có đơn vị bán — không chọn được'), findsOneWidget);

      await cubit.close();
    });

    testWidgets('product-unit: tap unit pops both', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final repo = FakeCustomerPriceRuleRepository(productOptions: _products);
      final cubit = PriceRuleProductPickCubit(
        repository: repo,
        debounce: Duration.zero,
      )..load();
      PriceRuleProductUnitPickResult? picked;

      await tester.pumpWidget(
        _hostApp(
          onOpen: (context) async {
            picked = await showVBottomSheet<PriceRuleProductUnitPickResult>(
              context: context,
              semanticLabel: 'Chọn sản phẩm & đơn vị',
              child: BlocProvider.value(
                value: cubit,
                child: const PriceRuleProductUnitPickSheet(),
              ),
            );
          },
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('price_rule_pick_unit_u2')));
      await tester.pumpAndSettle();

      expect(picked?.product.productId, 'sp1');
      expect(picked?.unit.productUnitId, 'u2');

      await cubit.close();
    });

    testWidgets('product-unit: unit without price band is not tappable', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final repo = FakeCustomerPriceRuleRepository(productOptions: _products);
      final cubit = PriceRuleProductPickCubit(
        repository: repo,
        debounce: Duration.zero,
      )..load();
      PriceRuleProductUnitPickResult? picked;

      await tester.pumpWidget(
        _hostApp(
          onOpen: (context) async {
            picked = await showVBottomSheet<PriceRuleProductUnitPickResult>(
              context: context,
              semanticLabel: 'Chọn sản phẩm & đơn vị',
              child: BlocProvider.value(
                value: cubit,
                child: const PriceRuleProductUnitPickSheet(),
              ),
            );
          },
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      // u3 (Viên) không có listPriceMinor → BR-05: không chọn được.
      await tester.tap(find.byKey(const ValueKey('price_rule_pick_unit_u3')));
      await tester.pumpAndSettle();

      expect(picked, isNull);
      expect(find.text('Chọn sản phẩm & đơn vị'), findsOneWidget);

      await cubit.close();
    });

    testWidgets('product-unit: group header not tappable', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final repo = FakeCustomerPriceRuleRepository(productOptions: _products);
      final cubit = PriceRuleProductPickCubit(
        repository: repo,
        debounce: Duration.zero,
      )..load();

      await tester.pumpWidget(
        _hostApp(
          onOpen: (context) => showVBottomSheet<PriceRuleProductUnitPickResult>(
            context: context,
            semanticLabel: 'Chọn sản phẩm & đơn vị',
            child: BlocProvider.value(
              value: cubit,
              child: const PriceRuleProductUnitPickSheet(),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Men tiêu hoá Bio-Pet'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('price_rule_product_unit_pick_sheet')),
        findsOneWidget,
      );

      await cubit.close();
    });

    testWidgets('search clears and reloads', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final repo = FakeCustomerPriceRuleRepository(productOptions: _products);
      final cubit = PriceRuleProductPickCubit(
        repository: repo,
        debounce: Duration.zero,
      )..load();

      await tester.pumpWidget(
        _hostApp(
          onOpen: (context) => showVBottomSheet<PriceRuleProductUnitPickResult>(
            context: context,
            semanticLabel: 'Chọn sản phẩm & đơn vị',
            child: BlocProvider.value(
              value: cubit,
              child: const PriceRuleProductUnitPickSheet(),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('input_price_rule_pick_search')),
        'xyz',
      );
      await tester.pumpAndSettle();
      expect(find.text('Không tìm thấy sản phẩm'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('input_price_rule_pick_search')),
          matching: find.byType(VIcon),
        ).last,
      );
      await tester.pumpAndSettle();
      expect(repo.productOptionCalls.last.args['keyword'], isNull);

      await cubit.close();
    });

    testWidgets('keyboard does not overflow', (tester) async {
      for (final cfg in [
        (size: const Size(390, 844), scale: 1.0),
        (size: const Size(320, 568), scale: 2.0),
      ]) {
        tester.view.physicalSize = cfg.size;
        tester.view.devicePixelRatio = 1.0;

        final partnerRepo = ScriptedPartnerRepository(
          onCall: (_, _) => const PartnerSearchResultDto(
            items: _customers,
            page: 1,
            limit: 30,
            total: 2,
          ),
        );
        final cubit = PriceRuleCustomerPickCubit(
          repository: partnerRepo,
          debounce: Duration.zero,
        )..load();

        await tester.pumpWidget(
          _hostApp(
            size: cfg.size,
            viewInsetsBottom: 300,
            textScale: cfg.scale,
            onOpen: (context) => showVBottomSheet<PartnerListItemDto>(
              context: context,
              semanticLabel: 'Chọn khách hàng',
              child: BlocProvider.value(
                value: cubit,
                child: const PriceRuleCustomerPickSheet(),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          find.byKey(const Key('input_price_rule_pick_search')).hitTestable(),
          findsOneWidget,
        );

        Navigator.of(
          tester.element(find.byKey(const Key('price_rule_customer_pick_sheet'))),
        ).pop();
        await tester.pumpAndSettle();
        await cubit.close();
      }
      tester.view.reset();
    });
  });
}
