import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/reports/report_status.dart';
import 'package:erp/features/inventory/logic/reports/report_view.dart';
import 'package:erp/features/inventory/logic/reports/supplier_purchase_cubit.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_mobile_switch.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/presentation/reports/report_period_sheet_narrow.dart';
import 'package:erp/features/inventory/presentation/reports/reports_ui.dart';
import 'package:erp/features/inventory/presentation/reports/stock_report_narrow.dart';
import 'package:erp/features/inventory/presentation/reports/supplier_purchase_sheet.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_calc_hero.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_inset_group.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_narrow_top.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// SCR-055 Nhập hàng theo NCC — bản iPhone < 1024 (Q12–Q16, D3, D5).
class SupplierPurchaseNarrow extends StatelessWidget {
  const SupplierPurchaseNarrow({
    super.key,
    required this.onBack,
    required this.clock,
  });

  final VoidCallback onBack;
  final DateTime Function() clock;

  Future<void> _pickPeriod(
    BuildContext context,
    SupplierPurchaseCubit cubit,
  ) async {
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
    final cubit = context.watch<SupplierPurchaseCubit>();
    final state = cubit.state;
    final data = state.data;
    final today = clock();
    final isLoading = state.status == ReportStatus.loading && data == null;
    final isError = state.status == ReportStatus.error ||
        state.status == ReportStatus.denied ||
        (!isLoading && data == null);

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
              selected: 2,
              joined: false,
              onSelected: (i) {
                if (i == 2) return;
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
                          title: 'Không tải được báo cáo nhập hàng theo NCC.',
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

    final d = data!;
    final receiptCount = d.suppliers.fold<int>(
      0,
      (sum, s) => sum + s.receiptCount,
    );

    final subStyle = VTypography.caption.copyWith(
      fontSize: 12, // t7.css:2591
      height: 16 / 12,
      fontWeight: FontWeight.w400,
      color: colors.textSecondary,
    );

    return Scaffold(
      backgroundColor: colors.background,
      appBar: appBar,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WarehouseMobileSwitch(
            items: kStockReportMobileTabs,
            selected: 2,
            joined: true,
            onSelected: (i) {
              if (i == 2) return;
              goToReport(context, i, state.period);
            },
          ),
          ReportNarrowTop(
            period: state.period,
            today: today,
            asOf: d.asOf,
            onPickPeriod: () => _pickPeriod(context, cubit),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: cubit.load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), // t7.css:2568
                child: d.suppliers.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 32,
                        ), // t7.css:2590
                        child: InventoryEmpty(
                          title: 'Chưa nhập hàng trong kỳ',
                          description: 'Đổi khoảng ngày để xem dữ liệu khác.',
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ReportCalcHero(
                            label: 'Tổng giá gốc · $receiptCount phiếu',
                            value: moneyNoSpace(d.totals.landed),
                            valueColor: colors.textPrimary, // t7.css:2593
                            lines: [
                              ReportCalcLine(
                                label: 'Tiền mua',
                                value: moneyNoSpace(d.totals.purchase),
                              ),
                              ReportCalcLine(
                                label: '+ Chi phí thu mua',
                                value: moneyNoSpace(d.totals.freight),
                              ),
                              ReportCalcLine(
                                label: '− Chiết khấu thương mại',
                                value: moneyNoSpace(d.totals.tradeDiscount),
                              ),
                              ReportCalcLine(
                                label: '= Giá gốc',
                                value: moneyNoSpace(d.totals.landed),
                                isSum: true,
                              ),
                            ],
                          ),
                          ReportInsetGroup(
                            title: 'Nhà cung cấp',
                            count: d.suppliers.length,
                            rows: [
                              for (final s in d.suppliers)
                                ReportInsetRow(
                                  title: Text(
                                    s.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: VTypography.bodyDefault.copyWith(
                                      fontSize: 15, // t7.css:2587
                                      height: 20 / 15,
                                      fontWeight: FontWeight.w600,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  subtitles: [
                                    Text.rich(
                                      TextSpan(
                                        style: subStyle,
                                        children: [
                                          TextSpan(text: '${s.receiptCount} phiếu'),
                                          if (s.rebateVnd > 0) ...[
                                            const TextSpan(
                                              text: ' · Chiết khấu đạt mốc ',
                                            ),
                                            TextSpan(
                                              text: moneyNoSpace(s.rebateVnd),
                                              style: VTypography.monoNumeric
                                                  .copyWith(
                                                fontSize: 12,
                                                height: 16 / 12,
                                                fontWeight: FontWeight.w400,
                                                color: colors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                  trailingValue: moneyNoSpace(s.landedVnd),
                                  trailingColor: colors.textPrimary, // t7.css:2593
                                  onTap: () =>
                                      showSupplierPurchaseSheet(context, s),
                                ),
                            ],
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
