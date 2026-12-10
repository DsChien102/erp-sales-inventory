import 'dart:async';
import 'dart:typed_data';

import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/logic/product_guided_create_cubit.dart';
import 'package:erp/features/catalog/logic/product_guided_create_state.dart';
import 'package:erp/features/catalog/presentation/models/product_image_draft.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import '../support/fake_catalog_backend.dart';
import '../support/fake_catalog_repositories.dart';
import '../support/fake_catalog_scenario.dart';

class _CustomProductRepository extends FakeProductRepository {
  _CustomProductRepository({
    required super.backend,
    this.onCreateGuided,
  });

  final Future<CreateGuidedProductResult> Function(CreateGuidedProductInput input)? onCreateGuided;

  @override
  Future<CreateGuidedProductResult> createGuided(CreateGuidedProductInput input) {
    if (onCreateGuided != null) {
      return onCreateGuided!(input);
    }
    return super.createGuided(input);
  }
}

class _SlowDuplicateProductRepository extends FakeProductRepository {
  _SlowDuplicateProductRepository({
    required super.backend,
    required this.completer,
  });

  final Completer<List<ProductDuplicateMatchDto>> completer;

  @override
  Future<List<ProductDuplicateMatchDto>> checkDuplicateCodes({
    String? sku,
    String? barcode,
    String? excludeProductId,
  }) {
    return completer.future;
  }
}

class _NullStorePriceRepository extends FakeProductPriceRepository {
  _NullStorePriceRepository({required super.backend});

  @override
  Future<StorePriceRuleDto?> getStorePriceRule() async => null;
}

