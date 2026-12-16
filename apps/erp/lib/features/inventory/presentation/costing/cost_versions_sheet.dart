import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/costing/costing_repository.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/logic/costing/cost_versions_cubit.dart';
import 'package:erp/features/inventory/logic/costing/cost_versions_state.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_canvas_sheet.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Sheet "Lịch sử giá vốn" iPhone (Q19; `costing.js:452-474`, `t7.css:1695-1717`).
/// Trả về `runId` nếu người dùng chọn một dòng có `runId`.
Future<String?> showCostVersionsSheet(
  BuildContext context, {
  required String productId,
  required String name,
  required String uom,
  required CostMethod method,
}) {
  return showInventoryCanvasSheet<String>(
    context,
    title: 'Lịch sử giá vốn',
    subtitle: '$name · giá chính thức theo $uom',
    child: _CostVersionsSheetBody(
      productId: productId,
      name: name,
      uom: uom,
      method: method,
    ),
  );
}

class _CostVersionsSheetBody extends StatelessWidget {
  const _CostVersionsSheetBody({
    required this.productId,
    required this.name,
    required this.uom,
    required this.method,
  });

  final String productId;
  final String name;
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

    return BlocProvider(
      create: (ctx) => CostVersionsCubit(_resolveRepo(ctx))..load(productId),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), // t7.css:1700
        child: BlocBuilder<CostVersionsCubit, CostVersionsState>(
          builder: (context, state) {
            final cubit = context.read<CostVersionsCubit>();

                  if (state.status == CostVersionsStatus.loading) {
                    return _groupShell(
                      colors,
                      const Padding(
                        padding: EdgeInsets.all(16), // t7.css:1702
                        child: InventoryLoading(
                          blocks: [
                            InventorySkeletonBlock.row,
                            InventorySkeletonBlock.row,
                            InventorySkeletonBlock.row,
                          ],
                        ),
                      ),
                    );
                  }

                  if (state.status == CostVersionsStatus.error) {
                    return _groupShell(
                      colors,
                      Padding(
                        padding: const EdgeInsets.all(16), // t7.css:1702
                        child: InventoryEmpty(
                          title: 'Không tải được lịch sử giá vốn',
                          description: 'Kiểm tra kết nối rồi thử lại.',
                          actionLabel: 'Thử lại',
                          onAction: () => cubit.load(productId),
                        ),
                      ),
                    );
                  }

                  final data = state.data;
                  final rows = data != null ? costVersionRows(data) : const <CostVersionRowView>[];
                  if (rows.isEmpty) {
                    return _groupShell(
                      colors,
                      Padding(
                        padding: const EdgeInsets.all(16), // t7.css:1703
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Chưa có giá vốn chính thức',
                              style: VTypography.bodyDefault.copyWith(
                                fontSize: 15, // t7.css:1704
                                height: 20 / 15,
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4), // t7.css:1703
                            Text(
                              'Sản phẩm đang dùng giá tạm theo ${methodLabel.toLowerCase()} cho tới lần công bố đầu tiên.',
                              style: VTypography.bodySmall.copyWith(
                                fontSize: 13, // t7.css:1705
                                height: 18 / 13,
                                fontWeight: FontWeight.w400,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _groupShell(
                        colors,
                        Column(
                          children: [
                            for (var i = 0; i < rows.length; i++) ...[
                              if (i > 0)
                                Padding(
                                  padding: const EdgeInsets.only(left: 16), // t7.css:1707
                                  child: Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: colors.borderDefault,
                                  ),
                                ),
                              _MobileVersionRow(
                                row: rows[i],
                                uom: uom,
                                onTap: rows[i].runId != null
                                    ? () => Navigator.of(context).pop(rows[i].runId)
                                    : null,
                              ),
                            ],
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 10, 4, 4), // t7.css:1716
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 1), // t7.css:1717
                              child: VIcon(
                                icon: VIcons.info,
                                size: 14,
                                color: colors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 6), // t7.css:1716
                            Expanded(
                              child: Text(
                                'Phương pháp $methodLabel. Bấm một lần để xem lần tính đã công bố.',
                                style: VTypography.caption.copyWith(
                                  fontSize: 12, // t7.css:1716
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
                },
              ),
            ),
    );
  }

  Widget _groupShell(VColorScheme colors, Widget child) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12), // t7.css:1701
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

class _MobileVersionRow extends StatelessWidget {
  const _MobileVersionRow({
    required this.row,
    required this.uom,
    required this.onTap,
  });

  final CostVersionRowView row;
  final String uom;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56), // t7.css:1706
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10), // t7.css:1706
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6, // t7.css:1709
                      runSpacing: 4,
                      children: [
                        Text(
                          '${row.price}/$uom',
                          style: TextStyle(
                            fontFamily: VTypography.monoFontFamily,
                            fontSize: 15, // t7.css:1709
                            height: 20 / 15,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (row.isCurrent)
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
                    ),
                    const SizedBox(height: 2), // t7.css:1708
                    Text(
                      '${row.runTitleMobile} · ${row.date}',
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13, // t7.css:1710
                        height: 18 / 13,
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10), // t7.css:1706
              if (row.deltaText == null)
                Text(
                  'Lần đầu công bố',
                  style: VTypography.caption.copyWith(
                    fontSize: 12, // t7.css:1714
                    height: 16 / 12,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      row.deltaText!,
                      style: TextStyle(
                        fontFamily: VTypography.monoFontFamily,
                        fontSize: 13, // t7.css:1712
                        height: 18 / 13,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (row.pctText != null)
                      Text(
                        row.pctText!,
                        style: VTypography.caption.copyWith(
                          fontSize: 12, // t7.css:1713
                          height: 16 / 12,
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              if (onTap != null) ...[
                const SizedBox(width: 6),
                const VIcon(
                  icon: VIcons.chevronRight,
                  size: 18, // t7.css:1715
                  color: VColors.neutral400, // tokens.css:79 icon-muted
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
