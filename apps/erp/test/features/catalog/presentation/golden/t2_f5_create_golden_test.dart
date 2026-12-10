// T2-F5 Task 6 — golden SP-03 + Thêm ảnh sản phẩm (docs/refactor/plans/T2/img/T2-F5).
// Cập nhật: flutter test test/features/catalog/presentation/golden/t2_f5_create_golden_test.dart --update-goldens
import 'dart:async';
import 'dart:typed_data';

import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/data/product_repository.dart';
import 'package:erp/features/catalog/presentation.dart';
import 'package:erp/features/catalog/presentation/models/product_image_draft.dart';
import 'package:erp/features/catalog/presentation/pages/product_guided_create_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../receivable/presentation/receivable_test_harness.dart' show loadInterFont, repoRoot;
import '../../support/catalog_test_registry.dart';
import '../../support/fake_catalog_backend.dart';
import '../../support/fake_catalog_repositories.dart';
import '../../support/fake_catalog_scenario.dart';

final _png1x1 = Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

const _cfGroups = [
  CustomFieldGroupConfigDto(
    groupId: 'g1',
    name: 'Thông tin dược',
    sortOrder: 0,
    status: CustomFieldConfigStatus.active,
    fieldCount: 2,
    requiredFieldCount: 1,
    fields: [
      CustomFieldDefinitionDto(
        fieldId: 'f1',
        groupId: 'g1',
        name: 'Dạng bào chế',
        fieldType: CustomFieldType.singleSelect,
        isRequired: true,
        options: [
          CustomFieldSelectOptionDto(optionId: 'o1', label: 'Viên nén', sortOrder: 0),
          CustomFieldSelectOptionDto(optionId: 'o2', label: 'Siro', sortOrder: 1),
        ],
        sortOrder: 0,
        status: CustomFieldConfigStatus.active,
      ),
      CustomFieldDefinitionDto(
        fieldId: 'f2',
        groupId: 'g1',
        name: 'Hàm lượng (mg)',
        fieldType: CustomFieldType.number,
        isRequired: false,
        sortOrder: 1,
        status: CustomFieldConfigStatus.active,
      ),
    ],
  ),
];

class _SlowCreateRepo extends FakeProductRepository {
  _SlowCreateRepo() : super(backend: FakeCatalogBackend(scenario: FakeCatalogScenario.guidedCreateOk));

  @override
  Future<CreateGuidedProductResult> createGuided(CreateGuidedProductInput input) =>
      Completer<CreateGuidedProductResult>().future;
}

Future<void> _captureCreate(
  WidgetTester tester, {
  required String name,
  required int width,
  ProductRepository? repo,
  Future<void> Function(ProductGuidedCreateCubit cubit)? setup,
}) async {
  final height = width >= 840 ? 800 : 844;
  tester.view.physicalSize = Size(width.toDouble(), height.toDouble());
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  debugDisableShadows = false;

  final getIt = GetIt.instance;
  registerFakeCatalog(getIt, scenario: FakeCatalogScenario.guidedCreateOk);
  if (repo != null) {
    getIt.unregister<ProductRepository>();
    getIt.registerSingleton<ProductRepository>(repo);
  }

  final router = GoRouter(
    initialLocation: '/products/items/new',
    routes: [
      GoRoute(
        path: '/products/items/new',
        builder: (_, _) => const ProductGuidedCreatePage(),
      ),
      GoRoute(
        path: '/products/items',
        builder: (_, _) => const Scaffold(body: Text('items')),
      ),
    ],
  );

  await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  await tester.pumpAndSettle();

  final cubit = BlocProvider.of<ProductGuidedCreateCubit>(
    tester.element(find.byKey(const Key('wgt_e02_u01_fr01_01'))),
  );
  cubit.emit(
    cubit.state.copyWith(
      customFieldGroups: _cfGroups,
      tenantUnits: const [
        TenantMeasurementUnitDto(id: 'u1', name: 'hộp', isActive: true),
        TenantMeasurementUnitDto(id: 'u2', name: 'viên', isActive: true),
      ],
      storePriceRuleName: 'Khung giá mặc định',
      storeRuleListMarkupRatio: 0.28,
      storeRuleFloorMarkupRatio: 0.14,
      clearStorePriceRuleUnavailable: true,
      isStorePriceRuleLoading: false,
    ),
  );
  await tester.pump();

  if (setup != null) {
    await setup(cubit);
    await tester.pump();
  }

  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('${repoRoot()}/docs/refactor/plans/T2/img/T2-F5/flutter-$name-$width.png'),
  );
  await tester.pump(const Duration(seconds: 10));
  debugDisableShadows = true;
}

