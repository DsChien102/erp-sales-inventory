import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/partner/data/models/partner_enums.dart';
import 'package:erp/features/partner/data/models/partner_list_item.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_customer_pick_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_product_pick_cubit.dart';
import 'package:erp/features/pricing/presentation/widgets/form/pricing_dialog_frame.dart';
import 'package:erp/features/pricing/presentation/widgets/pick/price_rule_pick_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    partnerId: 'c3',
    displayName: 'Đại lý Thuốc thú y Minh Tâm',
    partnerType: PartnerType.organization,
    status: PartnerStatus.active,
    roles: [PartnerRoleType.customer],
    phone: '0292 373 1188',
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
        productUnitId: 'u3',
        unitName: 'Viên',
        isBase: false,
        floorPriceMinor: 4000,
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
  Size size = const Size(1280, 800),
  double textScale = 1.0,
  NavigatorObserver? observer,
}) {
  return MediaQuery(
    data: MediaQueryData(
      size: size,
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
  group('Web pick dialogs', () {
    testWidgets('customer dialog: 720 wide, columns', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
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
          onOpen: (context) => showDialog<PartnerListItemDto>(
            context: context,
            builder: (_) => BlocProvider.value(
              value: cubit,
              child: const PriceRuleCustomerPickDialog(),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final dialog = find.byKey(const Key('price_rule_customer_pick_dialog'));
      expect(dialog, findsOneWidget);
      final rect = tester.getRect(dialog);
      expect(rect.width, closeTo(720, 1));
      expect(rect.height, lessThanOrEqualTo(0.8 * 800));

      expect(find.text('Khách hàng'), findsNWidgets(2)); // header + c3 role pill
      expect(find.text('Liên hệ'), findsOneWidget);
      expect(find.text('Vai trò'), findsOneWidget);
      expect(find.text('KH & NCC'), findsOneWidget);
      expect(find.text('muahang@anphatvet.vn'), findsOneWidget);

      await cubit.close();
    });

    testWidgets('customer dialog: selected and tap', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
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
            picked = await showDialog<PartnerListItemDto>(
              context: context,
              builder: (_) => BlocProvider.value(
                value: cubit,
                child: const PriceRuleCustomerPickDialog(selectedId: 'c1'),
              ),
            );
          },
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final c1Row = find.byKey(const ValueKey('price_rule_pick_customer_c1'));
      final material = tester.widget<Material>(
        find.descendant(of: c1Row, matching: find.byType(Material)).first,
      );
      final colors = tester.element(c1Row).vColors;
      expect(material.color, colors.surfaceBrand);
      final nameText = tester.widget<Text>(
        find.descendant(
          of: c1Row,
          matching: find.text('Công ty TNHH Thú y An Phát'),
        ),
      );
      expect(nameText.style?.color, colors.textBrand);
      expect(
        find.descendant(of: c1Row, matching: find.byType(VIcon)),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('price_rule_pick_customer_c3')));
      await tester.pumpAndSettle();
      expect(picked?.partnerId, 'c3');

      await cubit.close();
    });

    testWidgets('product dialog: base price and unit', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final repo = FakeCustomerPriceRuleRepository(productOptions: _products);
      final cubit = PriceRuleProductPickCubit(
        repository: repo,
        debounce: Duration.zero,
      )..load();

      await tester.pumpWidget(
        _hostApp(
          onOpen: (context) => showDialog<PriceRuleProductOption>(
            context: context,
            builder: (_) => BlocProvider.value(
              value: cubit,
              child: const PriceRuleProductPickDialog(),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final header = tester.widget<Text>(find.text('Giá hiện tại'));
      expect(header.textAlign, TextAlign.right);

      expect(find.text('115.741đ'), findsOneWidget);
      expect(find.text('Hộp'), findsOneWidget);
      expect(find.text('Lọ'), findsOneWidget);
      expect(find.text('—'), findsNWidgets(3)); // sp3 price, sp5 price + base unit

      await cubit.close();
    });

    testWidgets('unit dialog: no search, subtitle', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final repo = FakeCustomerPriceRuleRepository(productOptions: _products);
      final cubit = PriceRuleProductPickCubit(
        repository: repo,
        productId: 'sp1',
        debounce: Duration.zero,
      )..load();

      await tester.pumpWidget(
        _hostApp(
          onOpen: (context) => showDialog<PriceRuleUnitOption>(
            context: context,
            builder: (_) => BlocProvider.value(
              value: cubit,
              child: const PriceRuleUnitPickDialog(
                productName: 'Amoxicillin 500mg',
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('input_price_rule_pick_search')), findsNothing);
      expect(find.text('Amoxicillin 500mg'), findsOneWidget);
      expect(find.text('115.741đ'), findsOneWidget);
      expect(find.text('90.741đ'), findsOneWidget);
      expect(find.text('Đơn vị cơ bản'), findsOneWidget);
      expect(find.text('4.000đ'), findsOneWidget);
      expect(find.text('2.200.000đ'), findsOneWidget);
      expect(find.text('—'), findsNWidgets(2)); // Viên list null + Thùng floor hidden

      await cubit.close();
    });

    testWidgets('unit dialog: empty', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final repo = FakeCustomerPriceRuleRepository(productOptions: _products);
      final cubit = PriceRuleProductPickCubit(
        repository: repo,
        productId: 'sp5',
        debounce: Duration.zero,
      )..load();

      await tester.pumpWidget(
        _hostApp(
          onOpen: (context) => showDialog<PriceRuleUnitOption>(
            context: context,
            builder: (_) => BlocProvider.value(
              value: cubit,
              child: const PriceRuleUnitPickDialog(
                productName: 'Men tiêu hoá Bio-Pet',
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Chưa có đơn vị bán'), findsOneWidget);
      expect(
        find.text('Sản phẩm này chưa được cấu hình đơn vị bán.'),
        findsOneWidget,
      );
      expect(find.text('Đơn vị bán'), findsNothing);

      await cubit.close();
    });

    testWidgets('states replace table', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final completer = Completer<List<PriceRuleProductOption>>();
      final repo = FakeCustomerPriceRuleRepository(productOptions: _products)
        ..productOptionsResolver = ({keyword, productId, limit = 30}) =>
            completer.future;
      final cubit = PriceRuleProductPickCubit(
        repository: repo,
        debounce: Duration.zero,
      )..load();

      await tester.pumpWidget(
        _hostApp(
          onOpen: (context) => showDialog<PriceRuleProductOption>(
            context: context,
            builder: (_) => BlocProvider.value(
              value: cubit,
              child: const PriceRuleProductPickDialog(),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const Key('price_rule_pick_skeleton')), findsOneWidget);
      expect(find.text('Giá hiện tại'), findsOneWidget);

      completer.completeError(const AppException('SYSTEM_ERROR'));
      await tester.pumpAndSettle();

      expect(find.text('Đã xảy ra lỗi'), findsOneWidget);
      expect(find.text('Không tải được danh sách sản phẩm.'), findsOneWidget);
      expect(find.byKey(const Key('btn_price_rule_pick_retry')), findsOneWidget);
      expect(find.text('Giá hiện tại'), findsNothing);

      await cubit.close();
    });

    testWidgets('close, esc, scrim return null', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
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
      PartnerListItemDto? result = _customers.first;

      await tester.pumpWidget(
        _hostApp(
          onOpen: (context) async {
            final cubit = PriceRuleCustomerPickCubit(
              repository: partnerRepo,
              debounce: Duration.zero,
            )..load();
            result = await showDialog<PartnerListItemDto>(
              context: context,
              builder: (_) => BlocProvider(
                create: (_) => cubit,
                child: const PriceRuleCustomerPickDialog(),
              ),
            );
          },
        ),
      );

      // 1) Close button
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(
        find
            .descendant(
              of: find.byType(PricingDialogFrame),
              matching: find.byType(InkWell),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(result, isNull);

      // 2) Esc
      result = _customers.first;
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(result, isNull);

      // 3) Scrim
      result = _customers.first;
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(result, isNull);
    });

    testWidgets('double tap pops once', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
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
          onOpen: (context) => showDialog<PartnerListItemDto>(
            context: context,
            builder: (_) => BlocProvider.value(
              value: cubit,
              child: const PriceRuleCustomerPickDialog(),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final row = find.byKey(const ValueKey('price_rule_pick_customer_c3'));
      await tester.tap(row);
      await tester.pump(Duration.zero);
      await tester.tap(row, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(observer.popCount, 1);
      expect(find.text('form'), findsOneWidget);

      await cubit.close();
    });

    testWidgets('fits 840 x 600 and text 1.3', (tester) async {
      tester.view.physicalSize = const Size(840, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final repo = FakeCustomerPriceRuleRepository(productOptions: _products);
      final cubit = PriceRuleProductPickCubit(
        repository: repo,
        debounce: Duration.zero,
      )..load();

      await tester.pumpWidget(
        _hostApp(
          size: const Size(840, 600),
          textScale: 1.3,
          onOpen: (context) => showDialog<PriceRuleProductOption>(
            context: context,
            builder: (_) => BlocProvider.value(
              value: cubit,
              child: const PriceRuleProductPickDialog(),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final longName = tester.widget<Text>(
        find.text('Dầu tắm trị ve rận cho chó mèo 250ml'),
      );
      expect(longName.maxLines, 1);
      expect(longName.overflow, TextOverflow.ellipsis);

      await cubit.close();
    });
  });
}
