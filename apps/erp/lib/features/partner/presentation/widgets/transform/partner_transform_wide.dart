import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:flutter/material.dart';

import '../../shared/partner_avatar.dart';
import '../../shared/partner_form_layout.dart';
import '../form/partner_save_summary.dart';
import 'partner_change_list.dart';
import 'partner_stepper.dart';
import 'partner_transform_person_card.dart';

/// Khung web cho bước 1 PT-11 (Q12).
class PartnerTransformStepOneWide extends StatelessWidget {
  const PartnerTransformStepOneWide({
    super.key,
    required this.person,
    required this.form,
    required this.blockingBanner,
    required this.checks,
    required this.canContinue,
    required this.onCancel,
    required this.onContinue,
  });

  final PersonProfileDto person;
  final Widget form;
  final Widget? blockingBanner;
  final List<PartnerSaveCheck> checks;
  final bool canContinue;
  final VoidCallback onCancel;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PartnerStepper(step: 1),
        Expanded(
          child: PartnerFormWideLayout(
            main: [
              ?blockingBanner,
              PartnerWideCard(
                title: 'Thông tin tổ chức (mới)',
                child: form,
              ),
            ],
            side: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(VRadius.card),
                    border: Border.all(color: colors.borderStrong),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(VSpacing.space5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Cá nhân hiện tại sẽ được lưu làm người liên hệ chính',
                          style: VTypography.caption.copyWith(
                            fontSize: 12,
                            height: 18 / 12,
                            fontWeight: FontWeight.w600,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: VSpacing.space3),
                        Row(
                          children: [
                            PartnerInitialsAvatar(name: person.fullName, size: 44),
                            const SizedBox(width: VSpacing.space3),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    person.fullName,
                                    style: VTypography.bodyDefault.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    person.phone,
                                    style: VTypography.bodySmall.copyWith(
                                      fontFamily: VTypography.monoFontFamily,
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
                ),
                const SizedBox(height: VSpacing.space4),
                PartnerSaveSummary(
                  title: 'Cần có để tiếp tục',
                  checks: checks,
                  primary: VButton(
                    key: const Key('transform_continue'),
                    label: 'Tiếp',
                    trailing: VIcons.arrowForward,
                    fullWidth: true,
                    onPressed: canContinue ? onContinue : null,
                  ),
                  secondary: VButton(
                    key: const Key('transform_cancel'),
                    label: 'Huỷ',
                    variant: VButtonVariant.tertiary,
                    fullWidth: true,
                    onPressed: onCancel,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Khung web cho bước 2 Xem trước PT-11 (Q12, Q13).
class PartnerTransformPreviewWide extends StatelessWidget {
  const PartnerTransformPreviewWide({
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
        const PartnerStepper(step: 2),
        Expanded(
          child: PartnerFormWideLayout(
            main: [
              Opacity(
                opacity: isSubmitting ? VOpacity.disabled : 1.0,
                child: IgnorePointer(
                  ignoring: isSubmitting,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (blockingBanner != null) ...[
                        blockingBanner!,
                        const SizedBox(height: VSpacing.space4),
                      ],
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(VRadius.card),
                          border: Border.all(color: colors.borderStrong),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(VSpacing.space6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        _Cap('Trước khi chuyển'),
                                        const SizedBox(height: 6),
                                        PartnerTransformPersonCard(
                                          name: person.fullName,
                                          subtitle: 'Cá nhân  •  $roleLabel',
                                          phone: person.phone,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 30),
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: colors.surfaceBrand,
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: VIcon(
                                        icon: VIcons.arrowForward,
                                        size: 16,
                                        color: colors.primary,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        _Cap('Sau khi chuyển'),
                                        const SizedBox(height: 6),
                                        PartnerTransformPersonCard(
                                          name: organization.organizationName,
                                          subtitle: 'Tổ chức  •  $roleLabel',
                                          phone: organization.phone,
                                          after: true,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              _Cap('Người liên hệ chính (từ hồ sơ cá nhân)'),
                              const SizedBox(height: 6),
                              PartnerTransformPersonCard(
                                name: person.fullName,
                                subtitle: 'Người liên hệ chính',
                                phone: person.phone,
                              ),
                            ],
                          ),
                        ),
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
            ],
            side: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(VRadius.card),
                border: Border.all(color: colors.borderStrong),
              ),
              child: Padding(
                padding: const EdgeInsets.all(VSpacing.space5),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Sẽ thay đổi',
                      style: VTypography.caption.copyWith(
                        fontSize: 12,
                        height: 18 / 12,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: VSpacing.space3),
                    Opacity(
                      opacity: isSubmitting ? VOpacity.disabled : 1.0,
                      child: PartnerChangeList(
                        items: [
                          const PartnerChangeItem('Loại hồ sơ', 'Cá nhân', 'Tổ chức'),
                          PartnerChangeItem(
                            'Tên',
                            person.fullName,
                            organization.organizationName,
                          ),
                          PartnerChangeItem(
                            'SĐT chính',
                            person.phone,
                            organization.phone,
                          ),
                          PartnerChangeItem(
                            'Người liên hệ chính',
                            null,
                            person.fullName,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: VSpacing.space4),
                    VButton(
                      key: const Key('transform_preview_continue'),
                      label: isSubmitting ? 'Đang chuyển…' : 'Xác nhận',
                      fullWidth: true,
                      isLoading: isSubmitting,
                      onPressed: isSubmitting ? null : onContinue,
                    ),
                    const SizedBox(height: VSpacing.space2),
                    VButton(
                      key: const Key('transform_preview_back'),
                      label: 'Quay lại',
                      variant: VButtonVariant.tertiary,
                      fullWidth: true,
                      onPressed: isSubmitting ? null : onBack,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Cap extends StatelessWidget {
  const _Cap(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Text(
      text,
      style: VTypography.caption.copyWith(
        fontSize: 12,
        height: 18 / 12,
        fontWeight: FontWeight.w600,
        color: colors.textSecondary,
      ),
    );
  }
}
