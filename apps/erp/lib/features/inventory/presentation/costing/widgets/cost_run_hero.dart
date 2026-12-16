import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:flutter/material.dart';

/// Thẻ hero đầu màn Chốt kỳ iPhone (Q9a — `.t7crm-hero`, `t7.css:2149-2157`).
class CostRunHero extends StatelessWidget {
  const CostRunHero({
    super.key,
    required this.run,
    required this.published,
  });

  final CostRunView run;
  final bool published;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final methodLabel = methodCopy(run.method).$1;
    final trailingText = published && run.publishedAt != null
        ? 'Công bố ${formatDateTimeDdMmYyyyHm(run.publishedAt!)}'
        : methodLabel;

    return Container(
      padding: const EdgeInsets.all(16), // t7.css:2149
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16), // t7.css:2149
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              VBadge(
                label: published ? 'Đã công bố' : 'Sẵn sàng công bố',
                tone: VComponentTone.success,
              ),
              const SizedBox(width: 8), // t7.css:2150
              Flexible(
                child: Text(
                  trailingText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: VTypography.caption.copyWith(
                    fontSize: 12, // t7.css:2150
                    height: 1.55,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14), // t7.css:2151
          Text(
            published ? 'Đã ghi khi công bố' : 'Thay đổi sẽ ghi khi công bố',
            style: VTypography.bodySmall.copyWith(
              fontSize: 13, // t7.css:2151
              height: 18 / 13,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 8), // t7.css:2151
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _AdjustBox(
                    label: 'Điều chỉnh giá vốn xuất',
                    value: run.totals.cogsAdjust,
                  ),
                ),
                const SizedBox(width: 8), // t7.css:2152
                Expanded(
                  child: _AdjustBox(
                    label: 'Điều chỉnh giá trị tồn',
                    value: run.totals.valueAdjust,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10), // t7.css:2157
          Text(
            published
                ? '$methodLabel · chỉ phần chênh lệch được ghi; chứng từ lịch sử không bị sửa.'
                : 'Chỉ phần chênh lệch dưới đây được ghi; chứng từ lịch sử không bị sửa.',
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:2157
              height: 16 / 12,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdjustBox extends StatelessWidget {
  const _AdjustBox({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), // t7.css:2153
      decoration: BoxDecoration(
        color: VColors.neutral150, // t7.css:2153
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:2154
              height: 16 / 12,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 2), // t7.css:2153
          Text(
            signedMoney(value),
            style: VTypography.monoNumeric.copyWith(
              fontSize: 20, // t7.css:2155
              height: 26 / 20,
              fontWeight: FontWeight.w700,
              color: value < 0 ? colors.warning : colors.textPrimary, // t7.css:2156
            ),
          ),
        ],
      ),
    );
  }
}