void main() {
  group('ProductGuidedCreateCubit (H9 & R1-2)', () {
    late FakeCatalogBackend backend;
    late FakeMeasurementUnitRepository unitRepo;
    late FakeCustomFieldRepository customFieldRepo;
    late FakeProductPriceRepository priceRepo;

    setUp(() {
      backend = FakeCatalogBackend(scenario: FakeCatalogScenario.guidedCreateOk);
      unitRepo = FakeMeasurementUnitRepository(backend: backend);
      customFieldRepo = FakeCustomFieldRepository(backend: backend);
      priceRepo = FakeProductPriceRepository(backend: backend);
    });

    ProductGuidedCreateCubit buildCubit(FakeProductRepository prodRepo) {
      final cubit = ProductGuidedCreateCubit(
        productRepository: prodRepo,
        measurementUnitRepository: unitRepo,
        productPriceRepository: priceRepo,
        customFieldRepository: customFieldRepo,
      );
      // Pre-fill valid required fields to pass client validations
      cubit.updateName('Sản phẩm thử nghiệm');
      cubit.updateBaseUnit('Hộp');
      cubit.updateBaseCost('100000');
      cubit.updatePricingMethod('manual');
      cubit.updateManualListPrice('150000');
      return cubit;
    }

    test('1. duplicate SKU from server jumps to step 0 and extracts details', () async {
      final prodRepo = _CustomProductRepository(
        backend: backend,
        onCreateGuided: (input) async {
          throw const AppException(
            CatalogErrorCodes.duplicateSku,
            details: {
              'value': 'SKU-EXISTING',
              'existing_product_id': 'prod-999',
              'existing_product_name': 'Sản phẩm trùng SKU',
            },
          );
        },
      );

      final cubit = buildCubit(prodRepo);
      cubit.setStep(3); // Start at step 3

      await cubit.submit();

      expect(cubit.state.activeStepIndex, 0);
      expect(cubit.state.skuError, 'SKU "SKU-EXISTING" đã được sử dụng');
      expect(cubit.state.duplicateProductId, 'prod-999');
      expect(cubit.state.duplicateProductName, 'Sản phẩm trùng SKU');
    });

    test('2. validation error from server jumps to step 0 and shows validation errors', () async {
      final prodRepo = _CustomProductRepository(
        backend: backend,
        onCreateGuided: (input) async {
          throw const AppException(
            AppErrorCode.validation,
            serverMessage: 'Tên sản phẩm không hợp lệ từ máy chủ.',
          );
        },
      );

      final cubit = buildCubit(prodRepo);
      cubit.setStep(4);

      await cubit.submit();

      expect(cubit.state.activeStepIndex, 0);
      expect(cubit.state.showValidationErrors, isTrue);
      expect(cubit.state.status, ProductGuidedCreateStatus.error);
      expect(cubit.state.errorMessage, 'Tên sản phẩm không hợp lệ từ máy chủ.');
    });

    test('2b. known server validation message maps to TH-02 6.4 text (R2-4)', () async {
      final prodRepo = _CustomProductRepository(
        backend: backend,
        onCreateGuided: (input) async {
          throw const AppException(
            AppErrorCode.validation,
            serverMessage: 'product name is required',
          );
        },
      );

      final cubit = buildCubit(prodRepo);
      cubit.setStep(4);

      await cubit.submit();

      expect(cubit.state.activeStepIndex, 0);
      expect(cubit.state.showValidationErrors, isTrue);
      expect(cubit.state.errorMessage, 'Tên nội bộ không được bỏ trống');
    });

    test('3. permission denied or generic error does not jump to step 0', () async {
      final prodRepo = _CustomProductRepository(
        backend: backend,
        onCreateGuided: (input) async {
          throw const AppException(
            AppErrorCode.noPermission,
            serverMessage: 'Permission denied',
          );
        },
      );

      final cubit = buildCubit(prodRepo);
      cubit.setStep(3);

      await cubit.submit();

      expect(cubit.state.activeStepIndex, 3);
      expect(cubit.state.status, ProductGuidedCreateStatus.error);
      expect(cubit.state.errorMessage, contains('Bạn không có quyền thực hiện thao tác này.'));
    });

    test('4. removeImageAt shifts coverImageIndex when removing an image before cover', () {
      final prodRepo = FakeProductRepository(backend: backend);
      final cubit = ProductGuidedCreateCubit(
        productRepository: prodRepo,
        measurementUnitRepository: unitRepo,
        productPriceRepository: priceRepo,
        customFieldRepository: customFieldRepo,
      );

      // Add 3 images
      cubit.emit(
        cubit.state.copyWith(
          imageDrafts: [
            const ProductImageDraft(localPath: 'path-0', storageKey: 'key-0'),
            const ProductImageDraft(localPath: 'path-1', storageKey: 'key-1'),
            const ProductImageDraft(localPath: 'path-2', storageKey: 'key-2'),
          ],
          coverImageIndex: 2,
        ),
      );

      // Remove image at index 0 (before cover 2)
      cubit.removeImageAt(0);

      expect(cubit.state.imageDrafts.length, 2);
      expect(cubit.state.coverImageIndex, 1);
    });

    test('5. constructor loads store rule, tenant units, custom fields once (Q19)', () async {
      final prodRepo = FakeProductRepository(backend: backend);
      final cubit = ProductGuidedCreateCubit(
        productRepository: prodRepo,
        measurementUnitRepository: unitRepo,
        productPriceRepository: priceRepo,
        customFieldRepository: customFieldRepo,
      );
      await Future<void>.delayed(Duration.zero);

      expect(priceRepo.calls.where((c) => c == 'getStorePriceRule').length, 1);
      expect(unitRepo.calls.where((c) => c == 'listTenantUnits').length, 1);
      expect(customFieldRepo.calls.where((c) => c == 'listConfig').length, 1);

      cubit.setStep(5);
      await Future<void>.delayed(Duration.zero);

      expect(priceRepo.calls.where((c) => c == 'getStorePriceRule').length, 1);
      expect(cubit.state.activeStepIndex, 5);
    });

    test('setStep chỉ đặt, không gập; prevStep lùi; nextStep ở bước cuối giữ nguyên (Q13)', () async {
      final prodRepo = FakeProductRepository(backend: backend);
      final cubit = buildCubit(prodRepo);
      await Future<void>.delayed(Duration.zero);

      cubit.setStep(2);
      expect(cubit.state.activeStepIndex, 2);
      cubit.setStep(2);
      expect(cubit.state.activeStepIndex, 2);

      cubit.prevStep();
      expect(cubit.state.activeStepIndex, 1);
      cubit.prevStep();
      expect(cubit.state.activeStepIndex, 0);
      cubit.prevStep();
      expect(cubit.state.activeStepIndex, 0);

      final last = cubit.state.stepCount - 1;
      cubit.setStep(last);
      expect(cubit.state.activeStepIndex, last);
      cubit.nextStep();
      expect(cubit.state.activeStepIndex, last);
    });

    test('cùng idempotency key giữa 2 lần submit (Q22)', () async {
      final keys = <String?>[];
      var attempt = 0;
      final prodRepo = _CustomProductRepository(
        backend: backend,
        onCreateGuided: (input) async {
          keys.add(input.idempotencyKey);
          attempt++;
          if (attempt == 1) {
            throw const AppException(AppErrorCode.network, serverMessage: 'Mất mạng');
          }
          return const CreateGuidedProductResult(
            productId: 'prod-1',
            readinessSummary: ReadinessSummaryDto(
              status: ReadinessStatus.readyToSell,
              blockers: [],
            ),
          );
        },
      );

      final cubit = buildCubit(prodRepo);
      await Future<void>.delayed(Duration.zero);

      await cubit.submit();
      expect(cubit.state.status, ProductGuidedCreateStatus.error);
      await cubit.submit();
      expect(cubit.state.status, ProductGuidedCreateStatus.success);

      expect(keys.length, 2);
      expect(keys[0], isNotNull);
      expect(keys[0], keys[1]);
    });

    test('lỗi kiểm đặt activeStepIndex (Q13)', () async {
      final prodRepo = FakeProductRepository(backend: backend);
      final cubit = ProductGuidedCreateCubit(
        productRepository: prodRepo,
        measurementUnitRepository: unitRepo,
        productPriceRepository: priceRepo,
        customFieldRepository: customFieldRepo,
      );
      await Future<void>.delayed(Duration.zero);

      cubit.setStep(3);
      await cubit.submit();
      expect(cubit.state.activeStepIndex, 0);

      cubit.updateName('Amoxicillin');
      cubit.updateBaseUnit('Hộp');
      cubit.updateBaseCost('80000');
      cubit.updatePricingMethod('customAuto');
      cubit.setStep(1);
      await cubit.submit();
      expect(cubit.state.activeStepIndex, 4);
    });

    test('confirmPriceBandStep đứng lại khi có ĐVT mà khung cửa hàng chưa sẵn (Q25)', () async {
      final prodRepo = FakeProductRepository(backend: backend);
      final nullPriceRepo = _NullStorePriceRepository(backend: backend);
      final cubit = ProductGuidedCreateCubit(
        productRepository: prodRepo,
        measurementUnitRepository: unitRepo,
        productPriceRepository: nullPriceRepo,
        customFieldRepository: customFieldRepo,
      );
      await Future<void>.delayed(Duration.zero);

      cubit.updateBaseUnit('hộp');
      cubit.setStep(4);
      cubit.confirmPriceBandStep();

      expect(cubit.state.activeStepIndex, 4);
    });

    test('confirmPriceBandStep đi tiếp khi chưa có ĐVT dù khung chưa sẵn (Q25)', () async {
      final prodRepo = FakeProductRepository(backend: backend);
      final nullPriceRepo = _NullStorePriceRepository(backend: backend);
      final cubit = ProductGuidedCreateCubit(
        productRepository: prodRepo,
        measurementUnitRepository: unitRepo,
        productPriceRepository: nullPriceRepo,
        customFieldRepository: customFieldRepo,
      );
      await Future<void>.delayed(Duration.zero);

      cubit.setStep(4);
      cubit.confirmPriceBandStep();

      expect(cubit.state.activeStepIndex, 5);
    });

    test('canAdvanceFromPriceStep (Q25)', () {
      const noRule = ProductGuidedCreateState(pricingMethod: 'storeRule');
      expect(noRule.canAdvanceFromPriceStep(unitCommitted: false), isTrue);
      expect(noRule.canAdvanceFromPriceStep(unitCommitted: true), isFalse);

      const manual = ProductGuidedCreateState(pricingMethod: 'manual');
      expect(manual.canAdvanceFromPriceStep(unitCommitted: true), isTrue);

      const readyRule = ProductGuidedCreateState(
        pricingMethod: 'storeRule',
        storeRuleListMarkupRatio: 0.28,
        storeRuleFloorMarkupRatio: 0.14,
      );
      expect(readyRule.canAdvanceFromPriceStep(unitCommitted: true), isTrue);
    });

    test('checkDuplicateCodes không emit sau close (Q21)', () async {
      final completer = Completer<List<ProductDuplicateMatchDto>>();
      final slowRepo = _SlowDuplicateProductRepository(
        backend: backend,
        completer: completer,
      );
      final cubit = ProductGuidedCreateCubit(
        productRepository: slowRepo,
        measurementUnitRepository: unitRepo,
        productPriceRepository: priceRepo,
        customFieldRepository: customFieldRepo,
      );
      cubit.updateSku('AMX500');

      final future = cubit.checkDuplicateCodes();
      await cubit.close();
      completer.complete([
        const ProductDuplicateMatchDto(
          field: ProductDuplicateField.sku,
          matchedValue: 'AMX500',
          productId: 'p1',
          productName: 'Amoxicillin',
        ),
      ]);
      await future;
    });

    test('checkDuplicateCodes bỏ kết quả cũ khi SKU đã sửa trong lúc chờ (Q21)', () async {
      final completer = Completer<List<ProductDuplicateMatchDto>>();
      final slowRepo = _SlowDuplicateProductRepository(
        backend: backend,
        completer: completer,
      );
      final cubit = ProductGuidedCreateCubit(
        productRepository: slowRepo,
        measurementUnitRepository: unitRepo,
        productPriceRepository: priceRepo,
        customFieldRepository: customFieldRepo,
      );
      cubit.updateSku('AMX500');

      final future = cubit.checkDuplicateCodes();
      cubit.updateSku('AMX501');
      completer.complete([
        const ProductDuplicateMatchDto(
          field: ProductDuplicateField.sku,
          matchedValue: 'AMX500',
          productId: 'p1',
          productName: 'Amoxicillin',
        ),
      ]);
      await future;

      expect(cubit.state.skuError, isNull);
      expect(cubit.state.duplicateProductId, isNull);
      await cubit.close();
    });

    test('addDroppedImages lọc loại tệp như F3 Q8 (Q18)', () async {
      final prodRepo = FakeProductRepository(backend: backend);
      final cubit = ProductGuidedCreateCubit(
        productRepository: prodRepo,
        measurementUnitRepository: unitRepo,
        productPriceRepository: priceRepo,
        customFieldRepository: customFieldRepo,
      );
      await Future<void>.delayed(Duration.zero);

      await cubit.addDroppedImages([
        XFile.fromData(Uint8List.fromList([1, 2, 3]), name: 'a.png', mimeType: 'image/png'),
        XFile.fromData(Uint8List.fromList([4, 5, 6]), name: 'b.pdf', mimeType: 'application/pdf'),
      ]);

      expect(cubit.state.imageDrafts.length, 1);
      expect(cubit.state.status, ProductGuidedCreateStatus.error);
      expect(cubit.state.errorMessage, 'Chỉ nhận ảnh JPG, PNG hoặc WebP.');
    });

    test('addDroppedImages lấy tối đa số còn lại (Q18)', () async {
      final prodRepo = FakeProductRepository(backend: backend);
      final cubit = ProductGuidedCreateCubit(
        productRepository: prodRepo,
        measurementUnitRepository: unitRepo,
        productPriceRepository: priceRepo,
        customFieldRepository: customFieldRepo,
      );
      await Future<void>.delayed(Duration.zero);

      cubit.emit(
        cubit.state.copyWith(
          imageDrafts: List.generate(
            7,
            (i) => ProductImageDraft(localPath: 'p$i', storageKey: 'k$i'),
          ),
        ),
      );

      await cubit.addDroppedImages([
        XFile.fromData(Uint8List.fromList([1]), name: '1.png', mimeType: 'image/png'),
        XFile.fromData(Uint8List.fromList([2]), name: '2.png', mimeType: 'image/png'),
        XFile.fromData(Uint8List.fromList([3]), name: '3.png', mimeType: 'image/png'),
      ]);

      expect(cubit.state.imageDrafts.length, 8);
      expect(cubit.state.status, ProductGuidedCreateStatus.error);
      expect(cubit.state.errorMessage, 'Chỉ được tải lên tối đa 8 ảnh.');
    });

    test('submit đọc giá cơ sở bằng parseCatalogCurrencyAmount (Q31)', () async {
      CreateGuidedProductInput? captured;
      final prodRepo = _CustomProductRepository(
        backend: backend,
        onCreateGuided: (input) async {
          captured = input;
          return const CreateGuidedProductResult(
            productId: 'prod-1',
            readinessSummary: ReadinessSummaryDto(
              status: ReadinessStatus.readyToSell,
              blockers: [],
            ),
          );
        },
      );
      final cubit = buildCubit(prodRepo);
      await Future<void>.delayed(Duration.zero);

      cubit.updateBaseCost('80,000');
      await cubit.submit();

      expect(captured?.basePrice, 80000);
    });

    test('t93_sp03_uploading_image_blocks_save', () async {
      final prodRepo = FakeProductRepository(backend: backend);
      final cubit = buildCubit(prodRepo);

      cubit.emit(
        cubit.state.copyWith(
          imageDrafts: [
            const ProductImageDraft(
              localPath: '/tmp/test.png',
              status: ProductImageUploadStatus.uploading,
            ),
          ],
        ),
      );

      expect(cubit.state.isUploadingImages, isTrue);
      expect(cubit.state.canSubmit, isFalse);

      await cubit.submit();

      expect(cubit.state.status, ProductGuidedCreateStatus.error);
      expect(cubit.state.errorMessage, 'Đang tải ảnh lên, vui lòng đợi.');
    });
  });
}
