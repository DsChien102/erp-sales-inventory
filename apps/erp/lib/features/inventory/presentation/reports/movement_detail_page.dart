import 'package:erp/features/inventory/logic/reports/movement_detail_cubit.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/reports/movement_detail_dialog.dart';
import 'package:erp/features/inventory/presentation/reports/movement_detail_narrow.dart';
import 'package:erp/features/inventory/presentation/reports/reports_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// SCR-056: Chi tiết biến động kho (rẽ hộp 640 / trang iPhone).
class MovementDetailPage extends StatelessWidget {
  const MovementDetailPage({
    super.key,
    required this.movementId,
    this.onOpenSource,
    this.onBack,
  });

  final String movementId;
  final ValueChanged<String>? onOpenSource;
  final VoidCallback? onBack;

  void _back(BuildContext context) {
    if (onBack != null) {
      onBack!();
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/warehouse/reports/stock');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDialog = InventorySubrouteScope.maybeOf(context)?.isDialog ?? false;
    return BlocProvider(
      create: (ctx) => MovementDetailCubit(
        resolveReportsRepository(ctx),
        movementId,
      )..load(),
      child: Builder(
        builder: (ctx) => isDialog
            ? MovementDetailDialog(
                onClose: () => _back(ctx),
                onOpenSource: onOpenSource,
              )
            : MovementDetailNarrow(
                onBack: () => _back(ctx),
                onOpenSource: onOpenSource,
              ),
      ),
    );
  }
}
