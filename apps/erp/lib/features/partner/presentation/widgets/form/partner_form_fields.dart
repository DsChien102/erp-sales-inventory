import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/validation/tax_code_input_formatter.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../logic/partner_create_cubit.dart';
import '../../../logic/partner_create_state.dart';
import '../../data/vn_administrative_unit.dart';
import '../../data/vn_administrative_units_loader.dart';
import '../../shared/partner_form_layout.dart';
import 'partner_unit_field.dart';
import 'partner_unit_picker_controller.dart';

/// Quản lý controller, focus và vị trí cuộn tới lỗi cho form tạo / sửa KH & NCC.
final class PartnerFormControllers {
  PartnerFormControllers({PartnerCreateState? initial}) {
    if (initial != null) hydrate(initial);
  }

  final personTitle = TextEditingController();
  final fullName = TextEditingController();
  final nickname = TextEditingController();
  final phone = TextEditingController();
  final secondaryPhone = TextEditingController();
  final email = TextEditingController();

  final organizationName = TextEditingController();
  final shortName = TextEditingController();
  final internationalName = TextEditingController();

  final primaryContactTitle = TextEditingController();
  final primaryContactName = TextEditingController();
  final primaryContactPhone = TextEditingController();
  final primaryContactSecondaryPhone = TextEditingController();
  final primaryContactEmail = TextEditingController();

  final taxCode = TextEditingController();
  final invoiceName = TextEditingController();
  final invoiceEmail = TextEditingController();
  final invoiceAddress = TextEditingController();

  final deliveryAddress = TextEditingController();
  final note = TextEditingController();

  final Map<String, FocusNode> focusNodes = {
    'fullName': FocusNode(),
    'organizationName': FocusNode(),
    'phone': FocusNode(),
    'secondaryPhone': FocusNode(),
    'email': FocusNode(),
    'primaryContactName': FocusNode(),
    'primaryContactPhone': FocusNode(),
    'primaryContactSecondaryPhone': FocusNode(),
    'primaryContactEmail': FocusNode(),
    'taxCode': FocusNode(),
    'invoiceEmail': FocusNode(),
  };

  final Map<String, GlobalKey> fieldKeys = {
    'roles': GlobalKey(),
    'fullName': GlobalKey(),
    'organizationName': GlobalKey(),
    'phone': GlobalKey(),
    'secondaryPhone': GlobalKey(),
    'email': GlobalKey(),
    'primaryContactName': GlobalKey(),
    'primaryContactPhone': GlobalKey(),
    'primaryContactSecondaryPhone': GlobalKey(),
    'primaryContactEmail': GlobalKey(),
    'taxCode': GlobalKey(),
    'invoiceEmail': GlobalKey(),
  };

  void hydrate(PartnerCreateState state) {
    _sync(personTitle, state.personTitle);
    _sync(fullName, state.fullName);
    _sync(nickname, state.nickname);
    _sync(phone, state.phone);
    _sync(secondaryPhone, state.secondaryPhone);
    _sync(email, state.email);
    _sync(organizationName, state.organizationName);
    _sync(shortName, state.shortName);
    _sync(internationalName, state.internationalName);
    _sync(primaryContactTitle, state.primaryContactTitle);
    _sync(primaryContactName, state.primaryContactName);
    _sync(primaryContactPhone, state.primaryContactPhone);
    _sync(primaryContactSecondaryPhone, state.primaryContactSecondaryPhone);
    _sync(primaryContactEmail, state.primaryContactEmail);
    _sync(taxCode, state.taxCode);
    _sync(invoiceName, state.invoiceName);
    _sync(invoiceEmail, state.invoiceEmail);
    _sync(invoiceAddress, state.invoiceAddress);
    _sync(deliveryAddress, state.deliveryAddress);
    _sync(note, state.note);
  }

