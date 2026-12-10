import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/data/product_repository.dart';
import 'package:erp/features/catalog/logic/catalog_rules.dart';
import 'package:erp/features/catalog/logic/product_images_maintenance_cubit.dart';
import 'dart:async';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final class _MockProductRepository extends Fake implements ProductRepository {
  _MockProductRepository({
    this.onUpdateImages,
    this.onUpload,
  });

  final Future<ProductImageUploadSlotDto> Function(String fileName, String contentType)? onUpload;

  final Future<void> Function({
    required String productId,
    int? expectedVersion,
    required List<ProductImageMutationInput> images,
  })? onUpdateImages;

  @override
  Future<ProductImageUploadSlotDto> requestMaintenanceImageUpload({
    required String productId,
    required String fileName,
    required String contentType,
    required int byteSize,
  }) {
    if (onUpload != null) return onUpload!(fileName, contentType);
    throw UnimplementedError();
  }

  @override
  Future<void> updateImages({
    required String productId,
    int? expectedVersion,
    required List<ProductImageMutationInput> images,
  }) {
    if (onUpdateImages != null) {
      return onUpdateImages!(
        productId: productId,
        expectedVersion: expectedVersion,
        images: images,
      );
    }
    throw UnimplementedError();
  }
}

void main() {
  group('ProductImagesMaintenanceCubit (H7 & R1-3)', () {
    test('1. submit preserves existing imageId in ProductImageMutationInput (R1-3)', () async {
      List<ProductImageMutationInput>? capturedImages;
      final repo = _MockProductRepository(
        onUpdateImages: ({required productId, expectedVersion, required images}) async {
          capturedImages = images;
        },
      );

      final cubit = ProductImagesMaintenanceCubit(
        productRepository: repo,
        productId: 'prod-1',
        initialImages: ['storage-key-1'],
      );

      // Add image with existing imageId
      cubit.emit(
        cubit.state.copyWith(
          images: [
            const ProductImageStateItem(
              imageId: 'img-uuid-123',
              storageKey: 'storage-key-1',
              isPrimary: true,
            ),
          ],
        ),
      );

      await cubit.submit();

      expect(cubit.state.status, ProductImagesMaintenanceStatus.success);
      expect(capturedImages, isNotNull);
      expect(capturedImages!.length, 1);
      expect(capturedImages![0].imageId, 'img-uuid-123');
      expect(capturedImages![0].storageKey, 'storage-key-1');
      expect(capturedImages![0].isPrimary, isTrue);
    });

    test('2. submit fails with server validation message when saving 2 primary images', () async {
      final repo = _MockProductRepository(
        onUpdateImages: ({required productId, expectedVersion, required images}) async {
          // Throws validation error like backend check
          throw const AppException(
            AppErrorCode.validation,
            serverMessage: 'Không thể lưu nhiều hơn một ảnh chính.',
          );
        },
      );

      final cubit = ProductImagesMaintenanceCubit(
        productRepository: repo,
        productId: 'prod-1',
        initialImages: [],
      );

      cubit.addImage(storageKey: 'key-1', slotId: 'slot-1');
      cubit.addImage(storageKey: 'key-2', slotId: 'slot-2');

      await cubit.submit();

      expect(cubit.state.status, ProductImagesMaintenanceStatus.failure);
      expect(cubit.state.errorMessage, 'Không thể lưu nhiều hơn một ảnh chính.');
    });

    test('3. submit fails with generic error fallback on unknown exception', () async {
      final repo = _MockProductRepository(
        onUpdateImages: ({required productId, expectedVersion, required images}) async {
          throw Exception('Network disconnected');
        },
      );

      final cubit = ProductImagesMaintenanceCubit(
        productRepository: repo,
        productId: 'prod-1',
        initialImages: [],
      );

      await cubit.submit();

      expect(cubit.state.status, ProductImagesMaintenanceStatus.failure);
      expect(cubit.state.errorMessage, 'Đã xảy ra lỗi không xác định. Vui lòng thử lại.');
    });

    test('4. checkUpdateImages rule validates at most one primary image', () {
      expect(
        () => checkUpdateImages(
          images: [
            const ProductImageMutationInput(
              storageKey: 'key-1',
              isPrimary: true,
              sortOrder: 0,
            ),
            const ProductImageMutationInput(
              storageKey: 'key-2',
              isPrimary: true,
              sortOrder: 1,
            ),
          ],
        ),
        throwsA(isA<AppException>().having((e) => e.code, 'code', AppErrorCode.validation)),
      );
    });
  });

  group('addFiles / canSave / version (T2-F3)', () {
    final bytes = Uint8List.fromList([1, 2, 3]);
    var n = 0;
    final uploads = <String>[];

    _MockProductRepository repo({Completer<void>? gate}) => _MockProductRepository(
      onUpload: (fileName, contentType) async {
        uploads.add(contentType);
        if (gate != null) await gate.future;
        n++;
        return ProductImageUploadSlotDto(
          slotId: 'slot-$n',
          storageKey: 'key-$n',
          signedUploadUrl: 'https://upload.test/$n',
          expiresAt: DateTime(2030),
        );
      },
      onUpdateImages: ({required productId, expectedVersion, required images}) async {},
    );

    Future<T> withHttp<T>(Future<T> Function() body) => http.runWithClient(
      body,
      () => MockClient((_) async => http.Response('', 200)),
    );

    setUp(() {
      n = 0;
      uploads.clear();
    });

    ProductImagesMaintenanceCubit build({
      Completer<void>? gate,
      List<String> initial = const [],
    }) => ProductImagesMaintenanceCubit(
      productRepository: repo(gate: gate),
      productId: 'p',
      initialImages: initial,
    );

    List<String?> listen(ProductImagesMaintenanceCubit cubit) {
      final messages = <String?>[];
      cubit.stream.listen((s) {
        if (s.errorMessage != null) messages.add(s.errorMessage);
      });
      return messages;
    }

    test('add_files_filters_extension', () async {
      final cubit = build();
      final messages = listen(cubit);
      await withHttp(
        () => cubit.addFiles([
          XFile.fromData(bytes, path: '/tmp/a.jpg'),
          XFile.fromData(bytes, path: '/tmp/b.pdf'),
          XFile.fromData(bytes, path: '/tmp/c.heic'),
        ]),
      );
      await Future<void>.delayed(Duration.zero);
      expect(uploads, ['image/jpeg']);
      expect(cubit.state.images, hasLength(1));
      expect(messages, ['Chỉ nhận ảnh JPG, PNG hoặc WebP.']);
    });

    test('add_files_caps_at_8', () async {
      final cubit = build(initial: const ['a', 'b', 'c']);
      final messages = listen(cubit);
      await withHttp(
        () => cubit.addFiles([
          for (var i = 0; i < 7; i++) XFile.fromData(bytes, path: '/tmp/$i.png'),
        ]),
      );
      await Future<void>.delayed(Duration.zero);
      expect(uploads, hasLength(5));
      expect(cubit.state.images, hasLength(8));
      expect(messages, ['Chỉ được tải lên tối đa 8 ảnh.']);
    });

    test('add_files_blob_path_uses_mime_type', () async {
      final cubit = build();
      await withHttp(
        () => cubit.addFiles([XFile.fromData(bytes, mimeType: 'image/png', path: 'blob:http://x/1')]),
      );
      expect(uploads, ['image/png']);
    });

    test('add_files_png_by_name', () async {
      final cubit = build();
      await withHttp(() => cubit.addFiles([XFile.fromData(bytes, path: '/tmp/a.png')]));
      expect(uploads, ['image/png']);
    });

    test('cannot save while uploading', () async {
      final gate = Completer<void>();
      final cubit = build(gate: gate);
      final future = withHttp(() => cubit.addFiles([XFile.fromData(bytes, path: '/tmp/a.jpg')]));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(cubit.state.status, ProductImagesMaintenanceStatus.uploading);
      expect(cubit.canSave, isFalse);
      gate.complete();
      await future;
      expect(cubit.canSave, isTrue);
    });

    test('images_send_expected_version', () async {
      int? sent;
      final cubit = ProductImagesMaintenanceCubit(
        productRepository: _MockProductRepository(
          onUpdateImages: ({required productId, expectedVersion, required images}) async {
            sent = expectedVersion;
          },
        ),
        productId: 'p',
        initialImages: const [],
        expectedVersion: 5,
      );
      await cubit.submit();
      expect(sent, 5);
    });
  });
}
