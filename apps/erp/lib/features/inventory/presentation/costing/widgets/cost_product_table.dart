import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:flutter/material.dart';

/// Bảng sản phẩm ca Sẵn sàng / Đã công bố web (Q8a — `.t7cr-t`, `t7.css:1379-1380`).
class CostProductTable extends StatelessWidget {
  const CostProductTable({
    super.key,
    required this.lines,
    this.footerNote,
  });

  final List<CostRunLineView> lines;
  final String? footerNote;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final headerStyle = VTypography.caption.copyWith(
      fontSize: 12,
      height: 18 / 12,
      fontWeight: FontWeight.w700,
      color: colors.textSecondary,
    );
    final monoStyle = VTypography.monoNumeric.copyWith(
      fontSize: 13,
      height: 1.55,
      fontWeight: FontWeight.w400,
      color: colors.textPrimary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 20), // t7.css:1379
          decoration: BoxDecoration(
            color: colors.background,
            border: Border.symmetric(
              horizontal: BorderSide(color: colors.borderDefault),
            ),
          ),
          child: Row(
            children: [
              Expanded(flex: 32, child: Text('Sản phẩm', style: headerStyle)),
              Expanded(
                flex: 17,
                child: Text(
                  'Giá vốn cũ',
                  textAlign: TextAlign.right,
                  style: headerStyle,
                ),
              ),
              Expanded(
                flex: 18,
                child: Text(
                  'Giá vốn mới',
                  textAlign: TextAlign.right,
                  style: headerStyle,
                ),
              ),
              Expanded(
                flex: 15,
                child: Text(
                  'Tồn cuối',
                  textAlign: TextAlign.right,
                  style: headerStyle,
                ),
              ),
              Expanded(
                flex: 18,
                child: Text(
                  'Chênh lệch',
                  textAlign: TextAlign.right,
                  style: headerStyle,
                ),
              ),
            ],
          ),
        ),
        for (final l in lines)
          Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: l.lineAdjust != 0 ? colors.background : colors.surface, // t7.css:1380
              border: Border(
                bottom: BorderSide(color: colors.borderDefault),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 32,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.name,
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          height: 20 / 13,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      if (l.code.trim().isNotEmpty)
                        Text(
                          l.code,
                          style: VTypography.caption.copyWith(
                            fontSize: 12,
                            height: 16 / 12,
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 17,
                  child: Text(
                    formatUnitCostOrTemp(l.oldOfficialUnitCost, l.uom),
                    textAlign: TextAlign.right,
                    style: monoStyle.copyWith(
                      color: l.oldOfficialUnitCost == null
                          ? colors.warning // t7.css:1380
                          : colors.textPrimary,
                    ),
                  ),
                ),
                Expanded(
                  flex: 18,
                  child: Text(
                    l.newUnitCost != null
                        ? '${moneyWithSpace(l.newUnitCost!.round())}/${l.uom}'
                        : '—',
                    textAlign: TextAlign.right,
                    style: monoStyle,
                  ),
                ),
                Expanded(
                  flex: 15,
                  child: Text(
                    '${l.closingQty} ${l.uom}',
                    textAlign: TextAlign.right,
                    style: monoStyle,
                  ),
                ),
                Expanded(
                  flex: 18,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: l.lineAdjust != 0
                        ? Text(
                            signedMoney(l.lineAdjust),
                            textAlign: TextAlign.right,
                            style: monoStyle.copyWith(
                              fontWeight: FontWeight.w600, // t7.css:1380
                            ),
                          )
                        : const VBadge(
                            label: 'Không đổi',
                            tone: VComponentTone.neutral,
                          ),
                  ),
                ),
              ],
            ),
          ),
        if (footerNote != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Text(
              footerNote!,
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                height: 1.55,
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}
