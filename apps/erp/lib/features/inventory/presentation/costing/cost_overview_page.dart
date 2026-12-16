import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/costing/costing_repository.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/logic/costing/cost_overview_cubit.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/costing/valuation_view.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/presentation/costing/cost_method_sheet.dart';
import 'package:erp/features/inventory/presentation/costing/cost_overview_narrow.dart';
import 'package:erp/features/inventory/presentation/costing/valuation_wide.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_router_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// SCR-072: Tab Giá trị kho (web) / Giá trị kho (iPhone).
class CostOverviewPage extends StatelessWidget {
  const CostOverviewPage({
    super.key,
    this.onOpenRun,
    this.onCreateRun,
    this.onCreateRunWithPeriod,
    this.onBack,
    this.onOpenProgramRebate,
    this.onOpenProgram,
    this.onCreateProgram,
    this.onOpenAllPrograms,
  });

  final ValueChanged<CostRunRow>? onOpenRun;
  final ValueChanged<CostRunKind>? onCreateRun;
  final void Function(CostRunKind kind, DateTime? period)? onCreateRunWithPeriod;
  final VoidCallback? onBack;
  final ValueChanged<String>? onOpenProgramRebate;
  final ValueChanged<String>? onOpenProgram;
  final VoidCallback? onCreateProgram;
  final VoidCallback? onOpenAllPrograms;

  CostingRepository _resolveRepo(BuildContext context) {
    try {
      return context.read<CostingRepository>();
    } catch (_) {
      return getIt<CostingRepository>();
    }
  }

  SupplierProgramRepository? _resolveProgramsRepo(BuildContext context) {
    try {
      return context.read<SupplierProgramRepository>();
    } catch (_) {
      if (getIt.isRegistered<SupplierProgramRepository>()) {
        return getIt<SupplierProgramRepository>();
      }
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => CostOverviewCubit(
        _resolveRepo(ctx),
        programs: _resolveProgramsRepo(ctx),
      )..load(),
      child: _CostOverviewView(
        onOpenRun: onOpenRun,
        onCreateRun: onCreateRun,
        onCreateRunWithPeriod: onCreateRunWithPeriod,
        onBack: onBack,
        onOpenProgramRebate: onOpenProgramRebate,
        onOpenProgram: onOpenProgram,
        onCreateProgram: onCreateProgram,
        onOpenAllPrograms: onOpenAllPrograms,
      ),
    );
  }
}

class _CostOverviewView extends StatefulWidget {
  const _CostOverviewView({
    this.onOpenRun,
    this.onCreateRun,
    this.onCreateRunWithPeriod,
    this.onBack,
    this.onOpenProgramRebate,
    this.onOpenProgram,
    this.onCreateProgram,
    this.onOpenAllPrograms,
  });

  final ValueChanged<CostRunRow>? onOpenRun;
  final ValueChanged<CostRunKind>? onCreateRun;
  final void Function(CostRunKind kind, DateTime? period)? onCreateRunWithPeriod;
  final VoidCallback? onBack;
  final ValueChanged<String>? onOpenProgramRebate;
  final ValueChanged<String>? onOpenProgram;
  final VoidCallback? onCreateProgram;
  final VoidCallback? onOpenAllPrograms;

  @override
  State<_CostOverviewView> createState() => _CostOverviewViewState();
}

