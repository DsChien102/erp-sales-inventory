import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/models.dart';

/// iPhone grouped-list rows for a custom field group (`.t2cmf`, Q33).
class ProductCreateCustomFieldRows extends StatelessWidget {
  const ProductCreateCustomFieldRows({
    super.key,
    required this.fields,
    required this.values,
    required this.validationErrors,
    required this.onChanged,
  });

  final List<ProductCustomFieldValueFieldDto> fields;
  final Map<String, ProductCustomFieldValueInput> values;
  final Map<String, String> validationErrors;
  final ValueChanged<ProductCustomFieldValueInput> onChanged;

  @override
  Widget build(BuildContext context) {
    final dynamicColors = context.vColors;

    return Container(
      decoration: BoxDecoration(
        color: dynamicColors.surface,
        border: Border.all(color: dynamicColors.borderDefault),
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < fields.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: dynamicColors.borderDefault),
            _CustomFieldRow(
              field: fields[i],
              input: values[fields[i].fieldId] ??
                  ProductCustomFieldValueInput(fieldId: fields[i].fieldId),
              errorText: validationErrors[fields[i].fieldId],
              onChanged: onChanged,
            ),
          ],
        ],
      ),
    );
  }
}

class _CustomFieldRow extends StatefulWidget {
  const _CustomFieldRow({
    required this.field,
    required this.input,
    required this.errorText,
    required this.onChanged,
  });

  final ProductCustomFieldValueFieldDto field;
  final ProductCustomFieldValueInput input;
  final String? errorText;
  final ValueChanged<ProductCustomFieldValueInput> onChanged;

  @override
  State<_CustomFieldRow> createState() => _CustomFieldRowState();
}