  static void _sync(TextEditingController c, String text) {
    if (c.text == text) return;
    c.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  Future<void> scrollToAndFocus(String fieldKey) async {
    final targetContext = fieldKeys[fieldKey]?.currentContext;
    if (targetContext != null) {
      await Scrollable.ensureVisible(
        targetContext,
        alignment: 0.1,
        duration: VDuration.fast,
        curve: Curves.easeOut,
      );
    }
    if (fieldKey != 'roles') {
      focusNodes[fieldKey]?.requestFocus();
    }
  }

  void dispose() {
    for (final c in [
      personTitle,
      fullName,
      nickname,
      phone,
      secondaryPhone,
      email,
      organizationName,
      shortName,
      internationalName,
      primaryContactTitle,
      primaryContactName,
      primaryContactPhone,
      primaryContactSecondaryPhone,
      primaryContactEmail,
      taxCode,
      invoiceName,
      invoiceEmail,
      invoiceAddress,
      deliveryAddress,
      note,
    ]) {
      c.dispose();
    }
    for (final f in focusNodes.values) {
      f.dispose();
    }
  }
}

class _LabeledTextField extends StatelessWidget {
  const _LabeledTextField({
    this.fieldKey,
    this.scrollKey,
    required this.label,
    required this.controller,
    this.focusNode,
    this.hintText,
    this.isRequired = false,
    this.errorText,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
  });

  final Key? fieldKey;
  final GlobalKey? scrollKey;
  final String label;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String? hintText;
  final bool isRequired;
  final String? errorText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;
    return KeyedSubtree(
      key: scrollKey,
      child: VField(
        key: fieldKey,
        invalid: hasError,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            VFieldLabel(label, isRequired: isRequired),
            VTextField(
              controller: controller,
              focusNode: focusNode,
              hintText: hintText,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              onChanged: onChanged,
            ),
            if (hasError) VFieldError(errorText!),
          ],
        ),
      ),
    );
  }
}

class _LabeledMultilineField extends StatelessWidget {
  const _LabeledMultilineField({
    this.fieldKey,
    required this.label,
    required this.controller,
    this.hintText,
    this.isRequired = false,
    this.onChanged,
  });

  final Key? fieldKey;
  final String label;
  final TextEditingController controller;
  final String? hintText;
  final bool isRequired;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return VField(
      key: fieldKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VFieldLabel(label, isRequired: isRequired),
          VTextArea(
            controller: controller,
            hintText: hintText,
            minLines: 3,
            maxLines: 5,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class PartnerRoleFields extends StatelessWidget {
  const PartnerRoleFields({
    super.key,
    required this.state,
    required this.cubit,
    required this.controllers,
    this.showDescription = true,
  });

  final PartnerCreateState state;
  final PartnerCreateCubit cubit;
  final PartnerFormControllers controllers;
  final bool showDescription;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final selected = state.roles;

    return KeyedSubtree(
      key: controllers.fieldKeys['roles'],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showDescription) ...[
            VText(
              'Chọn vai trò giao dịch của hồ sơ này.',
              variant: VTextVariant.bodySmall,
              color: colors.textSecondary,
            ),
            const SizedBox(height: VSpacing.space3),
          ],
          Wrap(
            spacing: VSpacing.space2,
            runSpacing: VSpacing.space2,
            children: [
              VChip(
                key: const Key('role_customer'),
                label: 'Khách hàng',
                tone: selected.contains(PartnerRoleType.customer)
                    ? VComponentTone.primary
                    : VComponentTone.neutral,
                onTap: () => cubit.toggleRole(PartnerRoleType.customer),
              ),
              VChip(
                key: const Key('role_supplier'),
                label: 'Nhà cung cấp',
                tone: selected.contains(PartnerRoleType.supplier)
                    ? VComponentTone.primary
                    : VComponentTone.neutral,
                onTap: () => cubit.toggleRole(PartnerRoleType.supplier),
              ),
            ],
          ),
          if (state.errors['roles'] case final error?) ...[
            const SizedBox(height: VSpacing.space2),
            Text(
              error,
              style: VTypography.bodySmall.copyWith(color: colors.danger),
            ),
          ],
        ],
      ),
    );
  }
}

class PartnerMainFields extends StatelessWidget {
  const PartnerMainFields({
    super.key,
    required this.state,
    required this.cubit,
    required this.controllers,
    required this.isWide,
  });

