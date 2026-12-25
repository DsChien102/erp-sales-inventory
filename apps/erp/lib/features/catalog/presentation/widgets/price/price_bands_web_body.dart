import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models.dart';
import '../../../logic/product_price_view.dart';
import '../../utils/catalog_currency_formatters.dart';

const _tabular = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

/// Bảng SP-12 trên web (← `priceBandsBody`, `.t2pb*`): Đơn vị · Giá cơ sở · Giá niêm yết · Giá sàn · nút.
class PriceBandsWebBody extends StatelessWidget {
  const PriceBandsWebBody({
    super.key,
    required this.data,
    required this.onEdit,
  });

  final ProductUnitPriceBandsDto data;
  final void Function(ProductUnitPriceBandRowDto row) onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final rows = sortedPriceBandRows(data.rows);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: VText(
            'ĐƠN VỊ & KHUNG GIÁ BÁN',
            variant: VTextVariant.bodySmall,
            color: colors.textSecondary,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(12), // t2.css:924
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: colors.borderDefault),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const _HeadRow(),
                for (final r in rows)
                  _BandRow(
                    row: r,
                    basePrice: data.basePrice,
                    onEdit: () => onEdit(r),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Cols extends StatelessWidget {
  const _Cols({required this.children});

  final List<Widget> children; // 5 ô

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(flex: 14, child: children[0]),
        const SizedBox(width: 12),
        Expanded(flex: 10, child: children[1]),
        const SizedBox(width: 12),
        Expanded(flex: 10, child: children[2]),
        const SizedBox(width: 12),
        Expanded(flex: 10, child: children[3]),
        const SizedBox(width: 12),
        SizedBox(width: 96, child: children[4]),
      ],
    );
  }
}

class _HeadRow extends StatelessWidget {
  const _HeadRow();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    Widget h(String t, {bool right = true}) => VText(
      t,
      variant: VTextVariant.caption,
      color: colors.textSecondary,
      textAlign: right ? TextAlign.right : TextAlign.left,
      style: const TextStyle(fontWeight: FontWeight.w600),
    );
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
      color: VColors.neutral50,
      child: _Cols(
        children: [
          h('Đơn vị', right: false),
          h('Giá cơ sở'),
          h('Giá niêm yết'),
          h('Giá sàn'),
          const SizedBox(),
        ],
      ),
    );
  }
}

class _BandRow extends StatelessWidget {
  const _BandRow({required this.row, required this.basePrice, required this.onEdit});

  final ProductUnitPriceBandRowDto row;
  final double? basePrice;
  final VoidCallback onEdit;

  /// Dòng phụ dưới tên đơn vị (Q15/Q17).
  List<String> _subs() {
    if (!row.isActive) return const ['Đơn vị ngừng hoạt động'];
    return [
      if (row.isBaseUnit) 'Đơn vị cơ sở',
      ?pendingBandLabel(row, basePrice, short: false),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final off = !row.isActive;
    final unit = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VText(
          row.unitName,
          variant: VTextVariant.bodyDefault,
          color: off ? colors.textSecondary : colors.textPrimary,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        for (final s in _subs())
          VText(
            s,
            variant: VTextVariant.caption,
            color: colors.textSecondary,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
      ],
    );
    Widget money(num? v, {bool bold = false}) => VText(
      v == null ? '—' : formatCatalogCurrency(v),
      variant: VTextVariant.bodyDefault,
      color: v == null ? colors.textMuted : colors.textPrimary,
      textAlign: TextAlign.right,
      style: _tabular.copyWith(fontWeight: bold ? FontWeight.w700 : FontWeight.w500),
    );

    final Widget content;
    if (off) {
      content = Row(
        children: [
          Expanded(child: unit),
          const _OffPill(),
        ],
      );
    } else {
      final has = !row.isMissing || row.isPending;
      content = _Cols(
        children: [
          unit,
          money(bandRowBasePrice(row, basePrice)),
          money(row.isPending ? null : row.listAfterVat, bold: true),
          money(row.isPending ? null : row.displayFloorAfterVat),
          Align(
            alignment: Alignment.centerRight,
            child: _ActionButton(
              key: Key('btn_price_band_edit_${row.productUnitId}'),
              label: has ? 'Sửa' : 'Thiết lập',
              setup: !has,
              onTap: onEdit,
            ),
          ),
        ],
      );
    }
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
      decoration: BoxDecoration(
        color: off ? VColors.neutral50 : null,
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: content,
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({super.key, required this.label, required this.setup, required this.onTap});

  final String label;
  final bool setup;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Material(
      color: setup ? colors.surfaceBrand : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VRadius.button),
        side: BorderSide(color: setup ? colors.borderBrand : colors.borderStrong),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(VRadius.button),
        hoverColor: setup ? colors.surfaceBrand : VColors.neutral50,
        // Nút vừa chữ (← `.t2pb-act`): `Container(alignment:)` sẽ giãn hết ô 96.
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Center(
            widthFactor: 1,
            child: VText(
              label,
              variant: VTextVariant.bodySmall,
              color: setup ? colors.textBrand : colors.textPrimary,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}

/// Nhãn "Không hoạt động" của dòng đơn vị tắt (← `.t2pb-offcell`): nền `surface`, viền trong 1
/// `borderDefault`, bo tròn, `labelSmall` `textSecondary` — `VBadge` neutral không có viền nên chìm
/// trên nền `neutral50` của dòng.
class _OffPill extends StatelessWidget {
  const _OffPill();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(999),
      ),
      child: VText(
        'Không hoạt động',
        variant: VTextVariant.labelSmall,
        color: colors.textSecondary,
      ),
    );
  }
}
