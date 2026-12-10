import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/product_price_repository.dart';
import 'catalog_error_messages.dart';
import 'store_price_rule_change_history_state.dart';

class StorePriceRuleChangeHistoryCubit extends Cubit<StorePriceRuleChangeHistoryState> {
  StorePriceRuleChangeHistoryCubit({
    required ProductPriceRepository productPriceRepository,
    this.pageSize = 50,
  }) : _productPriceRepository = productPriceRepository,
       super(StorePriceRuleChangeHistoryInitial());

  final ProductPriceRepository _productPriceRepository;
  final int pageSize;
  bool _loadingMore = false;

  void clearLoadMoreError() {
    final current = state;
    if (current is StorePriceRuleChangeHistoryLoaded && current.loadMoreError != null) {
      emit(current.copyWith(clearLoadMoreError: true));
    }
  }

  Future<void> load({bool refresh = true}) async {
    if (!refresh && state is StorePriceRuleChangeHistoryLoaded) {
      return;
    }
    emit(StorePriceRuleChangeHistoryLoading());
    try {
      final result = await _productPriceRepository.getStorePriceRuleHistory(
        limit: pageSize,
        offset: 0,
      );
      if (isClosed) return;
      emit(
        StorePriceRuleChangeHistoryLoaded(
          items: result.items,
          totalCount: result.totalCount,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        StorePriceRuleChangeHistoryError(message: catalogErrorMessage(error)),
      );
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! StorePriceRuleChangeHistoryLoaded ||
        !current.canLoadMore ||
        _loadingMore ||
        current.isLoadingMore) {
      return;
    }

    _loadingMore = true;
    emit(current.copyWith(isLoadingMore: true, clearLoadMoreError: true));

    try {
      final result = await _productPriceRepository.getStorePriceRuleHistory(
        limit: pageSize,
        offset: current.items.length,
      );
      if (isClosed) return;
      emit(
        StorePriceRuleChangeHistoryLoaded(
          items: [...current.items, ...result.items],
          totalCount: result.totalCount,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        current.copyWith(
          isLoadingMore: false,
          loadMoreError: catalogErrorMessage(error),
        ),
      );
    } finally {
      _loadingMore = false;
    }
  }
}
