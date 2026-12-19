import 'package:erp/core/config/wide_layout.dart';
import 'dart:ui' as ui;

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_models.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_repository.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_rules.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/supplier_compare_cubit.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/supplier_compare_state.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Màn So sánh nhà cung cấp iPhone (P5, Q3, Q23; `supplier.js:505-534`, `t7.css:1720-1744`).
/// Nếu cửa sổ kéo lên `>= 1024`, tự chuyển sang hộp Chi tiết tồn chế độ So sánh.
class SupplierComparePage extends StatefulWidget {
  const SupplierComparePage({super.key, required this.productId});

  final String productId;

  @override
  State<SupplierComparePage> createState() => _SupplierComparePageState();
}

class _SupplierComparePageState extends State<SupplierComparePage> {
  bool _redirected = false;

  @override
  Widget build(BuildContext context) {
    final wide = warehouseUsesWebLayout(MediaQuery.sizeOf(context));
    if (wide) {
      if (!_redirected) {
        _redirected = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          context.go(
            '/warehouse/stock/${Uri.encodeComponent(widget.productId)}?view=suppliers',
          );
        });
      }
      return const SizedBox.shrink();
    }

    return BlocProvider(
      create: (_) => SupplierCompareCubit(
        rebates: getIt<SupplierRebateRepository>(),
        productId: widget.productId,
      )..load(),
      child: _SupplierCompareNarrowView(productId: widget.productId),
    );
  }
}

class _SupplierCompareNarrowView extends StatelessWidget {
  const _SupplierCompareNarrowView({required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return BlocBuilder<SupplierCompareCubit, SupplierCompareState>(
      builder: (context, state) {
        final subtitle = switch (state) {
          SupplierCompareLoaded(:final data) =>
            data.suppliers.isEmpty ? data.name : '${data.name} · giá theo ${data.uom}',
          _ => null,
        };

        return Scaffold(
          backgroundColor: colors.background,
          appBar: VAppBar(
            title: 'So sánh nhà cung cấp',
            subtitle: subtitle,
            showBackButton: true,
            leading: hidesBackButton(context) ? null : IconButton(
              icon: const VIcon(icon: VIcons.arrowLeft),
              tooltip: 'Quay lại',
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/warehouse/stock');
                }
              },
            ),
          ),
          body: switch (state) {
            SupplierCompareLoading() => const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: InventoryLoading(),
                ),
              ),
            SupplierCompareError() => Center(
                child: InventoryEmpty(
                  title: 'Không tải được so sánh',
                  description: 'Kiểm tra kết nối rồi thử lại.',
                  actionLabel: 'Thử lại',
                  onAction: () => context.read<SupplierCompareCubit>().load(),
                ),
              ),
            SupplierCompareLoaded(:final data, :final cheapestId) =>
              data.suppliers.isEmpty
                  ? const Center(
                      child: InventoryEmpty(
                        title: 'Chưa nhập sản phẩm này từ nhà cung cấp nào.',
                        description: '',
                      ),
                    )
                  : _NarrowCompareList(
                      productId: productId,
                      data: data,
                      cheapestId: cheapestId,
                    ),
          },
        );
      },
    );
  }
}

class _NarrowCompareList extends StatelessWidget {
  const _NarrowCompareList({
    required this.productId,
    required this.data,
    required this.cheapestId,
  });