class _CostOverviewViewState extends State<_CostOverviewView>
    with InventoryRouterRefresh<_CostOverviewView> {
  @override
  void onRouteStackChanged() {
    final path = GoRouter.maybeOf(context)?.routerDelegate.currentConfiguration.uri.path;
    if (path == '/warehouse/costing') {
      context.read<CostOverviewCubit>().load();
    }
  }

  void _handleBack(BuildContext context) {
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }
    context.go('/warehouse');
  }

  void _handleOpenRun(BuildContext context, CostRunRow row) {
    if (widget.onOpenRun != null) {
      widget.onOpenRun!(row);
      return;
    }
    context.push('/warehouse/costing/runs/${row.runId}');
  }

  void _handleOpenRunId(BuildContext context, String runId) {
    context.push('/warehouse/costing/runs/$runId');
  }

  void _handleCreateRun(
    BuildContext context,
    CostRunKind kind,
    DateTime? period,
  ) {
    if (widget.onCreateRunWithPeriod != null) {
      widget.onCreateRunWithPeriod!(kind, period);
      return;
    }
    if (widget.onCreateRun != null) {
      widget.onCreateRun!(kind);
      return;
    }
    final periodParam = period != null
        ? '&period=${period.year}-${period.month.toString().padLeft(2, '0')}'
        : '';
    context.push('/warehouse/costing/new?kind=${kind.wire}$periodParam');
  }

  void _handleClosePeriodAction(
    BuildContext context,
    CostOverview data,
    CostCloseAction action,
  ) {
    if (action.isContinue && action.runId != null) {
      final row = data.runs.where((r) => r.runId == action.runId).firstOrNull;
      if (row != null) {
        _handleOpenRun(context, row);
      } else {
        _handleOpenRunId(context, action.runId!);
      }
      return;
    }
    _handleCreateRun(context, CostRunKind.periodClose, data.periodToClose);
  }

  void _handleBlockerAction(
    BuildContext context,
    CostOverview data,
    CostBlockerAction action,
    String? runId,
  ) {
    switch (action) {
      case CostBlockerAction.closePeriod:
        _handleCreateRun(context, CostRunKind.periodClose, data.periodToClose);
      case CostBlockerAction.midPeriod:
        _handleCreateRun(context, CostRunKind.midPeriod, data.openPeriod);
      case CostBlockerAction.stocktakes:
        context.push('/warehouse/stocktakes');
      case CostBlockerAction.openPendingRun:
        if (runId != null && runId.isNotEmpty) {
          _handleOpenRunId(context, runId);
        }
      case CostBlockerAction.none:
        break;
    }
  }

  void _handleOpenRebate(BuildContext context, String programId) {
    if (widget.onOpenProgramRebate != null) {
      widget.onOpenProgramRebate!(programId);
      return;
    }
    context.push('/warehouse/supplier-programs/$programId/rebate');
  }

  void _handleOpenProgram(BuildContext context, String programId) {
    if (widget.onOpenProgram != null) {
      widget.onOpenProgram!(programId);
      return;
    }
    context.push('/warehouse/supplier-programs/$programId');
  }

  void _handleCreateProgram(BuildContext context) {
    if (widget.onCreateProgram != null) {
      widget.onCreateProgram!();
      return;
    }
    context.push('/warehouse/supplier-programs/new');
  }

  void _handleOpenAllPrograms(BuildContext context) {
    if (widget.onOpenAllPrograms != null) {
      widget.onOpenAllPrograms!();
      return;
    }
    context.push('/warehouse/supplier-programs');
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CostOverviewCubit>();
    final state = cubit.state;
    final data = state.data;
    final isWide = warehouseUsesWebLayout(MediaQuery.sizeOf(context));

    if (isWide) {
      return ValuationWide(
        state: state,
        onRetryOverview: cubit.load,
        onRetryPrograms: cubit.reloadPrograms,
        onOpenRun: (row) => _handleOpenRun(context, row),
        onCreateMidPeriod: () =>
            _handleCreateRun(context, CostRunKind.midPeriod, data?.openPeriod),
        onClosePeriodAction: (action) {
          if (data != null) {
            _handleClosePeriodAction(context, data, action);
          }
        },
        onChangeMethod: () {
          if (data != null) {
            showCostMethodSheet(
              context,
              initialMethod: data.method,
              cubit: cubit,
            );
          }
        },
        onBlockerAction: (action, runId) {
          if (data != null) {
            _handleBlockerAction(context, data, action, runId);
          }
        },
        onOpenRebate: (id) => _handleOpenRebate(context, id),
        onCreateProgram: () => _handleCreateProgram(context),
        onOpenProgram: (id) => _handleOpenProgram(context, id),
        onOpenAllPrograms: () => _handleOpenAllPrograms(context),
      );
    }

    return CostOverviewNarrow(
      state: state,
      onBack: () => _handleBack(context),
      onSwitchTab: (index) {
        if (index == 1) {
          context.go('/warehouse/supplier-programs');
        }
      },
      onSelectFilter: cubit.selectFilter,
      onRetry: cubit.load,
      onOpenRun: (row) => _handleOpenRun(context, row),
      onCreateMidPeriod: () =>
          _handleCreateRun(context, CostRunKind.midPeriod, data?.openPeriod),
      onClosePeriodAction: (action) {
        if (data != null) {
          _handleClosePeriodAction(context, data, action);
        }
      },
      onChangeMethod: () {
        if (data != null) {
          showCostMethodSheet(
            context,
            initialMethod: data.method,
            cubit: cubit,
          );
        }
      },
    );
  }
}
