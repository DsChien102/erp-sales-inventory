import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models.dart';
import '../../../logic/product_measurement_units_state.dart';
import '../../../logic/product_units_view.dart';
import '../price/product_retry_body.dart';
import 'product_unit_row_menu.dart';
import 'unit_inline_forms.dart';
import 'units_form_controller.dart';

/// Thân hộp thoại SP-09 trên web (← `unitsBody`, `.t2un*`). Một nhóm trong `ProductFormDialog`.
class UnitsWebBody extends StatelessWidget {
  const UnitsWebBody({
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
        return const SizedBox(
          height: 160,
          child: Center(child: SizedBox(width: 36, height: 36, child: CircularProgressIndicator())),
        );
      case ProductMeasurementUnitsStatus.failure:
        return ProductRetryBody(
          message: state.unitsError ?? 'Không thể tải đơn vị.',
          onRetry: state.unitsCanRetry ? onRetry : null,
          dialog: true,
        );
      case ProductMeasurementUnitsStatus.success:
        break;
    }

    final colors = context.vColors;
    final base = state.baseUnitName ?? '';
    final hasBase = base.isNotEmpty;
    final units = state.conversionUnits;

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: VText(
        text,
        variant: VTextVariant.caption,
        color: colors.textSecondary,
        style: const TextStyle(fontWeight: FontWeight.w700, height: 18 / 12),
      ),
    );

    Widget body1(String text) => VText(
      text,
      variant: VTextVariant.bodyDefault,
      color: colors.textPrimary,
      style: const TextStyle(fontWeight: FontWeight.w500),
    );

    final Widget baseSection;
    if (form.editingBase) {
      baseSection = BaseUnitInlineForm(state: state, form: form);
    } else if (!hasBase) {
      baseSection = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          body1('Chưa thiết lập (không bắt buộc).'),
          const SizedBox(height: VSpacing.space3),
          UnitsAddLineButton(label: 'Thiết lập đơn vị cơ sở', onTap: form.onStartBase),
        ],
      );
    } else {
      baseSection = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              VText(
                'ĐƠN VỊ CƠ SỞ',
                variant: VTextVariant.caption,
                color: colors.textSecondary,
                style: const TextStyle(fontWeight: FontWeight.w700, height: 18 / 12),
              ),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 14), // .t2un-chip
                decoration: BoxDecoration(
                  color: colors.surfaceBrand,
                  border: Border.all(color: colors.borderBrand),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: VText(
                  base,
                  variant: VTextVariant.bodyDefault,
                  color: colors.textBrand,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: VSpacing.space2),
          VText(
            'Đơn vị cơ sở không đổi được sau khi đã đặt.',
            variant: VTextVariant.bodySmall,
            color: colors.textSecondary,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      );
    }

    final Widget convSection;
    if (!hasBase) {
      convSection = body1('Cần đặt đơn vị cơ sở trước khi thêm đơn vị quy đổi.');
    } else {
      convSection = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (units.isNotEmpty)
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: colors.borderDefault),
                borderRadius: BorderRadius.circular(VRadius.card),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(VRadius.card - 1),
                child: Column(
                  children: [
                    for (var i = 0; i < units.length; i++)
                      _WebUnitRow(
                        key: Key('conversion_unit_item_${units[i].id}'),
                        unit: units[i],
                        base: base,
                        last: i == units.length - 1,
                        onToggle: () => onToggle(units[i]),
                        onDelete: () => onDelete(units[i]),
                      ),
                  ],
                ),
              ),
            )
          else if (!form.adding)
            body1('Chưa có đơn vị quy đổi.'),
          const SizedBox(height: VSpacing.space3),
          if (form.adding)
            ConversionUnitInlineForm(state: state, form: form)
          else
            UnitsAddLineButton(
              key: const Key('btn_add_conversion_unit'),
              label: 'Thêm đơn vị quy đổi',
              onTap: form.onStartAdd,
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Nhãn "ĐƠN VỊ CƠ SỞ": khi đã có ĐVT, chip đứng cạnh nhãn (`Wrap` canh giữa, khe 12) — nằm
        // trong `baseSection`; chưa có / đang nhập thì nhãn đứng riêng một dòng.
        if (!hasBase || form.editingBase) label('ĐƠN VỊ CƠ SỞ'),
        baseSection,
        const SizedBox(height: 20),
        label('ĐƠN VỊ QUY ĐỔI (${units.length})'),
        convSection,
      ],
    );
  }
}

class _WebUnitRow extends StatelessWidget {
  const _WebUnitRow({
    super.key,
    required this.unit,
    required this.base,
    required this.last,
    required this.onToggle,
    required this.onDelete,
  });

  final ProductUnitDto unit;
  final String base;
  final bool last;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final off = !unit.isActive;
    final secondary = colors.textSecondary;
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.only(left: 12, right: 8),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: VIcon(icon: VIcons.inventory, size: 18, color: secondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                VText(
                  unit.name,
                  variant: VTextVariant.bodyDefault,
                  color: off ? secondary : colors.textPrimary,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (off)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 1, horizontal: 8),
                    decoration: BoxDecoration(
                      color: VColors.neutral150,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: VText(
                      'Đã tắt',
                      variant: VTextVariant.caption,
                      color: secondary,
                      style: const TextStyle(fontWeight: FontWeight.w600, height: 18 / 12),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          VText(
            '${formatConversionRate(unit.conversionRateToBase)} x $base',
            variant: VTextVariant.bodyDefault,
            color: off ? secondary : colors.textPrimary,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 12),
          ProductUnitRowMenu(unit: unit, compact: false, onToggle: onToggle, onDelete: onDelete),
        ],
      ),
    );
  }
}
