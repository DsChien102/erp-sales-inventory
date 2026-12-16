import 'package:c45_design_system/design_system.dart';

import '../data/models.dart';
import 'price_rule_list_filters.dart';
import 'price_rule_list_state.dart';

/// % so với giá niêm yết, làm tròn như JS `Math.round` (nửa làm tròn lên, kể cả âm).
int? percentVsList(int priceMinor, int? listMinor) {
  if (listMinor == null || listMinor == 0) return null;
  return (((priceMinor - listMinor) * 100) / listMinor + 0.5).floor();
}

/// Hiệu lực gọn trên dòng iPhone: có ngày đến → "Đến dd/MM/yyyy"; không → "Từ dd/MM/yyyy".
String effectiveShort(EffectivePeriodDto period) {
  final to = period.effectiveTo;
  if (to != null) {
    return 'Đến ${VDateTime.date(to)}';
  }
  return 'Từ ${VDateTime.date(period.effectiveFrom)}';
}

/// Hiệu lực đầy đủ trên bảng web / chi tiết: "dd/MM/yyyy – dd/MM/yyyy" hoặc "… – Không giới hạn".
String effectiveText(EffectivePeriodDto period) {
  final from = VDateTime.date(period.effectiveFrom);
  final to = period.effectiveTo;
  final toText = to == null ? 'Không giới hạn' : VDateTime.date(to);
  return '$from – $toText';
}

bool isBelowFloor(CustomerPriceRuleListItemDto rule) =>
    rule.validationOutcome.warningCodes.contains('below_floor_price');

bool isRuleOff(CustomerPriceRuleListItemDto rule) =>
    rule.derivedStatus == CustomerPriceRuleDerivedStatus.disabled ||
    rule.derivedStatus == CustomerPriceRuleDerivedStatus.expired;

enum PriceRuleStatusTone { success, info, neutral, warning }

({String label, PriceRuleStatusTone tone}) priceRuleStatusLook(
  CustomerPriceRuleDerivedStatus status,
) => switch (status) {
  CustomerPriceRuleDerivedStatus.applying => (
    label: 'Đang áp dụng',
    tone: PriceRuleStatusTone.success,
  ),
  CustomerPriceRuleDerivedStatus.notYetEffective => (
    label: 'Chưa hiệu lực',
    tone: PriceRuleStatusTone.info,
  ),
  CustomerPriceRuleDerivedStatus.disabled => (
    label: 'Đã tắt',
    tone: PriceRuleStatusTone.neutral,
  ),
  CustomerPriceRuleDerivedStatus.expired => (
    label: 'Hết hiệu lực',
    tone: PriceRuleStatusTone.neutral,
  ),
  CustomerPriceRuleDerivedStatus.needsReview => (
    label: 'Cần kiểm tra',
    tone: PriceRuleStatusTone.warning,
  ),
  CustomerPriceRuleDerivedStatus.deleted => (
    label: 'Đã xóa',
    tone: PriceRuleStatusTone.neutral,
  ),
};

/// Nhãn các bộ lọc nâng cao đang bật, theo thứ tự: status, warning, source, updatedWithin.
List<String> activeFilterLabels(PriceRuleAdvancedFilter filter) {
  final labels = <String>[];
  final status = filter.status;
  if (status != null) {
    labels.add(priceRuleStatusLook(status).label);
  }
  final warning = filter.warning;
  if (warning != null) {
    labels.add(switch (warning) {
      PriceRuleWarningFilter.belowFloor => 'Dưới giá sàn',
    });
  }
  final source = filter.source;
  if (source != null) {
    labels.add(switch (source) {
      CustomerPriceRuleSourceType.manual => 'Tạo thủ công',
      CustomerPriceRuleSourceType.excelImport => 'Nhập Excel',
      CustomerPriceRuleSourceType.salesOrder => 'Từ đơn hàng',
      CustomerPriceRuleSourceType.migration => 'Chuyển đổi dữ liệu',
    });
  }
  final updatedWithin = filter.updatedWithin;
  if (updatedWithin != null) {
    labels.add(switch (updatedWithin) {
      PriceRuleUpdatedWithin.last7Days => '7 ngày gần đây',
      PriceRuleUpdatedWithin.last30Days => '30 ngày gần đây',
    });
  }
  return labels;
}

bool isNoResult({
  required String? query,
  required CustomerPriceRuleQuickFilter quick,
  required PriceRuleAdvancedFilter advanced,
}) =>
    (query != null && query.trim().isNotEmpty) ||
    quick != CustomerPriceRuleQuickFilter.all ||
    advanced.activeCount > 0;

({String title, String description, String action}) noResultCopy({
  required String? query,
}) {
  final hasQuery = query != null && query.trim().isNotEmpty;
  return (
    title: 'Không tìm thấy giá riêng',
    description: 'Thử từ khóa khác hoặc bỏ bộ lọc.',
    action: hasQuery ? 'Xóa từ khóa' : 'Xóa lọc',
  );
}

enum PriceRuleListBodyBranch {
  pageError,
  skeleton,
  noPermission,
  empty,
  noResult,
  list,
}

PriceRuleListBodyBranch priceRuleListBodyBranch(PriceRuleListState state) {
  if (state is PriceRuleListError && state.items.isEmpty) {
    return PriceRuleListBodyBranch.pageError;
  }
  if (state is PriceRuleListLoading && state.isFirstLoad) {
    return PriceRuleListBodyBranch.skeleton;
  }
  if (state is PriceRuleListNoPermission) {
    return PriceRuleListBodyBranch.noPermission;
  }
  if (state is PriceRuleListLoaded && state.items.isEmpty) {
    return isNoResult(
          query: state.query,
          quick: state.quickFilter,
          advanced: state.advancedFilter,
        )
        ? PriceRuleListBodyBranch.noResult
        : PriceRuleListBodyBranch.empty;
  }
  return PriceRuleListBodyBranch.list;
}

