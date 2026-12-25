/// Ghép dòng phụ "mã · đơn vị", bỏ phần trống (sản phẩm không bắt buộc có SKU).
String joinMeta(List<String> parts) =>
    parts.where((part) => part.trim().isNotEmpty).join(' · ');
