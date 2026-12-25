import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/stock/stock_detail_state.dart';
import 'package:erp/features/inventory/logic/stock/stock_detail_view.dart';
import 'package:erp/features/inventory/logic/stock/stock_indicator_rules.dart';
import 'package:erp/features/inventory/logic/stock/stock_list_view.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/presentation/stock/stock_meter_bar.dart';
import 'package:flutter/material.dart';
import '../patterns/inventory_meta_text.dart';

/// Trang Chi tiết tồn iPhone (`< 1024`) — Q11, Q13, Q14 (`stock.js:211-256`, `t7.css:1633-1665`).
class StockDetailNarrow extends StatelessWidget {
  const StockDetailNarrow({
    super.key,
    required this.state,
    this.initialName,
    this.initialSubtitle,
    required this.onBack,
    required this.onRetry,
    required this.onRefresh,
    required this.onEditThreshold,
    required this.onAdjustExpired,
    required this.onTapLot,
    required this.onOpenCostVersions,
    required this.onCompareSuppliers,
    required this.onOpenProvenance,
  });

  final StockDetailState state;
  final String? initialName;
  final String? initialSubtitle;
  final VoidCallback onBack;
  final VoidCallback onRetry;
  final VoidCallback onRefresh;
  final VoidCallback onEditThreshold;
  final VoidCallback onAdjustExpired;
  final ValueChanged<StockLot> onTapLot;
  final VoidCallback onOpenCostVersions;
  final VoidCallback onCompareSuppliers;
  final VoidCallback onOpenProvenance;

