import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/data/product_repository.dart';
import 'package:erp/features/catalog/presentation.dart';
import 'package:erp/features/catalog/presentation/pages/product_control_center_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_guided_create_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../support/catalog_test_registry.dart';
import '../../support/fake_catalog_repositories.dart';
import '../../support/fake_catalog_scenario.dart';

final class _RecordingProductRepository extends FakeProductRepository {
  _RecordingProductRepository({
    required super.backend,
    this.onCheckDuplicateCodes,
  });

  CreateGuidedProductInput? guidedCreateCommand;
  final Future<List<ProductDuplicateMatchDto>> Function(String? sku, String? barcode)?
      onCheckDuplicateCodes;

  @override
  Future<List<ProductDuplicateMatchDto>> checkDuplicateCodes({
    String? sku,
    String? barcode,
    String? excludeProductId,
  }) {
    if (onCheckDuplicateCodes != null) {
      return onCheckDuplicateCodes!(sku, barcode);
    }
    return super.checkDuplicateCodes(
      sku: sku,
      barcode: barcode,
      excludeProductId: excludeProductId,
    );
  }

  @override
  Future<CreateGuidedProductResult> createGuided(CreateGuidedProductInput input) {
    guidedCreateCommand = input;
    return super.createGuided(input);
  }
}

