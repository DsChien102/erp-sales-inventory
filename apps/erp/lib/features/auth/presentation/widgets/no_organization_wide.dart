import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/flow/flow_layout.dart';
import 'no_organization_content.dart';

/// Bố cục web của Chưa thuộc tổ chức (prototype `app/web/verify.js` `noOrgPage`, `.t1-noorg*`):
/// thẻ ngang cột 560 giữa màn — ô tòa nhà 48 | tiêu đề, mô tả, hai nút (chính bên phải).
class NoOrganizationWide extends StatelessWidget {
  const NoOrganizationWide({
    super.key,
    required this.content,
    required this.onSignOut,
  });

  final NoOrganizationContent content;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: FlowColumn(
          maxWidth: 560,
          centerVertically: true,
          children: [
            FlowCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FlowIcon.medium(content.icon, tone: content.tone),
                  const SizedBox(width: VSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: VText(
                            content.title,
                            variant: VTextVariant.headingH2,
                            color: colors.textPrimary,
                            style: const TextStyle(
                              fontSize: 20,
                              height: 28 / 20,
                              letterSpacing: 0,
                            ),
                          ),
                        ),
                        const SizedBox(height: VSpacing.sm),
                        VText(
                          content.description,
                          variant: VTextVariant.bodyDefault,
                          color: colors.textSecondary,
                        ),
                        const SizedBox(height: VSpacing.lg),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Wrap(
                            alignment: WrapAlignment.end,
                            spacing: VSpacing.cozy,
                            runSpacing: VSpacing.cozy,
                            children: [
                              VButton(
                                key: const Key('no_organization_sign_out'),
                                label: 'Đăng xuất',
                                variant: VButtonVariant.secondary,
                                onPressed: onSignOut,
                              ),
                              VButton(
                                key: content.primaryKey,
                                label: content.primaryLabel,
                                onPressed: content.onPrimary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
