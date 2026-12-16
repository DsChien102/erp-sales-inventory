import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_models.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_repository.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_rules.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/supplier_compare_cubit.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/supplier_compare_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Nội dung So sánh NCC trong hộp Chi tiết tồn web (`>= 1024`) — Q22 (`stock-detail-web.js:110-146`, `t7.css:1149-1172`).
class SupplierCompareWide extends StatelessWidget {
  const SupplierCompareWide({
    super.key,
    required this.productId,
    this.cubit,
  });

  final String productId;
  final SupplierCompareCubit? cubit;

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: _SupplierCompareWideBody(productId: productId),
      );
    }
    return BlocProvider(
      create: (_) => SupplierCompareCubit(
        rebates: getIt<SupplierRebateRepository>(),
        productId: productId,
      )..load(),
      child: _SupplierCompareWideBody(productId: productId),
    );
  }
}

class _SupplierCompareWideBody extends StatelessWidget {
  const _SupplierCompareWideBody({required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return BlocBuilder<SupplierCompareCubit, SupplierCompareState>(
      builder: (context, state) {
        if (state is SupplierCompareLoading) {
          return _cardShell(
            colors,
            const Column(
              children: [
                _CompareHeader(),
                _CompareSkeletonRow(),
                _CompareSkeletonRow(),
                _CompareSkeletonRow(),
                _CompareSkeletonRow(),
              ],
            ),
          );
        }

        if (state is SupplierCompareError) {
          return _CenterState(
            icon: VIcons.error,
            danger: true,
            title: 'Không tải được so sánh',
            description: 'Kiểm tra kết nối rồi thử lại.',
            actionLabel: 'Thử lại',
            onAction: () => context.read<SupplierCompareCubit>().load(),
          );
        }

        final loaded = state as SupplierCompareLoaded;
        final data = loaded.data;
        if (data.suppliers.isEmpty) {
          return const _CenterState(
            icon: VIcons.store,
            danger: false,
            title: 'Chưa nhập sản phẩm này từ nhà cung cấp nào',
            description: 'So sánh sẽ có sau phiếu nhận đầu tiên.',
          );
        }

        final minAvg = data.financialMasked ? null : minRealAvg(data.suppliers);
        final cheapestId = data.financialMasked ? null : loaded.cheapestId;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _cardShell(
              colors,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _CompareHeader(),
                  for (var i = 0; i < data.suppliers.length; i++)
                    _CompareTableRow(
                      row: data.suppliers[i],
                      uom: data.uom,
                      productId: productId,
                      masked: data.financialMasked,
                      minAvg: minAvg,
                      isBest: cheapestId != null &&
                          data.suppliers[i].partnerId == cheapestId,
                      showBottomBorder: i < data.suppliers.length - 1,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16), // t7.css:675
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                VIcon(icon: VIcons.info, size: 16, color: colors.textSecondary),
                const SizedBox(width: 6), // t7.css:1171
                Expanded(
                  child: Text(
                    'Rẻ nhất tính theo bình quân giá gốc các lần nhập. "Mua lẻ / khác" là hàng nhập không gắn nhà cung cấp.',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13, // t7.css:1171
                      height: 20 / 13,
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _cardShell(VColorScheme colors, Widget child) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12), // t7.css:1151
        border: Border.all(color: colors.borderDefault),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Material(
          color: colors.surface,
          child: child,
        ),
      ),
    );
  }
}

class _CompareHeader extends StatelessWidget {
  const _CompareHeader();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final style = VTypography.caption.copyWith(
      fontSize: 12, // t7.css:609
      height: 18 / 12,
      fontWeight: FontWeight.w700,
      color: colors.textSecondary,
    );

    return Container(
      height: 40, // t7.css:609
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Nhà cung cấp', style: style),
            ),
          ),
          SizedBox(
            width: 136,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Giá gốc gần nhất', textAlign: TextAlign.right, style: style),
            ),
          ),
          SizedBox(
            width: 136,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Bình quân giá gốc', textAlign: TextAlign.right, style: style),
            ),
          ),
          SizedBox(
            width: 112,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Đã nhập', textAlign: TextAlign.right, style: style),
            ),
          ),
          SizedBox(
            width: 282,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Ưu đãi', style: style),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompareTableRow extends StatelessWidget {
  const _CompareTableRow({
    required this.row,
    required this.uom,
    required this.productId,
    required this.masked,
    required this.minAvg,
    required this.isBest,
    required this.showBottomBorder,
  });

  final SupplierCompareRow row;
  final String uom;
  final String productId;
  final bool masked;
  final num? minAvg;
  final bool isBest;
  final bool showBottomBorder;

  String _formatDdMm(DateTime? d) {
    if (d == null) return '—';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final lastText = masked || row.lastLandedUnitCost == null
        ? '—'
        : '${MoneyFormatter.formatMinorPlain(row.lastLandedUnitCost!.round())} đ';
    final avgText = masked || row.avgLandedUnitCost == null
        ? '—'
        : '${MoneyFormatter.formatMinorPlain(row.avgLandedUnitCost!.round())} đ';

    String avgSub;
    String? avgSubMonoPrefix;
    const bool avgSubMono = false;
    if (masked || row.isSystem || row.avgLandedUnitCost == null) {
      avgSub = '—';
    } else if (isBest) {
      avgSub = 'Thấp nhất';
    } else if (minAvg != null && minAvg != 0) {
      avgSubMonoPrefix = cheaperPctText(row.avgLandedUnitCost!, minAvg!);
      avgSub = ' so với rẻ nhất';
    } else {
      avgSub = '—';
    }

    final qtyTop = row.freeQty > 0
        ? '${formatProgramQuantity(row.paidQty)} + ${formatProgramQuantity(row.freeQty)} $uom'
        : '${formatProgramQuantity(row.paidQty)} $uom';
    final qtySub =
        '${row.receiptCount} lần nhập${row.freeQty > 0 ? ' · có tặng' : ''}';

    return Container(
      constraints: const BoxConstraints(minHeight: 72), // t7.css:1154
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: row.isSystem ? colors.background : null, // t7.css:1155
        border: showBottomBorder
            ? Border(bottom: BorderSide(color: colors.borderDefault))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8, // t7.css:1156
                runSpacing: 6,
                children: [
                  Text(
                    row.name,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 14, // t7.css:1157
                      height: 20 / 14,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  if (isBest)
                    const _SmallBadge(
                      label: 'Rẻ nhất',
                      tone: VComponentTone.success,
                    ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 136,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: _NumCell(
                top: lastText,
                bottom: _formatDdMm(row.lastReceivedOn),
                bottomMono: true,
              ),
            ),
          ),
          SizedBox(
            width: 136,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: _NumCell(
                top: avgText,
                bottom: avgSub,
                bottomMono: avgSubMono,
                bottomMonoPrefix: avgSubMonoPrefix,
              ),
            ),
          ),
          SizedBox(
            width: 112,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: _NumCell(
                top: qtyTop,
                bottom: qtySub,
                bottomMono: false,
              ),
            ),
          ),
          SizedBox(
            width: 282,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: _OfferCell(row: row, productId: productId),
            ),
          ),
        ],
      ),
    );
  }
}

