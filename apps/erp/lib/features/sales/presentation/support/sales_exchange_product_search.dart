import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/shared/sales_sellable_product_vm.dart';

enum ExchangeProductSearchStatus { idle, loading, ready, empty, error }

/// Trạng thái ô tìm hàng đổi dùng chung cho sheet iPhone và menu web (T5-F7 Q8).
/// Không giữ chuỗi lỗi thô để tránh rò chi tiết kỹ thuật ra UI.
class SalesExchangeProductSearch extends ChangeNotifier {
  SalesExchangeProductSearch({
    required this.searchProducts,
    this.debounceDuration = const Duration(milliseconds: 250),
  });

  final Future<List<SalesProductSelection>> Function(String query) searchProducts;
  final Duration debounceDuration;

  Timer? _debounce;
  int _generation = 0;
  bool _disposed = false;

  ExchangeProductSearchStatus _status = ExchangeProductSearchStatus.idle;
  List<SalesProductSelection> _items = const [];

  ExchangeProductSearchStatus get status => _status;
  List<SalesProductSelection> get items => _items;

  void search(String query) {
    _debounce?.cancel();
    _debounce = Timer(debounceDuration, () {
      unawaited(runNow(query));
    });
  }

  Future<void> runNow(String query) async {
    _debounce?.cancel();
    final generation = ++_generation;
    _status = ExchangeProductSearchStatus.loading;
    _notify();
    try {
      final results = await searchProducts(query.trim());
      if (_disposed || generation != _generation) return;
      _items = List.unmodifiable(results);
      _status = results.isEmpty
          ? ExchangeProductSearchStatus.empty
          : ExchangeProductSearchStatus.ready;
      _notify();
    } on Object {
      if (_disposed || generation != _generation) return;
      _items = const [];
      _status = ExchangeProductSearchStatus.error;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}