  final PartnerCreateState state;
  final PartnerCreateCubit cubit;
  final PartnerFormControllers controllers;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final children = state.partnerType == PartnerType.person
        ? <Widget>[
            _LabeledTextField(
              fieldKey: const Key('input_person_title'),
              label: 'Danh xưng',
              controller: controllers.personTitle,
              hintText: 'Nhập danh xưng',
              onChanged: cubit.updatePersonTitle,
            ),
            _LabeledTextField(
              fieldKey: const Key('input_full_name'),
              scrollKey: controllers.fieldKeys['fullName'],
              label: 'Họ và tên',
              controller: controllers.fullName,
              focusNode: controllers.focusNodes['fullName'],
              hintText: 'Nhập họ và tên',
              isRequired: true,
              errorText: state.errors['fullName'],
              onChanged: cubit.updateFullName,
            ),
            _LabeledTextField(
              fieldKey: const Key('input_nickname'),
              label: 'Tên thường gọi',
              controller: controllers.nickname,
              hintText: 'Nhập tên thường gọi',
              onChanged: cubit.updateNickname,
            ),
            KeyedSubtree(
              key: controllers.fieldKeys['phone'],
              child: VPhoneField(
                key: const Key('input_phone'),
                label: 'SĐT chính',
                controller: controllers.phone,
                focusNode: controllers.focusNodes['phone'],
                isRequired: true,
                errorText: state.errors['phone'],
                hintText: 'Nhập SĐT chính',
                validateOnChanged: false,
                onChanged: cubit.updatePhone,
              ),
            ),
            KeyedSubtree(
              key: controllers.fieldKeys['secondaryPhone'],
              child: VPhoneField(
                key: const Key('input_secondary_phone'),
                label: 'SĐT phụ',
                controller: controllers.secondaryPhone,
                focusNode: controllers.focusNodes['secondaryPhone'],
                errorText: state.errors['secondaryPhone'],
                hintText: 'Nhập SĐT phụ',
                validateOnChanged: false,
                onChanged: cubit.updateSecondaryPhone,
              ),
            ),
            _LabeledTextField(
              fieldKey: const Key('input_email'),
              scrollKey: controllers.fieldKeys['email'],
              label: 'Email',
              controller: controllers.email,
              focusNode: controllers.focusNodes['email'],
              hintText: 'Nhập email',
              errorText: state.errors['email'],
              keyboardType: TextInputType.emailAddress,
              onChanged: cubit.updateEmail,
            ),
          ]
        : <Widget>[
            VField(
              key: const Key('input_organization_type'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const VFieldLabel('Loại tổ chức'),
                  VSelect<String>(
                    value: state.organizationTypeLabel.isEmpty
                        ? null
                        : state.organizationTypeLabel,
                    hintText: 'Chọn loại tổ chức',
                    items: const [
                      DropdownMenuItem(value: 'Công ty', child: Text('Công ty')),
                      DropdownMenuItem(
                        value: 'Hộ kinh doanh',
                        child: Text('Hộ kinh doanh'),
                      ),
                      DropdownMenuItem(value: 'Khác', child: Text('Khác')),
                    ],
                    onChanged: (value) {
                      if (value != null) cubit.updateOrganizationType(value);
                    },
                  ),
                ],
              ),
            ),
            _LabeledTextField(
              fieldKey: const Key('input_organization_name'),
              scrollKey: controllers.fieldKeys['organizationName'],
              label: 'Tên tổ chức',
              controller: controllers.organizationName,
              focusNode: controllers.focusNodes['organizationName'],
              hintText: 'Nhập tên tổ chức',
              isRequired: true,
              errorText: state.errors['organizationName'],
              onChanged: cubit.updateOrganizationName,
            ),
            _LabeledTextField(
              fieldKey: const Key('input_short_name'),
              label: 'Tên viết tắt',
              controller: controllers.shortName,
              hintText: 'Nhập tên viết tắt',
              onChanged: cubit.updateShortName,
            ),
            _LabeledTextField(
              fieldKey: const Key('input_international_name'),
              label: 'Tên quốc tế',
              controller: controllers.internationalName,
              hintText: 'Nhập tên quốc tế',
              onChanged: cubit.updateInternationalName,
            ),
            KeyedSubtree(
              key: controllers.fieldKeys['phone'],
              child: VPhoneField(
                key: const Key('input_phone'),
                label: 'SĐT chính',
                controller: controllers.phone,
                focusNode: controllers.focusNodes['phone'],
                isRequired: true,
                errorText: state.errors['phone'],
                hintText: 'Nhập SĐT chính',
                validateOnChanged: false,
                onChanged: cubit.updatePhone,
              ),
            ),
            _LabeledTextField(
              fieldKey: const Key('input_email'),
              scrollKey: controllers.fieldKeys['email'],
              label: 'Email',
              controller: controllers.email,
              focusNode: controllers.focusNodes['email'],
              hintText: 'Nhập email',
              errorText: state.errors['email'],
              keyboardType: TextInputType.emailAddress,
              onChanged: cubit.updateEmail,
            ),
          ];

    return _FieldStackOrGrid(isWide: isWide, children: children);
  }
}

