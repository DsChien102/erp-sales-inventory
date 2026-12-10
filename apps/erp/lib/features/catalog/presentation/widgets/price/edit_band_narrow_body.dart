import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../logic/edit_product_unit_price_band_cubit.dart';
import '../../../logic/edit_product_unit_price_band_state.dart';
import '../../../logic/product_price_view.dart';
import 'edit_band_controllers.dart';
import 'edit_band_parts.dart';
import 'product_segmented_choice.dart';

/// SP-13 iPhone (← `editBandMobile`, `.t2ek*`).
class EditBandNarrowBody extends StatelessWidget {
  const EditBandNarrowBody({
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
    final sg = state.suggestion;
    final base = sg.basePrice;

    Widget h(String t, {double top = 20}) => Padding(
      padding: EdgeInsets.fromLTRB(4, top, 4, 8),
      child: VText(
        t,
        variant: VTextVariant.bodySmall,
        color: colors.textSecondary,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
    Widget list(List<Widget> rows) => Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++)
            DecoratedBox(
              decoration: BoxDecoration(
                border: i == 0 ? null : Border(top: BorderSide(color: colors.borderDefault)),
              ),
              child: rows[i],
            ),
        ],
      ),
    );
    Widget result(String l, int? price) => Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VText(
                  l,
                  variant: VTextVariant.bodyDefault,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (percentOverBase(price, base) case final p?)
                  VText(p, variant: VTextVariant.caption, color: colors.textSecondary),
              ],
            ),
          ),
          const SizedBox(width: 12),
          VText(
            bandMoney(price),
            variant: VTextVariant.bodyDefault,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
    Widget note(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VIcon(icon: VIcons.info, size: 16, color: colors.textMuted),
          const SizedBox(width: 8),
          Expanded(
            child: VText(t, variant: VTextVariant.caption, color: colors.textSecondary),
          ),
        ],
      ),
    );

    final List<Widget> detail;
    switch (type) {
      case PriceBandCalculationType.storeRule:
        final why = storeRuleUnavailableMessage(state);
        detail = [
          h('Giá áp dụng'),
          if (why != null)
            Container(
              key: const Key('txt_store_rule_unavailable'),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: VColors.neutral50,
                border: Border.all(color: colors.borderDefault),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VIcon(icon: VIcons.info, size: 16, color: colors.textMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: VText(
                      why,
                      variant: VTextVariant.bodyDefault,
                      color: colors.textSecondary,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            )
          else
            list([
              result('Giá niêm yết', sg.suggestedListBeforeVat),
              result('Giá sàn', sg.suggestedFloorBeforeVat),
            ]),
          const SizedBox(key: Key('wgt_e06_u02_fr03_01')),
        ];
      case PriceBandCalculationType.customConfig:
        Widget col(String l, TextEditingController c, ValueChanged<double?> on, Key key) =>
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: VText(
                      l,
                      variant: VTextVariant.bodySmall,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  KeyedSubtree(
                    key: key,
                    child: BandPercentField(
                      controller: c,
                      onChanged: on,
                      invalid: state.floorError != null && c == controllers.floorMargin,
                    ),
                  ),
                ],
              ),
            );
        final err = state.floorError;
        detail = [
          h('Tỷ lệ so với giá cơ sở'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              col(
                'Giá niêm yết',
                controllers.listMargin,
                cubit.onListMargin,
                const Key('input_custom_list_margin'),
              ),
              const SizedBox(width: 12),
              col(
                'Giá sàn',
                controllers.floorMargin,
                cubit.onFloorMargin,
                const Key('input_custom_floor_margin'),
              ),
            ],
          ),
          if (err != null)
            BandFieldError(
              err,
              key: const Key('txt_floor_error'),
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            ),
          h('Giá dự kiến'),
          list([
            result('Giá niêm yết', state.calculatedListPrice),
            result('Giá sàn', state.calculatedFloorPrice),
          ]),
          note(bandFooterNote(state)!),
        ];
      case PriceBandCalculationType.manual:
        Widget input(
          String l,
          TextEditingController c,
          ValueChanged<int?> on,
          Key key, {
          bool invalid = false,
        }) => Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Flexible(
                child: VText(
                  l,
                  variant: VTextVariant.bodyDefault,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 170),
                  child: KeyedSubtree(
                    key: key,
                    child: BandMoneyField(controller: c, onChanged: on, invalid: invalid),
                  ),
                ),
              ),
            ],
          ),
        );
        final err = state.floorError;
        detail = [
          h('Giá nhập'),
          list([
            input(
              'Giá niêm yết',
              controllers.listPrice,
              cubit.updateManualListPrice,
              const Key('input_manual_list_price'),
            ),
            input(
              'Giá sàn',
              controllers.floorPrice,
              cubit.updateManualFloorPrice,
              const Key('input_manual_floor_price'),
              invalid: err != null,
            ),
            if (err != null)
              BandFieldError(
                err,
                key: const Key('txt_floor_error'),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              ),
          ]),
          note(bandFooterNote(state)!),
        ];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.borderDefault),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Giá cơ sở ',
                        style: VTypography.bodyDefault.copyWith(color: colors.textSecondary),
                      ),
                      TextSpan(
                        text: '/ 1 ${unitName.toLowerCase()}',
                        style: VTypography.caption.copyWith(color: colors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: VText(
                  base > 0 ? bandMoney(base) : '—',
                  variant: VTextVariant.bodyDefault,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
        h('Cách tính'),
        ProductSegmentedChoice<PriceBandCalculationType>(
          key: const Key('seg_price_band_type'),
          style: ProductSegmentStyle.iphone,
          options: bandSegmentOptions(ProductSegmentStyle.iphone),
          selected: type,
          onChanged: cubit.changeCalculationType,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: VText(
            bandTypeDescription(type),
            variant: VTextVariant.bodySmall,
            color: colors.textSecondary,
          ),
        ),
        ...detail,
      ],
    );
  }
}
