import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/stock/stock_detail_state.dart';
import 'package:erp/features/inventory/logic/stock/stock_detail_view.dart';
import 'package:erp/features/inventory/logic/stock/stock_indicator_rules.dart';
import 'package:flutter/material.dart';
import '../patterns/inventory_meta_text.dart';

/// Nội dung hộp 900 Chi tiết tồn (và chế độ So sánh NCC) trên web (`>= 1024`) — Q5–Q10 (`stock-detail-web.js`, `t7.css:648-687`).
class StockDetailWide extends StatelessWidget {
  const StockDetailWide({
    super.key,
    required this.state,
    required this.view,
    this.initialName,
    this.initialSubtitle,
    required this.onViewChanged,
    required this.onClose,
    required this.onRetry,
    required this.onRefresh,
    required this.onEditThreshold,
    required this.onAdjustExpired,
    required this.onAdjustLot,
    required this.onOpenCostVersions,
    required this.onOpenStockCard,
    this.suppliersBuilder,
  });

  final StockDetailState state;
  final StockDetailView view;
  final String? initialName;
  final String? initialSubtitle;
  final ValueChanged<StockDetailView> onViewChanged;
  final VoidCallback onClose;
  final VoidCallback onRetry;
  final VoidCallback onRefresh;
  final VoidCallback onEditThreshold;
  final VoidCallback onAdjustExpired;
  final ValueChanged<StockLot> onAdjustLot;
  final VoidCallback onOpenCostVersions;
  final VoidCallback onOpenStockCard;
  final WidgetBuilder? suppliersBuilder;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final detail = state.data;
    final isSuppliers = view == StockDetailView.suppliers && detail != null;

    final title = isSuppliers
        ? 'So sánh nhà cung cấp'
        : (detail?.name ?? initialName ?? 'Chi tiết tồn kho');
    final subtitle = isSuppliers
        ? joinMeta([detail.name, detail.code, 'giá theo ${detail.uom}'])
        : (detail != null
            ? joinMeta([detail.code, '${detail.uom}${detail.isLotTracked ? ' · theo lô' : ''}'])
            : (initialSubtitle ?? ''));

    return ColoredBox(
      color: colors.background, // t7.css:672
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DialogHeader(
            showBack: isSuppliers,
            title: title,
            subtitle: subtitle,
            onBack: () => onViewChanged(StockDetailView.detail),
            onClose: onClose,
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20), // t7.css:675
              child: isSuppliers
                  ? (suppliersBuilder?.call(context) ??
                      const Center(child: Text('Đang tải so sánh…')))
                  : _buildBody(context),
            ),
          ),
          if (detail != null)
            _DialogFooter(
              isSuppliers: isSuppliers,
              hasCost: detail.cost != null,
              onOpenCostVersions: onOpenCostVersions,
              onCompareSuppliers: () => onViewChanged(StockDetailView.suppliers),
              onOpenStockCard: onOpenStockCard,
              onClose: onClose,
            ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final detail = state.data;
    if (state.status == StockDetailStatus.loading && detail == null) {
      return const _LoadingSkeleton();
    }
    if ((state.status == StockDetailStatus.loadError ||
            state.status == StockDetailStatus.denied) &&
        detail == null) {
      return _ErrorCenter(
        message: state.error?.userMessage() ??
            'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.',
        onRetry: onRetry,
      );
    }
    if (detail == null) return const SizedBox.shrink();

    final colors = context.vColors;
    final cost = detail.cost;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.stale) ...[
          _StaleStrip(
            asOf: detail.asOf,
            onRefresh: onRefresh,
          ),
          const SizedBox(height: 16), // t7.css:675
        ],
        _StatsRow(
          detail: detail,
          onEditThreshold: onEditThreshold,
        ),
        if (detail.expiredQuantity > 0) ...[
          const SizedBox(height: 16),
          _ExpiredAlertStrip(
            expiredQtyText: formatStockQuantity(detail.expiredQuantity, detail.uom),
            onAdjustExpired: onAdjustExpired,
          ),
        ],
        const SizedBox(height: 20), // 16 + margin-top 4 (t7.css:676)
        Text(
          'LÔ VÀ HẠN DÙNG',
          style: VTypography.caption.copyWith(
            fontSize: 12, // t7.css:676
            height: 18 / 12,
            fontWeight: FontWeight.w700,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 8), // t7.css:676 (-8 + 16 = 8)
        if (!detail.isLotTracked)
          Text(
            'Sản phẩm không quản lý theo lô.',
            style: VTypography.bodySmall.copyWith(
              fontSize: 13, // t7.css:670
              height: 20 / 13,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          )
        else
          _LotsTable(
            lots: webSortLots(detail.lots),
            uom: detail.uom,
            onAdjustLot: onAdjustLot,
          ),
        const SizedBox(height: 16), // t7.css:675
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (cost != null) ...[
                Expanded(child: _CostCard(cost: cost, uom: detail.uom)),
                const SizedBox(width: 16), // t7.css:680
              ],
              Expanded(child: _SourceCard(detail: detail)),
            ],
          ),
        ),
      ],
    );
  }
}

