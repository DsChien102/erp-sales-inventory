import 'package:equatable/equatable.dart';
import 'package:erp/features/catalog/data/models.dart';

enum ProductChangeHistoryStatus { initial, loading, success, failure }

class ProductChangeHistoryState extends Equatable {
  final ProductChangeHistoryStatus status;
  final List<ProductChangeHistoryEntryDto> items;
  final int totalCount;
  final bool hasReachedMax;
  final String? errorMessage;
  final int offset;

  /// Lỗi tải trang kế (báo một lần); danh sách đang có vẫn giữ.
  final String? loadMoreError;

  const ProductChangeHistoryState({
    this.status = ProductChangeHistoryStatus.initial,
    this.items = const [],
    this.totalCount = 0,
    this.hasReachedMax = false,
    this.errorMessage,
    this.offset = 0,
    this.loadMoreError,
  });

  ProductChangeHistoryState copyWith({
    ProductChangeHistoryStatus? status,
    List<ProductChangeHistoryEntryDto>? items,
    int? totalCount,
    bool? hasReachedMax,
    String? errorMessage,
    int? offset,
    String? loadMoreError,
  }) {
    return ProductChangeHistoryState(
      status: status ?? this.status,
      items: items ?? this.items,
      totalCount: totalCount ?? this.totalCount,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      errorMessage: errorMessage,
      offset: offset ?? this.offset,
      loadMoreError: loadMoreError,
    );
  }

  @override
  List<Object?> get props => [
    status,
    items,
    totalCount,
    hasReachedMax,
    errorMessage,
    offset,
    loadMoreError,
  ];
}
