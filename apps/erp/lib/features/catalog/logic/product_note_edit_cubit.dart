import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:erp/core/bloc/safe_emit.dart';

import '../data/product_repository.dart';
import 'catalog_error_messages.dart';

enum ProductNoteEditStatus { initial, submitting, success, failure }

class ProductNoteEditState extends Equatable {
  const ProductNoteEditState({
    this.note = '',
    this.status = ProductNoteEditStatus.initial,
    this.errorMessage,
  });

  final String note;
  final ProductNoteEditStatus status;
  final String? errorMessage;

  ProductNoteEditState copyWith({
    String? note,
    ProductNoteEditStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductNoteEditState(
      note: note ?? this.note,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [note, status, errorMessage];
}

/// Lưu ghi chú: RPC `update_product_profile` ghi đè cả hồ sơ, nên gửi đủ trường hồ sơ hiện tại
/// (trang truyền từ snapshot PCC vừa tải) để không đè hồ sơ bằng dữ liệu cũ.
class ProductNoteEditCubit extends Cubit<ProductNoteEditState> with SafeEmit<ProductNoteEditState> {
  ProductNoteEditCubit({
    required ProductRepository productRepository,
    required this.productId,
    required this.productName,
    this.tradeName,
    this.sku,
    this.barcode,
    this.description,
    this.expectedVersion,
    String? initialNote,
  }) : _productRepository = productRepository,
       _initialNote = initialNote ?? '',
       super(ProductNoteEditState(note: initialNote ?? ''));

  final ProductRepository _productRepository;
  final String productId;
  final String productName;
  final String? tradeName;
  final String? sku;
  final String? barcode;
  final String? description;
  final int? expectedVersion;
  final String _initialNote;

  bool get hasChanges => state.note.trim() != _initialNote.trim();

  void noteChanged(String value) {
    emit(state.copyWith(note: value, status: ProductNoteEditStatus.initial, clearError: true));
  }

  Future<void> submit() async {
    if (state.status == ProductNoteEditStatus.submitting) return;
    emit(state.copyWith(status: ProductNoteEditStatus.submitting, clearError: true));
    try {
      final note = state.note.trim();
      await _productRepository.updateProfile(
        productId: productId,
        productName: productName,
        commercialName: tradeName,
        sku: sku,
        barcode: barcode,
        description: description,
        note: note.isEmpty ? null : note,
        expectedVersion: expectedVersion,
      );
      emit(state.copyWith(status: ProductNoteEditStatus.success));
    } catch (e) {
      emit(
        state.copyWith(
          status: ProductNoteEditStatus.failure,
          errorMessage: catalogErrorMessage(e, fallback: 'Không lưu được ghi chú'),
        ),
      );
    }
  }
}
