import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/reports/movement_detail_cubit.dart';
import 'package:erp/features/inventory/logic/reports/report_status.dart';
import 'package:erp/features/inventory/logic/reports/report_view.dart';
import 'package:erp/features/inventory/logic/reports/reports_rules.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/movement_meter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// SCR-056 Chi tiết biến động — bản iPhone < 1024 (Q10, D5, D7).
class MovementDetailNarrow extends StatelessWidget {
  const MovementDetailNarrow({
    super.key,
    required this.onBack,
    this.onOpenSource,
  });

  final VoidCallback onBack;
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

    if (isLoading || isError) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(
          title: 'Chi tiết biến động',
          leading: IconButton(
            tooltip: 'Quay lại',
            icon: VIcon(
              icon: VIcons.arrowLeft,
              size: 20,
              color: colors.textPrimary,
            ),
            onPressed: onBack,
          ),
        ),
        body: isLoading
            ? const SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: InventoryLoading(
                  blocks: [
                    InventorySkeletonBlock.heading,
                    InventorySkeletonBlock.card,
                    InventorySkeletonBlock.card,
                  ],
                ),
              )
            : Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: InventoryEmpty(
                    title: 'Không tải được chi tiết biến động.',
                    description: state.status == ReportStatus.denied
                        ? (state.message ?? 'Kiểm tra kết nối rồi thử lại.')
                        : 'Kiểm tra kết nối rồi thử lại.',
                    actionLabel: 'Thử lại',
                    onAction: cubit.load,
                  ),
                ),
              ),
      );
    }

    final m = data!;
    final isOut = m.quantityDelta < 0;
    final showLot =
        m.product.isLotTracked && m.lotCode != null && m.lotCode!.isNotEmpty;
    final meter = movementMeter(m.beforeQty, m.afterQty);
    final route = m.source.route;

    final rows = <({String label, String value, bool mono})>[
      (label: 'Sản phẩm', value: m.product.name, mono: false),
      if (showLot) (label: 'Lô', value: m.lotCode!, mono: true),
      (label: 'Ngày nghiệp vụ', value: _fmtDate(m.businessDate), mono: true),
      (label: 'Ghi nhận', value: asOfText(m.recordedAt), mono: true),
      (label: 'Người thực hiện', value: m.actorName, mono: false),
      if (m.valueAmount != null)
        (
          label: 'Tác động giá trị',
          value: signedMoney(m.valueAmount!),
          mono: true,
        ),
    ];

    return Scaffold(
      backgroundColor: colors.background,
      appBar: VAppBar(
        title: 'Chi tiết biến động',
        leading: IconButton(
          tooltip: 'Quay lại',
          icon: VIcon(
            icon: VIcons.arrowLeft,
            size: 20,
            color: colors.textPrimary,
          ),
          onPressed: onBack,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), // t7.css:2531
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Thẻ Thanh tồn (.t7mvm-card, t7.css:2538-2549)
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(color: colors.borderDefault),
                borderRadius: BorderRadius.circular(16), // t7.css:2538
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              movementLabel(
                                m.movementKind,
                                m.intentType,
                                m.reason,
                              ),
                              style: VTypography.headingH3.copyWith(
                                fontSize: 18, // t7.css:2541
                                height: 24 / 18,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              m.source.docCode,
                              style: VTypography.monoNumeric.copyWith(
                                fontSize: 12, // t7.css:2542
                                height: 1.4,
                                fontWeight: FontWeight.w400,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        movementSignedWithUom(m),
                        style: VTypography.monoNumeric.copyWith(
                          fontSize: 20, // t7.css:2543
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          color: isOut
                              ? colors.danger
                              : colors.success, // t7.css:2532, 2556
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16), // t7.css:2545
                  MovementMeter(keep: meter.keep, isOut: isOut),
                  const SizedBox(height: 8), // t7.css:2548
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Trước ',
                              style: VTypography.bodySmall.copyWith(
                                fontSize: 13, // t7.css:2548
                                height: 1.4,
                                fontWeight: FontWeight.w400,
                                color: colors.textSecondary,
                              ),
                            ),
                            TextSpan(
                              text: formatQuantity(m.beforeQty.toDouble()),
                              style: VTypography.monoNumeric.copyWith(
                                fontSize: 13,
                                height: 1.4,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Sau ',
                              style: VTypography.bodySmall.copyWith(
                                fontSize: 13,
                                height: 1.4,
                                fontWeight: FontWeight.w400,
                                color: colors.textSecondary,
                              ),
                            ),
                            TextSpan(
                              text:
                                  '${formatQuantity(m.afterQty.toDouble())} ${m.product.uom}',
                              style: VTypography.monoNumeric.copyWith(
                                fontSize: 13,
                                height: 1.4,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Nhóm iOS (.t7mvm-group, t7.css:2533-2537)
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(color: colors.borderDefault),
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < rows.length; i++) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        thickness: 1,
                        indent: 16, // t7.css:2535
                        color: colors.borderDefault,
                      ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 46), // t7.css:2534
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              rows[i].label,
                              style: VTypography.bodyDefault.copyWith(
                                fontSize: 14, // t7.css:2536
                                height: 1.4,
                                fontWeight: FontWeight.w400,
                                color: colors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Flexible(
                              child: Text(
                                rows[i].value,
                                textAlign: TextAlign.right,
                                style: (rows[i].mono
                                        ? VTypography.monoNumeric
                                        : VTypography.bodyDefault)
                                    .copyWith(
                                  fontSize: 14, // t7.css:2537
                                  height: 1.4,
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (route != null) ...[
              const SizedBox(height: 16), // t7.css:2550
              Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border.all(color: colors.borderDefault),
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _openSource(context, route),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 56), // t7.css:2551
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                      child: Row(
                        children: [
                          VIcon(
                            icon: VIcons.inventory, // B10
                            size: 20, // t7.css:2552
                            color: colors.textBrand,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Mở phiếu gốc',
                                  style: VTypography.bodyDefault.copyWith(
                                    fontSize: 15, // t7.css:2554
                                    height: 1.55, // không line-height ⇒ 1.55
                                    fontWeight: FontWeight.w700,
                                    color: colors.textBrand,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${m.source.docCode} · đã hoàn tất',
                                  style: VTypography.monoNumeric.copyWith(
                                    fontSize: 12, // t7.css:2555
                                    height: 1.55, // không line-height ⇒ 1.55
                                    fontWeight: FontWeight.w400,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          VIcon(
                            icon: VIcons.chevronRight,
                            size: 18, // t7.css:2553
                            color: colors.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
