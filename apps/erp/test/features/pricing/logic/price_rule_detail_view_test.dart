import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_detail_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pricing_detail_dto_builder.dart';

void main() {
  test('today position', () {
    final today = DateTime.utc(2026, 12, 4);
    expect(
      priceRuleTodayPosition(
        from: DateTime.utc(2026, 12, 5),
        to: DateTime.utc(2027, 3, 31),
        today: today,
      ),
      0,
    );
    expect(
      priceRuleTodayPosition(
        from: DateTime.utc(2026, 3, 1),
        to: DateTime.utc(2026, 9, 30),
        today: today,
      ),
      100,
    );
    // 01/07/2026 -> 04/12/2026 = 156 ngày; end = t0 + max(30, 78) = t0 + 78 -> 156 / 234 = 66.666 -> 67
    expect(
      priceRuleTodayPosition(
        from: DateTime.utc(2026, 7, 1),
        to: null,
        today: today,
      ),
      67,
    );
    expect(
      priceRuleTodayPosition(
        from: DateTime.utc(2026, 12, 1),
        to: DateTime.utc(2027, 3, 31),
        today: today,
      ),
      3,
    );
    // Nửa .5 làm tròn lên: 1 ngày trên 2 ngày = 50; 1 ngày trên 200 -> 0.5 -> 1
    expect(
      priceRuleTodayPosition(
        from: DateTime.utc(2026, 1, 1),
        to: DateTime.utc(2026, 7, 20), // 200 ngày
        today: DateTime.utc(2026, 1, 2), // 1 ngày -> 0.5% -> 1
      ),
      1,
    );
  });

  test('percent vs list', () {
    expect(priceRulePercentVsListText(105000, 125000), '−16,0%');
    expect(priceRulePercentVsListText(130000, 125000), '+4,0%');
    expect(priceRulePercentVsListText(125000, 125000), '0,0%');
    expect(priceRulePercentVsListText(105000, null), isNull);
    expect(priceRulePercentVsListText(105000, 0), isNull);
  });

  test('issue text', () {
    expect(
      priceRuleIssueText('customer_reference_missing'),
      'Khách hàng không còn tồn tại',
    );
    expect(
      priceRuleIssueText('customer_reference_inactive'),
      'Khách hàng đã ngừng hoạt động',
    );
    expect(
      priceRuleIssueText('product_unit_reference_missing'),
      'Sản phẩm hoặc đơn vị bán không còn tồn tại',
    );
    expect(
      priceRuleIssueText('product_unit_reference_inactive'),
      'Đơn vị bán của sản phẩm đã ngừng sử dụng',
    );
    expect(
      priceRuleIssueText('price_band_minor_units_invalid'),
      'Khung giá của sản phẩm không hợp lệ',
    );
    expect(
      priceRuleIssueText('price_band_currency_mismatch'),
      'Đơn vị tiền tệ không khớp với sản phẩm hiện tại',
    );
    expect(
      priceRuleIssueText('xyz'),
      'Thông tin tham chiếu cần kiểm tra lại',
    );
  });

  test('review issues', () {
    final dto = _dtoWithOutcome(
      derivedStatus: CustomerPriceRuleDerivedStatus.needsReview,
      warningCodes: const ['below_floor_price'],
      issueCodes: const ['product_unit_reference_inactive'],
    );
    expect(priceRuleIsBelowFloor(dto), isTrue);
    expect(priceRuleShowsReview(dto), isTrue);
    expect(priceRuleReviewIssues(dto), const [
      'Giá riêng đang thấp hơn giá sàn hiện tại',
      'Đơn vị bán của sản phẩm đã ngừng sử dụng',
    ]);

    final emptyReview = _dtoWithOutcome(
      derivedStatus: CustomerPriceRuleDerivedStatus.needsReview,
      warningCodes: const [],
      issueCodes: const [],
    );
    expect(priceRuleShowsReview(emptyReview), isFalse);

    final disabledBelowFloor = _dtoWithOutcome(
      derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
      warningCodes: const ['below_floor_price'],
      issueCodes: const [],
    );
    expect(priceRuleIsBelowFloor(disabledBelowFloor), isTrue);
    expect(priceRuleShowsReview(disabledBelowFloor), isFalse);
  });

  test('floor text', () {
    final hidden = _dtoWithOutcome(floorPriceHidden: true);
    expect(priceRuleFloorText(hidden, wide: false), (text: 'Ẩn', money: false));
    expect(
      priceRuleFloorText(hidden, wide: true),
      (text: 'Ẩn theo quyền', money: false),
    );

    final missing = _dtoWithOutcome(floorPriceHidden: false, floorMinor: null);
    expect(priceRuleFloorText(missing, wide: false), (text: '—', money: false));
    expect(priceRuleFloorText(missing, wide: true), (text: '—', money: false));

    final present = _dtoWithOutcome(
      floorPriceHidden: false,
      floorMinor: 98000,
    );
    expect(
      priceRuleFloorText(present, wide: false),
      (text: '98.000đ', money: true),
    );
  });

  test('recent line', () {
    CustomerPriceRuleActivityDto act({
      required CustomerPriceRuleActivityType type,
      Map<String, Object?> oldValue = const {},
      Map<String, Object?> newValue = const {},
      String? reason,
    }) => CustomerPriceRuleActivityDto(
      id: 'a1',
      activityType: type,
      actor: const CustomerPriceRuleActivityActorDto(
        actorId: 'u1',
        displayName: 'Lan',
        isSystemActor: false,
      ),
      sourceType: CustomerPriceRuleSourceType.manual,
      createdAt: DateTime.utc(2026, 10, 5),
      oldValue: oldValue,
      newValue: newValue,
      reason: reason,
      sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
      sensitiveValuesHidden: false,
    );

    expect(
      priceRuleRecentLine(
        act(
          type: CustomerPriceRuleActivityType.updated,
          oldValue: const {'rule_price_minor': 110000},
          newValue: const {'rule_price_minor': 105000},
        ),
      ),
      '110.000đ → 105.000đ',
    );
    expect(
      priceRuleRecentLine(
        act(
          type: CustomerPriceRuleActivityType.disabled,
          reason: 'Khách tạm ngưng nhập hàng',
        ),
      ),
      'Khách tạm ngưng nhập hàng',
    );
    expect(
      priceRuleRecentLine(
        act(
          type: CustomerPriceRuleActivityType.reenabled,
          newValue: const {'rule_price_minor': 110000},
        ),
      ),
      'Giá 110.000đ',
    );
    expect(
      priceRuleRecentLine(act(type: CustomerPriceRuleActivityType.created)),
      '',
    );
  });

  test('reenable offers edit', () {
    const expiredBlocked = RuleValidationOutcomeDto(
      outcome: 'blocked',
      warningCodes: [],
      blockingCodes: ['effective_period_expired'],
      floorPriceHidden: false,
    );
    expect(priceRuleReenableOffersEdit(expiredBlocked, const ['edit']), isTrue);
    expect(priceRuleReenableOffersEdit(expiredBlocked, const []), isFalse);

    const customerBlocked = RuleValidationOutcomeDto(
      outcome: 'blocked',
      warningCodes: [],
      blockingCodes: ['customer_reference_invalid'],
      floorPriceHidden: false,
    );
    expect(priceRuleReenableOffersEdit(customerBlocked, const ['edit']), isFalse);

    const valid = RuleValidationOutcomeDto(
      outcome: 'valid',
      warningCodes: [],
      blockingCodes: [],
      floorPriceHidden: false,
    );
    expect(priceRuleReenableOffersEdit(valid, const ['edit']), isFalse);
  });
}