class _NumCell extends StatelessWidget {
  const _NumCell({
    required this.top,
    required this.bottom,
    required this.bottomMono,
    this.bottomMonoPrefix,
  });

  final String top;
  final String bottom;
  final bool bottomMono;
  final String? bottomMonoPrefix;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final captionStyle = VTypography.caption.copyWith(
      fontSize: 12, // t7.css:1160
      height: 16 / 12,
      fontWeight: FontWeight.w400,
      color: colors.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          top,
          textAlign: TextAlign.right,
          style: TextStyle(
            fontFamily: VTypography.monoFontFamily,
            fontSize: 14, // t7.css:1159
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2), // t7.css:1158
        if (bottomMonoPrefix != null)
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: bottomMonoPrefix,
                  style: captionStyle.copyWith(
                    fontFamily: VTypography.monoFontFamily,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                TextSpan(text: bottom, style: captionStyle),
              ],
            ),
            textAlign: TextAlign.right,
          )
        else
          Text(
            bottom,
            textAlign: TextAlign.right,
            style: (bottomMono
                    ? const TextStyle(fontFamily: VTypography.monoFontFamily)
                    : VTypography.caption)
                .copyWith(
              fontSize: 12, // t7.css:1160
              height: 16 / 12,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
              fontFeatures: bottomMono ? const [FontFeature.tabularFigures()] : null,
            ),
          ),
      ],
    );
  }
}

class _OfferCell extends StatelessWidget {
  const _OfferCell({required this.row, required this.productId});

  final SupplierCompareRow row;
  final String productId;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    if (row.isSystem) {
      return Text(
        '—',
        style: VTypography.bodyDefault.copyWith(
          fontSize: 14,
          color: colors.textMuted,
        ),
      );
    }