class _DialogHeader extends StatelessWidget {
  const _DialogHeader({
    required this.showBack,
    required this.title,
    required this.subtitle,
    required this.onBack,
    required this.onClose,
  });

  final bool showBack;
  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16), // t7.css:674
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showBack)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4), // t7.css:1149
                    child: Transform.translate(
                      offset: const Offset(-4, 0), // t7.css:1149
                      child: InkWell(
                        key: const Key('stock_detail_back_to_detail'),
                        borderRadius: BorderRadius.circular(6),
                        onTap: onBack,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              VIcon(icon: VIcons.chevronLeft, size: 18, color: colors.textBrand),
                              const SizedBox(width: 2),
                              Text(
                                'Chi tiết tồn',
                                style: VTypography.bodySmall.copyWith(
                                  fontSize: 13, // t7.css:1149
                                  height: 20 / 13,
                                  fontWeight: FontWeight.w600,
                                  color: colors.textBrand,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                Text(
                  title,
                  style: VTypography.headingH2.copyWith(
                    fontSize: 22, // t7.css:649
                    height: 30 / 22,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 14, // t7.css:650
                      height: 20 / 14,
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12), // t7.css:674
          SizedBox(
            width: 40,
            height: 40,
            child: IconButton(
              key: const Key('stock_detail_close'),
              tooltip: 'Đóng',
              onPressed: onClose,
              icon: VIcon(icon: VIcons.close, size: 20, color: colors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogFooter extends StatelessWidget {
  const _DialogFooter({
    required this.isSuppliers,
    required this.hasCost,
    required this.onOpenCostVersions,
    required this.onCompareSuppliers,
    required this.onOpenStockCard,
    required this.onClose,
  });

  final bool isSuppliers;
  final bool hasCost;
  final VoidCallback onOpenCostVersions;
  final VoidCallback onCompareSuppliers;
  final VoidCallback onOpenStockCard;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14), // t7.css:683
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: isSuppliers
            ? [
                const Spacer(),
                VButton(
                  label: 'Đóng',
                  variant: VButtonVariant.secondary,
                  onPressed: onClose,
                ),
              ]
            : [
                if (hasCost)
                  VButton(
                    label: 'Lịch sử giá vốn',
                    variant: VButtonVariant.tertiary,
                    onPressed: onOpenCostVersions,
                  ),
                const Spacer(),
                VButton(
                  label: 'So sánh nhà cung cấp',
                  variant: VButtonVariant.secondary,
                  onPressed: onCompareSuppliers,
                ),
                const SizedBox(width: 8), // t7.css:683
                VButton(
                  label: 'Xem thẻ kho',
                  variant: VButtonVariant.secondary,
                  onPressed: onOpenStockCard,
                ),
              ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({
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
    final thresholdText = detail.threshold == null
        ? '—'
        : '${formatQuantity(detail.threshold!.toDouble())} / ${formatQuantity((detail.target ?? detail.threshold!).toDouble())}';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 13, // t7.css:651 1.3fr
            child: _StatCard(
              children: [
                _statLabel(colors, 'Khả dụng'),
                Text(
                  formatStockQuantity(detail.available, detail.uom),
                  style: TextStyle(
                    fontFamily: VTypography.monoFontFamily,
                    fontSize: 24, // t7.css:655
                    height: 32 / 24,
                    fontWeight: FontWeight.w700,
                    color: detail.available == 0 ? colors.danger : colors.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (issue != null && issueTone != null)
                  _WebPill(label: issue.label, tone: issueTone),
              ],
            ),
          ),
          const SizedBox(width: 12), // t7.css:651
          Expanded(
            flex: 10, // t7.css:651 1fr
            child: _StatCard(
              children: [
                _statLabel(colors, 'Tồn vật lý'),
                Text(
                  formatStockQuantity(detail.physical, detail.uom),
                  style: TextStyle(
                    fontFamily: VTypography.monoFontFamily,
                    fontSize: 18, // t7.css:654
                    height: 26 / 18,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (detail.expiredQuantity > 0)
                  Text(
                    '${formatStockQuantity(detail.expiredQuantity, detail.uom)} hết hạn, không bán được',
                    style: VTypography.caption.copyWith(
                      fontSize: 12, // t7.css:657
                      height: 16 / 12,
                      fontWeight: FontWeight.w400,
                      color: colors.danger,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12), // t7.css:651
          Expanded(
            flex: 10, // t7.css:651 1fr
            child: _StatCard(
              children: [
                _statLabel(colors, 'Ngưỡng / mục tiêu'),
                Text(
                  thresholdText,
                  style: TextStyle(
                    fontFamily: VTypography.monoFontFamily,
                    fontSize: 18, // t7.css:654
                    height: 26 / 18,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                InkWell(
                  key: const Key('stock_detail_threshold'),
                  borderRadius: BorderRadius.circular(4),
                  onTap: onEditThreshold,
                  child: Text(
                    detail.threshold == null ? 'Đặt ngưỡng' : 'Sửa ngưỡng',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13, // t7.css:544
                      height: 20 / 13,
                      fontWeight: FontWeight.w600,
                      color: colors.textBrand,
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

  Widget _statLabel(VColorScheme colors, String text) {
    return Text(
      text,
      style: VTypography.bodySmall.copyWith(
        fontSize: 13, // t7.css:653
        height: 20 / 13,
        fontWeight: FontWeight.w400,
        color: colors.textSecondary,
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), // t7.css:652
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12), // t7.css:652
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 4), // t7.css:652
            children[i],
          ],
        ],
      ),
    );
  }
}

class _WebPill extends StatelessWidget {
  const _WebPill({required this.label, required this.tone});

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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), // t7.css:548
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: VTypography.caption.copyWith(
          fontSize: 12, // t7.css:548
          height: 18 / 12,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

class _StaleStrip extends StatelessWidget {
  const _StaleStrip({required this.asOf, required this.onRefresh});

  final DateTime asOf;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 12, 10), // t7.css:633
      decoration: BoxDecoration(
        color: colors.warningBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.warning),
      ),
      child: Row(
        children: [
          VIcon(icon: VIcons.warning, size: 18, color: colors.warning),
          const SizedBox(width: 10), // t7.css:633
          Expanded(
            child: Text.rich(
              TextSpan(
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 14, // t7.css:633
                  height: 20 / 14,
                  fontWeight: FontWeight.w400,
                  color: colors.textPrimary,
                ),
                children: [
                  const TextSpan(
                    text: 'Dữ liệu có thể đã cũ.',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text:
                        ' Dữ liệu đến ${formatStockAsOfDot(asOf)}. Hãy làm mới trước khi sử dụng.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          VButton(
            label: 'Làm mới',
            variant: VButtonVariant.secondary,
            size: VButtonSize.small,
            onPressed: onRefresh,
          ),
        ],
      ),
    );
  }
}

class _ExpiredAlertStrip extends StatelessWidget {
  const _ExpiredAlertStrip({
    required this.expiredQtyText,
    required this.onAdjustExpired,
  });

  final String expiredQtyText;
  final VoidCallback onAdjustExpired;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 12, 10), // t7.css:658
      decoration: BoxDecoration(
        color: colors.dangerBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.danger),
      ),
      child: Row(
        children: [
          VIcon(icon: VIcons.error, size: 18, color: colors.danger),
          const SizedBox(width: 10), // t7.css:658
          Expanded(
            child: Text.rich(
              TextSpan(
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 14, // t7.css:658
                  height: 20 / 14,
                  fontWeight: FontWeight.w400,
                  color: colors.textPrimary,
                ),
                children: [
                  const TextSpan(
                    text: 'Có lô hết hạn.',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: ' $expiredQtyText không đủ điều kiện bán.'),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          VButton(
            label: 'Điều chỉnh lô hết hạn',
            variant: VButtonVariant.secondary,
            size: VButtonSize.small,
            onPressed: onAdjustExpired,
          ),
        ],
      ),
    );
  }
}

class _LotsTable extends StatelessWidget {
  const _LotsTable({
    required this.lots,
    required this.uom,
    required this.onAdjustLot,
  });

  final List<StockLot> lots;
  final String uom;
  final ValueChanged<StockLot> onAdjustLot;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final headerStyle = VTypography.caption.copyWith(
      fontSize: 12, // t7.css:609
      height: 18 / 12,
      fontWeight: FontWeight.w700,
      color: colors.textSecondary,
    );

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12), // t7.css:677
        border: Border.all(color: colors.borderDefault),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Material(
          color: colors.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 40, // t7.css:609
                decoration: BoxDecoration(
                  color: colors.background,
                  border: Border(bottom: BorderSide(color: colors.borderDefault)),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 174,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('Lô', style: headerStyle),
                      ),
                    ),
                    SizedBox(
                      width: 186,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('HSD', style: headerStyle),
                      ),
                    ),
                    SizedBox(
                      width: 112,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('Tồn', textAlign: TextAlign.right, style: headerStyle),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('Tình trạng', style: headerStyle),
                      ),
                    ),
                    const SizedBox(width: 120),
                  ],
                ),
              ),
              for (var i = 0; i < lots.length; i++)
                _LotTableRow(
                  lot: lots[i],
                  uom: uom,
                  showBottomBorder: i < lots.length - 1,
                  onAdjust: () => onAdjustLot(lots[i]),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LotTableRow extends StatelessWidget {
  const _LotTableRow({
    required this.lot,
    required this.uom,
    required this.showBottomBorder,
    required this.onAdjust,
  });

  final StockLot lot;
  final String uom;
  final bool showBottomBorder;
  final VoidCallback onAdjust;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hsdColor = lot.isExpired
        ? colors.danger
        : lot.isNearExpiry
            ? colors.warning
            : colors.textPrimary;

    return Container(
      height: 48, // t7.css:662
      decoration: showBottomBorder
          ? BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.borderDefault)),
            )
          : null,
      child: Row(
        children: [
          SizedBox(
            width: 174,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'Lô ${lot.code}',
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 14, // t7.css:663
                  height: 20 / 14,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 186,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                lot.expiry?.format() ?? '—',
                style: TextStyle(
                  fontFamily: VTypography.monoFontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: hsdColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          SizedBox(
            width: 112,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                formatStockQuantity(lot.physical, uom),
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontFamily: VTypography.monoFontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: colors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: lot.isExpired
                    ? const _WebPill(label: 'Hết hạn', tone: VComponentTone.danger)
                    : lot.isNearExpiry
                        ? _WebPill(
                            label: 'Cận hạn · còn ${lot.daysToExpiry ?? 0} ngày',
                            tone: VComponentTone.warning,
                          )
                        : Text(
                            '—',
                            style: VTypography.bodyDefault.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: colors.textMuted,
                            ),
                          ),
              ),
            ),
          ),
          SizedBox(
            width: 120,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: lot.isExpired
                  ? Align(
                      alignment: Alignment.centerRight,
                      child: VButton(
                        label: 'Điều chỉnh',
                        variant: VButtonVariant.secondary,
                        size: VButtonSize.small,
                        onPressed: onAdjust,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}

class _CostCard extends StatelessWidget {
  const _CostCard({required this.cost, required this.uom});

  final StockCost cost;
  final String uom;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final official = cost.officialUnitCost == null
        ? null
        : '${MoneyFormatter.formatMinor(cost.officialUnitCost!.round())}/$uom';
    final moving = cost.movingAvgCost == null
        ? '—'
        : '${MoneyFormatter.formatMinor(cost.movingAvgCost!.round())}/$uom';
    final methodLabel = cost.method == CostMethod.periodic
        ? 'Bình quân cuối kỳ'
        : 'Bình quân liên hoàn';

    return Container(
      padding: const EdgeInsets.all(16), // t7.css:681
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'GIÁ VỐN',
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:676
              height: 18 / 12,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 12), // t7.css:681
          _WebKvRow(
            label: 'Giá vốn chính thức',
            value: official ?? 'Chưa công bố',
            mono: official != null,
            muted: official == null,
          ),
          const SizedBox(height: 8), // t7.css:666
          _WebKvRow(
            label: 'Bình quân liên hoàn',
            value: moving,
            mono: cost.movingAvgCost != null,
          ),
          const SizedBox(height: 8),
          _WebKvRow(
            label: 'Giá trị tồn (sổ)',
            value: MoneyFormatter.formatMinor(cost.ledgerValueVnd),
            mono: true,
          ),
          const SizedBox(height: 10), // t7.css:670
          Text(
            'Phương pháp: $methodLabel${cost.officialUnitCost == null ? '. Xuất kho đang dùng giá tạm (bình quân liên hoàn).' : ''}',
            style: VTypography.bodySmall.copyWith(
              fontSize: 13, // t7.css:670
              height: 20 / 13,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({required this.detail});

  final StockDetail detail;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final mv = detail.latestMovement;
    final mvLabel = mv != null ? '${mv.label} gần nhất' : 'Biến động gần nhất';
    String mvValue;
    if (mv == null) {
      mvValue = 'Chưa có biến động';
    } else {
      final d = mv.businessDate;
      final dd = d.day.toString().padLeft(2, '0');
      final mm = d.month.toString().padLeft(2, '0');
      final sign = mv.delta > 0 ? '+' : '';
      mvValue = '$dd/$mm/${d.year} · $sign${formatStockQuantity(mv.delta, detail.uom)}';
    }

    return Container(
      padding: const EdgeInsets.all(16), // t7.css:681
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'NGUỒN CẬP NHẬT',
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:676
              height: 18 / 12,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 12), // t7.css:681
          _WebKvRow(
            label: 'Dữ liệu đến',
            value: formatStockAsOfDot(detail.asOf),
            mono: true,
          ),
          const SizedBox(height: 8), // t7.css:666
          _WebKvRow(
            label: mvLabel,
            value: mvValue,
            mono: mv != null,
          ),
        ],
      ),
    );
  }
}

class _WebKvRow extends StatelessWidget {
  const _WebKvRow({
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: VTypography.bodyDefault.copyWith(
              fontSize: 14, // t7.css:666
              height: 20 / 14,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          textAlign: TextAlign.right,
          style: (mono
                  ? const TextStyle(fontFamily: VTypography.monoFontFamily)
                  : VTypography.bodyDefault)
              .copyWith(
            fontSize: 14, // t7.css:666
            height: 20 / 14,
            fontWeight: muted ? FontWeight.w500 : FontWeight.w600, // t7.css:668-669
            color: muted ? colors.textMuted : colors.textPrimary,
            fontFeatures: mono ? const [FontFeature.tabularFigures()] : null,
          ),
        ),
      ],
    );
  }
}

class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    Widget box(double height) => Container(
          height: height,
          decoration: BoxDecoration(
            color: VColors.neutral150,
            borderRadius: BorderRadius.circular(12),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(flex: 13, child: box(96)),
            const SizedBox(width: 12),
            Expanded(flex: 10, child: box(96)),
            const SizedBox(width: 12),
            Expanded(flex: 10, child: box(96)),
          ],
        ),
        const SizedBox(height: 16),
        box(160),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: box(120)),
            const SizedBox(width: 16),
            Expanded(child: box(120)),
          ],
        ),
      ],
    );
  }
}

class _ErrorCenter extends StatelessWidget {
  const _ErrorCenter({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40), // t7.css:684
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36, // t7.css:546
            height: 36,
            decoration: BoxDecoration(
              color: colors.dangerBg,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: VIcon(icon: VIcons.error, size: 20, color: colors.danger),
          ),
          const SizedBox(height: 6), // t7.css:684
          Text(
            'Không thể tải chi tiết tồn kho',
            style: VTypography.bodyDefault.copyWith(
              fontSize: 16, // t7.css:685
              height: 24 / 16,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(bottom: 10), // t7.css:686
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14, // t7.css:686
                height: 20 / 14,
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
          ),
          VButton(
            label: 'Thử lại',
            variant: VButtonVariant.secondary,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
