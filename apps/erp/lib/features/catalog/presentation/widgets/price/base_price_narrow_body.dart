import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../utils/product_price_text.dart';

/// Thân SP-11 iPhone (← `basePriceRows`, `.t2bm`): khối 3 dòng Giá hiện tại / Giá mới / Thay đổi.
class BasePriceNarrowBody extends StatelessWidget {
  const BasePriceNarrowBody({
    super.key,
    required this.currentText,
    required this.unit,
    required this.controller,
    required this.current,
    this.currencySymbol = 'đ',
  });

  final String? currentText;
  final String unit;
  final TextEditingController controller;

  /// Giá hiện tại (để tính dòng "Thay đổi").
  final double? current;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    Widget row(String label, Widget value, {bool last = false}) => Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          Expanded(
            child: VText(label, variant: VTextVariant.bodyDefault, color: colors.textSecondary),
          ),
          const SizedBox(width: 12),
          value,
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.borderDefault),
            borderRadius: BorderRadius.circular(VRadius.card),
          ),
          child: Column(
            children: [
              row(
                'Giá hiện tại',
                VText(
                  currentText ?? '—',
                  variant: VTextVariant.bodyDefault,
                  color: colors.textSecondary,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              row(
                'Giá mới',
                _InlineMoneyInput(
                  controller: controller,
                  suffix: '$currencySymbol / $unit',
                ),
              ),
              row(
                'Thay đổi',
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (context, value, _) {
                    final next = VMoneyValidator.parse(value.text);
                    final change = basePriceChangeText(current, next);
                    final color = switch (change.tone) {
                      PriceChangeTone.up => colors.success,
                      PriceChangeTone.down => colors.danger,
                      PriceChangeTone.muted => colors.textMuted,
                    };
                    return VText(
                      change.text,
                      variant: VTextVariant.bodyDefault,
                      color: color,
                      style: TextStyle(
                        fontWeight: change.tone == PriceChangeTone.muted
                            ? FontWeight.w500
                            : FontWeight.w600,
                      ),
                    );
                  },
                ),
                last: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: VSpacing.space3),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: VText(
            'Giá cơ sở luôn gắn với đơn vị cơ sở của sản phẩm ($unit).',
            variant: VTextVariant.caption,
            color: colors.textMuted,
            style: const TextStyle(height: 17 / 12),
          ),
        ),
      ],
    );
  }
}

/// Ô giá mới trong dòng (← `.t2bm-in`): viền 1 `primary` + viền ngoài 3 `surfaceBrand`, bo 8,
/// chữ 17 w600 canh phải, hậu tố nhỏ.
class _InlineMoneyInput extends StatelessWidget {
  const _InlineMoneyInput({required this.controller, required this.suffix});

  final TextEditingController controller;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 150, maxWidth: 220),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.primary),
          borderRadius: BorderRadius.circular(VRadius.input),
          boxShadow: [BoxShadow(spreadRadius: 3, color: colors.surfaceBrand)], // t2.css:1346
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: TextField(
                key: const Key('input_base_price_amount'),
                controller: controller,
                keyboardType: TextInputType.number,
                inputFormatters: [VMoneyInputFormatter()],
                textAlign: TextAlign.right,
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: 'Ví dụ: 45,000',
                  hintStyle: VTypography.bodyDefault.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w400,
                    color: colors.textMuted,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            VText(suffix, variant: VTextVariant.caption, color: colors.textSecondary),
          ],
        ),
      ),
    );
  }
}
