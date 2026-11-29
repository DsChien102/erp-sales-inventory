import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../shared/partner_form_layout.dart';
import '../../shared/partner_narrow_bar.dart';
import '../form/partner_form_footer.dart';
import 'partner_contact_form_fields.dart';
import 'partner_primary_switch_tile.dart';

/// PT-09 Thêm / sửa người liên hệ khổ iPhone (Q5, Q7, Q8, Q17).
class PartnerContactFormNarrow extends StatelessWidget {
  const PartnerContactFormNarrow({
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
          PartnerNarrowBar(
            title: isEdit ? 'Chỉnh sửa liên hệ' : 'Thêm người liên hệ',
            subtitle: organizationName,
            onBack: isSubmitting ? null : onCancel,
          ),
          if (isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else ...[
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(VSpacing.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(VSpacing.space3),
                        decoration: BoxDecoration(
                          color: colors.danger.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(VRadius.card),
                          border: Border.all(
                            color: colors.danger.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          errorMessage!,
                          style: VTypography.bodySmall.copyWith(
                            color: colors.danger,
                          ),
                        ),
                      ),
                      const SizedBox(height: VSpacing.space4),
                    ],
                    PartnerFormGroup(
                      title: 'Thông tin liên hệ',
                      tag: PartnerFormTagKind.required,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                          const SizedBox(height: VSpacing.space4),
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
                          const SizedBox(height: VSpacing.space4),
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
                          const SizedBox(height: VSpacing.space4),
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
                        ],
                      ),
                    ),
                    const SizedBox(height: VSpacing.space4),
                    PartnerFormGroup(
                      title: 'Trong tổ chức',
                      child: PartnerPrimarySwitchTile(
                        value: fields.isPrimary,
                        enabled: !isSubmitting,
                        onChanged: (val) {
                          fields.isPrimary = val;
                          onChanged();
                        },
                      ),
                    ),
                    const SizedBox(height: VSpacing.space4),
                    PartnerFormGroup(
                      title: 'Ghi chú',
                      tag: PartnerFormTagKind.optional,
                      child: VTextArea(
                        key: const Key('input_contact_note'),
                        controller: fields.noteController,
                        hintText: 'Nhập ghi chú liên quan',
                        maxLines: 3,
                        enabled: !isSubmitting,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ListenableBuilder(
              listenable: fields.summaryListenable,
              builder: (context, _) => PartnerFormFooter(
                need: fields.missingNeedText,
                primaryLabel: 'Lưu',
                secondaryLabel: 'Hủy',
                busy: isSubmitting,
                onPrimary: isSubmitting ? null : onSave,
                onSecondary: isSubmitting ? null : onCancel,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
