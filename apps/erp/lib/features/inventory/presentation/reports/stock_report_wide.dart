import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/logic/reports/report_status.dart';
import 'package:erp/features/inventory/logic/reports/report_view.dart';
import 'package:erp/features/inventory/logic/reports/reports_rules.dart';
import 'package:erp/features/inventory/logic/reports/stock_report_cubit.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_tabs.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_blocks.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_frame.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_search_field.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_stat_strip.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_web_body.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_web_foot.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_web_toolbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const kStockReportSegments = kReportWebSegments;

/// SCR-055 Báo cáo nhập – xuất – tồn — bản web ≥ 1024 (Q3, D4, D5).
class StockReportWide extends StatefulWidget {
  const StockReportWide({
    super.key,
    required this.onOpenProduct,
    required this.clock,
    this.initiallyOpenPeriod = false,
    this.initialCustomExpanded = false,
  });

  final void Function(StockReportRow row, ReportPeriod period) onOpenProduct;
  final DateTime Function() clock;
  final bool initiallyOpenPeriod;
  final bool initialCustomExpanded;

  @override
  State<StockReportWide> createState() => _StockReportWideState();
}

class _StockReportWideState extends State<StockReportWide> {
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final initialSearch = context.read<StockReportCubit>().state.search;
    if (initialSearch.isNotEmpty) {
      _searchCtrl.text = initialSearch;
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<StockReportCubit>();
    final state = cubit.state;
    final data = state.data;
    final today = widget.clock();
    final isLoading = state.status == ReportStatus.loading && data == null;
    final isError = state.status == ReportStatus.error ||
        state.status == ReportStatus.denied ||
        (!isLoading && data == null);
    final rows = data?.rows ?? const <StockReportRow>[];
    final hasSearch = state.search.trim().isNotEmpty;
    final isEmpty = !isLoading && !isError && rows.isEmpty && !hasSearch;
    final isSearchEmpty = !isLoading && !isError && rows.isEmpty && hasSearch;
    final showSearch = !isError && !isEmpty;

    final range = reportPeriodRange(state.period);
    final showSub = isLoading || isError || isEmpty || isSearchEmpty;
    final subText = (isLoading || isError || data == null)
        ? range
        : '$range · Số liệu đến ${asOfText(data.asOf)}';

    final toolbar = ReportWebToolbar(
      selected: 0,
      period: state.period,
      today: today,
      initiallyOpen: widget.initiallyOpenPeriod,
      initialCustomExpanded: widget.initialCustomExpanded,
      onPeriod: cubit.setPeriod,
      trailing: showSearch
          ? SizedBox(
              width: 260, // t7.css:1122
              child: WarehouseWebSearchField(
                controller: _searchCtrl,
                focusNode: _searchFocus,
                hint: 'Tìm sản phẩm',
                width: 260,
                onChanged: cubit.search,
                onClear: () {
                  _searchCtrl.clear();
                  cubit.search('');
                },
              ),
            )
          : null,
    );

    final hasTable = !isLoading && !isError && rows.isNotEmpty;
    Widget content;
    if (isLoading) {
      content = _LoadingTable(showAvailable: state.period.includesToday(today));
    } else if (isError) {
      content = WarehouseNoResult(
        title: 'Không tải được báo cáo nhập – xuất – tồn.',
        description: state.status == ReportStatus.denied
            ? (state.message ?? 'Kiểm tra kết nối rồi thử lại.')
            : 'Kiểm tra kết nối rồi thử lại.',
        actionLabel: 'Thử lại',
        onReset: cubit.load,
      );
    } else if (isEmpty) {
      content = WarehouseNoResult(
        title: 'Không có biến động trong kỳ',
        description: 'Đổi khoảng ngày hoặc sản phẩm để xem dữ liệu khác.',
        actionLabel: 'Xem tháng trước',
        onReset: () => cubit.setPeriod(ReportPeriod.lastMonth(today)),
      );
    } else if (isSearchEmpty) {
      content = WarehouseNoResult(
        title: 'Không có biến động trong kỳ',
        description: 'Đổi khoảng ngày hoặc sản phẩm để xem dữ liệu khác.',
        actionLabel: 'Xem tất cả',
        onReset: () {
          _searchCtrl.clear();
          cubit.search('');
        },
      );
    } else {
      final d = data!;
      final moved = stockReportMovedCount(rows);
      final totalText = d.totalClosingValue == null
          ? '—'
          : moneyWithSpace(d.totalClosingValue!);
      content = _StockReportTable(
        top: ReportStatStrip(
          valueSize: 16, // t7.css:1511
          cells: [
            ReportStatCell(label: 'Kỳ', value: range),
            ReportStatCell(
              label: 'Sản phẩm có biến động',
              value: '$moved / ${rows.length}',
            ),
            if (!d.financialMasked)
              ReportStatCell(
                label: 'Tổng giá trị cuối kỳ',
                value: totalText,
              ),
            ReportStatCell(
              label: 'Số liệu đến',
              value: asOfText(d.asOf),
            ),
          ],
        ),
        foot: _StockReportFooter(data: d),
        scrollKey: ValueKey((state.period, state.search)),
        data: d,
        rows: rows,
        onTapRow: (r) => widget.onOpenProduct(r, state.period),
      );
    }

    return WarehouseWebFrame(
      active: WarehouseTab.reports,
      fillChild: true,
      child: WarehouseWebCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            toolbar,
            if (showSub)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10), // t7.css:1125
                child: Text(
                  subText,
                  style: VTypography.caption.copyWith(
                    fontSize: 12, // t7.css:1125
                    height: 18 / 12, // t7.css:1125
                    fontWeight: FontWeight.w400,
                    color: context.vColors.textSecondary,
                  ),
                ),
              ),
            Expanded(
              child: hasTable ? content : SingleChildScrollView(child: content),
            ),
          ],
        ),
      ),
    );
  }
}

