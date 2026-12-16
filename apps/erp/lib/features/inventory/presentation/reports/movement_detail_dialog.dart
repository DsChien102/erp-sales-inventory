import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/reports/movement_detail_cubit.dart';
import 'package:erp/features/inventory/logic/reports/report_status.dart';
import 'package:erp/features/inventory/logic/reports/report_view.dart';
import 'package:erp/features/inventory/logic/reports/reports_rules.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_icon_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// SCR-056 Chi tiết biến động — hộp web 640 trên Thẻ kho (Q9, D5, D7).
class MovementDetailDialog extends StatelessWidget {
  const MovementDetailDialog({
    super.key,
    required this.onClose,
    this.onOpenSource,
  });

  final VoidCallback onClose;
  final ValueChanged<String>? onOpenSource;

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  void _openSource(BuildContext context, String route) {
    if (onOpenSource != null) {
      onOpenSource!(route);
      return;
    }
    context.push(route);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final cubit = context.watch<MovementDetailCubit>();
    final state = cubit.state;
    final data = state.data;
    final isLoading = state.status == ReportStatus.loading && data == null;
    final isError = state.status == ReportStatus.error ||
        state.status == ReportStatus.denied ||
        (!isLoading && data == null);

    if (isLoading) {
      return InventoryDialogFrame(
        width: 640, // movement-web.js:15
        bare: true,
        leading: const InventoryIconBox(
          icon: VIcons.receipt,
          tone: InventoryIconTone.brand,
        ),
        title: 'Chi tiết biến động',
        onClose: onClose,
        body: const _LoadingSkeleton(),
        footer: [
          const Spacer(),
          VButton(
            label: 'Đóng',
            variant: VButtonVariant.secondary,
            onPressed: onClose,
          ),
        ],
      );
    }

    if (isError) {
      return InventoryDialogFrame(
        width: 640,
        bare: true,
        leading: const InventoryIconBox(
          icon: VIcons.error,
          tone: InventoryIconTone.danger,
        ),
        title: 'Không tải được chi tiết biến động.',
        subtitle: state.status == ReportStatus.denied
            ? (state.message ?? 'Kiểm tra kết nối rồi thử lại.')
            : 'Kiểm tra kết nối rồi thử lại.',
        onClose: onClose,
        body: null,
        footer: [
          const Spacer(),
          VButton(
            label: 'Đóng',
            variant: VButtonVariant.secondary,
            onPressed: onClose,
          ),
          VButton(
            label: 'Thử lại',
            onPressed: cubit.load,
          ),
        ],
      );
    }

    final m = data!;
    final isOut = m.quantityDelta < 0;
    final label = movementLabel(m.movementKind, m.intentType, m.reason);
    final route = m.source.route;
    final showLot =
        m.product.isLotTracked && m.lotCode != null && m.lotCode!.isNotEmpty;

    final dlRows = <({String label, String value, bool mono})>[
      (label: 'Ngày nghiệp vụ', value: _fmtDate(m.businessDate), mono: true),
      (label: 'Ngày ghi nhận', value: asOfText(m.recordedAt), mono: true),
      (label: 'Người thực hiện', value: m.actorName, mono: false),
      if (m.valueAmount != null)
        (
          label: 'Tác động giá trị',
          value: signedMoney(m.valueAmount!),
          mono: true,
        ),
    ];

    return InventoryDialogFrame(
      width: 640,
      bare: true,
      leading: InventoryIconBox(
        icon: isOut ? VIcons.receipt : VIcons.inventory, // B10
        tone: isOut ? InventoryIconTone.danger : InventoryIconTone.brand,
      ),
      title: movementTitle(m),
      titleSpan: TextSpan(
        children: [
          TextSpan(text: '$label '),
          TextSpan(
            text: m.source.docCode,
            style: const TextStyle(
              fontFamily: VTypography.monoFontFamily,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
      subtitle: movementProductLine(m),
      onClose: onClose,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Khối Trước → Sau (.t7mv-hero, t7.css:1536-1538)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: colors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Trước',
                            style: VTypography.caption.copyWith(
                              fontSize: 12,
                              height: 1.55, // không line-height ⇒ 1.55
                              fontWeight: FontWeight.w400,
                              color: colors.textSecondary,
                            ),
                          ),
                          Text(
                            formatQuantity(m.beforeQty.toDouble()),
                            style: VTypography.monoNumeric.copyWith(
                              fontSize: 32, // t7.css:1537
                              height: 38 / 32,
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 2,
                          ), // t7.css:1538
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            movementSignedWithUom(m),
                            style: VTypography.monoNumeric.copyWith(
                              fontSize: 13, // t7.css:1538 (--sh-fs-sm)
                              height: 1.45,
                              fontWeight: FontWeight.w700,
                              color: isOut ? colors.danger : colors.textBrand,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        VIcon(
                          icon: VIcons.chevronRight,
                          size: 20, // t7.css:1538
                          color: colors.textMuted,
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Sau',
                            style: VTypography.caption.copyWith(
                              fontSize: 12,
                              height: 1.55, // không line-height ⇒ 1.55
                              fontWeight: FontWeight.w400,
                              color: colors.textSecondary,
                            ),
                          ),
                          Text(
                            formatQuantity(m.afterQty.toDouble()),
                            style: VTypography.monoNumeric.copyWith(
                              fontSize: 32,
                              height: 38 / 32,
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                // grid gap 12 + small margin-top -6 (t7.css:1536-1537)
                const SizedBox(height: 6),
                Text(
                  showLot ? '${m.product.uom} · Lô ${m.lotCode}' : m.product.uom,
                  textAlign: TextAlign.center,
                  style: VTypography.caption.copyWith(
                    fontSize: 12, // t7.css:1537
                    height: 1.55, // không line-height ⇒ 1.55
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18), // gap 10 + margin-top 8 (.t7cp-cap)
          Text(
            'NGUỒN',
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:1405
              height: 1.4,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 6), // gap 10 - margin-top 4 (.t7mv-h)
          _SourceTimeline(
            steps: [
              (
                icon: VIcons.success, // B10 checkCircle
                title: m.source.docCode,
                desc: 'Giao dịch nguồn được hoàn tất',
              ),
              (
                icon: VIcons.info,
                title: 'Đã ghi nhận kho',
                desc: asOfText(m.recordedAt),
              ),
              (
                icon: VIcons.edit,
                title: movementChangeText(m),
                desc: movementBalanceText(m),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _DashedDl(rows: dlRows),
        ],
      ),
      footer: [
        const Spacer(),
        VButton(
          label: 'Đóng',
          variant: VButtonVariant.secondary,
          onPressed: onClose,
        ),
        if (route != null)
          VButton(
            label: 'Mở phiếu gốc',
            onPressed: () => _openSource(context, route),
          ),
      ],
    );
  }
}

class _SourceTimeline extends StatelessWidget {
  const _SourceTimeline({required this.steps});

  final List<({VIcons icon, String title, String desc})> steps;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0) const SizedBox(width: 8), // t7.css:1539
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 24,
                  child: Row(
                    children: [
                      Container(
                        width: 24, // t7.css:1539
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.surfaceBrand,
                          shape: BoxShape.circle,
                        ),
                        child: VIcon(
                          icon: steps[i].icon,
                          size: 14, // t7.css:1539
                          color: colors.textBrand,
                        ),
                      ),
                      if (i < steps.length - 1) ...[
                        const SizedBox(width: 6), // left 30
                        Expanded(
                          child: Container(
                            height: 2, // t7.css:1540
                            color: colors.borderDefault,
                          ),
                        ),
                        const SizedBox(width: 4), // right 4
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 6), // padding-top 30 - 24
                Text(
                  steps[i].title,
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13, // t7.css:1540 (--sh-fs-sm)
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  steps[i].desc,
                  style: VTypography.caption.copyWith(
                    fontSize: 12, // t7.css:1540
                    height: 1.45,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _DashedDl extends StatelessWidget {
  const _DashedDl({required this.rows});

  final List<({String label, String value, bool mono})> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final labelStyle = VTypography.bodySmall.copyWith(
      fontSize: 13, // t7.css:1430
      height: 1.55, // .t7cs-dl không line-height ⇒ 1.55
      fontWeight: FontWeight.w400,
      color: colors.textSecondary,
    );
    // `.t7pd-dl { grid-template-columns: auto 1fr }` (t7.css:1484): cột dt rộng
    // theo nhãn dài nhất + đệm phải 16.
    var labelWidth = 0.0;
    for (final r in rows) {
      final tp = TextPainter(
        text: TextSpan(text: r.label, style: labelStyle),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      if (tp.width > labelWidth) labelWidth = tp.width;
      tp.dispose();
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 9), // t7.css:1430
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: labelWidth.ceilToDouble() + 16, // t7.css:1484
                  child: Text(rows[i].label, style: labelStyle),
                ),
                Expanded(
                  child: Text(
                    rows[i].value,
                    textAlign: TextAlign.left, // t7.css:1488
                    style: (rows[i].mono
                            ? VTypography.monoNumeric
                            : VTypography.bodySmall)
                        .copyWith(
                      fontSize: 13,
                      height: 1.55, // .t7cs-dl không line-height ⇒ 1.55
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (i < rows.length - 1)
            CustomPaint(
              size: const Size(double.infinity, 1),
              painter: _DashedLinePainter(color: colors.borderDefault),
            ),
        ],
      ],
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dash = 4.0;
    const gap = 3.0;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dash, 0), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    Widget sk(double h, double r) => Container(
          height: h,
          decoration: BoxDecoration(
            color: VColors.neutral150,
            borderRadius: BorderRadius.circular(r),
          ),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        sk(96, 12),
        const SizedBox(height: 10),
        sk(60, 8),
        const SizedBox(height: 10),
        sk(120, 8),
      ],
    );
  }
}
