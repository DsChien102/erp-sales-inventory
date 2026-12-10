import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models.dart';
import '../../../logic/price_rule_list_view.dart';

/// Nút "‹ Khác" trên đầu trang (iPhone luôn hiện; web hiện khi < 1024 — Q16).
class PriceRuleBackMoreButton extends StatelessWidget {
  const PriceRuleBackMoreButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Semantics(
      button: true,
      label: 'Quay lại Khác',
      child: Transform.translate(
        offset: const Offset(-8, 0), // t4.css:804 margin-left -8px
        child: InkWell(
          key: const Key('btn_pricing_back_more'),
          onTap: onPressed,
          borderRadius: BorderRadius.circular(VRadius.r8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 32), // t4.css:804
            child: Padding(
              padding: const EdgeInsets.only(left: 2, right: 8), // t4.css:804
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  VIcon(
                    icon: VIcons.chevronLeft,
                    size: 22, // t4.css:805
                    color: colors.info,
                  ),
                  const SizedBox(width: 2), // t4.css:804
                  Text(
                    'Khác',
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w500,
                      color: colors.info,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Chấm trạng thái + nhãn cho dòng iPhone (`.t4m-stat`).
class PriceRuleStatusDot extends StatelessWidget {
  const PriceRuleStatusDot({super.key, required this.status});

  final CustomerPriceRuleDerivedStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final look = priceRuleStatusLook(status);
    final (dotColor, textColor) = switch (look.tone) {
      PriceRuleStatusTone.success => (colors.success, colors.textBrand),
      PriceRuleStatusTone.info => (colors.info, colors.info),
      PriceRuleStatusTone.warning => (VColors.yellow400, colors.warning),
      PriceRuleStatusTone.neutral => (
        VColors.neutral400,
        colors.textSecondary,
      ),
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6, // t4.css:840
          height: 6,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5), // t4.css:839
        Flexible(
          child: Text(
            look.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: VTypography.caption.copyWith(
              height: 16 / 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }
}

/// Trạng thái chưa có giá riêng nào (không lọc / tìm).
class PriceRuleListEmptyView extends StatelessWidget {
  const PriceRuleListEmptyView({super.key, this.onCreate});

  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    return VEmptyState(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const VEmptyHeader(
            children: [
              VEmptyMedia(icon: VIcons.tag),
              VEmptyTitle('Chưa có giá riêng nào'),
              VEmptyDescription('Tạo giá riêng để bắt đầu.'),
            ],
          ),
          if (onCreate != null)
            VEmptyContent(
              child: VButton(label: 'Thêm giá riêng', onPressed: onCreate!),
            ),
        ],
      ),
    );
  }
}

/// Trạng thái tìm / lọc không có kết quả (L-04, Q11 / Q13).
class PriceRuleNoResultView extends StatelessWidget {
  const PriceRuleNoResultView({
    super.key,
    required this.query,
    required this.onClearQuery,
    required this.onClearFilters,
  });

  final String? query;
  final VoidCallback onClearQuery;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final copy = noResultCopy(query: query);
    final hasQuery = query != null && query!.trim().isNotEmpty;
    return VEmptyState(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          VEmptyHeader(
            children: [
              // Q19: DS không có searchOff → dùng VIcons.search
              const VEmptyMedia(icon: VIcons.search),
              VEmptyTitle(copy.title),
              VEmptyDescription(copy.description),
            ],
          ),
          const SizedBox(height: 24), // list.js:150
          VButton(
            label: copy.action,
            variant: VButtonVariant.secondary,
            onPressed: hasQuery ? onClearQuery : onClearFilters,
          ),
        ],
      ),
    );
  }
}

/// Trạng thái lỗi tải lần đầu (thay cả thân).
class PriceRuleListErrorView extends StatelessWidget {
  const PriceRuleListErrorView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return VEmptyState(
      tone: VComponentTone.danger,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const VEmptyHeader(
            children: [
              VEmptyMedia(icon: VIcons.cloudOff),
              VEmptyTitle('Không tải được danh sách'),
              VEmptyDescription(
                'Vui lòng kiểm tra kết nối internet\nhoặc thử lại sau.',
              ),
            ],
          ),
          VEmptyContent(
            child: VButton(label: 'Thử lại', onPressed: onRetry),
          ),
        ],
      ),
    );
  }
}

/// Trạng thái không có quyền xem danh sách.
class PriceRuleListNoPermissionView extends StatelessWidget {
  const PriceRuleListNoPermissionView({super.key});

  @override
  Widget build(BuildContext context) {
    return const VEmptyState(
      child: VEmptyHeader(
        children: [
          VEmptyMedia(icon: VIcons.lock),
          VEmptyTitle('Không có quyền truy cập'),
          VEmptyDescription('Bạn không có quyền xem danh sách giá riêng.'),
        ],
      ),
    );
  }
}

/// Dòng lỗi tải thêm cuối danh sách (Q12).
class PriceRuleLoadMoreError extends StatelessWidget {
  const PriceRuleLoadMoreError({
    super.key,
    required this.onRetry,
    required this.wide,
  });

  final VoidCallback onRetry;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    if (wide) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), // t4.css:505
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.borderDefault)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                'Không tải thêm được.',
                style: VTypography.bodySmall.copyWith(
                  height: 20 / 13,
                  color: colors.danger,
                ),
              ),
            ),
            const SizedBox(width: 8), // t4.css:505
            InkWell(
              onTap: onRetry,
              borderRadius: BorderRadius.circular(VRadius.r4),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Text(
                  'Thử lại',
                  style: VTypography.bodySmall.copyWith(
                    height: 20 / 13,
                    fontWeight: FontWeight.w600,
                    color: colors.info,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // t4.css:855
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              'Không tải thêm được.',
              style: VTypography.caption.copyWith(
                height: 16 / 12,
                color: colors.danger,
              ),
            ),
          ),
          const SizedBox(width: 4), // t4.css:855
          InkWell(
            onTap: onRetry,
            borderRadius: BorderRadius.circular(VRadius.r8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40), // t4.css:822
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Center(
                  child: Text(
                    'Thử lại',
                    style: VTypography.caption.copyWith(
                      height: 16 / 12,
                      fontWeight: FontWeight.w600,
                      color: colors.textBrand,
                    ),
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
