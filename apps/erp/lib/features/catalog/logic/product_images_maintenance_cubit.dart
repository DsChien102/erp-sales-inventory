import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:erp/core/bloc/safe_emit.dart';

import '../data/models.dart';
import '../data/product_repository.dart';
import '../presentation/services/product_image_display_resolver.dart';
import '../presentation/services/product_image_upload_client.dart';
import 'catalog_error_messages.dart';

enum ProductImagesMaintenanceStatus {
  initial,
  uploading,
  submitting,
  success,
  failure,
}

enum ProductImageSource {
  camera,
  gallery,
  file,
}

class ProductImageStateItem extends Equatable {
  const ProductImageStateItem({
    required this.storageKey,
    this.imageId,
    this.slotId,
    this.localPath,
    this.isPrimary = false,
  });

  final String? imageId;
  final String storageKey;
  final String? slotId;
  final String? localPath;
  final bool isPrimary;

  ProductImageStateItem copyWith({
    String? imageId,
    String? storageKey,
    String? slotId,
    String? localPath,
    bool? isPrimary,
  }) {
    return ProductImageStateItem(
      imageId: imageId ?? this.imageId,
      storageKey: storageKey ?? this.storageKey,
      slotId: slotId ?? this.slotId,
      localPath: localPath ?? this.localPath,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  @override
  List<Object?> get props => [imageId, storageKey, slotId, localPath, isPrimary];
}

class ProductImagesMaintenanceState extends Equatable {
  const ProductImagesMaintenanceState({
    this.images = const [],
    this.status = ProductImagesMaintenanceStatus.initial,
    this.errorMessage,
  });

  final List<ProductImageStateItem> images;
  final ProductImagesMaintenanceStatus status;
  final String? errorMessage;

  ProductImagesMaintenanceState copyWith({
    List<ProductImageStateItem>? images,
    ProductImagesMaintenanceStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductImagesMaintenanceState(
      images: images ?? this.images,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [images, status, errorMessage];
}

class ProductImagesMaintenanceCubit extends Cubit<ProductImagesMaintenanceState> with SafeEmit<ProductImagesMaintenanceState> {
  ProductImagesMaintenanceCubit({
    required ProductRepository productRepository,
    required this.productId,
    required List<String> initialImages,
    this.expectedVersion,
  }) : _productRepository = productRepository,
       _initialSignature = _signatureOf(_initialImageItems(initialImages)),
       super(
         ProductImagesMaintenanceState(
           images: _initialImageItems(initialImages),
         ),
       );

  final ProductRepository _productRepository;
  final String productId;
  final int? expectedVersion;
  final ImagePicker _picker = ImagePicker();
  final String _initialSignature;

  bool get hasChanges => _signatureOf(state.images) != _initialSignature;

  /// Lưu được khi có đổi và không đang tải ảnh / đang lưu (tránh gửi danh sách thiếu ảnh).
  bool get canSave =>
      hasChanges &&
      state.status != ProductImagesMaintenanceStatus.uploading &&
      state.status != ProductImagesMaintenanceStatus.submitting;

  static String _signatureOf(List<ProductImageStateItem> images) {
    return images.map((image) => '${image.storageKey}|${image.isPrimary}').join(';');
  }

  static List<ProductImageStateItem> _initialImageItems(List<String> initialImages) {
    if (initialImages.isEmpty) {
      return const [];
    }

    return initialImages
        .asMap()
        .entries
        .map((entry) {
          final index = entry.key;
          final reference = entry.value;
          final storageKey =
              ProductImageDisplayResolver.normalizeToStorageKey(reference) ?? reference;

          return ProductImageStateItem(
            storageKey: storageKey,
            isPrimary: index == 0,
          );
        })
        .toList(growable: false);
  }

  void addImage({
    required String storageKey,
    required String slotId,
    String? localPath,
  }) {
    if (state.images.length >= 8) {
      emit(
        state.copyWith(
          status: ProductImagesMaintenanceStatus.failure,
          errorMessage: 'Chỉ được tải lên tối đa 8 ảnh.',
        ),
      );
      emit(state.copyWith(status: ProductImagesMaintenanceStatus.initial, clearError: true));
      return;
    }

    final isFirst = state.images.isEmpty;
    final newItem = ProductImageStateItem(
      storageKey: storageKey,
      slotId: slotId,
      localPath: localPath,
      isPrimary: isFirst,
    );

    emit(
      state.copyWith(
        images: [...state.images, newItem],
        status: ProductImagesMaintenanceStatus.initial,
        clearError: true,
      ),
    );
  }

  void removeImage(int index) {
    if (index < 0 || index >= state.images.length) return;

    final newImages = List<ProductImageStateItem>.from(state.images);
    final removedItem = newImages.removeAt(index);

    if (removedItem.isPrimary && newImages.isNotEmpty) {
      newImages[0] = newImages[0].copyWith(isPrimary: true);
    }

    emit(state.copyWith(images: newImages));
  }

  void setPrimaryImage(int index) {
    if (index < 0 || index >= state.images.length) return;

    final newImages = state.images.asMap().entries.map((entry) {
      return entry.value.copyWith(isPrimary: entry.key == index);
    }).toList();

    emit(state.copyWith(images: newImages));
  }

  void reorderImages(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= state.images.length) return;
    if (newIndex < 0 || newIndex > state.images.length) return;

    var actualNewIndex = newIndex;
    if (oldIndex < actualNewIndex) {
      actualNewIndex -= 1;
    }

    final newImages = List<ProductImageStateItem>.from(state.images);
    final item = newImages.removeAt(oldIndex);
    newImages.insert(actualNewIndex, item);

    emit(state.copyWith(images: newImages));
  }

  Future<void> pickImages(ProductImageSource source) async {
    final currentCount = state.images.length;
    final maxAllowed = 8 - currentCount;
    if (maxAllowed <= 0) {
      emit(
        state.copyWith(
          status: ProductImagesMaintenanceStatus.failure,
          errorMessage: 'Chỉ được tải lên tối đa 8 ảnh.',
        ),
      );
      emit(state.copyWith(status: ProductImagesMaintenanceStatus.initial, clearError: true));
      return;
    }

    try {
      final picked = <XFile>[];

      if (source == ProductImageSource.camera) {
        final one = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
        if (one != null) picked.add(one);
      } else if (source == ProductImageSource.gallery) {
        picked.addAll(await _picker.pickMultiImage(imageQuality: 85));
      } else if (source == ProductImageSource.file) {
        // Web: `paths` ném UnsupportedError → lấy `xFiles` (kèm bytes).
        final result = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
          allowMultiple: true,
          withData: kIsWeb,
        );
        if (result != null) picked.addAll(result.xFiles);
      }

      await addFiles(picked);
    } catch (_) {
      emit(
        state.copyWith(
          status: ProductImagesMaintenanceStatus.failure,
          errorMessage: 'Không mở được trình chọn ảnh.',
        ),
      );
    }
  }

  /// Nhận tệp từ trình chọn hoặc thả: lọc JPG / PNG / WebP, cắt còn `8 - đang có`, tải lần lượt.
  /// Mỗi lần chỉ một thông báo lỗi.
  Future<void> addFiles(List<XFile> files) async {
    if (files.isEmpty) return;
    final room = 8 - state.images.length;
    if (room <= 0) {
      _toastFailure('Chỉ được tải lên tối đa 8 ảnh.');
      return;
    }

    final accepted = <XFile>[];
    final contentTypes = <String>[];
    for (final file in files) {
      final type = ProductImageUploadClient.contentTypeOf(file);
      if (type == null) continue;
      accepted.add(file);
      contentTypes.add(type);
    }
    final wrongType = accepted.length < files.length;
    final overflow = accepted.length > room;
    final toUpload = accepted.take(room).toList();
    final types = contentTypes.take(room).toList();

    if (toUpload.isNotEmpty) {
      final ok = await _uploadPickedFiles(toUpload, types);
      if (!ok) return;
    }
    if (wrongType) {
      _toastFailure('Chỉ nhận ảnh JPG, PNG hoặc WebP.');
    } else if (overflow) {
      _toastFailure('Chỉ được tải lên tối đa 8 ảnh.');
    }
  }

  void _toastFailure(String message) {
    emit(state.copyWith(status: ProductImagesMaintenanceStatus.failure, errorMessage: message));
    emit(state.copyWith(status: ProductImagesMaintenanceStatus.initial, clearError: true));
  }

  Future<bool> _uploadPickedFiles(List<XFile> files, List<String> contentTypes) async {
    for (var i = 0; i < files.length; i++) {
      final file = files[i];
      final contentType = contentTypes[i];
      try {
        emit(state.copyWith(status: ProductImagesMaintenanceStatus.uploading, clearError: true));

        final fileName = file.name.isNotEmpty ? file.name : file.path.split('/').last;
        final bytes = await file.readAsBytes();

        final slot = await _productRepository.requestMaintenanceImageUpload(
          productId: productId,
          fileName: fileName,
          contentType: contentType,
          byteSize: bytes.length,
        );

        await ProductImageUploadClient.uploadBytes(
          signedUploadUrl: slot.signedUploadUrl,
          bytes: bytes,
          contentType: contentType,
        );

        addImage(
          storageKey: slot.storageKey,
          slotId: slot.slotId,
          localPath: file.path,
        );
      } catch (e) {
        emit(
          state.copyWith(
            status: ProductImagesMaintenanceStatus.failure,
            errorMessage: catalogErrorMessage(e, fallback: 'Lỗi tải ảnh'),
          ),
        );
        return false;
      }
    }
    return true;
  }

  Future<void> submit() async {
    emit(state.copyWith(status: ProductImagesMaintenanceStatus.submitting, clearError: true));

    try {
      final inputImages = state.images.asMap().entries.map((entry) {
        final i = entry.key;
        final img = entry.value;
        return ProductImageMutationInput(
          imageId: img.imageId,
          storageKey: img.storageKey,
          slotId: img.slotId,
          isPrimary: img.isPrimary,
          sortOrder: i,
        );
      }).toList();

      await _productRepository.updateImages(
        productId: productId,
        images: inputImages,
        expectedVersion: expectedVersion,
      );

      emit(state.copyWith(status: ProductImagesMaintenanceStatus.success));
    } catch (e) {
      emit(
        state.copyWith(
          status: ProductImagesMaintenanceStatus.failure,
          errorMessage: catalogErrorMessage(
            e,
            fallback: 'Đã xảy ra lỗi không xác định. Vui lòng thử lại.',
          ),
        ),
      );
    }
  }
}
