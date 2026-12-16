import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/costing/costing_repository.dart';
import 'package:erp/features/inventory/logic/costing/cost_result_view.dart';
import 'package:erp/features/inventory/logic/costing/cost_run_cubit.dart';
import 'package:erp/features/inventory/logic/costing/cost_run_state.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/presentation/costing/cost_run_narrow.dart';
import 'package:erp/features/inventory/presentation/costing/cost_run_sheets.dart'
    show showCostCompareSheet;
import 'package:erp/features/inventory/presentation/costing/cost_run_wide.dart';
import 'package:erp/features/inventory/presentation/costing/widgets/cost_compare_dialog.dart';
import 'package:erp/features/inventory/presentation/costing/widgets/cost_detail_sheet.dart';
import 'package:erp/features/inventory/presentation/costing/widgets/cost_products_sheet.dart';
import 'package:erp/features/inventory/presentation/costing/widgets/cost_publish_dialog.dart';
import 'package:erp/features/inventory/presentation/costing/widgets/cost_publish_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// SCR-074: Chốt kỳ / Cập nhật giá vốn.
class CostRunPage extends StatelessWidget {
  const CostRunPage({
    super.key,
    this.runId,
    required this.kind,
    this.initialPeriod,
    this.productCount,
    this.onNavigate,
    this.onBack,
  });

  final String? runId;
  final CostRunKind kind;
  final DateTime? initialPeriod;
  final int? productCount;
  final ValueChanged<String>? onNavigate;
  final VoidCallback? onBack;

  CostingRepository _resolveRepo(BuildContext context) {
    try {
      return context.read<CostingRepository>();
    } catch (_) {
      return getIt<CostingRepository>();
    }
  }

  DateTime _defaultPeriod() {
    if (initialPeriod != null) return initialPeriod!;
    final now = DateTime.now();
    if (kind == CostRunKind.periodClose) {
      return DateTime(now.year, now.month - 1, 1);
    }
    return DateTime(now.year, now.month, 1);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) {
        final cubit = CostRunCubit(_resolveRepo(ctx));
        if (runId != null && runId!.isNotEmpty) {
          cubit.load(runId!);
        } else {
          cubit.startDraft(kind, _defaultPeriod());
        }
        return cubit;
      },
      child: _CostRunView(
        initialRunId: runId,
        productCount: productCount,
        onNavigate: onNavigate,
        onBack: onBack,
      ),
    );
  }
}

class _CostRunView extends StatelessWidget {
  const _CostRunView({
    this.initialRunId,
    this.productCount,
    this.onNavigate,
    this.onBack,
  });

  final String? initialRunId;
  final int? productCount;
  final ValueChanged<String>? onNavigate;
  final VoidCallback? onBack;

  void _navigate(BuildContext context, String path, {Object? extra}) {
    if (onNavigate != null) {
      onNavigate!(path);
      return;
    }
    context.go(path, extra: extra);
  }

  void _handleBack(BuildContext context) {
    if (onBack != null) {
      onBack!();
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go('/warehouse/costing');
    }
  }

  void _handleBlockerAction(
    BuildContext context,
    CostBlocker blocker,
    BlockerView view,
  ) {
    switch (view.action) {
      case CostBlockerAction.closePeriod:
        _navigate(context, '/warehouse/costing/new?kind=PERIOD_CLOSE');
      case CostBlockerAction.midPeriod:
        _navigate(context, '/warehouse/costing/new?kind=MID_PERIOD');
      case CostBlockerAction.stocktakes:
        _navigate(context, '/warehouse/stocktakes');
      case CostBlockerAction.openPendingRun:
        final pendingId = blocker.pendingRunId;
        if (pendingId != null && pendingId.isNotEmpty) {
          _navigate(context, '/warehouse/costing/runs/$pendingId');
        } else {
          _navigate(context, '/warehouse/costing');
        }
      case CostBlockerAction.none:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = warehouseUsesWebLayout(MediaQuery.sizeOf(context));

    return BlocConsumer<CostRunCubit, CostRunState>(
      listenWhen: (prev, next) =>
          prev.phase != next.phase || prev.message != next.message,
      listener: (context, state) {
        if (state.phase == CostRunPhase.published && state.run != null) {
          _navigate(
            context,
            '/warehouse/costing/runs/${state.run!.runId}/result',
            extra: const CostPublished(),
          );
          return;
        }
        if (state.phase == CostRunPhase.discarded) {
          _navigate(context, '/warehouse/costing');
          return;
        }
        if (state.message != null && state.message!.isNotEmpty) {
          VToast.show(
            context,
            title: state.message!,
            message: '',
            type: VToastType.danger,
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<CostRunCubit>();
        final run = state.run;

        if (isWide) {
          return CostRunWide(
            state: state,
            productCount: productCount,
            onCrumb: () => _handleBack(context),
            onCalculate: cubit.calculate,
            onDiscard: cubit.discard,
            onOpenPublishDialog: () {
              if (run == null) return;
              showCostPublishDialog(
                context,
                run: run,
                onConfirm: cubit.publish,
              );
            },
            onOpenCompareDialog: () {
              if (run == null) return;
              showCostCompareDialog(context, run: run);
            },
            onBlockerAction: (b, v) => _handleBlockerAction(context, b, v),
            onRetry: () {
              final id = run?.runId ?? initialRunId;
              if (id != null && id.isNotEmpty) {
                cubit.load(id);
              } else {
                cubit.calculate();
              }
            },
          );
        }

        return CostRunNarrow(
          state: state,
          productCount: productCount,
          onBack: () => _handleBack(context),
          onCalculate: cubit.calculate,
          onDiscard: cubit.discard,
          onOpenPublishSheet: () {
            if (run == null) return;
            showCostPublishSheet(
              context,
              run: run,
              onConfirm: cubit.publish,
            );
          },
          onOpenProductsSheet: () {
            if (run == null) return;
            showCostProductsSheet(context, lines: run.lines);
          },
          onOpenDetailSheet: () {
            if (run == null) return;
            showCostDetailSheet(context, run: run);
          },
          onOpenCompareSheet: () {
            if (run == null) return;
            showCostCompareSheet(context, alt: run.alt);
          },
          onBlockerAction: (b, v) => _handleBlockerAction(context, b, v),
          onRetry: () {
            final id = run?.runId ?? initialRunId;
            if (id != null && id.isNotEmpty) {
              cubit.load(id);
            } else {
              cubit.calculate();
            }
          },
        );
      },
    );
  }
}
