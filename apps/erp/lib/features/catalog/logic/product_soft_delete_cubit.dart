import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:erp/core/bloc/safe_emit.dart';

import '../data/product_repository.dart';
import 'catalog_error_messages.dart';
import 'product_soft_delete_state.dart';

class ProductSoftDeleteCubit extends Cubit<ProductSoftDeleteState> with SafeEmit<ProductSoftDeleteState> {
  ProductSoftDeleteCubit({
    required ProductRepository productRepository,
  }) : _productRepository = productRepository,
       super(const ProductSoftDeleteState());

  final ProductRepository _productRepository;

  Future<void> checkEligibility(String productId) async {
    emit(state.copyWith(status: ProductSoftDeleteStatus.checkingEligibility));
    try {
      final result = await _productRepository.checkDeletionEligibility(productId);
      emit(
        state.copyWith(
          status: ProductSoftDeleteStatus.eligibilityChecked,
          eligibility: result,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ProductSoftDeleteStatus.error,
          errorMessage: catalogErrorMessage(
            e,
            fallback: 'Không thể kiểm tra điều kiện xóa sản phẩm.',
          ),
        ),
      );
    }
  }

  Future<void> deleteProduct({
    required String productId,
    required bool confirmAcknowledgeWarnings,
    int? expectedVersion,
  }) async {
    emit(state.copyWith(status: ProductSoftDeleteStatus.deleting));
    try {
      await _productRepository.delete(
        productId: productId,
        confirmAcknowledgeWarnings: confirmAcknowledgeWarnings,
        expectedVersion: expectedVersion,
      );
      emit(state.copyWith(status: ProductSoftDeleteStatus.success));
    } catch (e) {
      emit(
        state.copyWith(
          status: ProductSoftDeleteStatus.error,
          errorMessage: catalogErrorMessage(e, fallback: 'Không thể xóa sản phẩm.'),
        ),
      );
    }
  }
}
