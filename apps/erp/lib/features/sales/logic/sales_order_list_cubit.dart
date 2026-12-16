import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/presentation/support/i_sales_active_store_context.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'sales_order_list_filters.dart';
import 'sales_order_list_item_vm.dart';
import 'sales_order_list_mapper.dart';
import 'sales_order_list_state.dart';
import 'sales_order_saved_search_preset.dart';

final class SalesOrderListCubit extends Cubit<SalesOrderListState> {
  SalesOrderListCubit({
    required SalesOrderRepository repository,
    required ISalesActiveStoreContext activeStoreContext,
    DateTime? Function()? nowBuilder,
  }) : _repository = repository,
       _activeStoreContext = activeStoreContext,
       _nowBuilder = nowBuilder ?? DateTime.now,
       super(const SalesOrderListInitial());

  final SalesOrderRepository _repository;
  final ISalesActiveStoreContext _activeStoreContext;
  final DateTime? Function() _nowBuilder;

  String? _query;
  SalesOrderSavedSearchPreset _preset = SalesOrderSavedSearchPreset.all;
  SalesOrderListTimeFilter _timeFilter = SalesOrderListTimeFilter.all;
  SalesOrderListLifecycleFilter _lifecycleFilter = SalesOrderListLifecycleFilter.all;
  SalesOrderListSettlementFilter _settlementFilter = SalesOrderListSettlementFilter.all;
  SalesOrderListPostSaleFilter _postSaleFilter = SalesOrderListPostSaleFilter.all;
  SalesOrderListEInvoiceFilter _eInvoiceFilter = SalesOrderListEInvoiceFilter.all;
  int _requestGeneration = 0;

  Future<void> load({bool isRefresh = false}) {
    return isRefresh ? refresh() : loadInitial();
  }

  Future<void> loadInitial() async {
    await _runFreshRequest(isRefresh: false);
  }

  Future<void> refresh() async {
    await _runFreshRequest(isRefresh: true);
  }

