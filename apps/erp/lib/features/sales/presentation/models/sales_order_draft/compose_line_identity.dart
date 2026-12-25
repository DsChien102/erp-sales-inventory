import 'package:equatable/equatable.dart';
import 'package:erp/features/sales/data/models.dart';

/// Identity + catalog anchor cho một dòng compose — không đổi sau khi thêm SP.
final class ComposeLineIdentity extends Equatable {
  const ComposeLineIdentity({
    required this.lineId,
    required this.productId,
    required this.productUnitId,
    required this.productName,
    required this.unitLabel,
    required this.catalogUnitPrice,
    this.imageRef,
  });

  final String lineId;
  final String productId;
  final String productUnitId;
  final String productName;
  final String unitLabel;

  /// Giá gốc lúc resolve/thêm dòng từ catalog — anchor trước preview.
  final MoneyDto catalogUnitPrice;

  /// Ảnh chính của sản phẩm (URL hoặc khoá lưu trữ).
  final String? imageRef;

  ComposeLineIdentity copyWith({
    String? lineId,
    String? productId,
    String? productUnitId,
    String? productName,
    String? unitLabel,
    MoneyDto? catalogUnitPrice,
    String? imageRef,
  }) {
    return ComposeLineIdentity(
      lineId: lineId ?? this.lineId,
      productId: productId ?? this.productId,
      productUnitId: productUnitId ?? this.productUnitId,
      productName: productName ?? this.productName,
      unitLabel: unitLabel ?? this.unitLabel,
      catalogUnitPrice: catalogUnitPrice ?? this.catalogUnitPrice,
      imageRef: imageRef ?? this.imageRef,
    );
  }

  @override
  List<Object?> get props => [
    lineId,
    productId,
    productUnitId,
    productName,
    unitLabel,
    catalogUnitPrice.amountMinor,
    catalogUnitPrice.currencyCode,
    imageRef,
  ];
}
