import 'package:erp/core/widgets/web_list/web_list.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:c45_design_system/design_system.dart';
import '../../../../core/config/wide_layout.dart';

class SystemSettingsPage extends StatelessWidget {
  const SystemSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    // Web ≥ 1024: mở từ menu "Quản lý" của thanh biểu tượng, không có trang Thêm để quay về (10-8c).
    final webHead = WebPageScaffold.appliesTo(context);
    final list = ListView(
      padding: webHead
          ? const EdgeInsets.fromLTRB(32, 0, 32, 24)
          : const EdgeInsets.symmetric(
              horizontal: VSpacing.screenMobile,
              vertical: VSpacing.space4,
            ),
      children: [
        VCard(
          onTap: () {
            if (MediaQuery.sizeOf(context).width >= VBreakpoints.desktop) {
              context.go('/more/einvoice');
            } else {
              context.push('/more/einvoice');
            }
          },
          padding: const EdgeInsets.symmetric(
            horizontal: VSpacing.space4,
            vertical: VSpacing.space3 + 2,
          ),
          child: Row(
            children: [
              VIconBox(
                icon: VIcons.description,
                size: 44,
                iconSize: 20,
                iconColor: colors.primary,
                borderRadius: VRadius.r12,
              ),
              const SizedBox(width: VSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VText(
                      'Thiết lập hóa đơn điện tử',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      variant: VTextVariant.headingH4,
                      color: colors.textPrimary,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const VGap.xs(),
                    VText(
                      'Kết nối, chọn mẫu hóa đơn, cấu hình tự động phát hành và gửi HĐĐT',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      variant: VTextVariant.bodySmall,
                      color: colors.textSecondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: VSpacing.space2),
              VIcon(
                icon: VIcons.chevronRight,
                color: colors.textSecondary,
                size: 20,
              ),
            ],
          ),
        ),
        const SizedBox(height: VSpacing.space3),
        VCard(
          onTap: () {
            if (isWideLayout(context)) {
              context.go('/more/product-settings');
            } else {
              context.push('/more/product-settings');
            }
          },
          padding: const EdgeInsets.symmetric(
            horizontal: VSpacing.space4,
            vertical: VSpacing.space3 + 2,
          ),
          child: Row(
            children: [
              VIconBox(
                icon: VIcons.inventory,
                size: 44,
                iconSize: 20,
                iconColor: colors.primary,
                borderRadius: VRadius.r12,
              ),
              const SizedBox(width: VSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VText(
                      'Sản phẩm',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      variant: VTextVariant.headingH4,
                      color: colors.textPrimary,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const VGap.xs(),
                    VText(
                      'Giá bán, nhóm thông tin và trường tuỳ biến cho sản phẩm',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      variant: VTextVariant.bodySmall,
                      color: colors.textSecondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: VSpacing.space2),
              VIcon(
                icon: VIcons.chevronRight,
                color: colors.textSecondary,
                size: 20,
              ),
            ],
          ),
        ),
      ],
    );

    if (webHead) return WebPageScaffold(title: 'Thiết lập', body: list);
    return VPageScaffold(
      title: 'Thiết lập',
      showBackButton: MediaQuery.sizeOf(context).width < VBreakpoints.desktop,
      body: list,
    );
  }
}
