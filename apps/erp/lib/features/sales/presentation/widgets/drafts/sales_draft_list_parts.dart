import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_draft_list_state.dart';
import 'package:flutter/material.dart';

/// Các phần trạng thái dùng chung giữa SG-01 iPhone và web (T5-F1 Q15–Q17).
class SalesDraftEmptyContent extends StatelessWidget {
  const SalesDraftEmptyContent({
    super.key,
    this.boxed = false,
  });

  final bool boxed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return VEmptyState(
      filled: boxed,
      bordered: boxed,
      backgroundColor: boxed ? colors.surface : null,
      borderRadius: boxed ? VRadius.card : null,
      child: const VEmptyHeader(
        children: [
          VEmptyMedia(icon: VIcons.info),
          VEmptyTitle('Chưa có đơn nháp'),
          VEmptyDescription('Các đơn được lưu nháp sẽ xuất hiện tại đây.'),
        ],
      ),
    );
  }
}

class SalesDraftNoResultContent extends StatelessWidget {
  const SalesDraftNoResultContent({
    super.key,
    required this.query,
    required this.onClearSearch,
    this.boxed = false,
  });

  final String query;
  final VoidCallback onClearSearch;
  final bool boxed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return VEmptyState(
      filled: boxed,
      bordered: boxed,
      backgroundColor: boxed ? colors.surface : null,
      borderRadius: boxed ? VRadius.card : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          VEmptyHeader(
            children: [
              const VEmptyMedia(icon: VIcons.search),
              const VEmptyTitle('Không tìm thấy đơn nháp'),
              VEmptyDescription("Không có đơn nháp phù hợp với '$query'."),
            ],
          ),
          const VGap.xs(),
          VEmptyContent(
            child: VButton(
              label: 'Xóa tìm kiếm',
              variant: VButtonVariant.tertiary,
              onPressed: onClearSearch,
            ),
          ),
        ],
      ),
    );
  }
}

class SalesDraftErrorContent extends StatelessWidget {
  const SalesDraftErrorContent({
    super.key,
    required this.message,
    required this.onRetry,
    this.boxed = false,
  });

  final String message;
  final VoidCallback onRetry;
  final bool boxed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return VEmptyState(
      tone: VComponentTone.danger,
      filled: boxed,
      bordered: boxed,
      backgroundColor: boxed ? colors.surface : null,
      borderRadius: boxed ? VRadius.card : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          VEmptyHeader(
            children: [
              const VEmptyMedia(icon: VIcons.close),
              const VEmptyTitle(
                'Không thể tải đơn nháp',
                tone: VComponentTone.danger,
              ),
              VEmptyDescription(message),
            ],
          ),
          const VGap.xs(),
          VEmptyContent(
            child: VButton(
              label: 'Thử lại',
              variant: VButtonVariant.tertiary,
              tone: VComponentTone.danger,
              onPressed: onRetry,
            ),
          ),
        ],
      ),
    );
  }
}

class SalesDraftBlockedContent extends StatelessWidget {
  const SalesDraftBlockedContent({
    super.key,
    required this.warningTone,
  });

  /// iPhone dùng tông warning (Q17); web dùng xám mặc định.
  final bool warningTone;

  @override
  Widget build(BuildContext context) {
    return VEmptyState(
      key: const Key('wgt_e01_u01_blocked'),
      tone: warningTone ? VComponentTone.warning : null,
      child: VEmptyHeader(
        children: [
          const VEmptyMedia(icon: VIcons.lock),
          VEmptyTitle(
            'Không thể mở đơn nháp',
            tone: warningTone ? VComponentTone.warning : null,
          ),
          const VEmptyDescription('Anh/chị không có quyền truy cập khu vực bán hàng.'),
        ],
      ),
    );
  }
}

/// Nút lỗi tải thêm (← `.t5-tbicon`, t5.css:353-354).
class SalesDraftLoadMoreErrorButton extends StatelessWidget {
  const SalesDraftLoadMoreErrorButton({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return TextButton.icon(
      onPressed: onRetry,
      style: TextButton.styleFrom(
        foregroundColor: colors.primary,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      icon: VIcon(icon: VIcons.refresh, size: 16, color: colors.primary),
      label: Text(
        '$message · Thử lại',
        style: TextStyle(
          fontSize: 13,
          height: 20 / 13,
          fontWeight: FontWeight.w500,
          color: colors.primary,
        ),
      ),
    );
  }
}

/// Lấy danh sách dòng đang hiển thị (kể cả khi `Loading(!isFirstLoad)`).
int draftItemCount(SalesDraftListState state) => switch (state) {
  SalesDraftListLoaded(:final items) => items.length,
  SalesDraftListLoading(:final items) => items.length,
  _ => 0,
};
