import 'package:erp/core/widgets/web_list/web_list.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:c45_design_system/design_system.dart';
import '../../../../core/config/wide_layout.dart';

class SystemSettingsPage extends StatelessWidget {
  const SystemSettingsPage({super.key, this.canEditPaymentAccount = false});

  /// Chỉ Chủ được sửa tài khoản nhận tiền.
  final bool canEditPaymentAccount;

  @override
  Widget build(BuildContext context) {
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
        _SettingsEntry(
          icon: VIcons.description,
          title: 'Thiết lập hóa đơn điện tử',
          subtitle: 'Kết nối, chọn mẫu hóa đơn, cấu hình tự động phát hành và gửi HĐĐT',
          onTap: () {
            if (MediaQuery.sizeOf(context).width >= VBreakpoints.desktop) {
              context.go('/more/einvoice');
            } else {
              context.push('/more/einvoice');
            }
          },
        ),
        const SizedBox(height: VSpacing.space3),
        _SettingsEntry(
          icon: VIcons.inventory,
          title: 'Sản phẩm',
          subtitle: 'Giá bán, nhóm thông tin và trường tuỳ biến cho sản phẩm',
          onTap: () {
            if (isWideLayout(context)) {
              context.go('/more/product-settings');
            } else {
              context.push('/more/product-settings');
            }
          },
        ),
        if (canEditPaymentAccount) ...[
          const SizedBox(height: VSpacing.space3),
          _SettingsEntry(
            icon: VIcons.creditCard,
            title: 'Tài khoản nhận tiền',
            subtitle: 'Tài khoản ngân hàng để tạo mã VietQR khi khách chuyển khoản',
            onTap: () {
              if (isWideLayout(context)) {
                context.go('/more/payment-account');
              } else {
                context.push('/more/payment-account');
              }
            },
          ),
        ],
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

class _SettingsEntry extends StatelessWidget {
  const _SettingsEntry({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final VIcons icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return VCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: VSpacing.space4,
        vertical: VSpacing.space3 + 2,
      ),
      child: Row(
        children: [
          VIconBox(
            icon: icon,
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
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  variant: VTextVariant.headingH4,
                  color: colors.textPrimary,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const VGap.xs(),
                VText(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  variant: VTextVariant.bodySmall,
                  color: colors.textSecondary,
                ),
              ],
            ),
          ),
          const SizedBox(width: VSpacing.space2),
          VIcon(icon: VIcons.chevronRight, color: colors.textSecondary, size: 20),
        ],
      ),
    );
  }
}