class PartnerPrimaryContactFields extends StatelessWidget {
  const PartnerPrimaryContactFields({
    super.key,
    required this.state,
    required this.cubit,
    required this.controllers,
    required this.isWide,
  });

  final PartnerCreateState state;
  final PartnerCreateCubit cubit;
  final PartnerFormControllers controllers;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final fields = <Widget>[
      _LabeledTextField(
        fieldKey: const Key('input_primary_contact_title'),
        label: 'Danh xưng',
        controller: controllers.primaryContactTitle,
        hintText: 'Nhập danh xưng',
        onChanged: cubit.updatePrimaryContactTitle,
      ),
      _LabeledTextField(
        fieldKey: const Key('input_primary_contact_name'),
        scrollKey: controllers.fieldKeys['primaryContactName'],
        label: 'Họ và tên',
        controller: controllers.primaryContactName,
        focusNode: controllers.focusNodes['primaryContactName'],
        hintText: 'Nhập họ và tên',
        isRequired: true,
        errorText: state.errors['primaryContactName'],
        onChanged: cubit.updatePrimaryContactName,
      ),
      KeyedSubtree(
        key: controllers.fieldKeys['primaryContactPhone'],
        child: VPhoneField(
          key: const Key('input_primary_contact_phone'),
          label: 'SĐT chính',
          controller: controllers.primaryContactPhone,
          focusNode: controllers.focusNodes['primaryContactPhone'],
          isRequired: true,
          errorText: state.errors['primaryContactPhone'],
          hintText: 'Nhập SĐT chính',
          validateOnChanged: false,
          onChanged: cubit.updatePrimaryContactPhone,
        ),
      ),
      KeyedSubtree(
        key: controllers.fieldKeys['primaryContactSecondaryPhone'],
        child: VPhoneField(
          key: const Key('input_primary_contact_secondary_phone'),
          label: 'SĐT phụ',
          controller: controllers.primaryContactSecondaryPhone,
          focusNode: controllers.focusNodes['primaryContactSecondaryPhone'],
          errorText: state.errors['primaryContactSecondaryPhone'],
          hintText: 'Nhập SĐT phụ',
          validateOnChanged: false,
          onChanged: cubit.updatePrimaryContactSecondaryPhone,
        ),
      ),
      _LabeledTextField(
        fieldKey: const Key('input_primary_contact_email'),
        scrollKey: controllers.fieldKeys['primaryContactEmail'],
        label: 'Email',
        controller: controllers.primaryContactEmail,
        focusNode: controllers.focusNodes['primaryContactEmail'],
        hintText: 'Nhập email',
        errorText: state.errors['primaryContactEmail'],
        keyboardType: TextInputType.emailAddress,
        onChanged: cubit.updatePrimaryContactEmail,
      ),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VCheckbox(
          key: const Key('switch_add_primary_contact'),
          value: state.primaryContactEnabled,
          label: 'Thêm người liên hệ chính',
          onChanged: (value) => cubit.setPrimaryContactEnabled(value ?? false),
        ),
        if (state.primaryContactEnabled) ...[
          const SizedBox(height: VSpacing.space4),
          _FieldStackOrGrid(
            isWide: isWide,
            wide: const {4},
            children: fields,
          ),
        ],
      ],
    );
  }
}

