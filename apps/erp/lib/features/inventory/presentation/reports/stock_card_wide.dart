import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/logic/reports/report_status.dart';
import 'package:erp/features/inventory/logic/reports/report_view.dart';
import 'package:erp/features/inventory/logic/reports/stock_card_cubit.dart';
import 'package:erp/features/inventory/logic/reports/stock_card_state.dart';
import 'package:erp/features/inventory/logic/reports/reports_rules.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_segmented.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_blocks.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_center_card.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_flow_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_icon_box.dart';
import 'package:erp/features/inventory/presentation/reports/report_period_dropdown.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_stat_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../patterns/inventory_meta_text.dart';

/// SCR-055 Thẻ kho — bản web ≥ 1024 (Q7, D2, D5, D6, Q1f).
class StockCardWide extends StatefulWidget {
  const StockCardWide({
    super.key,
    required this.fromStock,
    required this.onBack,
    required this.clock,
    this.initialName,
    this.onOpenMovement,
    this.initialHighlightedMovementId,
  });

  final bool fromStock;
  final VoidCallback onBack;
  final DateTime Function() clock;
  final String? initialName;
  final Future<void> Function(StockCardLine line)? onOpenMovement;

  /// Dùng cho golden test ca `movement__*` để tô sáng dòng đang mở hộp.
  final String? initialHighlightedMovementId;

  @override
  State<StockCardWide> createState() => _StockCardWideState();
}

class _StockCardWideState extends State<StockCardWide> {
  String? _openMovementId;

  @override
  void initState() {
    super.initState();
    _openMovementId = widget.initialHighlightedMovementId;
  }

  Future<void> _openMovement(StockCardLine line) async {
    setState(() => _openMovementId = line.movementId);
    try {
      if (widget.onOpenMovement != null) {
        await widget.onOpenMovement!(line);
      } else {
        await context.push('/warehouse/movements/${line.movementId}');
      }
    } finally {
      if (mounted) {
        setState(() => _openMovementId = null);
      }
    }
  }

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<StockCardCubit>();
    final state = cubit.state;
    final data = state.data;
    final today = widget.clock();
    final isLoading = state.status == ReportStatus.loading && data == null;
    final isError = state.status == ReportStatus.error ||
        state.status == ReportStatus.denied ||
        (!isLoading && data == null);

    final name = data?.product.name ?? widget.initialName;
    final title = name != null && name.isNotEmpty ? 'Thẻ kho · $name' : 'Thẻ kho';
    final range = reportPeriodRange(state.period);
    final subtitle = (!isLoading && !isError && data != null)
        ? joinMeta([data.product.code, '${data.product.uom} · $range · Số liệu đến ${asOfText(data.asOf)}'])
        : null;

    Widget body;
    if (isLoading) {
      body = const _LoadingCard();
    } else if (isError) {
      body = WarehouseWebCard(
        child: InventoryCenterCard(
          icon: VIcons.error,
          tone: InventoryIconTone.danger,
          title: 'Không tải được thẻ kho.',
          description: state.status == ReportStatus.denied
              ? (state.message ?? 'Kiểm tra kết nối rồi thử lại.')
              : 'Kiểm tra kết nối rồi thử lại.',
          action: VButton(
            label: 'Thử lại',
            variant: VButtonVariant.secondary,
            onPressed: cubit.load,
          ),
        ),
      );
    } else {
      body = _buildCard(context, cubit, state, data!, today);
    }