final class PriceRuleTableLayout {
  const PriceRuleTableLayout({
    required this.showListPrice,
    required this.showEffective,
    required this.customerWidth,
    required this.productWidth,
  });

  final bool showListPrice;
  final bool showEffective;
  final double customerWidth;
  final double productWidth;
}

/// Tính bề rộng cột bảng web (Q10):
/// Khách `flex 1.5` · SP `flex 1.6` · Giá riêng 128 · Giá niêm yết 112 · Hiệu lực 188 · Trạng thái 128 · › 20; khe 16.
PriceRuleTableLayout priceRuleTableLayout(double rowWidth) {
  const priceW = 128.0;
  const listW = 112.0;
  const effW = 188.0;
  const statusW = 128.0;
  const chevronW = 20.0;
  const gap = 16.0;
  const minFlexTotal = 360.0;

  var showEffective = true;
  var showListPrice = true;

  double calcAvail() {
    var fixed = priceW + statusW + chevronW;
    var cols = 5; // customer, product, price, status, chevron
    if (showListPrice) {
      fixed += listW;
      cols++;
    }
    if (showEffective) {
      fixed += effW;
      cols++;
    }
    final gaps = (cols - 1) * gap;
    return rowWidth - fixed - gaps;
  }

  var avail = calcAvail();
  if (avail < minFlexTotal) {
    showEffective = false;
    avail = calcAvail();
  }
  if (avail < minFlexTotal) {
    showListPrice = false;
    avail = calcAvail();
  }

  final safeAvail = avail > 0 ? avail : 0.0;
  const totalFlex = 1.5 + 1.6;
  return PriceRuleTableLayout(
    showListPrice: showListPrice,
    showEffective: showEffective,
    customerWidth: safeAvail * (1.5 / totalFlex),
    productWidth: safeAvail * (1.6 / totalFlex),
  );
}

typedef PriceRuleFilterOption<T> = (T value, String narrowLabel, String wideLabel);

/// Một nhóm lựa chọn trong bộ lọc giá riêng (Q11).
final class PriceRuleFilterGroup {
  const PriceRuleFilterGroup({
    required this.title,
    required this.keyName,
    required this.options,
  });

  final String title;
  final String keyName; // status|warning|source|updatedWithin
  final List<PriceRuleFilterOption<Object?>> options;
}

/// Nhóm và nhãn bộ lọc nâng cao dùng chung cho iPhone và web (Q11).
const List<PriceRuleFilterGroup> priceRuleFilterGroups = [
  PriceRuleFilterGroup(
    title: 'Trạng thái',
    keyName: 'status',
    options: [
      (null, 'Tất cả', 'Tất cả'),
      (CustomerPriceRuleDerivedStatus.applying, 'Đang áp dụng', 'Đang áp dụng'),
      (
        CustomerPriceRuleDerivedStatus.notYetEffective,
        'Chưa hiệu lực',
        'Chưa hiệu lực',
      ),
      (CustomerPriceRuleDerivedStatus.disabled, 'Đã tắt', 'Đã tắt'),
      (CustomerPriceRuleDerivedStatus.expired, 'Hết hiệu lực', 'Hết hiệu lực'),
      (
        CustomerPriceRuleDerivedStatus.needsReview,
        'Cần kiểm tra',
        'Cần kiểm tra',
      ),
    ],
  ),
  PriceRuleFilterGroup(
    title: 'Cảnh báo',
    keyName: 'warning',
    options: [
      (null, 'Tất cả', 'Tất cả'),
      (PriceRuleWarningFilter.belowFloor, 'Dưới giá sàn', 'Dưới giá sàn'),
    ],
  ),
  PriceRuleFilterGroup(
    title: 'Nguồn tạo',
    keyName: 'source',
    options: [
      (null, 'Tất cả', 'Tất cả'),
      (CustomerPriceRuleSourceType.manual, 'Tạo thủ công', 'Tạo thủ công'),
    ],
  ),
  PriceRuleFilterGroup(
    title: 'Thời gian cập nhật',
    keyName: 'updatedWithin',
    options: [
      (null, 'Mọi lúc', 'Mọi lúc'),
      (PriceRuleUpdatedWithin.last7Days, '7 ngày', '7 ngày gần đây'),
      (PriceRuleUpdatedWithin.last30Days, '30 ngày', '30 ngày gần đây'),
    ],
  ),
];

PriceRuleAdvancedFilter withGroupValue(
  PriceRuleAdvancedFilter f,
  String keyName,
  Object? value,
) => switch (keyName) {
  'status' => f.copyWith(status: value as CustomerPriceRuleDerivedStatus?),
  'warning' => f.copyWith(warning: value as PriceRuleWarningFilter?),
  'source' => f.copyWith(source: value as CustomerPriceRuleSourceType?),
  'updatedWithin' => f.copyWith(
    updatedWithin: value as PriceRuleUpdatedWithin?,
  ),
  _ => throw ArgumentError.value(keyName, 'keyName', 'Unknown filter group'),
};

Object? groupValue(PriceRuleAdvancedFilter f, String keyName) =>
    switch (keyName) {
      'status' => f.status,
      'warning' => f.warning,
      'source' => f.source,
      'updatedWithin' => f.updatedWithin,
      _ => throw ArgumentError.value(
        keyName,
        'keyName',
        'Unknown filter group',
      ),
    };