class PartnerInvoiceFields extends StatelessWidget {
  const PartnerInvoiceFields({
    super.key,
    required this.state,
    required this.cubit,
    required this.controllers,
    required this.isWide,
  });

  final PartnerCreateState state;
  final PartnerCreateCubit cubit;
  final PartnerFormControllers controllers;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final isOrganization = state.partnerType == PartnerType.organization;
    final warning = state.showInvoiceWarning ? _organizationInvoiceWarning(state) : null;

    final fields = <Widget>[
      _LabeledTextField(
        fieldKey: const Key('input_tax_code'),
        scrollKey: controllers.fieldKeys['taxCode'],
        label: 'Mã số thuế',
        controller: controllers.taxCode,
        focusNode: controllers.focusNodes['taxCode'],
        hintText: 'Nhập MST (10 số, 12 số hoặc 10-3 số)',
        isRequired: isOrganization,
        errorText: state.errors['taxCode'],
        keyboardType: TextInputType.number,
        inputFormatters: [TaxCodeInputFormatter()],
        onChanged: cubit.updateTaxCode,
      ),
      _LabeledTextField(
        label: 'Tên xuất hóa đơn',
        controller: controllers.invoiceName,
        hintText: 'Nhập tên xuất hóa đơn',
        isRequired: isOrganization,
        onChanged: cubit.updateInvoiceName,
      ),
      _LabeledTextField(
        scrollKey: controllers.fieldKeys['invoiceEmail'],
        label: 'Email nhận hóa đơn',
        controller: controllers.invoiceEmail,
        focusNode: controllers.focusNodes['invoiceEmail'],
        hintText: 'Nhập email nhận hóa đơn',
        errorText: state.errors['invoiceEmail'],
        keyboardType: TextInputType.emailAddress,
        onChanged: cubit.updateInvoiceEmail,
      ),
      _LabeledMultilineField(
        fieldKey: const Key('input_invoice_address'),
        label: 'Địa chỉ xuất hóa đơn',
        controller: controllers.invoiceAddress,
        hintText: 'Nhập địa chỉ xuất hóa đơn',
        isRequired: isOrganization,
        onChanged: cubit.updateInvoiceAddress,
      ),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (warning != null) ...[
          VBanner(status: VBannerStatus.warning, title: warning),
          const SizedBox(height: VSpacing.space4),
        ],
        _FieldStackOrGrid(
          isWide: isWide,
          wide: const {2, 3},
          children: fields,
        ),
      ],
    );
  }
}

class PartnerDeliveryFields extends StatefulWidget {
  const PartnerDeliveryFields({
    super.key,
    required this.state,
    required this.cubit,
    required this.controllers,
    required this.isWide,
  });

  final PartnerCreateState state;
  final PartnerCreateCubit cubit;
  final PartnerFormControllers controllers;
  final bool isWide;

  @override
  State<PartnerDeliveryFields> createState() => _PartnerDeliveryFieldsState();
}

class _PartnerDeliveryFieldsState extends State<PartnerDeliveryFields> {
  late final Future<List<VnAdministrativeUnit>> _unitsFuture =
      VnAdministrativeUnitsLoader.load();

