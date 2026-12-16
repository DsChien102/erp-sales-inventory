import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_segmented.dart';
import 'package:erp/features/inventory/presentation/reports/report_period_dropdown.dart';
import 'package:erp/features/inventory/presentation/reports/reports_ui.dart';
import 'package:flutter/material.dart';

const kReportWebSegments = [
  WarehouseSegment(label: 'Nhập – xuất – tồn'),
  WarehouseSegment(label: 'Lãi gộp'),
  WarehouseSegment(label: 'Nhập hàng theo NCC'),
];

/// Q2: Thanh công cụ web dùng chung cho tab Báo cáo (NXT, Lãi gộp, NCC).
/// `.t7k-tool` (`t7.css:1058`, `:1121`).
class ReportWebToolbar extends StatelessWidget {
  const ReportWebToolbar({
    super.key,
    required this.selected,
    required this.period,
    required this.today,
    required this.onPeriod,
    this.trailing,
    this.initiallyOpen = false,
    this.initialCustomExpanded = false,
  });

  final int selected;
  final ReportPeriod period;
  final DateTime today;
  final ValueChanged<ReportPeriod> onPeriod;
  final Widget? trailing;
  final bool initiallyOpen;
  final bool initialCustomExpanded;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // t7.css:1058
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: WarehouseSegmented(
                items: kReportWebSegments,
                selected: selected,
                showCounts: false,
                onSelected: (i) {
                  if (i == selected) return;
                  goToReport(context, i, period);
                },
              ),
            ),
          ),
          const SizedBox(width: 16), // t7.css:1058
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ReportPeriodButton(
                period: period,
                today: today,
                initiallyOpen: initiallyOpen,
                initialCustomExpanded: initialCustomExpanded,
                onChanged: onPeriod,
              ),
              if (trailing != null) ...[
                const SizedBox(width: 12), // t7.css:1121
                trailing!,
              ],
            ],
          ),
        ],
      ),
    );
  }
}
