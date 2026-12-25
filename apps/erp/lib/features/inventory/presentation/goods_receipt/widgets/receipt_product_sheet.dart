import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:flutter/material.dart';
import '../../patterns/inventory_meta_text.dart';

/// Sheet chọn sản phẩm + (nếu > 1 đv) sheet chọn đơn vị nhập (Q15 — `productSheet`, `unitSheet`).
Future<void> showReceiptProductSheet(
  BuildContext context, {
  required List<ReceiptProductOption> products,
  required ValueChanged<(String productId, String unitId)> onSelected,
}) async {
  await showVAdaptiveSheet<void>(
    context: context,
    title: 'Chọn sản phẩm',
    child: _ProductPickerBody(
      products: products,
      onPick: (product) async {
        Navigator.of(context).pop();
        if (product.units.length <= 1) {
          onSelected((product.id, product.baseUnit.id));
          return;
        }
        await showVAdaptiveSheet<void>(
          context: context,
          title: 'Chọn đơn vị nhập',
          child: _UnitPickerBody(
            product: product,
            onPickUnit: (unit) {
              Navigator.of(context).pop();
              onSelected((product.id, unit.id));
            },
          ),
        );
      },
    ),
  );
}

class _ProductPickerBody extends StatefulWidget {
  const _ProductPickerBody({
    required this.products,
    required this.onPick,
  });

  final List<ReceiptProductOption> products;
  final ValueChanged<ReceiptProductOption> onPick;

  @override
  State<_ProductPickerBody> createState() => _ProductPickerBodyState();
}

class _ProductPickerBodyState extends State<_ProductPickerBody> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final q = VTextNormalizer.normalizeForSearch(_query.trim());
    final filtered = q.isEmpty
        ? widget.products
        : widget.products.where((p) {
            return VTextNormalizer.normalizeForSearch(p.name).contains(q) ||
                VTextNormalizer.normalizeForSearch(p.code).contains(q) ||
                (p.barcode != null &&
                    VTextNormalizer.normalizeForSearch(p.barcode!).contains(q));
          }).toList();

    return Padding(
      padding: const EdgeInsets.all(16), // t7.css:184
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VTextField(
            key: const Key('product_sheet_search'),
            controller: _controller,
            hintText: 'Tìm tên, mã sản phẩm hoặc mã vạch',
            prefixIcon: VIcon(
              icon: VIcons.search,
              size: 18,
              color: colors.textSecondary,
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Sản phẩm chưa có trong danh mục. Hãy bổ sung sản phẩm trước khi quay lại nhận hàng.',
                textAlign: TextAlign.center,
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13,
                  color: colors.textSecondary,
                ),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 360),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: filtered.length,
                separatorBuilder: (_, _) => Divider(
                  height: 1,
                  color: colors.borderDefault,
                ),
                itemBuilder: (context, index) {
                  final p = filtered[index];
                  final unitsText = p.units.map((u) => u.name).join(', ');
                  return InkWell(
                    onTap: () => widget.onPick(p),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: colors.surfaceBrand,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: VIcon(
                              icon: VIcons.inventory,
                              size: 20,
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.name,
                                  style: VTypography.bodyDefault.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                Text(
                                  joinMeta([p.code, unitsText]),
                                  style: VTypography.caption.copyWith(
                                    fontSize: 12,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          VIcon(
                            icon: VIcons.chevronRight,
                            size: 18,
                            color: colors.textMuted,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _UnitPickerBody extends StatelessWidget {
  const _UnitPickerBody({
    required this.product,
    required this.onPickUnit,
  });

  final ReceiptProductOption product;
  final ValueChanged<ReceiptUnitOption> onPickUnit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < product.units.length; i++) ...[
            if (i > 0) Divider(height: 1, color: colors.borderDefault),
            InkWell(
              onTap: () => onPickUnit(product.units[i]),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.units[i].name,
                            style: VTypography.bodyDefault.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                          Text(
                            product.units[i].isBase
                                ? 'Đơn vị cơ sở'
                                : 'Hệ số: ${formatQuantity(product.units[i].rate)}',
                            style: VTypography.caption.copyWith(
                              fontSize: 13,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    VIcon(
                      icon: VIcons.chevronRight,
                      size: 18,
                      color: colors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