  Future<void> _runFreshRequest({required bool isRefresh}) async {
    if (isClosed) return;
    final current = state;
    final generation = ++_requestGeneration;
    final querySnapshot = _query;
    final presetSnapshot = _preset;
    final retained = current.items;
    final inlineRefresh = isRefresh && retained.isNotEmpty;
    if (inlineRefresh) {
      emit(
        SalesOrderListLoaded(
          items: retained,
          hasMore: current is SalesOrderListLoaded ? current.hasMore : false,
          nextCursor: current is SalesOrderListLoaded ? current.nextCursor : null,
          isRefreshing: true,
          requestGeneration: generation,
          totalMatching: current.totalMatching,
          query: _query,
          preset: _preset,
          timeFilter: _timeFilter,
          lifecycleFilter: _lifecycleFilter,
          settlementFilter: _settlementFilter,
          postSaleFilter: _postSaleFilter,
          eInvoiceFilter: _eInvoiceFilter,
          tabCounts: current.tabCounts,
        ),
      );
    } else {
      emit(
        SalesOrderListLoading(
          items: retained,
          isFirstLoad: retained.isEmpty,
          totalMatching: current.totalMatching,
          query: _query,
          preset: _preset,
          timeFilter: _timeFilter,
          lifecycleFilter: _lifecycleFilter,
          settlementFilter: _settlementFilter,
          postSaleFilter: _postSaleFilter,
          eInvoiceFilter: _eInvoiceFilter,
          tabCounts: current.tabCounts,
        ),
      );
    }

    try {
      final storeId = await _activeStoreContext.requireActiveStoreId();
      if (isClosed || generation != _requestGeneration) return;
      final now = _nowBuilder() ?? DateTime.now();

      final listFilter = SalesOrderListMapper.toFilterInput(
        preset: presetSnapshot,
        timeFilter: _timeFilter,
        lifecycleFilter: _lifecycleFilter,
        settlementFilter: _settlementFilter,
        postSaleFilter: _postSaleFilter,
        eInvoiceFilter: _eInvoiceFilter,
        now: now,
        storeId: storeId,
      );

      // Tab = Tất cả: dùng facets của chính lần gọi danh sách (1 call).
      if (presetSnapshot == SalesOrderSavedSearchPreset.all) {
        final result = await _callRepo(
          queryText: querySnapshot,
          cursor: null,
          pageSize: 50,
          filter: listFilter!,
        );
        if (isClosed || generation != _requestGeneration) return;
        emit(
          _toLoadedState(
            result: result,
            generation: generation,
            tabCounts: SalesOrderListMapper.tabCountsFrom(result.facets),
          ),
        );
        return;
      }

      // Tab ≠ Tất cả: chạy song song danh sách + lần đếm (bỏ tab, pageSize 1).
      final countFilter = SalesOrderListMapper.toFilterInput(
        preset: SalesOrderSavedSearchPreset.all,
        timeFilter: _timeFilter,
        lifecycleFilter: _lifecycleFilter,
        settlementFilter: _settlementFilter,
        postSaleFilter: _postSaleFilter,
        eInvoiceFilter: _eInvoiceFilter,
        now: now,
        storeId: storeId,
      )!;

      final countFuture = _fetchTabCountsSafe(
        queryText: querySnapshot,
        filter: countFilter,
      );

      if (listFilter == null) {
        // Q5: xung đột giữa tab và bộ lọc sheet → không gọi danh sách, trả rỗng 0.
        final tabCounts = await countFuture;
        if (isClosed || generation != _requestGeneration) return;
        emit(
          SalesOrderListLoaded(
            items: const <SalesOrderListItemVm>[],
            hasMore: false,
            requestGeneration: generation,
            totalMatching: 0,
            isDefaultScopeEmpty: false,
            query: _query,
            preset: _preset,
            timeFilter: _timeFilter,
            lifecycleFilter: _lifecycleFilter,
            settlementFilter: _settlementFilter,
            postSaleFilter: _postSaleFilter,
            eInvoiceFilter: _eInvoiceFilter,
            tabCounts: tabCounts,
          ),
        );
        return;
      }

      final listFuture = _callRepo(
        queryText: querySnapshot,
        cursor: null,
        pageSize: 50,
        filter: listFilter,
      );

      final results = await Future.wait<Object?>([listFuture, countFuture]);
      if (isClosed || generation != _requestGeneration) return;
      final result = results[0]! as PagedSalesOrderListDto;
      final tabCounts = results[1] as SalesOrderTabCounts?;
      emit(
        _toLoadedState(
          result: result,
          generation: generation,
          tabCounts: tabCounts,
        ),
      );
    } on AppException catch (error) {
      if (isClosed) return;
      if (error.code == 'NO_PERMISSION' || error.code == 'DATA_SCOPE_DENIED') {
        emit(const SalesOrderListBlocked(message: 'Không có quyền xem đơn hàng'));
        return;
      }
      if (generation == _requestGeneration) {
        emit(_error('Không thể tải danh sách đơn hàng.'));
      }
    } catch (_) {
      if (isClosed) return;
      if (generation == _requestGeneration) {
        emit(_error('Không thể tải danh sách đơn hàng.'));
      }
    }
  }

  Future<SalesOrderTabCounts?> _fetchTabCountsSafe({
    required String? queryText,
    required SalesOrderListFilterInput filter,
  }) async {
    try {
      final countResult = await _callRepo(
        queryText: queryText,
        cursor: null,
        pageSize: 1,
        filter: filter,
      );
      return SalesOrderListMapper.tabCountsFrom(countResult.facets);
    } catch (_) {
      return null;
    }
  }

  /// Q7: Đếm trước cho sheet lọc iPhone. Trả `null` khi lỗi; xung đột Q5 → `0`.
  Future<int?> countMatching(SalesOrderListFilters candidate) async {
    if (isClosed) return null;
    try {
      final storeId = await _activeStoreContext.requireActiveStoreId();
      if (isClosed) return null;
      final filter = SalesOrderListMapper.toFilterInput(
        preset: _preset,
        timeFilter: candidate.time,
        lifecycleFilter: candidate.lifecycle,
        settlementFilter: candidate.settlement,
        postSaleFilter: candidate.postSale,
        eInvoiceFilter: candidate.eInvoice,
        now: _nowBuilder() ?? DateTime.now(),
        storeId: storeId,
      );
      if (filter == null) return 0;
      final result = await _callRepo(
        queryText: _query,
        cursor: null,
        pageSize: 1,
        filter: filter,
      );
      return result.totalMatching ?? result.page.items.length;
    } catch (_) {
      return null;
    }
  }

