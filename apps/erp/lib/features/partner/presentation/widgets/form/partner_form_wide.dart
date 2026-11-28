import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:flutter/material.dart';

import '../../../logic/partner_create_cubit.dart';
import '../../../logic/partner_create_state.dart';
import '../../shared/partner_form_layout.dart';
import '../../shared/partner_web_crumb_header.dart';
import 'partner_form_fields.dart';
import 'partner_save_summary.dart';

/// Khung form tạo / sửa KH & NCC khổ web (`.wfm-*`).
class PartnerFormWide extends StatelessWidget {
  const PartnerFormWide({
    super.key,
    required this.title,
    required this.state,
    required this.cubit,
    required this.controllers,
    required this.scrollController,
    required this.onCancel,
    required this.onSubmit,
  });

  final String title;
  final PartnerCreateState state;
  final PartnerCreateCubit cubit;
  final PartnerFormControllers controllers;
  final ScrollController scrollController;
  final VoidCallback onCancel;
  final VoidCallback onSubmit;

  String _sectionTitle(PartnerCreateSection section) {
    return switch (section) {
      PartnerCreateSection.role => 'Vai trò giao dịch',
      PartnerCreateSection.main =>
        state.partnerType == PartnerType.person
            ? 'Thông tin cá nhân'
            : 'Thông tin tổ chức',
      PartnerCreateSection.primaryContact => 'Người liên hệ chính',
      PartnerCreateSection.invoice => 'Hóa đơn / thuế',
      PartnerCreateSection.delivery => 'Địa chỉ giao hàng',
      PartnerCreateSection.note => 'Ghi chú',
    };
  }

  PartnerFormTagKind? _sectionTag(PartnerCreateSection section) {
    return switch (section) {
      PartnerCreateSection.role || PartnerCreateSection.main =>
        PartnerFormTagKind.required,
      PartnerCreateSection.primaryContact ||
      PartnerCreateSection.delivery ||
      PartnerCreateSection.note =>
        PartnerFormTagKind.optional,
      PartnerCreateSection.invoice => null,
    };
  }

  Widget _sectionBody(PartnerCreateSection section) {
    return switch (section) {
      PartnerCreateSection.role => PartnerRoleFields(
        state: state,
        cubit: cubit,
        controllers: controllers,
        showDescription: false,
      ),
      PartnerCreateSection.main => PartnerMainFields(
        state: state,
        cubit: cubit,
        controllers: controllers,
        isWide: true,
      ),
      PartnerCreateSection.primaryContact => PartnerPrimaryContactFields(
        state: state,
        cubit: cubit,
        controllers: controllers,
        isWide: true,
      ),
      PartnerCreateSection.invoice => PartnerInvoiceFields(
        state: state,
        cubit: cubit,
        controllers: controllers,
        isWide: true,
      ),
      PartnerCreateSection.delivery => PartnerDeliveryFields(
        state: state,
        cubit: cubit,
        controllers: controllers,
        isWide: true,
      ),
      PartnerCreateSection.note => PartnerNoteField(
        state: state,
        cubit: cubit,
        controllers: controllers,
      ),
    };
  }

  String _roleText() {
    if (state.roles.length == 2) return 'KH & NCC';
    if (state.roles.contains(PartnerRoleType.customer)) return 'Khách hàng';
    if (state.roles.contains(PartnerRoleType.supplier)) return 'Nhà cung cấp';
    return 'Chưa có vai trò';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isPerson = state.partnerType == PartnerType.person;
    final header = PartnerWebCrumbHeader(
      crumb: state.isEditMode ? 'Hồ sơ KH & NCC' : 'KH & NCC',
      onCrumb: onCancel,
      title: Text(title),
    );

    if (state.isLoading) {
      return ColoredBox(
        color: colors.background,
        child: Column(
          children: [
            header,
            const Expanded(child: Center(child: VLoading())),
          ],
        ),
      );
    }

    final displayName = (isPerson ? state.fullName : state.organizationName).trim();
    final whoName = displayName.isNotEmpty
        ? displayName
        : (isPerson ? 'Cá nhân mới' : 'Tổ chức mới');
    final canPress = state.canSubmit && !state.isReadOnly && !state.isSubmitting;
    final sections = state.sections;

    return ColoredBox(
      color: colors.background,
      child: Column(
        children: [
          header,
          Expanded(
            child: PartnerFormWideLayout(
              controller: scrollController,
              main: [
                if (state.generalError case final generalError?)
                  VBanner(status: VBannerStatus.error, title: generalError),
                PartnerWideCard(
                  number: 1,
                  title: 'Loại hồ sơ',
                  // `.wfm-locktag`: không nền, chữ 14 w600, icon 16 (form-web.css:17-21).
                  trailing: Row(
                    key: const Key('wfm_locktag'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      VIcon(
                        icon: VIcons.lock,
                        size: 16,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isPerson ? 'Cá nhân' : 'Tổ chức',
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 14,
                          height: 22 / 14,
                          fontWeight: FontWeight.w600,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                for (var i = 0; i < sections.length; i++)
                  PartnerWideCard(
                    number: i + 2,
                    title: _sectionTitle(sections[i]),
                    tag: _sectionTag(sections[i]),
                    description: sections[i] == PartnerCreateSection.role
                        ? 'Chọn vai trò giao dịch của hồ sơ này.'
                        : null,
                    child: _sectionBody(sections[i]),
                  ),
              ],
              side: PartnerSaveSummary(
                who: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colors.successBg,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: VIcon(
                        icon: isPerson ? VIcons.person : VIcons.apartment,
                        size: 20,
                        color: colors.textBrand,
                      ),
                    ),
                    const SizedBox(width: VSpacing.space3),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            whoName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VTypography.bodyDefault.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                          ),
                          Text(
                            _roleText(),
                            style: VTypography.caption.copyWith(
                              fontSize: 12,
                              height: 18 / 12,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                checks: [
                  PartnerSaveCheck('Vai trò giao dịch', state.roles.isNotEmpty),
                  PartnerSaveCheck(
                    isPerson ? 'Họ và tên' : 'Tên tổ chức',
                    displayName.isNotEmpty,
                  ),
                  PartnerSaveCheck('SĐT chính', state.phone.trim().isNotEmpty),
                ],
                note: state.isEditMode && !state.isDirty
                    ? 'Chưa có thay đổi để lưu.'
                    : null,
                primary: SizedBox(
                  width: double.infinity,
                  child: VButton(
                    key: const Key('btn_save_view'),
                    label: state.isEditMode ? 'Lưu thay đổi' : 'Lưu & Xem',
                    isLoading: state.isSubmitting,
                    onPressed: canPress ? onSubmit : null,
                  ),
                ),
                secondary: SizedBox(
                  width: double.infinity,
                  child: VButton(
                    label: 'Hủy',
                    variant: VButtonVariant.tertiary,
                    onPressed: state.isSubmitting ? null : onCancel,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
