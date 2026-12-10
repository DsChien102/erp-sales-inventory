import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../logic/edit_product_unit_price_band_cubit.dart';
import '../../../logic/edit_product_unit_price_band_state.dart';
import '../../../logic/product_price_view.dart';
import 'edit_band_controllers.dart';
import 'edit_band_parts.dart';
import 'product_segmented_choice.dart';

/// Thân hộp thoại SP-13 trên web (← `editBandBody` + `editBandParts`, `.t2eb*`).
class EditBandWebBody extends StatelessWidget {
  const EditBandWebBody({
    super.key,
    required this.state,
    required this.unitName,
    required this.controllers,
    required this.cubit,
  });

  final EditProductUnitPriceBandLoaded state;
  final String unitName;
  final EditBandControllers controllers;
  final EditProductUnitPriceBandCubit cubit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final type = state.selectedType;
    final base = state.suggestion.basePrice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: VColors.neutral50,
            border: Border.all(color: colors.borderDefault),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VText(
                      'Giá cơ sở',
                      variant: VTextVariant.bodyDefault,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    VText(
                      '1 ${unitName.toLowerCase()}',
                      variant: VTextVariant.bodySmall,
                      color: colors.textSecondary,
                    ),
                  ],
                ),
              ),
              VText(
                base > 0 ? bandMoney(base) : '—',
                variant: VTextVariant.bodyDefault,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        VText(
          'Cách tính',
          variant: VTextVariant.bodyDefault,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        ProductSegmentedChoice<PriceBandCalculationType>(
          key: const Key('seg_price_band_type'),
          style: ProductSegmentStyle.web,
          options: bandSegmentOptions(ProductSegmentStyle.web),
          selected: type,
          onChanged: cubit.changeCalculationType,
        ),
        const SizedBox(height: 8),
        VText(
          bandTypeDescription(type),
          variant: VTextVariant.bodySmall,
          color: colors.textSecondary,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.borderDefault),
            borderRadius: BorderRadius.circular(8),
          ),
          child: _Detail(state: state, controllers: controllers, cubit: cubit),
        ),
      ],
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.state, required this.controllers, required this.cubit});

  final EditProductUnitPriceBandLoaded state;
  final EditBandControllers controllers;
  final EditProductUnitPriceBandCubit cubit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final sg = state.suggestion;
    Widget title(String t) =>
        VText(t, variant: VTextVariant.bodySmall, color: colors.textSecondary);
    Widget row(String l, String v, {bool bold = false}) => Row(
      children: [
        Expanded(child: VText(l, variant: VTextVariant.bodyDefault)),
        VText(
          v,
          variant: VTextVariant.bodyDefault,
          style: TextStyle(fontWeight: bold ? FontWeight.w700 : FontWeight.w400),
        ),
      ],
    );
    final divider = Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Divider(height: 1, color: colors.borderDefault),
    );
    switch (state.selectedType) {
      case PriceBandCalculationType.storeRule:
        final why = storeRuleUnavailableMessage(state);
        return Column(
          key: const Key('wgt_e06_u02_fr02_01'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            title('Khung của cửa hàng đang áp dụng'),
            const SizedBox(height: 16),
            if (why != null)
              VText(
                why,
                key: const Key('txt_store_rule_unavailable'),
                variant: VTextVariant.bodyDefault,
              )
            else ...[
              row('Giá niêm yết', bandRatioText(sg.suggestedListBeforeVat, sg.basePrice)),
              const SizedBox(height: 12),
              row('Giá sàn', bandRatioText(sg.suggestedFloorBeforeVat, sg.basePrice)),
              divider,
              row('Giá niêm yết', bandMoney(sg.suggestedListBeforeVat), bold: true),
              const SizedBox(height: 12),
              row('Giá sàn', bandMoney(sg.suggestedFloorBeforeVat), bold: true),
            ],
            const SizedBox(key: Key('wgt_e06_u02_fr03_01')),
          ],
        );
      case PriceBandCalculationType.customConfig:
        Widget ratio(
          String label,
          TextEditingController c,
          ValueChanged<double?> on,
          int? price,
          Key key,
        ) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            VText(
              label,
              variant: VTextVariant.bodySmall,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                SizedBox(
                  width: 120,
                  child: KeyedSubtree(
                    key: key,
                    child: BandPercentField(controller: c, onChanged: on),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: VText(
                    price == null ? '= —' : '= ${bandMoney(price)}',
                    variant: VTextVariant.bodyDefault,
                  ),
                ),
              ],
            ),
          ],
        );
        final err = state.floorError;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            title('Nhập cấu hình tính toán'),
            const SizedBox(height: 16),
            ratio(
              'Tỷ lệ giá niêm yết',
              controllers.listMargin,
              cubit.onListMargin,
              state.calculatedListPrice,
              const Key('input_custom_list_margin'),
            ),
            const SizedBox(height: 16),
            ratio(
              'Tỷ lệ giá sàn',
              controllers.floorMargin,
              cubit.onFloorMargin,
              state.calculatedFloorPrice,
              const Key('input_custom_floor_margin'),
            ),
            if (err != null) BandFieldError(err, key: const Key('txt_floor_error')),
            divider,
            row('Giá niêm yết (dự kiến)', bandMoney(state.calculatedListPrice), bold: true),
            const SizedBox(height: 12),
            row('Giá sàn (dự kiến)', bandMoney(state.calculatedFloorPrice), bold: true),
            const SizedBox(height: 16),
            BandNoteBox(bandFooterNote(state)!),
          ],
        );
      case PriceBandCalculationType.manual:
        Widget money(
          String label,
          TextEditingController c,
          ValueChanged<int?> on,
          Key key, {
          String? error,
        }) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(flex: 2, child: VText(label, variant: VTextVariant.bodyDefault)),
                const SizedBox(width: 16),
                Expanded(
                  flex: 3,
                  child: KeyedSubtree(
                    key: key,
                    child: BandMoneyField(controller: c, onChanged: on, invalid: error != null),
                  ),
                ),
              ],
            ),
            if (error != null) BandFieldError(error, key: const Key('txt_floor_error')),
          ],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            title('Nhập giá thủ công'),
            const SizedBox(height: 16),
            money(
              'Giá niêm yết',
              controllers.listPrice,
              cubit.updateManualListPrice,
              const Key('input_manual_list_price'),
            ),
            const SizedBox(height: 16),
            money(
              'Giá sàn',
              controllers.floorPrice,
              cubit.updateManualFloorPrice,
              const Key('input_manual_floor_price'),
              error: state.floorError,
            ),
            const SizedBox(height: 16),
            BandNoteBox(bandFooterNote(state)!),
          ],
        );
    }
  }
}
