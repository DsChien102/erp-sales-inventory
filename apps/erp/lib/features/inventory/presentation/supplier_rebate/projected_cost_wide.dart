import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_view.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/projected_cost_state.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_filter_dropdown.dart';
import 'package:flutter/material.dart';
import '../patterns/inventory_meta_text.dart';

/// Khối "Giá vốn dự kiến" web (Q12a, D4 — `program-detail-web.js:18-25`, `t7.css:1482-1484`).
class ProjectedCostWide extends StatelessWidget {
  const ProjectedCostWide({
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

    Widget content;
    if (state.error) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Không tính được giá vốn dự kiến.',
            style: VTypography.bodySmall.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w400, // t7.css:1483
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
      );
    } else {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (products.length > 1) ...[
            Text(
              'Sản phẩm',
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            InventoryFilterDropdownButton<String>(
              label: selectedProduct?.name ?? 'Chọn sản phẩm',
              searchHint: 'Tìm sản phẩm',
              selected: state.productId.isEmpty ? null : state.productId,
              matchTriggerWidth: true,
              options: [
                for (final p in products)
                  InventoryFilterOption(
                    title: p.name,
                    subtitle: joinMeta([p.code, p.baseUom]),
                    value: p.productId,
                  ),
              ],
              onSelected: (val) {
                if (val != null) onSelectProduct(val);
              },
              customTrigger: (_, _, toggle) => InkWell(
                key: const Key('projected_product_select'),
                onTap: toggle,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.only(left: 16),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: colors.borderInput),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          selectedProduct?.name ?? 'Chọn sản phẩm',
                          style: VTypography.bodyDefault.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: Center(
                          child: VIcon(
                            icon: VIcons.chevronDown,
                            size: 20,
                            color: colors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: _LabeledMonoInput(
                  label: 'Mua thêm',
                  controller: extraController,
                  suffix: uom,
                  onChanged: onExtraChanged,
                ),
              ),
              const SizedBox(width: 12), // t7.css:1482
              Expanded(
                child: _LabeledMonoInput(
                  label: 'Đơn giá (gồm VAT)',
                  controller: priceController,
                  suffix: 'đ$perUom',
                  onChanged: onPriceChanged,
                ),
              ),
            ],
          ),
          if (res != null) ...[
            const SizedBox(height: 12),
            if (reach)
              Row(
                children: [
                  VIcon(
                    icon: VIcons.success,
                    size: 18, // t7.css:1483
                    color: colors.success,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Đạt mốc ${formatProgramQuantity(targetQty)}${uom.isNotEmpty ? ' $uom' : ''} sau lần mua này',
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13, // t7.css:1483
                        height: 1.55,
                        fontWeight: FontWeight.w600,
                        color: colors.textBrand,
                      ),
                    ),
                  ),
                ],
              )
            else
              Text(
                'Còn thiếu ${formatProgramQuantity(shortQty)}${uom.isNotEmpty ? ' $uom' : ''} để đạt mốc',
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13, // t7.css:1483
                  height: 1.55,
                  fontWeight: FontWeight.w400, // t7.css:1483
                  color: colors.textSecondary,
                ),
              ),
            const SizedBox(height: 12),
            _ProjectedDl(
              rows: [
                if (reach && res.rebateEstimate != null)
                  ('Chiết khấu ước tính', vnd(res.rebateEstimate!)),
                if (res.avgNow != null)
                  ('Bình quân hiện tại', '${vnd(res.avgNow!.round())}$perUom'),
                if (res.avgProjected != null)
                  (
                    'Bình quân dự kiến',
                    '${vnd(res.avgProjected!.round())}$perUom',
                  ),
              ],
            ),
          ],
        ],
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0), // t7.css:1478
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Giá vốn dự kiến',
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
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
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 18), // t7.css:1478
            child: content,
          ),
        ],
      ),
    );
  }
}

class _LabeledMonoInput extends StatelessWidget {
  const _LabeledMonoInput({
    required this.label,
    required this.controller,
    required this.suffix,
    required this.onChanged,
  });

  final String label;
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
        Text(
          label,
          style: VTypography.bodyDefault.copyWith(
            fontSize: 14,
            height: 20 / 14,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colors.borderInput),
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
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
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
                const SizedBox(width: 4),
                Text(
                  suffix,
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w400, // t7.css:1430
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

class _ProjectedDl extends StatelessWidget {
  const _ProjectedDl({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rows.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 9), // t7.css:1430
            decoration: i < rows.length - 1
                ? BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: colors.borderDefault),
                    ),
                  )
                : null,
            child: Row(
              children: [
                SizedBox(
                  width: 170,
                  child: Text(
                    rows[i].$1,
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w400, // t7.css:1430
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    rows[i].$2,
                    style: VTypography.monoNumeric.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
