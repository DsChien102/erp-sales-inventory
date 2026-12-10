import '../data/models.dart';

/// Nhãn tiếng Việt thống nhất cho kiểu trường thông tin (Q14).
String customFieldTypeLabel(CustomFieldType type) {
  switch (type) {
    case CustomFieldType.text:
      return 'Văn bản';
    case CustomFieldType.number:
      return 'Số';
    case CustomFieldType.singleSelect:
      return 'Tuỳ chọn';
    case CustomFieldType.boolean:
      return 'Có / không';
    case CustomFieldType.date:
      return 'Ngày';
  }
}

/// Ký hiệu ngắn cho ô chọn kiểu dữ liệu trên iPhone (Q17).
String customFieldTypeSymbol(CustomFieldType type) {
  switch (type) {
    case CustomFieldType.text:
      return 'Aa';
    case CustomFieldType.number:
      return '123';
    case CustomFieldType.singleSelect:
      return '☰';
    case CustomFieldType.boolean:
      return '◐';
    case CustomFieldType.date:
      return '📅';
  }
}

/// Danh sách chip thuộc tính cho bảng web SP-16 (Q12, Q14).
List<String> customFieldFlags(CustomFieldDefinitionDto field) {
  return [
    if (field.isRequired) 'Bắt buộc',
    if (field.isSearchable) 'Tìm kiếm',
    if (field.isFilterable) 'Lọc',
    if (field.displayOnList) 'Hiển thị',
  ];
}

/// Dòng phụ tóm tắt trường cho iPhone SP-16 (Q13, Q14).
String customFieldMetaShort(CustomFieldDefinitionDto field) {
  return [
    customFieldTypeLabel(field.fieldType),
    if (field.isSearchable) 'Tìm kiếm',
    if (field.isFilterable) 'Lọc',
    if (field.displayOnList) 'Hiện ở danh sách',
  ].join(' · ');
}

/// Chuỗi đếm số trường và số trường bắt buộc của nhóm (Q14).
String groupCountText(CustomFieldGroupConfigDto group, {required String sep}) {
  return '${group.fieldCount} trường$sep${group.requiredFieldCount} bắt buộc';
}

/// Sắp xếp đang dùng trước, tạm tắt sau, trong mỗi phần theo `sortOrder` (Q7, Q14).
List<T> orderedForDisplay<T>(
  List<T> items, {
  required bool Function(T) isActive,
  required int Function(T) sortOrder,
}) {
  final indexed = items.asMap().entries.toList(growable: false);
  indexed.sort((a, b) {
    final activeA = isActive(a.value);
    final activeB = isActive(b.value);
    if (activeA != activeB) {
      return activeA ? -1 : 1;
    }
    final byOrder = sortOrder(a.value).compareTo(sortOrder(b.value));
    if (byOrder != 0) return byOrder;
    return a.key.compareTo(b.key);
  });
  return indexed.map((e) => e.value).toList(growable: false);
}

/// Ghép thứ tự mới của các mục đang dùng với các mục tạm tắt hiện có (Q9, Q14).
List<String> mergeActiveOrder<T>(
  List<T> all,
  List<String> activeIds, {
  required String Function(T) idOf,
  required bool Function(T) isActive,
  required int Function(T) sortOrder,
}) {
  final sorted = orderedForDisplay(all, isActive: isActive, sortOrder: sortOrder);
  final activeSet = activeIds.toSet();
  final remainingActive = <String>[];
  final inactive = <String>[];

  for (final item in sorted) {
    final id = idOf(item);
    if (isActive(item)) {
      if (!activeSet.contains(id)) {
        remainingActive.add(id);
      }
    } else {
      inactive.add(id);
    }
  }

  return [...activeIds, ...remainingActive, ...inactive];
}

/// Kiểm tra kiểu trường có hỗ trợ tìm kiếm theo BR-48 (Q14, Q18).
bool fieldSupportsSearch(CustomFieldType type) =>
    type == CustomFieldType.text || type == CustomFieldType.singleSelect;

/// Kiểm tra kiểu trường có hỗ trợ lọc theo BR-48 (Q14, Q18).
bool fieldSupportsFilter(CustomFieldType type) =>
    type == CustomFieldType.singleSelect || type == CustomFieldType.boolean;

/// Câu giải thích thuộc tính trường (Q18).
String customFieldPropertyDescription(String key) {
  switch (key) {
    case 'required':
      return 'Sản phẩm thiếu trường này sẽ chưa sẵn sàng bán.';
    case 'searchable':
      return 'Tìm sản phẩm theo giá trị của trường.';
    case 'filterable':
      return 'Lọc danh sách sản phẩm theo trường này.';
    case 'displayOnList':
      return 'Hiện cạnh tên sản phẩm trong danh sách (giới hạn số trường).';
    default:
      return '';
  }
}

/// Định dạng tỷ lệ phần trăm khung giá (Q14).
String storeRulePercent(double ratio, {bool plus = false}) {
  return '${plus ? '+' : ''}${(ratio * 100).toStringAsFixed(1)}%';
}

/// Định dạng chuỗi thay đổi "A → B", trả về null nếu chưa có giá trị trước (Q14).
String? storeRuleDelta(double? before, double after, {bool plus = false}) {
  if (before == null) return null;
  return '${storeRulePercent(before, plus: plus)} → ${storeRulePercent(after, plus: plus)}';
}

/// Tính giá ví dụ từ giá cơ sở và tỷ lệ markup (Q14).
double storeRuleExample(double base, double ratio) {
  return (base * (1 + ratio)).roundToDouble();
}

/// Chuyển DateTime sang giờ Việt Nam (UTC+7).
DateTime toIct(DateTime at) => at.toUtc().add(const Duration(hours: 7));

/// Tiêu đề nhóm tháng cho lịch sử iPhone SP-20 (Q14).
String storeRuleHistoryMonth(DateTime at) {
  final ict = toIct(at);
  return 'Tháng ${ict.month.toString().padLeft(2, '0')}/${ict.year}';
}

/// Chỉ số mục được chọn ở cột trái Cài đặt sản phẩm web (Q5).
int settingsNavIndexOf(String path) =>
    path.startsWith('/more/product-settings/custom-fields') ? 1 : 0;
