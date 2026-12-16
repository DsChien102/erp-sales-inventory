import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/logic/reports/report_status.dart';
import 'package:erp/features/inventory/logic/reports/report_view.dart';
import 'package:erp/features/inventory/logic/reports/stock_report_cubit.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_mobile_switch.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/presentation/reports/report_period_sheet_narrow.dart';
import 'package:erp/features/inventory/presentation/reports/reports_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const kStockReportMobileTabs = [
  'Nhập – xuất – tồn',
  'Lãi gộp',
  'Nhập hàng theo NCC',
];

/// SCR-055 Báo cáo nhập – xuất – tồn — bản iPhone < 1024 (Q6, D3, D4, D5).
class StockReportNarrow extends StatefulWidget {
  const StockReportNarrow({
    super.key,
    required this.onOpenProduct,
    required this.onBack,
    required this.clock,
  });

  final void Function(StockReportRow row, ReportPeriod period) onOpenProduct;
  final VoidCallback onBack;
  final DateTime Function() clock;

  @override
  State<StockReportNarrow> createState() => _StockReportNarrowState();
}

class _StockReportNarrowState extends State<StockReportNarrow> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final initial = context.read<StockReportCubit>().state.search;
    if (initial.isNotEmpty) {
      _searchCtrl.text = initial;
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSwitch(int index, ReportPeriod period) {
    if (index == 0) return;
    goToReport(context, index, period);
  }

  Future<void> _pickPeriod(StockReportCubit cubit) async {
    final picked = await showReportPeriodSheetNarrow(
      context,
      current: cubit.state.period,
      today: widget.clock(),
    );
    if (picked != null && mounted) {
      await cubit.setPeriod(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final cubit = context.watch<StockReportCubit>();
    final state = cubit.state;
    final data = state.data;
    final today = widget.clock();
    final isLoading = state.status == ReportStatus.loading && data == null;
    final isError = state.status == ReportStatus.error ||
        state.status == ReportStatus.denied ||
        (!isLoading && data == null);

    if (isLoading || isError) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(
          title: 'Báo cáo',
          leading: IconButton(
            tooltip: 'Quay về Kho',
            icon: VIcon(
              icon: VIcons.arrowLeft,
              size: 20,
              color: colors.textPrimary,
            ),
            onPressed: widget.onBack,
          ),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WarehouseMobileSwitch(
              items: kStockReportMobileTabs,
              selected: 0,
              joined: false,
              onSelected: (i) => _onSwitch(i, state.period),
            ),
            Expanded(
              child: isLoading
                  ? const SingleChildScrollView(
                      padding: EdgeInsets.all(16),
                      child: InventoryLoading(
                        blocks: [
                          InventorySkeletonBlock.search,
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
                          title: 'Không tải được báo cáo nhập – xuất – tồn.',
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
    final rows = d.rows;
    final hasSearch = state.search.trim().isNotEmpty;
    final isEmpty = rows.isEmpty && !hasSearch;
    final isSearchEmpty = rows.isEmpty && hasSearch;
    final moved = stockReportMovedCount(rows);
    final asOfShort = reportAsOfShort(state.period, d.asOf, today);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: VAppBar(
        title: 'Báo cáo',
        leading: IconButton(
          tooltip: 'Quay về Kho',
          icon: VIcon(
            icon: VIcons.arrowLeft,
            size: 20,
            color: colors.textPrimary,
          ),
          onPressed: widget.onBack,
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WarehouseMobileSwitch(
            items: kStockReportMobileTabs,
            selected: 0,
            joined: true, // t7.css:2739, 2743
            onSelected: (i) => _onSwitch(i, state.period),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), // t7.css:2439
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(bottom: BorderSide(color: colors.borderDefault)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _PeriodPill(
                      label: reportPeriodLabel(state.period, today: today),
                      onTap: () => _pickPeriod(cubit),
                    ),
                    const SizedBox(width: 10), // t7.css:2440
                    Expanded(
                      child: Text(
                        '${reportPeriodRange(state.period)} · đến $asOfShort',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.caption.copyWith(
                          fontSize: 12, // t7.css:2443
                          height: 16 / 12, // t7.css:2443
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                if (!isEmpty) ...[
                  const SizedBox(height: 10), // t7.css:2439
                  _NarrowSearchField(
                    controller: _searchCtrl,
                    onChanged: cubit.search,
                    onClear: () {
                      _searchCtrl.clear();
                      cubit.search('');
                    },
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: cubit.load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), // t7.css:2446
                child: rows.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 32,
                        ), // t7.css:2470
                        child: InventoryEmpty(
                          title: 'Không có biến động trong kỳ',
                          description:
                              'Đổi khoảng ngày hoặc sản phẩm để xem dữ liệu khác.',
                          actionLabel:
                              isSearchEmpty ? 'Xem tất cả' : 'Xem tháng trước',
                          onAction: () {
                            if (isSearchEmpty) {
                              _searchCtrl.clear();
                              cubit.search('');
                            } else {
                              cubit.setPeriod(ReportPeriod.lastMonth(today));
                            }
                          },
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _NarrowStatStrip(
                            productCount: rows.length,
                            movedCount: moved,
                            totalValue: d.totalClosingValue,
                          ),
                          const SizedBox(height: 12), // t7.css:2447
                          _NarrowReportGroup(
                            rows: rows,
                            onTap: (r) => widget.onOpenProduct(r, state.period),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 10, 4, 0), // t7.css:2466
                            child: Text(
                              'Không cộng các số lượng khác đơn vị thành một tổng giả.',
                              style: VTypography.caption.copyWith(
                                fontSize: 12, // t7.css:2466
                                height: 16 / 12,
                                fontWeight: FontWeight.w400,
                                color: colors.textMuted,
                              ),
                            ),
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

class _PeriodPill extends StatelessWidget {
  const _PeriodPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(17), // t7.css:2441
      child: InkWell(
        key: const Key('stock_report_narrow_period_pill'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          height: 34, // t7.css:2441
          padding: const EdgeInsets.symmetric(horizontal: 8), // tuned to fit single-line as-of on 390
          decoration: BoxDecoration(
            border: Border.all(color: colors.borderDefault),
            borderRadius: BorderRadius.circular(17),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              VIcon(
                icon: VIcons.calendar,
                size: 16, // t7.css:2442
                color: colors.textSecondary,
              ),
              const SizedBox(width: 4), // tuned from 6
              Text(
                label,
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13, // t7.css:2441
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(width: 4),
              VIcon(
                icon: VIcons.chevronDown,
                size: 16,
                color: colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NarrowSearchField extends StatelessWidget {
  const _NarrowSearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      height: 40, // t7.css:2444
      padding: const EdgeInsets.symmetric(horizontal: 12), // t7.css:2444
      decoration: BoxDecoration(
        color: VColors.neutral150, // t7.css:2444
        borderRadius: BorderRadius.circular(10), // t7.css:2444
      ),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          return Row(
            children: [
              VIcon(
                icon: VIcons.search,
                size: 18, // t7.css:2445
                color: colors.textMuted,
              ),
              const SizedBox(width: 8), // t7.css:2444
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14, // t7.css:2444
                    height: 1.4,
                    fontWeight: FontWeight.w400,
                    color: colors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintText: 'Tìm sản phẩm',
                    hintStyle: VTypography.bodyDefault.copyWith(
                      fontSize: 14,
                      height: 1.4,
                      fontWeight: FontWeight.w400,
                      color: colors.textMuted,
                    ),
                  ),
                ),
              ),
              if (value.text.isNotEmpty)
                Transform.translate(
                  offset: const Offset(6, 0), // margin-right -6
                  child: SizedBox(
                    width: 28,
                    height: 28,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      tooltip: 'Xóa tìm kiếm',
                      onPressed: onClear,
                      icon: VIcon(
                        icon: VIcons.close,
                        size: 16,
                        color: colors.textMuted,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _NarrowStatStrip extends StatelessWidget {
  const _NarrowStatStrip({
    required this.productCount,
    required this.movedCount,
    required this.totalValue,
  });

  final int productCount;
  final int movedCount;
  final int? totalValue;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    Widget cell(String label, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10), // tuned so 'Có biến động' fits on 390
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: VTypography.caption.copyWith(
                fontSize: 12, // t7.css:2450
                height: 1.55, // không line-height ⇒ 1.55
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 2), // t7.css:2448
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: VTypography.monoNumeric.copyWith(
                fontSize: 17, // t7.css:2451
                height: 24 / 17, // t7.css:2451
                fontWeight: FontWeight.w700, // t7.css:2451
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(12), // t7.css:2447
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 8, child: cell('Sản phẩm', '$productCount')),
            Container(width: 1, color: colors.borderDefault),
            Expanded(flex: 11, child: cell('Có biến động', '$movedCount')),
            Container(width: 1, color: colors.borderDefault),
            Expanded(
              flex: 15,
              child: cell(
                'Giá trị cuối kỳ',
                totalValue == null ? '—' : moneyNoSpace(totalValue!),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NarrowReportGroup extends StatelessWidget {
  const _NarrowReportGroup({required this.rows, required this.onTap});

  final List<StockReportRow> rows;
  final ValueChanged<StockReportRow> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(12), // t7.css:2452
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
                indent: 16, // t7.css:2454
                color: colors.borderDefault,
              ),
            _NarrowReportRow(row: rows[i], onTap: () => onTap(rows[i])),
          ],
        ],
      ),
    );
  }
}

class _NarrowReportRow extends StatelessWidget {
  const _NarrowReportRow({required this.row, required this.onTap});

  final StockReportRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final inPos = row.inQty > 0;
    final outPos = row.outQty > 0;

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58), // t7.css:2453
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10), // t7.css:2453
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      row.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 15, // t7.css:2457
                        height: 20 / 15, // t7.css:2457
                        fontWeight: FontWeight.w600, // t7.css:2457
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3), // t7.css:2456
                    Wrap(
                      spacing: 8, // t7.css:2458
                      children: [
                        Text(
                          'Đầu ${formatQuantity(row.openingQty.toDouble())}',
                          style: VTypography.monoNumeric.copyWith(
                            fontSize: 12, // t7.css:2458
                            height: 1.55, // không line-height ⇒ 1.55
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                        Text(
                          '+${formatQuantity(row.inQty.toDouble())}',
                          style: VTypography.monoNumeric.copyWith(
                            fontSize: 12,
                            height: 1.55, // không line-height ⇒ 1.55
                            fontWeight:
                                inPos ? FontWeight.w600 : FontWeight.w400,
                            color: inPos
                                ? colors.success // t7.css:2459
                                : colors.textMuted,
                          ),
                        ),
                        Text(
                          '−${formatQuantity(row.outQty.toDouble())}',
                          style: VTypography.monoNumeric.copyWith(
                            fontSize: 12,
                            height: 1.55, // không line-height ⇒ 1.55
                            fontWeight:
                                outPos ? FontWeight.w600 : FontWeight.w400,
                            color: outPos
                                ? colors.danger // t7.css:2460
                                : colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10), // t7.css:2453
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          // Khoảng trắng thuộc <b> mono 15 (`120 <small>hộp</small>`).
                          text: '${formatQuantity(row.closingQty.toDouble())} ',
                          style: VTypography.monoNumeric.copyWith(
                            fontSize: 15, // t7.css:2463
                            height: 1.55, // không line-height ⇒ 1.55
                            fontWeight: FontWeight.w700, // t7.css:2463
                            color: colors.textPrimary,
                          ),
                        ),
                        TextSpan(
                          text: row.uom,
                          style: VTypography.caption.copyWith(
                            fontSize: 12, // t7.css:2464
                            height: 1.55, // không line-height ⇒ 1.55
                            fontWeight: FontWeight.w500, // t7.css:2464
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2), // t7.css:2462
                  Text(
                    row.closingValue == null
                        ? '—'
                        : moneyNoSpace(row.closingValue!),
                    style: VTypography.monoNumeric.copyWith(
                      fontSize: 12, // t7.css:2465
                      height: 1.55, // không line-height ⇒ 1.55
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 10), // t7.css:2453
              VIcon(
                icon: VIcons.chevronRight,
                size: 18, // t7.css:2455
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
