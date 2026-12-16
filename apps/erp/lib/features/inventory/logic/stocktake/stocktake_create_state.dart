import 'package:equatable/equatable.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_create_view.dart';

enum StocktakeCreateStatus { loading, loadError, ready, submitting }

class StocktakeCreateState extends Equatable {
  const StocktakeCreateState({
    this.status = StocktakeCreateStatus.loading,
    this.options,
    this.scopeKind = StocktakeScopeKind.all,
    this.selectedProductId,
    this.selectedLotId,
    this.fromStockDetail = false,
    this.counterUserId = '',
    this.reason = 'Kiểm kê định kỳ',
    this.reasonTouched = false,
    this.serverConflict,
    this.submitError,
    this.submitErrorIsNetwork = false,
    this.isScopeEmptyError = false,
    this.openedSessionId,
  });

  final StocktakeCreateStatus status;
  final StocktakeFormOptions? options;
  final StocktakeScopeKind scopeKind;
  final String? selectedProductId;
  final String? selectedLotId;
  final bool fromStockDetail;
  final String counterUserId;
  final String reason;
  final bool reasonTouched;
  final StocktakeConflict? serverConflict;
  final String? submitError;
  final bool submitErrorIsNetwork;
  final bool isScopeEmptyError;
  final String? openedSessionId;

  StocktakeProductOption? get selectedProduct {
    final opts = options;
    final id = selectedProductId;
    if (opts == null || id == null) return null;
    for (final p in opts.products) {
      if (p.id == id) return p;
    }
    return null;
  }

  StocktakeLotOption? get selectedLot {
    final opts = options;
    final id = selectedLotId;
    if (opts == null || id == null) return null;
    for (final l in opts.lots) {
      if (l.id == id) return l;
    }
    return null;
  }

  bool get isScopeKnown => switch (scopeKind) {
    StocktakeScopeKind.all => options != null,
    StocktakeScopeKind.product => selectedProduct != null,
    StocktakeScopeKind.lot => selectedLot != null,
  };

  int get scopeLineCount => switch (scopeKind) {
    StocktakeScopeKind.all => options?.allCount ?? 0,
    StocktakeScopeKind.product => selectedProduct?.lineCount ?? 0,
    StocktakeScopeKind.lot => selectedLot != null ? 1 : 0,
  };

  String? get scopeDisplayName => switch (scopeKind) {
    StocktakeScopeKind.all => 'Toàn kho',
    StocktakeScopeKind.product => selectedProduct?.name,
    StocktakeScopeKind.lot =>
      selectedLot == null
          ? null
          : '${selectedLot!.productName} · Lô ${selectedLot!.lotCode}',
  };

  String? get counterName {
    final opts = options;
    if (opts == null) return null;
    for (final m in opts.members) {
      if (m.userId == counterUserId) return m.name;
    }
    return null;
  }

  StocktakeConflict? get activeConflict {
    if (serverConflict != null) return serverConflict;
    final opts = options;
    if (opts == null) return null;
    final pid = switch (scopeKind) {
      StocktakeScopeKind.all => null,
      StocktakeScopeKind.product => selectedProductId,
      StocktakeScopeKind.lot => selectedLot?.productId,
    };
    final local = localStocktakeConflict(opts, scopeKind, productId: pid);
    if (local == null) return null;
    return StocktakeConflict(
      sessionId: local.sessionId,
      code: local.code,
      scopeLabel: local.scopeLabel,
      status: local.status,
    );
  }

  bool get canOpenWeb => webCreateBlocker(this) == null;

  bool get canOpenMobile =>
      mobileCreateBlocker(this) == null && activeConflict == null;

  StocktakeCreateState copyWith({
    StocktakeCreateStatus? status,
    StocktakeFormOptions? options,
    StocktakeScopeKind? scopeKind,
    String? selectedProductId,
    bool clearSelectedProduct = false,
    String? selectedLotId,
    bool clearSelectedLot = false,
    bool? fromStockDetail,
    String? counterUserId,
    String? reason,
    bool? reasonTouched,
    StocktakeConflict? serverConflict,
    bool clearConflict = false,
    String? submitError,
    bool? submitErrorIsNetwork,
    bool clearSubmitError = false,
    bool? isScopeEmptyError,
    String? openedSessionId,
  }) {
    return StocktakeCreateState(
      status: status ?? this.status,
      options: options ?? this.options,
      scopeKind: scopeKind ?? this.scopeKind,
      selectedProductId: clearSelectedProduct
          ? null
          : (selectedProductId ?? this.selectedProductId),
      selectedLotId: clearSelectedLot
          ? null
          : (selectedLotId ?? this.selectedLotId),
      fromStockDetail: fromStockDetail ?? this.fromStockDetail,
      counterUserId: counterUserId ?? this.counterUserId,
      reason: reason ?? this.reason,
      reasonTouched: reasonTouched ?? this.reasonTouched,
      serverConflict: clearConflict
          ? null
          : (serverConflict ?? this.serverConflict),
      submitError: clearSubmitError ? null : (submitError ?? this.submitError),
      submitErrorIsNetwork: clearSubmitError
          ? false
          : (submitErrorIsNetwork ?? this.submitErrorIsNetwork),
      isScopeEmptyError: isScopeEmptyError ?? this.isScopeEmptyError,
      openedSessionId: openedSessionId ?? this.openedSessionId,
    );
  }

  @override
  List<Object?> get props => [
    status,
    options,
    scopeKind,
    selectedProductId,
    selectedLotId,
    fromStockDetail,
    counterUserId,
    reason,
    reasonTouched,
    serverConflict,
    submitError,
    submitErrorIsNetwork,
    isScopeEmptyError,
    openedSessionId,
  ];
}
