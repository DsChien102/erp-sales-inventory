import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../data/stock/stock_models.dart';
import '../../data/stock/stock_repository.dart';
import '../../logic/inventory_format.dart' as fmt;
import '../../logic/hub/warehouse_layout.dart';
import '../../logic/stock/stale_watcher.dart';
import '../../logic/stock/stock_list_cubit.dart';
import '../../logic/stock/stock_list_rules.dart';
import '../hub/warehouse_tabs.dart';
import '../hub/warehouse_web_frame.dart';
import 'stock_list_narrow.dart';
import 'stock_list_wide.dart';

/// Giữ tên hàm cũ để `stock_detail_page.dart` không gãy import.
String formatStockContextAsOf(DateTime asOf) => fmt.formatStockContextAsOf(asOf);

/// SCR-001: Tồn kho & khả dụng — rẽ `StockListWide` (>= 1024) / `StockListNarrow`.
/// Giữ chung một `StockListCubit`, `TextEditingController`, `FocusNode` khi đổi bề ngang (Q24).
class StockListPage extends StatelessWidget {
  final StaleWatcher? stale;
  final StockFilter? initialFilter;
  final String? initialQuery;
  final bool autofocusSearch;

  const StockListPage({
    super.key,
    this.stale,
    this.initialFilter,
    this.initialQuery,
    this.autofocusSearch = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = StockListCubit(
          repository: getIt<StockRepository>(),
          stale: stale,
        );
        if (initialFilter != null) {
          cubit.setFilter(initialFilter!);
        }
        if (initialQuery != null && initialQuery!.trim().isNotEmpty) {
          cubit.setQuery(initialQuery!);
        }
        cubit.load();
        return cubit;
      },
      child: _StockListView(
        initialQuery: initialQuery,
        autofocusSearch: autofocusSearch,
      ),
    );
  }
}

class _StockListView extends StatefulWidget {
  const _StockListView({
    this.initialQuery,
    required this.autofocusSearch,
  });

  final String? initialQuery;
  final bool autofocusSearch;

  @override
  State<_StockListView> createState() => _StockListViewState();
}

class _StockListViewState extends State<_StockListView>
    with WidgetsBindingObserver {
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _searchController = TextEditingController(text: widget.initialQuery ?? '');
    _searchFocusNode = FocusNode();
    if (widget.autofocusSearch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchFocusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<StockListCubit>().checkStale();
    }
  }

  void _backToHub(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go('/warehouse');
    }
  }

  Future<void> _openDetail(
    BuildContext context,
    StockOverviewItem item,
  ) async {
    final cubit = context.read<StockListCubit>();
    await context.push('/warehouse/stock/${item.productId}', extra: item.name);
    if (mounted) {
      cubit.checkStale();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<StockListCubit>();
    final state = cubit.state;
    final wide = warehouseUsesWebLayout(MediaQuery.sizeOf(context));

    if (wide) {
      return WarehouseWebFrame(
        active: WarehouseTab.stock,
        fillChild: true,
        child: StockListWide(
          cubit: cubit,
          state: state,
          searchController: _searchController,
          searchFocusNode: _searchFocusNode,
          onOpenDetail: (item) => _openDetail(context, item),
        ),
      );
    }

    return StockListNarrow(
      cubit: cubit,
      state: state,
      searchController: _searchController,
      searchFocusNode: _searchFocusNode,
      onBack: () => _backToHub(context),
      onOpenDetail: (item) => _openDetail(context, item),
    );
  }
}
