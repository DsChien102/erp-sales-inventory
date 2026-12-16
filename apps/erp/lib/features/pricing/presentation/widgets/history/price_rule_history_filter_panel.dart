import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../logic/price_rule_history_filter.dart';
import '../filter/price_rule_sort_menu.dart' show kPricingMenuShadowGutter;
import '../filter/pricing_filter_panel_frame.dart';
import '../filter/pricing_segmented_choice.dart';

/// Bảng nổi bộ lọc lịch sử trên web neo dưới nút "Bộ lọc" (`history-web.js:63-74`, T4-F6 Q21).
class PriceRuleHistoryFilterPanelAnchor extends StatefulWidget {
  const PriceRuleHistoryFilterPanelAnchor({
    super.key,
    required this.applied,
    required this.onApply,
    required this.builder,
  });

  final PriceRuleHistoryFilter applied;
  final void Function(PriceRuleHistoryType, PriceRuleHistoryTime) onApply;
  final Widget Function(BuildContext context, MenuController controller) builder;

  @override
  State<PriceRuleHistoryFilterPanelAnchor> createState() =>
      _PriceRuleHistoryFilterPanelAnchorState();
}

class _PriceRuleHistoryFilterPanelAnchorState extends State<PriceRuleHistoryFilterPanelAnchor> {
  final MenuController _controller = MenuController();
  int _openGeneration = 0;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      controller: _controller,
      consumeOutsideTap: true,
      clipBehavior: Clip.none,
      onOpen: () => setState(() => _openGeneration++),
      // t4.css:787: bảng 483…1123 ở 1280; nút "Bộ lọc" phải ≈ 1004, đáy 174
      // ⇒ dx = 1123 - 1004 - 640 = -521 (lùi thêm gutter trái để căn đúng khung), dy = 8.
      alignmentOffset: Offset(-521 - kPricingMenuShadowGutter.left, 8),
      style: const MenuStyle(
        alignment: AlignmentDirectional.bottomEnd,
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
          child: _PriceRuleHistoryFilterPanel(
            key: ValueKey(_openGeneration),
            initialType: widget.applied.type,
            initialTime: widget.applied.time,
            onApply: (type, time) {
              _controller.close();
              widget.onApply(type, time);
            },
          ),
        ),
      ],
      builder: (context, controller, _) => widget.builder(context, controller),
    );
  }
}

class _PriceRuleHistoryFilterPanel extends StatefulWidget {
  const _PriceRuleHistoryFilterPanel({
    super.key,
    required this.initialType,
    required this.initialTime,
    required this.onApply,
  });

  final PriceRuleHistoryType initialType;
  final PriceRuleHistoryTime initialTime;
  final void Function(PriceRuleHistoryType, PriceRuleHistoryTime) onApply;

  @override
  State<_PriceRuleHistoryFilterPanel> createState() => _PriceRuleHistoryFilterPanelState();
}

class _PriceRuleHistoryFilterPanelState extends State<_PriceRuleHistoryFilterPanel> {
  late PriceRuleHistoryType _type;
  late PriceRuleHistoryTime _time;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
    _time = widget.initialTime;
  }

  int get _activeCount =>
      (_type != PriceRuleHistoryType.all ? 1 : 0) + (_time != PriceRuleHistoryTime.all ? 1 : 0);

  @override
  Widget build(BuildContext context) {
    final windowWidth = MediaQuery.sizeOf(context).width;
    final panelWidth = math.min(640.0, windowWidth - 32.0); // t4.css:787

    return PricingFilterPanelFrame(
      panelKey: const Key('price_rule_history_filter_panel'),
      width: panelWidth,
      labelWidth: 130, // t4.css:788
      semanticLabel: 'Bộ lọc lịch sử',
      activeCount: _activeCount,
      resetButtonKey: const Key('btn_price_rule_history_filter_reset'),
      applyButtonKey: const Key('btn_price_rule_history_filter_apply'),
      onReset: () => setState(() {
        _type = PriceRuleHistoryType.all;
        _time = PriceRuleHistoryTime.all;
      }),
      onApply: () => widget.onApply(_type, _time),
      rows: [
        (
          'Loại hoạt động',
          PricingSegmentedChoice<PriceRuleHistoryType>(
            options: [
              for (final t in PriceRuleHistoryType.values) (t, t.label),
            ],
            selected: _type,
            onChanged: (v) => setState(() => _type = v),
            style: PricingSegmentStyle.wide,
            semanticLabel: 'Loại hoạt động',
            optionKeyBuilder: (v) => ValueKey('price_rule_history_filter_type_${v.name}'),
          ),
        ),
        (
          'Thời gian',
          PricingSegmentedChoice<PriceRuleHistoryTime>(
            options: [
              for (final t in PriceRuleHistoryTime.values) (t, t.label),
            ],
            selected: _time,
            onChanged: (v) => setState(() => _time = v),
            style: PricingSegmentStyle.wide,
            semanticLabel: 'Thời gian',
            optionKeyBuilder: (v) => ValueKey('price_rule_history_filter_time_${v.name}'),
          ),
        ),
      ],
    );
  }
}
