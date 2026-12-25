import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/logic/reports/report_status.dart';
import 'package:erp/features/inventory/logic/reports/report_view.dart';
import 'package:erp/features/inventory/logic/reports/reports_rules.dart';
import 'package:erp/features/inventory/logic/reports/supplier_purchase_cubit.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_tabs.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_blocks.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_frame.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_web_body.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_web_foot.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_web_toolbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// SCR-055 Nhập hàng theo NCC — bản web ≥ 1024 (Q10, Q11, D4, B2).
class SupplierPurchaseWide extends StatefulWidget {
  const SupplierPurchaseWide({
    super.key,
    required this.clock,
    this.initiallyOpenPeriod = false,
    this.initialOpenSupplierId,
  });

  final DateTime Function() clock;
  final bool initiallyOpenPeriod;
  final String? initialOpenSupplierId;

  @override
  State<SupplierPurchaseWide> createState() => _SupplierPurchaseWideState();
}

class _SupplierPurchaseWideState extends State<SupplierPurchaseWide> {
  String? _openSupplierId;
  ReportPeriod? _lastPeriod;

  @override
  void initState() {
    super.initState();
    _openSupplierId = widget.initialOpenSupplierId;
  }

  void _toggle(String supplierId) {
    setState(() {
      _openSupplierId = _openSupplierId == supplierId ? null : supplierId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SupplierPurchaseCubit>();
    final state = cubit.state;
    final data = state.data;
    final today = widget.clock();

    if (_lastPeriod != null && _lastPeriod != state.period) {
      _openSupplierId = null;
    }
    _lastPeriod = state.period;

    final isLoading = state.status == ReportStatus.loading && data == null;
    final isError = state.status == ReportStatus.error ||
        state.status == ReportStatus.denied ||
        (!isLoading && data == null);

    final toolbar = ReportWebToolbar(
      selected: 2,
      period: state.period,
      today: today,
      initiallyOpen: widget.initiallyOpenPeriod,
      onPeriod: (p) {
        setState(() => _openSupplierId = null);
        cubit.setPeriod(p);
      },
    );

    final hasTable = !isLoading && !isError && data!.suppliers.isNotEmpty;
    Widget content;
    if (isLoading) {
      content = const _NpLoadingBody();
    } else if (isError) {
      content = WarehouseNoResult(
        title: 'Không tải được báo cáo nhập hàng theo NCC.',
        description: state.status == ReportStatus.denied
            ? (state.message ?? 'Kiểm tra kết nối rồi thử lại.')
            : 'Kiểm tra kết nối rồi thử lại.',
        actionLabel: 'Thử lại',
        onReset: cubit.load,
      );
    } else if (data!.suppliers.isEmpty) {
      content = const WarehouseNoResult(
        title: 'Chưa nhập hàng trong kỳ',
        description: 'Đổi khoảng ngày để xem dữ liệu khác.',
      );
    } else {
      content = _NpTable(
        top: _NpHead(totals: data.totals),
        foot: ReportWebFoot(
          left:
              '${reportPeriodRange(state.period)} · Số liệu đến ${asOfText(data.asOf)}',
          right: 'Bấm một nhà cung cấp để xem sản phẩm đã nhập',
        ),
        scrollKey: ValueKey(state.period),
        suppliers: data.suppliers,
        totalLanded: data.totals.landed,
        openSupplierId: _openSupplierId,
        onToggle: _toggle,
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
            Expanded(
              child: hasTable ? content : SingleChildScrollView(child: content),
            ),
          ],
        ),
      ),
    );
  }
}

