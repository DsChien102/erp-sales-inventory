import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_list_filters.dart';
import 'package:erp/features/pricing/logic/price_rule_list_query.dart';
import 'package:erp/features/pricing/logic/price_rule_list_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('advanced filter equality', () {
    const a = PriceRuleAdvancedFilter(
      status: CustomerPriceRuleDerivedStatus.disabled,
    );
    const b = PriceRuleAdvancedFilter(
      status: CustomerPriceRuleDerivedStatus.disabled,
    );

    expect(a, equals(b));
    expect(a.hashCode, equals(b.hashCode));
    expect(a, isNot(equals(PriceRuleAdvancedFilter.empty)));
    expect(
      const PriceRuleAdvancedFilter(),
      equals(PriceRuleAdvancedFilter.empty),
    );
  });

  test('params: statuses only from advanced', () {
    final params = priceRuleSearchParams(
      query: 'an',
      quick: CustomerPriceRuleQuickFilter.applying,
      advanced: PriceRuleAdvancedFilter.empty,
      sort: PriceRuleSortOption.updatedAtDesc,
    );

    expect(params.q, 'an');
    expect(params.quickFilter, CustomerPriceRuleQuickFilter.applying);
    expect(params.statuses, isEmpty);
    expect(params.sources, isEmpty);
    expect(params.updatedWithin, isNull);
    expect(params.sort, PriceRuleSortOption.updatedAtDesc);
  });

  test('params: warning forces below floor', () {
    final params = priceRuleSearchParams(
      quick: CustomerPriceRuleQuickFilter.all,
      advanced: const PriceRuleAdvancedFilter(
        warning: PriceRuleWarningFilter.belowFloor,
      ),
      sort: PriceRuleSortOption.updatedAtDesc,
    );

    expect(params.quickFilter, CustomerPriceRuleQuickFilter.belowFloor);
    expect(params.statuses, isEmpty);
  });

  test('params: sources and time', () {
    final params = priceRuleSearchParams(
      quick: CustomerPriceRuleQuickFilter.all,
      advanced: const PriceRuleAdvancedFilter(
        source: CustomerPriceRuleSourceType.manual,
        updatedWithin: PriceRuleUpdatedWithin.last7Days,
      ),
      sort: PriceRuleSortOption.priceDesc,
    );

    expect(params.sources, [CustomerPriceRuleSourceType.manual]);
    expect(params.updatedWithin, PriceRuleUpdatedWithin.last7Days);
    expect(params.sort, PriceRuleSortOption.priceDesc);
  });

  test('quickAfterAdvanced', () {
    expect(
      quickAfterAdvanced(
        quick: CustomerPriceRuleQuickFilter.belowFloor,
        previous: const PriceRuleAdvancedFilter(
          warning: PriceRuleWarningFilter.belowFloor,
        ),
        next: PriceRuleAdvancedFilter.empty,
      ),
      CustomerPriceRuleQuickFilter.all,
    );

    expect(
      quickAfterAdvanced(
        quick: CustomerPriceRuleQuickFilter.applying,
        previous: PriceRuleAdvancedFilter.empty,
        next: const PriceRuleAdvancedFilter(
          status: CustomerPriceRuleDerivedStatus.disabled,
        ),
      ),
      CustomerPriceRuleQuickFilter.applying,
    );

    expect(
      quickAfterAdvanced(
        quick: CustomerPriceRuleQuickFilter.all,
        previous: PriceRuleAdvancedFilter.empty,
        next: const PriceRuleAdvancedFilter(
          warning: PriceRuleWarningFilter.belowFloor,
        ),
      ),
      CustomerPriceRuleQuickFilter.belowFloor,
    );
  });

  test('filter groups', () {
    expect(
      priceRuleFilterGroups.map((g) => g.keyName).toList(),
      ['status', 'warning', 'source', 'updatedWithin'],
    );
    expect(
      priceRuleFilterGroups.map((g) => g.title).toList(),
      ['Trạng thái', 'Cảnh báo', 'Nguồn tạo', 'Thời gian cập nhật'],
    );

    final statusGroup = priceRuleFilterGroups[0];
    expect(
      statusGroup.options.map((o) => o.$1).toList(),
      [
        null,
        CustomerPriceRuleDerivedStatus.applying,
        CustomerPriceRuleDerivedStatus.notYetEffective,
        CustomerPriceRuleDerivedStatus.disabled,
        CustomerPriceRuleDerivedStatus.expired,
        CustomerPriceRuleDerivedStatus.needsReview,
      ],
    );

    final warningGroup = priceRuleFilterGroups[1];
    expect(
      warningGroup.options.map((o) => o.$1).toList(),
      [null, PriceRuleWarningFilter.belowFloor],
    );

    final sourceGroup = priceRuleFilterGroups[2];
    expect(
      sourceGroup.options.map((o) => o.$1).toList(),
      [null, CustomerPriceRuleSourceType.manual],
    );
    expect(
      sourceGroup.options.map((o) => o.$1),
      isNot(contains(CustomerPriceRuleSourceType.excelImport)),
    );

    final timeGroup = priceRuleFilterGroups[3];
    expect(timeGroup.options, [
      (null, 'Mọi lúc', 'Mọi lúc'),
      (PriceRuleUpdatedWithin.last7Days, '7 ngày', '7 ngày gần đây'),
      (PriceRuleUpdatedWithin.last30Days, '30 ngày', '30 ngày gần đây'),
    ]);

    var filter = PriceRuleAdvancedFilter.empty;
    filter = withGroupValue(
      filter,
      'status',
      CustomerPriceRuleDerivedStatus.disabled,
    );
    expect(
      groupValue(filter, 'status'),
      CustomerPriceRuleDerivedStatus.disabled,
    );
    filter = withGroupValue(
      filter,
      'warning',
      PriceRuleWarningFilter.belowFloor,
    );
    expect(groupValue(filter, 'warning'), PriceRuleWarningFilter.belowFloor);
    filter = withGroupValue(
      filter,
      'source',
      CustomerPriceRuleSourceType.manual,
    );
    expect(groupValue(filter, 'source'), CustomerPriceRuleSourceType.manual);
    filter = withGroupValue(
      filter,
      'updatedWithin',
      PriceRuleUpdatedWithin.last30Days,
    );
    expect(
      groupValue(filter, 'updatedWithin'),
      PriceRuleUpdatedWithin.last30Days,
    );
  });
}