  final String productId;
  final SupplierCompare data;
  final String? cheapestId;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final minAvg = data.financialMasked ? null : minRealAvg(data.suppliers);
    num? maxAvg;
    if (!data.financialMasked) {
      for (final r in data.suppliers) {
        final v = r.avgLandedUnitCost;
        if (v != null && (maxAvg == null || v > maxAvg)) maxAvg = v;
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32), // t7.css:1720
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8), // t7.css:1721
          child: Text(
            'Bình quân giá gốc / ${data.uom} · thanh ngắn hơn là rẻ hơn',
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:1721
              height: 16 / 12,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
        ),
        for (var i = 0; i < data.suppliers.length; i++) ...[
          if (i > 0) const SizedBox(height: 8), // t7.css:1722
          _MobileSupplierCard(
            productId: productId,
            uom: data.uom,
            row: data.suppliers[i],
            masked: data.financialMasked,
            isBest: !data.financialMasked &&
                cheapestId != null &&
                data.suppliers[i].partnerId == cheapestId,
            minAvg: minAvg,
            maxAvg: maxAvg,
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 0), // t7.css:1743
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1), // t7.css:1744
                child: VIcon(
                  icon: VIcons.info,
                  size: 14,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(width: 6), // t7.css:1743
              Expanded(
                child: Text(
                  'Rẻ nhất tính theo bình quân giá gốc các lần nhập. "Mua lẻ / khác" là hàng nhập không gắn nhà cung cấp.',
                  style: VTypography.caption.copyWith(
                    fontSize: 12, // t7.css:1743
                    height: 16 / 12,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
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

class _MobileSupplierCard extends StatelessWidget {
  const _MobileSupplierCard({
    required this.productId,
    required this.uom,
    required this.row,
    required this.masked,
    required this.isBest,
    required this.minAvg,
    required this.maxAvg,
  });

  final String productId;
  final String uom;
  final SupplierCompareRow row;
  final bool masked;
  final bool isBest;
  final num? minAvg;
  final num? maxAvg;

  String _formatDdMm(DateTime? d) {
    if (d == null) return '—';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final avg = row.avgLandedUnitCost;
    final fraction = (!masked && avg != null && minAvg != null && maxAvg != null)
        ? barWidthFraction(avg, minAvg!, maxAvg!)
        : 0.0;
    final avgText = masked || avg == null
        ? '—'
        : '${MoneyFormatter.formatMinorPlain(avg.round())} đ';
    final lastText = masked || row.lastLandedUnitCost == null
        ? '—'
        : '${MoneyFormatter.formatMinorPlain(row.lastLandedUnitCost!.round())} đ';
    final qtyText = row.freeQty > 0
        ? '${formatProgramQuantity(row.paidQty)} + ${formatProgramQuantity(row.freeQty)} tặng $uom'
        : '${formatProgramQuantity(row.paidQty)} $uom';

    final cardContent = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), // t7.css:1723
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  row.name,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 15, // t7.css:1726
                    height: 20 / 15,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              if (isBest) ...[
                const SizedBox(width: 8), // t7.css:1725
                const _SmallBadge(
                  label: 'Rẻ nhất',
                  tone: VComponentTone.success,
                ),
              ],
            ],
          ),
          const SizedBox(height: 6), // t7.css:1723
          LayoutBuilder(
            builder: (context, constraints) {
              // Giá nằm sát sau thanh so giá (`.t7scm-bar`, t7.css:1727-1730)
              final availForBar = (constraints.maxWidth - 104).clamp(40.0, constraints.maxWidth);
              final barWidth = (availForBar * fraction).clamp(0.0, availForBar);
              return Row(
                children: [
                  Flexible(
                    child: Container(
                      width: barWidth,
                      height: 10, // t7.css:1728
                      decoration: BoxDecoration(
                        color: isBest ? colors.primary : VColors.neutral300, // t7.css:1728-1729
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8), // t7.css:1727
                  Text(
                    avgText,
                    style: TextStyle(
                      fontFamily: VTypography.monoFontFamily,
                      fontSize: 15, // t7.css:1730
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text.rich(
                TextSpan(
                  style: VTypography.caption.copyWith(
                    fontSize: 12, // t7.css:1731
                    height: 16 / 12,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                  children: [
                    const TextSpan(text: 'Gần nhất '),
                    TextSpan(
                      text: lastText,
                      style: const TextStyle(
                        fontFamily: VTypography.monoFontFamily,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    TextSpan(text: ' · ${_formatDdMm(row.lastReceivedOn)}'),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  '${row.receiptCount} lần nhập · $qtyText',
                  textAlign: TextAlign.right,
                  style: VTypography.caption.copyWith(
                    fontSize: 12, // t7.css:1731
                    height: 16 / 12,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (!row.isSystem) ...[
            const SizedBox(height: 10), // 6 + 4 (t7.css:1732)
            _MobileOfferBox(row: row, productId: productId),
          ],
        ],
      ),
    );

    if (row.isSystem) {
      return CustomPaint(
        painter: _DashedRoundedRectPainter(
          color: colors.borderStrong,
          radius: 12,
        ),
        child: cardContent,
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12), // t7.css:1723
        border: Border.all(color: colors.borderDefault),
      ),
      child: cardContent,
    );
  }
}

class _MobileOfferBox extends StatelessWidget {
  const _MobileOfferBox({required this.row, required this.productId});

  final SupplierCompareRow row;
  final String productId;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final prog = row.program;

    if (prog != null) {
      final isRebate = prog.kind == ProgramKind.volumeRebate && (prog.targetQty ?? 0) > 0;
      final ratio = isRebate
          ? (prog.progressQty / prog.targetQty!).clamp(0.0, 1.0)
          : 0.0;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), // t7.css:1732
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    prog.name,
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13, // t7.css:1738
                      height: 18 / 13,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _SmallBadge(
                  label: programStatusLabel(prog.status),
                  tone: programStatusTone(prog.status),
                ),
              ],
            ),
            const SizedBox(height: 6), // t7.css:1732
            Row(
              children: [
                if (isRebate) ...[
                  Expanded(
                    child: Container(
                      height: 6, // t7.css:1740
                      decoration: BoxDecoration(
                        color: VColors.neutral200,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      clipBehavior: Clip.antiAlias,
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: ratio,
                        child: ColoredBox(
                          color: colors.primary, // t7.css:1741
                          child: const SizedBox(height: 6, width: double.infinity),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8), // t7.css:1739
                  Flexible(
                    child: Text(
                      '${formatProgramQuantity(prog.progressQty)} / ${formatProgramQuantity(prog.targetQty!)} ${prog.commonUom ?? ''}'.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: VTypography.monoFontFamily,
                        fontSize: 12, // t7.css:1742
                        color: colors.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ] else
                  const Spacer(),
                InkWell(
                  onTap: () => context.push(
                    '/warehouse/supplier-programs/${Uri.encodeComponent(prog.id)}',
                  ),
                  child: Text(
                    'Xem',
                    style: VTypography.caption.copyWith(
                      fontSize: 12, // t7.css:1736
                      height: 16 / 12,
                      fontWeight: FontWeight.w600,
                      color: colors.textBrand,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final other = row.otherProgram;
    if (other != null) {
      return Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 10, 8), // t7.css:1734
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Đang có chương trình khác: ${other.name}',
                style: VTypography.caption.copyWith(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w400,
                  color: colors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: () => context.push(
                '/warehouse/supplier-programs/${Uri.encodeComponent(other.id)}',
              ),
              child: Text(
                'Xem',
                style: VTypography.caption.copyWith(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w600,
                  color: colors.textBrand,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 10, 8), // t7.css:1734
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              'Chưa có ưu đãi',
              style: VTypography.caption.copyWith(
                fontSize: 12,
                height: 16 / 12,
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () async {
              final cubit = context.read<SupplierCompareCubit>();
              await context.push(
                '/warehouse/supplier-programs/new?supplierId=${Uri.encodeQueryComponent(row.partnerId)}&productId=${Uri.encodeQueryComponent(productId)}',
              );
              cubit.load();
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                VIcon(icon: VIcons.add, size: 14, color: colors.textBrand),
                const SizedBox(width: 4),
                Text(
                  'Thêm ưu đãi',
                  style: VTypography.caption.copyWith(
                    fontSize: 12,
                    height: 16 / 12,
                    fontWeight: FontWeight.w600,
                    color: colors.textBrand,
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

class _SmallBadge extends StatelessWidget {
  const _SmallBadge({required this.label, required this.tone});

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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: VTypography.caption.copyWith(
          fontSize: 12,
          height: 18 / 12,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

class _DashedRoundedRectPainter extends CustomPainter {
  const _DashedRoundedRectPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1),
      Radius.circular(radius),
    );
    final path = ui.Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      var dist = 0.0;
      const dash = 5.0;
      const gap = 4.0;
      while (dist < metric.length) {
        final end = (dist + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(dist, end), paint);
        dist += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedRectPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
