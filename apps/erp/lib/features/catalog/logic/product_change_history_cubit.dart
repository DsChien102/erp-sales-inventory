import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/product_repository.dart';
import 'catalog_error_messages.dart';
import 'product_change_history_state.dart';

class ProductChangeHistoryCubit extends Cubit<ProductChangeHistoryState> {
  final ProductRepository _productRepository;
  static const int _limit = 20;

  ProductChangeHistoryCubit({
    required ProductRepository productRepository,
  }) : _productRepository = productRepository,
       super(const ProductChangeHistoryState());

  /// Mã lượt tải: kết quả của lượt đã bị "làm mới" thay thế thì bỏ.
  int _generation = 0;
  bool _loading = false;

  Future<void> loadHistory(String productId, {bool refresh = false}) async {
    // Chặn tải trùng (cuộn gọi liên tục); "làm mới" thì không bị chặn.
    if (!refresh && (_loading || state.hasReachedMax)) return;
    final generation = ++_generation;
    _loading = true;
    if (refresh) emit(const ProductChangeHistoryState());

    try {
      if (state.status == ProductChangeHistoryStatus.initial) {
        emit(state.copyWith(status: ProductChangeHistoryStatus.loading));
      }

      final result = await _productRepository.getChangeHistory(
        productId: productId,
        limit: _limit,
        offset: state.offset,
      );
      if (isClosed || generation != _generation) return;

      emit(
        state.copyWith(
          status: ProductChangeHistoryStatus.success,
          items: [...state.items, ...result.items],
          totalCount: result.totalCount,
          hasReachedMax: result.items.length < _limit,
          offset: state.offset + _limit,
        ),
      );
    } catch (e) {
      if (isClosed || generation != _generation) return;
      final message = catalogErrorMessage(e, fallback: 'Đã xảy ra lỗi không xác định');
      // Trang 2 trở đi lỗi: giữ danh sách đang có, cuộn tiếp thì thử lại.
      emit(
        state.items.isEmpty
            ? state.copyWith(status: ProductChangeHistoryStatus.failure, errorMessage: message)
            : state.copyWith(status: ProductChangeHistoryStatus.success, loadMoreError: message),
      );
    } finally {
      if (generation == _generation) _loading = false;
    }
  }

  void clearLoadMoreError() => emit(state.copyWith());

  Future<void> refresh(String productId) => loadHistory(productId, refresh: true);
}