Future<void> _captureImageAdd(WidgetTester tester, int width) async {
  final height = width >= 840 ? 800 : 844;
  tester.view.physicalSize = Size(width.toDouble(), height.toDouble());
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  debugDisableShadows = false;

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => ProductImageAddSheet.show(context, acceptsDrop: true),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();

  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile(
      '${repoRoot()}/docs/refactor/plans/T2/img/T2-F5/flutter-image-add__default-$width.png',
    ),
  );
  debugDisableShadows = true;
}

void main() {
  setUpAll(() async {
    await loadInterFont();
  });
  tearDown(() async => GetIt.instance.reset());

  for (final width in [390, 1280]) {
    testWidgets('create__new $width', (tester) => _captureCreate(tester, name: 'create__new', width: width));

    testWidgets(
      'create__filled $width',
      (tester) => _captureCreate(
        tester,
        name: 'create__filled',
        width: width,
        setup: (c) async {
          c
            ..updateName('Amoxicillin 500mg')
            ..updateTradeName('Amoxi-Vet 500')
            ..updateSku('AMX500')
            ..updateBarcode('8936012345678')
            ..setTrackingMode(ProductTrackingMode.lot);
        },
      ),
    );

    testWidgets(
      'create__name-error $width',
      (tester) => _captureCreate(
        tester,
        name: 'create__name-error',
        width: width,
        setup: (c) async {
          c.updateTradeName('Amoxi-Vet 500');
          await c.submit();
        },
      ),
    );

    testWidgets(
      'create__duplicate $width',
      (tester) => _captureCreate(
        tester,
        name: 'create__duplicate',
        width: width,
        setup: (c) async {
          c.emit(
            c.state.copyWith(
              name: 'Amoxicillin 500mg',
              sku: 'AMX500',
              skuError: 'SKU "AMX500" đã được sử dụng',
              duplicateProductId: 'p-dup',
              duplicateProductName: 'Amoxicillin 500mg (hộp 10 vỉ)',
            ),
          );
        },
      ),
    );

    testWidgets(
      'create__images-empty $width',
      (tester) => _captureCreate(
        tester,
        name: 'create__images-empty',
        width: width,
        setup: (c) async => c.setStep(1),
      ),
    );

    testWidgets(
      'create__images $width',
      (tester) => _captureCreate(
        tester,
        name: 'create__images',
        width: width,
        setup: (c) async {
          c.emit(
            c.state.copyWith(
              activeStepIndex: 1,
              imageDrafts: [
                ProductImageDraft(
                  localPath: 'a.png',
                  previewBytes: _png1x1,
                  status: ProductImageUploadStatus.uploaded,
                ),
                ProductImageDraft(
                  localPath: 'b.png',
                  previewBytes: _png1x1,
                  status: ProductImageUploadStatus.failed,
                  errorMessage: 'Lỗi tải',
                ),
              ],
            ),
          );
        },
      ),
    );

    testWidgets(
      'create__unit $width',
      (tester) => _captureCreate(
        tester,
        name: 'create__unit',
        width: width,
        setup: (c) async => c.setStep(2),
      ),
    );

    testWidgets(
      'create__cost-no-unit $width',
      (tester) => _captureCreate(
        tester,
        name: 'create__cost-no-unit',
        width: width,
        setup: (c) async => c.setStep(3),
      ),
    );

    testWidgets(
      'create__cost $width',
      (tester) => _captureCreate(
        tester,
        name: 'create__cost',
        width: width,
        setup: (c) async {
          c
            ..updateName('Amoxicillin 500mg')
            ..updateBaseUnit('hộp')
            ..updateBaseCost('80,000')
            ..setStep(3);
        },
      ),
    );

    testWidgets(
      'create__price-store $width',
      (tester) => _captureCreate(
        tester,
        name: 'create__price-store',
        width: width,
        setup: (c) async {
          c
            ..updateName('Amoxicillin 500mg')
            ..updateBaseUnit('hộp')
            ..updateBaseCost('80,000')
            ..setStep(4);
        },
      ),
    );

    testWidgets(
      'create__price-store-missing $width',
      (tester) => _captureCreate(
        tester,
        name: 'create__price-store-missing',
        width: width,
        setup: (c) async {
          c.emit(
            c.state.copyWith(
              name: 'Amoxicillin 500mg',
              baseUnit: 'hộp',
              baseCost: '80,000',
              activeStepIndex: 4,
              clearStorePriceRule: true,
              storePriceRuleUnavailableReason:
                  'Chưa cấu hình khung giá cửa hàng. Vui lòng thiết lập trong Cài đặt sản phẩm.',
            ),
          );
        },
      ),
    );

    testWidgets(
      'create__price-custom $width',
      (tester) => _captureCreate(
        tester,
        name: 'create__price-custom',
        width: width,
        setup: (c) async {
          c
            ..updateName('Amoxicillin 500mg')
            ..updateBaseUnit('hộp')
            ..updateBaseCost('80,000')
            ..updatePricingMethod('customAuto')
            ..updateCustomAutoMarkup('35')
            ..updateCustomAutoFloorMarkup('12.5')
            ..setStep(4);
        },
      ),
    );

    testWidgets(
      'create__price-manual $width',
      (tester) => _captureCreate(
        tester,
        name: 'create__price-manual',
        width: width,
        setup: (c) async {
          c
            ..updateName('Amoxicillin 500mg')
            ..updateBaseUnit('hộp')
            ..updateBaseCost('80,000')
            ..updatePricingMethod('manual')
            ..updateManualListPrice('120,000')
            ..updateManualFloorPrice('100,000')
            ..setStep(4);
        },
      ),
    );

    testWidgets(
      'create__custom-fields $width',
      (tester) => _captureCreate(
        tester,
        name: 'create__custom-fields',
        width: width,
        setup: (c) async {
          c
            ..updateName('Amoxicillin 500mg')
            ..updateCustomFieldValue(const ProductCustomFieldValueInput(fieldId: 'f1', optionId: 'o1'))
            ..updateCustomFieldValue(const ProductCustomFieldValueInput(fieldId: 'f2', numberValue: 500))
            ..setStep(5);
        },
      ),
    );

    testWidgets(
      'create__note $width',
      (tester) => _captureCreate(
        tester,
        name: 'create__note',
        width: width,
        setup: (c) async {
          c
            ..updateName('Amoxicillin 500mg')
            ..updateNote('Hàng nhập từ NCC Thú y Sài Gòn.')
            ..setStep(6);
        },
      ),
    );

    testWidgets(
      'create__submitting $width',
      (tester) => _captureCreate(
        tester,
        name: 'create__submitting',
        width: width,
        repo: _SlowCreateRepo(),
        setup: (c) async {
          c
            ..updateName('Amoxicillin 500mg')
            ..setStep(6);
          unawaited(c.submit());
        },
      ),
    );

    testWidgets('image-add__default $width', (tester) => _captureImageAdd(tester, width));
  }

  testWidgets('create__new 900', (tester) => _captureCreate(tester, name: 'create__new', width: 900));
  testWidgets(
    'create__price-store 900',
    (tester) => _captureCreate(
      tester,
      name: 'create__price-store',
      width: 900,
      setup: (c) async {
        c
          ..updateName('Amoxicillin 500mg')
          ..updateBaseUnit('hộp')
          ..updateBaseCost('80,000')
          ..setStep(4);
      },
    ),
  );
  testWidgets('image-add__default 900', (tester) => _captureImageAdd(tester, 900));
}
