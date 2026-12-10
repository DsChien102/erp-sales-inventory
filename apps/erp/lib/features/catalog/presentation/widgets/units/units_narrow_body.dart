import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models.dart';
import '../../../logic/product_measurement_units_state.dart';
import '../../../logic/product_units_view.dart';
import '../price/product_retry_body.dart';
import 'product_unit_row_menu.dart';
import 'unit_inline_forms.dart';
import 'units_form_controller.dart';

/// Thân SP-09 iPhone (← `unitsMobile`, `.t2um*`, chốt 2026-12-03). Không gồm chân (trang dựng).
class UnitsNarrowBody extends StatelessWidget {
  const UnitsNarrowBody({
    super.key,
    required this.state,
    required this.form,
    required this.onToggle,
    required this.onDelete,
    required this.onRetry,
  });

  final ProductMeasurementUnitsState state;
  final UnitsFormController form;
  final void Function(ProductUnitDto) onToggle;
  final void Function(ProductUnitDto) onDelete;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    switch (state.unitsStatus) {
      case ProductMeasurementUnitsStatus.initial:
      case ProductMeasurementUnitsStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case ProductMeasurementUnitsStatus.failure:
        return ProductRetryBody(
          message: state.unitsError ?? 'Không thể tải đơn vị.',
          onRetry: state.unitsCanRetry ? onRetry : null,
        );
      case ProductMeasurementUnitsStatus.success:
        break;
    }

    final colors = context.vColors;
    final base = state.baseUnitName ?? '';
    final hasBase = base.isNotEmpty;
    final units = state.conversionUnits;

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 8).copyWith(left: 4),
      child: VText(
        text,
        variant: VTextVariant.bodySmall,
        color: colors.textSecondary,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );

    Widget card(Widget child) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(VSpacing.space4),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: child,
    );

    Widget body1(String text) => VText(
      text,
      variant: VTextVariant.bodyDefault,
      color: colors.textPrimary,
      style: const TextStyle(fontWeight: FontWeight.w500),
    );

    final Widget baseBlock;
    if (form.editingBase) {
      baseBlock = card(BaseUnitInlineForm(state: state, form: form));
    } else if (!hasBase) {
      baseBlock = card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            body1('Chưa thiết lập (không bắt buộc).'),
            const SizedBox(height: VSpacing.space4),
            UnitsAddLineButton(label: 'Thiết lập đơn vị cơ sở', onTap: form.onStartBase),
          ],
        ),
      );
    } else {
      baseBlock = Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: colors.surfaceBrand,
          border: Border.all(color: colors.borderBrand),
          borderRadius: BorderRadius.circular(VRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            VText(
              base,
              variant: VTextVariant.headingH3,
              color: colors.textBrand,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            VText(
              'Đơn vị cơ sở không đổi được sau khi đã đặt.',
              variant: VTextVariant.caption,
              color: colors.textSecondary,
            ),
          ],
        ),
      );
    }

    final Widget convBlock;
    if (!hasBase) {
      convBlock = card(body1('Cần đặt đơn vị cơ sở trước khi thêm đơn vị quy đổi.'));
    } else {
      final rows = <Widget>[
        for (final u in units)
          _NarrowUnitRow(
            key: Key('conversion_unit_item_${u.id}'),
            unit: u,
            base: base,
            onToggle: () => onToggle(u),
            onDelete: () => onDelete(u),
          ),
        if (units.isEmpty && !form.adding)
          Padding(
            padding: const EdgeInsets.all(16),
            child: VText(
              'Chưa có đơn vị quy đổi.',
              variant: VTextVariant.bodyDefault,
              color: colors.textSecondary,
            ),
          ),
        if (form.adding)
          Padding(
            padding: const EdgeInsets.all(16),
            child: ConversionUnitInlineForm(state: state, form: form),
          )
        else
          InkWell(
            key: const Key('btn_add_conversion_unit'),
            onTap: form.onStartAdd,
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.only(left: 14),
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  VIcon(icon: VIcons.add, size: 20, color: colors.textBrand),
                  const SizedBox(width: 8),
                  Flexible(
                    child: VText(
                      'Thêm đơn vị quy đổi',
                      variant: VTextVariant.bodyDefault,
                      color: colors.textBrand,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ];
      convBlock = DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.borderDefault),
          borderRadius: BorderRadius.circular(VRadius.card),
        ),
        child: Column(children: rows),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(VSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading('Đơn vị cơ sở'),
          baseBlock,
          const SizedBox(height: 20),
          heading('Đơn vị quy đổi (${units.length})'),
          convBlock,
        ],
      ),
    );
  }
}

class _NarrowUnitRow extends StatelessWidget {
  const _NarrowUnitRow({
    super.key,
    required this.unit,
    required this.base,
    required this.onToggle,
    required this.onDelete,
  });

  final ProductUnitDto unit;
  final String base;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final off = !unit.isActive;
    // ← `.t2um-list li.is-off`: chỉ tên + tỉ lệ mờ 0.55; nhãn "Đã tắt" và nút ⋮ giữ nguyên.
    final dim = off ? 0.55 : 1.0;
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            Expanded(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Opacity(
                    opacity: dim,
                    child: VText(
                      unit.name,
                      variant: VTextVariant.bodyDefault,
                      color: colors.textPrimary,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (off)
                    const VBadge(label: 'Đã tắt', tone: VComponentTone.neutral, isSmall: true),
                ],
              ),
            ),
            const SizedBox(width: 10),
            // Tỉ lệ sát nút ⋮ (không `Flexible`: chia đôi chỗ với tên đẩy nó ra giữa dòng); tối đa nửa dòng
            // để chữ lớn (text scale 2, khổ 320) xuống dòng thay vì tràn.
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
              child: Opacity(
                opacity: dim,
                child: VText(
                  '= ${formatConversionRate(unit.conversionRateToBase)} $base',
                  variant: VTextVariant.bodyDefault,
                  color: colors.textSecondary,
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
                ),
              ),
            ),
            const SizedBox(width: 10),
            ProductUnitRowMenu(unit: unit, compact: true, onToggle: onToggle, onDelete: onDelete),
          ],
        ),
      ),
    );
  }
}