void main() {
  final getIt = GetIt.instance;

  setUp(() async {
    await getIt.reset();
  });

  tearDown(() async {
    await getIt.reset();
  });

  Widget buildTestableWidget({
    String scenario = FakeCatalogScenario.guidedCreateOk,
    ProductRepository? repository,
  }) {
    registerFakeCatalog(getIt, scenario: scenario);
    if (repository != null) {
      getIt.unregister<ProductRepository>();
      getIt.registerSingleton<ProductRepository>(repository);
    }

    final router = GoRouter(
      initialLocation: '/products/items/new',
      routes: [
        GoRoute(
          path: '/products/items',
          builder: (context, state) => const Scaffold(body: Text('products-items-list')),
        ),
        GoRoute(
          path: '/products',
          builder: (context, state) => const Scaffold(body: Text('products-root')),
          routes: [
            GoRoute(
              path: 'items/new',
              builder: (context, state) => const ProductGuidedCreatePage(),
            ),
            GoRoute(
              path: 'items/:productId',
              builder: (context, state) {
                final productId = state.pathParameters['productId']!;
                final initial = state.extra is ProductListItemModel
                    ? state.extra as ProductListItemModel
                    : (state.extra is ProductControlCenterRouteArgs
                        ? (state.extra as ProductControlCenterRouteArgs).product
                        : null);
                return ProductControlCenterPage(
                  productId: productId,
                  initialProduct: initial,
                );
              },
            ),
            GoRoute(
              path: 'items/:productId/view',
              builder: (context, state) {
                final productId = state.pathParameters['productId']!;
                final initial = state.extra is ProductListItemModel
                    ? state.extra as ProductListItemModel
                    : (state.extra is ProductControlCenterRouteArgs
                        ? (state.extra as ProductControlCenterRouteArgs).product
                        : null);
                return ProductControlCenterPage(
                  productId: productId,
                  initialProduct: initial,
                );
              },
            ),
          ],
        ),
      ],
    );

    return MaterialApp.router(routerConfig: router);
  }

  Future<void> enterGuidedName(WidgetTester tester, String value) async {
    await tester.enterText(find.byKey(const Key('input_guided_name')), value);
    await tester.pump();
  }

  Future<void> enterGuidedSku(WidgetTester tester, String value) async {
    await tester.enterText(find.byKey(const Key('input_guided_sku')), value);
    await tester.pump();
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('btn_guided_save')));
    await tester.pumpAndSettle();
  }

  testWidgets('wgt_e02_u01_fr01_01: guided create page renders', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_e02_u01_fr01_01')), findsOneWidget);
    expect(find.text('Tạo nhanh sản phẩm'), findsOneWidget);
    expect(find.byKey(const Key('btn_guided_save')), findsOneWidget);
  });

  testWidgets('wgt_e02_u01_fr01_01: successful create navigates to PCC', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(scenario: FakeCatalogScenario.guidedCreateOk),
    );
    await tester.pumpAndSettle();

    await enterGuidedName(tester, 'Amoxicillin 500mg');
    await tapSave(tester);

    // Success pops back to parent list route (canPop stack).
    expect(find.text('products-root'), findsOneWidget);
  });

  testWidgets('guided create preserves custom price band configuration', (tester) async {
    final backend = registerFakeCatalog(getIt);
    final recordingRepo = _RecordingProductRepository(backend: backend);
    await tester.pumpWidget(
      buildTestableWidget(repository: recordingRepo),
    );
    await tester.pumpAndSettle();

    final pageContext = tester.element(find.byKey(const Key('wgt_e02_u01_fr01_01')));
    final cubit = BlocProvider.of<ProductGuidedCreateCubit>(pageContext);
    cubit
      ..updateName('Thuốc cấu hình riêng')
      ..updateBaseUnit('Lọ')
      ..updateBaseCost('50000')
      ..updatePricingMethod('customAuto')
      ..updateCustomAutoMarkup('30')
      ..updateCustomAutoFloorMarkup('10')
      ..confirmPriceBandStep();
    await tester.pump();

    await cubit.submit();
    await tester.pumpAndSettle();

    final command = recordingRepo.guidedCreateCommand;
    expect(command, isNotNull);
    expect(command!.priceBandSourceType, PriceBandSourceType.customConfig);
    expect(command.listMarkupRatio, 0.3);
    expect(command.floorMarkupRatio, 0.1);
  });

  testWidgets('t93_sp03_manual_price_band_submits', (tester) async {
    final backend = registerFakeCatalog(getIt);
    final recordingRepo = _RecordingProductRepository(backend: backend);
    await tester.pumpWidget(
      buildTestableWidget(repository: recordingRepo),
    );
    await tester.pumpAndSettle();

    final pageContext = tester.element(find.byKey(const Key('wgt_e02_u01_fr01_01')));
    final cubit = BlocProvider.of<ProductGuidedCreateCubit>(pageContext);
    cubit
      ..updateName('Thuốc giá thủ công')
      ..updateBaseUnit('Lọ')
      ..updateBaseCost('50000')
      ..updatePricingMethod('manual')
      ..updateManualListPrice('80000')
      ..updateManualFloorPrice('60000')
      ..confirmPriceBandStep();
    await tester.pump();

    await cubit.submit();
    await tester.pumpAndSettle();

    final command = recordingRepo.guidedCreateCommand;
    expect(command, isNotNull);
    expect(command!.priceBandSourceType, PriceBandSourceType.manual);
    expect(command.useStorePriceRule, isFalse);
    expect(command.listBeforeVat, 80000);
    expect(command.floorBeforeVat, 60000);
  });

  testWidgets('saving without opening price step defaults to store rule', (tester) async {
    final backend = registerFakeCatalog(getIt);
    final recordingRepo = _RecordingProductRepository(backend: backend);
    await tester.pumpWidget(
      buildTestableWidget(repository: recordingRepo),
    );
    await tester.pumpAndSettle();

    final pageContext = tester.element(find.byKey(const Key('wgt_e02_u01_fr01_01')));
    final cubit = BlocProvider.of<ProductGuidedCreateCubit>(pageContext);
    cubit.updateName('Thuốc dùng giá cửa hàng');

    await cubit.submit();
    await tester.pumpAndSettle();

    final command = recordingRepo.guidedCreateCommand;
    expect(command, isNotNull);
    expect(command!.priceBandSourceType, PriceBandSourceType.ruleBased);
    expect(command.useStorePriceRule, isTrue);
  });

  testWidgets('saving a complete custom draft does not require pressing Next', (tester) async {
    final backend = registerFakeCatalog(getIt);
    final recordingRepo = _RecordingProductRepository(backend: backend);
    await tester.pumpWidget(
      buildTestableWidget(repository: recordingRepo),
    );
    await tester.pumpAndSettle();

    final pageContext = tester.element(find.byKey(const Key('wgt_e02_u01_fr01_01')));
    final cubit = BlocProvider.of<ProductGuidedCreateCubit>(pageContext);
    cubit
      ..updateName('Thuốc cấu hình riêng')
      ..updateBaseUnit('Lọ')
      ..updateBaseCost('50000')
      ..updatePricingMethod('customAuto')
      ..updateCustomAutoMarkup('30')
      ..updateCustomAutoFloorMarkup('10');

    await cubit.submit();
    await tester.pumpAndSettle();

    final command = recordingRepo.guidedCreateCommand;
    expect(command, isNotNull);
    expect(command!.priceBandSourceType, PriceBandSourceType.customConfig);
    expect(command.listMarkupRatio, 0.3);
    expect(command.floorMarkupRatio, 0.1);
  });

  testWidgets('incomplete custom draft blocks save and opens price step', (tester) async {
    final backend = registerFakeCatalog(getIt);
    final recordingRepo = _RecordingProductRepository(backend: backend);
    await tester.pumpWidget(
      buildTestableWidget(repository: recordingRepo),
    );
    await tester.pumpAndSettle();

    final pageContext = tester.element(find.byKey(const Key('wgt_e02_u01_fr01_01')));
    final cubit = BlocProvider.of<ProductGuidedCreateCubit>(pageContext);
    cubit
      ..updateName('Thuốc cấu hình thiếu')
      ..updateBaseUnit('Lọ')
      ..updateBaseCost('50000')
      ..updatePricingMethod('customAuto')
      ..updateCustomAutoMarkup('30');

    await cubit.submit();
    await tester.pump();

    expect(recordingRepo.guidedCreateCommand, isNull);
    expect(cubit.state.activeStepIndex, 4);
    expect(cubit.state.errorMessage, isNotNull);
  });

  testWidgets('wgt_e02_u01_fr01_01: missing name shows validation error', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(),
    );
    await tester.pumpAndSettle();

    // Enable save (requires hasAnyData) without filling required internal name.
    await tester.enterText(find.byType(TextField).at(1), 'Trade only');
    await tester.pump();

    await tester.tap(find.byKey(const Key('btn_guided_save')));
    await tester.pump();

    expect(find.text('Tên nội bộ không được bỏ trống'), findsOneWidget);
  });

  testWidgets('wgt_e02_u01_fr01_01: duplicate SKU opens existing product in PCC', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(
        scenario: FakeCatalogScenario.guidedCreateDupSku,
      ),
    );
    await tester.pumpAndSettle();

    await enterGuidedName(tester, 'Thuốc A');
    await enterGuidedSku(tester, 'SKU-001');
    await tapSave(tester);

    expect(find.byKey(const Key('btn_open_duplicate_product')), findsOneWidget);
    expect(find.textContaining('Existing Product'), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_open_duplicate_product')));
    await tester.pumpAndSettle();

    expect(find.text('Existing Product'), findsWidgets);
    expect(
      tester.widget<ProductControlCenterPage>(find.byType(ProductControlCenterPage)).productId,
      'product-existing-1',
    );
    // Fake không có sản phẩm này → P-07, không gắn nhãn trạng thái (T2-F2 Q6).
    expect(find.text('Thử lại'), findsOneWidget);
    expect(find.text('Thiếu dữ liệu'), findsNothing);
  });

  testWidgets('guided_create_no_stock_step: no stock step or field in guided create', (
    tester,
  ) async {
    final backend = registerFakeCatalog(getIt);
    final recordingRepo = _RecordingProductRepository(backend: backend);
    await tester.pumpWidget(
      buildTestableWidget(repository: recordingRepo),
    );
    await tester.pumpAndSettle();

    expect(find.text('4. Tồn kho khởi tạo'), findsNothing);
    expect(find.textContaining('Tồn kho khởi tạo'), findsNothing);
    expect(find.byKey(const Key('input_guided_basic_stock_quantity_base')), findsNothing);

    await enterGuidedName(tester, 'Sản phẩm mới không tồn kho');
    await tapSave(tester);

    expect(recordingRepo.guidedCreateCommand, isNotNull);
  });

  testWidgets('gõ giữa chữ tên không nhảy con trỏ (Q20)', (tester) async {
    await tester.pumpWidget(buildTestableWidget());
    await tester.pumpAndSettle();

    final field = tester.widget<VTextField>(find.byKey(const Key('input_guided_name')));
    final controller = field.controller!;
    controller.value = const TextEditingValue(
      text: 'Amox 500',
      selection: TextSelection.collapsed(offset: 4),
    );
    await tester.pump();
    controller.value = const TextEditingValue(
      text: 'Amoxi 500',
      selection: TextSelection.collapsed(offset: 5),
    );
    field.onChanged?.call('Amoxi 500');
    await tester.pump();

    expect(controller.text, 'Amoxi 500');
    expect(controller.selection.baseOffset, 5);
  });

  testWidgets('rời ô SKU gọi kiểm trùng (Q21)', (tester) async {
    final backend = registerFakeCatalog(getIt);
    final repo = _RecordingProductRepository(
      backend: backend,
      onCheckDuplicateCodes: (sku, _) async => [
        ProductDuplicateMatchDto(
          field: ProductDuplicateField.sku,
          matchedValue: sku ?? 'SKU-001',
          productId: 'p-dup',
          productName: 'Amoxicillin cũ',
        ),
      ],
    );
    await tester.pumpWidget(
      buildTestableWidget(repository: repo),
    );
    await tester.pumpAndSettle();

    await enterGuidedSku(tester, 'SKU-001');
    await tester.tap(find.byType(TextField).at(1)); // tap tradeName to unfocus SKU
    await tester.pumpAndSettle();

    expect(find.text('SKU "SKU-001" đã được sử dụng'), findsOneWidget);
  });

  testWidgets('ô SKU đang focus bấm ← thoát không lỗi (Q21)', (tester) async {
    await tester.pumpWidget(buildTestableWidget());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('input_guided_sku')));
    await tester.pump();
    await enterGuidedSku(tester, 'SKU-999');

    await tester.tap(find.byTooltip('Quay lại'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('đơn vị đang gõ chưa tính là đã có (Q24)', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestableWidget());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('guided_nav_2')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('input_guided_base_unit')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('input_guided_base_unit')), 'h');
    await tester.pump();

    expect(
      find.descendant(
        of: find.byKey(const Key('guided_nav_3')),
        matching: find.text('Cần đơn vị cơ sở'),
      ),
      findsOneWidget,
    );

    // Unfocus by tapping nav item 3
    await tester.tap(find.byKey(const Key('guided_nav_3')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const Key('guided_nav_3')),
        matching: find.text('Chưa nhập'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('đổi bước / mục giữ chữ ô % và ô giá (controller ở State)', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestableWidget());
    await tester.pumpAndSettle();

    final pageContext = tester.element(find.byKey(const Key('wgt_e02_u01_fr01_01')));
    final cubit = BlocProvider.of<ProductGuidedCreateCubit>(pageContext);
    cubit
      ..updateBaseUnit('Hộp')
      ..setStep(4);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thủ công'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('input_guided_manual_list_price')), '120000');
    await tester.pump();

    await tester.tap(find.byKey(const Key('btn_guided_step_prev')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_guided_step_next')));
    await tester.pumpAndSettle();

    final listField = tester.widget<VMoneyField>(
      find.byKey(const Key('input_guided_manual_list_price')),
    );
    expect(listField.controller?.text, contains('120'));
  });

  testWidgets('mở thẳng link: ← về /products/items (Q26)', (tester) async {
    registerFakeCatalog(getIt);
    final router = GoRouter(
      initialLocation: '/products/items/new',
      routes: [
        GoRoute(
          path: '/products/items/new',
          builder: (context, state) => const ProductGuidedCreatePage(),
        ),
        GoRoute(
          path: '/products/items',
          builder: (context, state) => const Scaffold(body: Text('items-list-page')),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Quay lại'));
    await tester.pumpAndSettle();

    expect(find.text('items-list-page'), findsOneWidget);
  });

  testWidgets('mở thẳng link: tạo xong về PCC (Q26)', (tester) async {
    registerFakeCatalog(getIt, scenario: FakeCatalogScenario.guidedCreateOk);
    final router = GoRouter(
      initialLocation: '/products/items/new',
      routes: [
        GoRoute(
          path: '/products/items/new',
          builder: (context, state) => const ProductGuidedCreatePage(),
        ),
        GoRoute(
          path: '/products/items/:productId',
          builder: (context, state) {
            final args = state.extra as ProductControlCenterRouteArgs?;
            return Scaffold(body: Text('PCC:${args?.product.name}'));
          },
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await enterGuidedName(tester, 'Amoxicillin 500mg');
    await tapSave(tester);

    expect(find.text('PCC:Amoxicillin 500mg'), findsOneWidget);
  });

  testWidgets('mục iPhone: thẻ giá +28% không in sai số (Q28)', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestableWidget());
    await tester.pumpAndSettle();

    final pageContext = tester.element(find.byKey(const Key('wgt_e02_u01_fr01_01')));
    final cubit = BlocProvider.of<ProductGuidedCreateCubit>(pageContext);
    cubit
      ..updateBaseUnit('Hộp')
      ..updateBaseCost('80000');
    cubit.emit(
      cubit.state.copyWith(
        storePriceRuleName: 'Khung mặc định',
        storeRuleListMarkupRatio: 0.28,
        storeRuleFloorMarkupRatio: 0.14,
        clearStorePriceRuleUnavailable: true,
        isStorePriceRuleLoading: false,
      ),
    );
    cubit.setStep(4);
    await tester.pumpAndSettle();

    expect(find.textContaining('+28%'), findsOneWidget);
    expect(find.textContaining('28.0000'), findsNothing);
  });

  testWidgets('trường bổ sung iPhone: chọn một mở sheet, chọn xong hiện chữ (Q33)', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestableWidget());
    await tester.pumpAndSettle();

    final pageContext = tester.element(find.byKey(const Key('wgt_e02_u01_fr01_01')));
    final cubit = BlocProvider.of<ProductGuidedCreateCubit>(pageContext);
    cubit.emit(
      cubit.state.copyWith(
        customFieldGroups: const [
          CustomFieldGroupConfigDto(
            groupId: 'g1',
            name: 'Thông tin dược',
            sortOrder: 0,
            status: CustomFieldConfigStatus.active,
            fieldCount: 1,
            requiredFieldCount: 0,
            fields: [
              CustomFieldDefinitionDto(
                fieldId: 'f1',
                groupId: 'g1',
                name: 'Dạng bào chế',
                fieldType: CustomFieldType.singleSelect,
                options: [
                  CustomFieldSelectOptionDto(optionId: 'o1', label: 'Viên nén', sortOrder: 0),
                  CustomFieldSelectOptionDto(optionId: 'o2', label: 'Siro', sortOrder: 1),
                ],
                sortOrder: 0,
                status: CustomFieldConfigStatus.active,
              ),
            ],
          ),
        ],
      ),
    );
    cubit.setStep(5);
    await tester.pumpAndSettle();

    await tester.tap(find.text('— Chọn —'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Viên nén'));
    await tester.pumpAndSettle();

    expect(find.text('Viên nén'), findsOneWidget);
  });

  group('iPhone Stepper Layout (390x844)', () {
    testWidgets('mở: Bước 1/7, Tiếp theo: Ảnh, hộp mẹo, chân chỉ có Tiếp', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      expect(find.textContaining('Bước 1/'), findsOneWidget);
      expect(find.textContaining('Tiếp theo: Ảnh'), findsOneWidget);
      expect(
        find.text('Chỉ cần tên nội bộ là lưu được. Các mục khác bổ sung sau cũng được.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('btn_guided_step_next')), findsOneWidget);
      expect(find.byKey(const Key('btn_guided_step_prev')), findsNothing);
      expect(find.text('Bỏ qua'), findsNothing);
    });

    testWidgets('Tiếp sang bước 2; Quay lại về bước 1, chữ đã gõ còn', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      await enterGuidedName(tester, 'Amoxicillin');
      await tester.tap(find.byKey(const Key('btn_guided_step_next')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Bước 2/'), findsOneWidget);
      await tester.tap(find.byKey(const Key('btn_guided_step_prev')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Bước 1/'), findsOneWidget);
      final nameField = tester.widget<VTextField>(find.byKey(const Key('input_guided_name')));
      expect(nameField.controller?.text, 'Amoxicillin');
    });

    testWidgets('bước cuối: Quay lại | Lưu sản phẩm, đúng một btn_guided_save', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      final pageContext = tester.element(find.byKey(const Key('wgt_e02_u01_fr01_01')));
      final cubit = BlocProvider.of<ProductGuidedCreateCubit>(pageContext);
      cubit.setStep(cubit.state.stepCount - 1);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('btn_guided_step_prev')), findsOneWidget);
      expect(find.byKey(const Key('btn_guided_save')), findsOneWidget);
      expect(find.byKey(const Key('btn_guided_save_footer')), findsOneWidget);
      expect(find.text('Lưu sản phẩm'), findsOneWidget);
    });

    testWidgets('dải tiến độ không bấm được, không có màn Các mục', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      expect(find.text('Các mục'), findsNothing);
      await tester.tap(find.textContaining('Bước 1/'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Bước 1/'), findsOneWidget);
    });

    testWidgets(
      'bước Khung giá: Giá cửa hàng chưa có khung → Tiếp tắt; chọn Thủ công → Tiếp bật (Q25)',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(buildTestableWidget());
        await tester.pumpAndSettle();

        final pageContext = tester.element(find.byKey(const Key('wgt_e02_u01_fr01_01')));
        final cubit = BlocProvider.of<ProductGuidedCreateCubit>(pageContext);
        cubit.updateBaseUnit('Hộp');
        cubit.emit(
          cubit.state.copyWith(
            clearStorePriceRule: true,
            storePriceRuleUnavailableReason: 'Chưa cấu hình khung giá cửa hàng.',
            isStorePriceRuleLoading: false,
          ),
        );
        cubit.setStep(4);
        await tester.pumpAndSettle();

        final nextBtnDisabled = tester.widget<VButton>(
          find.byKey(const Key('btn_guided_price_band_confirm')),
        );
        expect(nextBtnDisabled.onPressed, isNull);

        await tester.tap(find.text('Thủ công'));
        await tester.pumpAndSettle();

        final nextBtnEnabled = tester.widget<VButton>(
          find.byKey(const Key('btn_guided_price_band_confirm')),
        );
        expect(nextBtnEnabled.onPressed, isNotNull);
      },
    );

    testWidgets('thiếu tên bấm Lưu: về bước 1, lỗi dưới ô, toast', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      final pageContext = tester.element(find.byKey(const Key('wgt_e02_u01_fr01_01')));
      final cubit = BlocProvider.of<ProductGuidedCreateCubit>(pageContext);
      cubit
        ..updateNote('Ghi chú')
        ..setStep(cubit.state.stepCount - 1);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_guided_save')));
      await tester.pumpAndSettle();

      expect(cubit.state.activeStepIndex, 0);
      expect(find.text('Tên nội bộ không được bỏ trống'), findsOneWidget);
      expect(find.text('Vui lòng nhập tên nội bộ sản phẩm.'), findsOneWidget);
    });

    testWidgets('đơn vị gợi ý hiện trong dòng (inlineSuggestions)', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      final pageContext = tester.element(find.byKey(const Key('wgt_e02_u01_fr01_01')));
      final cubit = BlocProvider.of<ProductGuidedCreateCubit>(pageContext);
      cubit.emit(
        cubit.state.copyWith(
          tenantUnits: const [
            TenantMeasurementUnitDto(id: 'u1', name: 'Hộp', isActive: true),
          ],
          isTenantUnitsLoading: false,
        ),
      );
      cubit.setStep(2);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('input_guided_base_unit')));
      await tester.pump();

      expect(find.byKey(const Key('dropdown_tenant_measurement_unit_matches')), findsOneWidget);
      expect(find.byKey(const Key('dropdown_tenant_measurement_unit_item_u1')), findsOneWidget);
    });
  });
}
