import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

enum PriceRuleHistoryStateKind { noPermission, error, empty, noResult }

/// Trạng thái rỗng / lỗi / không quyền cho cả hai khổ (T4-F6 Q13).
class PriceRuleHistoryStateView extends StatelessWidget {
  const PriceRuleHistoryStateView({
    super.key,
    required this.kind,
    required this.wide,
    this.errorMessage,
    this.query = '',
    this.onAction,
  });

  final PriceRuleHistoryStateKind kind;
  final bool wide;
  final String? errorMessage;
  final String query;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    final (icon, isDanger, title, desc, btnLabel, btnKey) = switch (kind) {
      PriceRuleHistoryStateKind.noPermission => (
        VIcons.lock,
        false,
        'Bạn không có quyền xem lịch sử giá riêng',
        'Vui lòng liên hệ quản trị viên để được cấp quyền.',
        'Quay lại',
        null,
      ),
      PriceRuleHistoryStateKind.error => (
        VIcons.error,
        true,
        'Không tải được lịch sử',
        errorMessage ?? 'Không thể tải lịch sử. Vui lòng thử lại.',
        'Thử lại',
        const Key('btn_price_rule_history_retry'),
      ),
      PriceRuleHistoryStateKind.empty => (
        VIcons.history,
        false,
        'Chưa có lịch sử thay đổi',
        'Giá riêng này chưa phát sinh hoạt động nào.',
        'Quay lại chi tiết',
        null,
      ),
      PriceRuleHistoryStateKind.noResult => _noResultSpec(),
    };

    if (wide) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32), // t4.css:782
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              VIconBox(
                icon: icon,
                size: 64,
                iconSize: 32,
                isCircular: true,
                tone: isDanger ? VComponentTone.danger : VComponentTone.neutral,
              ),
              const SizedBox(height: 12), // t4.css:783
              Text(
                title,
                textAlign: TextAlign.center,
                style: VTypography.bodyDefault.copyWith(
                  height: 22 / 14, // t4.css:783
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 4), // t4.css:782
              Text(
                desc,
                textAlign: TextAlign.center,
                style: VTypography.bodySmall.copyWith(
                  height: 20 / 13, // t4.css:784
                  fontWeight: FontWeight.w500,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 16), // t4.css:784
              VButton(
                key: btnKey,
                label: btnLabel,
                variant: VButtonVariant.secondary,
                onPressed: onAction,
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 40, // t4.css:1112
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56, // t4.css:1113
            height: 56, // t4.css:1113
            margin: const EdgeInsets.only(bottom: 6), // t4.css:1113
            decoration: BoxDecoration(
              color: isDanger ? colors.dangerBg : VColors.neutral150, // t4.css:1113-1114
              shape: BoxShape.circle,
            ),
            child: Center(
              child: VIcon(
                icon: icon,
                size: 26, // t4.css:1113
                color: isDanger ? colors.danger : colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 6), // t4.css:1112
          Text(
            title,
            textAlign: TextAlign.center,
            style: VTypography.bodyDefault.copyWith(
              fontSize: 16, // t4.css:1115
              height: 22 / 16,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 6), // t4.css:1112
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280), // t4.css:1116
            child: Text(
              desc,
              textAlign: TextAlign.center,
              style: VTypography.bodySmall.copyWith(
                height: 18 / 13, // t4.css:1116
                color: colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 18), // t4.css:1112 + 1116
          VButton(
            key: btnKey,
            label: btnLabel,
            variant: VButtonVariant.secondary,
            onPressed: onAction,
          ),
        ],
      ),
    );
  }

  (VIcons, bool, String, String, String, Key?) _noResultSpec() {
    if (wide) {
      return (
        VIcons.search,
        false,
        'Không tìm thấy lịch sử phù hợp',
        'Thử điều chỉnh bộ lọc hoặc xóa bớt điều kiện lọc.',
        'Đặt lại bộ lọc',
        const Key('btn_price_rule_history_reset'),
      );
    }
    final q = query.trim();
    if (q.isNotEmpty) {
      return (
        VIcons.search,
        false,
        'Không tìm thấy hoạt động phù hợp',
        'Không có hoạt động nào khớp “$q”. Tìm theo tên việc hoặc người thực hiện.',
        'Xóa từ khóa',
        const Key('btn_price_rule_history_clear_query'),
      );
    }
    return (
      VIcons.search,
      false,
      'Không tìm thấy hoạt động phù hợp',
      'Thử bỏ bớt điều kiện lọc.',
      'Xóa lọc',
      const Key('btn_price_rule_history_reset'),
    );
  }
}