class _CustomFieldRowState extends State<_CustomFieldRow> {
  TextEditingController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.field.fieldType == CustomFieldType.text.name) {
      _controller = TextEditingController(text: widget.input.textValue ?? '');
    } else if (widget.field.fieldType == CustomFieldType.number.name) {
      _controller = TextEditingController(text: widget.input.numberValue?.toString() ?? '');
    }
  }

  @override
  void didUpdateWidget(covariant _CustomFieldRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    final c = _controller;
    if (c == null) return;
    if (widget.field.fieldType == CustomFieldType.text.name &&
        widget.input.textValue != oldWidget.input.textValue) {
      final next = widget.input.textValue ?? '';
      if (c.text != next) c.text = next;
    } else if (widget.field.fieldType == CustomFieldType.number.name &&
        widget.input.numberValue != oldWidget.input.numberValue) {
      final next = widget.input.numberValue?.toString() ?? '';
      if (c.text != next) c.text = next;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dynamicColors = context.vColors;
    final field = widget.field;
    final hasError = widget.errorText != null;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text.rich(
                    TextSpan(
                      text: field.name,
                      style: VTypography.bodyDefault.copyWith(
                        height: 20 / 14,
                        fontWeight: FontWeight.w500,
                        color: hasError ? dynamicColors.danger : dynamicColors.textPrimary,
                      ),
                      children: [
                        if (field.isRequired)
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: dynamicColors.danger),
                          ),
                      ],
                    ),
                  ),
                  if (hasError)
                    VText(
                      widget.errorText!,
                      variant: VTextVariant.caption,
                      color: dynamicColors.danger,
                      style: const TextStyle(height: 17 / 12, fontWeight: FontWeight.w500),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _buildControl(context),
          ],
        ),
      ),
    );
  }

  Widget _buildControl(BuildContext context) {
    final dynamicColors = context.vColors;
    final field = widget.field;
    final type = field.fieldType;

    if (type == CustomFieldType.boolean.name) {
      return VSwitch(
        value: widget.input.booleanValue ?? false,
        onChanged: field.isActive
            ? (val) {
                widget.onChanged(
                  ProductCustomFieldValueInput(
                    fieldId: field.fieldId,
                    booleanValue: val,
                  ),
                );
              }
            : null,
      );
    }

    if (type == CustomFieldType.singleSelect.name) {
      String? selectedLabel;
      for (final opt in field.options) {
        if (opt.optionId == widget.input.optionId) {
          selectedLabel = opt.label;
          break;
        }
      }
      return _TapValueButton(
        text: selectedLabel ?? '— Chọn —',
        isPlaceholder: selectedLabel == null,
        onTap: field.isActive ? () => _pickOption(context) : null,
      );
    }

    if (type == CustomFieldType.date.name) {
      final d = widget.input.dateValue;
      final formatted = d == null
          ? null
          : '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
      return _TapValueButton(
        text: formatted ?? 'Chọn ngày',
        isPlaceholder: formatted == null,
        onTap: field.isActive ? () => _pickDate(context) : null,
      );
    }

    final isNumber = type == CustomFieldType.number.name;
    return SizedBox(
      width: 120,
      height: 44,
      child: TextField(
        controller: _controller,
        enabled: field.isActive,
        textAlign: TextAlign.right,
        keyboardType:
            isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
        inputFormatters: isNumber
            ? [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))]
            : null,
        style: VTypography.bodyDefault.copyWith(
          fontWeight: FontWeight.w600,
          color: dynamicColors.textPrimary,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          hintText: 'Nhập',
          hintStyle: VTypography.bodyDefault.copyWith(
            fontWeight: FontWeight.w500,
            color: dynamicColors.textMuted,
          ),
        ),
        onChanged: (val) {
          if (isNumber) {
            final parsed = double.tryParse(val);
            widget.onChanged(
              ProductCustomFieldValueInput(
                fieldId: field.fieldId,
                numberValue: parsed,
                textValue: val.isNotEmpty && parsed == null ? val : null,
              ),
            );
          } else {
            widget.onChanged(
              ProductCustomFieldValueInput(
                fieldId: field.fieldId,
                textValue: val,
              ),
            );
          }
        },
      ),
    );
  }

  Future<void> _pickOption(BuildContext context) async {
    final field = widget.field;
    final selectedId = await showVBottomSheet<String>(
      context: context,
      title: field.name,
      child: Builder(
        builder: (sheetCtx) {
          final colors = sheetCtx.vColors;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: field.options.map((opt) {
              final isSelected = opt.optionId == widget.input.optionId;
              return InkWell(
                onTap: () => Navigator.of(sheetCtx).pop(opt.optionId),
                child: SizedBox(
                  height: 52,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: VSpacing.space4),
                    child: Row(
                      children: [
                        Expanded(
                          child: VText(
                            opt.label,
                            variant: VTextVariant.bodyDefault,
                            color: isSelected ? colors.primary : colors.textPrimary,
                            style: TextStyle(
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                        ),
                        if (isSelected) Icon(Icons.check, size: 20, color: colors.primary),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(growable: false),
          );
        },
      ),
    );
    if (selectedId != null) {
      widget.onChanged(
        ProductCustomFieldValueInput(
          fieldId: field.fieldId,
          optionId: selectedId,
        ),
      );
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.input.dateValue ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      widget.onChanged(
        ProductCustomFieldValueInput(
          fieldId: widget.field.fieldId,
          dateValue: picked,
        ),
      );
    }
  }
}

class _TapValueButton extends StatelessWidget {
  const _TapValueButton({
    required this.text,
    required this.isPlaceholder,
    required this.onTap,
  });

  final String text;
  final bool isPlaceholder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dynamicColors = context.vColors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(VRadius.input),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            VText(
              text,
              variant: VTextVariant.bodyDefault,
              color: isPlaceholder ? dynamicColors.textMuted : dynamicColors.textPrimary,
              style: TextStyle(fontWeight: isPlaceholder ? FontWeight.w500 : FontWeight.w600),
            ),
            const SizedBox(width: 2),
            Icon(Icons.chevron_right, size: 18, color: dynamicColors.textMuted),
          ],
        ),
      ),
    );
  }
}
