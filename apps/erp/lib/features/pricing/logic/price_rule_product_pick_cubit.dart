import 'dart:async';

import 'package:erp/features/pricing/data/customer_price_rule_repository.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'price_rule_pick_state.dart';

/// Cubit tìm & chọn sản phẩm / đơn vị bán cho giá riêng (T4-F4 Q9).
final class PriceRuleProductPickCubit
    extends Cubit<PriceRulePickState<PriceRuleProductOption>> {
  PriceRuleProductPickCubit({
    required CustomerPriceRuleRepository repository,
    String? productId,
    Duration debounce = const Duration(milliseconds: 300),
  }) : _repository = repository,
       _productId = productId,
       _debounce = debounce,
       super(const PriceRulePickState<PriceRuleProductOption>());

  final CustomerPriceRuleRepository _repository;
  final String? _productId;
  final Duration _debounce;

  Timer? _timer;
  int _seq = 0;
  bool _hasLoadedOnce = false;

  Future<void> load() => _fetch(state.query);

  void search(String q) {
    final normalized = q.trim();
    if (_hasLoadedOnce && normalized == state.query && _timer == null) {
      return;
    }
    _timer?.cancel();
    _timer = Timer(_debounce, () {
      _timer = null;
      unawaited(_fetch(normalized));
    });
  }

  Future<void> retry() => _fetch(state.query);

  Future<void> _fetch(String query) async {
    _hasLoadedOnce = true;
    final seq = ++_seq;
    emit(
      state.copyWith(
        status: PriceRulePickStatus.loading,
        query: query,
      ),
    );
    try {
      final items = await _repository.searchProductsForRule(
        keyword: query.isEmpty ? null : query,
        productId: _productId,
      );
      if (isClosed || seq != _seq) return;
      emit(
        state.copyWith(
          status: PriceRulePickStatus.loaded,
          items: items,
          query: query,
        ),
      );
    } catch (_) {
      if (isClosed || seq != _seq) return;
      emit(
        state.copyWith(
          status: PriceRulePickStatus.failed,
          query: query,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
