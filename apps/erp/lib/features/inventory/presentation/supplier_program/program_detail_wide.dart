import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart'
    show formatDateDdMmYyyy;
import 'package:erp/features/inventory/logic/supplier_program/program_detail_state.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_view.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_center_card.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_flow_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_icon_box.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/projected_cost_section.dart';
import 'package:flutter/material.dart';

/// P3 Chi tiết chương trình — web (≥ 1024) (Q10 — `program-detail-web.js`, `t7.css:1475-1488`).
class ProgramDetailWide extends StatelessWidget {
  const ProgramDetailWide({
    super.key,
    required this.state,
    required this.onCrumb,
    required this.onRetry,
    required this.onBackToList,
    required this.onEnd,
    required this.onEdit,
    required this.onRecordRebate,
    required this.onOpenProduct,
    this.projectedOverride,
    this.extraSections,
  });

  final ProgramDetailState state;
  final VoidCallback onCrumb;
  final VoidCallback onRetry;
  final VoidCallback onBackToList;
  final VoidCallback onEnd;
  final VoidCallback onEdit;
  final VoidCallback onRecordRebate;
  final ValueChanged<ProgramProduct> onOpenProduct;
  final Widget? projectedOverride;
  final List<Widget>? extraSections;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    if (state.status == ProgramDetailStatus.loading) {
      return InventoryFlowPage(
        crumb: 'Kho · Chương trình nhà cung cấp',
        onCrumb: onCrumb,
        title: 'Chi tiết chương trình',
        width: null,
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _DetailSkeletonCard(bars: [0.3, 0.5, 1.0, 1.0], heights: [18, 36, 10, 120]),
                  SizedBox(height: 16),
                  _DetailSkeletonCard(bars: [0.3, 0.5, 1.0, 1.0], heights: [18, 36, 10, 120]),
                ],
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 360,
              child: const _DetailSkeletonCard(bars: [0.4, 1.0], heights: [18, 140]),
            ),
          ],
        ),
      );
    }

    if (state.status == ProgramDetailStatus.notFound) {
      return InventoryFlowPage(
        crumb: 'Kho · Chương trình nhà cung cấp',
        onCrumb: onCrumb,
        title: 'Chi tiết chương trình',
        width: null,
        body: _plainCard(
          colors,
          InventoryCenterCard(
            icon: VIcons.search,
            tone: InventoryIconTone.neutral,
            title: 'Không tìm thấy chương trình',
            action: VButton(
              label: 'Về danh sách',
              variant: VButtonVariant.secondary,
              onPressed: onBackToList,
            ),
          ),
        ),
      );
    }

    if (state.status == ProgramDetailStatus.loadError || state.data == null) {
      return InventoryFlowPage(
        crumb: 'Kho · Chương trình nhà cung cấp',
        onCrumb: onCrumb,
        title: 'Chi tiết chương trình',
        width: null,
        body: _plainCard(
          colors,
          InventoryCenterCard(
            icon: VIcons.error,
            tone: InventoryIconTone.danger,
            title: 'Không tải được chương trình',
            description: 'Kiểm tra kết nối rồi thử lại.',
            action: VButton(
              label: 'Thử lại',
              variant: VButtonVariant.secondary,
              onPressed: onRetry,
            ),
          ),
        ),
      );
    }

    final d = state.data!;
    final r = d.row;
    final acts = programActions(state);
    final headActions = <Widget>[
      if (acts.canEnd)
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: colors.danger,
            side: BorderSide(color: colors.danger),
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            textStyle: VTypography.bodyDefault.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          onPressed: state.ending ? null : onEnd,
          child: const Text('Kết thúc chương trình'),
        ),
      if (acts.primary == ProgramPrimary.edit) ...[
        if (acts.canEnd) const SizedBox(width: 8),
        VButton(label: 'Sửa', onPressed: onEdit),
      ],
      if (acts.primary == ProgramPrimary.recordRebate) ...[
        if (acts.canEnd) const SizedBox(width: 8),
        VButton(label: 'Ghi nhận chiết khấu', onPressed: onRecordRebate),
      ],
    ];

    final left = <Widget>[];
    if (r.kind == ProgramKind.volumeRebate) {
      left.add(_buildProgressCard(context, d));
      if (r.status == ProgramStatus.active) {
        left.add(
          projectedOverride ??
              ProjectedCostSection(
                programId: r.id,
                products: d.products,
              ),
        );
      }
      if (r.status == ProgramStatus.recorded && d.rebate != null) {
        left.add(_buildRecordedCard(context, d));
      }
    } else if (r.kind == ProgramKind.tierDiscount) {
      left.add(_buildTierCard(context, d));
    } else {
      left.add(_buildBxgyCard(context, d));
    }

    if (extraSections != null) {
      left.addAll(extraSections!);
    }

    final right = <Widget>[
      _ProgramDetailCard(
        title: 'Thông tin',
        child: _DetailDl(rows: programInfoRows(d)),
      ),
      _ProgramDetailCard(
        title: 'Sản phẩm áp dụng (${d.products.length})',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < d.products.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              _ProductTile(
                product: d.products[i],
                onTap: () => onOpenProduct(d.products[i]),
              ),
            ],
          ],
        ),
      ),
    ];

    return InventoryFlowPage(
      crumb: 'Kho · Chương trình nhà cung cấp',
      onCrumb: onCrumb,
      title: r.name,
      titleTrailing: VBadge(
        label: programStatusLabel(r.status),
        tone: programStatusTone(r.status),
      ),
      subtitle: programHeadSubtitle(d),
      headTrailing: headActions.isEmpty
          ? null
          : Row(mainAxisSize: MainAxisSize.min, children: headActions),
      width: null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.actionError != null) ...[
            VBanner(
              tone: VComponentTone.danger,
              title: state.actionError!,
            ),
            const SizedBox(height: 12), // t7.css:1486
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < left.length; i++) ...[
                      if (i > 0) const SizedBox(height: 16), // t7.css:1477
                      left[i],
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 16), // t7.css:1477
              SizedBox(
                width: 360, // t7.css:1477
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < right.length; i++) ...[
                      if (i > 0) const SizedBox(height: 16),
                      right[i],
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _plainCard(VColorScheme colors, Widget child) => Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.borderDefault),
        ),
        child: child,
      );

  Widget _buildProgressCard(BuildContext context, ProgramDetail d) {
    final colors = context.vColors;
    final r = d.row;
    final uom = (r.commonUom != null && r.commonUom!.trim().isNotEmpty)
        ? ' ${r.commonUom!.trim()}'
        : '';
    final target = r.targetQty ?? 0;
    final pct = target <= 0
        ? 0.0
        : (r.progressQty / target).clamp(0.0, 1.0).toDouble();
    final receipts = programReceiptRows(d.receipts);

    return _ProgramDetailCard(
      title: 'Tiến độ',
      bottomFlush: receipts.isNotEmpty
          ? _ReceiptTable(
              rows: receipts,
              uom: uom,
              totalQty: r.progressQty,
              totalAmountVnd: d.baseAmountVnd,
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (r.status == ProgramStatus.reached) ...[
            const VBanner(
              tone: VComponentTone.warning,
              title: 'Đã đạt mốc, chờ ghi nhận chiết khấu',
            ),
            const SizedBox(height: 12),
          ],
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 8,
            children: [
              Text(
                formatProgramQuantity(r.progressQty),
                style: VTypography.monoNumeric.copyWith(
                  fontSize: 32, // t7.css:1479
                  height: 38 / 32,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '/ ${formatProgramQuantity(target)}$uom',
                  style: VTypography.monoNumeric.copyWith(
                    fontSize: 14, // t7.css:1479
                    fontWeight: FontWeight.w400, // t7.css:1479
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            rebateProgressLine(d),
            style: VTypography.bodySmall.copyWith(
              fontSize: 13, // t7.css:1479
              height: 1.55,
              fontWeight: FontWeight.w400, // t7.css:1479
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 10, // t7.css:1480
            decoration: BoxDecoration(
              color: colors.background,
              borderRadius: BorderRadius.circular(5),
            ),
            clipBehavior: Clip.antiAlias,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: pct,
              child: Container(
                height: 10,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ),
          if (receipts.isEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Phiếu đã tính: Chưa có phiếu nhận.',
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w400, // t7.css:1481
                color: colors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRecordedCard(BuildContext context, ProgramDetail d) {
    final reb = d.rebate!;
    return _ProgramDetailCard(
      title: 'Chiết khấu đã ghi nhận',
      child: _DetailDl(
        rows: [
          (
            'Chứng từ',
            '${reb.documentNo} · ${formatDateDdMmYyyy(reb.documentDate)}',
            true,
          ),
          ('Số tiền', vnd(reb.rebateAmountVnd ?? 0), true),
          ('Giảm giá trị tồn', vnd(reb.inventoryPartVnd ?? 0), true),
          ('Giảm giá vốn hàng đã bán', vnd(reb.cogsPartVnd ?? 0), true),
          ('Ghi nhận lúc', formatDateTimeDdMmYyyyHm(reb.recordedAt), true),
        ],
      ),
    );
  }

  Widget _buildTierCard(BuildContext context, ProgramDetail d) {
    final colors = context.vColors;
    final r = d.row;
    final uom = (r.commonUom != null && r.commonUom!.trim().isNotEmpty)
        ? ' ${r.commonUom!.trim()}'
        : '';
    final headStyle = VTypography.caption.copyWith(
      fontSize: 12,
      height: 18 / 12,
      fontWeight: FontWeight.w700,
      color: colors.textSecondary,
    );
    return _ProgramDetailCard(
      title: 'Bậc giảm giá',
      bottomFlush: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: colors.background,
              border: Border.symmetric(
                horizontal: BorderSide(color: colors.borderDefault),
              ),
            ),
            child: Row(
              children: [
                Expanded(child: Text('Bậc', style: headStyle)),
                Expanded(
                  child: Text('Mua từ',
                      textAlign: TextAlign.right, style: headStyle),
                ),
                Expanded(
                  child: Text('Giảm',
                      textAlign: TextAlign.right, style: headStyle),
                ),
              ],
            ),
          ),
          for (var i = 0; i < r.tiers.length; i++)
            Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                border: Border(
                  bottom: i == r.tiers.length - 1
                      ? BorderSide.none
                      : BorderSide(color: colors.borderDefault),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${i + 1}',
                      style: VTypography.monoNumeric.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w400, // t7.css:610
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${formatProgramQuantity(r.tiers[i].minQty)}$uom',
                      textAlign: TextAlign.right,
                      style: VTypography.monoNumeric.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w400, // t7.css:610
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${formatPercent(r.tiers[i].discountPercent)}%',
                      textAlign: TextAlign.right,
                      style: VTypography.monoNumeric.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w400, // t7.css:610
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      childVerticalBottom: 8,
      child: const SizedBox.shrink(),
    );
  }

  Widget _buildBxgyCard(BuildContext context, ProgramDetail d) {
    final colors = context.vColors;
    final r = d.row;
    final suffix = d.isLocked
        ? ' · đã có phiếu nhận gắn nên không sửa được'
        : '';
    return _ProgramDetailCard(
      title: 'Ưu đãi',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 8,
            children: [
              Text(
                'Mua ${formatProgramQuantity(r.buyQty ?? 0)} tặng ${formatProgramQuantity(r.freeQty ?? 0)}',
                style: VTypography.headingH1.copyWith(
                  fontSize: 32, // t7.css:1479
                  height: 38 / 32,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              if (r.commonUom != null && r.commonUom!.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    r.commonUom!.trim(),
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w400, // t7.css:1479
                      color: colors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${programKindLong(r.kind)} · áp trên từng phiếu nhận$suffix',
            style: VTypography.bodySmall.copyWith(
              fontSize: 13,
              height: 1.55,
              fontWeight: FontWeight.w400, // t7.css:1479
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgramDetailCard extends StatelessWidget {
  const _ProgramDetailCard({
    required this.title,
    required this.child,
    this.bottomFlush,
    this.childVerticalBottom = 18,
  });

  final String title;
  final Widget child;
  final Widget? bottomFlush;
  final double childVerticalBottom;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0), // t7.css:1478
            child: Text(
              title,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
          ),
          if (bottomFlush != null) ...[
            if (child is! SizedBox)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: child,
              )
            else
              SizedBox(height: childVerticalBottom),
            bottomFlush!,
          ] else
            Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, childVerticalBottom),
              child: child,
            ),
        ],
      ),
    );
  }
}

class _ReceiptTable extends StatelessWidget {
  const _ReceiptTable({
    required this.rows,
    required this.uom,
    required this.totalQty,
    required this.totalAmountVnd,
  });

  final List<ProgramReceiptRow> rows;
  final String uom;
  final num totalQty;
  final int totalAmountVnd;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final headStyle = VTypography.caption.copyWith(
      fontSize: 12,
      height: 18 / 12,
      fontWeight: FontWeight.w700,
      color: colors.textSecondary,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 20), // t7.css:1481
          decoration: BoxDecoration(
            color: colors.background,
            border: Border.symmetric(
              horizontal: BorderSide(color: colors.borderDefault),
            ),
          ),
          child: Row(
            children: [
              Expanded(child: Text('Ngày nhập', style: headStyle)),
              Expanded(
                child: Text('Số lượng',
                    textAlign: TextAlign.right, style: headStyle),
              ),
              Expanded(
                child: Text('Tiền mua',
                    textAlign: TextAlign.right, style: headStyle),
              ),
            ],
          ),
        ),
        for (final r in rows)
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: colors.borderDefault),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    r.dateText,
                    style: VTypography.monoNumeric.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w400, // t7.css:610
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    '${formatProgramQuantity(r.paidQty)}$uom',
                    textAlign: TextAlign.right,
                    style: VTypography.monoNumeric.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w400, // t7.css:610
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    vnd(r.amountVnd),
                    textAlign: TextAlign.right,
                    style: VTypography.monoNumeric.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w400, // t7.css:610
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          color: colors.background, // t7.css:1481
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Căn cứ chiết khấu',
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  '${formatProgramQuantity(totalQty)}$uom',
                  textAlign: TextAlign.right,
                  style: VTypography.monoNumeric.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  vnd(totalAmountVnd),
                  textAlign: TextAlign.right,
                  style: VTypography.monoNumeric.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailDl extends StatelessWidget {
  const _DetailDl({required this.rows});

  final List<(String, String, bool)> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Table(
      columnWidths: const {
        0: IntrinsicColumnWidth(),
        1: FlexColumnWidth(),
      },
      children: [
        for (var i = 0; i < rows.length; i++)
          TableRow(
            decoration: i < rows.length - 1
                ? BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: colors.borderDefault),
                    ),
                  )
                : null,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 9, 16, 9), // t7.css:1484
                child: Text(
                  rows[i].$1,
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 1.55,
                    fontWeight: FontWeight.w400, // t7.css:1430
                    color: colors.textSecondary,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Text(
                  rows[i].$2,
                  textAlign: TextAlign.left, // t7.css:1488
                  style: (rows[i].$3
                          ? VTypography.monoNumeric
                          : VTypography.bodySmall)
                      .copyWith(
                    fontSize: 13,
                    height: 1.55,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product, required this.onTap});

  final ProgramProduct product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), // t7.css:1485
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.borderDefault),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.name,
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 1.55,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    '${product.code} · ${product.baseUom}',
                    style: VTypography.caption.copyWith(
                      fontSize: 12,
                      height: 1.55,
                      fontWeight: FontWeight.w400, // t7.css:1485
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            VIcon(
              icon: VIcons.chevronRight,
              size: 18,
              color: colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailSkeletonCard extends StatelessWidget {
  const _DetailSkeletonCard({required this.bars, required this.heights});

  final List<double> bars;
  final List<double> heights;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < bars.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: bars[i],
                child: Container(
                  height: heights[i],
                  decoration: BoxDecoration(
                    color: colors.borderDefault,
                    borderRadius: BorderRadius.circular(
                      heights[i] > 50 ? 8 : (heights[i] == 10 ? 5 : 4),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
