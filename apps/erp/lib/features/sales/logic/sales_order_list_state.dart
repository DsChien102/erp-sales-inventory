import 'package:equatable/equatable.dart';

import 'sales_order_list_filters.dart';
import 'sales_order_list_item_vm.dart';
import 'sales_order_list_mapper.dart';
import 'sales_order_saved_search_preset.dart';

sealed class SalesOrderListState extends Equatable {
  const SalesOrderListState({
    this.query,
    this.preset = SalesOrderSavedSearchPreset.all,
    this.timeFilter = SalesOrderListTimeFilter.all,
    this.lifecycleFilter = SalesOrderListLifecycleFilter.all,
    this.settlementFilter = SalesOrderListSettlementFilter.all,
    this.postSaleFilter = SalesOrderListPostSaleFilter.all,
    this.eInvoiceFilter = SalesOrderListEInvoiceFilter.all,
    this.tabCounts,
  });

  final String? query;
  final SalesOrderSavedSearchPreset preset;
  final SalesOrderListTimeFilter timeFilter;
  final SalesOrderListLifecycleFilter lifecycleFilter;
  final SalesOrderListSettlementFilter settlementFilter;
  final SalesOrderListPostSaleFilter postSaleFilter;
  final SalesOrderListEInvoiceFilter eInvoiceFilter;
  final SalesOrderTabCounts? tabCounts;

  List<SalesOrderListItemVm> get items => const <SalesOrderListItemVm>[];

  /// Tổng số đơn khớp phạm vi hiện tại (Loaded: số thật; Loading: số cũ; khác: 0).
  int get totalMatching => 0;

  SalesOrderListFilters get filters => SalesOrderListFilters(
    time: timeFilter,
    lifecycle: lifecycleFilter,
    settlement: settlementFilter,
    postSale: postSaleFilter,
    eInvoice: eInvoiceFilter,
  );

  /// Q8: Huy hiệu bộ lọc không tính tab nhanh.
  int get activeFilterCount => filters.activeCount;

  @override
  List<Object?> get props => [
    query,
    preset,
    timeFilter,
    lifecycleFilter,
    settlementFilter,
    postSaleFilter,
    eInvoiceFilter,
    tabCounts,
  ];
}

final class SalesOrderListInitial extends SalesOrderListState {
  const SalesOrderListInitial();
}

final class SalesOrderListLoading extends SalesOrderListState {
  const SalesOrderListLoading({
    required this.items,
    this.isFirstLoad = true,
    this.totalMatching = 0,
    super.query,
    super.preset,
    super.timeFilter,
    super.lifecycleFilter,
    super.settlementFilter,
    super.postSaleFilter,
    super.eInvoiceFilter,
    super.tabCounts,
  });

  @override
  final List<SalesOrderListItemVm> items;
  final bool isFirstLoad;
  @override
  final int totalMatching;

  @override
  List<Object?> get props => [items, isFirstLoad, totalMatching, ...super.props];
}

final class SalesOrderListLoaded extends SalesOrderListState {
  const SalesOrderListLoaded({
    required this.items,
    required this.hasMore,
    required this.requestGeneration,
    this.nextCursor,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.loadMoreError,
    this.totalMatching = 0,
    this.isDefaultScopeEmpty = false,
    super.query,
    super.preset,
    super.timeFilter,
    super.lifecycleFilter,
    super.settlementFilter,
    super.postSaleFilter,
    super.eInvoiceFilter,
    super.tabCounts,
  });

  @override
  final List<SalesOrderListItemVm> items;
  final bool hasMore;
  final String? nextCursor;
  final bool isRefreshing;
  final bool isLoadingMore;
  final String? loadMoreError;
  final int requestGeneration;
  @override
  final int totalMatching;
  final bool isDefaultScopeEmpty;

  @override
  List<Object?> get props => [
    items,
    hasMore,
    nextCursor,
    isRefreshing,
    isLoadingMore,
    loadMoreError,
    requestGeneration,
    totalMatching,
    isDefaultScopeEmpty,
    ...super.props,
  ];
}

final class SalesOrderListError extends SalesOrderListState {
  const SalesOrderListError(
    this.message, {
    super.query,
    super.preset,
    super.timeFilter,
    super.lifecycleFilter,
    super.settlementFilter,
    super.postSaleFilter,
    super.eInvoiceFilter,
    super.tabCounts,
  });

  final String message;

  @override
  List<Object?> get props => [message, ...super.props];
}

final class SalesOrderListBlocked extends SalesOrderListState {
  const SalesOrderListBlocked({this.message = 'Không có quyền xem đơn hàng'});

  final String message;

  @override
  List<Object?> get props => [message, ...super.props];
}
