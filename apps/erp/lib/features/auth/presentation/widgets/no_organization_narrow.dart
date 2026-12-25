import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/flow/flow_layout.dart';
import '../auth_layout.dart';
import 'no_organization_content.dart';

/// Bố cục iPhone của Chưa thuộc tổ chức (prototype `app/verify.js` `noOrgPage`, `.t1-noorgm*`):
/// biểu tượng + tiêu đề + mô tả canh giữa vùng trên, "Nhập mã lời mời" và "Đăng xuất" (link) ở đáy.
class NoOrganizationNarrow extends StatelessWidget {
  const NoOrganizationNarrow({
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
      backgroundColor: colors.surface,
      body: SafeArea(
        minimum: const EdgeInsets.only(bottom: VSpacing.md),
        child: VContentWidth(
          maxWidth: authMaxWidth,
          alignment: Alignment.topCenter,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: VSpacing.screenMobile,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(VSpacing.lg).copyWith(
                              left: VSpacing.md,
                              right: VSpacing.md,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                FlowIcon.large(content.icon, tone: content.tone),
                                const SizedBox(height: VSpacing.md),
                                Semantics(
                                  header: true,
                                  child: VText(
                                    content.title,
                                    variant: VTextVariant.headingH2,
                                    color: colors.textPrimary,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                const SizedBox(height: VSpacing.sm),
                                VText(
                                  content.description,
                                  variant: VTextVariant.bodyDefault,
                                  color: colors.textSecondary,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                        VButton(
                          key: content.primaryKey,
                          label: content.primaryLabel,
                          fullWidth: true,
                          onPressed: content.onPrimary,
                        ),
                        const SizedBox(height: VSpacing.xs),
                        Center(
                          child: VButton(
                            key: const Key('no_organization_sign_out'),
                            label: 'Đăng xuất',
                            variant: VButtonVariant.link,
                            onPressed: onSignOut,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
