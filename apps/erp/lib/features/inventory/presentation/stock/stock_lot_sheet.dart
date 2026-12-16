import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/stock/stock_detail_view.dart';
import 'package:flutter/material.dart';

/// Sheet Lô iPhone — thước thời gian tới hạn (Q15; `stock.js:259-308`, `t7.css:1667-1692`).
class StockLotSheet extends StatelessWidget {
  final StockLot lot;
  final String productName;
  final String uom;
  final int? nearDays;
  final DateTime today;
  final VoidCallback? onAdjustExpired;

  const StockLotSheet({
    super.key,
    required this.lot,
    required this.productName,
    required this.uom,
    required this.nearDays,
    required this.today,
    this.onAdjustExpired,
  });

  static Future<void> show({
    required BuildContext context,
    required StockLot lot,
    required String productName,
    required String uom,
    required int? nearDays,
    required DateTime today,
    VoidCallback? onAdjustExpired,
  }) {
    final colors = context.vColors;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(VRadius.sheet)),
      ),
      builder: (_) => StockLotSheet(
        lot: lot,
        productName: productName,
        uom: uom,
        nearDays: nearDays,
        today: today,
        onAdjustExpired: onAdjustExpired,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final timeline = lotTimelineView(lot, nearDays: nearDays, today: today);
    final expiryText = lot.expiry?.format() ?? 'Không có HSD';
    final sellable = lot.isExpired ? 0 : lot.physical;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12), // t7.css:1668
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lô ${lot.code}',
                        style: VTypography.headingH3.copyWith(
                          fontSize: 20, // t7.css:1669
                          height: 26 / 20,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2), // t7.css:1670
                      Text(
                        '$productName · HSD $expiryText',
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13, // t7.css:1670
                          height: 18 / 13,
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Transform.translate(
                  offset: const Offset(8, -4), // t7.css:1671
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Material(
                      color: VColors.neutral150, // t7.css:1671
                      shape: const CircleBorder(),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        tooltip: 'Đóng',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: VIcon(
                          icon: VIcons.close,
                          size: 18,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Timeline card (only when expiry exists)
          if (timeline != null) _TimelineCard(timeline: timeline),

          // Two numbers
          Padding(
            padding: const EdgeInsets.all(16), // t7.css:1688
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tồn vật lý',
                        style: VTypography.caption.copyWith(
                          fontSize: 12, // t7.css:1689
                          height: 16 / 12,
                          fontWeight: FontWeight.w600,
                          color: colors.textSecondary,
                        ),
                      ),
                      Text(
                        formatStockQuantity(lot.physical, uom),
                        style: TextStyle(
                          fontFamily: VTypography.monoFontFamily,
                          fontSize: 20, // t7.css:1690
                          height: 28 / 20,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12), // t7.css:1688
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Đủ điều kiện bán',
                        style: VTypography.caption.copyWith(
                          fontSize: 12, // t7.css:1689
                          height: 16 / 12,
                          fontWeight: FontWeight.w600,
                          color: colors.textSecondary,
                        ),
                      ),
                      Text(
                        formatStockQuantity(sellable, uom),
                        style: TextStyle(
                          fontFamily: VTypography.monoFontFamily,
                          fontSize: 20, // t7.css:1690
                          height: 28 / 20,
                          fontWeight: FontWeight.w700,
                          color: sellable == 0 ? colors.danger : colors.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (lot.isExpired && onAdjustExpired != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), // t7.css:1692
              child: VButton(
                label: 'Điều chỉnh lô hết hạn',
                variant: VButtonVariant.secondary,
                fullWidth: true,
                onPressed: () {
                  final cb = onAdjustExpired!;
                  Navigator.of(context).pop();
                  cb();
                },
              ),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.timeline});

  final LotTimelineView timeline;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final (headlineColor, badgeBg, badgeFg, badgeLabel) = switch (timeline.tone) {
      LotTimelineTone.danger => (
          colors.danger,
          colors.dangerBg,
          colors.danger,
          'Hết hạn',
        ),
      LotTimelineTone.warning => (
          colors.warning,
          colors.warningBg,
          colors.warning,
          'Cận hạn',
        ),
      LotTimelineTone.ok => (
          colors.success,
          colors.successBg,
          colors.success,
          'Còn hạn',
        ),
    };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16), // t7.css:1672
      padding: const EdgeInsets.all(14), // t7.css:1672
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  timeline.headline,
                  style: VTypography.headingH3.copyWith(
                    fontSize: 20, // t7.css:1674
                    height: 26 / 20,
                    fontWeight: FontWeight.w700,
                    color: headlineColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), // t7.css:122
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badgeLabel,
                  style: VTypography.caption.copyWith(
                    fontSize: 12,
                    height: 18 / 12,
                    fontWeight: FontWeight.w600,
                    color: badgeFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12), // 8 + 4 for marker overhang
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final markerLeft = (width * timeline.pos - 1.5).clamp(0.0, width - 3.0);
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  SizedBox(
                    height: 8, // t7.css:1678
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2, // t7.css:1680
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFB8DFBD), // tokens.css:27 primary-200
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(width: 2), // t7.css:1678
                        Expanded(
                          flex: 1, // t7.css:1681
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0BC4E), // tokens.css:41 warning-300
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        if (timeline.expired) ...[
                          const SizedBox(width: 2),
                          Expanded(
                            key: const Key('lot_timeline_expired_segment'),
                            flex: 1, // t7.css:1682
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFB53232), // tokens.css:7 danger-500
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Positioned(
                    left: markerLeft,
                    top: -4, // t7.css:1683
                    bottom: -4,
                    child: Container(
                      width: 3, // t7.css:1683
                      decoration: BoxDecoration(
                        color: colors.textPrimary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12), // 8 + 4 for marker overhang
          Row(
            children: [
              Expanded(
                flex: 2, // t7.css:1684
                child: Text(
                  'Còn hạn',
                  maxLines: 1,
                  style: VTypography.caption.copyWith(
                    fontSize: 11, // t7.css:1684
                    height: 14 / 11,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  'Cận hạn ${timeline.nearStartLabel}',
                  maxLines: 1,
                  style: VTypography.caption.copyWith(
                    fontSize: 11,
                    height: 14 / 11,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  'Hết hạn ${timeline.expiryLabel}',
                  maxLines: 1,
                  textAlign: timeline.expired ? TextAlign.left : TextAlign.right, // t7.css:1685-1686
                  style: VTypography.caption.copyWith(
                    fontSize: 11,
                    height: 14 / 11,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10), // t7.css:1687
          Text(
            'Hôm nay ${timeline.todayLabel} · ${timeline.note}',
            style: VTypography.bodySmall.copyWith(
              fontSize: 13, // t7.css:1687
              height: 18 / 13,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
