import 'package:c45_design_system/design_system.dart';

import '../data/models.dart';
import 'product_list_filter.dart';

/// Chữ hiển thị của SP-01 (hàm thuần, theo prototype `app/list.js`).
typedef ProductListEmptyCopy = ({String title, String? description, bool showCreate});

ProductListEmptyCopy productListEmptyCopy({
  required ProductListFilter filter,
  required bool hasProducts,
}) {
  if (!hasProducts) {
    return (title: 'Chưa có sản phẩm nào được tạo', description: null, showCreate: true);
  }
  if (filter != ProductListFilter.all) {
    return (title: 'Không có sản phẩm "${filter.label}"', description: null, showCreate: false);
  }
  return (
    title: 'Không tìm thấy sản phẩm',
    description: 'Hãy thử tìm kiếm với từ khóa khác hoặc tạo sản phẩm mới.',
    showCreate: false,
  );
}

enum ProductStockTone { normal, out, muted }

typedef ProductStockText = ({String text, ProductStockTone tone});

/// Cột "Tồn kho" của bảng web.
ProductStockText? productStockText(ProductListItemDto item) {
  if (item.stockQuantity == null) {
    return (text: 'Chưa TL tồn', tone: ProductStockTone.muted);
  }
  final label = item.stockLabel;
  if (label == null || label.isEmpty) return null;
  if (item.stockQuantity == 0) return (text: 'Hết', tone: ProductStockTone.out);
  return (text: label, tone: ProductStockTone.normal);
}

/// Tồn trên iPhone: số + ĐVT chữ thường ("24 hộp"); 0 → "Hết hàng".
ProductStockText? productStockTextNarrow(ProductListItemDto item) {
  final st = productStockText(item);
  if (st == null) return null;
  switch (st.tone) {
    case ProductStockTone.out:
      return (text: 'Hết hàng', tone: st.tone);
    case ProductStockTone.muted:
      return st;
    case ProductStockTone.normal:
      final unit = item.baseUnit?.toLowerCase();
      return (
        text: unit == null || unit.isEmpty ? st.text : '${st.text} $unit',
        tone: st.tone,
      );
  }
}

/// Giá trị trường bổ sung; kiểu số được định dạng kiểu Việt Nam.
String productCustomFieldValueText(CustomFieldListValueDto cf) {
  if (cf.fieldType != CustomFieldType.number.name) return cf.displayValue;
  final parsed = double.tryParse(cf.displayValue);
  if (parsed == null) return cf.displayValue;
  if (parsed == parsed.roundToDouble()) {
    return VNumberValidator.format(parsed.round(), allowDecimal: false);
  }
  return VNumberValidator.format(parsed, allowDecimal: true);
}

/// Dòng phụ iPhone: "tên thương mại · Trường: giá trị".
String productListSubtitle(ProductListItemDto item) {
  final tradeName = item.tradeName;
  return [
    if (tradeName != null && tradeName.isNotEmpty) tradeName,
    for (final cf in item.customFieldValues) '${cf.fieldName}: ${productCustomFieldValueText(cf)}',
  ].join(' · ');
}