  Future<void> _openPicker(
    BuildContext context,
    List<VnAdministrativeUnit> units,
    int initialTab,
  ) async {
    final result = await showPartnerUnitPicker(
      context: context,
      units: units,
      province: widget.state.deliveryProvince.isEmpty
          ? null
          : widget.state.deliveryProvince,
      ward: widget.state.deliveryCommune.isEmpty
          ? null
          : widget.state.deliveryCommune,
      initialTab: initialTab,
    );
    if (result != null) {
      widget.cubit.updateDeliveryProvince(result.province.fullName);
      widget.cubit.updateDeliveryCommune(result.ward?.fullName ?? '');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final canSelectWard = state.deliveryProvince.isNotEmpty;

    return FutureBuilder<List<VnAdministrativeUnit>>(
      future: _unitsFuture,
      builder: (context, snapshot) {
        final units = snapshot.data ?? const <VnAdministrativeUnit>[];
        final fields = <Widget>[
          PartnerUnitField(
            fieldKey: const Key('input_delivery_province'),
            clearKey: const Key('input_delivery_province_clear'),
            label: 'Tỉnh / Thành phố',
            value: state.deliveryProvince.isEmpty ? null : state.deliveryProvince,
            hint: 'Chọn tỉnh / thành phố',
            icon: VIcons.location,
            enabled: units.isNotEmpty,
            onTap: () => _openPicker(context, units, 0),
            onClear: state.deliveryProvince.isNotEmpty
                ? () {
                    widget.cubit.updateDeliveryProvince('');
                    widget.cubit.updateDeliveryCommune('');
                  }
                : null,
          ),
          PartnerUnitField(
            fieldKey: const Key('input_delivery_commune'),
            clearKey: const Key('input_delivery_commune_clear'),
            label: 'Xã / Phường',
            value: state.deliveryCommune.isEmpty ? null : state.deliveryCommune,
            hint: canSelectWard
                ? 'Chọn xã / phường'
                : 'Chọn tỉnh / thành phố trước',
            icon: VIcons.apartment,
            enabled: canSelectWard && units.isNotEmpty,
            onTap: () => _openPicker(context, units, canSelectWard ? 1 : 0),
            onClear: state.deliveryCommune.isNotEmpty
                ? () => widget.cubit.updateDeliveryCommune('')
                : null,
          ),
          _LabeledMultilineField(
            fieldKey: const Key('input_delivery_address'),
            label: 'Địa chỉ chi tiết',
            controller: widget.controllers.deliveryAddress,
            hintText: 'Số nhà, tên đường...',
            onChanged: widget.cubit.updateDeliveryAddress,
          ),
        ];

        return _FieldStackOrGrid(
          isWide: widget.isWide,
          wide: const {2},
          children: fields,
        );
      },
    );
  }
}

class PartnerNoteField extends StatelessWidget {
  const PartnerNoteField({
    super.key,
    required this.state,
    required this.cubit,
    required this.controllers,
  });

  static const int maxNoteLength = 500;

  final PartnerCreateState state;
  final PartnerCreateCubit cubit;
  final PartnerFormControllers controllers;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return VField(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const VFieldLabel('Ghi chú nội bộ'),
          Stack(
            children: [
              VTextArea(
                key: const Key('input_note'),
                controller: controllers.note,
                minLines: 4,
                maxLines: 6,
                maxLength: maxNoteLength,
                onChanged: cubit.updateNote,
              ),
              Positioned(
                right: VSpacing.space3,
                bottom: 10,
                child: IgnorePointer(
                  child: Text(
                    '${state.note.length}/$maxNoteLength',
                    style: VTypography.caption.copyWith(color: colors.textMuted),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FieldStackOrGrid extends StatelessWidget {
  const _FieldStackOrGrid({
    required this.isWide,
    this.wide = const {},
    required this.children,
  });

  final bool isWide;
  final Set<int> wide;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (isWide) {
      return PartnerFieldGrid(wide: wide, children: children);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: VSpacing.space4),
          children[i],
        ],
      ],
    );
  }
}

String? _organizationInvoiceWarning(PartnerCreateState state) {
  if (state.partnerType != PartnerType.organization) return null;
  final missing = <String>[];
  if (state.taxCode.trim().isEmpty) missing.add('MST');
  if (state.invoiceName.trim().isEmpty) missing.add('tên xuất hóa đơn');
  if (state.invoiceAddress.trim().isEmpty) missing.add('địa chỉ hóa đơn');
  if (missing.isEmpty) return null;
  final joined = switch (missing.length) {
    1 => missing.single,
    2 => '${missing[0]} và ${missing[1]}',
    _ => '${missing.sublist(0, missing.length - 1).join(', ')} và ${missing.last}',
  };
  return 'Thiếu $joined. Vui lòng kiểm tra lại trước khi lưu.';
}
