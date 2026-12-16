import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/reports/reports_repository.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/logic/reports/reports_rules.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:go_router/go_router.dart';

/// Nút "Tháng 11/2026 ▾" + dòng `dd/MM – dd/MM/yyyy · Số liệu đến …` (`.bj15-toolbar`).
class ReportPeriodBar extends StatelessWidget {
  const ReportPeriodBar({
    super.key,
    required this.period,
    this.asOf,
    required this.onTap,
    this.trailing,
    this.today,
  });

  final ReportPeriod period;

  /// Hôm nay để gọi kỳ "Tháng này" là "Tháng MM/yyyy" (`reportPeriodLabel`).
  final DateTime? today;
  final DateTime? asOf;
  final VoidCallback onTap;

  /// Cạnh nút kỳ (web): ví dụ công tắc "Theo sản phẩm | Theo đơn".
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final range = reportPeriodRange(period);
    final text = asOf == null ? range : '$range · Số liệu đến ${asOfText(asOf!)}';
    final button = VButton(
      label: reportPeriodLabel(period, today: today),
      variant: VButtonVariant.secondary,
      leading: VIcons.calendar,
      trailing: VIcons.chevronDown,
      onPressed: onTap,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (trailing != null && inventoryIsWide(context))
          Row(
            children: [
              button,
              const SizedBox(width: VSpacing.space3),
              Flexible(child: trailing!),
            ],
          )
        else
          Align(alignment: Alignment.centerLeft, child: button),
        const SizedBox(height: VSpacing.space2),
        Text(
          text,
          style: VTypography.bodySmall.copyWith(
            color: context.vColors.textSecondary,
            height: 20 / 13,
          ),
        ),
      ],
    );
  }
}

/// Q3: điều hướng giữa 3 báo cáo trong tab Báo cáo, giữ nguyên kỳ.
/// 0 → NXT, 1 → Lãi gộp, 2 → Nhập hàng theo NCC.
void goToReport(BuildContext context, int index, ReportPeriod period) {
  final query = Uri(queryParameters: period.toQuery()).query;
  switch (index) {
    case 0:
      context.go('/warehouse/reports/stock?$query');
    case 1:
      context.go('/warehouse/reports/gross-profit?$query');
    case 2:
      context.go('/warehouse/reports/supplier-purchases?$query');
  }
}

/// Lấy `ReportsRepository` từ cây widget (test) hoặc `getIt` (chạy thật).
ReportsRepository resolveReportsRepository(BuildContext context) {
  try {
    return context.read<ReportsRepository>();
  } catch (_) {
    return getIt<ReportsRepository>();
  }
}

/// `dd/MM/yyyy`.
String reportDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// Ghi chú 13/20 secondary — `.bj15-note`.
class ReportNote extends StatelessWidget {
  const ReportNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: VTypography.bodySmall.copyWith(
        color: context.vColors.textSecondary,
        height: 20 / 13,
      ),
    );
  }
}
