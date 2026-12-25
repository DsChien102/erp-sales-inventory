import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_pick_state.dart';
import 'package:erp/features/pricing/logic/price_rule_pick_view.dart';
import 'package:erp/features/pricing/logic/price_rule_product_pick_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'price_rule_pick_sheet_frame.dart';

typedef PriceRuleProductUnitPickResult = ({
  PriceRuleProductOption product,
  PriceRuleUnitOption unit,
});

/// PR-06 iPhone — Sheet gộp chọn sản phẩm & đơn vị (T4-F4 Q13, Q14, Q17, Q19, Q22).
class PriceRuleProductUnitPickSheet extends StatefulWidget {
  const PriceRuleProductUnitPickSheet({
    super.key,
    this.selectedUnitId,
    this.safeBottom = 0,
  });

  final String? selectedUnitId;

  /// Đệm an toàn đáy, xem [PriceRulePickSheetFrame.safeBottom].
  final double safeBottom;

  @override
  State<PriceRuleProductUnitPickSheet> createState() => _PriceRuleProductUnitPickSheetState();
}

class _PriceRuleProductUnitPickSheetState extends State<PriceRuleProductUnitPickSheet> {
  final TextEditingController _searchController = TextEditingController();
  bool _done = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _pick(PriceRuleProductOption product, PriceRuleUnitOption unit) {
    if (_done) return;
    _done = true;
    Navigator.of(context).pop<PriceRuleProductUnitPickResult>((
      product: product,
      unit: unit,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PriceRuleProductPickCubit>();

    return BlocBuilder<PriceRuleProductPickCubit, PriceRulePickState<PriceRuleProductOption>>(
      builder: (context, state) {
        return PriceRulePickSheetFrame(
          safeBottom: widget.safeBottom,
          key: const Key('price_rule_product_unit_pick_sheet'),
          title: 'Chọn sản phẩm & đơn vị',
          subtitle: 'Chạm một dòng để chọn cả sản phẩm và đơn vị',
          searchHint: 'Tìm tên sản phẩm',
          search: _searchController,
          onSearch: cubit.search,
          onClear: () {
            _searchController.clear();
            cubit.search('');
          },
          body: _buildBody(context, state, cubit),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    PriceRulePickState<PriceRuleProductOption> state,
    PriceRuleProductPickCubit cubit,
  ) {
    if (state.status == PriceRulePickStatus.loading && state.items.isEmpty) {
      return const PriceRulePickSheetSkeleton();
    }
    if (state.status == PriceRulePickStatus.failed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: VEmptyState(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const VEmptyHeader(
                  children: [
                    VEmptyMedia(icon: VIcons.error),
                    VEmptyTitle('Đã xảy ra lỗi'),
                    VEmptyDescription('Không tải được danh sách sản phẩm.'),
                  ],
                ),
                VEmptyContent(
                  child: VButton(
                    key: const Key('btn_price_rule_pick_retry'),
                    label: 'Thử lại',
                    onPressed: cubit.retry,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (state.status == PriceRulePickStatus.loaded && state.items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: VEmptyState(
            child: VEmptyHeader(
              children: [
                VEmptyMedia(icon: VIcons.inventory),
                VEmptyTitle('Không tìm thấy sản phẩm'),
                VEmptyDescription('Thử từ khóa khác hoặc kiểm tra chính tả.'),
              ],
            ),
          ),
        ),
      );
    }

    final colors = context.vColors;
    return ListView.separated(
      // t4.css:952 đệm 34 — SafeArea của showVBottomSheet đã đệm đáy.
      padding: EdgeInsets.zero,
      itemCount: state.items.length,
      separatorBuilder: (_, _) => Container(height: 6, color: colors.background), // t4.css:968
      itemBuilder: (context, index) => _ProductGroup(
        product: state.items[index],
        selectedUnitId: widget.selectedUnitId,
        onPickUnit: (unit) => _pick(state.items[index], unit),
      ),
    );
  }
}

class _ProductGroup extends StatelessWidget {
  const _ProductGroup({
    required this.product,
    required this.selectedUnitId,
    required this.onPickUnit,
  });

  final PriceRuleProductOption product;
  final String? selectedUnitId;
  final ValueChanged<PriceRuleUnitOption> onPickUnit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final countText = priceRuleUnitCountText(product.units.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4), // t4.css:969
          child: Row(
            children: [
              Container(
                width: 28, // t4.css:970
                height: 28, // t4.css:970
                decoration: BoxDecoration(
                  color: VColors.neutral150,
                  borderRadius: BorderRadius.circular(VRadius.input),
                ),
                child: Center(
                  child: VIcon(
                    icon: VIcons.inventory,
                    size: 14, // t4.css:970
                    color: colors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 12), // t4.css:969
              Expanded(
                child: Text(
                  product.productName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.bodySmall.copyWith(
                    height: 18 / 13, // t4.css:971
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              if (countText.isNotEmpty) ...[
                const SizedBox(width: 12),
                Text(
                  countText,
                  style: VTypography.caption.copyWith(
                    fontSize: 11, // t4.css:972
                    color: colors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (product.units.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(56, 4, 16, 12), // t4.css:977
            child: Text(
              'Chưa có đơn vị bán — không chọn được',
              style: VTypography.caption.copyWith(
                height: 16 / 12, // t4.css:977
                color: colors.textMuted,
              ),
            ),
          )
        else
          for (var i = 0; i < product.units.length; i++) ...[
            if (i > 0) Divider(indent: 56, height: 1, color: colors.borderDefault),
            _UnitRow(
              unit: product.units[i],
              currencyCode: product.currencyCode,
              selected: product.units[i].productUnitId == selectedUnitId,
              onTap: product.units[i].hasPriceBand
                  ? () => onPickUnit(product.units[i])
                  : null,
            ),
          ],
      ],
    );
  }
}

class _UnitRow extends StatelessWidget {
  const _UnitRow({
    required this.unit,
    required this.currencyCode,
    required this.selected,
    required this.onTap,
  });

  final PriceRuleUnitOption unit;
  final String currencyCode;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final floorLine = priceRuleUnitFloorLine(unit, currencyCode: currencyCode);

    final row = Semantics(
      button: onTap != null,
      enabled: onTap != null,
      selected: selected,
      label: unit.unitName,
      child: Material(
        key: ValueKey('price_rule_pick_unit_${unit.productUnitId}'),
        color: selected ? colors.surfaceBrand : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52), // t4.css:973
            child: Padding(
              padding: const EdgeInsets.fromLTRB(56, 8, 16, 8), // t4.css:973
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                unit.unitName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: VTypography.bodyDefault.copyWith(
                                  fontSize: 15, // t4.css:959
                                  height: 20 / 15, // t4.css:959
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                            if (unit.isBase)
                              Container(
                                margin: const EdgeInsets.only(
                                  left: 6,
                                ), // t4.css:975
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ), // t4.css:975
                                decoration: BoxDecoration(
                                  color: selected ? colors.surface : colors.surfaceBrand,
                                  borderRadius: BorderRadius.circular(
                                    VRadius.pill,
                                  ),
                                ),
                                child: Text(
                                  'Cơ bản',
                                  style: VTypography.caption.copyWith(
                                    fontSize: 11, // t4.css:975
                                    height: 16 / 11, // t4.css:975
                                    fontWeight: FontWeight.w600,
                                    color: colors.textBrand,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (floorLine != null) ...[
                          const SizedBox(height: 2), // t4.css:958
                          Text(
                            floorLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VTypography.bodySmall.copyWith(
                              height: 18 / 13, // t4.css:960
                              color: colors.textSecondary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12), // t4.css:955
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (unit.listPriceMinor != null) ...[
                        Text(
                          MoneyFormatter.format(
                            amountMinor: unit.listPriceMinor!,
                            currencyCode: currencyCode,
                          ),
                          style: VTypography.monoNumeric.copyWith(
                            fontSize: 14, // t4.css:964
                            height: 20 / 14, // t4.css:964
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2), // t4.css:963
                        Text(
                          'giá hiện tại',
                          style: VTypography.caption.copyWith(
                            fontSize: 11, // t4.css:965
                            height: 14 / 11, // t4.css:965
                            color: colors.textMuted,
                          ),
                        ),
                      ] else
                        Text(
                          'Chưa có khung giá',
                          style: VTypography.caption.copyWith(
                            fontSize: 11, // t4.css:965
                            height: 14 / 11, // t4.css:965
                            color: colors.textMuted,
                          ),
                        ),
                    ],
                  ),
                  if (selected) ...[
                    const SizedBox(width: 12), // t4.css:955
                    VIcon(
                      icon: VIcons.check,
                      size: 20, // t4.css:961
                      color: colors.textBrand,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return onTap == null ? Opacity(opacity: 0.5, child: row) : row;
  }
}
