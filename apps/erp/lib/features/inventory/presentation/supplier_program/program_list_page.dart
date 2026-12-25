import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_list_cubit.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_list_state.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_router_refresh.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_filter_sheet.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_list_narrow.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_list_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../patterns/inventory_meta_text.dart';

class ProgramListPage extends StatelessWidget {
  final String? initialSupplierId;
  final ProgramStatus? initialStatus;

  const ProgramListPage({
    super.key,
    this.initialSupplierId,
    this.initialStatus,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProgramListCubit(
        repository: getIt<SupplierProgramRepository>(),
        initialSupplierId: initialSupplierId,
        initialStatus: initialStatus,
      )..load(),
      child: const _ProgramListView(),
    );
  }
}

class _ProgramListView extends StatefulWidget {
  const _ProgramListView();

  @override
  State<_ProgramListView> createState() => _ProgramListViewState();
}

class _ProgramListViewState extends State<_ProgramListView>
    with InventoryRouterRefresh<_ProgramListView> {
  String? _lastPath;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lastPath = GoRouter.maybeOf(context)
        ?.routerDelegate
        .currentConfiguration
        .uri
        .path;
  }

  @override
  void onRouteStackChanged() {
    final currentPath = GoRouter.maybeOf(context)
        ?.routerDelegate
        .currentConfiguration
        .uri
        .path;
    final wasChild = _lastPath != null &&
        _lastPath!.startsWith('/warehouse/supplier-programs/');
    _lastPath = currentPath;
    if (wasChild && currentPath == '/warehouse/supplier-programs') {
      context.read<ProgramListCubit>().refresh();
    }
  }

  void _backToHub(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go('/warehouse');
    }
  }

  void _goToCosting(BuildContext context) {
    context.go('/warehouse/costing');
  }

  Future<void> _openCreate(BuildContext context, ProgramListState state) async {
    final cubit = context.read<ProgramListCubit>();
    final supId = state.supplierId;
    final route = supId != null && supId.isNotEmpty
        ? '/warehouse/supplier-programs/new?supplierId=$supId'
        : '/warehouse/supplier-programs/new';
    await context.push(route);
    if (mounted) {
      await cubit.refresh();
    }
  }

  Future<void> _openDetail(BuildContext context, ProgramRow row) async {
    final cubit = context.read<ProgramListCubit>();
    await context.push('/warehouse/supplier-programs/${row.id}');
    if (mounted) {
      await cubit.refresh();
    }
  }

  Future<void> _openRebate(BuildContext context, ProgramRow row) async {
    final cubit = context.read<ProgramListCubit>();
    await context.push('/warehouse/supplier-programs/${row.id}/rebate');
    if (mounted) {
      await cubit.refresh();
    }
  }

  Future<void> _pickSupplier(
    BuildContext context,
    ProgramListCubit cubit,
    ProgramListState state,
  ) async {
    final picked = await showProgramFilterSheet(
      context: context,
      title: 'Nhà cung cấp',
      items: [
        for (final s in state.supplierOptions)
          ProgramFilterItem(id: s.partnerId, label: s.displayName),
      ],
      selectedId: state.supplierId,
    );
    if (picked == null) return;
    cubit.setSupplier(picked.isEmpty ? null : picked);
  }

  Future<void> _pickProduct(
    BuildContext context,
    ProgramListCubit cubit,
    ProgramListState state,
  ) async {
    final picked = await showProgramFilterSheet(
      context: context,
      title: 'Sản phẩm',
      items: [
        for (final p in state.productOptions)
          ProgramFilterItem(
            id: p.productId,
            label: p.name,
            subtitle: joinMeta([p.code, p.baseUom]),
          ),
      ],
      selectedId: state.productId,
    );
    if (picked == null) return;
    cubit.setProduct(picked.isEmpty ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final wide = warehouseUsesWebLayout(MediaQuery.sizeOf(context));
    final cubit = context.read<ProgramListCubit>();

    return BlocBuilder<ProgramListCubit, ProgramListState>(
      builder: (context, state) {
        if (wide) {
          return ProgramListWide(
            state: state,
            onCrumb: () => _goToCosting(context),
            onCreate: () => _openCreate(context, state),
            onRetry: cubit.load,
            onQueryChanged: cubit.setQuery,
            onSupplierChanged: cubit.setSupplier,
            onProductChanged: cubit.setProduct,
            onStatusChanged: cubit.setStatus,
            onClearFilters: cubit.clearFilters,
            onOpenDetail: (row) => _openDetail(context, row),
            onOpenRebate: (row) => _openRebate(context, row),
          );
        }
        return ProgramListNarrow(
          state: state,
          onBack: () => _backToHub(context),
          onSwitchToCost: () => _goToCosting(context),
          onCreate: () => _openCreate(context, state),
          onRetry: cubit.load,
          onQueryChanged: cubit.setQuery,
          onOpenSupplierFilter: () => _pickSupplier(context, cubit, state),
          onOpenProductFilter: () => _pickProduct(context, cubit, state),
          onClearSupplier: () => cubit.setSupplier(null),
          onClearProduct: () => cubit.setProduct(null),
          onClearFilters: cubit.clearFilters,
          onStatusChanged: cubit.setStatus,
          onOpenDetail: (row) => _openDetail(context, row),
        );
      },
    );
  }
}
