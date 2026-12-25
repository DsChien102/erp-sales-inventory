import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart'
    show formatDateDdMmYyyy;
import 'package:erp/features/inventory/logic/supplier_program/program_detail_state.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_view.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_mobile_blocks.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_inset_group.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_more_menu.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/projected_cost_section.dart';
import 'package:flutter/material.dart';
import '../patterns/inventory_meta_text.dart';

/// P3 Chi tiết chương trình — iPhone (< 1024) (Q11 — `supplier.js:271-321`, `t7.css:2339-2385`).
class ProgramDetailNarrow extends StatelessWidget {
  const ProgramDetailNarrow({
    super.key,
    required this.state,
    required this.onBack,
    required this.onRetry,
    required this.onBackToList,
    required this.onEnd,
    required this.onEdit,
    required this.onRecordRebate,
    required this.onOpenSupplier,
    required this.onOpenProduct,
    this.projectedOverride,
    this.extraSections,
  });

  final ProgramDetailState state;
  final VoidCallback onBack;
  final VoidCallback onRetry;
  final VoidCallback onBackToList;
  final VoidCallback onEnd;
  final VoidCallback onEdit;
  final VoidCallback onRecordRebate;
  final ValueChanged<String> onOpenSupplier;
  final ValueChanged<ProgramProduct> onOpenProduct;
  final Widget? projectedOverride;
  final List<Widget>? extraSections;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final acts = programActions(state);

    Widget body;
    Widget? bottom;

