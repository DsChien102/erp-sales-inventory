import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dropdown.dart';
import 'package:flutter/material.dart';
import '../../patterns/inventory_meta_text.dart';

/// Ô tìm + danh sách thả xuống thêm sản phẩm cuối tờ phiếu web (Q8 — `.t7ln4-addrow` + `.t7ln4-dd`, `t7.css:539, 1247, 1263-1266`).
class ReceiptProductDropdown extends StatefulWidget {
  const ReceiptProductDropdown({
    super.key,
    required this.products,
    required this.existingLines,
    required this.focusNode,
    required this.onPickProduct,
  });

  final List<ReceiptProductOption> products;
  final List<ReceiptLineDraft> existingLines;
  final FocusNode focusNode;
  final ValueChanged<ReceiptProductOption> onPickProduct;

  @override
  State<ReceiptProductDropdown> createState() => _ReceiptProductDropdownState();
}

class _ReceiptProductDropdownState extends State<ReceiptProductDropdown> {
  final TextEditingController _controller = TextEditingController();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (!mounted) return;
    setState(() => _focused = widget.focusNode.hasFocus);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    _controller.dispose();
    super.dispose();
  }

  List<ReceiptProductOption> _filtered() {
    final q = VTextNormalizer.normalizeForSearch(_controller.text.trim());
    if (q.isEmpty) return const [];
    final results = <ReceiptProductOption>[];
    for (final p in widget.products) {
      final matchName = VTextNormalizer.normalizeForSearch(p.name).contains(q);
      final matchCode = VTextNormalizer.normalizeForSearch(p.code).contains(q);
      final matchBarcode = p.barcode != null &&
          VTextNormalizer.normalizeForSearch(p.barcode!).contains(q);
      if (matchName || matchCode || matchBarcode) {
        results.add(p);
        if (results.length >= 8) break;
      }
    }
    return results;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final items = _filtered();
    final hasQuery = _controller.text.trim().isNotEmpty;

    return InventoryDropdownField<ReceiptProductOption>(
      items: items,
      focusNode: widget.focusNode,
      controller: _controller,
      horizontalInset: 8,
      onSelect: widget.onPickProduct,
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Text(
          'Sản phẩm chưa có trong danh mục. Hãy bổ sung sản phẩm trước khi quay lại nhận hàng.',
          style: VTypography.bodySmall.copyWith(
            fontSize: 13,
            height: 18 / 13,
            color: colors.textSecondary,
          ),
        ),
      ),
      itemBuilder: (context, product, highlighted, onHover, onTap) {
        return _DropdownOptionRow(
          product: product,
          inSlip: widget.existingLines.any((l) => l.product.id == product.id),
          highlighted: highlighted,
          onHover: onHover,
          onTap: onTap,
        );
      },
      child: Container(
        height: 44, // t7.css:536
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(
            color: _focused ? colors.primary : colors.borderInput,
          ),
          borderRadius: BorderRadius.circular(VRadius.input),
        ),
        child: Row(
          children: [
            VIcon(
              icon: VIcons.search,
              size: 20, // t7.css:537
              color: colors.textSecondary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                key: const Key('add_product_search'),
                controller: _controller,
                focusNode: widget.focusNode,
                onChanged: (_) => setState(() {}),
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 14,
                  height: 22 / 14, // t7.css:538
                  color: colors.textPrimary,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: 'Thêm sản phẩm: tìm tên, mã hoặc quét mã vạch',
                  hintStyle: VTypography.bodyDefault.copyWith(
                    fontSize: 14,
                    height: 22 / 14,
                    color: colors.textMuted,
                  ),
                ),
              ),
            ),
            if (!hasQuery)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6), // t7.css:539
                decoration: BoxDecoration(
                  border: Border.all(color: colors.borderDefault),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '/',
                  style: VTypography.caption.copyWith(
                    fontFamily: VTypography.monoFontFamily,
                    fontSize: 12,
                    height: 18 / 12, // t7.css:539
                    fontWeight: FontWeight.w600,
                    color: colors.textMuted,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DropdownOptionRow extends StatelessWidget {
  const _DropdownOptionRow({
    required this.product,
    required this.inSlip,
    required this.highlighted,
    required this.onHover,
    required this.onTap,
  });

  final ReceiptProductOption product;
  final bool inSlip;
  final bool highlighted;
  final VoidCallback onHover;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final unitsText = product.units.map((u) => u.name).join(', ');
    final inSlipLabel = product.isLotTracked
        ? 'Đã có trong phiếu · thêm lô'
        : 'Đã có trong phiếu';

    return InventoryDropdownRow(
      highlighted: highlighted,
      onHover: onHover,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            product.name,
            style: VTypography.bodySmall.copyWith(
              fontSize: 13,
              height: 18 / 13, // t7.css:1265
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(width: 10), // t7.css:1264
          Expanded(
            child: Text(
              joinMeta([product.code, unitsText]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: VTypography.caption.copyWith(
                fontSize: 12,
                height: 16 / 12, // t7.css:1265
                color: colors.textSecondary,
              ),
            ),
          ),
          if (inSlip) ...[
            const SizedBox(width: 10),
            Text(
              inSlipLabel,
              style: VTypography.caption.copyWith(
                fontSize: 12,
                height: 16 / 12, // t7.css:1266
                color: colors.info,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
