import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_order_list_filters.dart';
import 'package:flutter/material.dart';

import 'sales_order_list_parts.dart';

/// Q7, Q22: Mở sheet lọc đơn hàng trên iPhone (`showVBottomSheet` dùng navigator nhánh).
Future<SalesOrderListFilters?> showSalesOrderFilterSheet(
  BuildContext context, {
  required SalesOrderListFilters initial,
  required int? initialCount,
  required Future<int?> Function(SalesOrderListFilters) count,
}) {
  return showVBottomSheet<SalesOrderListFilters>(
    context: context,
    child: _SalesOrderFilterSheet(
      initial: initial,
      initialCount: initialCount,
      count: count,
    ),
  );
}

class _SalesOrderFilterSheet extends StatefulWidget {
  const _SalesOrderFilterSheet({
    required this.initial,
    required this.initialCount,
    required this.count,
  });

  final SalesOrderListFilters initial;
  final int? initialCount;
  final Future<int?> Function(SalesOrderListFilters) count;

  @override
  State<_SalesOrderFilterSheet> createState() => _SalesOrderFilterSheetState();
}

class _SalesOrderFilterSheetState extends State<_SalesOrderFilterSheet> {
  late SalesOrderListFilters _draft = widget.initial;
  late int? _count = widget.initialCount;
  Timer? _debounce;
  int _seq = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _update(SalesOrderListFilters next) {
    if (next == _draft) return;
    final seq = ++_seq;
    _debounce?.cancel();
    setState(() {
      _draft = next;
      _count = null;
    });
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      final result = await widget.count(next);
      if (!mounted || seq != _seq) return;
      setState(() => _count = result);
    });
  }

  void _reset() {
    _update(const SalesOrderListFilters.none());
  }

  void _apply() {
    Navigator.of(context).pop(_draft);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final applyLabel = _count == null ? 'Xem đơn hàng' : 'Xem $_count đơn hàng';

    return ConstrainedBox(
      key: const Key('wgt_sales_order_filter'),
      constraints: const BoxConstraints(maxHeight: 640), // t5.css:1931
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // .t5fq-head (t5.css:1933-1935)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Bộ lọc',
                    style: TextStyle(
                      fontSize: 17, // t5.css:1934
                      height: 22 / 17,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                GestureDetector(
                  key: const Key('btn_sales_order_filter_reset'),
                  behavior: HitTestBehavior.opaque,
                  onTap: _reset,
                  child: Container(
                    height: 32, // t5.css:1935
                    alignment: Alignment.center,
                    child: Text(
                      'Đặt lại',
                      style: VTypography.bodyDefault.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.textBrand,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // .t5fq-scroll (t5.css:1936-1940)
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _groupTitle('Thời gian'),
                  _chipWrap<SalesOrderListTimeFilter>(
                    groupKey: 'time',
                    values: SalesOrderListTimeFilter.values,
                    selected: _draft.time,
                    labelOf: OrderFilterLabels.time,
                    onSelect: (v) => _update(_draft.copyWith(time: v)),
                  ),
                  _groupTitle('Trạng thái đơn'),
                  _chipWrap<SalesOrderListLifecycleFilter>(
                    groupKey: 'lifecycle',
                    values: SalesOrderListLifecycleFilter.values,
                    selected: _draft.lifecycle,
                    labelOf: OrderFilterLabels.lifecycle,
                    onSelect: (v) => _update(_draft.copyWith(lifecycle: v)),
                  ),
                  _groupTitle('Thanh toán'),
                  _chipWrap<SalesOrderListSettlementFilter>(
                    groupKey: 'settlement',
                    values: SalesOrderListSettlementFilter.values,
                    selected: _draft.settlement,
                    labelOf: OrderFilterLabels.settlement,
                    onSelect: (v) => _update(_draft.copyWith(settlement: v)),
                  ),
                  _groupTitle('Sau bán'),
                  _chipWrap<SalesOrderListPostSaleFilter>(
                    groupKey: 'postSale',
                    values: SalesOrderListPostSaleFilter.values,
                    selected: _draft.postSale,
                    labelOf: OrderFilterLabels.postSale,
                    onSelect: (v) => _update(_draft.copyWith(postSale: v)),
                  ),
                  _groupTitle('Hóa đơn điện tử'),
                  _chipWrap<SalesOrderListEInvoiceFilter>(
                    groupKey: 'eInvoice',
                    values: SalesOrderListEInvoiceFilter.values,
                    selected: _draft.eInvoice,
                    labelOf: OrderFilterLabels.eInvoice,
                    onSelect: (v) => _update(_draft.copyWith(eInvoice: v)),
                  ),
                ],
              ),
            ),
          ),
          // .t5fq-foot (t5.css:1941-1942)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(top: BorderSide(color: colors.borderDefault)),
            ),
            child: SizedBox(
              height: 44, // t5.css:1942
              child: VButton(
                key: const Key('btn_sales_order_filter_apply'),
                label: applyLabel,
                fullWidth: true,
                onPressed: _apply,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _groupTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 10, 0, 6), // t5.css:1937
      child: Text(
        title,
        style: VTypography.caption.copyWith(
          height: 16 / 12,
          fontWeight: FontWeight.w600,
          color: context.vColors.textSecondary,
        ),
      ),
    );
  }

  Widget _chipWrap<T extends Enum>({
    required String groupKey,
    required List<T> values,
    required T selected,
    required String Function(T) labelOf,
    required ValueChanged<T> onSelect,
  }) {
    final colors = context.vColors;
    return Wrap(
      spacing: 6, // t5.css:1938
      runSpacing: 6,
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
                    height: 30, // t5.css:1939
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: isOn ? colors.textPrimary : colors.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isOn ? colors.textPrimary : colors.borderDefault,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          labelOf(v),
                          style: VTypography.bodySmall.copyWith(
                            height: 1.0,
                            fontWeight: FontWeight.w600,
                            color: isOn ? colors.surface : colors.textSecondary,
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
    );
  }
}
