import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:c45_design_system/design_system.dart';

enum ProgramListStatus {
  loading,
  ready,
  empty,
  loadError,
}

class ProgramListState {
  final ProgramListStatus status;
  final List<ProgramRow> all;
  final ProgramFormOptions? options;
  final ProgramStatus? statusFilter;
  final String? supplierId;
  final String? productId;
  final String query;

  const ProgramListState({
    this.status = ProgramListStatus.loading,
    this.all = const [],
    this.options,
    this.statusFilter,
    this.supplierId,
    this.productId,
    this.query = '',
  });

  Iterable<ProgramRow> get _matchingDimensions {
    final normalizedQuery = VTextNormalizer.normalizeForSearch(query.trim());
    return all.where((r) {
      if (supplierId != null && r.supplierId != supplierId) {
        return false;
      }
      if (productId != null && !r.productIds.contains(productId)) {
        return false;
      }
      if (normalizedQuery.isNotEmpty) {
        final normalizedName = VTextNormalizer.normalizeForSearch(r.name);
        if (!normalizedName.contains(normalizedQuery)) {
          return false;
        }
      }
      return true;
    });
  }

  ProgramStatus effectiveStatus({required bool narrow}) =>
      statusFilter ?? ProgramStatus.active;

  List<ProgramRow> visibleFor({required bool narrow}) {
    if (narrow) {
      final eff = statusFilter ?? ProgramStatus.active;
      return _matchingDimensions.where((r) => r.status == eff).toList();
    }
    if (statusFilter == null) {
      return _matchingDimensions.toList();
    }
    return _matchingDimensions.where((r) => r.status == statusFilter).toList();
  }

  List<ProgramRow> get visible =>
      statusFilter == null
          ? _matchingDimensions.toList()
          : _matchingDimensions.where((r) => r.status == statusFilter).toList();

  int get countAll => _matchingDimensions.length;

  int count(ProgramStatus s) =>
      _matchingDimensions.where((r) => r.status == s).length;

  bool get hasFilters =>
      (supplierId != null && supplierId!.isNotEmpty) ||
      (productId != null && productId!.isNotEmpty) ||
      query.trim().isNotEmpty;

  List<SupplierOption> get supplierOptions => options?.suppliers ?? const [];

  List<ProductOption> get productOptions {
    final allProducts = options?.products;
    if (allProducts == null || allProducts.isEmpty) return const [];
    final usedIds = <String>{
      for (final r in all) ...r.productIds,
    };
    final filtered =
        allProducts.where((p) => usedIds.contains(p.productId)).toList();
    filtered.sort(
      (a, b) => VTextNormalizer.normalizeForSearch(a.name)
          .compareTo(VTextNormalizer.normalizeForSearch(b.name)),
    );
    return filtered;
  }

  bool get filterEmpty =>
      status == ProgramListStatus.ready && all.isNotEmpty && visible.isEmpty;

  bool filterEmptyFor({required bool narrow}) =>
      status == ProgramListStatus.ready &&
      all.isNotEmpty &&
      visibleFor(narrow: narrow).isEmpty;

  ProgramListState copyWith({
    ProgramListStatus? status,
    List<ProgramRow>? all,
    ProgramFormOptions? options,
    ProgramStatus? statusFilter,
    bool clearStatus = false,
    String? supplierId,
    bool clearSupplier = false,
    String? productId,
    bool clearProduct = false,
    String? query,
  }) {
    return ProgramListState(
      status: status ?? this.status,
      all: all ?? this.all,
      options: options ?? this.options,
      statusFilter:
          clearStatus ? null : (statusFilter ?? this.statusFilter),
      supplierId: clearSupplier ? null : (supplierId ?? this.supplierId),
      productId: clearProduct ? null : (productId ?? this.productId),
      query: query ?? this.query,
    );
  }
}

