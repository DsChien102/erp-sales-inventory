import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:flutter/material.dart';

import '../../shared/partner_avatar.dart';
import '../../shared/partner_form_layout.dart';
import 'partner_step_bars.dart';
import 'partner_transform_person_card.dart';

/// Khung iPhone cho bước 1 PT-11 (Q11).
class PartnerTransformStepOneNarrow extends StatelessWidget {
  const PartnerTransformStepOneNarrow({
    super.key,
    required this.person,
    required this.form,
    required this.blockingBanner,
    required this.needText,
    required this.canContinue,
    required this.onCancel,
    required this.onContinue,
  });

  final PersonProfileDto person;
  final Widget form;
  final Widget? blockingBanner;
  final String? needText;
  final bool canContinue;
  final VoidCallback onCancel;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PartnerStepBars(step: 1, label: 'Thông tin tổ chức'),
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(VSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PartnerFormGroup(
                  title: 'Thông tin tổ chức (mới)',
                  tag: PartnerFormTagKind.required,
                  child: form,
                ),
                const SizedBox(height: VSpacing.space4),
                PartnerFormGroup(
                  title: 'Người liên hệ chính',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Cá nhân hiện tại sẽ được lưu làm người liên hệ chính',
                        style: VTypography.bodySmall.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: VSpacing.space3),
                      Row(
                        children: [
                          PartnerInitialsAvatar(name: person.fullName, size: 40),
                          const SizedBox(width: VSpacing.space3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  person.fullName,
                                  style: VTypography.bodyDefault.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                Text(
                                  person.phone,
                                  style: VTypography.bodySmall.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (blockingBanner != null) ...[
                  const SizedBox(height: VSpacing.space4),
                  blockingBanner!,
                ],
              ],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(top: BorderSide(color: colors.borderDefault)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                VSpacing.space4,
                VSpacing.space3,
                VSpacing.space4,
                VSpacing.space3,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (needText != null && needText!.isNotEmpty) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: VIcon(
                            icon: VIcons.info,
                            size: 16,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            needText!,
                            style: VTypography.bodySmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: VButton(
                          key: const Key('transform_cancel'),
                          label: 'Huỷ',
                          variant: VButtonVariant.secondary,
                          foregroundColor: colors.success,
                          onPressed: onCancel,
                        ),
                      ),
                      const SizedBox(width: VSpacing.space3),
                      Expanded(
                        child: VButton(
                          key: const Key('transform_continue'),
                          label: 'Tiếp',
                          onPressed: canContinue ? onContinue : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Khung iPhone cho bước 2 Xem trước PT-11 (Q11, Q13).
class PartnerTransformPreviewNarrow extends StatelessWidget {
  const PartnerTransformPreviewNarrow({
    super.key,
    required this.person,
    required this.organization,
    required this.roleLabel,
    required this.blockingBanner,
    required this.isSubmitting,
    required this.onBack,
    required this.onContinue,
  });

  final PersonProfileDto person;
  final OrganizationProfileInput organization;
  final String roleLabel;
  final Widget? blockingBanner;
  final bool isSubmitting;
  final VoidCallback onBack;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PartnerStepBars(step: 2, label: 'Xem trước'),
        Expanded(
          child: Opacity(
            opacity: isSubmitting ? VOpacity.disabled : 1.0,
            child: IgnorePointer(
              ignoring: isSubmitting,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(VSpacing.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (blockingBanner != null) ...[
                      blockingBanner!,
                      const SizedBox(height: VSpacing.space4),
                    ],
                    _SectionCaption('Trước khi chuyển'),
                    const SizedBox(height: VSpacing.space2),
                    PartnerTransformPersonCard(
                      name: person.fullName,
                      subtitle: 'Cá nhân  •  $roleLabel',
                      phone: person.phone,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: VSpacing.space2),
                      child: Center(
                        child: Icon(
                          Icons.arrow_downward_rounded,
                          size: 20,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    _SectionCaption('Sau khi chuyển'),
                    const SizedBox(height: VSpacing.space2),
                    PartnerTransformPersonCard(
                      name: organization.organizationName,
                      subtitle: 'Tổ chức  •  $roleLabel',
                      phone: organization.phone,
                      after: true,
                    ),
                    const SizedBox(height: VSpacing.space4),
                    _SectionCaption('Người liên hệ chính (từ hồ sơ cá nhân)'),
                    const SizedBox(height: VSpacing.space2),
                    PartnerTransformPersonCard(
                      name: person.fullName,
                      subtitle: 'Người liên hệ chính',
                      phone: person.phone,
                    ),
                    const SizedBox(height: VSpacing.space4),
                    const VBanner(
                      status: VBannerStatus.info,
                      title: 'Lịch sử giao dịch và dữ liệu liên quan sẽ được giữ nguyên.',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(top: BorderSide(color: colors.borderDefault)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                VSpacing.space4,
                VSpacing.space3,
                VSpacing.space4,
                VSpacing.space3,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: VButton(
                      key: const Key('transform_preview_back'),
                      label: 'Quay lại',
                      variant: VButtonVariant.secondary,
                      foregroundColor: colors.success,
                      onPressed: isSubmitting ? null : onBack,
                    ),
                  ),
                  const SizedBox(width: VSpacing.space3),
                  Expanded(
                    child: VButton(
                      key: const Key('transform_preview_continue'),
                      label: isSubmitting ? 'Đang chuyển…' : 'Xác nhận',
                      isLoading: isSubmitting,
                      onPressed: isSubmitting ? null : onContinue,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionCaption extends StatelessWidget {
  const _SectionCaption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        text,
        style: VTypography.bodyDefault.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: colors.textPrimary,
        ),
      ),
    );
  }
}