  Future<void> searchByKeyword(String query) async {
    _query = query.trim().isEmpty ? null : query.trim();
    await _runFreshRequest(isRefresh: false);
  }

  Future<void> selectPreset(SalesOrderSavedSearchPreset preset) async {
    if (preset == _preset) return;
    await applyFilters(preset: preset);
  }

  Future<void> applySheetFilters(SalesOrderListFilters filters) {
    return applyFilters(
      timeFilter: filters.time,
      lifecycleFilter: filters.lifecycle,
      settlementFilter: filters.settlement,
      postSaleFilter: filters.postSale,
      eInvoiceFilter: filters.eInvoice,
    );
  }

  Future<void> applyFilters({
    SalesOrderSavedSearchPreset? preset,
    SalesOrderListTimeFilter? timeFilter,
    SalesOrderListLifecycleFilter? lifecycleFilter,
    SalesOrderListSettlementFilter? settlementFilter,
    SalesOrderListPostSaleFilter? postSaleFilter,
    SalesOrderListEInvoiceFilter? eInvoiceFilter,
  }) async {
    if (isClosed) return;
    if (preset != null) _preset = preset;
    if (timeFilter != null) _timeFilter = timeFilter;
    if (lifecycleFilter != null) _lifecycleFilter = lifecycleFilter;
    if (settlementFilter != null) _settlementFilter = settlementFilter;
    if (postSaleFilter != null) _postSaleFilter = postSaleFilter;
    if (eInvoiceFilter != null) _eInvoiceFilter = eInvoiceFilter;
    await _runFreshRequest(isRefresh: false);
  }

  Future<void> clearFilters() async {
    await applyFilters(
      preset: SalesOrderSavedSearchPreset.all,
      timeFilter: SalesOrderListTimeFilter.all,
      lifecycleFilter: SalesOrderListLifecycleFilter.all,
      settlementFilter: SalesOrderListSettlementFilter.all,
      postSaleFilter: SalesOrderListPostSaleFilter.all,
      eInvoiceFilter: SalesOrderListEInvoiceFilter.all,
    );
  }

  void clearSearch() {
    _query = null;
    loadInitial();
  }

  Future<void> loadMore() async {
    if (isClosed) return;
    final current = state;
    if (current is! SalesOrderListLoaded) return;
    if (current.isLoadingMore || !current.hasMore) return;
    final cursor = current.nextCursor;
    if (cursor == null || cursor.isEmpty) return;

    final generation = _requestGeneration;
    emit(
      SalesOrderListLoaded(
        items: current.items,
        hasMore: current.hasMore,
        nextCursor: current.nextCursor,
        isRefreshing: false,
        isLoadingMore: true,
        loadMoreError: null,
        requestGeneration: current.requestGeneration,
        totalMatching: current.totalMatching,
        isDefaultScopeEmpty: current.isDefaultScopeEmpty,
        query: _query,
        preset: _preset,
        timeFilter: _timeFilter,
        lifecycleFilter: _lifecycleFilter,
        settlementFilter: _settlementFilter,
        postSaleFilter: _postSaleFilter,
        eInvoiceFilter: _eInvoiceFilter,
        tabCounts: current.tabCounts,
      ),
    );

    try {
      final storeId = await _activeStoreContext.requireActiveStoreId();
      if (isClosed || generation != _requestGeneration) return;
      final filter = SalesOrderListMapper.toFilterInput(
        preset: _preset,
        timeFilter: _timeFilter,
        lifecycleFilter: _lifecycleFilter,
        settlementFilter: _settlementFilter,
        postSaleFilter: _postSaleFilter,
        eInvoiceFilter: _eInvoiceFilter,
        now: _nowBuilder() ?? DateTime.now(),
        storeId: storeId,
      );
      if (filter == null) return;
      final result = await _callRepo(
        queryText: _query,
        cursor: cursor,
        pageSize: 50,
        filter: filter,
      );
      if (isClosed || generation != _requestGeneration) return;
      final incoming = result.page.items.map(SalesOrderListMapper.toVm).toList(growable: false);
      final merged = _mergeUniqueById(current.items, incoming);
      // Q4: loadMore giữ nguyên tabCounts và totalMatching của lần tải đầu.
      emit(
        SalesOrderListLoaded(
          items: merged,
          hasMore: result.page.hasMore,
          nextCursor: result.page.nextCursor,
          requestGeneration: current.requestGeneration,
          totalMatching: current.totalMatching,
          isDefaultScopeEmpty: merged.isEmpty && _isDefaultScope,
          query: _query,
          preset: _preset,
          timeFilter: _timeFilter,
          lifecycleFilter: _lifecycleFilter,
          settlementFilter: _settlementFilter,
          postSaleFilter: _postSaleFilter,
          eInvoiceFilter: _eInvoiceFilter,
          tabCounts: current.tabCounts,
        ),
      );
    } catch (_) {
      if (isClosed || generation != _requestGeneration) return;
      emit(_withLoadMoreError(current, 'Không thể tải thêm đơn hàng. Vui lòng thử lại.'));
    }
  }

