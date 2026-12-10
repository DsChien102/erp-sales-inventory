import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models.dart';
import '../../../logic/product_price_view.dart';
import '../../utils/catalog_currency_formatters.dart';

const _tabular = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

/// SP-12 iPhone (← nhánh `group`, `.t2kb*`): mỗi đơn vị một nhóm — tiêu đề + khối 3 dòng giá + dòng "Sửa khung giá ›".
class PriceBandsNarrowBody extends StatelessWidget {
  const PriceBandsNarrowBody({super.key, required this.data, required this.onEdit});

  final ProductUnitPriceBandsDto data;
  final void Function(ProductUnitPriceBandRowDto row) onEdit;

  @override
  Widget build(BuildContext context) {
    final rows = sortedPriceBandRows(data.rows);
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      itemCount: rows.length,
      separatorBuilder: (_, _) => const SizedBox(height: 18),
      itemBuilder: (context, i) =>
          _Group(row: rows[i], basePrice: data.basePrice, onEdit: () => onEdit(rows[i])),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.row, required this.basePrice, required this.onEdit});

  final ProductUnitPriceBandRowDto row;
  final double? basePrice;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final off = !row.isActive;
    final title = Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 8),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6,
        children: [
          VText(
            row.unitName,
            variant: VTextVariant.bodyDefault,
            color: colors.textPrimary,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          if (row.isBaseUnit && !off)
            VText('· đơn vị cơ sở', variant: VTextVariant.caption, color: colors.textSecondary),
          if (off)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: VColors.neutral150,
                borderRadius: BorderRadius.circular(VRadius.r8),
              ),
              child: VText(
                'Không hoạt động',
                variant: VTextVariant.caption,
                color: colors.textSecondary,
              ),
            ),
        ],
      ),
    );

    Widget box(List<Widget> children, {Color? color}) => Container(
      decoration: BoxDecoration(
        color: color ?? colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );

    if (off) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          box(
            [
              Container(
                constraints: const BoxConstraints(minHeight: 52),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: VText(
                  'Đơn vị ngừng hoạt động — không bán được.',
                  variant: VTextVariant.caption,
                  color: colors.textSecondary,
                ),
              ),
            ],
            color: VColors.neutral50,
          ),
        ],
      );
    }

    final pending = row.isPending;
    Widget line(String label, num? v, {bool border = true}) {
      final missing = v == null;
      return Container(
        constraints: const BoxConstraints(minHeight: 46),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          border: border ? Border(top: BorderSide(color: colors.borderDefault)) : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: VText(label, variant: VTextVariant.bodyDefault, color: colors.textSecondary),
            ),
            VText(
              missing
                  ? ((pending && label != 'Giá cơ sở')
                        ? pendingBandLabel(row, basePrice, short: true)!
                        : 'Chưa có')
                  : formatCatalogCurrency(v),
              variant: VTextVariant.bodyDefault,
              color: missing ? colors.warning : colors.textPrimary,
              style: _tabular.copyWith(fontWeight: missing ? FontWeight.w500 : FontWeight.w600),
            ),
          ],
        ),
      );
    }

    final configured = !row.isMissing || pending;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        title,
        box([
          line('Giá cơ sở', bandRowBasePrice(row, basePrice), border: false),
          line('Giá niêm yết', pending ? null : row.listAfterVat),
          line('Giá sàn', pending ? null : row.displayFloorAfterVat),
          InkWell(
            key: Key('btn_price_band_edit_${row.productUnitId}'),
            onTap: onEdit,
            child: Container(
              constraints: const BoxConstraints(minHeight: 46),
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.borderDefault)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: VText(
                      configured ? 'Sửa khung giá' : 'Thiết lập khung giá',
                      variant: VTextVariant.bodyDefault,
                      color: colors.textBrand,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  VIcon(icon: VIcons.chevronRight, size: 18, color: colors.textMuted),
                ],
              ),
            ),
          ),
        ]),
      ],
    );
  }
}
