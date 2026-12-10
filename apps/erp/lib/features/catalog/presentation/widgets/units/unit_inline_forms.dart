import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../logic/product_measurement_units_state.dart';
import '../tenant_measurement_unit_search_field.dart';
import 'units_form_controller.dart';

/// Nút viền "+ Thiết lập … / Thêm …" (← `.t2-addline`): viền 1 `primary` α .5, bo 8, đệm dọc 12.
class UnitsAddLineButton extends StatelessWidget {
  const UnitsAddLineButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(VRadius.r8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: colors.primary.withValues(alpha: 0.5)),
          borderRadius: BorderRadius.circular(VRadius.r8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            VIcon(icon: VIcons.add, color: colors.primary, size: 18),
            const SizedBox(width: VSpacing.space2),
            Flexible(
              child: VText(
                label,
                variant: VTextVariant.bodyDefault,
                color: colors.primary,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Huỷ" (chữ xám, cao 40, bo 20 — `.t2-skipbtn`) + `VButton` canh phải (← `.t2-inlinesave`).
class _InlineSaveRow extends StatelessWidget {
  const _InlineSaveRow({
    required this.onCancel,
    required this.saveLabel,
    required this.onSave,
    required this.isLoading,
    this.saveKey,
  });

  final VoidCallback onCancel;
  final String saveLabel;
  final VoidCallback onSave;
  final bool isLoading;
  final Key? saveKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: onCancel,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 40),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: VText('Huỷ', variant: VTextVariant.bodyDefault, color: colors.textSecondary),
        ),
        const SizedBox(width: VSpacing.space2),
        VButton(key: saveKey, label: saveLabel, isLoading: isLoading, onPressed: onSave),
      ],
    );
  }
}

/// Biểu mẫu nhập ĐVT cơ sở (← `baseEditForm`).
class BaseUnitInlineForm extends StatelessWidget {
  const BaseUnitInlineForm({super.key, required this.state, required this.form});

  final ProductMeasurementUnitsState state;
  final UnitsFormController form;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VText('Tên đơn vị cơ sở', variant: VTextVariant.bodySmall, color: colors.textSecondary),
        const SizedBox(height: VSpacing.space2),
        TenantMeasurementUnitSearchField(
          controller: form.baseUnit,
          units: state.tenantUnits,
          onChanged: (_) => form.onChangedInput(),
          hintText: 'hộp, chai, gói, lọ, kg...',
          useVTextField: true,
          fieldKey: const Key('input_base_unit_name'),
        ),
        const SizedBox(height: VSpacing.space2),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: form.baseUnit,
          builder: (context, value, _) => VText(
            'Sẽ lưu ở dạng chữ thường: ${value.text.toLowerCase()}',
            variant: VTextVariant.bodySmall,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: VSpacing.space4),
        _InlineSaveRow(
          onCancel: form.onCancelBase,
          saveLabel: 'Lưu',
          isLoading: state.saveStatus == ProductMeasurementUnitsStatus.loading,
          onSave: form.onSaveBase,
        ),
      ],
    );
  }
}

/// Biểu mẫu thêm đơn vị quy đổi (← `convAddForm`): hai cột canh trên khe 16.
class ConversionUnitInlineForm extends StatelessWidget {
  const ConversionUnitInlineForm({super.key, required this.state, required this.form});

  final ProductMeasurementUnitsState state;
  final UnitsFormController form;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final suggestions = excludeTenantMeasurementUnits(
      state.tenantUnits,
      state.conversionUnits.map((u) => u.name),
    );
    final base = state.baseUnitName?.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VText('Tên đơn vị', variant: VTextVariant.bodySmall, color: colors.textSecondary),
                  const SizedBox(height: VSpacing.space2),
                  TenantMeasurementUnitSearchField(
                    controller: form.convName,
                    units: suggestions,
                    disabledUnitNames: base == null || base.isEmpty ? const [] : [base],
                    onChanged: (_) => form.onChangedInput(),
                    hintText: 'hộp, thùng...',
                    useVTextField: true,
                    fieldKey: const Key('input_conversion_unit_name'),
                    dropdownKey: const Key('dropdown_conversion_unit_matches'),
                  ),
                ],
              ),
            ),
            const SizedBox(width: VSpacing.space4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VText(
                    'Tỉ lệ (x ${state.baseUnitName})',
                    variant: VTextVariant.bodySmall,
                    color: colors.textSecondary,
                  ),
                  const SizedBox(height: VSpacing.space2),
                  VTextField(
                    key: const Key('input_conversion_unit_rate'),
                    controller: form.convRate,
                    hintText: '10',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: VSpacing.space2),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: form.convName,
          builder: (context, value, _) => VText(
            'Sẽ lưu ở dạng chữ thường: ${value.text.trim().isEmpty ? '—' : value.text.trim().toLowerCase()}',
            variant: VTextVariant.bodySmall,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: VSpacing.space4),
        _InlineSaveRow(
          onCancel: form.onCancelAdd,
          saveLabel: 'Thêm',
          saveKey: const Key('btn_submit_conversion_unit'),
          isLoading: state.unitMutationStatus == ProductMeasurementUnitsStatus.loading,
          onSave: form.onSubmitAdd,
        ),
      ],
    );
  }
}
