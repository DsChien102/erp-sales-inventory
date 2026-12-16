import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/logic/reports/report_view.dart';
import 'package:flutter/material.dart';

/// Q13: Dải trắng trên cùng của báo cáo iPhone Lãi gộp / NCC (`.t7gpm-top`, `t7.css:2560-2567`).
class ReportNarrowTop extends StatelessWidget {
  const ReportNarrowTop({
    super.key,
    required this.period,
    required this.today,
    this.asOf,
    required this.onPickPeriod,
    this.bottom,
  });

  final ReportPeriod period;
  final DateTime today;
  final DateTime? asOf;
  final VoidCallback onPickPeriod;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final range = reportPeriodRange(period);
    final info = asOf == null
        ? range
        : '$range · đến ${reportAsOfShort(period, asOf!, today)}';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), // t7.css:2560
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Material(
                color: colors.surface,
                borderRadius: BorderRadius.circular(17), // t7.css:2562
                child: InkWell(
                  key: const Key('report_narrow_period_pill'),
                  onTap: onPickPeriod,
                  borderRadius: BorderRadius.circular(17),
                  child: Container(
                    height: 34, // t7.css:2562
                    padding: const EdgeInsets.symmetric(horizontal: 8), // tuned to fit single-line as-of on 390
                    decoration: BoxDecoration(
                      border: Border.all(color: colors.borderDefault),
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        VIcon(
                          icon: VIcons.calendar,
                          size: 16, // t7.css:2563
                          color: colors.textSecondary,
                        ),
                        const SizedBox(width: 4), // tuned from 6 to fit as-of on 390
                        Text(
                          reportPeriodLabel(period, today: today),
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13, // t7.css:2562
                            height: 1.55,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 4), // tuned from 6 to fit as-of on 390
                        VIcon(
                          icon: VIcons.chevronDown,
                          size: 16, // t7.css:2563
                          color: colors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8), // tuned from 10 to fit as-of on 390
              Expanded(
                child: Text(
                  info,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.caption.copyWith(
                    fontSize: 12, // t7.css:2564
                    height: 16 / 12, // t7.css:2564
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (bottom != null) ...[
            const SizedBox(height: 10), // t7.css:2560
            bottom!,
          ],
        ],
      ),
    );
  }
}
