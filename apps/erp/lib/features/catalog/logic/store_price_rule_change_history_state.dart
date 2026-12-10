import 'package:equatable/equatable.dart';
import 'package:erp/features/catalog/data/models.dart';

abstract class StorePriceRuleChangeHistoryState extends Equatable {
  const StorePriceRuleChangeHistoryState();

  @override
  List<Object?> get props => [];
}

class StorePriceRuleChangeHistoryInitial extends StorePriceRuleChangeHistoryState {}

class StorePriceRuleChangeHistoryLoading extends StorePriceRuleChangeHistoryState {}

class StorePriceRuleChangeHistoryLoaded extends StorePriceRuleChangeHistoryState {
  const StorePriceRuleChangeHistoryLoaded({
    required this.items,
    required this.totalCount,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<StorePriceRuleChangeHistoryEntryDto> items;
  final int totalCount;
  final bool isLoadingMore;
  final String? loadMoreError;

  bool get canLoadMore => items.length < totalCount;

  StorePriceRuleChangeHistoryLoaded copyWith({
    List<StorePriceRuleChangeHistoryEntryDto>? items,
    int? totalCount,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return StorePriceRuleChangeHistoryLoaded(
      items: items ?? this.items,
      totalCount: totalCount ?? this.totalCount,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: clearLoadMoreError ? null : (loadMoreError ?? this.loadMoreError),
    );
  }

  @override
  List<Object?> get props => [items, totalCount, isLoadingMore, loadMoreError];
}

class StorePriceRuleChangeHistoryError extends StorePriceRuleChangeHistoryState {
  const StorePriceRuleChangeHistoryError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
