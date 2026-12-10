import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models.dart';
import '../../../logic/edit_product_unit_price_band_state.dart';
import '../../../logic/product_price_view.dart';

/// 4 controller của SP-13 — State trang giữ (hộp web ↔ trang iPhone dùng chung, kéo cửa sổ không
/// mất chữ đang gõ). Chỉ đặt giá trị đầu **một lần** khi `Loaded` đầu tiên; không ghi lại trong build.
class EditBandControllers {
  final listMargin = TextEditingController();
  final floorMargin = TextEditingController();
  final listPrice = TextEditingController();
  final floorPrice = TextEditingController();

  bool _seeded = false;

  void seed(EditProductUnitPriceBandLoaded s) {
    if (_seeded) return;
    _seeded = true;
    listMargin.text = formatMarginInput(s.customBaseMargin);
    floorMargin.text = formatMarginInput(s.customFloorMargin);
    // Khung thủ công: 0 là giá thật (sàn 0 đ) → hiện "0"; khung khác / chưa có: 0 nghĩa là không có
    // giá → ô trống (review N3).
    final manual = s.currentSourceType == PriceBandSourceType.manual;
    listPrice.text = _money(s.manualListPrice, keepZero: manual);
    floorPrice.text = _money(s.manualFloorPrice, keepZero: manual);
  }

  static String _money(int? v, {required bool keepZero}) =>
      v == null || (v == 0 && !keepZero) ? '' : VMoneyValidator.format(v);

  void dispose() {
    listMargin.dispose();
    floorMargin.dispose();
    listPrice.dispose();
    floorPrice.dispose();
  }
}
