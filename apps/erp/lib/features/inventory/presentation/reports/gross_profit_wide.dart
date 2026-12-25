import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/reports/gross_profit_cubit.dart';
import 'package:erp/features/inventory/logic/reports/gross_profit_state.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/logic/reports/report_status.dart';
import 'package:erp/features/inventory/logic/reports/report_view.dart';
import 'package:erp/features/inventory/logic/reports/reports_rules.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_segmented.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_tabs.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_blocks.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_frame.dart';
import 'package:erp/features/inventory/presentation/reports/gross_profit_detail_dialog.dart';
import 'package:erp/features/inventory/presentation/reports/reports_ui.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_web_body.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_web_foot.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_web_toolbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const _kViewSegments = [
  WarehouseSegment(label: 'Theo sản phẩm'),
  WarehouseSegment(label: 'Theo đơn'),
];

/// SCR-055 Lãi gộp — bản web ≥ 1024 (Q5–Q9, D1, D2, D7).
class GrossProfitWide extends StatefulWidget {
  const GrossProfitWide({
    super.key,
    required this.onOpenOrder,
    required this.clock,
    this.initiallyOpenPeriod = false,
    this.initialSelectedProductId,
  });

  final ValueChanged<GrossProfitOrderRow> onOpenOrder;
  final DateTime Function() clock;
  final bool initiallyOpenPeriod;
  final String? initialSelectedProductId;

  @override
  State<GrossProfitWide> createState() => _GrossProfitWideState();
}

class _GrossProfitWideState extends State<GrossProfitWide> {
  String? _selectedProductId;

  @override
  void initState() {
    super.initState();
    _selectedProductId = widget.initialSelectedProductId;
  }

  Future<void> _openProduct(GrossProfitRow row, ReportPeriod period) async {
    setState(() => _selectedProductId = row.productId);
    await showGrossProfitDetailDialog(context, row, period);
    if (mounted) {
      setState(() => _selectedProductId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<GrossProfitCubit>();
    final state = cubit.state;
    final today = widget.clock();
    final isProduct = state.mode == GrossProfitMode.product;
    final hasData = isProduct ? state.byProduct != null : state.byOrder != null;
    final isLoading = state.status == ReportStatus.loading && !hasData;
    final isError = state.status == ReportStatus.error ||
        state.status == ReportStatus.denied ||
        (!isLoading && !hasData);

    final toolbar = ReportWebToolbar(
      selected: 1,
      period: state.period,
      today: today,
      initiallyOpen: widget.initiallyOpenPeriod,
      onPeriod: cubit.setPeriod,
    );

    var hasTable = false;
    Widget content;
    if (isLoading) {
      content = const _GpLoadingBody();
    } else if (isError) {
      content = WarehouseNoResult(
        title: 'Không tải được báo cáo lãi gộp.',
        description: state.status == ReportStatus.denied
            ? (state.message ?? 'Kiểm tra kết nối rồi thử lại.')
            : 'Kiểm tra kết nối rồi thử lại.',
        actionLabel: 'Thử lại',
        onReset: cubit.load,
      );
    } else if (isProduct) {
      final data = state.byProduct!;
      if (data.rows.isEmpty && data.lossVnd == 0) {
        content = const WarehouseNoResult(
          title: 'Chưa có đơn bán trong kỳ',
          description: 'Đổi khoảng ngày để xem dữ liệu khác.',
        );
      } else {
        final t = data.totals;
        final shares = grossProfitBarShares(
          net: t.netRevenue,
          cogs: t.cogsAfter,
          loss: t.loss,
          after: t.profitAfterLoss,
        );
        hasTable = true;
        content = _GpProductTable(
          top: _GpBridge(
            label: 'Lãi sau hao hụt',
            value: t.profitAfterLoss,
            subtitle:
                'trên doanh thu thuần ${moneyWithSpace(t.netRevenue)} · tỷ lệ lãi gộp ${marginText(t.marginPct)}',
            mode: state.mode,
            onMode: cubit.setMode,
            barSegments: shares == null
                ? null
                : [
                    (shares.cogs, context.vColors.textMuted),
                    (shares.loss, context.vColors.danger),
                    (shares.after, context.vColors.primary),
                  ],
            legend: [
              (context.vColors.textMuted, 'Giá vốn', moneyWithSpace(t.cogsAfter)),
              (context.vColors.danger, 'Hao hụt / huỷ', moneyWithSpace(t.loss)),
              (
                context.vColors.primary,
                'Lãi sau hao hụt',
                moneyWithSpace(t.profitAfterLoss),
              ),
            ],
            rightLegend: ('Lãi gộp', signedMoney(t.grossProfit)),
          ),
          scrollKey: ValueKey(state.period),
          rows: data.rows,
          selectedProductId: _selectedProductId,
          onTapRow: (r) => _openProduct(r, state.period),
          foot: ReportWebFoot(
            left:
                '${reportPeriodRange(state.period)} · Số liệu đến ${asOfText(data.asOf)}',
            right:
                'Hao hụt / huỷ ${moneyWithSpace(data.lossVnd)} không chia theo sản phẩm',
          ),
        );
      }
    } else {
      final data = state.byOrder!;
      if (data.rows.isEmpty) {
        content = const WarehouseNoResult(
          title: 'Chưa có đơn bán trong kỳ',
          description: 'Đổi khoảng ngày để xem dữ liệu khác.',
        );
      } else {
        final t = data.totals;
        final shares = grossProfitBarShares(
          net: t.revenue,
          cogs: t.cogs,
          loss: 0,
          after: t.grossProfit,
        );
        hasTable = true;
        content = _GpOrderTable(
          top: _GpBridge(
            label: 'Lãi gộp',
            value: t.grossProfit,
            subtitle:
                'trên doanh thu ${moneyWithSpace(t.revenue)} · ${data.rows.length} đơn · tỷ lệ ${marginText(t.marginPct)}',
            mode: state.mode,
            onMode: cubit.setMode,
            barSegments: shares == null
                ? null
                : [
                    (shares.cogs, context.vColors.textMuted),
                    (shares.after, context.vColors.primary),
                  ],
            legend: [
              (
                context.vColors.textMuted,
                'Giá vốn lúc bán',
                moneyWithSpace(t.cogs),
              ),
              (
                context.vColors.primary,
                'Lãi gộp',
                moneyWithSpace(t.grossProfit),
              ),
            ],
          ),
          scrollKey: ValueKey(state.period),
          rows: data.rows,
          onTapRow: widget.onOpenOrder,
          foot: ReportWebFoot(
            left:
                '${reportPeriodRange(state.period)} · Số liệu đến ${asOfText(data.asOf)}',
            right: 'Điều chỉnh giá vốn không chia xuống từng đơn.',
          ),
        );
      }
    }

    return WarehouseWebFrame(
      active: WarehouseTab.reports,
      fillChild: true,
      child: WarehouseWebCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            toolbar,
            Expanded(
              child: hasTable ? content : SingleChildScrollView(child: content),
            ),
          ],
        ),
      ),
    );
  }
}

