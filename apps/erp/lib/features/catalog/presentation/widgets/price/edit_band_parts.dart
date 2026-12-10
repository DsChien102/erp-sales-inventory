import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../logic/edit_product_unit_price_band_cubit.dart';
import '../../../logic/edit_product_unit_price_band_state.dart';
import '../../../logic/product_price_view.dart';
import '../../utils/catalog_currency_formatters.dart';
import 'product_segmented_choice.dart';

/// Lựa chọn "Cách tính" (← `editBandParts.choices` / `segs`).
List<(PriceBandCalculationType, String)> bandSegmentOptions(ProductSegmentStyle style) =>
    style == ProductSegmentStyle.web
    ? const [
        (PriceBandCalculationType.storeRule, 'Theo khung giá cửa hàng'),
        (PriceBandCalculationType.customConfig, 'Tự động riêng theo cấu hình'),
        (PriceBandCalculationType.manual, 'Nhập thủ công'),
      ]
    : const [
        (PriceBandCalculationType.storeRule, 'Giá cửa hàng'),
        (PriceBandCalculationType.customConfig, 'Tự động riêng'),
        (PriceBandCalculationType.manual, 'Thủ công'),
      ];

String bandTypeDescription(PriceBandCalculationType type) => switch (type) {
  PriceBandCalculationType.storeRule => 'Tự động áp dụng khung giá cửa hàng.',
  PriceBandCalculationType.customConfig => 'Tự động tính giá theo cấu hình của sản phẩm.',
  PriceBandCalculationType.manual => 'Tự nhập giá cho đơn vị này.',
};

/// Ô ghi chú (← `.t2-notebox`): đệm 12, viền, bo 4, nền `background`, `bodySmall` w500.
class BandNoteBox extends StatelessWidget {
  const BandNoteBox(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.background,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(4), // t2.css:480
      ),
      child: VText(
        message,
        variant: VTextVariant.bodySmall,
        color: colors.textPrimary,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
    );
  }
}

/// Ghi chú cuối của cách tính tự động riêng / thủ công (cùng câu cho 2 khuôn).
String? bandFooterNote(EditProductUnitPriceBandLoaded s) => switch (s.selectedType) {
  PriceBandCalculationType.storeRule => null,
  PriceBandCalculationType.customConfig =>
    s.suggestion.basePrice > 0
        ? 'Giá sẽ tự cập nhật khi Giá cơ sở thay đổi.'
        : 'Cấu hình sẽ được lưu và tự tính giá khi có Giá cơ sở.',
  PriceBandCalculationType.manual => 'Giá sẽ không tự cập nhật khi Giá cơ sở thay đổi.',
};

String bandMoney(num? v) => v == null ? '—' : formatCatalogCurrency(v);

/// Tỷ lệ so với giá cơ sở (web, chữ thường): `((giá − cơ sở) / cơ sở × 100)` làm tròn + "%".
String bandRatioText(int? price, double base) =>
    base == 0 || price == null ? '—' : '${((price - base) / base * 100).toStringAsFixed(0)}%';

/// Ô % (cách tính tự động riêng): `numberWithOptions(decimal)`, nhận "12,5" và "12.5".
class BandPercentField extends StatelessWidget {
  const BandPercentField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.invalid = false,
  });

  final TextEditingController controller;
  final ValueChanged<double?> onChanged;
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    return VTextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
      suffixText: '%',
      invalid: invalid,
      onChanged: (v) => onChanged(parseMarginInput(v)),
    );
  }
}

/// Câu lỗi sàn dưới ô (`bodySmall` w500 `danger`).
class BandFieldError extends StatelessWidget {
  const BandFieldError(this.message, {super.key, this.padding = const EdgeInsets.only(top: 4)});

  final String message;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: VText(
        message,
        variant: VTextVariant.bodySmall,
        color: context.vColors.danger,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
    );
  }
}

extension EditBandCubitX on EditProductUnitPriceBandCubit {
  void onListMargin(double? v) => updateCustomBaseMargin(v);
  void onFloorMargin(double? v) => updateCustomFloorMargin(v);
}

/// Ô tiền thủ công (canh phải, hậu tố "đ").
class BandMoneyField extends StatelessWidget {
  const BandMoneyField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.invalid = false,
  });

  final TextEditingController controller;
  final ValueChanged<int?> onChanged;
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    return VMoneyField(
      controller: controller,
      suffixText: 'đ',
      textAlign: TextAlign.right,
      invalid: invalid,
      onChanged: onChanged,
    );
  }
}