    final prog = row.program;
    if (prog != null) {
      final isRebate = prog.kind == ProgramKind.volumeRebate && (prog.targetQty ?? 0) > 0;
      final ratio = isRebate
          ? (prog.progressQty / prog.targetQty!).clamp(0.0, 1.0)
          : 0.0;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  prog.name,
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13, // t7.css:1166
                    height: 20 / 13,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8), // t7.css:1165
              _SmallBadge(
                label: programStatusLabel(prog.status),
                tone: programStatusTone(prog.status),
              ),
            ],
          ),
          if (isRebate) ...[
            const SizedBox(height: 4), // t7.css:1161
            Row(
              children: [
                Container(
                  width: 120, // t7.css:1168
                  height: 6,
                  decoration: BoxDecoration(
                    color: VColors.neutral200, // tokens.css:92 surface-subtle
                    borderRadius: BorderRadius.circular(999),
                  ),
                  clipBehavior: Clip.antiAlias,
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: ratio,
                    child: const ColoredBox(
                      color: Color(0xFFE5A41F), // tokens.css:42 warning-400
                      child: SizedBox(height: 6, width: double.infinity),
                    ),
                  ),
                ),
                const SizedBox(width: 8), // t7.css:1167
                Flexible(
                  child: Text(
                    '${formatProgramQuantity(prog.progressQty)} / ${formatProgramQuantity(prog.targetQty!)} ${prog.commonUom ?? ''}'.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: VTypography.monoFontFamily,
                      fontSize: 12, // t7.css:1170
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 4),
          InkWell(
            onTap: () => context.push(
              '/warehouse/supplier-programs/${Uri.encodeComponent(prog.id)}',
            ),
            child: Text(
              'Xem chương trình',
              style: VTypography.bodySmall.copyWith(
                fontSize: 13, // t7.css:544
                height: 20 / 13,
                fontWeight: FontWeight.w600,
                color: colors.textBrand,
              ),
            ),
          ),
        ],
      );
    }

    final other = row.otherProgram;
    if (other != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Đang có chương trình khác: ${other.name}',
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:1162
              height: 18 / 12,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          InkWell(
            onTap: () => context.push(
              '/warehouse/supplier-programs/${Uri.encodeComponent(other.id)}',
            ),
            child: Text(
              'Xem chương trình',
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                height: 20 / 13,
                fontWeight: FontWeight.w600,
                color: colors.textBrand,
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Chưa có ưu đãi',
          style: VTypography.caption.copyWith(
            fontSize: 12,
            height: 18 / 12,
            fontWeight: FontWeight.w400,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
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
              const SizedBox(width: 4), // t7.css:1163
              Text(
                'Thêm ưu đãi',
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13,
                  height: 20 / 13,
                  fontWeight: FontWeight.w600,
                  color: colors.textBrand,
                ),
              ),
            ],
          ),
        ),
      ],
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

class _CompareSkeletonRow extends StatelessWidget {
  const _CompareSkeletonRow();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    Widget bar(double width) => Container(
          width: width,
          height: 14,
          decoration: BoxDecoration(
            color: VColors.neutral150,
            borderRadius: BorderRadius.circular(4),
          ),
        );
    return Container(
      height: 72,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Align(alignment: Alignment.centerLeft, child: bar(180)),
            ),
          ),
          SizedBox(
            width: 136,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Align(alignment: Alignment.centerRight, child: bar(90)),
            ),
          ),
          SizedBox(
            width: 136,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Align(alignment: Alignment.centerRight, child: bar(90)),
            ),
          ),
          SizedBox(
            width: 112,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Align(alignment: Alignment.centerRight, child: bar(70)),
            ),
          ),
          SizedBox(
            width: 282,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Align(alignment: Alignment.centerLeft, child: bar(160)),
            ),
          ),
        ],
      ),
    );
  }
}

class _CenterState extends StatelessWidget {
  const _CenterState({
    required this.icon,
    required this.danger,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  final VIcons icon;
  final bool danger;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: danger ? colors.dangerBg : colors.surfaceBrand,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: VIcon(
              icon: icon,
              size: 20,
              color: danger ? colors.danger : colors.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: VTypography.bodyDefault.copyWith(
              fontSize: 16,
              height: 24 / 16,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14,
                height: 20 / 14,
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            VButton(
              label: actionLabel!,
              variant: VButtonVariant.secondary,
              onPressed: onAction,
            ),
        ],
      ),
    );
  }
}
