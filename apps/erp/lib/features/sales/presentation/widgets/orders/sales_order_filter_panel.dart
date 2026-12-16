import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_order_list_filters.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'sales_order_list_parts.dart';

/// Q21: Bảng lọc nổi 660 px dưới nút "Bộ lọc" trên web (← `.t5of`, t5.css:1277-1291).
class SalesOrderFilterPanel extends StatefulWidget {
  const SalesOrderFilterPanel({
    super.key,
    required this.initial,
    required this.onApply,
    required this.onDismiss,
  });

  final SalesOrderListFilters initial;
  final ValueChanged<SalesOrderListFilters> onApply;
  final VoidCallback onDismiss;

  @override
  State<SalesOrderFilterPanel> createState() => _SalesOrderFilterPanelState();
}

class _SalesOrderFilterPanelState extends State<SalesOrderFilterPanel> {
  late SalesOrderListFilters _draft = widget.initial;

  @override
  void didUpdateWidget(covariant SalesOrderFilterPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initial != widget.initial) {
      _draft = widget.initial;
    }
  }

  void _reset() {
    setState(() => _draft = const SalesOrderListFilters.none());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final activeCount = _draft.activeCount;

    return Focus(
      autofocus: true,
      onKeyEvent: (_, event) {
        if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.escape) {
          widget.onDismiss();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Semantics(
        scopesRoute: true,
        explicitChildNodes: true,
        label: 'Bộ lọc đơn hàng',
        child: Container(
          key: const Key('wgt_sales_order_filter'),
          width: 660, // t5.css:1277
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(VRadius.card),
            border: Border.all(color: colors.borderDefault),
            boxShadow: const [
              BoxShadow(
                offset: Offset(0, 4),
                blurRadius: 12,
                color: Color.fromRGBO(14, 17, 22, 0.08), // t5.css:1277
              ),
              BoxShadow(
                offset: Offset(0, 16),
                blurRadius: 40,
                color: Color.fromRGBO(14, 17, 22, 0.12), // t5.css:1277
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8), // t5.css:1279
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _groupRow<SalesOrderListTimeFilter>(
                        title: 'Thời gian',
                        groupKey: 'time',
                        values: SalesOrderListTimeFilter.values,
                        selected: _draft.time,
                        labelOf: OrderFilterLabels.time,
                        onSelect: (v) => setState(() => _draft = _draft.copyWith(time: v)),
                      ),
                      _groupRow<SalesOrderListLifecycleFilter>(
                        title: 'Trạng thái đơn',
                        groupKey: 'lifecycle',
                        values: SalesOrderListLifecycleFilter.values,
                        selected: _draft.lifecycle,
                        labelOf: OrderFilterLabels.lifecycle,
                        onSelect: (v) => setState(() => _draft = _draft.copyWith(lifecycle: v)),
                      ),
                      _groupRow<SalesOrderListSettlementFilter>(
                        title: 'Thanh toán',
                        groupKey: 'settlement',
                        values: SalesOrderListSettlementFilter.values,
                        selected: _draft.settlement,
                        labelOf: OrderFilterLabels.settlement,
                        onSelect: (v) => setState(() => _draft = _draft.copyWith(settlement: v)),
                      ),
                      _groupRow<SalesOrderListPostSaleFilter>(
                        title: 'Sau bán',
                        groupKey: 'postSale',
                        values: SalesOrderListPostSaleFilter.values,
                        selected: _draft.postSale,
                        labelOf: OrderFilterLabels.postSale,
                        onSelect: (v) => setState(() => _draft = _draft.copyWith(postSale: v)),
                      ),
                      _groupRow<SalesOrderListEInvoiceFilter>(
                        title: 'Hóa đơn điện tử',
                        groupKey: 'eInvoice',
                        values: SalesOrderListEInvoiceFilter.values,
                        selected: _draft.eInvoice,
                        labelOf: OrderFilterLabels.eInvoice,
                        onSelect: (v) => setState(() => _draft = _draft.copyWith(eInvoice: v)),
                        isLast: true,
                      ),
                    ],
                  ),
                ),
              ),
              // .t5of-foot (t5.css:1287-1290)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: colors.borderDefault)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Đang chọn $activeCount bộ lọc',
                        style: VTypography.bodySmall.copyWith(
                          height: 20 / 13,
                          fontWeight: FontWeight.w500,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 40,
                      child: VButton(
                        key: const Key('btn_sales_order_filter_reset'),
                        label: 'Đặt lại',
                        variant: VButtonVariant.tertiary,
                        onPressed: _reset,
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 40,
                      child: VButton(
                        key: const Key('btn_sales_order_filter_apply'),
                        label: 'Áp dụng',
                        onPressed: () => widget.onApply(_draft),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _groupRow<T extends Enum>({
    required String title,
    required String groupKey,
    required List<T> values,
    required T selected,
    required String Function(T) labelOf,
    required ValueChanged<T> onSelect,
    bool isLast = false,
  }) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10), // t5.css:1280
      decoration: BoxDecoration(
        border: isLast ? null : Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 150, // t5.css:1280
            child: Text(
              title,
              style: VTypography.bodyDefault.copyWith(
                height: 20 / 14,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: _FilterSegment<T>(
                groupKey: groupKey,
                values: values,
                selected: selected,
                labelOf: labelOf,
                onSelect: onSelect,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterSegment<T extends Enum> extends StatelessWidget {
  const _FilterSegment({
    required this.groupKey,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelect,
  });

  final String groupKey;
  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.all(3), // t5.css:1283
      decoration: BoxDecoration(
        color: VColors.neutral50,
        borderRadius: BorderRadius.circular(VRadius.input),
        border: Border.all(color: colors.borderStrong),
      ),
      child: Wrap(
        spacing: 2, // t5.css:1283
        runSpacing: 2,
        children: [
          for (final v in values)
            Builder(
              builder: (_) {
                final isOn = v == selected;
                return Semantics(
                  button: true,
                  selected: isOn,
                  child: GestureDetector(
                    key: Key('opt_sales_order_filter_${groupKey}_${v.name}'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelect(v),
                    child: Container(
                      height: 30, // t5.css:1284
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: isOn
                          ? BoxDecoration(
                              color: colors.surface,
                              borderRadius: BorderRadius.circular(6),
                              boxShadow: [
                                const BoxShadow(
                                  offset: Offset(0, 1),
                                  blurRadius: 2,
                                  color: Color.fromRGBO(14, 17, 22, 0.08),
                                ),
                                BoxShadow(
                                  spreadRadius: 1,
                                  color: colors.borderDefault,
                                ),
                              ],
                            )
                          : null,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            labelOf(v),
                            style: VTypography.bodySmall.copyWith(
                              height: 1.0,
                              fontWeight: FontWeight.w600,
                              color: isOn ? colors.textBrand : colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