class _StockReportFooter extends StatelessWidget {
  const _StockReportFooter({required this.data});

  final StockReport data;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final totalText = data.totalClosingValue == null
        ? '—'
        : moneyWithSpace(data.totalClosingValue!);
    return ReportWebFoot(
      left: 'Không cộng các số lượng khác đơn vị thành một tổng giả.',
      rightWidget: data.financialMasked
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Tổng giá trị cuối kỳ',
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 1.55,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(width: 8), // t7.css:1128
                Text(
                  totalText,
                  style: VTypography.monoNumeric.copyWith(
                    fontSize: 15, // t7.css:1128
                    height: 1.55,
                    fontWeight: FontWeight.w700, // t7.css:1128
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
    );
  }
}

class _StockReportTable extends StatelessWidget {
  const _StockReportTable({
    required this.top,
    required this.foot,
    required this.scrollKey,
    required this.data,
    required this.rows,
    required this.onTapRow,
  });

  final Widget top;
  final Widget foot;
  final Key scrollKey;
  final StockReport data;
  final List<StockReportRow> rows;
  final ValueChanged<StockReportRow> onTapRow;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final showAvail = data.showAvailable;
    final showVal = !data.financialMasked;
    final nQty = 4 + (showAvail ? 1 : 0);

    // Relative column widths summing nicely at 1024 and 1280
    final colWidths = <int, TableColumnWidth>{
      0: const FlexColumnWidth(2.6), // Sản phẩm
      1: const FlexColumnWidth(0.95), // Đầu kỳ
      2: const FlexColumnWidth(0.9), // Nhập
      3: const FlexColumnWidth(0.9), // Xuất
      4: const FlexColumnWidth(1.0), // Cuối kỳ
      if (showAvail) 5: const FlexColumnWidth(1.0), // Khả dụng
      if (showVal)
        (showAvail ? 6 : 5): const FlexColumnWidth(1.45), // Giá trị cuối kỳ
      (showAvail ? (showVal ? 7 : 6) : (showVal ? 6 : 5)):
          const FixedColumnWidth(40), // chevron t7.css:625 (32 + pad)
    };

