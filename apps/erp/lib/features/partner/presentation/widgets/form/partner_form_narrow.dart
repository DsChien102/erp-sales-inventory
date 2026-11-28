import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:flutter/material.dart';

import '../../../logic/partner_create_cubit.dart';
import '../../../logic/partner_create_state.dart';
import '../../shared/partner_form_layout.dart';
import '../../shared/partner_narrow_bar.dart';
import 'partner_form_fields.dart';
import 'partner_form_footer.dart';

/// Khung form tạo / sửa KH & NCC khổ iPhone (`.mfm-*`).
class PartnerFormNarrow extends StatefulWidget {
  const PartnerFormNarrow({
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

  @override
  State<PartnerFormNarrow> createState() => _PartnerFormNarrowState();
}

class _PartnerFormNarrowState extends State<PartnerFormNarrow> {
  final Set<PartnerCreateSection> _expanded = {};

  bool _isCollapsed(PartnerCreateSection section) {
    if (_expanded.contains(section)) return false;
    final s = widget.state;
    return switch (section) {
      PartnerCreateSection.delivery =>
        s.deliveryProvince.isEmpty && s.deliveryAddress.trim().isEmpty,
      PartnerCreateSection.note => s.note.trim().isEmpty,
      _ => false,
    };
  }

  String _sectionTitle(PartnerCreateSection section) {
    return switch (section) {
      PartnerCreateSection.role => 'Vai trò giao dịch',
      PartnerCreateSection.main =>
        widget.state.partnerType == PartnerType.person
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
      PartnerCreateSection.invoice
          when widget.state.partnerType == PartnerType.organization =>
        null,
      _ => PartnerFormTagKind.optional,
    };
  }

  Widget _sectionBody(PartnerCreateSection section) {
    return switch (section) {
      PartnerCreateSection.role => PartnerRoleFields(
        state: widget.state,
        cubit: widget.cubit,
        controllers: widget.controllers,
      ),
      PartnerCreateSection.main => PartnerMainFields(
        state: widget.state,
        cubit: widget.cubit,
        controllers: widget.controllers,
        isWide: false,
      ),
      PartnerCreateSection.primaryContact => PartnerPrimaryContactFields(
        state: widget.state,
        cubit: widget.cubit,
        controllers: widget.controllers,
        isWide: false,
      ),
      PartnerCreateSection.invoice => PartnerInvoiceFields(
        state: widget.state,
        cubit: widget.cubit,
        controllers: widget.controllers,
        isWide: false,
      ),
      PartnerCreateSection.delivery => PartnerDeliveryFields(
        state: widget.state,
        cubit: widget.cubit,
        controllers: widget.controllers,
        isWide: false,
      ),
      PartnerCreateSection.note => PartnerNoteField(
        state: widget.state,
        cubit: widget.cubit,
        controllers: widget.controllers,
      ),
    };
  }

  String? _needLine() {
    final s = widget.state;
    if (s.isReadOnly) return null;
    if (s.isEditMode && !s.isDirty) return 'Chưa có thay đổi để lưu.';
    final isPerson = s.partnerType == PartnerType.person;
    final missing = <String>[
      if (s.roles.isEmpty) 'vai trò',
      if ((isPerson ? s.fullName : s.organizationName).trim().isEmpty)
        isPerson ? 'họ và tên' : 'tên tổ chức',
      if (s.phone.trim().isEmpty) 'SĐT chính',
    ];
    if (missing.isEmpty) return null;
    return 'Cần có để lưu: ${missing.join(', ')}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final state = widget.state;
    final subtitle = state.isLoading
        ? null
        : 'Loại hồ sơ: ${state.partnerType == PartnerType.person ? 'Cá nhân' : 'Tổ chức'}';

    if (state.isLoading) {
      return Column(
        children: [
          PartnerNarrowBar(
            title: widget.title,
            onBack: widget.onCancel,
          ),
          const Expanded(child: Center(child: VLoading())),
        ],
      );
    }

    final openSections = state.sections.where((s) => !_isCollapsed(s)).toList();
    final foldedSections = state.sections.where(_isCollapsed).toList();
    final canPress = state.canSubmit && !state.isReadOnly && !state.isSubmitting;

    return ColoredBox(
      color: colors.background,
      child: Column(
        children: [
          PartnerNarrowBar(
            title: widget.title,
            subtitle: subtitle,
            onBack: widget.onCancel,
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: widget.scrollController,
              padding: const EdgeInsets.all(VSpacing.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.generalError case final generalError?) ...[
                    VBanner(status: VBannerStatus.error, title: generalError),
                    const SizedBox(height: VSpacing.space5),
                  ],
                  for (var i = 0; i < openSections.length; i++) ...[
                    if (i > 0) const SizedBox(height: VSpacing.space5),
                    PartnerFormGroup(
                      title: _sectionTitle(openSections[i]),
                      tag: _sectionTag(openSections[i]),
                      child: _sectionBody(openSections[i]),
                    ),
                  ],
                  if (foldedSections.isNotEmpty) ...[
                    const SizedBox(height: VSpacing.space5),
                    for (var i = 0; i < foldedSections.length; i++) ...[
                      if (i > 0) const SizedBox(height: VSpacing.space2),
                      PartnerFormCollapsedRow(
                        title: _sectionTitle(foldedSections[i]),
                        onTap: () =>
                            setState(() => _expanded.add(foldedSections[i])),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
          PartnerFormFooter(
            need: _needLine(),
            primaryLabel: state.isEditMode ? 'Lưu thay đổi' : 'Lưu & Xem',
            secondaryLabel: 'Hủy',
            onPrimary: canPress ? widget.onSubmit : null,
            onSecondary: widget.onCancel,
            busy: state.isSubmitting,
          ),
        ],
      ),
    );
  }
}
