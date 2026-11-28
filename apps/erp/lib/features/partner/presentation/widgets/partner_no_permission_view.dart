import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/wide_layout.dart';
import '../shared/partner_web_page_header.dart';

/// Màn "không có quyền xem KH & NCC" (key `wgt_e01_u02_fr01_02`).
///
/// Dùng chung cho trang danh sách và shell khu KH & NCC: shell trả view này
/// cho cả `/partner` lẫn `/partner/:id` khi thiếu `partner.view`.
class PartnerNoPermissionView extends StatelessWidget {
  const PartnerNoPermissionView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final wide = isWideLayout(context);

    if (wide) {
      return Scaffold(
        key: const Key('wgt_e01_u02_fr01_02'),
        backgroundColor: colors.background,
        body: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PartnerWebPageHeader(title: 'KH & NCC'),
            Expanded(
              child: Center(
                child: VEmptyState(
                  child: VEmptyHeader(
                    children: [
                      VEmptyMedia(icon: VIcons.lock),
                      VEmptyTitle('Bạn không có quyền xem\nKH & NCC'),
                      VEmptyDescription(
                        'Liên hệ quản trị viên để được cấp quyền.',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      key: const Key('wgt_e01_u02_fr01_02'),
      backgroundColor: colors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 57, // t3.css:38
              padding: const EdgeInsets.symmetric(horizontal: VSpacing.space4),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(bottom: BorderSide(color: colors.borderDefault)),
              ),
              alignment: Alignment.centerLeft,
              child: Text(
                'KH & NCC',
                style: VTypography.headingH3.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 26 / 18,
                  color: colors.textPrimary,
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    VSpacing.space8,
                    VSpacing.space6,
                    VSpacing.space8,
                    64,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72, // list-mobile.css:62
                        height: 72,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: VColors.neutral150,
                          shape: BoxShape.circle,
                        ),
                        child: VIcon(
                          icon: VIcons.lock,
                          size: 32,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: VSpacing.space5),
                      Text(
                        'Bạn không có quyền xem\nKH & NCC',
                        textAlign: TextAlign.center,
                        style: VTypography.headingH3.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 26 / 18,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: VSpacing.space2),
                      Text(
                        'Liên hệ quản trị viên để được cấp quyền.',
                        textAlign: TextAlign.center,
                        style: VTypography.bodyDefault.copyWith(
                          fontWeight: FontWeight.w500,
                          height: 22 / 14,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: VSpacing.space6),
                      VButton(
                        label: 'Về Trang chủ',
                        leading: VIcons.home,
                        variant: VButtonVariant.secondary,
                        onPressed: () => context.go('/'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