    Widget groupHeaderCell(String label, {bool hasUnderline = false}) {
      return Container(
        height: 40, // .t7sw-table th { height: 40px } (t7.css:609) áp cả tầng 1
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4), // t7.css:1512
        decoration: BoxDecoration(
          color: colors.background,
          border: Border(
            top: BorderSide(color: colors.borderDefault),
            bottom: hasUnderline
                ? BorderSide(color: colors.borderDefault, width: 2) // t7.css:1512
                : BorderSide.none,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          style: VTypography.caption.copyWith(
            fontSize: 11, // t7.css:1512
            height: 1.55,
            fontWeight: FontWeight.w700, // t7.css:609
            letterSpacing: 0.22, // .02em
            color: colors.textMuted,
          ),
        ),
      );
    }

    Widget colHeaderCell(String label,
        {bool numeric = false, bool first = false}) {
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
            fontWeight: FontWeight.w700, // t7.css:609
            color: colors.textSecondary,
          ),
        ),
      );
    }

    // Tier 1 row via Flex matching Table widths for clean colspan
    final flexTotal = [
      2.6,
      0.95,
      0.9,
      0.9,
      1.0,
      if (showAvail) 1.0,
      if (showVal) 1.45,
    ];
    final qtyFlex = 0.95 + 0.9 + 0.9 + 1.0 + (showAvail ? 1.0 : 0);

    return ReportWebBody(
      scrollKey: scrollKey,
      head: [
        top,
        // Tier 1 group header (colspan)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: (flexTotal[0] * 100).round(),
                child: groupHeaderCell(''),
              ),
              Expanded(
                flex: (qtyFlex * 100).round(),
                child: groupHeaderCell('SỐ LƯỢNG', hasUnderline: true),
              ),
              if (showVal)
                Expanded(
                  flex: (1.45 * 100).round(),
                  child: groupHeaderCell('GIÁ TRỊ'),
                ),
              SizedBox(
                width: 40,
                child: groupHeaderCell(''),
              ),
            ],
          ),
        ),
        // Tier 2; các dòng ở bảng riêng cùng bề rộng cột để cuộn được.
        Table(
          columnWidths: colWidths,
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              children: [
                colHeaderCell('Sản phẩm', first: true),
                colHeaderCell('Đầu kỳ', numeric: true),
                colHeaderCell('Nhập', numeric: true),
                colHeaderCell('Xuất', numeric: true),
                colHeaderCell('Cuối kỳ', numeric: true),
                if (showAvail) colHeaderCell('Khả dụng', numeric: true),
                if (showVal) colHeaderCell('Cuối kỳ', numeric: true),
                colHeaderCell(''),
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
            _buildDataRow(
              context,
              r,
              showAvail: showAvail,
              showVal: showVal,
              nQty: nQty,
              divider: i < rows.length - 1,
            ),
        ],
      ),
      foot: foot,
    );
  }

  TableRow _buildDataRow(
    BuildContext context,
    StockReportRow r, {
    required bool showAvail,
    required bool showVal,
    required int nQty,
    required bool divider,
  }) {
    final colors = context.vColors;
    final idle = stockReportRowIdle(r);
    final delta = closingDeltaText(r);
    final isUp = r.closingQty > r.openingQty;
    final numColor = idle ? colors.textMuted : colors.textPrimary;
    final inColor = idle ? colors.textMuted : colors.textBrand; // t7.css:1513, 1515
    final outColor = idle ? colors.textMuted : colors.danger; // t7.css:1513, 1515

    Widget cell(Widget child,
        {bool first = false, Alignment alignment = Alignment.centerRight}) {
      return TableRowInkWell(
        onTap: () => onTapRow(r),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56), // t7.css:610
          padding: EdgeInsets.fromLTRB(first ? 16 : 12, 8, 12, 8), // t7.css:610, 1126
          alignment: alignment,
          child: child,
        ),
      );
    }

    Text mono(String text, {required Color color, FontWeight weight = FontWeight.w400}) =>
        Text(
          text,
          maxLines: 1,
          style: VTypography.monoNumeric.copyWith(
            fontSize: 14, // t7.css:610
            height: 1.55,
            fontWeight: weight,
            color: color,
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
                  fontWeight: FontWeight.w600, // t7.css:615
                  color: idle
                      ? colors.textSecondary
                      : colors.textPrimary, // t7.css:1515
                ),
              ),
              Text(
                [r.code, r.uom].where((e) => e.isNotEmpty).join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.caption.copyWith(
                  fontSize: 12, // t7.css:616
                  height: 16 / 12, // t7.css:616
                  fontWeight: FontWeight.w400,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
          first: true,
          alignment: Alignment.centerLeft,
        ),
        cell(mono(formatQuantity(r.openingQty.toDouble()), color: numColor)),
        cell(mono(
          r.inQty > 0 ? '+${formatQuantity(r.inQty.toDouble())}' : '—',
          color: inColor,
        )),
        cell(mono(
          r.outQty > 0 ? '−${formatQuantity(r.outQty.toDouble())}' : '—',
          color: outColor,
        )),
        cell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              mono(
                formatQuantity(r.closingQty.toDouble()),
                color: numColor,
                weight: FontWeight.w700,
              ),
              if (delta != null)
                Text(
                  delta,
                  style: VTypography.monoNumeric.copyWith(
                    fontSize: 11, // t7.css:1514
                    height: 1.3,
                    fontWeight: FontWeight.w400,
                    color: idle
                        ? colors.textMuted
                        : (isUp ? colors.textBrand : colors.danger),
                  ),
                ),
            ],
          ),
        ),
        if (showAvail)
          cell(mono(
            r.available == null ? '—' : formatQuantity(r.available!.toDouble()),
            color: numColor,
          )),
        if (showVal)
          cell(mono(
            r.closingValue == null ? '—' : moneyWithSpace(r.closingValue!),
            color: numColor,
          )),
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

