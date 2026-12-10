import 'package:equatable/equatable.dart';
import 'package:erp/features/catalog/data/models.dart';

sealed class ProductListState extends Equatable {
  const ProductListState();

  @override
  List<Object?> get props => [];
}

final class ProductListInitial extends ProductListState {
  const ProductListInitial();
}

final class ProductListLoading extends ProductListState {
  const ProductListLoading({
    required this.criteria,
    required this.items,
    this.isFirstLoad = true,
    this.totalCount,
  });

  final ProductSearchCriteria criteria;
  final List<ProductListItemDto> items;
  final bool isFirstLoad;

  /// Tổng của trang trước, để chân bảng không mất số khi đang tải thêm.
  final int? totalCount;

  @override
  List<Object?> get props => [criteria, items, isFirstLoad, totalCount];
}

final class ProductListLoaded extends ProductListState {
  const ProductListLoaded({
    required this.criteria,
    required this.items,
    required this.totalCount,
    required this.hasReachedMax,
    this.loadMoreError,
  });

  final ProductSearchCriteria criteria;
  final List<ProductListItemDto> items;
  final int totalCount;
  final bool hasReachedMax;

  /// Nạp trang sau lỗi: danh sách giữ nguyên, UI báo một lần rồi xoá.
  final String? loadMoreError;

  @override
  List<Object?> get props => [criteria, items, totalCount, hasReachedMax, loadMoreError];
}

final class ProductListError extends ProductListState {
  const ProductListError(this.message, {this.canRetry = true});

  final String message;
  final bool canRetry;

  @override
  List<Object?> get props => [message, canRetry];
}
