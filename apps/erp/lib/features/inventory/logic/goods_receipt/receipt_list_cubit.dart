import 'dart:async';

import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_list_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReceiptListCubit extends Cubit<ReceiptListState> {
  ReceiptListCubit({
    required GoodsReceiptRepository repository,
    String? initialSupplierId,
  })  : _repository = repository,
        super(
          ReceiptListState(
            supplierId: (initialSupplierId == null || initialSupplierId.isEmpty)
                ? null
                : initialSupplierId,
          ),
        ) {
    _recordedSub = _repository.recorded.listen((_) {
      refreshKeepingView();
    });
  }

  final GoodsReceiptRepository _repository;
  StreamSubscription<String>? _recordedSub;

  Future<void> load() async {
    emit(state.copyWith(
      status: ReceiptListStatus.loading,
      clearErrorMessage: true,
    ));
    try {
      final rows = await _repository.list(limit: 200);
      final fallback = await _resolveSupplierFallback(rows);
      if (isClosed) return;
      emit(
        state.copyWith(
          status:
              rows.isEmpty ? ReceiptListStatus.empty : ReceiptListStatus.ready,
          all: rows,
          supplierNameFallback: fallback,
          clearSupplierNameFallback: fallback == null,
          clearErrorMessage: true,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: ReceiptListStatus.loadError,
        errorMessage: e is AppException ? e.userMessage() : null,
      ));
    }
  }

  Future<void> refreshKeepingView() async {
    try {
      final rows = await _repository.list(limit: 200);
      final fallback = await _resolveSupplierFallback(rows);
      if (isClosed) return;
      emit(
        state.copyWith(
          status:
              rows.isEmpty ? ReceiptListStatus.empty : ReceiptListStatus.ready,
          all: rows,
          supplierNameFallback: fallback,
          clearSupplierNameFallback: fallback == null,
        ),
      );
    } catch (_) {
      // Giữ nguyên dữ liệu đang hiển thị khi làm mới ngầm bị lỗi.
    }
  }

  Future<String?> _resolveSupplierFallback(List<ReceiptListRow> rows) async {
    final id = state.supplierId;
    if (id == null) return null;
    if (rows.any((r) => r.supplierId == id)) return null;
    if (state.supplierNameFallback != null) return state.supplierNameFallback;
    try {
      final opts = await _repository.formOptions();
      for (final s in opts.suppliers) {
        if (s.id == id) return s.name;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> refresh() => load();

  void setSupplier(String? id) {
    final newId = (id == null || id.isEmpty) ? null : id;
    if (newId == state.supplierId) return;
    if (newId == null) {
      emit(state.copyWith(clearSupplier: true));
    } else {
      emit(state.copyWith(supplierId: newId));
    }
  }

  void setQuery(String query) {
    emit(state.copyWith(query: query));
  }

  void clearFilters() {
    emit(state.copyWith(clearSupplier: true, query: ''));
  }

  @override
  Future<void> close() async {
    await _recordedSub?.cancel();
    return super.close();
  }
}
