import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../logic/price_rule_history_filter.dart';

/// D-03 SG-06 — Filter bottom sheet cho lịch sử giá riêng (T4-F6 Q22).
class PriceRuleHistoryFilterSheet extends StatefulWidget {
  const PriceRuleHistoryFilterSheet({
    super.key,
    required this.initialType,
    required this.initialTime,
    required this.onApply,
  });

  final PriceRuleHistoryType initialType;
  final PriceRuleHistoryTime initialTime;
  final ValueChanged<({PriceRuleHistoryType type, PriceRuleHistoryTime time})>
  onApply;

  static Future<({PriceRuleHistoryType type, PriceRuleHistoryTime time})?> show(
    BuildContext context, {
    required PriceRuleHistoryType type,
    required PriceRuleHistoryTime time,
  }) {
    return showVBottomSheet<
      ({PriceRuleHistoryType type, PriceRuleHistoryTime time})
    >(
      context: context,
      semanticLabel: 'Bộ lọc lịch sử giá riêng',
      child: PriceRuleHistoryFilterSheet(
        initialType: type,
        initialTime: time,
        onApply: (result) => Navigator.of(context).pop(result),
      ),
    );
  }

  @override
  State<PriceRuleHistoryFilterSheet> createState() =>
      _PriceRuleHistoryFilterSheetState();
}

class _PriceRuleHistoryFilterSheetState
    extends State<PriceRuleHistoryFilterSheet> {
  late PriceRuleHistoryType _type;
  late PriceRuleHistoryTime _time;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
    _time = widget.initialTime;
  }

  void _reset() {
    setState(() {
      _type = PriceRuleHistoryType.all;
      _time = PriceRuleHistoryTime.all;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Material(
      color: Colors.transparent,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            VSpacing.space4,
            VSpacing.space2,
            VSpacing.space4,
            VSpacing.space4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              VText(
                'Bộ lọc lịch sử',
                variant: VTextVariant.headingH3,
                style: const TextStyle(fontWeight: FontWeight.w700),
                color: colors.textPrimary,
              ),
              const VGap.md(),
              _FilterGroup<PriceRuleHistoryType>(
                title: 'Loại hoạt động',
                options: PriceRuleHistoryType.values,
                labelOf: (v) => v.label,
                selected: _type,
                onSelected: (val) => setState(() => _type = val),
              ),
              const VGap.md(),
              _FilterGroup<PriceRuleHistoryTime>(
                title: 'Thời gian',
                options: PriceRuleHistoryTime.values,
                labelOf: (v) => v.label,
                selected: _time,
                onSelected: (val) => setState(() => _time = val),
              ),
              const VGap.lg(),
              Row(
                children: [
                  Expanded(
                    child: VButton(
                      label: 'Đặt lại',
                      variant: VButtonVariant.secondary,
                      fullWidth: true,
                      onPressed: () {
                        _reset();
                        widget.onApply((
                          type: PriceRuleHistoryType.all,
                          time: PriceRuleHistoryTime.all,
                        ));
                      },
                    ),
                  ),
                  const VGap.horizontalMd(),
                  Expanded(
                    child: VButton(
                      label: 'Áp dụng',
                      variant: VButtonVariant.primary,
                      fullWidth: true,
                      onPressed: () =>
                          widget.onApply((type: _type, time: _time)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterGroup<T> extends StatelessWidget {
  const _FilterGroup({
    required this.title,
    required this.options,
    required this.labelOf,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final List<T> options;
  final String Function(T) labelOf;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VText(
          title,
          variant: VTextVariant.bodyDefault,
          style: const TextStyle(fontWeight: FontWeight.w600),
          color: colors.textPrimary,
        ),
        const VGap.xs(),
        Wrap(
          spacing: VSpacing.space2,
          runSpacing: VSpacing.space2,
          children: options.map((opt) {
            final isSelected = opt == selected;
            return VChip(
              label: labelOf(opt),
              isSelected: isSelected,
              tone: isSelected ? VComponentTone.primary : VComponentTone.neutral,
              onTap: () => onSelected(opt),
            );
          }).toList(),
        ),
      ],
    );
  }
}
