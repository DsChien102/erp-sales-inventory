import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/logic/reports/supplier_purchase_cubit.dart';
import 'package:erp/features/inventory/presentation/reports/reports_ui.dart';
import 'package:erp/features/inventory/presentation/reports/supplier_purchase_narrow.dart';
import 'package:erp/features/inventory/presentation/reports/supplier_purchase_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Báo cáo nhập hàng theo nhà cung cấp (SCR-055): rẽ web ≥ 1024 / iPhone < 1024 (Q4).
class SupplierPurchasePage extends StatelessWidget {
  const SupplierPurchasePage({
    super.key,
    this.initialPeriod,
    this.onBack,
    this.clock,
    this.initiallyOpenPeriod = false,
    this.initialOpenSupplierId,
  });

  final ReportPeriod? initialPeriod;
  final VoidCallback? onBack;
  final DateTime Function()? clock;
  final bool initiallyOpenPeriod;
  final String? initialOpenSupplierId;

  @override
  Widget build(BuildContext context) {
    final now = clock ?? DateTime.now;
    final today = now();
    return BlocProvider(
      create: (ctx) => SupplierPurchaseCubit(
        resolveReportsRepository(ctx),
        initialPeriod ?? ReportPeriod.thisMonth(today),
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

          if (warehouseUsesWebLayout(MediaQuery.sizeOf(ctx))) {
            return SupplierPurchaseWide(
              clock: now,
              initiallyOpenPeriod: initiallyOpenPeriod,
              initialOpenSupplierId: initialOpenSupplierId,
            );
          }
          return SupplierPurchaseNarrow(
            onBack: back,
            clock: now,
          );
        },
      ),
    );
  }
}
