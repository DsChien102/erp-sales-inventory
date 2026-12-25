import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/logic/reports/report_status.dart';
import 'package:erp/features/inventory/logic/reports/report_view.dart';
import 'package:erp/features/inventory/logic/reports/reports_rules.dart';
import 'package:erp/features/inventory/logic/reports/stock_card_cubit.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/presentation/reports/report_period_sheet_narrow.dart';
import 'package:erp/features/inventory/presentation/reports/reports_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../patterns/inventory_meta_text.dart';

/// SCR-055 Thẻ kho — bản iPhone < 1024 (Q8, D2, D3, D5).
class StockCardNarrow extends StatelessWidget {
  const StockCardNarrow({
    super.key,
    required this.onBack,
    required this.clock,
    this.onOpenMovement,
  });

  final VoidCallback onBack;
  final DateTime Function() clock;
  final ValueChanged<StockCardLine>? onOpenMovement;

  String _ddMM(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';

  Future<void> _pickPeriod(BuildContext context, StockCardCubit cubit) async {
    final picked = await showReportPeriodSheetNarrow(
      context,
      current: cubit.state.period,
      today: clock(),
    );
    if (picked != null && context.mounted) {
      await cubit.setPeriod(picked);
    }
  }

  void _open(BuildContext context, StockCardLine line) {
    if (onOpenMovement != null) {
      onOpenMovement!(line);
      return;
    }
    context.push('/warehouse/movements/${line.movementId}');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final cubit = context.watch<StockCardCubit>();
    final state = cubit.state;
    final data = state.data;
    final today = clock();
    final isLoading = state.status == ReportStatus.loading && data == null;
    final isError = state.status == ReportStatus.error ||
        state.status == ReportStatus.denied ||
        (!isLoading && data == null);

    // Q8e: loading / error / denied giữ khung cũ (ReportPeriodBar + InventoryLoading/Empty)
    if (isLoading || isError) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(
          title: 'Thẻ kho',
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
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ReportPeriodBar(
                period: state.period,
                today: clock(),
                asOf: isLoading ? null : data?.asOf,
                onTap: () => _pickPeriod(context, cubit),
              ),
              const SizedBox(height: 12),
              if (isLoading)
                const InventoryLoading(
                  blocks: [
                    InventorySkeletonBlock.search,
                    InventorySkeletonBlock.card,
                    InventorySkeletonBlock.row,
                    InventorySkeletonBlock.row,
                  ],
                )
              else
                InventoryEmpty(
                  title: 'Không tải được thẻ kho.',
                  description: state.status == ReportStatus.denied
                      ? (state.message ?? 'Kiểm tra kết nối rồi thử lại.')
                      : 'Kiểm tra kết nối rồi thử lại.',
                  actionLabel: 'Thử lại',
                  onAction: cubit.load,
                ),
            ],
          ),
        ),
      );
    }

    final d = data!;
    final p = d.product;
    final s = d.summary;
    final tracked = p.isLotTracked;
    final showVal = stockCardShowsValue(d, lotId: state.lotId);
    final asOfShort = reportAsOfShort(state.period, d.asOf, today);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: VAppBar(
        title: 'Thẻ kho',
        subtitle: joinMeta([p.name, p.code, p.uom]),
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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), // t7.css:2494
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
                      onTap: () => _pickPeriod(context, cubit),
                    ),
                    const SizedBox(width: 10), // t7.css:2495
                    Expanded(
                      child: Text(
                        '${reportPeriodRange(state.period)} · đến $asOfShort',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.caption.copyWith(
                          fontSize: 12, // t7.css:2498
                          height: 16 / 12,
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10), // t7.css:2494
                if (tracked)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _LotChip(
                          chipKey: const Key('stock_card_chip_ALL'),
                          label: 'Tất cả lô',
                          qty: stockCardAllLotsQty(d.lots),
                          selected: state.lotId == null,
                          onTap: () => cubit.selectLot(null),
                        ),
                        for (final l in d.lots) ...[
                          const SizedBox(width: 6), // t7.css:2525
                          _LotChip(
                            chipKey: Key('stock_card_chip_${l.lotId}'),
                            label: 'Lô ${l.lotCode}',
                            qty: l.closingQty,
                            selected: state.lotId == l.lotId,
                            onTap: () => cubit.selectLot(l.lotId),
                          ),
                        ],
                      ],
                    ),
                  )
                else
                  Text(
                    'Sản phẩm không quản lý theo lô.',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13, // t7.css:2523
                      height: 18 / 13,
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: cubit.load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), // t7.css:2499
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _NarrowCardStrip(
                      opening: s.openingQty,
                      inQty: s.inQty,
                      outQty: s.outQty,
                      closing: s.closingQty,
                      solo: !showVal,
                    ),
                    if (showVal)
                      Container(
                        margin: const EdgeInsets.only(bottom: 16), // t7.css:2505
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ), // t7.css:2505
                        decoration: BoxDecoration(
                          color: VColors.neutral100, // t7.css:2505
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(12),
                          ),
                          border: Border(
                            left: BorderSide(color: colors.borderDefault),
                            right: BorderSide(color: colors.borderDefault),
                            bottom: BorderSide(color: colors.borderDefault),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                'Giá trị cuối kỳ',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: VTypography.bodySmall.copyWith(
                                  fontSize: 13, // t7.css:2505
                                  height: 1.55, // không line-height ⇒ 1.55
                                  fontWeight: FontWeight.w400,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              d.closingValue == null
                                  ? '—'
                                  : moneyNoSpace(d.closingValue!),
                              style: VTypography.monoNumeric.copyWith(
                                fontSize: 15, // t7.css:2506
                                height: 1.55, // không line-height ⇒ 1.55
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (d.rows.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 24,
                        ), // t7.css:2524
                        child: InventoryEmpty(
                          title: 'Không có biến động trong kỳ',
                          description:
                              'Đổi khoảng ngày hoặc sản phẩm để xem dữ liệu khác.',
                          actionLabel: state.lotId != null
                              ? 'Xem tất cả'
                              : 'Xem tháng trước',
                          onAction: () {
                            if (state.lotId != null) {
                              cubit.selectLot(null);
                            } else {
                              cubit.setPeriod(ReportPeriod.lastMonth(today));
                            }
                          },
                        ),
                      )
                    else
                      Container(
                        decoration: BoxDecoration(
                          color: colors.surface,
                          border: Border.all(color: colors.borderDefault),
                          borderRadius: BorderRadius.circular(12), // t7.css:2509
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _EdgeRow(
                              label: 'Tồn đầu kỳ',
                              qty: s.openingQty,
                              uom: p.uom,
                            ),
                            for (final r in d.rows) ...[
                              Divider(
                                height: 1,
                                thickness: 1,
                                indent: 16, // t7.css:2511
                                color: colors.borderDefault,
                              ),
                              _LedgerRow(
                                line: r,
                                tracked: tracked,
                                ddMM: _ddMM(r.businessDate),
                                onTap: () => _open(context, r),
                              ),
                            ],
                            Divider(
                              height: 1,
                              thickness: 1,
                              indent: 16,
                              color: colors.borderDefault,
                            ),
                            _EdgeRow(
                              label: 'Tồn cuối kỳ',
                              qty: s.closingQty,
                              uom: p.uom,
                            ),
                          ],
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
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          height: 34, // t7.css:2496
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
                size: 16,
                color: colors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13,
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

class _LotChip extends StatelessWidget {
  const _LotChip({
    required this.chipKey,
    required this.label,
    required this.qty,
    required this.selected,
    required this.onTap,
  });

  final Key chipKey;
  final String label;
  final num qty;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        key: chipKey,
        height: 32, // t7.css:2526
        padding: const EdgeInsets.symmetric(horizontal: 12), // t7.css:2526
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? colors.textPrimary : colors.surface, // t7.css:2528
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? colors.textPrimary : colors.borderDefault,
          ),
        ),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: label,
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13, // t7.css:2526
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                  color: selected ? colors.textInverse : colors.textSecondary,
                ),
              ),
              TextSpan(
                text: '  ${formatQuantity(qty.toDouble())}',
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13,
                  height: 1.3,
                  fontWeight: FontWeight.w600, // t7.css:2527
                  color: selected
                      ? colors.textInverse.withValues(alpha: 0.7) // t7.css:2529
                      : colors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NarrowCardStrip extends StatelessWidget {
  const _NarrowCardStrip({
    required this.opening,
    required this.inQty,
    required this.outQty,
    required this.closing,
    required this.solo,
  });

  final num opening;
  final num inQty;
  final num outQty;
  final num closing;
  final bool solo;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    Widget cell(String label, String value, Color color) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), // t7.css:2501
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                style: VTypography.caption.copyWith(
                  fontSize: 12, // t7.css:2503
                  height: 1.55, // không line-height ⇒ 1.55
                  fontWeight: FontWeight.w400,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                style: VTypography.monoNumeric.copyWith(
                  fontSize: 17, // t7.css:2504
                  height: 24 / 17,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      margin: EdgeInsets.only(bottom: solo ? 16 : 0), // t7.css:2522
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: solo
            ? BorderRadius.circular(12)
            : const BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            cell(
              'Đầu kỳ',
              formatQuantity(opening.toDouble()),
              colors.textPrimary,
            ),
            Container(width: 1, color: colors.borderDefault),
            cell(
              'Nhập',
              inQty > 0 ? '+${formatQuantity(inQty.toDouble())}' : '0',
              inQty > 0 ? colors.success : colors.textPrimary, // t7.css:2507
            ),
            Container(width: 1, color: colors.borderDefault),
            cell(
              'Xuất',
              outQty > 0 ? '−${formatQuantity(outQty.toDouble())}' : '0',
              outQty > 0 ? colors.danger : colors.textPrimary, // t7.css:2508
            ),
            Container(width: 1, color: colors.borderDefault),
            cell(
              'Cuối kỳ',
              formatQuantity(closing.toDouble()),
              colors.textPrimary,
            ),
          ],
        ),
      ),
    );
  }
}

