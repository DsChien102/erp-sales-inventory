import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_list_cubit.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_list_state.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_tabs.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_frame.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_router_refresh.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_list_narrow.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_list_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// SCR-042: Danh sách phiên kiểm kê kho.
class StocktakeListPage extends StatelessWidget {
  const StocktakeListPage({
    super.key,
    required this.onOpen,
    required this.onCreate,
    this.onBack,
  });

  final ValueChanged<StocktakeListRow> onOpen;
  final VoidCallback onCreate;
  final VoidCallback? onBack;

  StocktakeRepository _resolveRepo(BuildContext context) {
    try {
      return context.read<StocktakeRepository>();
    } catch (_) {
      return getIt<StocktakeRepository>();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => StocktakeListCubit(
        repository: _resolveRepo(context),
      )..load(),
      child: _StocktakeListView(
        onOpen: onOpen,
        onCreate: onCreate,
        onBack: onBack,
      ),
    );
  }
}

class _StocktakeListView extends StatefulWidget {
  const _StocktakeListView({
    required this.onOpen,
    required this.onCreate,
    this.onBack,
  });

  final ValueChanged<StocktakeListRow> onOpen;
  final VoidCallback onCreate;
  final VoidCallback? onBack;

  @override
  State<_StocktakeListView> createState() => _StocktakeListViewState();
}

class _StocktakeListViewState extends State<_StocktakeListView>
    with InventoryRouterRefresh<_StocktakeListView> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool? _wasCurrent;

  @override
  void onRouteStackChanged() {
    Future.microtask(() {
      if (mounted) {
        context.read<StocktakeListCubit>().load();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isCurrent = ModalRoute.of(context)?.isCurrent;
    if (_wasCurrent == false && isCurrent == true) {
      Future.microtask(() {
        if (mounted) {
          context.read<StocktakeListCubit>().load();
        }
      });
    }
    _wasCurrent = isCurrent;
  }

  void _clearQuery() {
    _searchController.clear();
    context.read<StocktakeListCubit>().clearQuery();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = warehouseUsesWebLayout(MediaQuery.sizeOf(context));
    final cubit = context.read<StocktakeListCubit>();

    return BlocBuilder<StocktakeListCubit, StocktakeListState>(
      builder: (context, state) {
        if (isWide) {
          return WarehouseWebFrame(
            active: WarehouseTab.stocktakes,
            fillChild: true,
            child: StocktakeListWide(
              state: state,
              searchController: _searchController,
              searchFocusNode: _searchFocusNode,
              onQueryChanged: cubit.setQuery,
              onClearQuery: _clearQuery,
              onOpen: widget.onOpen,
              onCreate: widget.onCreate,
              onRetry: cubit.load,
            ),
          );
        }
        return StocktakeListNarrow(
          state: state,
          searchController: _searchController,
          searchFocusNode: _searchFocusNode,
          onQueryChanged: cubit.setQuery,
          onClearQuery: _clearQuery,
          onOpen: widget.onOpen,
          onCreate: widget.onCreate,
          onRetry: cubit.load,
          onBack: widget.onBack,
          onRefresh: cubit.load,
        );
      },
    );
  }
}
