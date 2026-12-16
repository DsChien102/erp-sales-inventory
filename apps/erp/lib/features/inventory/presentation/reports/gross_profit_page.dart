import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/logic/reports/gross_profit_cubit.dart';
import 'package:erp/features/inventory/logic/reports/gross_profit_state.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/presentation/reports/gross_profit_narrow.dart';
import 'package:erp/features/inventory/presentation/reports/gross_profit_wide.dart';
import 'package:erp/features/inventory/presentation/reports/reports_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Báo cáo lãi gộp (SCR-055): rẽ bố cục web ≥ 1024 / iPhone < 1024 (Q4).
class GrossProfitPage extends StatelessWidget {
  const GrossProfitPage({
    super.key,
    this.initialPeriod,
    this.initialMode = GrossProfitMode.product,
    this.onOpenOrder,
    this.onBack,
    this.clock,
    this.initiallyOpenPeriod = false,
    this.initialSelectedProductId,
  });

  final ReportPeriod? initialPeriod;
  final GrossProfitMode initialMode;
  final ValueChanged<String>? onOpenOrder;
  final VoidCallback? onBack;
  final DateTime Function()? clock;
  final bool initiallyOpenPeriod;
  final String? initialSelectedProductId;

  @override
  Widget build(BuildContext context) {
    final now = clock ?? DateTime.now;
    final today = now();
    return BlocProvider(
      create: (ctx) => GrossProfitCubit(
        resolveReportsRepository(ctx),
        initialPeriod ?? ReportPeriod.thisMonth(today),
        initialMode,
      )..load(),
      child: Builder(
        builder: (ctx) {
          void back() {
            if (onBack != null) {
              onBack!();
              return;
            }
            ctx.go('/warehouse');
          }

          void openOrder(GrossProfitOrderRow row) {
            if (onOpenOrder != null) {
              onOpenOrder!(row.orderId);
              return;
            }
            ctx.push('/sales/orders/${row.orderId}');
          }

          if (warehouseUsesWebLayout(MediaQuery.sizeOf(ctx))) {
            return GrossProfitWide(
              onOpenOrder: openOrder,
              clock: now,
              initiallyOpenPeriod: initiallyOpenPeriod,
              initialSelectedProductId: initialSelectedProductId,
            );
          }
          return GrossProfitNarrow(
            onOpenOrder: openOrder,
            onBack: back,
            clock: now,
          );
        },
      ),
    );
  }
}