    if (state.status == ProgramDetailStatus.loading) {
      body = const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: InventoryLoading(
          blocks: [
            InventorySkeletonBlock.card,
            InventorySkeletonBlock.row,
            InventorySkeletonBlock.row,
          ],
        ),
      );
    } else if (state.status == ProgramDetailStatus.notFound) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: InventoryEmpty(
            title: 'Không tìm thấy chương trình',
            description: '',
            actionLabel: 'Về danh sách',
            onAction: onBackToList,
          ),
        ),
      );
    } else if (state.status == ProgramDetailStatus.loadError ||
        state.data == null) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: InventoryEmpty(
            title: 'Không tải được chương trình',
            description: 'Kiểm tra kết nối rồi thử lại.',
            actionLabel: 'Thử lại',
            onAction: onRetry,
          ),
        ),
      );
    } else {
      body = _buildReadyBody(context, state.data!);
      if (acts.primary != null) {
        bottom = ReceiptBottomBar(
          children: [
            VButton(
              label: acts.primary!.label,
              fullWidth: true,
              onPressed: acts.primary == ProgramPrimary.recordRebate
                  ? onRecordRebate
                  : onEdit,
            ),
          ],
        );
      }
    }

    return Scaffold(
      backgroundColor: colors.background,
      appBar: VAppBar(
        title: 'Chương trình NCC',
        leading: IconButton(
          icon: VIcon(
            icon: VIcons.arrowLeft,
            size: 22,
            color: colors.textPrimary,
          ),
          tooltip: 'Quay lại',
          onPressed: onBack,
        ),
        actions: state.status == ProgramDetailStatus.ready && acts.canEnd
            ? [
                InventoryMoreMenu(
                  label: 'Kết thúc chương trình',
                  onSelected: onEnd,
                ),
              ]
            : const [],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: body),
          ?bottom,
        ],
      ),
    );
  }

  Widget _buildReadyBody(BuildContext context, ProgramDetail d) {
    final colors = context.vColors;
    final r = d.row;
    final uom = (r.commonUom != null && r.commonUom!.trim().isNotEmpty)
        ? ' ${r.commonUom!.trim()}'
        : '';
    final target = r.targetQty ?? 0;
    final pctInt = rebatePercentDone(d);
    final barFraction =
        target <= 0 ? 0.0 : (r.progressQty / target).clamp(0.0, 1.0).toDouble();
    final line = heroLine(d);
    final receipts = programReceiptRows(d.receipts);
    final infoRows = programInfoRows(d);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32), // t7.css:2340
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.actionError != null) ...[
            VBanner(
              tone: VComponentTone.danger,
              title: state.actionError!,
            ),
            const SizedBox(height: 12), // t7.css:2380
          ],
          // Hero card
          Container(
            padding: const EdgeInsets.all(16), // t7.css:2352
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.borderDefault),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start, // R4: cho meta xuống 2 dòng
                  children: [
                    VBadge(
                      label: programStatusLabel(r.status),
                      tone: programStatusTone(r.status),
                    ),
                    const SizedBox(width: 8), // t7.css:2353
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          programHeroWhen(d),
                          style: VTypography.caption.copyWith(
                            fontSize: 12, // t7.css:2353
                            height: 16 / 12,
                            fontWeight: FontWeight.w400, // t7.css:2353
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10), // t7.css:2354
                Text(
                  r.name,
                  style: VTypography.headingH2.copyWith(
                    fontSize: 20, // t7.css:2354
                    height: 26 / 20,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2), // t7.css:2355
                Text(
                  r.supplierName,
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w400, // t7.css:2355
                    color: colors.textSecondary,
                  ),
                ),
                if (r.kind == ProgramKind.volumeRebate) ...[
                  const SizedBox(height: 16), // t7.css:2356
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              formatProgramQuantity(r.progressQty),
                              style: VTypography.monoNumeric.copyWith(
                                fontSize: 32, // t7.css:2358
                                height: 36 / 32,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  '/ ${formatProgramQuantity(target)}$uom',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: VTypography.monoNumeric.copyWith(
                                    fontSize: 15, // t7.css:2359
                                    fontWeight: FontWeight.w400, // t7.css:2359
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '$pctInt%',
                          style: VTypography.bodyDefault.copyWith(
                            fontSize: 15, // t7.css:2360
                            fontWeight: FontWeight.w700,
                            color: colors.textBrand,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 10, // t7.css:2361
                    decoration: BoxDecoration(
                      color: VColors.neutral200,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    clipBehavior: Clip.antiAlias,
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: barFraction,
                      child: Container(
                        height: 10,
                        color: colors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8), // t7.css:2363
                  if (line.kind == ProgramHeroLineKind.active)
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: line.prefix),
                          TextSpan(
                            text: line.highlight,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                          ),
                          TextSpan(text: line.suffix),
                        ],
                      ),
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 18 / 13,
                        fontWeight: FontWeight.w400, // t7.css:2363
                        color: colors.textSecondary,
                      ),
                    )
                  else if (line.kind == ProgramHeroLineKind.reached)
                    Text(
                      line.text,
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 18 / 13,
                        fontWeight: FontWeight.w700,
                        color: colors.warning, // t7.css:2381
                      ),
                    )
                  else
                    Text(
                      line.text,
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 18 / 13,
                        fontWeight: FontWeight.w400, // t7.css:2363
                        color: colors.textSecondary,
                      ),
                    ),
                ] else ...[
                  const SizedBox(height: 12), // t7.css:2382
                  Text(
                    programSummary(r),
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 15, // t7.css:2382
                      height: 21 / 15,
                      fontWeight: FontWeight.w600,
                      color: colors.textBrand,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Giá vốn dự kiến (REBATE ACTIVE)
          if (r.kind == ProgramKind.volumeRebate &&
              r.status == ProgramStatus.active)
            projectedOverride ??
                ProjectedCostSection(
                  programId: r.id,
                  products: d.products,
                ),

          // Phiếu đã tính (REBATE)
          if (r.kind == ProgramKind.volumeRebate) ...[
            _SecTitle('Phiếu đã tính (${receipts.length})'),
            InventoryInsetGroup(
              rows: receipts.isEmpty
                  ? [
                      _KvRow(
                        label: 'Chưa có phiếu nhận',
                        value: '',
                        mono: false,
                      ),
                    ]
                  : [
                      for (final row in receipts)
                        _KvRow(
                          label: row.dateText,
                          labelMono: true,
                          value: receiptRowText(row, r.commonUom),
                          mono: true,
                        ),
                      _KvRow(
                        label: 'Căn cứ chiết khấu',
                        labelBold: true,
                        value: vnd(d.baseAmountVnd),
                        mono: true,
                      ),
                    ],
            ),
          ],

          // Chiết khấu đã ghi nhận
          if (r.status == ProgramStatus.recorded && d.rebate != null) ...[
            const _SecTitle('Chiết khấu đã ghi nhận'),
            InventoryInsetGroup(
              rows: [
                _KvRow(
                  label: 'Chứng từ',
                  value:
                      '${d.rebate!.documentNo} · ${formatDateDdMmYyyy(d.rebate!.documentDate)}',
                  mono: true,
                ),
                _KvRow(
                  label: 'Số tiền',
                  value: vnd(d.rebate!.rebateAmountVnd ?? 0),
                  mono: true,
                ),
                _KvRow(
                  label: 'Giảm giá trị tồn',
                  value: vnd(d.rebate!.inventoryPartVnd ?? 0),
                  mono: true,
                ),
                _KvRow(
                  label: 'Giảm giá vốn hàng đã bán',
                  value: vnd(d.rebate!.cogsPartVnd ?? 0),
                  mono: true,
                ),
                _KvRow(
                  label: 'Ghi nhận lúc',
                  value: formatDateTimeDdMmYyyyHm(d.rebate!.recordedAt),
                  mono: true,
                ),
              ],
            ),
          ],

          // Bậc giảm giá
          if (r.kind == ProgramKind.tierDiscount) ...[
            const _SecTitle('Bậc giảm giá'),
            InventoryInsetGroup(
              rows: [
                for (final t in r.tiers)
                  _KvRow(
                    label: 'Từ ${formatProgramQuantity(t.minQty)}$uom',
                    value: '${formatPercent(t.discountPercent)}%',
                    mono: true,
                  ),
              ],
            ),
          ],

          // Thông tin
          const _SecTitle('Thông tin'),
          InventoryInsetGroup(
            rows: [
              for (var i = 0; i < infoRows.length; i++)
                _KvRow(
                  label: infoRows[i].$1,
                  value: infoRows[i].$2,
                  mono: infoRows[i].$3,
                  onTap: i == 0 ? () => onOpenSupplier(r.supplierId) : null,
                ),
            ],
          ),

          // Sản phẩm áp dụng
          _SecTitle('Sản phẩm áp dụng (${d.products.length})'),
          InventoryInsetGroup(
            rows: [
              for (final p in d.products)
                InkWell(
                  onTap: () => onOpenProduct(p),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                p.name,
                                style: VTypography.bodyDefault.copyWith(
                                  fontSize: 15, // t7.css:2350
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                joinMeta([p.code, p.baseUom]),
                                style: VTypography.monoNumeric.copyWith(
                                  fontSize: 12, // t7.css:2351
                                  fontWeight: FontWeight.w400, // t7.css:2351
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        VIcon(
                          icon: VIcons.chevronRight,
                          size: 18,
                          color: colors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),

          ...?extraSections,
        ],
      ),
    );
  }
}

class _SecTitle extends StatelessWidget {
  const _SecTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 8), // t7.css:2343
        child: Text(
          text,
          style: VTypography.caption.copyWith(
            fontSize: 12,
            height: 16 / 12,
            fontWeight: FontWeight.w700,
            color: context.vColors.textSecondary,
          ),
        ),
      );
}

class _KvRow extends StatelessWidget {
  const _KvRow({
    required this.label,
    required this.value,
    required this.mono,
    this.labelMono = false,
    this.labelBold = false,
    this.onTap,
  });

  final String label;
  final String value;
  final bool mono;
  final bool labelMono;
  final bool labelBold;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final child = Container(
      constraints: const BoxConstraints(minHeight: 44), // t7.css:2345
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
      child: Row(
        children: [
          Text(
            label,
            style: (labelMono ? VTypography.monoNumeric : VTypography.bodySmall)
                .copyWith(
              fontSize: 13,
              fontWeight: labelBold ? FontWeight.w700 : FontWeight.w400,
              color: labelBold ? colors.textPrimary : colors.textSecondary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: (mono ? VTypography.monoNumeric : VTypography.bodyDefault)
                  .copyWith(
                fontSize: 14, // t7.css:2347
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 8),
            VIcon(
              icon: VIcons.chevronRight,
              size: 18,
              color: colors.textMuted,
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return child;
    return InkWell(onTap: onTap, child: child);
  }
}
