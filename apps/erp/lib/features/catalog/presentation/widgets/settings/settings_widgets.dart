import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Khối thẻ danh sách bo tròn viền 1px dùng cho iPhone SP-14, SP-15, SP-16, SP-18, SP-19, SP-20.
class SettingsRowBlock extends StatelessWidget {
  const SettingsRowBlock({
    super.key,
    required this.children,
    this.dividerIndent = 0,
  });

  final List<Widget> children;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        items.add(
          Divider(
            height: 1,
            thickness: 1,
            indent: dividerIndent,
            color: colors.borderDefault,
          ),
        );
      }
      items.add(children[i]);
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: items,
      ),
    );
  }
}

/// Một dòng trong [SettingsRowBlock] (Q6, Q22): ô icon 36 bo 10 + tên + mô tả + ›.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    this.rowKey,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Key? rowKey;
  final VIcons icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: rowKey,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 8, 10), // t2.css:1392
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: colors.surfaceBrand,
                    borderRadius: BorderRadius.circular(10), // t2.css:1394
                  ),
                  alignment: Alignment.center,
                  child: VIcon(
                    icon: icon,
                    size: 18,
                    color: colors.textBrand,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15, // t2.css:1396
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: VTypography.caption.copyWith(
                          height: 17 / 12, // t2.css:1397
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                VIcon(
                  icon: VIcons.chevronRight,
                  size: 18,
                  color: colors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Nhãn trạng thái nhóm cho web / iPhone (Q12, Q13).
class GroupStatusPill extends StatelessWidget {
  const GroupStatusPill({
    super.key,
    required this.isActive,
    this.compact = false,
  });

  final bool isActive;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final bg = isActive ? colors.successBg : (compact ? VColors.neutral150 : colors.background);
    final fg = isActive
        ? (compact ? colors.success : colors.primary)
        : (compact ? colors.textSecondary : colors.textMuted);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(VRadius.pill),
      ),
      child: Text(
        isActive ? 'Đang dùng' : 'Tạm tắt',
        softWrap: false,
        style: (compact ? VTypography.caption : VTypography.bodySmall).copyWith(
          height: compact ? null : 20 / 13,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

/// Chip thuộc tính trường trên bảng web SP-16 (Q12).
class FieldFlagChip extends StatelessWidget {
  const FieldFlagChip({
    super.key,
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      decoration: BoxDecoration(
        color: colors.background,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(VRadius.pill),
      ),
      child: Text(
        label,
        style: VTypography.caption.copyWith(
          height: 18 / 12,
          fontWeight: FontWeight.w500,
          color: colors.textSecondary,
        ),
      ),
    );
  }
}

/// Banner báo lỗi tải có nút Thử lại cho SP-18 (Q21, Q22).
class SettingsErrorBanner extends StatelessWidget {
  const SettingsErrorBanner({
    super.key,
    required this.message,
    this.canRetry = true,
    this.onRetry,
  });

  final String message;
  final bool canRetry;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.dangerBg,
        border: Border.all(color: colors.danger.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: Row(
        children: [
          VIcon(icon: VIcons.error, size: 18, color: colors.danger),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w500,
                color: colors.danger,
              ),
            ),
          ),
          if (canRetry && onRetry != null) ...[
            const SizedBox(width: 8),
            TextButton(
              key: const Key('btn_settings_retry'),
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: colors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Thử lại',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Khung trạng thái đang tải / rỗng / lỗi dùng cho SP-15 (Q10) và SP-20 (Q27).
class SettingsStateBody extends StatelessWidget {
  const SettingsStateBody._({
    required this.child,
  });

  factory SettingsStateBody.loading() {
    return const SettingsStateBody._(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 64),
        child: Center(
          child: SizedBox(
            width: 36,
            height: 36,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
        ),
      ),
    );
  }

  factory SettingsStateBody.empty({
    required VIcons icon,
    required String message,
    Widget? action,
  }) {
    return SettingsStateBody._(
      child: Builder(
        builder: (context) {
          final colors = context.vColors;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  VIcon(icon: icon, size: 64, color: colors.textMuted),
                  const SizedBox(height: 16),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: VTypography.bodyDefault.copyWith(
                      height: 22 / 14,
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                    ),
                  ),
                  if (action != null) ...[
                    const SizedBox(height: 16),
                    action,
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  factory SettingsStateBody.error({
    required String message,
    bool canRetry = true,
    VoidCallback? onRetry,
  }) {
    return SettingsStateBody._(
      child: Builder(
        builder: (context) {
          final colors = context.vColors;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Lỗi: $message',
                    textAlign: TextAlign.center,
                    style: VTypography.bodyDefault.copyWith(
                      height: 22 / 14,
                      color: colors.danger,
                    ),
                  ),
                  if (canRetry && onRetry != null) ...[
                    const SizedBox(height: 16),
                    VButton(
                      key: const Key('btn_settings_retry'),
                      label: 'Thử lại',
                      variant: VButtonVariant.secondary,
                      onPressed: onRetry,
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Thẻ bảng bo tròn dùng chung cho SP-15 và SP-16 web (Q7, Q12).
class SettingsTable extends StatelessWidget {
  const SettingsTable({
    super.key,
    required this.header,
    required this.body,
  });

  final Widget header;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            color: VColors.neutral50,
            child: header,
          ),
          body,
        ],
      ),
    );
  }
}

/// Bóng của dòng đang kéo trong danh sách sắp xếp của khu Cài đặt (Q9).
Widget settingsDragProxyDecorator(
  Widget child,
  int index,
  Animation<double> animation,
) {
  return Builder(
    builder: (context) => Material(
      elevation: 4,
      color: context.vColors.surface,
      child: child,
    ),
  );
}
