import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_view.dart';
import 'package:flutter/material.dart';

const Color _kWarning100 = Color(0xFFFBE9C6); // tokens.css:39

/// Thước hộp sửa ngưỡng web `.t7pwd-ruler` (Q16, `t7.css:740-749`).
class ThresholdTrackRuler extends StatelessWidget {
  const ThresholdTrackRuler({
    super.key,
    required this.available,
    this.threshold,
    this.target,
    required this.targetValid,
    required this.uom,
  });

  final num available;
  final int? threshold;
  final int? target;
  final bool targetValid;
  final String uom;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final max = policyRulerMax([target, threshold, available], 1.15);
    final tFrac = threshold == null ? null : policyFraction(threshold!, max);
    final gFrac = (target == null || !targetValid)
        ? null
        : policyFraction(target!, max);
    final aFrac = policyFraction(available, max);

    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 4), // t7.css:740
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return SizedBox(
                height: 8, // t7.css:741
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        key: const Key('policy_track_bar'),
                        decoration: BoxDecoration(
                          color: VColors.neutral200, // tokens.css surface-subtle
                          borderRadius: BorderRadius.circular(999), // t7.css:741
                        ),
                      ),
                    ),
                    if (tFrac != null) ...[
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        width: tFrac * width,
                        child: DecoratedBox(
                          key: const Key('policy_track_low_zone'),
                          decoration: const BoxDecoration(
                            color: _kWarning100, // t7.css:742
                            borderRadius: BorderRadius.horizontal(
                              left: Radius.circular(999),
                            ),
                          ),
                        ),
                      ),
                      _RulerTick(
                        key: const Key('policy_track_threshold_tick'),
                        x: tFrac * width,
                        color: c.warning, // t7.css:744
                        label: 'Ngưỡng $threshold',
                        labelColor: c.textSecondary,
                      ),
                    ],
                    if (gFrac != null)
                      _RulerTick(
                        key: const Key('policy_track_target_tick'),
                        x: gFrac * width,
                        color: c.primary, // t7.css:745
                        label: 'Mục tiêu $target',
                        labelColor: c.textSecondary,
                      ),
                    // Chấm khả dụng 14 tròn (t7.css:747-748)
                    Positioned(
                      left: aFrac * width - 7,
                      top: -3, // 50% (4) - 7
                      child: SizedBox(
                        width: 14,
                        height: 14,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: c.textPrimary, // t7.css:747
                                border: Border.all(
                                  color: c.surface, // #fff
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: c.textPrimary,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              top: 18, // t7.css:748
                              left: 7 - 80,
                              width: 160,
                              child: Text(
                                'Khả dụng ${formatQuantity(available.toDouble())}',
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                softWrap: false,
                                style: VTypography.caption.copyWith(
                                  fontSize: 12, // t7.css:746
                                  height: 16 / 12,
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary, // t7.css:748
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 26), // t7.css:749
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '0',
                style: VTypography.caption.copyWith(
                  fontSize: 12, // t7.css:749
                  height: 16 / 12,
                  fontWeight: FontWeight.w400,
                  color: c.textMuted,
                ),
              ),
              Text(
                '${max.round()} $uom',
                style: VTypography.caption.copyWith(
                  fontSize: 12, // t7.css:749
                  height: 16 / 12,
                  fontWeight: FontWeight.w400,
                  color: c.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RulerTick extends StatelessWidget {
  const _RulerTick({
    super.key,
    required this.x,
    required this.color,
    required this.label,
    required this.labelColor,
  });

  final double x;
  final Color color;
  final String label;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: x - 1,
      top: -6, // t7.css:743
      child: SizedBox(
        width: 2,
        height: 20, // t7.css:743
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(1),
              ),
              child: const SizedBox.expand(),
            ),
            Positioned(
              top: -20, // t7.css:746
              left: 1 - 80,
              width: 160,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                softWrap: false,
                style: VTypography.caption.copyWith(
                  fontSize: 12, // t7.css:746
                  height: 16 / 12,
                  fontWeight: FontWeight.w600,
                  color: labelColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Thước chấm khả dụng cho sheet ngưỡng & trang một SP iPhone `.t7tem-card` (Q23, `t7.css:2666-2677`).
class ThresholdDotRuler extends StatelessWidget {
  const ThresholdDotRuler({
    super.key,
    required this.available,
    required this.thresholdText,
    required this.targetText,
    required this.targetValid,
    required this.factor,
  });

  final num available;
  final String thresholdText;
  final String targetText;
  final bool targetValid;
  final double factor;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final hasT = thresholdText.trim().isNotEmpty;
    final hasG = targetText.trim().isNotEmpty;
    final tNum = num.tryParse(thresholdText.trim());
    final gNum = num.tryParse(targetText.trim());
    final max = policyRulerMax([gNum ?? 0, tNum ?? 0, available, 1], factor);
    final tFrac = hasT ? policyFraction(tNum ?? 0, max) : null;
    final gFrac = (hasG && targetValid) ? policyFraction(gNum ?? 0, max) : null;
    final aFrac = policyFraction(available, max);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 28, 14, 12), // t7.css:2666
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.borderDefault),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return SizedBox(
                height: 10, // t7.css:2667
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: VColors.neutral150, // t7.css:2667
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ),
                    if (tFrac != null)
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        width: tFrac * width,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            color: _kWarning100, // t7.css:2668
                            borderRadius: BorderRadius.horizontal(
                              left: Radius.circular(5),
                            ),
                          ),
                        ),
                      ),
                    if (gFrac != null)
                      Positioned(
                        left: gFrac * width - 1,
                        top: -5, // t7.css:2671
                        bottom: -5,
                        child: Container(
                          width: 2,
                          color: c.textPrimary, // t7.css:2671
                        ),
                      ),
                    Positioned(
                      left: aFrac * width - 9,
                      top: -4, // t7.css:2669
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: c.primary, // t7.css:2669
                                border: Border.all(
                                  color: c.surface,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: c.borderDefault,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              bottom: 18, // t7.css:2670
                              left: 9 - 40,
                              width: 80,
                              child: Text(
                                formatQuantity(available.toDouble()),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                softWrap: false,
                                style: TextStyle(
                                  fontFamily: VTypography.monoFontFamily,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                  fontSize: 12, // t7.css:2670
                                  height: 16 / 12,
                                  fontWeight: FontWeight.w700,
                                  color: c.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 14), // t7.css:2672
          Row(
            children: [
              _LegendItem(
                marker: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _kWarning100, // t7.css:2675
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                label: 'Dưới ngưỡng',
              ),
              const SizedBox(width: 12), // t7.css:2672
              _LegendItem(
                marker: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: c.primary, // t7.css:2676
                    shape: BoxShape.circle,
                  ),
                ),
                label: 'Khả dụng',
              ),
              const SizedBox(width: 12),
              _LegendItem(
                marker: Container(
                  width: 2,
                  height: 10,
                  color: c.textPrimary, // t7.css:2677
                ),
                label: 'Mục tiêu',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.marker, required this.label});

  final Widget marker;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        marker,
        const SizedBox(width: 4), // t7.css:2673
        Text(
          label,
          style: VTypography.caption.copyWith(
            fontSize: 11, // t7.css:2672
            height: 14 / 11,
            fontWeight: FontWeight.w400,
            color: c.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Thước dòng tab Ngưỡng tồn iPhone `.t7thm-rule` (Q22, `t7.css:2619-2623`).
class ThresholdRowMeter extends StatelessWidget {
  const ThresholdRowMeter({
    super.key,
    required this.available,
    required this.threshold,
    required this.target,
  });

  final num available;
  final num threshold;
  final num target;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final max = policyRulerMax([target, available], 1.15);
    final tFrac = policyFraction(threshold, max);
    final aFrac = policyFraction(available, max);
    final gFrac = policyFraction(target, max);
    final isLow = available <= threshold;

    return Padding(
      padding: const EdgeInsets.only(top: 2), // t7.css:2619
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return SizedBox(
            height: 8, // t7.css:2619
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: VColors.neutral150, // t7.css:2619
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: tFrac * width,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: _kWarning100, // t7.css:2620
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(4),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 2, // t7.css:2621
                  bottom: 2,
                  width: aFrac * width,
                  child: DecoratedBox(
                    key: const Key('row_meter_fill'),
                    decoration: BoxDecoration(
                      color: isLow ? c.warning : c.primary, // t7.css:2621-2622
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Positioned(
                  left: gFrac * width - 1,
                  top: -3, // t7.css:2623
                  bottom: -3,
                  child: Container(
                    width: 2,
                    decoration: BoxDecoration(
                      color: c.textPrimary,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Thước thời gian cận hạn `.t7pwd-ruler` + `.t7pwd-lot` (Q8, Q18, `t7.css:740-749, 763-765`).
class ExpiryTrackRuler extends StatelessWidget {
  const ExpiryTrackRuler({
    super.key,
    required this.view,
    this.days,
  });

  final ExpiryRulerView view;
  final int? days;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final tickFrac = view.tickFraction;

    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 4), // t7.css:740
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return SizedBox(
                height: 8, // t7.css:741
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: VColors.neutral200, // t7.css:741
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    if (tickFrac != null && days != null) ...[
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        width: tickFrac * width,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            color: _kWarning100, // t7.css:742
                            borderRadius: BorderRadius.horizontal(
                              left: Radius.circular(999),
                            ),
                          ),
                        ),
                      ),
                      _RulerTick(
                        x: tickFrac * width,
                        color: c.warning, // t7.css:744
                        label: '$days ngày',
                        labelColor: c.textSecondary,
                      ),
                    ],
                    for (final item in view.inScale)
                      Positioned(
                        left: item.fraction * width - 5,
                        top: -1, // 50% (4) - 5
                        child: SizedBox(
                          width: 10,
                          height: 10,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                key: Key('expiry_lot_dot_${item.lot.code}'),
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: item.isNear
                                      ? c.warning // t7.css:764
                                      : VColors.neutral400, // t7.css:763
                                  border: Border.all(
                                    color: c.surface, // #fff
                                    width: 2,
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 14, // t7.css:765
                                left: 5 - 60,
                                width: 120,
                                child: Text(
                                  item.lot.code,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: TextStyle(
                                    fontFamily: VTypography.monoFontFamily,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                    fontSize: 12, // t7.css:765
                                    height: 16 / 12,
                                    fontWeight: FontWeight.w600,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 26), // t7.css:749
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Hôm nay',
                style: VTypography.caption.copyWith(
                  fontSize: 12, // t7.css:749
                  height: 16 / 12,
                  fontWeight: FontWeight.w400,
                  color: c.textMuted,
                ),
              ),
              Text(
                view.scaleRight,
                style: VTypography.caption.copyWith(
                  fontSize: 12, // t7.css:749
                  height: 16 / 12,
                  fontWeight: FontWeight.w400,
                  color: c.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
