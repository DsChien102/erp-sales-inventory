import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:c45_design_system/design_system.dart';

import '../../../data/models.dart';

class ProductCustomFieldInputWidget extends StatefulWidget {
  const ProductCustomFieldInputWidget({
    super.key,
    required this.field,
    required this.input,
    required this.onChanged,
    this.errorText,
    this.bottomGap = 24,
  });

  final ProductCustomFieldValueFieldDto field;
  final ProductCustomFieldValueInput input;
  final ValueChanged<ProductCustomFieldValueInput> onChanged;
  final String? errorText;

  /// Khoảng cách dưới ô (24 trên trang, 16 trong hộp thoại web `.t2fd-cf`).
  final double bottomGap;

  @override
  State<ProductCustomFieldInputWidget> createState() => _ProductCustomFieldInputWidgetState();
}

class _ProductCustomFieldInputWidgetState extends State<ProductCustomFieldInputWidget> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    if (widget.field.fieldType == CustomFieldType.text.name) {
      _textController = TextEditingController(text: widget.input.textValue);
    } else if (widget.field.fieldType == CustomFieldType.number.name) {
      _textController = TextEditingController(text: widget.input.numberValue?.toString() ?? '');
    } else {
      _textController = TextEditingController();
    }
  }

  @override
  void didUpdateWidget(covariant ProductCustomFieldInputWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sync external changes if needed
    if (widget.field.fieldType == CustomFieldType.text.name &&
        widget.input.textValue != oldWidget.input.textValue) {
      if (_textController.text != widget.input.textValue) {
        _textController.text = widget.input.textValue ?? '';
      }
    } else if (widget.field.fieldType == CustomFieldType.number.name &&
        widget.input.numberValue != oldWidget.input.numberValue) {
      final newVal = widget.input.numberValue?.toString() ?? '';
      if (_textController.text != newVal) {
        _textController.text = newVal;
      }
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: widget.bottomGap),
      child: _buildInputContent(context),
    );
  }

  Widget _buildInputContent(BuildContext context) {
    if (widget.field.fieldType == CustomFieldType.text.name) {
      return VField(
        invalid: widget.errorText != null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VFieldLabel(
              widget.field.name,
              isRequired: widget.field.isRequired,
            ),
            VTextField(
              controller: _textController,
              enabled: widget.field.isActive,
              onChanged: (val) {
                widget.onChanged(
                  ProductCustomFieldValueInput(
                    fieldId: widget.field.fieldId,
                    textValue: val,
                  ),
                );
              },
            ),
            if (widget.errorText != null) VFieldError(widget.errorText!),
          ],
        ),
      );
    } else if (widget.field.fieldType == CustomFieldType.number.name) {
      return VField(
        invalid: widget.errorText != null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VFieldLabel(
              widget.field.name,
              isRequired: widget.field.isRequired,
            ),
            VTextField(
              controller: _textController,
              enabled: widget.field.isActive,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ],
              onChanged: (val) {
                final parsed = double.tryParse(val);
                widget.onChanged(
                  ProductCustomFieldValueInput(
                    fieldId: widget.field.fieldId,
                    numberValue: parsed,
                    textValue: val.isNotEmpty && parsed == null ? val : null,
                  ),
                );
              },
            ),
            if (widget.errorText != null) VFieldError(widget.errorText!),
          ],
        ),
      );
    } else if (widget.field.fieldType == CustomFieldType.singleSelect.name) {
      return VField(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VFieldLabel(widget.field.name),
            VSelect<String>(
              value: widget.input.optionId,
              hintText: '— Chọn —',
              enabled: widget.field.isActive,
              items: widget.field.options.map((opt) {
                return DropdownMenuItem<String>(
                  value: opt.optionId,
                  child: VText(opt.label),
                );
              }).toList(),
              onChanged: (val) {
                widget.onChanged(
                  ProductCustomFieldValueInput(
                    fieldId: widget.field.fieldId,
                    optionId: val,
                  ),
                );
              },
            ),
          ],
        ),
      );
    } else if (widget.field.fieldType == CustomFieldType.boolean.name) {
      return VSwitch(
        label: widget.field.name + (widget.field.isRequired ? ' *' : ''),
        value: widget.input.booleanValue ?? false,
        onChanged: widget.field.isActive
            ? (val) {
                widget.onChanged(
                  ProductCustomFieldValueInput(
                    fieldId: widget.field.fieldId,
                    booleanValue: val,
                  ),
                );
              }
            : null,
      );
    } else if (widget.field.fieldType == CustomFieldType.date.name) {
      return VField(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VFieldLabel(
              widget.field.name,
              isRequired: widget.field.isRequired,
            ),
            VDatePicker(
              semanticLabel: widget.field.name,
              value: widget.input.dateValue,
              enabled: widget.field.isActive,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
              onChanged: (date) {
                widget.onChanged(
                  ProductCustomFieldValueInput(
                    fieldId: widget.field.fieldId,
                    dateValue: date,
                  ),
                );
              },
            ),
          ],
        ),
      );
    } else {
      return const SizedBox.shrink();
    }
  }
}
