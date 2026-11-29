import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/validation/tax_code_input_formatter.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../shared/partner_form_layout.dart';

class PartnerTransformOrganizationForm extends StatelessWidget {
  const PartnerTransformOrganizationForm({
    super.key,
    required this.organizationType,
    required this.organizationName,
    required this.shortName,
    required this.internationalName,
    required this.phone,
    required this.email,
    required this.taxCode,
    required this.onOrganizationTypeChanged,
    required this.onOrganizationNameChanged,
    required this.onShortNameChanged,
    required this.onInternationalNameChanged,
    required this.onPhoneChanged,
    required this.onEmailChanged,
    required this.onTaxCodeChanged,
    this.errors = const {},
    this.useGrid = false,
  });

  final OrganizationType? organizationType;
  final String organizationName;
  final String shortName;
  final String internationalName;
  final String phone;
  final String email;
  final String taxCode;
  final ValueChanged<OrganizationType> onOrganizationTypeChanged;
  final ValueChanged<String> onOrganizationNameChanged;
  final ValueChanged<String> onShortNameChanged;
  final ValueChanged<String> onInternationalNameChanged;
  final ValueChanged<String> onPhoneChanged;
  final ValueChanged<String> onEmailChanged;
  final ValueChanged<String> onTaxCodeChanged;
  final Map<String, String> errors;
  final bool useGrid;

  @override
  Widget build(BuildContext context) {
    final fields = [
      VField(
        invalid: errors['organizationType'] != null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const VFieldLabel('Loại tổ chức', isRequired: true),
            VSelect<OrganizationType>(
              key: const Key('transform_organization_type'),
              value: organizationType,
              hintText: 'Chọn loại tổ chức',
              items: const [
                DropdownMenuItem(
                  value: OrganizationType.company,
                  child: VText('Công ty'),
                ),
                DropdownMenuItem(
                  value: OrganizationType.businessHousehold,
                  child: VText('Hộ kinh doanh'),
                ),
                DropdownMenuItem(
                  value: OrganizationType.other,
                  child: VText('Khác'),
                ),
              ],
              onChanged: (value) {
                if (value != null) onOrganizationTypeChanged(value);
              },
            ),
            if (errors['organizationType'] != null)
              VFieldError(errors['organizationType']!),
          ],
        ),
      ),
      _ControlledTransformField(
        key: const Key('transform_organization_name'),
        labelKey: const Key('transform_organization_name_label'),
        label: 'Tên tổ chức',
        hintText: 'Nhập tên tổ chức',
        initialValue: organizationName,
        isRequired: true,
        errorText: errors['organizationName'],
        onChanged: onOrganizationNameChanged,
      ),
      _ControlledTransformField(
        key: const Key('transform_short_name'),
        label: 'Tên viết tắt',
        hintText: 'Nhập tên viết tắt',
        initialValue: shortName,
        onChanged: onShortNameChanged,
      ),
      _ControlledTransformField(
        key: const Key('transform_international_name'),
        label: 'Tên quốc tế',
        hintText: 'Nhập tên quốc tế',
        initialValue: internationalName,
        onChanged: onInternationalNameChanged,
      ),
      _ControlledTransformField(
        key: const Key('transform_phone'),
        label: 'SĐT tổ chức',
        hintText: 'Nhập số điện thoại',
        initialValue: phone,
        isRequired: true,
        isPhone: true,
        errorText: errors['phone'],
        onChanged: onPhoneChanged,
      ),
      _ControlledTransformField(
        key: const Key('transform_email'),
        label: 'Email tổ chức',
        hintText: 'Nhập email',
        initialValue: email,
        keyboardType: TextInputType.emailAddress,
        errorText: errors['email'],
        onChanged: onEmailChanged,
      ),
      _ControlledTransformField(
        key: const Key('transform_tax_code'),
        label: 'MST',
        hintText: 'Nhập MST (10 số, 12 số hoặc 10-3 số)',
        initialValue: taxCode,
        keyboardType: TextInputType.number,
        inputFormatters: [TaxCodeInputFormatter()],
        errorText: errors['taxCode'],
        onChanged: onTaxCodeChanged,
      ),
    ];

    if (useGrid) {
      return PartnerFieldGrid(wide: const {6}, children: fields);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < fields.length; i++) ...[
          if (i > 0) const SizedBox(height: VSpacing.space4),
          fields[i],
        ],
      ],
    );
  }
}

class _ControlledTransformField extends StatefulWidget {
  const _ControlledTransformField({
    super.key,
    required this.label,
    required this.initialValue,
    required this.onChanged,
    this.labelKey,
    this.isRequired = false,
    this.isPhone = false,
    this.keyboardType,
    this.inputFormatters,
    this.hintText,
    this.errorText,
  });

  final String label;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final Key? labelKey;
  final bool isRequired;
  final bool isPhone;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? hintText;
  final String? errorText;

  @override
  State<_ControlledTransformField> createState() =>
      _ControlledTransformFieldState();
}

class _ControlledTransformFieldState extends State<_ControlledTransformField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void didUpdateWidget(covariant _ControlledTransformField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue &&
        _controller.text != widget.initialValue) {
      _controller.value = TextEditingValue(
        text: widget.initialValue,
        selection: TextSelection.collapsed(offset: widget.initialValue.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isPhone) {
      return VPhoneField(
        controller: _controller,
        label: widget.label,
        hintText: widget.hintText,
        errorText: widget.errorText,
        isRequired: widget.isRequired,
        validateOnChanged: false,
        onChanged: widget.onChanged,
      );
    }

    return VField(
      invalid: widget.errorText != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VFieldLabel(
            widget.label,
            key: widget.labelKey,
            isRequired: widget.isRequired,
          ),
          VTextField(
            controller: _controller,
            hintText: widget.hintText,
            keyboardType: widget.keyboardType,
            inputFormatters: widget.inputFormatters,
            onChanged: widget.onChanged,
          ),
          if (widget.errorText != null) VFieldError(widget.errorText!),
        ],
      ),
    );
  }
}
