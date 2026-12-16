import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/logic/reports/stock_report_cubit.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/presentation/reports/reports_ui.dart';
import 'package:erp/features/inventory/presentation/reports/stock_report_narrow.dart';
import 'package:erp/features/inventory/presentation/reports/stock_report_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// SCR-055: Báo cáo nhập – xuất – tồn (rẽ web / iPhone).
class StockReportPage extends StatelessWidget {
  const StockReportPage({
    super.key,
    this.initialPeriod,
    this.onOpenProduct,
    this.onBack,
    this.clock,
    this.initiallyOpenPeriod = false,
    this.initialCustomExpanded = false,
  });

  final ReportPeriod? initialPeriod;

  /// Mở thẻ kho của sản phẩm với kỳ đang xem.
  final void Function(StockReportRow row, ReportPeriod period)? onOpenProduct;
  final VoidCallback? onBack;
  final DateTime Function()? clock;
  final bool initiallyOpenPeriod;
  final bool initialCustomExpanded;

  void _back(BuildContext context) {
    if (onBack != null) {
      onBack!();
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/warehouse');
    }
  }

  void _open(BuildContext context, StockReportRow row, ReportPeriod period) {
    if (onOpenProduct != null) {
      onOpenProduct!(row, period);
      return;
    }
    final query = Uri(queryParameters: period.toQuery()).query;
    context.push(
      '/warehouse/reports/stock/${row.productId}?$query',
      extra: row.name,
    );
  }

  @override
  Widget build(BuildContext context) {
    final nowFn = clock ?? DateTime.now;
    final today = nowFn();
    return BlocProvider(
      create: (ctx) => StockReportCubit(
        resolveReportsRepository(ctx),
        initialPeriod ?? ReportPeriod.thisMonth(today),
      )..load(),
      child: Builder(
        builder: (ctx) => warehouseUsesWebLayout(MediaQuery.sizeOf(ctx))
            ? StockReportWide(
                onOpenProduct: (row, period) => _open(ctx, row, period),
                clock: nowFn,
                initiallyOpenPeriod: initiallyOpenPeriod,
                initialCustomExpanded: initialCustomExpanded,
              )
            : StockReportNarrow(
                onOpenProduct: (row, period) => _open(ctx, row, period),
                onBack: () => _back(ctx),
                clock: nowFn,
              ),
      ),
    );
  }
}
