import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../logic/price_rule_list_filters.dart';
import '../../../logic/price_rule_list_view.dart';
import 'price_rule_sort_menu.dart' show kPricingMenuShadowGutter;
import 'pricing_filter_panel_frame.dart';
import 'pricing_segmented_choice.dart';

/// PR-02 Bảng nổi bộ lọc giá riêng trên web neo dưới nút "Bộ lọc" (`app/list-web.js:100-126`, `.t4wf*`; Q8).
class PriceRuleFilterPanelAnchor extends StatefulWidget {
  const PriceRuleFilterPanelAnchor({
    super.key,
    required this.applied,
    required this.onApply,
    required this.builder,
  });

  final PriceRuleAdvancedFilter applied;
  final ValueChanged<PriceRuleAdvancedFilter> onApply;
  final Widget Function(BuildContext context, MenuController controller) builder;

  @override
  State<PriceRuleFilterPanelAnchor> createState() => _PriceRuleFilterPanelAnchorState();
}

class _PriceRuleFilterPanelAnchorState extends State<PriceRuleFilterPanelAnchor> {
  final MenuController _controller = MenuController();
  int _openGeneration = 0;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      controller: _controller,
      consumeOutsideTap: true,
      // Không cắt bóng tự vẽ của khung (T4-F2 R3).
      clipBehavior: Clip.none,
      onOpen: () => setState(() => _openGeneration++),
      // t4.css:520 (top 210 - 203 = 7); lùi trái phần lề chừa bóng.
      alignmentOffset: Offset(-kPricingMenuShadowGutter.left, 7),
      style: const MenuStyle(
        alignment: AlignmentDirectional.bottomStart,
        padding: WidgetStatePropertyAll(EdgeInsets.zero),
        backgroundColor: WidgetStatePropertyAll(Colors.transparent),
        shadowColor: WidgetStatePropertyAll(Colors.transparent),
        surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
        elevation: WidgetStatePropertyAll(0),
        side: WidgetStatePropertyAll(BorderSide.none),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
      ),
      menuChildren: [
        Padding(
          padding: kPricingMenuShadowGutter,
          child: PriceRuleFilterPanel(
            key: ValueKey(_openGeneration),
            applied: widget.applied,
            onApply: (draft) {
              _controller.close();
              widget.onApply(draft);
            },
          ),
        ),
      ],
      builder: (context, controller, _) => widget.builder(context, controller),
    );
  }
}

/// Thân bảng nổi bộ lọc web giữ nháp trong `State` (Q8).
class PriceRuleFilterPanel extends StatefulWidget {
  const PriceRuleFilterPanel({
    super.key,
    required this.applied,
    required this.onApply,
  });

  final PriceRuleAdvancedFilter applied;
  final ValueChanged<PriceRuleAdvancedFilter> onApply;

  @override
  State<PriceRuleFilterPanel> createState() => _PriceRuleFilterPanelState();
}

class _PriceRuleFilterPanelState extends State<PriceRuleFilterPanel> {
  late PriceRuleAdvancedFilter _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.applied;
  }

  @override
  Widget build(BuildContext context) {
    final windowWidth = MediaQuery.sizeOf(context).width;
    final panelWidth = math.min(680.0, windowWidth - 32.0); // t4.css:520, Q8

    return PricingFilterPanelFrame(
      panelKey: const Key('price_rule_filter_panel'),
      width: panelWidth,
      labelWidth: 150, // t4.css:524
      semanticLabel: 'Bộ lọc giá riêng',
      activeCount: _draft.activeCount,
      resetButtonKey: const Key('btn_price_rule_filter_reset'),
      applyButtonKey: const Key('btn_price_rule_filter_apply'),
      onReset: () => setState(() => _draft = PriceRuleAdvancedFilter.empty),
      onApply: () => widget.onApply(_draft),
      rows: [
        for (final group in priceRuleFilterGroups)
          (
            group.title,
            PricingSegmentedChoice<Object?>(
              options: [
                for (final opt in group.options) (opt.$1, opt.$3),
              ],
              selected: groupValue(_draft, group.keyName),
              onChanged: (value) => setState(() {
                _draft = withGroupValue(_draft, group.keyName, value);
              }),
              style: PricingSegmentStyle.wide,
              semanticLabel: group.title,
              optionKeyBuilder: (value) => ValueKey(
                'price_rule_filter_${group.keyName}_${_valueSuffix(value)}',
              ),
            ),
          ),
      ],
    );
  }
}

String _valueSuffix(Object? value) {
  if (value == null) return 'all';
  if (value is Enum) return value.name;
  return value.toString();
}
