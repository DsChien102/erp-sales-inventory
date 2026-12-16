import 'package:equatable/equatable.dart';

import '../data/models.dart';
import 'price_rule_list_filters.dart';

/// Tham số tìm kiếm gửi lên `search_customer_price_rules` (Q3).
final class PriceRuleSearchParams extends Equatable {
  const PriceRuleSearchParams({
    required this.q,
    required this.quickFilter,
    required this.statuses,
    required this.sources,
    required this.updatedWithin,
    required this.sort,
  });

  final String? q;
  final CustomerPriceRuleQuickFilter quickFilter;
  final List<CustomerPriceRuleDerivedStatus> statuses;
  final List<CustomerPriceRuleSourceType> sources;
  final PriceRuleUpdatedWithin? updatedWithin;
  final PriceRuleSortOption sort;

  @override
  List<Object?> get props => [
    q,
    quickFilter,
    statuses,
    sources,
    updatedWithin,
    sort,
  ];
}

/// Dựng tham số tìm kiếm dùng chung cho danh sách và đếm xem trước (Q3).
PriceRuleSearchParams priceRuleSearchParams({
  String? query,
  required CustomerPriceRuleQuickFilter quick,
  required PriceRuleAdvancedFilter advanced,
  required PriceRuleSortOption sort,
}) {
  final trimmed = query?.trim();
  final normalizedQuery = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  final resolvedQuick =
      advanced.warning == PriceRuleWarningFilter.belowFloor
          ? CustomerPriceRuleQuickFilter.belowFloor
          : quick;
  final statuses = advanced.status == null
      ? const <CustomerPriceRuleDerivedStatus>[]
      : [advanced.status!];
  final sources = advanced.source == null
      ? const <CustomerPriceRuleSourceType>[]
      : [advanced.source!];

  return PriceRuleSearchParams(
    q: normalizedQuery,
    quickFilter: resolvedQuick,
    statuses: statuses,
    sources: sources,
    updatedWithin: advanced.updatedWithin,
    sort: sort,
  );
}

/// Tính lại chip lọc nhanh sau khi áp bộ lọc nâng cao (đồng bộ belowFloor, Q3).
CustomerPriceRuleQuickFilter quickAfterAdvanced({
  required CustomerPriceRuleQuickFilter quick,
  required PriceRuleAdvancedFilter previous,
  required PriceRuleAdvancedFilter next,
}) {
  if (next.warning == PriceRuleWarningFilter.belowFloor) {
    return CustomerPriceRuleQuickFilter.belowFloor;
  }
  if (previous.warning == PriceRuleWarningFilter.belowFloor &&
      quick == CustomerPriceRuleQuickFilter.belowFloor) {
    return CustomerPriceRuleQuickFilter.all;
  }
  return quick;
}
