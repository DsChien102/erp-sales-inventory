/// Đường dẫn gốc của PCC trong [location]: `/products/items/<id>` hoặc `/products/items/<id>/view`.
/// Bỏ query và phần màn con phía sau. Không khớp thì trả nguyên [location] (đã bỏ query).
String productPccBase(String location) {
  final path = Uri.parse(location).path;
  final match = RegExp(r'^/products/items/[^/]+(/view)?').firstMatch(path);
  return match?.group(0) ?? path;
}
