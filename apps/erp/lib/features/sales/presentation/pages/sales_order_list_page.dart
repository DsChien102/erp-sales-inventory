import 'dart:async';

import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/logic/sales_order_list_cubit.dart';
import 'package:erp/features/sales/logic/sales_order_list_item_vm.dart';
import 'package:erp/features/sales/logic/sales_order_list_state.dart';
import 'package:erp/features/sales/logic/sales_order_list_view.dart';
import 'package:erp/features/sales/presentation/navigation/sales_typed_routes.dart';
import 'package:erp/features/sales/presentation/support/i_sales_active_store_context.dart';
import 'package:erp/features/sales/presentation/widgets/orders/sales_order_filter_sheet.dart';
import 'package:erp/features/sales/presentation/widgets/orders/sales_order_list_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/orders/sales_order_list_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

/// SG-08 — Danh sách đơn hàng (`/orders`).
class SalesOrderListPage extends StatefulWidget {
  const SalesOrderListPage({super.key, this.now});

  final DateTime Function()? now;

  @override
  State<SalesOrderListPage> createState() => _SalesOrderListPageState();
}

class _SalesOrderListPageState extends State<SalesOrderListPage> {
  late final SalesOrderListCubit _cubit;
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _cubit = SalesOrderListCubit(
      repository: GetIt.instance<SalesOrderRepository>(),
      activeStoreContext: _SalesActiveStoreAdapter(
        GetIt.instance<SessionController>(),
      ),
      nowBuilder: widget.now,
    )..load(isRefresh: true);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _cubit.close();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      _cubit.searchByKeyword(value);
    });
  }

  void _onSearchSubmitted(String value) {
    _searchDebounce?.cancel();
    _cubit.searchByKeyword(value);
  }

  void _onClearSearch() {
    _searchDebounce?.cancel();
    _cubit.clearSearch();
  }

  Future<void> _openFilterSheet(SalesOrderListState state) async {
    final result = await showSalesOrderFilterSheet(
      context,
      initial: state.filters,
      initialCount: state is SalesOrderListLoaded ? state.totalMatching : null,
      count: _cubit.countMatching,
    );
    if (result == null || !mounted) return;
    await _cubit.applySheetFilters(result);
  }

  void _openCreateOrder() {
    const SalesComposeRoute().push(context);
  }

  Future<void> _openOrderDetail(SalesOrderListItemVm item) async {
    await SalesOrderDetailRoute(orderId: item.salesOrderId).push<void>(context);
    if (mounted) await _cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = ordersUseWebLayout(MediaQuery.sizeOf(context));
    final currentNow = (widget.now ?? DateTime.now)();

    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<SalesOrderListCubit, SalesOrderListState>(
        builder: (context, state) {
          if (isWeb) {
            return SalesOrderListWide(
              state: state,
              now: currentNow,
              searchController: _searchController,
              onSearchChanged: _onSearchChanged,
              onSearchSubmitted: _onSearchSubmitted,
              onClearSearch: _onClearSearch,
              onPreset: _cubit.selectPreset,
              onOpenFilters: () => _openFilterSheet(state),
              onApplyFilters: _cubit.applySheetFilters,
              onRefresh: _cubit.refresh,
              onRetry: _cubit.refresh,
              onLoadMore: _cubit.loadMore,
              onClearFilters: _cubit.clearFilters,
              onOpenOrder: _openOrderDetail,
              onCreateOrder: _openCreateOrder,
              onBlockedBack: () => context.go('/'),
            );
          }

          return SalesOrderListNarrow(
            state: state,
            now: currentNow,
            searchController: _searchController,
            onSearchChanged: _onSearchChanged,
            onSearchSubmitted: _onSearchSubmitted,
            onClearSearch: _onClearSearch,
            onPreset: _cubit.selectPreset,
            onOpenFilters: () => _openFilterSheet(state),
            onRefresh: _cubit.refresh,
            onRetry: _cubit.refresh,
            onLoadMore: _cubit.loadMore,
            onClearFilters: _cubit.clearFilters,
            onOpenOrder: _openOrderDetail,
            onCreateOrder: _openCreateOrder,
            onBlockedBack: () => context.go('/'),
          );
        },
      ),
    );
  }
}

final class _SalesActiveStoreAdapter implements ISalesActiveStoreContext {
  const _SalesActiveStoreAdapter(this._inner);

  final SessionController _inner;

  @override
  String? get activeStoreId => _inner.activeStoreId;

  @override
  Future<String> requireActiveStoreId() => _inner.requireActiveStoreId();
}