  Future<PagedSalesOrderListDto> _callRepo({
    required String? queryText,
    required String? cursor,
    required int pageSize,
    required SalesOrderListFilterInput filter,
  }) {
    final q = queryText;
    if (q == null || q.isEmpty) {
      return _repository.list(
        cursor: cursor,
        pageSize: pageSize,
        filter: filter,
      );
    }
    return _repository.search(
      searchText: q,
      cursor: cursor,
      pageSize: pageSize,
      filter: filter,
    );
  }

  SalesOrderListLoaded _toLoadedState({
    required PagedSalesOrderListDto result,
    required int generation,
    required SalesOrderTabCounts? tabCounts,
  }) {
    final items = result.page.items.map(SalesOrderListMapper.toVm).toList(growable: false);
    final total = result.totalMatching ?? items.length;
    return SalesOrderListLoaded(
      items: items,
      hasMore: result.page.hasMore,
      nextCursor: result.page.nextCursor,
      requestGeneration: generation,
      totalMatching: total,
      isDefaultScopeEmpty: items.isEmpty && _isDefaultScope,
      query: _query,
      preset: _preset,
      timeFilter: _timeFilter,
      lifecycleFilter: _lifecycleFilter,
      settlementFilter: _settlementFilter,
      postSaleFilter: _postSaleFilter,
      eInvoiceFilter: _eInvoiceFilter,
      tabCounts: tabCounts,
    );
  }

  SalesOrderListLoaded _withLoadMoreError(SalesOrderListLoaded current, String message) {
    return SalesOrderListLoaded(
      items: current.items,
      hasMore: current.hasMore,
      nextCursor: current.nextCursor,
      isRefreshing: false,
      isLoadingMore: false,
      loadMoreError: message,
      requestGeneration: current.requestGeneration,
      totalMatching: current.totalMatching,
      isDefaultScopeEmpty: current.isDefaultScopeEmpty,
      query: _query,
      preset: _preset,
      timeFilter: _timeFilter,
      lifecycleFilter: _lifecycleFilter,
      settlementFilter: _settlementFilter,
      postSaleFilter: _postSaleFilter,
      eInvoiceFilter: _eInvoiceFilter,
      tabCounts: current.tabCounts,
    );
  }

  List<SalesOrderListItemVm> _mergeUniqueById(
    List<SalesOrderListItemVm> existing,
    List<SalesOrderListItemVm> incoming,
  ) {
    final seen = <String>{for (final item in existing) item.salesOrderId};
    final merged = <SalesOrderListItemVm>[...existing];
    for (final item in incoming) {
      if (seen.add(item.salesOrderId)) merged.add(item);
    }
    return merged;
  }

  bool get _isDefaultScope {
    final query = _query;
    return (query == null || query.isEmpty) &&
        _preset == SalesOrderSavedSearchPreset.all &&
        _timeFilter == SalesOrderListTimeFilter.all &&
        _lifecycleFilter == SalesOrderListLifecycleFilter.all &&
        _settlementFilter == SalesOrderListSettlementFilter.all &&
        _postSaleFilter == SalesOrderListPostSaleFilter.all &&
        _eInvoiceFilter == SalesOrderListEInvoiceFilter.all;
  }

  SalesOrderListError _error(String message) {
    return SalesOrderListError(
      message,
      query: _query,
      preset: _preset,
      timeFilter: _timeFilter,
      lifecycleFilter: _lifecycleFilter,
      settlementFilter: _settlementFilter,
      postSaleFilter: _postSaleFilter,
      eInvoiceFilter: _eInvoiceFilter,
      tabCounts: null,
    );
  }
}