CustomerPriceRuleDetailDto _dtoWithOutcome({
  CustomerPriceRuleDerivedStatus derivedStatus =
      CustomerPriceRuleDerivedStatus.applying,
  List<String> warningCodes = const [],
  List<String> issueCodes = const [],
  bool floorPriceHidden = false,
  int? floorMinor,
}) {
  final base = buildPricingDetailDto(derivedStatus: derivedStatus);
  return CustomerPriceRuleDetailDto(
    id: base.id,
    customer: base.customer,
    productUnit: base.productUnit,
    price: base.price,
    effectivePeriod: base.effectivePeriod,
    ruleType: base.ruleType,
    sourceType: base.sourceType,
    persistedStatus: base.persistedStatus,
    derivedStatus: derivedStatus,
    validationOutcome: RuleValidationOutcomeDto(
      outcome: warningCodes.isNotEmpty ? 'warning' : 'valid',
      warningCodes: warningCodes,
      blockingCodes: const [],
      floorPriceHidden: floorPriceHidden,
      floorPrice: floorMinor == null
          ? null
          : MoneyDto(amountMinor: floorMinor, currencyCode: 'VND'),
    ),
    referenceHealth: CustomerPriceRuleReferenceHealthDto(
      customerState: CustomerPriceRuleReferenceState.valid,
      productUnitState: CustomerPriceRuleReferenceState.valid,
      priceBandState: CustomerPriceRulePriceBandState.current,
      issueCodes: issueCodes,
      usedStoredPriceBandSnapshot: false,
    ),
    sourceTrace: base.sourceTrace,
    createdBy: base.createdBy,
    createdAt: base.createdAt,
    updatedBy: base.updatedBy,
    updatedAt: base.updatedAt,
    version: base.version,
    availableActions: base.availableActions,
  );
}
