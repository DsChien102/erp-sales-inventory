import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/costing/costing_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/logic/costing/cost_result_view.dart';
import 'package:erp/features/inventory/presentation/costing/cost_overview_page.dart';
import 'package:erp/features/inventory/presentation/costing/cost_result_page.dart';
import 'package:erp/features/inventory/presentation/costing/cost_run_page.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_tab_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

Widget _withRepository(CostingRepository? repository, Widget child) {
  if (repository == null) return child;
  return RepositoryProvider<CostingRepository>.value(
    value: repository,
    child: child,
  );
}

DateTime? _parseYearMonth(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  final parts = raw.split('-');
  if (parts.length != 2) return null;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  if (year == null || month == null || month < 1 || month > 12) return null;
  return DateTime(year, month, 1);
}

int? _productCount() {
  if (!getIt.isRegistered<WarehouseHubRepository>()) return null;
  return getIt<WarehouseHubRepository>().lastSummary?.productCount;
}

List<RouteBase> costingRoutes({CostingRepository? repository}) {
  return [
    GoRoute(
      path: '/warehouse/costing',
      name: 'warehouse.costing',
      pageBuilder: (context, state) => WarehouseTabPage(
        key: state.pageKey,
        name: state.name,
        child: _withRepository(
          repository,
          CostOverviewPage(
            onOpenRun: (row) => context.push('/warehouse/costing/runs/${row.runId}'),
            onCreateRunWithPeriod: (kind, period) {
              final periodParam = period != null
                  ? '&period=${period.year}-${period.month.toString().padLeft(2, '0')}'
                  : '';
              context.push('/warehouse/costing/new?kind=${kind.wire}$periodParam');
            },
            onBack: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                context.go('/warehouse');
              }
            },
          ),
        ),
      ),
      routes: [
        GoRoute(
          path: 'new',
          builder: (context, state) {
            final kind = CostRunKind.fromWire(
              state.uri.queryParameters['kind'],
            );
            final initialPeriod = _parseYearMonth(
              state.uri.queryParameters['period'],
            );
            return _withRepository(
              repository,
              CostRunPage(
                kind: kind,
                initialPeriod: initialPeriod,
                productCount: _productCount(),
                onBack: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    context.go('/warehouse/costing');
                  }
                },
              ),
            );
          },
        ),
        // Anh em của runs/:runId — khai báo trước để /result mở hộp trên tab (Q1c, B5).
        GoRoute(
          path: 'runs/:runId/result',
          name: 'warehouse.costing.result',
          pageBuilder: (context, state) {
            final runId = state.pathParameters['runId']!;
            final published = state.extra is CostPublished;
            return InventorySubroutePage(
              key: state.pageKey,
              name: state.name,
              maxWidth: 560,
              topInset: 72, // shell.css:112 (16) + t7.css:1427 (56)
              centerWithinBounds: true,
              background: context.vColors.background,
              shadow: const [
                BoxShadow(
                  offset: Offset(0, 8),
                  blurRadius: 24,
                  color: Color(0x1F0E1116),
                ),
              ],
              child: _withRepository(
                repository,
                CostResultPage(
                  runId: runId,
                  published: published,
                  onClose: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      context.go('/warehouse/costing');
                    }
                  },
                  onToCosting: () => context.go('/warehouse/costing'),
                ),
              ),
            );
          },
        ),
        GoRoute(
          path: 'runs/:runId',
          builder: (context, state) {
            final runId = state.pathParameters['runId']!;
            return _withRepository(
              repository,
              CostRunPage(
                runId: runId,
                kind: CostRunKind.midPeriod,
                productCount: _productCount(),
                onBack: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    context.go('/warehouse/costing');
                  }
                },
              ),
            );
          },
        ),
      ],
    ),
  ];
}
