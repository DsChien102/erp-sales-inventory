import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/costing/costing_repository.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/logic/costing/cost_versions_cubit.dart';
import 'package:erp/features/inventory/logic/costing/cost_versions_state.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../patterns/inventory_meta_text.dart';

/// Hộp 640 "Lịch sử giá vốn" web (Q18; `stock-detail-web.js:74-101`, `t7.css:773-784, 1131-1146`).
/// Trả về `runId` khi bấm một dòng có `runId`.
Future<String?> showCostVersionsDialog(
  BuildContext context, {
  required String productId,
  required String name,
  required String code,
  required String uom,
  required CostMethod method,
}) {
  return showDialog<String>(
    context: context,
    useRootNavigator: true,
    barrierColor: VColors.neutral900.withValues(alpha: 0.48),
    builder: (dialogCtx) => _CostVersionsDialog(
      productId: productId,
      name: name,
      code: code,
      uom: uom,
      method: method,
    ),
  );
}

class _CostVersionsDialog extends StatelessWidget {
  const _CostVersionsDialog({
    required this.productId,
    required this.name,
    required this.code,
    required this.uom,
    required this.method,
  });

  final String productId;
  final String name;
  final String code;
  final String uom;
  final CostMethod method;

  CostingRepository _resolveRepo(BuildContext context) {
    try {
      return context.read<CostingRepository>();
    } catch (_) {
      return getIt<CostingRepository>();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final methodLabel = methodCopy(method).$1;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85; // t7.css:773

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 640, maxHeight: maxHeight), // t7.css:774
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16), // t7.css:773
            boxShadow: kInventoryDialogShadow,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Material(
              color: colors.surface,
              child: BlocProvider(
                create: (ctx) => CostVersionsCubit(_resolveRepo(ctx))..load(productId),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 18, 16, 12), // t7.css:775
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Lịch sử giá vốn',
                                  style: VTypography.headingH3.copyWith(
                                    fontSize: 18, // t7.css:776
                                    height: 26 / 18,
                                    fontWeight: FontWeight.w700,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2), // t7.css:777
                                Text(
                                  joinMeta([name, code, 'giá vốn chính thức theo $uom']),
                                  style: VTypography.bodySmall.copyWith(
                                    fontSize: 13, // t7.css:777
                                    height: 20 / 13,
                                    fontWeight: FontWeight.w400,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 40,
                            height: 40,
                            child: IconButton(
                              tooltip: 'Đóng',
                              onPressed: () => Navigator.of(context).pop(),
                              icon: VIcon(
                                icon: VIcons.close,
                                size: 20,
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Body
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16), // t7.css:778
                        child: BlocBuilder<CostVersionsCubit, CostVersionsState>(
                          builder: (context, state) {
                            final cubit = context.read<CostVersionsCubit>();

                            if (state.status == CostVersionsStatus.loading) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _TableHeader(uom: uom),
                                  for (var i = 0; i < 3; i++)
                                    const _SkeletonTableRow(),
                                ],
                              );
                            }

                            if (state.status == CostVersionsStatus.error) {
                              return _EmptyOrErrorBlock(
                                title: 'Không tải được lịch sử giá vốn',
                                description: 'Kiểm tra kết nối rồi thử lại.',
                                actionLabel: 'Thử lại',
                                onAction: () => cubit.load(productId),
                              );
                            }

                            final data = state.data;
                            final rows = data != null
                                ? costVersionRows(data)
                                : const <CostVersionRowView>[];
                            if (rows.isEmpty) {
                              return _EmptyOrErrorBlock(
                                title: 'Chưa có giá vốn chính thức',
                                description:
                                    'Sản phẩm đang dùng giá tạm theo bình quân liên hoàn cho tới lần công bố đầu tiên.',
                              );
                            }

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _TableHeader(uom: uom),
                                for (var i = 0; i < rows.length; i++)
                                  _VersionTableRow(
                                    index: i,
                                    row: rows[i],
                                    onTap: rows[i].runId != null
                                        ? () => Navigator.of(context).pop(rows[i].runId)
                                        : null,
                                  ),
                                const SizedBox(height: 12), // t7.css:778
                                Row(
                                  children: [
                                    VIcon(
                                      icon: VIcons.info,
                                      size: 16,
                                      color: colors.textSecondary,
                                    ),
                                    const SizedBox(width: 6), // t7.css:1145
                                    Expanded(
                                      child: Text(
                                        'Phương pháp $methodLabel. Bấm một dòng để xem lần tính đã công bố.',
                                        style: VTypography.bodySmall.copyWith(
                                          fontSize: 13, // t7.css:1145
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
                        ),
                      ),
                    ),

                    // Footer
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14), // t7.css:783
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: colors.borderDefault)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end, // t7.css:737
                        children: [
                          VButton(
                            label: 'Đóng',
                            variant: VButtonVariant.secondary,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader({required this.uom});

  final String uom;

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
          SizedBox(
            width: 112,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text('Ngày công bố', style: style),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text('Lần tính', style: style),
            ),
          ),
          SizedBox(
            width: 108,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text('Giá vốn / $uom', textAlign: TextAlign.right, style: style),
            ),
          ),
          SizedBox(
            width: 126,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text('Thay đổi', textAlign: TextAlign.right, style: style),
            ),
          ),
          const SizedBox(width: 28), // t7.css:1132
        ],
      ),
    );
  }
}