    return InventoryFlowPage(
      crumb: widget.fromStock ? 'Kho · Tồn kho' : 'Kho · Báo cáo',
      onCrumb: widget.onBack,
      title: title,
      subtitle: subtitle,
      width: null, // .t7rn-wrap--wide
      headTrailing: ReportPeriodButton(
        period: state.period,
        today: today,
        onChanged: cubit.setPeriod,
      ),
      body: body,
    );
  }

  Widget _buildCard(
    BuildContext context,
    StockCardCubit cubit,
    StockCardState state,
    StockCard data,
    DateTime today,
  ) {
    final colors = context.vColors;
    final tracked = data.product.isLotTracked;
    final uom = data.product.uom;
    final showVal = stockCardShowsValue(data, lotId: state.lotId);

    // Build segments: int counts in WarehouseSegment.count; fractional merged into label
    WarehouseSegment makeSeg(String baseLabel, num qty) {
      final isInt = qty == qty.truncate();
      if (isInt) return WarehouseSegment(label: baseLabel, count: qty.toInt());
      return WarehouseSegment(
        label: '$baseLabel · ${formatQuantity(qty.toDouble())}',
      );
    }

    final lotSegments = <WarehouseSegment>[
      makeSeg('Tất cả lô', stockCardAllLotsQty(data.lots)),
      for (final l in data.lots) makeSeg('Lô ${l.lotCode}', l.closingQty),
    ];
    final selectedLotIdx = state.lotId == null
        ? 0
        : data.lots.indexWhere((l) => l.lotId == state.lotId) + 1;

    final tool = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // t7.css:1058
      child: Align(
        alignment: Alignment.centerLeft,
        child: tracked
            ? SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: WarehouseSegmented(
                  items: lotSegments,
                  selected: selectedLotIdx < 0 ? 0 : selectedLotIdx,
                  onSelected: (i) {
                    if (i == 0) {
                      cubit.selectLot(null);
                    } else {
                      cubit.selectLot(data.lots[i - 1].lotId);
                    }
                  },
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  VIcon(
                    icon: VIcons.info,
                    size: 16, // t7.css:1531
                    color: colors.textSecondary,
                  ),
                  const SizedBox(width: 8), // t7.css:1531
                  Text(
                    'Sản phẩm không quản lý theo lô.',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13, // t7.css:1531 (--sh-fs-sm)
                      height: 1.55,
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
      ),
    );

    final s = data.summary;
    final cells = <ReportStatCell>[
      ReportStatCell(
        label: 'Đầu kỳ ($uom)',
        value: formatQuantity(s.openingQty.toDouble()),
      ),
      ReportStatCell(
        label: 'Nhập ($uom)',
        value: s.inQty > 0 ? '+${formatQuantity(s.inQty.toDouble())}' : '0',
        valueColor: colors.textBrand, // t7.css:1527
      ),
      ReportStatCell(
        label: 'Xuất ($uom)',
        value: s.outQty > 0 ? '−${formatQuantity(s.outQty.toDouble())}' : '0',
        valueColor: colors.danger, // t7.css:1527
      ),
      ReportStatCell(
        label: 'Cuối kỳ ($uom)',
        value: formatQuantity(s.closingQty.toDouble()),
      ),
      if (showVal)
        ReportStatCell(
          label: 'Giá trị cuối kỳ (đ)',
          value: data.closingValue == null
              ? '—'
              : moneyWithSpace(data.closingValue!),
        ),
    ];

    Widget list;
    if (data.rows.isEmpty) {
      list = WarehouseNoResult(
        title: 'Không có biến động trong kỳ',
        description: 'Đổi khoảng ngày hoặc sản phẩm để xem dữ liệu khác.',
        actionLabel: state.lotId != null ? 'Xem tất cả' : 'Xem tháng trước',
        onReset: () {
          if (state.lotId != null) {
            cubit.selectLot(null);
          } else {
            cubit.setPeriod(ReportPeriod.lastMonth(today));
          }
        },
      );
    } else {
      list = _StockCardLedgerTable(
        data: data,
        openMovementId: _openMovementId,
        formatDate: _fmtDate,
        onTapLine: _openMovement,
      );
    }

    return WarehouseWebCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          tool,
          ReportStatStrip(
            valueSize: 18, // t7.css:1527
            cells: cells,
          ),
          list,
        ],
      ),
    );
  }
}

class _StockCardLedgerTable extends StatelessWidget {
  const _StockCardLedgerTable({
    required this.data,
    required this.openMovementId,
    required this.formatDate,
    required this.onTapLine,
  });

  final StockCard data;
  final String? openMovementId;
  final String Function(DateTime) formatDate;
  final ValueChanged<StockCardLine> onTapLine;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final tracked = data.product.isLotTracked;

    final colWidths = <int, TableColumnWidth>{
      0: const FlexColumnWidth(1.2), // Ngày
      1: const FlexColumnWidth(1.65), // Chứng từ
      2: const FlexColumnWidth(2.0), // Diễn giải
      if (tracked) 3: const FlexColumnWidth(1.0), // Lô
      (tracked ? 4 : 3): const FlexColumnWidth(0.85), // Nhập
      (tracked ? 5 : 4): const FlexColumnWidth(0.85), // Xuất
      (tracked ? 6 : 5): const FlexColumnWidth(0.95), // Tồn
      (tracked ? 7 : 6): const FixedColumnWidth(40), // chevron
    };

