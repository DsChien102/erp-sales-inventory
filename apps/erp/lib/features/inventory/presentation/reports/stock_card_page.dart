import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/logic/reports/stock_card_cubit.dart';
import 'package:erp/features/inventory/presentation/reports/reports_ui.dart';
import 'package:erp/features/inventory/presentation/reports/stock_card_narrow.dart';
import 'package:erp/features/inventory/presentation/reports/stock_card_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// SCR-055: Thẻ kho của một sản phẩm (rẽ web / iPhone).
class StockCardPage extends StatelessWidget {
  const StockCardPage({
    super.key,
    required this.productId,
    this.initialPeriod,
    this.fromStock = false,
    this.initialName,
    this.onOpenMovement,
    this.onBack,
    this.clock,
    this.initialHighlightedMovementId,
  });

  final String productId;
  final ReportPeriod? initialPeriod;

  /// `?back=stock` ⇒ quay lại màn tồn kho của sản phẩm.
  final bool fromStock;

  /// Tên sản phẩm truyền qua `extra` để hiện ngay lúc đang tải (Q1b, Q7a).
  final String? initialName;
  final ValueChanged<StockCardLine>? onOpenMovement;
  final VoidCallback? onBack;
  final DateTime Function()? clock;
  final String? initialHighlightedMovementId;

  void _back(BuildContext context, ReportPeriod period) {
    if (onBack != null) {
      onBack!();
      return;
    }
    if (fromStock) {
      context.go('/warehouse/stock/$productId');
      return;
    }
    if (context.canPop()) {
      context.pop();
      return;
    }
    final query = Uri(queryParameters: period.toQuery()).query;
    context.go('/warehouse/reports/stock?$query');
  }

  @override
  Widget build(BuildContext context) {
    final nowFn = clock ?? DateTime.now;
    final today = nowFn();
    return BlocProvider(
      create: (ctx) => StockCardCubit(
        resolveReportsRepository(ctx),
        productId,
        initialPeriod ?? ReportPeriod.thisMonth(today),
      )..load(),
      child: Builder(
        builder: (ctx) {
          final period = ctx.watch<StockCardCubit>().state.period;
          return warehouseUsesWebLayout(MediaQuery.sizeOf(ctx))
              ? StockCardWide(
                  fromStock: fromStock,
                  initialName: initialName,
                  initialHighlightedMovementId: initialHighlightedMovementId,
                  onBack: () => _back(ctx, period),
                  clock: nowFn,
                  onOpenMovement: onOpenMovement == null
                      ? null
                      : (line) async => onOpenMovement!(line),
                )
              : StockCardNarrow(
                  onBack: () => _back(ctx, period),
                  clock: nowFn,
                  onOpenMovement: onOpenMovement,
                );
        },
      ),
    );
  }
}
