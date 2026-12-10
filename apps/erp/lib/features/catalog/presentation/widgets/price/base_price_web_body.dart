import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Thân hộp thoại SP-11 trên web (← `basePriceBody`, `.t2bp`): "hiện tại" chỉ đọc → "mới".
class BasePriceWebBody extends StatelessWidget {
  const BasePriceWebBody({
    super.key,
    required this.currentText,
    required this.unit,
    required this.controller,
    this.currencySymbol = 'đ',
  });

  /// "80,000 đ" hoặc null (chưa có giá → "—").
  final String? currentText;
  final String unit;
  final TextEditingController controller;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: VText(
        text,
        variant: VTextVariant.bodyDefault,
        color: colors.textPrimary,
        style: const TextStyle(fontWeight: FontWeight.w600, height: 20 / 14),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  label('Giá cơ sở hiện tại'),
                  Container(
                    height: 44,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: VColors.neutral50,
                      border: Border.all(color: colors.borderDefault),
                      borderRadius: BorderRadius.circular(VRadius.input),
                    ),
                    child: VText(
                      currentText ?? '—',
                      variant: VTextVariant.bodyDefault,
                      color: colors.textSecondary,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 24,
              height: 44,
              child: Center(
                child: VIcon(icon: VIcons.arrowForward, size: 18, color: colors.textMuted),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  label('Giá cơ sở mới ($currencySymbol / 1 $unit)'),
                  VMoneyField(
                    key: const Key('input_base_price_amount'),
                    controller: controller,
                    hintText: 'Ví dụ: 45,000',
                    textAlign: TextAlign.left,
                    suffixText: '$currencySymbol / $unit',
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: VSpacing.space2),
        VText(
          'Giá cơ sở luôn gắn với đơn vị cơ sở của sản phẩm ($unit).',
          variant: VTextVariant.bodySmall,
          color: colors.textSecondary,
        ),
      ],
    );
  }
}
