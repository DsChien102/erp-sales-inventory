import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/stock/stock_repository.dart';
import 'package:erp/features/inventory/logic/stock/stale_watcher.dart';
import 'package:erp/features/inventory/logic/stock/stock_detail_cubit.dart';
import 'package:erp/features/inventory/logic/stock/stock_detail_view.dart';
import 'package:erp/features/inventory/presentation/costing/cost_versions_dialog.dart';
import 'package:erp/features/inventory/presentation/costing/cost_versions_sheet.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_detail_narrow.dart';
import 'package:erp/features/inventory/presentation/stock/stock_detail_wide.dart';
import 'package:erp/features/inventory/presentation/stock/stock_lot_sheet.dart';
import 'package:erp/features/inventory/presentation/stock/stock_provenance_sheet.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/supplier_compare_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class StockDetailPage extends StatelessWidget {
  final String productId;
  final String? initialName;
  final String? initialSubtitle;
  final StockDetailView initialView;
  final StaleWatcher? stale;

  const StockDetailPage({
    super.key,
    required this.productId,
    this.initialName,
    this.initialSubtitle,
    this.initialView = StockDetailView.detail,
    this.stale,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => StockDetailCubit(
        repository: getIt<StockRepository>(),
        stale: stale,
      )..load(productId),
      child: _StockDetailHost(
        productId: productId,
        initialName: initialName,
        initialSubtitle: initialSubtitle,
        initialView: initialView,
      ),
    );
  }
}

class _StockDetailHost extends StatefulWidget {
  final String productId;
  final String? initialName;
  final String? initialSubtitle;
  final StockDetailView initialView;

  const _StockDetailHost({
    required this.productId,
    this.initialName,
    this.initialSubtitle,
    required this.initialView,
  });

  @override
  State<_StockDetailHost> createState() => _StockDetailHostState();
}

class _StockDetailHostState extends State<_StockDetailHost>
    with WidgetsBindingObserver {
  late StockDetailView _view;

  @override
  void initState() {
    super.initState();
    _view = widget.initialView;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didUpdateWidget(covariant _StockDetailHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialView != widget.initialView) {
      _view = widget.initialView;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<StockDetailCubit>().checkStale();
    }
  }

  void _back(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go('/warehouse/stock');
    }
  }

  Future<void> _editThreshold(BuildContext context, String productId) async {
    final cubit = context.read<StockDetailCubit>();
    final saved = await context.push<bool>(
      '/warehouse/stock-policy/product/${Uri.encodeComponent(productId)}',
      extra: cubit.state.data?.name,
    );
    if (!mounted) return;
    if (saved == true) {
      await cubit.refresh();
    } else {
      cubit.checkStale();
    }
  }

  void _adjustExpired(BuildContext context, StockDetail detail) {
    final expiredLots = detail.lots.where((l) => l.isExpired).toList();
    final target = expiredLots.length == 1
        ? '/warehouse/stocktakes/new?lotId=${Uri.encodeQueryComponent(expiredLots.first.lotId)}'
        : '/warehouse/stocktakes/new?productId=${Uri.encodeQueryComponent(detail.productId)}';
    context.push(target);
  }

  void _adjustLot(BuildContext context, StockLot lot) {
    context.push(
      '/warehouse/stocktakes/new?lotId=${Uri.encodeQueryComponent(lot.lotId)}',
    );
  }

  void _openStockCard(BuildContext context, String productId, String name) {
    context.push(
      '/warehouse/reports/stock/${Uri.encodeComponent(productId)}?back=stock',
      extra: name,
    );
  }

  void _openReceipt(BuildContext context, String intentId) {
    context.push('/warehouse/receipts/${Uri.encodeComponent(intentId)}');
  }

  Future<void> _openCostVersions(
    BuildContext context,
    StockDetail detail, {
    required bool isDialog,
  }) async {
    final cost = detail.cost;
    if (cost == null) return;
    final router = GoRouter.of(context);
    final runId = isDialog
        ? await showCostVersionsDialog(
            context,
            productId: detail.productId,
            name: detail.name,
            code: detail.code,
            uom: detail.uom,
            method: cost.method,
          )
        : await showCostVersionsSheet(
            context,
            productId: detail.productId,
            name: detail.name,
            uom: detail.uom,
            method: cost.method,
          );
    if (runId != null && runId.isNotEmpty) {
      router.push('/warehouse/costing/runs/${Uri.encodeComponent(runId)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<StockDetailCubit>();
    final state = cubit.state;
    final isDialog = InventorySubrouteScope.maybeOf(context)?.isDialog == true;

    if (isDialog) {
      return StockDetailWide(
        state: state,
        view: _view,
        initialName: widget.initialName,
        initialSubtitle: widget.initialSubtitle,
        onViewChanged: (v) => setState(() => _view = v),
        onClose: () => _back(context),
        onRetry: () => cubit.load(widget.productId),
        onRefresh: cubit.refresh,
        onEditThreshold: () {
          final d = state.data;
          if (d != null) _editThreshold(context, d.productId);
        },
        onAdjustExpired: () {
          final d = state.data;
          if (d != null) _adjustExpired(context, d);
        },
        onAdjustLot: (lot) => _adjustLot(context, lot),
        onOpenCostVersions: () {
          final d = state.data;
          if (d != null) _openCostVersions(context, d, isDialog: true);
        },
        onOpenStockCard: () {
          final d = state.data;
          if (d != null) _openStockCard(context, d.productId, d.name);
        },
        suppliersBuilder: (_) => SupplierCompareWide(
          productId: state.data?.productId ?? widget.productId,
        ),
      );
    }

    return StockDetailNarrow(
      state: state,
      initialName: widget.initialName,
      initialSubtitle: widget.initialSubtitle,
      onBack: () => _back(context),
      onRetry: () => cubit.load(widget.productId),
      onRefresh: cubit.refresh,
      onEditThreshold: () {
        final d = state.data;
        if (d != null) _editThreshold(context, d.productId);
      },
      onAdjustExpired: () {
        final d = state.data;
        if (d != null) _adjustExpired(context, d);
      },
      onTapLot: (lot) {
        final d = state.data;
        if (d == null) return;
        StockLotSheet.show(
          context: context,
          lot: lot,
          productName: d.name,
          uom: d.uom,
          nearDays: d.nearExpiryDays,
          today: DateUtils.dateOnly(d.asOf.toLocal()),
          onAdjustExpired: () => _adjustLot(context, lot),
        );
      },
      onOpenCostVersions: () {
        final d = state.data;
        if (d != null) _openCostVersions(context, d, isDialog: false);
      },
      onCompareSuppliers: () {
        final d = state.data;
        if (d != null) {
          context.push(
            '/warehouse/stock/${Uri.encodeComponent(d.productId)}/suppliers',
          );
        }
      },
      onOpenProvenance: () {
        final d = state.data;
        if (d == null) return;
        final mv = d.latestMovement;
        final canOpenReceipt =
            mv != null && mv.kind == 'RECEIPT' && mv.intentType == 'GOODS_RECEIPT';
        StockProvenanceSheet.show(
          context: context,
          detail: d,
          onOpenReceipt: canOpenReceipt
              ? () => _openReceipt(context, mv.intentId)
              : null,
          onOpenStockCard: () => _openStockCard(context, d.productId, d.name),
        );
      },
    );
  }
}
