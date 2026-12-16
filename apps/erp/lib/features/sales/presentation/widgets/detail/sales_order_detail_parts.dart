import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_order_detail_state.dart';
import 'package:erp/features/sales/logic/sales_order_detail_view.dart';
import 'package:erp/features/sales/presentation/models/sales_order_cancellation/sales_order_cancellation_vm.dart';
import 'package:flutter/material.dart';

/// Vòng xoay tải khối con cho SG-09 (18px iPhone / 20px web).
class SalesDetailSectionSpinner extends StatelessWidget {
  const SalesDetailSectionSpinner({
    super.key,
    required this.text,
    this.web = false,
  });

  final String text;
  final bool web;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final dim = web ? 20.0 : 18.0; // t5.css:1606 / 1641
    return Padding(
      padding: EdgeInsets.symmetric(vertical: web ? 10 : 4), // t5.css:1231 / 1388
      child: Row(
        children: [
          SizedBox(
            width: dim,
            height: dim,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: colors.primary,
            ),
          ),
          SizedBox(width: web ? 12 : 10),
          Expanded(
            child: Text(
              text,
              style: VTypography.bodySmall.copyWith(
                height: 18 / 13,
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Thông báo lỗi / không quyền / đang đồng bộ của khối con (Q12, Q15).
class SalesDetailSectionMessage extends StatelessWidget {
  const SalesDetailSectionMessage({
    super.key,
    required this.text,
    this.title,
    this.web = false,
    this.onRetry,
  });

  final String? title;
  final String text;
  final bool web;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    if (web) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10), // t5.css:1231
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Text(
                title!,
                style: VTypography.bodyDefault.copyWith(
                  fontWeight: FontWeight.w600, // t5.css:1233
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
            ],
            Text(
              text,
              style: VTypography.bodySmall.copyWith(
                color: colors.textSecondary, // t5.css:1234
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 8),
              VButton(
                label: 'Thử lại',
                variant: VButtonVariant.secondary,
                size: VButtonSize.small,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4), // t5.css:1388
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: VTypography.bodySmall.copyWith(
                  height: 18 / 13,
                  color: colors.textSecondary,
                ),
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(width: 8),
              VButton(
                label: 'Thử lại',
                variant: VButtonVariant.tertiary,
                size: VButtonSize.small,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Khối "Lý do hủy" dùng chung hai khổ (Q16).
class SalesDetailCancelReasonBlock extends StatelessWidget {
  const SalesDetailCancelReasonBlock({
    super.key,
    required this.cancellation,
    required this.status,
    this.errorMessage,
    this.onRetry,
    this.web = false,
  });

  final SalesOrderCancellationVm? cancellation;
  final SalesOrderDetailSectionStatus status;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final bool web;

  @override
  Widget build(BuildContext context) {
    if (status == SalesOrderDetailSectionStatus.loaded &&
        (cancellation?.reason.trim().isEmpty ?? true)) {
      return const SizedBox.shrink();
    }
    final colors = context.vColors;
    final Widget content = switch (status) {
      SalesOrderDetailSectionStatus.idle ||
      SalesOrderDetailSectionStatus.loading => SalesDetailSectionSpinner(
        text: 'Đang tải kết quả hủy đơn…',
        web: web,
      ),
      SalesOrderDetailSectionStatus.projectionPending => Text(
        'Đang cập nhật kết quả hủy đơn...',
        style: (web ? VTypography.bodySmall : VTypography.caption).copyWith(
          fontWeight: web ? null : FontWeight.w400,
          color: colors.textSecondary,
        ),
      ),
      SalesOrderDetailSectionStatus.blocked => Text(
        errorMessage ?? 'Bạn không có quyền xem kết quả hủy đơn.',
        style: (web ? VTypography.bodySmall : VTypography.caption).copyWith(
          fontWeight: web ? null : FontWeight.w400,
          color: colors.textSecondary,
        ),
      ),
      SalesOrderDetailSectionStatus.error => Row(
        children: [
          Expanded(
            child: Text(
              errorMessage ?? 'Không tải được kết quả hủy đơn.',
              style: (web ? VTypography.bodySmall : VTypography.caption).copyWith(
                fontWeight: web ? null : FontWeight.w400,
                color: colors.danger,
              ),
            ),
          ),
          if (onRetry != null)
            VButton(
              key: const Key('btn_sg08_cancellation_retry'),
              label: 'Thử lại',
              variant: web ? VButtonVariant.secondary : VButtonVariant.tertiary,
              size: VButtonSize.small,
              onPressed: onRetry,
            ),
        ],
      ),
      SalesOrderDetailSectionStatus.loaded => _loaded(context, cancellation),
    };

    return Container(
      key: const Key('card_sg08_cancellation'),
      padding: web
          ? const EdgeInsets.all(12) // t5.css:1238
          : const EdgeInsets.symmetric(horizontal: 14, vertical: 10), // t5.css:1367
      decoration: BoxDecoration(
        color: web ? colors.dangerBg : colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(
          color: web ? colors.danger.withValues(alpha: 0.35) : colors.dangerBg,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lý do hủy',
            style: (web ? VTypography.bodyDefault : VTypography.caption).copyWith(
              fontWeight: web ? FontWeight.w700 : FontWeight.w600,
              color: colors.danger,
            ),
          ),
          const SizedBox(height: 4),
          content,
        ],
      ),
    );
  }

  Widget _loaded(BuildContext context, SalesOrderCancellationVm? vm) {
    if (vm == null) return const SizedBox.shrink();
    final colors = context.vColors;
    final sub = cancelSubtitle(vm.cancelledByActorName, vm.cancelledAtFormatted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          vm.reason,
          style: (web ? VTypography.bodyDefault : VTypography.bodySmall).copyWith(
            height: web ? 20 / 14 : 18 / 13,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        if (sub.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            sub,
            style: (web ? VTypography.bodySmall : VTypography.caption).copyWith(
              fontWeight: web ? null : FontWeight.w400,
              height: web ? 18 / 13 : 16 / 12,
              color: colors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

/// Hàng chứng từ iPhone (← `docRow`, t5.css:1400-1403).
class SalesDetailDocRow extends StatelessWidget {
  const SalesDetailDocRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.subtitleColor,
    this.extra,
    this.onTap,
  });

  final VIcons icon;
  final String title;
  final String subtitle;
  final Color? subtitleColor;
  final Widget? extra;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 50), // t5.css:1400
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 10, 6), // t5.css:1400
          child: Row(
            children: [
              Container(
                width: 30, // t5.css:1402
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.surfaceBrand,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: VIcon(
                  icon: icon,
                  size: 16,
                  color: colors.textBrand,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.bodySmall.copyWith(
                        height: 18 / 13,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.caption.copyWith(
                        fontWeight: FontWeight.w400,
                        height: 16 / 12,
                        color: subtitleColor ?? colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (extra != null) ...[
                const SizedBox(width: 8),
                extra!,
              ],
              const SizedBox(width: 4),
              VIcon(
                icon: VIcons.chevronRight,
                size: 16, // t5.css:1403
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Trạng thái cả trang cho SG-09 (Q31).
class SalesDetailStatusView extends StatelessWidget {
  const SalesDetailStatusView({
    super.key,
    required this.status,
    required this.onClose,
    required this.onRetry,
    this.web = false,
  });

  final SalesOrderDetailStatus status;
  final VoidCallback onClose;
  final VoidCallback onRetry;
  final bool web;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final Key statusKey = switch (status) {
      SalesOrderDetailStatus.initial ||
      SalesOrderDetailStatus.loading => const Key('wgt_sg08_loading'),
      SalesOrderDetailStatus.blocked => const Key('wgt_sg08_blocked'),
      SalesOrderDetailStatus.notFound => const Key('wgt_sg08_not_found'),
      SalesOrderDetailStatus.projectionPending => const Key('wgt_sg08_projection_pending'),
      SalesOrderDetailStatus.error || SalesOrderDetailStatus.loaded => const Key('wgt_sg08_error'),
    };

    if (status == SalesOrderDetailStatus.initial || status == SalesOrderDetailStatus.loading) {
      return Center(
        key: statusKey,
        child: SizedBox(
          width: 36,
          height: 36,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: colors.primary,
          ),
        ),
      );
    }

    final ({
      VIcons icon,
      VComponentTone tone,
      String title,
      String desc,
      String actionLabel,
      VoidCallback onAction,
      Color? titleColor,
    })
    config = switch (status) {
      SalesOrderDetailStatus.blocked => (
        icon: web ? VIcons.warning : VIcons.lock,
        tone: VComponentTone.warning,
        title: 'Không có quyền xem đơn hàng',
        desc: 'Tài khoản của bạn không có quyền xem đơn hàng này.',
        actionLabel: 'Quay lại',
        onAction: onClose,
        titleColor: colors.warning,
      ),
      SalesOrderDetailStatus.notFound => (
        icon: VIcons.info,
        tone: VComponentTone.primary,
        title: 'Không tìm thấy đơn hàng',
        desc: 'Đơn hàng không tồn tại hoặc đã bị xóa.',
        actionLabel: 'Quay lại',
        onAction: onClose,
        titleColor: null,
      ),
      SalesOrderDetailStatus.projectionPending => (
        icon: VIcons.info,
        tone: VComponentTone.warning,
        title: 'Đơn hàng đang cập nhật',
        desc: 'Dữ liệu đơn hàng chưa sẵn sàng. Vui lòng thử lại.',
        actionLabel: 'Thử lại',
        onAction: onRetry,
        titleColor: colors.warning,
      ),
      _ => (
        icon: VIcons.warning,
        tone: VComponentTone.danger,
        title: 'Không thể tải chi tiết đơn hàng',
        desc: 'Kiểm tra kết nối và thử lại.',
        actionLabel: 'Thử lại',
        onAction: onRetry,
        titleColor: colors.danger,
      ),
    };

    return Center(
      key: statusKey,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: switch (config.tone) {
                  VComponentTone.warning => colors.warningBg,
                  VComponentTone.danger => colors.dangerBg,
                  _ => colors.surfaceBrand,
                },
                shape: BoxShape.circle,
              ),
              child: VIcon(
                icon: config.icon,
                size: 28,
                color: switch (config.tone) {
                  VComponentTone.warning => colors.warning,
                  VComponentTone.danger => colors.danger,
                  _ => colors.primary,
                },
              ),
            ),
            const SizedBox(height: 16),
            Text(
              config.title,
              textAlign: TextAlign.center,
              style: VTypography.headingH3.copyWith(
                fontWeight: FontWeight.w700,
                color: config.titleColor ?? colors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              config.desc,
              textAlign: TextAlign.center,
              style: VTypography.bodyDefault.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            VButton(
              label: config.actionLabel,
              tone: config.tone,
              onPressed: config.onAction,
            ),
          ],
        ),
      ),
    );
  }
}

/// Gạch đứt ngang trong khung phiếu iPhone (← `t5dt-card hr`, t5.css:1372).
class SalesDashedDivider extends StatelessWidget {
  const SalesDashedDivider({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, 1),
      painter: _DashedLinePainter(color),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dashWidth = 4.0;
    const dashSpace = 4.0;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dashWidth, 0), paint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) => oldDelegate.color != color;
}

/// Thanh trên iPhone của SG-09 / SG-09b / c / d, theo `appBar(title, { back: true })`
/// (`ds.js:183`, `t5.css:38-43`): cao 56 + gạch dưới 1, ← trong ô 56,
/// tiêu đề h3 w700 căn trái cách ← 16 — như SG-06 (F4).
PreferredSizeWidget salesDetailNarrowAppBar(
  BuildContext context, {
  required String title,
  required VoidCallback onBack,
  Key? backKey,
}) {
  final colors = context.vColors;
  return AppBar(
    backgroundColor: colors.surface,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    centerTitle: false,
    leading: IconButton(
      key: backKey,
      tooltip: 'Quay lại',
      icon: VIcon(icon: VIcons.chevronLeft, color: colors.textPrimary),
      onPressed: onBack,
    ),
    title: Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: VTypography.headingH3.copyWith(
        fontWeight: FontWeight.w700,
        color: colors.textPrimary,
      ),
    ),
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Divider(height: 1, thickness: 1, color: colors.borderDefault),
    ),
  );
}
