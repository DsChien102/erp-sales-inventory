import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_list_filters.dart';
import 'package:erp/features/pricing/logic/price_rule_list_state.dart';
import 'package:erp/features/pricing/logic/price_rule_list_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('percentVsList rounds like JS Math.round', () {
    expect(percentVsList(10500, 12500), -16);
    expect(percentVsList(8950, 10000), -10);
    expect(percentVsList(10050, 10000), 1);
    expect(percentVsList(100, null), isNull);
    expect(percentVsList(100, 0), isNull);
  });

  test('effective texts', () {
    final openEnded = EffectivePeriodDto(effectiveFrom: DateTime.utc(2026, 7, 1));
    expect(effectiveShort(openEnded), 'Từ 01/07/2026');
    expect(effectiveText(openEnded), '01/07/2026 – Không giới hạn');

    final bounded = EffectivePeriodDto(
      effectiveFrom: DateTime.utc(2026, 9, 15),
      effectiveTo: DateTime.utc(2026, 12, 31),
    );
    expect(effectiveShort(bounded), 'Đến 31/12/2026');
    expect(effectiveText(bounded), '15/09/2026 – 31/12/2026');
  });

  test('status look', () {
    final expired = priceRuleStatusLook(CustomerPriceRuleDerivedStatus.expired);
    expect(expired.label, 'Hết hiệu lực');
    expect(expired.tone, PriceRuleStatusTone.neutral);

    final notYet = priceRuleStatusLook(
      CustomerPriceRuleDerivedStatus.notYetEffective,
    );
    expect(notYet.label, 'Chưa hiệu lực');
    expect(notYet.tone, PriceRuleStatusTone.info);

    final applying = priceRuleStatusLook(CustomerPriceRuleDerivedStatus.applying);
    expect(applying.label, 'Đang áp dụng');
    expect(applying.tone, PriceRuleStatusTone.success);

    final disabled = priceRuleStatusLook(CustomerPriceRuleDerivedStatus.disabled);
    expect(disabled.label, 'Đã tắt');
    expect(disabled.tone, PriceRuleStatusTone.neutral);

    final review = priceRuleStatusLook(
      CustomerPriceRuleDerivedStatus.needsReview,
    );
    expect(review.label, 'Cần kiểm tra');
    expect(review.tone, PriceRuleStatusTone.warning);
  });

  test('active filter labels order', () {
    expect(
      activeFilterLabels(
        const PriceRuleAdvancedFilter(
          status: CustomerPriceRuleDerivedStatus.disabled,
          source: CustomerPriceRuleSourceType.manual,
        ),
      ),
      ['Đã tắt', 'Tạo thủ công'],
    );
    expect(
      activeFilterLabels(
        const PriceRuleAdvancedFilter(
          status: CustomerPriceRuleDerivedStatus.notYetEffective,
          warning: PriceRuleWarningFilter.belowFloor,
          source: CustomerPriceRuleSourceType.manual,
          updatedWithin: PriceRuleUpdatedWithin.last7Days,
        ),
      ),
      ['Chưa hiệu lực', 'Dưới giá sàn', 'Tạo thủ công', '7 ngày gần đây'],
    );
  });

  test('no-result copy', () {
    expect(
      isNoResult(
        query: 'xyz',
        quick: CustomerPriceRuleQuickFilter.all,
        advanced: PriceRuleAdvancedFilter.empty,
      ),
      isTrue,
    );
    expect(noResultCopy(query: 'xyz').action, 'Xóa từ khóa');

    expect(
      isNoResult(
        query: null,
        quick: CustomerPriceRuleQuickFilter.applying,
        advanced: PriceRuleAdvancedFilter.empty,
      ),
      isTrue,
    );
    expect(noResultCopy(query: null).action, 'Xóa lọc');

    expect(
      isNoResult(
        query: null,
        quick: CustomerPriceRuleQuickFilter.all,
        advanced: PriceRuleAdvancedFilter.empty,
      ),
      isFalse,
    );
  });

  test('body branch', () {
    final item = CustomerPriceRuleListItemDto(
      id: 'r1',
      customer: const CustomerRefDto(
        customerId: 'c1',
        displayName: 'Khách A',
        status: 'active',
      ),
      productUnit: const ProductUnitRefDto(
        productId: 'p1',
        productName: 'SP A',
        productUnitId: 'u1',
        unitName: 'Hộp',
        sellableStatus: 'active',
      ),
      price: const MoneyDto(amountMinor: 100000, currencyCode: 'VND'),
      effectivePeriod: EffectivePeriodDto(effectiveFrom: DateTime.utc(2026, 7, 1)),
      ruleType: CustomerPriceRuleType.specialPrice,
      sourceType: CustomerPriceRuleSourceType.manual,
      persistedStatus: CustomerPriceRuleStatus.active,
      derivedStatus: CustomerPriceRuleDerivedStatus.applying,
      validationOutcome: const RuleValidationOutcomeDto(
        outcome: 'valid',
        warningCodes: [],
        blockingCodes: [],
        floorPriceHidden: true,
      ),
      updatedAt: DateTime.utc(2026, 7, 1),
    );

    expect(
      priceRuleListBodyBranch(const PriceRuleListLoading(isFirstLoad: true)),
      PriceRuleListBodyBranch.skeleton,
    );
    expect(
      priceRuleListBodyBranch(
        const PriceRuleListError(message: 'err', items: []),
      ),
      PriceRuleListBodyBranch.pageError,
    );
    expect(
      priceRuleListBodyBranch(
        PriceRuleListError(message: 'err', items: [item]),
      ),
      PriceRuleListBodyBranch.list,
    );
    expect(
      priceRuleListBodyBranch(
        const PriceRuleListLoaded(items: [], query: 'xyz'),
      ),
      PriceRuleListBodyBranch.noResult,
    );
    expect(
      priceRuleListBodyBranch(const PriceRuleListLoaded(items: [])),
      PriceRuleListBodyBranch.empty,
    );
    expect(
      priceRuleListBodyBranch(const PriceRuleListNoPermission()),
      PriceRuleListBodyBranch.noPermission,
    );
  });

  test('table layout', () {
    final full = priceRuleTableLayout(1090);
    expect(full.showEffective, isTrue);
    expect(full.showListPrice, isTrue);
    expect(full.customerWidth, closeTo(202.3, 0.2));
    expect(full.productWidth, closeTo(215.7, 0.2));

    final mid = priceRuleTableLayout(834);
    expect(mid.showEffective, isFalse);
    expect(mid.showListPrice, isTrue);

    final narrow = priceRuleTableLayout(734);
    expect(narrow.showEffective, isFalse);
    expect(narrow.showListPrice, isFalse);
  });
}
