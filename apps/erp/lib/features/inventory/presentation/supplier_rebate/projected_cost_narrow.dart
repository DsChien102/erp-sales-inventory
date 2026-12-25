import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_view.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/projected_cost_state.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_filter_sheet.dart';
import 'package:flutter/material.dart';
import '../patterns/inventory_meta_text.dart';

/// Khối "Giá vốn dự kiến" iPhone (Q12b, D4 — `supplier.js:295-304`, `t7.css:2365-2378`).
class ProjectedCostNarrow extends StatelessWidget {
  const ProjectedCostNarrow({
    super.key,
    required this.state,
    required this.products,
    required this.extraController,
    required this.priceController,
    required this.onRetry,
    required this.onSelectProduct,
    required this.onExtraChanged,
    required this.onPriceChanged,
  });

  final ProjectedCostState state;
  final List<ProgramProduct> products;
  final TextEditingController extraController;
  final TextEditingController priceController;
  final VoidCallback onRetry;
  final ValueChanged<String> onSelectProduct;
  final ValueChanged<String> onExtraChanged;
  final ValueChanged<String> onPriceChanged;

  String _uom() {
    final resUom = state.result?.uom.trim();
    if (resUom != null && resUom.isNotEmpty) return resUom;
    for (final p in products) {
      if (p.productId == state.productId && p.baseUom.trim().isNotEmpty) {
        return p.baseUom.trim();
      }
    }
    return '';
  }

  Future<void> _pickProduct(BuildContext context) async {
    final picked = await showProgramFilterSheet(
      context: context,
      title: 'Sản phẩm',
      items: [
        for (final p in products)
          ProgramFilterItem(
            id: p.productId,
            label: p.name,
            subtitle: joinMeta([p.code, p.baseUom]),
          ),
      ],
      selectedId: state.productId,
    );
    if (picked != null && picked.isNotEmpty) {
      onSelectProduct(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final uom = _uom();
    final perUom = uom.isNotEmpty ? '/$uom' : '';
    final res = state.result;
    final reach = res?.reachesTarget == true;
    final targetQty = res?.targetQty ?? 0;
    final progressQty = res?.progressQty ?? 0;
    final extraNum = num.tryParse(state.extraText.trim().replaceAll(',', '.')) ?? 0;
    final shortQty = (targetQty - progressQty - extraNum).clamp(0, targetQty);
    final selectedProduct =
        products.where((p) => p.productId == state.productId).firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 8), // t7.css:2343
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Giá vốn dự kiến',
                  style: VTypography.caption.copyWith(
                    fontSize: 12,
                    height: 16 / 12,
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              const VBadge(
                label: 'Dự kiến, chưa ghi sổ',
                tone: VComponentTone.neutral,
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(14), // t7.css:2365
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.borderDefault),
          ),
          child: state.error
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Không tính được giá vốn dự kiến.',
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w400, // t7.css:2372
                        color: colors.danger,
                      ),
                    ),
                    const SizedBox(height: 6),
                    VButton(
                      label: 'Thử lại',
                      variant: VButtonVariant.tertiary,
                      size: VButtonSize.small,
                      onPressed: onRetry,
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (products.length > 1) ...[
                      InkWell(
                        onTap: () => _pickProduct(context),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              Text(
                                'Sản phẩm',
                                style: VTypography.bodySmall.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400, // t7.css:2376
                                  color: colors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  selectedProduct?.name ?? '',
                                  textAlign: TextAlign.right,
                                  style: VTypography.bodySmall.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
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
                    Row(
                      children: [
                        Expanded(
                          flex: 8, // t7.css:2366 0.8fr
                          child: _CompactNumField(
                            label: 'Mua thêm',
                            controller: extraController,
                            suffix: uom,
                            onChanged: onExtraChanged,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 12, // t7.css:2366 1.2fr
                          child: _CompactNumField(
                            label: 'Đơn giá',
                            labelHint: ' gồm VAT',
                            controller: priceController,
                            suffix: 'đ$perUom',
                            onChanged: onPriceChanged,
                          ),
                        ),
                      ],
                    ),
                    if (res != null) ...[
                      const SizedBox(height: 12), // t7.css:2372
                      if (reach)
                        Row(
                          children: [
                            VIcon(
                              icon: VIcons.success,
                              size: 16, // t7.css:2373
                              color: colors.success,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Đạt mốc ${formatProgramQuantity(targetQty)}${uom.isNotEmpty ? ' $uom' : ''} sau lần mua này',
                                style: VTypography.bodySmall.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: colors.success,
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        Text(
                          'Còn thiếu ${formatProgramQuantity(shortQty)}${uom.isNotEmpty ? ' $uom' : ''} để đạt mốc',
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w400, // t7.css:2383
                            color: colors.textSecondary,
                          ),
                        ),
                      const SizedBox(height: 10), // t7.css:2374
                      Container(
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(color: colors.borderDefault),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (reach && res.rebateEstimate != null)
                              _ResRow(
                                label: 'Chiết khấu ước tính',
                                value: vnd(res.rebateEstimate!),
                                emphasize: false,
                              ),
                            if (res.avgNow != null)
                              _ResRow(
                                label: 'Bình quân hiện tại',
                                value: '${vnd(res.avgNow!.round())}$perUom',
                                emphasize: false,
                              ),
                            if (res.avgProjected != null)
                              _ResRow(
                                label: 'Bình quân dự kiến',
                                value:
                                    '${vnd(res.avgProjected!.round())}$perUom',
                                emphasize: true,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _CompactNumField extends StatelessWidget {
  const _CompactNumField({
    required this.label,
    this.labelHint,
    required this.controller,
    required this.suffix,
    required this.onChanged,
  });

  final String label;
  final String? labelHint;
  final TextEditingController controller;
  final String suffix;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            children: [
              if (labelHint != null)
                TextSpan(
                  text: labelHint,
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    color: colors.textMuted,
                  ),
                ),
            ],
          ),
          style: VTypography.caption.copyWith(
            fontSize: 12, // t7.css:2367
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 40, // t7.css:2369
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colors.borderStrong),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: VTypography.monoNumeric.copyWith(
                    fontSize: 14, // t7.css:2370
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    isCollapsed: true,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
              if (suffix.isNotEmpty) ...[
                const SizedBox(width: 6),
                Text(
                  suffix,
                  style: VTypography.caption.copyWith(
                    fontSize: 12, // t7.css:2371
                    fontWeight: FontWeight.w400, // t7.css:2371
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ResRow extends StatelessWidget {
  const _ResRow({
    required this.label,
    required this.value,
    required this.emphasize,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.only(top: 8), // t7.css:2375
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w400, // t7.css:2376
                color: colors.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: VTypography.monoNumeric.copyWith(
              fontSize: emphasize ? 16 : 13, // t7.css:2378
              fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
              color: emphasize ? colors.textBrand : colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
