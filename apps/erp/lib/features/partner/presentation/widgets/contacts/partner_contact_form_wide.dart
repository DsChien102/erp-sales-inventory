import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../shared/partner_form_layout.dart';
import '../../shared/partner_web_crumb_header.dart';
import '../form/partner_save_summary.dart';
import 'partner_contact_form_fields.dart';
import 'partner_primary_switch_tile.dart';

/// PT-09 Thêm / sửa người liên hệ khổ web "Form + cột tóm tắt" (Q6, Q7, Q8, Q17).
class PartnerContactFormWide extends StatelessWidget {
  const PartnerContactFormWide({
    super.key,
    required this.isEdit,
    required this.organizationName,
    required this.isLoading,
    required this.isSubmitting,
    required this.errorMessage,
    required this.fields,
    required this.onChanged,
    required this.onSave,
    required this.onCancel,
  });

  final bool isEdit;
  final String? organizationName;
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final PartnerContactFormFields fields;
  final VoidCallback onChanged;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Scaffold(
      backgroundColor: colors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PartnerWebCrumbHeader(
            crumb: 'Người liên hệ',
            onCrumb: isSubmitting ? () {} : onCancel,
            title: Text(isEdit ? 'Chỉnh sửa liên hệ' : 'Thêm người liên hệ'),
            subtitle: organizationName != null ? Text(organizationName!) : null,
          ),
          if (isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else
            Expanded(
              child: PartnerFormWideLayout(
                main: [
                  if (errorMessage != null)
                    VBanner(
                      tone: VComponentTone.danger,
                      title: errorMessage!,
                    ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(VRadius.card),
                      border: Border.all(color: colors.borderStrong),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(VSpacing.space6),
                      child: PartnerFieldGrid(
                        wide: const {4, 5},
                        children: [
                          KeyedSubtree(
                            key: fields.fullNameFieldKey,
                            child: VField(
                              invalid: fields.fullNameError != null,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const VFieldLabel('Họ và tên', isRequired: true),
                                  VTextField(
                                    key: const Key('input_contact_fullname'),
                                    controller: fields.fullNameController,
                                    focusNode: fields.fullNameFocusNode,
                                    hintText: 'Nhập họ và tên người liên hệ',
                                    enabled: !isSubmitting,
                                    onChanged: (_) {
                                      if (fields.fullNameError != null) {
                                        fields.fullNameError = null;
                                      }
                                      onChanged();
                                    },
                                  ),
                                  if (fields.fullNameError != null)
                                    VFieldError(fields.fullNameError!),
                                ],
                              ),
                            ),
                          ),
                          KeyedSubtree(
                            key: fields.roleFieldKey,
                            child: VField(
                              invalid: fields.roleError != null,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const VFieldLabel('Vai trò liên hệ', isRequired: true),
                                  Focus(
                                    focusNode: fields.roleFocusNode,
                                    child: VSelect<String>(
                                      key: const Key('input_contact_role'),
                                      value: fields.selectedRole,
                                      hintText: 'Chọn vai trò',
                                      items: PartnerContactFormFields.roleOptions
                                          .map(
                                            (role) => DropdownMenuItem<String>(
                                              value: role,
                                              child: VText(role),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (val) {
                                        fields.selectedRole = val;
                                        fields.roleError = null;
                                        fields.notifyRoleChanged();
                                        onChanged();
                                      },
                                      enabled: !isSubmitting,
                                    ),
                                  ),
                                  if (fields.roleError != null)
                                    VFieldError(fields.roleError!),
                                ],
                              ),
                            ),
                          ),
                          KeyedSubtree(
                            key: fields.phoneFieldKey,
                            child: VPhoneField(
                              key: const Key('input_contact_phone'),
                              controller: fields.phoneController,
                              focusNode: fields.phoneFocusNode,
                              label: 'SĐT chính',
                              hintText: 'Nhập số điện thoại',
                              errorText: fields.phoneError,
                              enabled: !isSubmitting,
                              isRequired: true,
                              validateOnChanged: false,
                              onChanged: (_) {
                                if (fields.phoneError != null) {
                                  fields.phoneError = null;
                                }
                                onChanged();
                              },
                            ),
                          ),
                          KeyedSubtree(
                            key: fields.emailFieldKey,
                            child: VField(
                              invalid: fields.emailError != null,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const VFieldLabel('Email'),
                                  VTextField(
                                    key: const Key('input_contact_email'),
                                    controller: fields.emailController,
                                    focusNode: fields.emailFocusNode,
                                    hintText: 'Nhập địa chỉ email',
                                    keyboardType: TextInputType.emailAddress,
                                    enabled: !isSubmitting,
                                    onChanged: (_) {
                                      if (fields.emailError != null) {
                                        fields.emailError = null;
                                      }
                                      onChanged();
                                    },
                                  ),
                                  if (fields.emailError != null)
                                    VFieldError(fields.emailError!),
                                ],
                              ),
                            ),
                          ),
                          PartnerPrimarySwitchTile(
                            bordered: true,
                            value: fields.isPrimary,
                            enabled: !isSubmitting,
                            onChanged: (val) {
                              fields.isPrimary = val;
                              onChanged();
                            },
                          ),
                          VField(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const VFieldLabel('Ghi chú'),
                                VTextArea(
                                  key: const Key('input_contact_note'),
                                  controller: fields.noteController,
                                  hintText: 'Nhập ghi chú liên quan',
                                  maxLines: 3,
                                  enabled: !isSubmitting,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                side: ListenableBuilder(
                  listenable: fields.summaryListenable,
                  builder: (context, _) {
                    final name = fields.fullNameController.text.trim();
                    final display = name.isNotEmpty
                        ? name
                        : (isEdit ? 'Người liên hệ' : 'Người liên hệ mới');
                    final sub = fields.selectedRole ?? organizationName ?? '';

                    return PartnerSaveSummary(
                      who: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: colors.surfaceBrand,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: VIcon(
                              icon: VIcons.person,
                              size: 20,
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(width: VSpacing.space3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  display,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: VTypography.bodyDefault.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                if (sub.isNotEmpty)
                                  Text(
                                    sub,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: VTypography.bodySmall.copyWith(
                                      color: colors.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      checks: [
                        PartnerSaveCheck('Họ và tên', name.isNotEmpty),
                        PartnerSaveCheck(
                          'Vai trò liên hệ',
                          fields.selectedRole != null && fields.selectedRole!.isNotEmpty,
                        ),
                        PartnerSaveCheck(
                          'SĐT chính',
                          fields.phoneController.text.trim().isNotEmpty,
                        ),
                      ],
                      primary: VButton(
                        key: const Key('btn_save_view'),
                        label: 'Lưu',
                        fullWidth: true,
                        isLoading: isSubmitting,
                        onPressed: isSubmitting ? null : onSave,
                      ),
                      secondary: VButton(
                        label: 'Hủy',
                        variant: VButtonVariant.tertiary,
                        fullWidth: true,
                        onPressed: isSubmitting ? null : onCancel,
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
