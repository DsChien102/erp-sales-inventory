import 'package:c45_design_system/design_system.dart';
import 'package:equatable/equatable.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';

enum ReceiptListStatus {
  loading,
  ready,
  empty,
  loadError,
}

class ReceiptListState extends Equatable {
  const ReceiptListState({
    this.status = ReceiptListStatus.loading,
    this.all = const [],
    this.supplierId,
    this.query = '',
    this.supplierNameFallback,
    this.errorMessage,
  });

  final ReceiptListStatus status;
  final List<ReceiptListRow> all;
  final String? supplierId;
  final String query;
  final String? supplierNameFallback;
  final String? errorMessage;

  int get openCount => all.length;

  /// Danh sách NCC theo thứ tự lần đầu gặp trong [all], kèm số phiếu.
  /// Nếu [supplierId] chưa có trong [all] và có [supplierNameFallback], thêm cuối với count = 0.
  List<({String id, String name, int count})> get suppliers {
    final counts = <String, int>{};
    final names = <String, String>{};
    final order = <String>[];
    for (final r in all) {
      if (!counts.containsKey(r.supplierId)) {
        order.add(r.supplierId);
        names[r.supplierId] = r.supplierName;
        counts[r.supplierId] = 0;
      }
      counts[r.supplierId] = counts[r.supplierId]! + 1;
    }
    final list = [
      for (final id in order) (id: id, name: names[id]!, count: counts[id]!),
    ];
    if (supplierId != null &&
        !counts.containsKey(supplierId) &&
        supplierNameFallback != null) {
      list.add((id: supplierId!, name: supplierNameFallback!, count: 0));
    }
    return list;
  }

  String? get selectedSupplierName {
    if (supplierId == null) return null;
    for (final r in all) {
      if (r.supplierId == supplierId) return r.supplierName;
    }
    return supplierNameFallback;
  }

  List<ReceiptListRow> get visible {
    final q = VTextNormalizer.normalizeForSearch(query.trim());
    return all.where((r) {
      if (supplierId != null && r.supplierId != supplierId) {
        return false;
      }
      if (q.isNotEmpty) {
        final matchNo =
            VTextNormalizer.normalizeForSearch(r.receiptNo).contains(q);
        final matchSupplier =
            VTextNormalizer.normalizeForSearch(r.supplierName).contains(q);
        final matchDoc = r.supplierDocNo != null &&
            VTextNormalizer.normalizeForSearch(r.supplierDocNo!).contains(q);
        if (!matchNo && !matchSupplier && !matchDoc) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  ReceiptListState copyWith({
    ReceiptListStatus? status,
    List<ReceiptListRow>? all,
    String? supplierId,
    bool clearSupplier = false,
    String? query,
    String? supplierNameFallback,
    bool clearSupplierNameFallback = false,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return ReceiptListState(
      status: status ?? this.status,
      all: all ?? this.all,
      supplierId: clearSupplier ? null : (supplierId ?? this.supplierId),
      query: query ?? this.query,
      supplierNameFallback: clearSupplierNameFallback
          ? null
          : (supplierNameFallback ?? this.supplierNameFallback),
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        all,
        supplierId,
        query,
        supplierNameFallback,
        errorMessage,
      ];
}
