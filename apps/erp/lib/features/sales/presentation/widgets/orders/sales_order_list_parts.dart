import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_order_list_filters.dart';
import 'package:erp/features/sales/logic/sales_order_list_view.dart';
import 'package:flutter/material.dart';

/// Ô tìm kiếm dùng chung cho SG-08 iPhone (`dense: true`) và web (`dense: false`).
class OrderSearchField extends StatefulWidget {
  const OrderSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
    this.dense = true,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;
  final bool dense;

  @override
  State<OrderSearchField> createState() => _OrderSearchFieldState();
}

class _OrderSearchFieldState extends State<OrderSearchField> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocus);
    widget.controller.addListener(_handleText);
  }

  @override
  void didUpdateWidget(covariant OrderSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleText);
      widget.controller.addListener(_handleText);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocus)
      ..dispose();
    widget.controller.removeListener(_handleText);
    super.dispose();
  }

  void _handleFocus() {
    if (mounted) setState(() => _focused = _focusNode.hasFocus);
  }

  void _handleText() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasText = widget.controller.text.isNotEmpty;

    final bg = widget.dense
        ? (_focused ? colors.surface : VColors.neutral100) // t5.css:1901-1902
        : colors.surface;
    final borderColor = widget.dense
        ? (_focused ? colors.primary : Colors.transparent) // t5.css:1901-1902
        : (_focused ? colors.primary : colors.borderInput);
    final radius = BorderRadius.circular(widget.dense ? 10 : VRadius.input); // t5.css:1901

    return Container(
      height: 40, // t5.css:1901
      decoration: BoxDecoration(
        color: bg,
        borderRadius: radius,
        border: Border.all(color: borderColor),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          VIcon(
            icon: VIcons.search,
            size: 18,
            color: colors.textSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              textInputAction: TextInputAction.search,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              style: VTypography.bodyDefault.copyWith(
                color: colors.textPrimary,
                height: 1.2,
              ),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
                hintText: widget.hintText,
                hintStyle: VTypography.bodyDefault.copyWith(
                  color: colors.textMuted,
                  height: 1.2,
                ),
              ),
            ),
          ),
          if (hasText)
            Semantics(
              button: true,
              label: 'Xóa từ khóa tìm kiếm',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  widget.controller.clear();
                  widget.onClear();
                },
                child: Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: VIcon(
                    icon: VIcons.close,
                    size: 16,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Nhãn viên thanh toán trên dòng iPhone (Q16, ← `.t5ol-tag`, t5.css:1919-1921).
class OrderRowTag extends StatelessWidget {
  const OrderRowTag({super.key, required this.tag});

  final SalesOrderSettlementTag tag;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final (bg, fg) = switch (tag.tone) {
      SalesOrderTagTone.danger => (colors.dangerBg, colors.danger),
      SalesOrderTagTone.warning => (colors.warningBg, colors.warning),
      SalesOrderTagTone.success => (colors.successBg, colors.success),
      SalesOrderTagTone.muted => (VColors.neutral100, colors.textMuted),
    };
    return Container(
      height: 20, // t5.css:1919
      padding: const EdgeInsets.symmetric(horizontal: 8), // t5.css:1919
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        tag.label,
        style: TextStyle(
          fontSize: 11, // t5.css:1919
          height: 1.0,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

/// Nhãn cho 5 nhóm bộ lọc dùng chung giữa sheet iPhone và bảng lọc web.
abstract final class OrderFilterLabels {
  static String time(SalesOrderListTimeFilter value) => switch (value) {
    SalesOrderListTimeFilter.all => 'Tất cả',
    SalesOrderListTimeFilter.today => 'Hôm nay',
    SalesOrderListTimeFilter.last7Days => '7 ngày',
    SalesOrderListTimeFilter.last30Days => '30 ngày',
  };

  static String lifecycle(SalesOrderListLifecycleFilter value) => switch (value) {
    SalesOrderListLifecycleFilter.all => 'Tất cả',
    SalesOrderListLifecycleFilter.completed => 'Hoàn tất',
    SalesOrderListLifecycleFilter.cancelled => 'Đã hủy',
  };

  static String settlement(SalesOrderListSettlementFilter value) => switch (value) {
    SalesOrderListSettlementFilter.all => 'Tất cả',
    SalesOrderListSettlementFilter.paid => 'Đã thanh toán',
    SalesOrderListSettlementFilter.outstandingReceivable => 'Còn phải thu',
    SalesOrderListSettlementFilter.unpaid => 'Chưa thu',
  };

  static String postSale(SalesOrderListPostSaleFilter value) => switch (value) {
    SalesOrderListPostSaleFilter.all => 'Tất cả',
    SalesOrderListPostSaleFilter.hasReturnExchange => 'Có đổi/trả',
  };

  static String eInvoice(SalesOrderListEInvoiceFilter value) => switch (value) {
    SalesOrderListEInvoiceFilter.all => 'Tất cả',
    SalesOrderListEInvoiceFilter.pending => 'Chưa phát hành',
    SalesOrderListEInvoiceFilter.issued => 'Đã phát hành',
  };
}