class _NpLoadingBody extends StatelessWidget {
  const _NpLoadingBody();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, 16), // t7.css:1566
          child: Align(
            alignment: Alignment.centerLeft,
            child: VSkeleton(width: 240, height: 34, borderRadius: 6),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20), // t7.css:1549
          child: Column(
            children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(height: 14),
                const VSkeleton(height: 14, borderRadius: 4),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _NpHead extends StatelessWidget {
  const _NpHead({required this.totals});

  final SupplierPurchaseTotals totals;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    Widget item(String label, String value) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: VTypography.bodySmall.copyWith(
                fontSize: 13, // t7.css:1569
                height: 1.55,
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(width: 10), // t7.css:1569 (gap của `p`)
            Text(
              value,
              style: VTypography.monoNumeric.copyWith(
                fontSize: 13, // t7.css:1570
                height: 1.55,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
          ],
        );

    Widget sep() => Container(
          width: 1, // t7.css:1570
          height: 14,
          color: colors.borderDefault,
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), // t7.css:1566
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end, // t7.css:1566
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Tổng giá gốc',
                style: VTypography.caption.copyWith(
                  fontSize: 12, // t7.css:1567
                  height: 1.55,
                  fontWeight: FontWeight.w400,
                  color: colors.textSecondary,
                ),
              ),
              Text(
                moneyWithSpace(totals.landed),
                style: VTypography.monoNumeric.copyWith(
                  fontSize: 28, // t7.css:1568
                  height: 34 / 28,
                  fontWeight: FontWeight.w700,
                  color: colors.textBrand,
                ),
              ),
            ],
          ),
          const SizedBox(width: 28), // t7.css:1566
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 6), // t7.css:1569
              child: Wrap(
                spacing: 10, // t7.css:1569
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  item('Tiền mua', moneyWithSpace(totals.purchase)),
                  sep(),
                  item('Chi phí thu mua', signedMoney(totals.freight)), // B2
                  sep(),
                  item(
                    'Chiết khấu thương mại',
                    signedMoney(-totals.tradeDiscount), // B2
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NpTable extends StatelessWidget {
  const _NpTable({
    required this.top,
    required this.foot,
    required this.scrollKey,
    required this.suppliers,
    required this.totalLanded,
    required this.openSupplierId,
    required this.onToggle,
  });

  final Widget top;
  final Widget foot;
  final Key scrollKey;
  final List<SupplierPurchaseRow> suppliers;
  final int totalLanded;
  final String? openSupplierId;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final maxLanded = suppliers.fold<int>(
      0,
      (m, s) => s.landedVnd > m ? s.landedVnd : m,
    );

    Widget headerCell(
      String label, {
      bool numeric = false,
      bool first = false,
    }) {
      return Container(
        height: 40, // t7.css:609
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
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: VTypography.caption.copyWith(
            fontSize: 12, // t7.css:609
            height: 18 / 12,
            fontWeight: FontWeight.w700,
            color: colors.textSecondary,
          ),
        ),
      );
    }

    return ReportWebBody(
      scrollKey: scrollKey,
      head: [
        top,
        // Header row matching exact flex ratios of body rows
        Row(
          children: [
            Expanded(flex: 32, child: headerCell('Nhà cung cấp', first: true)),
            Expanded(flex: 25, child: headerCell('Tỷ trọng giá gốc')),
            Expanded(
              flex: 16,
              child: headerCell('Chi phí − chiết khấu', numeric: true),
            ),
            Expanded(flex: 13, child: headerCell('Giá gốc', numeric: true)),
            Expanded(
              flex: 15,
              child: headerCell('Chiết khấu đạt mốc', numeric: true),
            ),
          ],
        ),
      ],
      rows: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, s) in suppliers.indexed) ...[
            _NpRow(
              supplier: s,
              maxLanded: maxLanded,
              totalLanded: totalLanded,
              isOpen: s.supplierId == openSupplierId,
              divider: i < suppliers.length - 1,
              onTap: () => onToggle(s.supplierId),
            ),
            if (s.supplierId == openSupplierId) _NpProducts(supplier: s),
          ],
        ],
      ),
      foot: foot,
    );
  }
}

class _NpRow extends StatelessWidget {
  const _NpRow({
    required this.supplier,
    required this.maxLanded,
    required this.totalLanded,
    required this.isOpen,
    required this.divider,
    required this.onTap,
  });

  final SupplierPurchaseRow supplier;
  final int maxLanded;
  final int totalLanded;
  final bool isOpen;
  final bool divider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final ratio = supplierShareOfMax(supplier.landedVnd, maxLanded);
    final pct = supplierSharePct(supplier.landedVnd, totalLanded);

    Text mono(
      String text, {
      FontWeight weight = FontWeight.w400,
      Color? color,
    }) =>
        Text(
          text,
          maxLines: 1,
          style: VTypography.monoNumeric.copyWith(
            fontSize: 14, // t7.css:610
            height: 1.55,
            fontWeight: weight,
            color: color ?? colors.textPrimary,
          ),
        );