class _EdgeRow extends StatelessWidget {
  const _EdgeRow({
    required this.label,
    required this.qty,
    required this.uom,
  });

  final String label;
  final num qty;
  final String uom;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      constraints: const BoxConstraints(minHeight: 44), // t7.css:2513
      padding: const EdgeInsets.symmetric(horizontal: 16), // t7.css:2513
      color: VColors.neutral100, // t7.css:2513
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: VTypography.bodySmall.copyWith(
              fontSize: 13, // t7.css:2513
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
          Text(
            '${formatQuantity(qty.toDouble())} $uom',
            style: VTypography.monoNumeric.copyWith(
              fontSize: 15, // t7.css:2514
              height: 1.4,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LedgerRow extends StatelessWidget {
  const _LedgerRow({
    required this.line,
    required this.tracked,
    required this.ddMM,
    required this.onTap,
  });

  final StockCardLine line;
  final bool tracked;
  final String ddMM;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final meta = [
      if (tracked && line.lotCode != null && line.lotCode!.isNotEmpty)
        'Lô ${line.lotCode}',
      if (line.actorName.isNotEmpty) line.actorName,
    ].join(' · ');

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56), // t7.css:2510
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10), // t7.css:2510
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      movementLabel(
                        line.movementKind,
                        line.intentType,
                        line.reason,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 15, // t7.css:2516
                        height: 20 / 15,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 1), // t7.css:2515
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: ddMM,
                            style: VTypography.monoNumeric.copyWith(
                              fontSize: 12, // t7.css:2517
                              height: 16 / 12,
                              fontWeight: FontWeight.w400,
                              color: colors.textSecondary,
                            ),
                          ),
                          TextSpan(
                            text: ' · ${line.docCode}',
                            style: VTypography.caption.copyWith(
                              fontSize: 12,
                              height: 16 / 12,
                              fontWeight: FontWeight.w400,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (meta.isNotEmpty)
                      Text(
                        meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.caption.copyWith(
                          fontSize: 12, // t7.css:2517
                          height: 16 / 12,
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    signedQty(line.quantityDelta),
                    style: VTypography.monoNumeric.copyWith(
                      fontSize: 16, // t7.css:2519
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                      color: line.quantityDelta > 0
                          ? colors.success
                          : colors.danger,
                    ),
                  ),
                  const SizedBox(height: 2), // t7.css:2518
                  Text(
                    'Tồn ${formatQuantity(line.balanceAfter.toDouble())}',
                    style: VTypography.monoNumeric.copyWith(
                      fontSize: 12, // t7.css:2520
                      height: 1.35,
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 10),
              VIcon(
                icon: VIcons.chevronRight,
                size: 18, // t7.css:2512
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
