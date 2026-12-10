import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:erp/features/catalog/presentation/routing/product_subroute_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/data/product_price_repository.dart';
import 'package:erp/features/catalog/presentation/models/product_list_item_model.dart';
import 'package:erp/features/catalog/presentation/models/product_readiness_status.dart';
import 'package:erp/features/catalog/presentation/pages/product_manual_base_price_page.dart';

import '../../support/catalog_test_registry.dart';
import '../../support/recording_catalog_repositories.dart';

void main() {
  final getIt = GetIt.instance;

  setUp(() async {
    await getIt.reset();
  });

  testWidgets('b1_manual_base_price_save_sends_amount', (tester) async {
    final backend = registerFakeCatalog(getIt);
    final recordingRepo = RecordingPriceRepository(backend: backend);
    getIt.unregister<ProductPriceRepository>();
    getIt.registerSingleton<ProductPriceRepository>(recordingRepo);

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: ElevatedButton(
              onPressed: () => context.push('/mbp'),
              child: const Text('Open'),
            ),
          ),
        ),
        GoRoute(
          path: '/mbp',
          builder: (context, state) => const ProductManualBasePricePage(
            product: ProductListItemModel(
              id: 'p1',
              name: 'Thuốc A',
              businessStatus: ProductBusinessStatus.active,
              readinessStatus: ProductReadinessStatus.needsReview,
              baseUnit: 'Lọ',
            ),
            basePriceCard: ProductBasePriceCardDto(
              mode: BasePriceMode.manual,
              sourceLabel: 'Nhập thủ công',
              baseUnitName: 'Lọ',
            ),
          ),
        ),
      ],
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byType(ProductManualBasePricePage), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('input_base_price_amount')),
      '45000',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_manual_base_price_save')));
    await tester.pumpAndSettle();

    expect(recordingRepo.setManualBasePriceArgs.length, 1);
    final arg = recordingRepo.setManualBasePriceArgs.single;
    expect(arg.productId, 'p1');
    expect(arg.basePrice, 45000.0);
    expect(arg.currency, 'VND');

    expect(find.byType(ProductManualBasePricePage), findsNothing);
  });

  testWidgets('g3_title_is_gia_co_so', (tester) async {
    final backend = registerFakeCatalog(getIt);
    final recordingRepo = RecordingPriceRepository(backend: backend);
    getIt.unregister<ProductPriceRepository>();
    getIt.registerSingleton<ProductPriceRepository>(recordingRepo);

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: ElevatedButton(
              onPressed: () => context.push('/mbp'),
              child: const Text('Open'),
            ),
          ),
        ),
        GoRoute(
          path: '/mbp',
          builder: (context, state) => const ProductManualBasePricePage(
            product: ProductListItemModel(
              id: 'p1',
              name: 'Thuốc A',
              businessStatus: ProductBusinessStatus.active,
              readinessStatus: ProductReadinessStatus.needsReview,
              baseUnit: 'Lọ',
            ),
            basePriceCard: ProductBasePriceCardDto(
              mode: BasePriceMode.manual,
              sourceLabel: 'Nhập thủ công',
              baseUnitName: 'Lọ',
            ),
          ),
        ),
      ],
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Giá cơ sở'), findsOneWidget);
    expect(find.textContaining('Giá vốn'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('input_base_price_amount')),
      '45000',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_manual_base_price_save')));
    await tester.pumpAndSettle();

    expect(find.text('Đã lưu giá cơ sở'), findsOneWidget);
  });

  testWidgets('g4_no_note_field', (tester) async {
    registerFakeCatalog(getIt);
    final router = GoRouter(
      initialLocation: '/mbp',
      routes: [
        GoRoute(
          path: '/mbp',
          builder: (context, state) => const ProductManualBasePricePage(
            product: ProductListItemModel(
              id: 'p1',
              name: 'Thuốc A',
              businessStatus: ProductBusinessStatus.active,
              readinessStatus: ProductReadinessStatus.needsReview,
              baseUnit: 'Lọ',
            ),
            basePriceCard: ProductBasePriceCardDto(
              mode: BasePriceMode.manual,
              sourceLabel: 'Nhập thủ công',
              baseUnitName: 'Lọ',
            ),
          ),
        ),
      ],
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.text('Ghi chú'), findsNothing);
  });

  // ---- T2-F4 Task 4: hai khuôn (hộp thoại web / trang iPhone) --------------------------------
  for (final dialog in [true, false]) {
    final tag = dialog ? 'web' : 'narrow';

    Future<void> pumpPage(
      WidgetTester tester, {
      String? baseUnit = 'hộp',
      double? amount = 80000,
    }) async {
      registerFakeCatalog(getIt);
      tester.view.physicalSize = Size(dialog ? 1280 : 390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProductSubrouteScope(
              isDialog: dialog,
              maxWidth: 600,
              child: ProductManualBasePricePage(
                product: ProductListItemModel(
                  id: 'p1',
                  name: 'Thuốc A',
                  businessStatus: ProductBusinessStatus.active,
                  readinessStatus: ProductReadinessStatus.needsReview,
                  baseUnit: baseUnit,
                ),
                basePriceCard: ProductBasePriceCardDto(
                  mode: BasePriceMode.manual,
                  sourceLabel: 'Nhập thủ công',
                  baseUnitName: baseUnit,
                  amount: amount,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('labels_$tag', (tester) async {
      await pumpPage(tester);
      expect(find.byKey(const Key('wgt_e06_u01_fr01_01')), findsOneWidget);
      expect(find.text('80,000 đ'), findsOneWidget);
      expect(find.text('Giá cơ sở luôn gắn với đơn vị cơ sở của sản phẩm (hộp).'), findsOneWidget);
      if (dialog) {
        expect(find.text('Giá cơ sở hiện tại'), findsOneWidget);
        expect(find.text('Giá cơ sở mới (đ / 1 hộp)'), findsOneWidget);
      } else {
        expect(find.text('Giá hiện tại'), findsOneWidget);
        expect(find.text('Giá mới'), findsOneWidget);
        expect(find.text('Thay đổi'), findsOneWidget);
        expect(find.text('đ / hộp'), findsOneWidget);
      }
    });

    testWidgets('change_row_updates_$tag', (tester) async {
      await pumpPage(tester);
      await tester.enterText(find.byKey(const Key('input_base_price_amount')), '85000');
      await tester.pump();
      if (dialog) {
        expect(find.text('Thay đổi'), findsNothing);
      } else {
        expect(find.text('+5,000 đ (+6,3%)'), findsOneWidget);
      }
    });

    testWidgets('save_disabled_until_change_$tag', (tester) async {
      await pumpPage(tester);
      VButton save() =>
          tester.widget<VButton>(find.byKey(const Key('btn_manual_base_price_save')));
      expect(save().onPressed, isNull);
      await tester.enterText(find.byKey(const Key('input_base_price_amount')), '85000');
      await tester.pump();
      expect(save().onPressed, isNotNull);
    });

    testWidgets('no_unit_dashed_$tag', (tester) async {
      await pumpPage(tester, baseUnit: null, amount: null);
      expect(find.textContaining('Cần thiết lập', findRichText: true), findsOneWidget);
      expect(find.byKey(const Key('input_base_price_amount')), findsNothing);
      final save = tester.widget<VButton>(find.byKey(const Key('btn_manual_base_price_save')));
      expect(save.onPressed, isNull);
    });
  }

  testWidgets('text scale 2 at 320 no overflow', (tester) async {
    registerFakeCatalog(getIt);
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(320, 700), textScaler: TextScaler.linear(2)),
          child: const ProductManualBasePricePage(
            product: ProductListItemModel(
              id: 'p1',
              name: 'Thuốc A',
              businessStatus: ProductBusinessStatus.active,
              readinessStatus: ProductReadinessStatus.needsReview,
              baseUnit: 'hộp',
            ),
            basePriceCard: ProductBasePriceCardDto(
              mode: BasePriceMode.manual,
              sourceLabel: 'Nhập thủ công',
              baseUnitName: 'hộp',
              amount: 80000,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