    return Material(
      color: isOpen ? colors.surfaceBrand : Colors.transparent, // t7.css:1574
      child: InkWell(
        onTap: onTap,
        hoverColor: isOpen ? colors.surfaceBrand : colors.background,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56), // t7.css:610
          decoration: BoxDecoration(
            border: isOpen || !divider
                ? null // t7.css:1574
                : Border(bottom: BorderSide(color: colors.borderDefault)),
          ),
          child: Row(
            children: [
              // Col 1: Nhà cung cấp
              Expanded(
                flex: 32,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                  child: Row(
                    children: [
                      VIcon(
                        icon: isOpen
                            ? VIcons.chevronDown
                            : VIcons.chevronRight,
                        size: 18, // t7.css:1573
                        color: isOpen
                            ? colors.textBrand
                            : colors.textMuted, // t7.css:1573-1574
                      ),
                      const SizedBox(width: 8), // t7.css:1572
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              supplier.name,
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
                              '${supplier.receiptCount} phiếu · ${supplier.products.length} sản phẩm',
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
                      ),
                    ],
                  ),
                ),
              ),
              // Col 2: Tỷ trọng giá gốc
              Expanded(
                flex: 25,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      Flexible(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 180), // t7.css:1576
                          child: Container(
                            height: 8, // t7.css:1576
                            decoration: BoxDecoration(
                              color: colors.background, // t7.css:1576
                              borderRadius: BorderRadius.circular(4),
                            ),
                            clipBehavior: Clip.antiAlias,
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: ratio,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: colors.primary, // t7.css:1577
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10), // t7.css:1576
                      SizedBox(
                        width: 34,
                        child: Text(
                          '$pct%',
                          style: VTypography.monoNumeric.copyWith(
                            fontSize: 12, // t7.css:1578
                            height: 1.55,
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Col 3: Chi phí − chiết khấu
              Expanded(
                flex: 16,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: mono(
                      signedMoney(
                        supplier.freightVnd - supplier.tradeDiscountVnd,
                      ),
                    ),
                  ),
                ),
              ),
              // Col 4: Giá gốc
              Expanded(
                flex: 13,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: mono(
                      moneyWithSpace(supplier.landedVnd),
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              // Col 5: Chiết khấu đạt mốc
              Expanded(
                flex: 15,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: supplier.rebateVnd > 0
                        ? mono(
                            moneyWithSpace(supplier.rebateVnd),
                            weight: FontWeight.w600,
                            color: colors.success, // t7.css:1565
                          )
                        : Text(
                            '—',
                            style: VTypography.bodyDefault.copyWith(
                              fontSize: 14,
                              height: 1.55,
                              fontWeight: FontWeight.w400,
                              color: colors.textMuted,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NpProducts extends StatelessWidget {
  const _NpProducts({required this.supplier});

  final SupplierPurchaseRow supplier;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    Widget th(String label, {bool numeric = false}) => Container(
          height: 34, // t7.css:1582
          // Cột đầu thụt 16 (t7.css:1126).
          padding: EdgeInsets.only(left: numeric ? 12 : 16, right: 12),
          alignment: numeric ? Alignment.centerRight : Alignment.centerLeft,
          decoration: BoxDecoration(
            color: colors.background, // .t7sw-table th (t7.css:609)
            border: Border(bottom: BorderSide(color: colors.borderDefault)),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:1582
              height: 1.55,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
        );

    Widget td(Widget child, {bool numeric = true, bool last = false}) =>
        Container(
          height: 48, // t7.css:1583
          padding: EdgeInsets.only(left: numeric ? 12 : 16, right: 12),
          alignment: numeric ? Alignment.centerRight : Alignment.centerLeft,
          decoration: last
              ? null
              : BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: colors.borderDefault),
                  ),
                ),
          child: child,
        );

    Text mono(String text, {FontWeight weight = FontWeight.w400}) => Text(
          text,
          maxLines: 1,
          style: VTypography.monoNumeric.copyWith(
            fontSize: 14, // inherited from .t7sw-table td (t7.css:610)
            height: 1.55,
            fontWeight: weight,
            color: colors.textPrimary,
          ),
        );

    return Container(
      padding: const EdgeInsets.fromLTRB(44, 0, 16, 16), // t7.css:1579
      decoration: BoxDecoration(
        color: colors.surfaceBrand, // t7.css:1579
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface, // t7.css:1581
          border: Border.all(color: colors.borderDefault),
          borderRadius: BorderRadius.circular(10), // t7.css:1581
        ),
        clipBehavior: Clip.antiAlias,
        child: supplier.products.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Không có sản phẩm nhập trong kỳ.',
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 1.55,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              )
            : Table(
                columnWidths: const {
                  0: FlexColumnWidth(3.2),
                  1: FlexColumnWidth(1.0),
                  2: FlexColumnWidth(1.0),
                  3: FlexColumnWidth(1.5),
                  4: FlexColumnWidth(1.5),
                  5: FlexColumnWidth(1.8),
                },
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  TableRow(
                    children: [
                      th('Sản phẩm'),
                      th('SL mua', numeric: true),
                      th('SL tặng', numeric: true),
                      th('Tiền mua', numeric: true),
                      th('Giá gốc', numeric: true),
                      th('Đơn giá gốc', numeric: true),
                    ],
                  ),
                  for (var i = 0; i < supplier.products.length; i++)
                    () {
                      final p = supplier.products[i];
                      final last = i == supplier.products.length - 1;
                      return TableRow(
                        children: [
                          td(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  p.name,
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
                                  [p.code, p.uom]
                                      .where((e) => e.isNotEmpty)
                                      .join(' · '),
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
                            numeric: false,
                            last: last,
                          ),
                          td(
                            mono(formatQuantity(p.paidQty.toDouble())),
                            last: last,
                          ),
                          td(
                            mono(
                              p.freeQty > 0
                                  ? formatQuantity(p.freeQty.toDouble())
                                  : '—',
                            ),
                            last: last,
                          ),
                          td(mono(moneyWithSpace(p.purchaseVnd)), last: last),
                          td(
                            mono(
                              moneyWithSpace(p.landedVnd),
                              weight: FontWeight.w700,
                            ),
                            last: last,
                          ),
                          td(
                            mono(
                              p.avgLandedUnitCost == null
                                  ? '—'
                                  : '${unitCostText(p.avgLandedUnitCost!)}/${p.uom}',
                            ),
                            last: last,
                          ),
                        ],
                      );
                    }(),
                ],
              ),
      ),
    );
  }
}