  @override
  Widget build(BuildContext context) {
    final detail = state.data;
    final colors = context.vColors;
    final title = detail?.name ?? initialName ?? 'Chi tiết tồn kho';
    final subtitle = detail != null
        ? joinMeta([detail.code, '${detail.uom}${detail.isLotTracked ? ' · theo lô' : ''}'])
        : initialSubtitle;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: VAppBar(
        title: title,
        subtitle: subtitle,
        showBackButton: true,
        leading: IconButton(
          icon: const VIcon(icon: VIcons.arrowLeft),
          tooltip: 'Quay lại',
          onPressed: onBack,
        ),
      ),
      body: Builder(
        builder: (context) {
          if (state.status == StockDetailStatus.loading && detail == null) {
            return const Padding(
              padding: EdgeInsets.all(VSpacing.space4),
              child: InventoryLoading(
                blocks: [
                  InventorySkeletonBlock.card,
                  InventorySkeletonBlock.row,
                  InventorySkeletonBlock.row,
                  InventorySkeletonBlock.row,
                ],
              ),
            );
          }

          if ((state.status == StockDetailStatus.loadError ||
                  state.status == StockDetailStatus.denied) &&
              detail == null) {
            return Center(
              child: InventoryEmpty(
                title: 'Không thể tải chi tiết tồn kho',
                description: state.error?.userMessage() ??
                    'Đã có lỗi xảy ra khi tải dữ liệu.',
                actionLabel: 'Thử lại',
                onAction: onRetry,
              ),
            );
          }

          if (detail == null) return const SizedBox.shrink();

          final sortedLots = sortStockLots(detail.lots);
          final expiredLots = sortedLots.where((l) => l.isExpired).toList();
          final cost = detail.cost;

          return ListView(
            padding: const EdgeInsets.only(bottom: 32), // t7.css:1633
            children: [
              _HeroSection(
                detail: detail,
                onEditThreshold: onEditThreshold,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16), // t7.css:1633
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (state.stale) ...[
                      const SizedBox(height: 16), // t7.css:1644
                      InventoryStale(
                        title: 'Dữ liệu có thể đã cũ',
                        description:
                            'Dữ liệu đến ${formatStockAsOfDot(detail.asOf)}. Hãy làm mới trước khi sử dụng.',
                        actionLabel: 'Làm mới',
                        onAction: onRefresh,
                      ),
                    ],
                    if (expiredLots.isNotEmpty) ...[
                      const SizedBox(height: 16), // t7.css:1644
                      VBanner(
                        tone: VComponentTone.danger,
                        title: 'Có lô hết hạn',
                        description:
                            'Lô ${expiredLots.map((l) => l.code).join(' · ')} · ${formatStockQuantity(detail.expiredQuantity, detail.uom)} không đủ điều kiện bán.',
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: VButton(
                          label: 'Điều chỉnh lô hết hạn',
                          variant: VButtonVariant.secondary,
                          onPressed: onAdjustExpired,
                        ),
                      ),
                    ],
                    if (detail.isLotTracked) ...[
                      _SectionHeader(
                        title: 'Lô và hạn dùng',
                        trailing: '${sortedLots.length} lô',
                      ),
                      _GroupCard(
                        children: [
                          for (final lot in sortedLots)
                            _LotRow(
                              lot: lot,
                              uom: detail.uom,
                              onTap: () => onTapLot(lot),
                            ),
                        ],
                      ),
                    ],
                    if (cost != null) ...[
                      const _SectionHeader(title: 'Giá vốn'),
                      _CostGroup(
                        cost: cost,
                        uom: detail.uom,
                        onOpenVersions: onOpenCostVersions,
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 8, 4, 0), // t7.css:1665
                        child: Text(
                          'Phương pháp: ${cost.method == CostMethod.periodic ? 'Bình quân cuối kỳ' : 'Bình quân liên hoàn'}.${cost.officialUnitCost == null ? ' Xuất kho đang dùng giá tạm (bình quân liên hoàn).' : ''}',
                          style: VTypography.caption.copyWith(
                            fontSize: 12, // t7.css:1665
                            height: 16 / 12, // t7.css:1665
                            fontWeight: FontWeight.w400, // t7.css:1665
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20), // t7.css:1648
                    _GroupCard(
                      children: [
                        _LinkRow(
                          icon: VIcons.coins,
                          title: 'So sánh nhà cung cấp',
                          subtitle: 'Giá gốc và ưu đãi theo từng nhà cung cấp',
                          onTap: onCompareSuppliers,
                        ),
                        _LinkRow(
                          icon: VIcons.history,
                          title: 'Nguồn và thời điểm cập nhật',
                          subtitle: 'Xem nguồn số liệu và lịch sử',
                          onTap: onOpenProvenance,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.detail,
    required this.onEditThreshold,
  });

  final StockDetail detail;
  final VoidCallback onEditThreshold;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final issue = primaryIndicator(detail.indicators);
    final issueTone = issue?.tone;
    final isZero = detail.available == 0;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14), // t7.css:1634
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 22), // t7.css:1636
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6, // t7.css:1636
                        runSpacing: 4,
                        children: [
                          Text(
                            'Khả dụng',
                            style: VTypography.caption.copyWith(
                              fontSize: 12, // t7.css:1636
                              height: 16 / 12,
                              fontWeight: FontWeight.w600,
                              color: colors.textSecondary,
                            ),
                          ),
                          if (issue != null && issueTone != null)
                            _SmallToneBadge(
                              label: issue.label,
                              tone: issueTone,
                            ),
                        ],
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          formatQuantity(detail.available.toDouble()),
                          style: TextStyle(
                            fontFamily: VTypography.monoFontFamily,
                            fontSize: 30, // t7.css:1637
                            height: 36 / 30,
                            fontWeight: FontWeight.w700,
                            color: isZero ? colors.danger : colors.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(width: 4), // t7.css:1637
                        Text(
                          detail.uom,
                          style: VTypography.bodyDefault.copyWith(
                            fontSize: 14, // t7.css:1640
                            fontWeight: FontWeight.w500,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12), // t7.css:1635
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 22), // t7.css:1636
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Tồn vật lý',
                          style: VTypography.caption.copyWith(
                            fontSize: 12, // t7.css:1636
                            height: 16 / 12,
                            fontWeight: FontWeight.w600,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10), // t7.css:1639
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            formatQuantity(detail.physical.toDouble()),
                            style: TextStyle(
                              fontFamily: VTypography.monoFontFamily,
                              fontSize: 20, // t7.css:1639
                              height: 26 / 20,
                              fontWeight: FontWeight.w600,
                              color: colors.textSecondary,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(width: 4), // t7.css:1637
                          Text(
                            detail.uom,
                            style: VTypography.bodyDefault.copyWith(
                              fontSize: 14, // t7.css:1640
                              fontWeight: FontWeight.w500,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10), // t7.css:1634
          StockMeterBar(
            view: stockMeterFor(
              available: detail.available,
              threshold: detail.threshold,
              target: detail.target,
            ),
            uom: detail.uom,
          ),
          if (detail.expiredQuantity > 0) ...[
            const SizedBox(height: 10), // t7.css:1634
            Text(
              'Không đủ điều kiện bán: Hết hạn ${formatStockQuantity(detail.expiredQuantity, detail.uom)}',
              style: VTypography.bodySmall.copyWith(
                fontSize: 13, // t7.css:1641
                height: 18 / 13,
                fontWeight: FontWeight.w600,
                color: colors.danger,
              ),
            ),
          ],
          const SizedBox(height: 10), // t7.css:1634
          Container(
            padding: const EdgeInsets.only(top: 10), // t7.css:1642
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.borderDefault)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    '${detail.warehouseName} · Dữ liệu đến ${formatStockContextAsOf(detail.asOf)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.caption.copyWith(
                      fontSize: 12, // t7.css:1642
                      height: 16 / 12,
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  key: const Key('stock_detail_threshold'),
                  borderRadius: BorderRadius.circular(6),
                  onTap: onEditThreshold,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      detail.threshold == null ? 'Đặt ngưỡng' : 'Sửa ngưỡng',
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13, // t7.css:477
                        height: 20 / 13,
                        fontWeight: FontWeight.w600,
                        color: colors.textBrand,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallToneBadge extends StatelessWidget {
  const _SmallToneBadge({required this.label, required this.tone});

  final String label;
  final VComponentTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final (bg, fg) = switch (tone) {
      VComponentTone.danger => (colors.dangerBg, colors.danger),
      VComponentTone.warning => (colors.warningBg, colors.warning),
      VComponentTone.success => (colors.successBg, colors.success),
      VComponentTone.info => (colors.infoBg, colors.info),
      VComponentTone.primary => (colors.surfaceBrand, colors.textBrand),
      VComponentTone.neutral => (VColors.neutral200, colors.textSecondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), // t7.css:122
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999), // t7.css:121
      ),
      child: Text(
        label,
        style: VTypography.caption.copyWith(
          fontSize: 12, // t7.css:122
          height: 18 / 12,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8), // t7.css:1645
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: VTypography.bodySmall.copyWith(
              fontSize: 13, // t7.css:1645
              height: 18 / 13,
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: VTypography.bodySmall.copyWith(
                fontSize: 13, // t7.css:1646
                height: 18 / 13,
                fontWeight: FontWeight.w500,
                color: colors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12), // t7.css:1647
        border: Border.all(color: colors.borderDefault),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Material(
          color: colors.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  Padding(
                    padding: const EdgeInsets.only(left: 16), // t7.css:1654
                    child: Divider(height: 1, thickness: 1, color: colors.borderDefault),
                  ),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LotRow extends StatelessWidget {
  const _LotRow({
    required this.lot,
    required this.uom,
    required this.onTap,
  });

  final StockLot lot;
  final String uom;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final status = lot.isExpired
        ? (colors.danger, 'Hết hạn')
        : lot.isNearExpiry
            ? (colors.warning, 'Cận hạn · còn ${lot.daysToExpiry ?? 0} ngày')
            : null;

    return InkWell(
      key: Key('stock_lot_${lot.lotId}'),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48), // t7.css:1649
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10), // t7.css:1649
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Lô ${lot.code}',
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 15, // t7.css:1656
                        height: 20 / 15,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2), // t7.css:1655
                    Text(
                      'HSD ${lot.expiry?.format() ?? '—'}',
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13, // t7.css:1657
                        height: 18 / 13,
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                    if (status != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        status.$2,
                        style: VTypography.caption.copyWith(
                          fontSize: 12, // t7.css:1659
                          height: 16 / 12,
                          fontWeight: FontWeight.w600, // t7.css:1660-1661
                          color: status.$1,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12), // t7.css:1649
              Text(
                formatStockQuantity(lot.physical, uom),
                style: TextStyle(
                  fontFamily: VTypography.monoFontFamily,
                  fontSize: 15, // t7.css:1662
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 12), // t7.css:1649
              const VIcon(
                icon: VIcons.chevronRight,
                size: 18, // t7.css:1663
                color: VColors.neutral400, // tokens.css:79 icon-muted
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CostGroup extends StatelessWidget {
  const _CostGroup({
    required this.cost,
    required this.uom,
    required this.onOpenVersions,
  });

  final StockCost cost;
  final String uom;
  final VoidCallback onOpenVersions;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final official = cost.officialUnitCost == null
        ? null
        : '${MoneyFormatter.formatMinor(cost.officialUnitCost!.round())}/$uom';
    final moving = cost.movingAvgCost == null
        ? '—'
        : '${MoneyFormatter.formatMinor(cost.movingAvgCost!.round())}/$uom';

    return _GroupCard(
      children: [
        _KvRow(
          label: 'Giá vốn chính thức',
          value: official ?? 'Chưa công bố',
          mono: official != null,
          muted: official == null,
        ),
        _KvRow(
          label: 'Bình quân liên hoàn',
          value: moving,
          mono: cost.movingAvgCost != null,
        ),
        _KvRow(
          label: 'Giá trị tồn (sổ)',
          value: MoneyFormatter.formatMinor(cost.ledgerValueVnd),
          mono: true,
        ),
        InkWell(
          key: const Key('stock_detail_cost_versions'),
          onTap: onOpenVersions,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48), // t7.css:1649
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 10), // t7.css:1649
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Lịch sử giá vốn',
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 15, // t7.css:1656
                        height: 20 / 15,
                        fontWeight: FontWeight.w600,
                        color: colors.textBrand,
                      ),
                    ),
                  ),
                  const VIcon(
                    icon: VIcons.chevronRight,
                    size: 18, // t7.css:1663
                    color: VColors.neutral400, // tokens.css:79 icon-muted
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _KvRow extends StatelessWidget {
  const _KvRow({
    required this.label,
    required this.value,
    this.mono = false,
    this.muted = false,
  });

  final String label;
  final String value;
  final bool mono;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48), // t7.css:1649
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10), // t7.css:1650
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 14, // t7.css:1650
                  fontWeight: FontWeight.w400,
                  color: colors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              value,
              style: (mono
                      ? const TextStyle(fontFamily: VTypography.monoFontFamily)
                      : VTypography.bodyDefault)
                  .copyWith(
                fontSize: 14, // t7.css:1650
                fontWeight: FontWeight.w600,
                color: muted ? colors.textMuted : colors.textPrimary,
                fontFeatures: mono
                    ? const [FontFeature.tabularFigures()]
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final VIcons icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48), // t7.css:1649
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10), // t7.css:1649
          child: Row(
            children: [
              Container(
                width: 32, // t7.css:1664
                height: 32,
                decoration: BoxDecoration(
                  color: colors.surfaceBrand,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: VIcon(icon: icon, size: 18, color: colors.primary),
              ),
              const SizedBox(width: 12), // t7.css:1649
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 15, // t7.css:1656
                        height: 20 / 15,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2), // t7.css:1655
                    Text(
                      subtitle,
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13, // t7.css:1657
                        height: 18 / 13,
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12), // t7.css:1649
              const VIcon(
                icon: VIcons.chevronRight,
                size: 18, // t7.css:1663
                color: VColors.neutral400, // tokens.css:79 icon-muted
              ),
            ],
          ),
        ),
      ),
    );
  }
}