class _LoadingTable extends StatelessWidget {
  const _LoadingTable({required this.showAvailable});

  final bool showAvailable;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final cols = [
      'Đầu kỳ',
      'Nhập',
      'Xuất',
      'Cuối kỳ',
      if (showAvailable) 'Khả dụng',
      'Giá trị cuối kỳ',
    ];

    Widget header(String text, {bool numeric = false, bool first = false}) {
      return Container(
        height: 40,
        padding: EdgeInsets.fromLTRB(first ? 16 : 12, 0, 12, 0),
        decoration: BoxDecoration(
          color: colors.background,
          border: Border(
            top: BorderSide(color: colors.borderDefault),
            bottom: BorderSide(color: colors.borderDefault),
          ),
        ),
        alignment: numeric ? Alignment.centerRight : Alignment.centerLeft,
        child: Text(
          text,
          style: VTypography.caption.copyWith(
            fontSize: 12,
            height: 18 / 12,
            fontWeight: FontWeight.w700,
            color: colors.textSecondary,
          ),
        ),
      );
    }

    Widget sk(double width) => Container(
          width: width,
          height: 14,
          decoration: BoxDecoration(
            color: VColors.neutral150,
            borderRadius: BorderRadius.circular(4),
          ),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(flex: 26, child: header('Sản phẩm', first: true)),
            for (final c in cols) Expanded(flex: 10, child: header(c, numeric: true)),
            SizedBox(width: 40, child: header('')),
          ],
        ),
        for (var i = 0; i < 6; i++)
          Container(
            height: 56,
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.borderDefault)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 26,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, right: 12),
                    child: Align(alignment: Alignment.centerLeft, child: sk(160)),
                  ),
                ),
                for (var j = 0; j < cols.length; j++)
                  Expanded(
                    flex: 10,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Align(alignment: Alignment.centerRight, child: sk(50)),
                    ),
                  ),
                const SizedBox(width: 40),
              ],
            ),
          ),
      ],
    );
  }
}
