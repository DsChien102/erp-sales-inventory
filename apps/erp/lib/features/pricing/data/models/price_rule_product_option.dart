import 'package:equatable/equatable.dart';

/// Một đơn vị bán của sản phẩm kèm giá hiện tại & giá sàn trước VAT (T4-F4 Q5).
final class PriceRuleUnitOption extends Equatable {
  const PriceRuleUnitOption({
    required this.productUnitId,
    required this.unitName,
    required this.isBase,
    this.listPriceMinor,
    this.floorPriceMinor,
    this.floorPriceHidden = false,
  });

  final String productUnitId;
  final String unitName;
  final bool isBase;
  final int? listPriceMinor;
  final int? floorPriceMinor;
  final bool floorPriceHidden;

  /// BR-05: đơn vị chưa có khung giá hiện hành thì không tạo được giá riêng.
  bool get hasPriceBand => listPriceMinor != null;

  @override
  List<Object?> get props => [
    productUnitId,
    unitName,
    isBase,
    listPriceMinor,
    floorPriceMinor,
    floorPriceHidden,
  ];
}

/// Sản phẩm kèm danh sách đơn vị bán cho màn chọn giá riêng (T4-F4 Q5).
final class PriceRuleProductOption extends Equatable {
  const PriceRuleProductOption({
    required this.productId,
    required this.productName,
    required this.currencyCode,
    required this.units,
  });

  final String productId;
  final String productName;
  final String currencyCode;
  final List<PriceRuleUnitOption> units;

  PriceRuleUnitOption? get baseUnit {
    for (final unit in units) {
      if (unit.isBase) {
        return unit;
      }
    }
    return null;
  }

  @override
  List<Object?> get props => [productId, productName, currencyCode, units];
}
