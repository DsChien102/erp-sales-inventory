import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:flutter/material.dart';

/// Dải 4 số đầu trang Chốt kỳ web (Q8a — `.t7cr1-strip`, `t7.css:1382-1384`).
class CostStrip extends StatelessWidget {
  const CostStrip({
    super.key,
    required this.totals,
    this.published = false,
    this.placeholder = false,
  });

  final CostTotals totals;
  final bool published;
  final bool placeholder;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final prefix = published ? 'Đã ghi' : 'Ghi khi công bố';

    final items = [
      (
        'Giá trị tồn cuối',
        placeholder ? '—' : moneyWithSpace(totals.closingValue),
        false,
      ),
      (
        'Giá vốn xuất',
        placeholder ? '—' : moneyWithSpace(totals.cogsValue),
        false,
      ),
      (
        '$prefix · giá vốn xuất',
        placeholder ? '—' : signedMoney(totals.cogsAdjust),
        true,
      ),
      (
        '$prefix · giá trị tồn',
        placeholder ? '—' : signedMoney(totals.valueAdjust),
        true,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12), // t7.css:1382
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20, // t7.css:1383
                    vertical: 14, // t7.css:1383
                  ),
                  decoration: BoxDecoration(
                    color: items[i].$3 ? colors.background : colors.surface, // t7.css:1384
                    border: i > 0
                        ? Border(
                            left: BorderSide(color: colors.borderDefault), // t7.css:1383
                          )
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        items[i].$1,
                        style: VTypography.caption.copyWith(
                          fontSize: 12, // t7.css:1384
                          height: 1.55,
                          fontWeight: FontWeight.w600,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2), // t7.css:1383
                      Text(
                        items[i].$2,
                        style: VTypography.monoNumeric.copyWith(
                          fontSize: 20, // t7.css:1384
                          height: 30 / 20, // t7.css:1384
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