class _VersionTableRow extends StatelessWidget {
  const _VersionTableRow({
    required this.index,
    required this.row,
    required this.onTap,
  });

  final int index;
  final CostVersionRowView row;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Material(
      color: row.isCurrent ? colors.surfaceBrand : Colors.transparent, // t7.css:1133
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60), // t7.css:1131
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.borderDefault)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 112,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    row.date,
                    maxLines: 1,
                    softWrap: false,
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
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        row.runTitleWeb,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 14, // t7.css:1135
                          height: 20 / 14,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2), // t7.css:1134
                      Text(
                        row.code,
                        style: TextStyle(
                          fontFamily: VTypography.monoFontFamily,
                          fontSize: 12, // t7.css:1136
                          height: 18 / 12,
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: 108,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        row.price,
                        style: TextStyle(
                          fontFamily: VTypography.monoFontFamily,
                          fontSize: 14, // t7.css:1138
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (row.isCurrent) ...[
                        const SizedBox(height: 4), // t7.css:1137
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: colors.successBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Đang dùng',
                            style: VTypography.caption.copyWith(
                              fontSize: 12,
                              height: 18 / 12,
                              fontWeight: FontWeight.w600,
                              color: colors.success,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: 126,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: row.deltaText == null
                      ? Text(
                          'Lần đầu công bố',
                          maxLines: 1,
                          textAlign: TextAlign.right,
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13, // t7.css:1143
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              row.deltaText!,
                              style: TextStyle(
                                fontFamily: VTypography.monoFontFamily,
                                fontSize: 14, // t7.css:1141
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                            if (row.pctText != null) ...[
                              const SizedBox(height: 2), // t7.css:1140
                              Text(
                                row.pctText!,
                                style: VTypography.caption.copyWith(
                                  fontSize: 12, // t7.css:1142
                                  height: 16 / 12,
                                  fontWeight: FontWeight.w400,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                ),
              ),
              SizedBox(
                width: 28, // t7.css:1132
                child: onTap != null
                    ? Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: VIcon(
                          key: Key('cost_version_chevron_$index'),
                          icon: VIcons.chevronRight,
                          size: 20, // t7.css:1144
                          color: colors.textSecondary,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkeletonTableRow extends StatelessWidget {
  const _SkeletonTableRow();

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
      height: 60,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 104,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Align(alignment: Alignment.centerLeft, child: bar(80)),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Align(alignment: Alignment.centerLeft, child: bar(140)),
            ),
          ),
          SizedBox(
            width: 108,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Align(alignment: Alignment.centerRight, child: bar(90)),
            ),
          ),
          SizedBox(
            width: 132,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Align(alignment: Alignment.centerRight, child: bar(70)),
            ),
          ),
          const SizedBox(width: 32),
        ],
      ),
    );
  }
}

class _EmptyOrErrorBlock extends StatelessWidget {
  const _EmptyOrErrorBlock({
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 48), // t7.css:630
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: VTypography.bodyDefault.copyWith(
              fontSize: 16, // t7.css:631
              height: 24 / 16,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 4), // t7.css:630
          Padding(
            padding: const EdgeInsets.only(bottom: 12), // t7.css:632
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14, // t7.css:632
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
