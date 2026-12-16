import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/logic/reports/gross_profit_cubit.dart';
import 'package:erp/features/inventory/logic/reports/gross_profit_state.dart';
import 'package:erp/features/inventory/logic/reports/report_status.dart';
import 'package:erp/features/inventory/logic/reports/report_view.dart';
import 'package:erp/features/inventory/logic/reports/reports_rules.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_mobile_switch.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_compact_segmented.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/presentation/reports/gross_profit_product_sheet.dart';
import 'package:erp/features/inventory/presentation/reports/report_period_sheet_narrow.dart';
import 'package:erp/features/inventory/presentation/reports/reports_ui.dart';
import 'package:erp/features/inventory/presentation/reports/stock_report_narrow.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_calc_hero.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_inset_group.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_narrow_top.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// SCR-055 Lãi gộp — bản iPhone < 1024 (Q12–Q16, D2, D3, D5).
class GrossProfitNarrow extends StatelessWidget {
  const GrossProfitNarrow({
    super.key,
    required this.onOpenOrder,
    required this.onBack,
    required this.clock,
  });

  final ValueChanged<GrossProfitOrderRow> onOpenOrder;
  final VoidCallback onBack;
  final DateTime Function() clock;

  Future<void> _pickPeriod(BuildContext context, GrossProfitCubit cubit) async {
    final picked = await showReportPeriodSheetNarrow(
      context,
      current: cubit.state.period,
      today: clock(),
    );
    if (picked != null && context.mounted) {
      await cubit.setPeriod(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final cubit = context.watch<GrossProfitCubit>();
    final state = cubit.state;
    final today = clock();
    final isProduct = state.mode == GrossProfitMode.product;
    final hasData = isProduct ? state.byProduct != null : state.byOrder != null;
    final isLoading = state.status == ReportStatus.loading && !hasData;
    final isError = state.status == ReportStatus.error ||
        state.status == ReportStatus.denied ||
        (!isLoading && !hasData);

    final appBar = VAppBar(
      title: 'Báo cáo',
      leading: IconButton(
        tooltip: 'Quay về Kho',
        icon: VIcon(
          icon: VIcons.arrowLeft,
          size: 20,
          color: colors.textPrimary,
        ),
        onPressed: onBack,
      ),
    );

    if (isLoading || isError) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: appBar,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WarehouseMobileSwitch(
              items: kStockReportMobileTabs,
              selected: 1,
              joined: false,
              onSelected: (i) {
                if (i == 1) return;
                goToReport(context, i, state.period);
              },
            ),
            Expanded(
              child: isLoading
                  ? const SingleChildScrollView(
                      padding: EdgeInsets.all(16),
                      child: InventoryLoading(
                        blocks: [
                          InventorySkeletonBlock.row,
                          InventorySkeletonBlock.row,
                          InventorySkeletonBlock.row,
                        ],
                      ),
                    )
                  : Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: InventoryEmpty(
                          title: 'Không tải được báo cáo lãi gộp.',
                          description: state.status == ReportStatus.denied
                              ? (state.message ?? 'Kiểm tra kết nối rồi thử lại.')
                              : 'Kiểm tra kết nối rồi thử lại.',
                          actionLabel: 'Thử lại',
                          onAction: cubit.load,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      );
    }

    final asOf = isProduct ? state.byProduct!.asOf : state.byOrder!.asOf;
    final isEmpty = isProduct
        ? (state.byProduct!.rows.isEmpty && state.byProduct!.lossVnd == 0)
        : state.byOrder!.rows.isEmpty;

    Widget subText(String text) => Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: VTypography.monoNumeric.copyWith(
            fontSize: 12, // t7.css:2591
            height: 16 / 12,
            fontWeight: FontWeight.w400,
            color: colors.textSecondary,
          ),
        );

    Widget bodyContent;
    if (isEmpty) {
      bodyContent = const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 32), // t7.css:2590
        child: InventoryEmpty(
          title: 'Chưa có đơn bán trong kỳ',
          description: 'Đổi khoảng ngày để xem dữ liệu khác.',
        ),
      );
    } else if (isProduct) {
      final data = state.byProduct!;
      final t = data.totals;
      final neg = profitIsNegative(t.profitAfterLoss);
      bodyContent = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReportCalcHero(
            label: 'Lãi sau hao hụt',
            value: signedMoneyNoSpace(t.profitAfterLoss),
            valueColor: neg ? colors.danger : colors.success, // D2
            lines: [
              ReportCalcLine(
                label: 'Doanh thu thuần',
                value: moneyNoSpace(t.netRevenue),
              ),
              ReportCalcLine(
                label: '− Giá vốn',
                value: moneyNoSpace(t.cogsAfter),
              ),
              ReportCalcLine(
                label: '= Lãi gộp',
                value: signedMoneyNoSpace(t.grossProfit),
                badgeText: marginText(t.marginPct),
                isSum: true,
              ),
              ReportCalcLine(
                label: '− Hao hụt / huỷ',
                value: moneyNoSpace(t.loss),
              ),
            ],
          ),
          ReportInsetGroup(
            title: 'Theo sản phẩm',
            count: data.rows.length,
            rows: [
              for (final r in data.rows)
                ReportInsetRow(
                  title: Text(
                    r.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 15, // t7.css:2587
                      height: 20 / 15,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  subtitles: [
                    subText('DT ${moneyNoSpace(r.netRevenueVnd)}'),
                    subText('GV ${moneyNoSpace(r.cogsAfterVnd)}'),
                  ],
                  trailingValue: signedMoneyNoSpace(r.grossProfitVnd),
                  trailingColor: profitIsNegative(r.grossProfitVnd)
                      ? colors.danger
                      : colors.success, // D2
                  trailingSub: marginText(r.marginPct),
                  onTap: () => showGrossProfitProductSheet(context, r),
                ),
            ],
          ),
        ],
      );
    } else {
      final data = state.byOrder!;
      final t = data.totals;
      final neg = profitIsNegative(t.grossProfit);
      bodyContent = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReportCalcHero(
            label: 'Lãi gộp',
            value: signedMoneyNoSpace(t.grossProfit),
            valueColor: neg ? colors.danger : colors.success, // D2
            lines: [
              ReportCalcLine(
                label: 'Doanh thu',
                value: moneyNoSpace(t.revenue),
              ),
              ReportCalcLine(
                label: '− Giá vốn',
                value: moneyNoSpace(t.cogs),
              ),
              ReportCalcLine(
                label: '= Lãi gộp',
                value: signedMoneyNoSpace(t.grossProfit),
                badgeText: marginText(t.marginPct),
                isSum: true,
              ),
            ],
          ),
          ReportInsetGroup(
            title: 'Theo đơn',
            count: data.rows.length,
            rows: [
              for (final o in data.rows)
                ReportInsetRow(
                  title: Wrap(
                    spacing: 6, // t7.css:2588
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        o.orderCode,
                        style: VTypography.monoNumeric.copyWith(
                          fontSize: 15, // t7.css:2587
                          height: 20 / 15,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      if (o.hasProvisional)
                        const VBadge(
                          label: 'Giá tạm',
                          tone: VComponentTone.warning,
                        ),
                    ],
                  ),
                  subtitles: [
                    subText(
                      '${_ddMm(o.completedOn)} · DT ${moneyNoSpace(o.revenueVnd)}',
                    ),
                    subText('GV ${moneyNoSpace(o.cogsVnd)}'),
                  ],
                  trailingValue: signedMoneyNoSpace(o.grossProfitVnd),
                  trailingColor: profitIsNegative(o.grossProfitVnd)
                      ? colors.danger
                      : colors.success, // D2
                  trailingSub: marginText(o.marginPct),
                  onTap: () => onOpenOrder(o),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 0), // t7.css:2589
            child: Text(
              'Điều chỉnh giá vốn không chia xuống từng đơn.',
              style: VTypography.caption.copyWith(
                fontSize: 12, // t7.css:2589
                height: 16 / 12,
                fontWeight: FontWeight.w400,
                color: colors.textMuted,
              ),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: colors.background,
      appBar: appBar,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WarehouseMobileSwitch(
            items: kStockReportMobileTabs,
            selected: 1,
            joined: true,
            onSelected: (i) {
              if (i == 1) return;
              goToReport(context, i, state.period);
            },
          ),
          ReportNarrowTop(
            period: state.period,
            today: today,
            asOf: asOf,
            onPickPeriod: () => _pickPeriod(context, cubit),
            bottom: InventoryCompactSegmented<GrossProfitMode>(
              items: const [
                (GrossProfitMode.product, 'Theo sản phẩm', null),
                (GrossProfitMode.order, 'Theo đơn', null),
              ],
              selected: state.mode,
              onChanged: cubit.setMode,
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: cubit.load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), // t7.css:2568
                child: bodyContent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _ddMm(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