class _GpLoadingBody extends StatelessWidget {
  const _GpLoadingBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16), // t7.css:1543
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            border: Border.all(color: colors.borderDefault),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FractionallySizedBox(
                widthFactor: 0.30,
                child: VSkeleton(height: 34, borderRadius: 6),
              ),
              SizedBox(height: 12),
              VSkeleton(height: 16, borderRadius: 8),
              SizedBox(height: 12),
              FractionallySizedBox(
                widthFactor: 0.60,
                child: VSkeleton(height: 14, borderRadius: 4),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20), // t7.css:1549
          child: Column(
            children: [
              for (var i = 0; i < 5; i++) ...[
                if (i > 0) const SizedBox(height: 14), // t7.css:1549
                const VSkeleton(height: 14, borderRadius: 4),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _GpBridge extends StatelessWidget {
  const _GpBridge({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.mode,
    required this.onMode,
    required this.barSegments,
    required this.legend,
    this.rightLegend,
  });

  final String label;
  final int value;
  final String subtitle;
  final GrossProfitMode mode;
  final ValueChanged<GrossProfitMode> onMode;
  final List<(double, Color)>? barSegments;
  final List<(Color, String, String)> legend;
  final (String, String)? rightLegend;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final neg = profitIsNegative(value);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16), // t7.css:1543
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: VTypography.caption.copyWith(
                        fontSize: 12, // t7.css:1544
                        height: 1.55,
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                    Text(
                      signedMoney(value),
                      style: VTypography.monoNumeric.copyWith(
                        fontSize: 28, // t7.css:1544
                        height: 34 / 28, // t7.css:1544
                        fontWeight: FontWeight.w700,
                        color: neg ? colors.danger : colors.textBrand, // D2
                      ),
                    ),
                    Text(
                      subtitle,
                      style: VTypography.caption.copyWith(
                        fontSize: 12, // t7.css:1544
                        height: 1.55,
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16), // t7.css:1544
              WarehouseSegmented(
                items: _kViewSegments,
                selected: mode == GrossProfitMode.product ? 0 : 1,
                showCounts: false,
                onSelected: (i) => onMode(
                  i == 0 ? GrossProfitMode.product : GrossProfitMode.order,
                ),
              ),
            ],
          ),
          if (barSegments != null) ...[
            const SizedBox(height: 12), // t7.css:1543
            ClipRRect(
              borderRadius: BorderRadius.circular(8), // t7.css:1545
              child: SizedBox(
                height: 16, // t7.css:1545
                child: Row(
                  children: [
                    for (var i = 0; i < barSegments!.length; i++) ...[
                      if (i > 0) const SizedBox(width: 2), // t7.css:1545
                      Flexible(
                        flex: (barSegments![i].$1 * 1000).round().clamp(1, 1000),
                        child: Container(color: barSegments![i].$2),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12), // t7.css:1543
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 20, // t7.css:1547
                  runSpacing: 6,
                  children: [
                    for (final item in legend)
                      _LegendItem(
                        color: item.$1,
                        label: item.$2,
                        value: item.$3,
                      ),
                  ],
                ),
              ),
              if (rightLegend != null) ...[
                const SizedBox(width: 20),
                _LegendItem(
                  label: rightLegend!.$1,
                  value: rightLegend!.$2,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    this.color,
    required this.label,
    required this.value,
  });

  final Color? color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (color != null) ...[
          Container(
            width: 10, // t7.css:1547
            height: 10,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3), // t7.css:1547
            ),
          ),
          const SizedBox(width: 6), // t7.css:1547
        ],
        Text(
          label,
          style: VTypography.bodySmall.copyWith(
            fontSize: 13, // t7.css:1547
            height: 1.55,
            fontWeight: FontWeight.w400,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(width: 6), // t7.css:1547
        Text(
          value,
          style: VTypography.monoNumeric.copyWith(
            fontSize: 13, // t7.css:1547
            height: 1.55,
            fontWeight: FontWeight.w700,
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }
}

Widget _gpHeaderCell(
  BuildContext context,
  String label, {
  bool numeric = false,
  bool first = false,
}) {
  final colors = context.vColors;
  return Container(
    height: 40, // t7.css:609
    padding: EdgeInsets.fromLTRB(first ? 16 : 12, 0, 12, 0), // t7.css:1126
    decoration: BoxDecoration(
      color: colors.background,
      border: Border(
        top: BorderSide(color: colors.borderDefault),
        bottom: BorderSide(color: colors.borderDefault),
      ),
    ),
    alignment: numeric ? Alignment.centerRight : Alignment.centerLeft,
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: VTypography.caption.copyWith(
        fontSize: 12, // t7.css:609
        height: 18 / 12, // t7.css:609
        fontWeight: FontWeight.w700,
        color: colors.textSecondary,
      ),
    ),
  );
}

class _GpProductTable extends StatelessWidget {
  const _GpProductTable({
    required this.top,
    required this.foot,
    required this.scrollKey,
    required this.rows,
    required this.selectedProductId,
    required this.onTapRow,
  });

  final Widget top;
  final Widget foot;
  final Key scrollKey;
  final List<GrossProfitRow> rows;
  final String? selectedProductId;
  final ValueChanged<GrossProfitRow> onTapRow;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    const colWidths = <int, TableColumnWidth>{
      0: FlexColumnWidth(3.3),
      1: FlexColumnWidth(2.36),
      2: FlexColumnWidth(2.36),
      3: FlexColumnWidth(1.86),
      4: FlexColumnWidth(0.98),
      5: FixedColumnWidth(40),
    };

    return ReportWebBody(
      scrollKey: scrollKey,
      head: [
        top,
        Table(
          columnWidths: colWidths,
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              children: [
                _gpHeaderCell(context, 'Sản phẩm', first: true),
                _gpHeaderCell(context, 'Doanh thu thuần', numeric: true),
                _gpHeaderCell(context, 'Giá vốn sau điều chỉnh', numeric: true),
                _gpHeaderCell(context, 'Lãi gộp', numeric: true),
                _gpHeaderCell(context, 'Tỷ lệ', numeric: true),
                _gpHeaderCell(context, ''),
              ],
            ),
          ],
        ),
      ],
      rows: Table(
        columnWidths: colWidths,
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          for (final (i, r) in rows.indexed)
            _buildRow(context, colors, r, divider: i < rows.length - 1),
        ],
      ),
      foot: foot,
    );
  }

  TableRow _buildRow(
    BuildContext context,
    VColorScheme colors,
    GrossProfitRow r, {
    required bool divider,
  }) {
    final selected = r.productId == selectedProductId;
    final bg = selected ? colors.surfaceBrand : Colors.transparent;

    Widget cell(
      Widget child, {
      bool first = false,
      Alignment alignment = Alignment.centerRight,
    }) {
      return TableRowInkWell(
        onTap: () => onTapRow(r),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56), // t7.css:610
          padding: EdgeInsets.fromLTRB(first ? 16 : 12, 8, 12, 8),
          alignment: alignment,
          child: child,
        ),
      );
    }

    Text mono(String text, {FontWeight weight = FontWeight.w400}) => Text(
          text,
          maxLines: 1,
          style: VTypography.monoNumeric.copyWith(
            fontSize: 14, // t7.css:610
            height: 1.55,
            fontWeight: weight,
            color: colors.textPrimary,
          ),
        );

    return TableRow(
      decoration: BoxDecoration(
        color: bg,
        border: divider
            ? Border(bottom: BorderSide(color: colors.borderDefault))
            : null,
      ),
      children: [
        cell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                r.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 14,
                  height: 20 / 14, // t7.css:615
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              Text(
                [r.code, r.uom].where((e) => e.isNotEmpty).join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.caption.copyWith(
                  fontSize: 12, // t7.css:616
                  height: 16 / 12,
                  fontWeight: FontWeight.w400,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
          first: true,
          alignment: Alignment.centerLeft,
        ),
        cell(mono(moneyWithSpace(r.netRevenueVnd))),
        cell(mono(moneyWithSpace(r.cogsAfterVnd))),
        cell(mono(signedMoney(r.grossProfitVnd), weight: FontWeight.w700)),
        cell(mono(marginText(r.marginPct))),
        TableRowInkWell(
          onTap: () => onTapRow(r),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.only(right: 12),
            alignment: Alignment.center,
            child: VIcon(
              icon: VIcons.chevronRight,
              size: 18, // t7.css:625
              color: colors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _GpOrderTable extends StatelessWidget {
  const _GpOrderTable({
    required this.top,
    required this.foot,
    required this.scrollKey,
    required this.rows,
    required this.onTapRow,
  });

  final Widget top;
  final Widget foot;
  final Key scrollKey;
  final List<GrossProfitOrderRow> rows;
  final ValueChanged<GrossProfitOrderRow> onTapRow;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    const colWidths = <int, TableColumnWidth>{
      0: FlexColumnWidth(2.6),
      1: FlexColumnWidth(1.3),
      2: FlexColumnWidth(1.5),
      3: FlexColumnWidth(1.6),
      4: FlexColumnWidth(1.5),
      5: FlexColumnWidth(0.9),
      6: FixedColumnWidth(40),
    };

    return ReportWebBody(
      scrollKey: scrollKey,
      head: [
        top,
        Table(
          columnWidths: colWidths,
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              children: [
                _gpHeaderCell(context, 'Đơn', first: true),
                _gpHeaderCell(context, 'Ngày'),
                _gpHeaderCell(context, 'Doanh thu', numeric: true),
                _gpHeaderCell(context, 'Giá vốn lúc bán', numeric: true),
                _gpHeaderCell(context, 'Lãi gộp', numeric: true),
                _gpHeaderCell(context, 'Tỷ lệ', numeric: true),
                _gpHeaderCell(context, ''),
              ],
            ),
          ],
        ),
      ],
      rows: Table(
        columnWidths: colWidths,
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          for (final (i, r) in rows.indexed)
            _buildRow(context, colors, r, divider: i < rows.length - 1),
        ],
      ),
      foot: foot,
    );
  }

  TableRow _buildRow(
    BuildContext context,
    VColorScheme colors,
    GrossProfitOrderRow r, {
    required bool divider,
  }) {
    Widget cell(
      Widget child, {
      bool first = false,
      Alignment alignment = Alignment.centerRight,
    }) {
      return TableRowInkWell(
        onTap: () => onTapRow(r),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: EdgeInsets.fromLTRB(first ? 16 : 12, 8, 12, 8),
          alignment: alignment,
          child: child,
        ),
      );
    }

    Text mono(String text, {FontWeight weight = FontWeight.w400}) => Text(
          text,
          maxLines: 1,
          style: VTypography.monoNumeric.copyWith(
            fontSize: 14,
            height: 1.55,
            fontWeight: weight,
            color: colors.textPrimary,
          ),
        );

    return TableRow(
      decoration: BoxDecoration(
        border: divider
            ? Border(bottom: BorderSide(color: colors.borderDefault))
            : null,
      ),
      children: [
        cell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: mono(r.orderCode)),
              if (r.hasProvisional) ...[
                const SizedBox(width: 8), // t7.css:1040
                const VBadge(label: 'Giá tạm', tone: VComponentTone.warning),
              ],
            ],
          ),
          first: true,
          alignment: Alignment.centerLeft,
        ),
        cell(mono(reportDate(r.completedOn)), alignment: Alignment.centerLeft),
        cell(mono(moneyWithSpace(r.revenueVnd))),
        cell(mono(moneyWithSpace(r.cogsVnd))),
        cell(mono(signedMoney(r.grossProfitVnd), weight: FontWeight.w700)),
        cell(mono(marginText(r.marginPct))),
        TableRowInkWell(
          onTap: () => onTapRow(r),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.only(right: 12),
            alignment: Alignment.center,
            child: VIcon(
              icon: VIcons.chevronRight,
              size: 18,
              color: colors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}
