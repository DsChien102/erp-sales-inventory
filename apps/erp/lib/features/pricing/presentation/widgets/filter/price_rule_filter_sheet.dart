import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../logic/price_rule_filter_preview_cubit.dart';
import '../../../logic/price_rule_list_filters.dart';
import '../../../logic/price_rule_list_view.dart';
import 'pricing_segmented_choice.dart';

/// PR-02 Bộ lọc giá riêng — sheet iPhone (`app/list.js:179-203`, `.t4mf*`; Q6, Q7).
class PriceRuleFilterSheet extends StatelessWidget {
  const PriceRuleFilterSheet({super.key});

  static Future<PriceRuleAdvancedFilter?> show(
    BuildContext context, {
    required PriceRuleFilterPreviewCubit Function() createPreview,
  }) {
    return showVBottomSheet<PriceRuleAdvancedFilter>(
      context: context,
      title: null,
      semanticLabel: 'Bộ lọc giá riêng',
      child: BlocProvider(
        create: (_) => createPreview(),
        child: const PriceRuleFilterSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return BlocBuilder<PriceRuleFilterPreviewCubit, PriceRuleFilterPreviewState>(
      builder: (context, state) {
        final cubit = context.read<PriceRuleFilterPreviewCubit>();
        final draft = state.draft;
        final hasActive = draft.activeCount > 0;
        final ctaLabel = state.count != null ? 'Xem ${state.count} giá riêng' : 'Xem kết quả';

        return Column(
          key: const Key('price_rule_filter_sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8), // t4.css:862
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Opacity(
                        opacity: hasActive ? 1.0 : 0.4, // t4.css:865
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            key: const Key('btn_price_rule_filter_reset'),
                            onTap: hasActive ? cubit.reset : null,
                            borderRadius: BorderRadius.circular(VRadius.input),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: 44, // t4.css:864
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8, // t4.css:864
                                ),
                                child: Center(
                                  widthFactor: 1,
                                  child: Text(
                                    'Đặt lại',
                                    style: VTypography.bodyDefault.copyWith(
                                      fontSize: 15, // t4.css:864
                                      fontWeight: FontWeight.w600,
                                      color: colors.textBrand,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Semantics(
                    header: true,
                    child: Text(
                      'Bộ lọc',
                      style: VTypography.headingH3.copyWith(
                        fontSize: 17, // t4.css:863
                        height: 24 / 17,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Semantics(
                        button: true,
                        label: 'Đóng',
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            key: const Key('btn_price_rule_filter_close'),
                            onTap: () => Navigator.of(context).pop(),
                            borderRadius: BorderRadius.circular(VRadius.pill),
                            child: SizedBox(
                              width: 44, // t4.css:866
                              height: 44,
                              child: Center(
                                child: VIcon(
                                  icon: VIcons.close,
                                  size: 22, // t4.css:866
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), // t4.css:867
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < priceRuleFilterGroups.length; i++)
                      _FilterGroupSection(
                        group: priceRuleFilterGroups[i],
                        draft: draft,
                        showTopBorder: i > 0,
                        onSelect: (value) => cubit.select(
                          withGroupValue(
                            cubit.state.draft,
                            priceRuleFilterGroups[i].keyName,
                            value,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), // t4.css:875
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.borderDefault)),
              ),
              child: SizedBox(
                height: 48, // t4.css:876
                child: VButton(
                  key: const Key('btn_price_rule_filter_apply'),
                  label: ctaLabel,
                  fullWidth: true,
                  onPressed: () => Navigator.of(context).pop(draft),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FilterGroupSection extends StatelessWidget {
  const _FilterGroupSection({
    required this.group,
    required this.draft,
    required this.showTopBorder,
    required this.onSelect,
  });

  final PriceRuleFilterGroup group;
  final PriceRuleAdvancedFilter draft;
  final bool showTopBorder;
  final ValueChanged<Object?> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final selected = groupValue(draft, group.keyName);
    final options = [
      for (final opt in group.options) (opt.$1, opt.$2),
    ];

    Key keyFor(Object? value) =>
        ValueKey('price_rule_filter_${group.keyName}_${_valueSuffix(value)}');

    final isTwoRowStatus = group.keyName == 'status' && options.length > 3;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12), // t4.css:868
      decoration: showTopBorder
          ? BoxDecoration(
              border: Border(top: BorderSide(color: colors.borderDefault)),
            )
          : null,
      child: Semantics(
        container: true,
        label: group.title,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              group.title,
              style: VTypography.bodySmall.copyWith(
                height: 18 / 13, // t4.css:870 (13px / 18px)
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8), // t4.css:870
            if (isTwoRowStatus) ...[
              PricingSegmentedChoice<Object?>(
                options: options.sublist(0, 3),
                selected: selected,
                onChanged: onSelect,
                style: PricingSegmentStyle.narrow,
                optionKeyBuilder: keyFor,
              ),
              const SizedBox(height: 6), // t4.css:872
              PricingSegmentedChoice<Object?>(
                options: options.sublist(3),
                selected: selected,
                onChanged: onSelect,
                style: PricingSegmentStyle.narrow,
                optionKeyBuilder: keyFor,
              ),
            ] else
              PricingSegmentedChoice<Object?>(
                options: options,
                selected: selected,
                onChanged: onSelect,
                style: PricingSegmentStyle.narrow,
                optionKeyBuilder: keyFor,
              ),
          ],
        ),
      ),
    );
  }
}

String _valueSuffix(Object? value) {
  if (value == null) return 'all';
  if (value is Enum) return value.name;
  return value.toString();
}