    Widget headerCell(String label,
        {bool numeric = false, bool first = false}) {
      return Container(
        height: 40, // t7.css:609
        padding: EdgeInsets.fromLTRB(first ? 16 : 12, 0, 12, 0), // t7.css:1528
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
          style: VTypography.caption.copyWith(
            fontSize: 12, // t7.css:609
            height: 18 / 12,
            fontWeight: FontWeight.w700,
            color: colors.textSecondary,
          ),
        ),
      );
    }

    Widget edgeRow(String label, num qty) {
      return Container(
        constraints: const BoxConstraints(minHeight: 56), // t7.css:610
        decoration: BoxDecoration(
          color: colors.background, // t7.css:1529
          border: Border(bottom: BorderSide(color: colors.borderDefault)),
        ),
        child: Row(
          children: [
            Expanded(
              flex: ((1.2 + 1.65 + 2.0 + (tracked ? 1.0 : 0) + 0.85 + 0.85) * 100)
                  .round(),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 12, 8), // t7.css:610, 1528
                child: Text(
                  label,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14, // t7.css:610
                    height: 1.55,
                    fontWeight: FontWeight.w700, // t7.css:1529
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 95,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Text(
                  formatQuantity(qty.toDouble()),
                  textAlign: TextAlign.right,
                  style: VTypography.monoNumeric.copyWith(
                    fontSize: 14,
                    height: 1.55,
                    fontWeight: FontWeight.w700, // t7.css:1529
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 40),
          ],
        ),
      );
    }

    Widget monoCell(String text,
        {Color? color,
        FontWeight weight = FontWeight.w400,
        bool numeric = false}) {
      return Text(
        text,
        maxLines: 1,
        textAlign: numeric ? TextAlign.right : TextAlign.left,
        style: VTypography.monoNumeric.copyWith(
          fontSize: 14, // t7.css:610
          height: 1.55,
          fontWeight: weight,
          color: color ?? colors.textPrimary,
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Table(
          columnWidths: colWidths,
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              children: [
                headerCell('Ngày', first: true),
                headerCell('Chứng từ'),
                headerCell('Diễn giải'),
                if (tracked) headerCell('Lô'),
                headerCell('Nhập', numeric: true),
                headerCell('Xuất', numeric: true),
                headerCell('Tồn', numeric: true),
                headerCell(''),
              ],
            ),
          ],
        ),
        edgeRow(
          stockCardEdgeLabel('Tồn đầu kỳ', data.from),
          data.summary.openingQty,
        ),
        Table(
          columnWidths: colWidths,
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            for (final r in data.rows)
              TableRow(
                decoration: BoxDecoration(
                  color: r.movementId == openMovementId
                      ? colors.surfaceBrand // t7.css:1535
                      : null,
                  border: Border(
                    bottom: BorderSide(color: colors.borderDefault),
                  ),
                ),
                children: [
                  _tapCell(
                    r,
                    monoCell(formatDate(r.businessDate)),
                    first: true,
                  ),
                  _tapCell(r, monoCell(r.docCode)),
                  _tapCell(
                    r,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          movementLabel(r.movementKind, r.intentType, r.reason),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.bodyDefault.copyWith(
                            fontSize: 14,
                            height: 20 / 14, // t7.css:1104
                            fontWeight: FontWeight.w600, // t7.css:1104
                            color: colors.textPrimary,
                          ),
                        ),
                        if (r.actorName.isNotEmpty)
                          Text(
                            r.actorName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VTypography.caption.copyWith(
                              fontSize: 12, // t7.css:1105
                              height: 16 / 12, // t7.css:1105
                              fontWeight: FontWeight.w400,
                              color: colors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (tracked) _tapCell(r, monoCell(r.lotCode ?? '—')),
                  _tapCell(
                    r,
                    monoCell(
                      r.quantityDelta > 0
                          ? '+${formatQuantity(r.quantityDelta.toDouble())}'
                          : '',
                      color: colors.textBrand,
                      numeric: true,
                    ),
                    numeric: true,
                  ),
                  _tapCell(
                    r,
                    monoCell(
                      r.quantityDelta < 0
                          ? '−${formatQuantity(r.quantityDelta.abs().toDouble())}'
                          : '',
                      color: colors.danger,
                      numeric: true,
                    ),
                    numeric: true,
                  ),
                  _tapCell(
                    r,
                    monoCell(
                      formatQuantity(r.balanceAfter.toDouble()),
                      weight: FontWeight.w700,
                      numeric: true,
                    ),
                    numeric: true,
                  ),
                  TableRowInkWell(
                    onTap: () => onTapLine(r),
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
              ),
          ],
        ),
        edgeRow(
          stockCardEdgeLabel('Tồn cuối kỳ', data.to),
          data.summary.closingQty,
        ),
      ],
    );
  }

  Widget _tapCell(
    StockCardLine r,
    Widget child, {
    bool first = false,
    bool numeric = false,
  }) {
    return TableRowInkWell(
      onTap: () => onTapLine(r),
      child: Container(
        constraints: const BoxConstraints(minHeight: 56), // t7.css:610
        padding: EdgeInsets.fromLTRB(first ? 16 : 12, 8, 12, 8),
        alignment: numeric ? Alignment.centerRight : Alignment.centerLeft,
        child: child,
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    Widget sk(double h, double r, {double? widthFactor}) {
      final box = Container(
        height: h,
        decoration: BoxDecoration(
          color: VColors.neutral150,
          borderRadius: BorderRadius.circular(r),
        ),
      );
      if (widthFactor != null) {
        return FractionallySizedBox(
          widthFactor: widthFactor,
          alignment: Alignment.centerLeft,
          child: box,
        );
      }
      return box;
    }

    return WarehouseWebCard(
      child: Padding(
        padding: const EdgeInsets.all(20), // t7.css:1466
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            sk(40, 8, widthFactor: 0.4),
            const SizedBox(height: 12),
            sk(64, 10),
            const SizedBox(height: 12),
            sk(220, 8),
          ],
        ),
      ),
    );
  }
}
