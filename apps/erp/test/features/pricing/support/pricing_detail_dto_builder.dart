import 'package:erp/features/pricing/data/models.dart';

CustomerPriceRuleDetailDto buildPricingDetailDto({
  String id = 'rule-1',
  CustomerPriceRuleSourceType sourceType = CustomerPriceRuleSourceType.manual,
  CustomerPriceRuleStatus persistedStatus = CustomerPriceRuleStatus.active,
  CustomerPriceRuleDerivedStatus derivedStatus =
      CustomerPriceRuleDerivedStatus.applying,
  String? note,
  int priceMinor = 90000,
  DateTime? disabledAt,
  String? disabledBy,
  String? disabledReason,
  List<String> availableActions = const [],
  String? updatedByName,
  String? disabledByName,
  DateTime? serverToday,
  int version = 1,
}) {
  final at = DateTime.utc(2026, 7, 16);
  return CustomerPriceRuleDetailDto(
    id: id,
    customer: const CustomerRefDto(
      customerId: '00000000-0000-4000-8000-000000000002',
      displayName: 'Phòng khám A',
      status: 'active',
    ),
    productUnit: const ProductUnitRefDto(
      productId: '00000000-0000-4000-8000-000000000003',
      productName: 'Vaccine A',
      productUnitId: '00000000-0000-4000-8000-000000000004',
      unitName: 'Lọ',
      sellableStatus: 'active',
    ),
    price: MoneyDto(amountMinor: priceMinor, currencyCode: 'VND'),
    effectivePeriod: EffectivePeriodDto(effectiveFrom: at),
    ruleType: CustomerPriceRuleType.specialPrice,
    sourceType: sourceType,
    persistedStatus: persistedStatus,
    derivedStatus: derivedStatus,
    note: note,
    validationOutcome: const RuleValidationOutcomeDto(
      outcome: 'notChecked',
      warningCodes: [],
      blockingCodes: [],
      floorPriceHidden: true,
    ),
    referenceHealth: const CustomerPriceRuleReferenceHealthDto(
      customerState: CustomerPriceRuleReferenceState.valid,
      productUnitState: CustomerPriceRuleReferenceState.valid,
      priceBandState: CustomerPriceRulePriceBandState.current,
      issueCodes: [],
      usedStoredPriceBandSnapshot: false,
    ),
    sourceTrace: const CustomerPriceRuleSourceTraceDto(hidden: false),
    createdBy: '00000000-0000-4000-8000-000000000005',
    createdAt: at,
    updatedBy: '00000000-0000-4000-8000-000000000005',
    updatedAt: at,
    version: version,
    availableActions: availableActions,
    disabledAt: disabledAt,
    disabledBy: disabledBy,
    disabledReason: disabledReason,
    updatedByName: updatedByName,
    disabledByName: disabledByName,
    serverToday: serverToday,
  );
}

CustomerPriceRuleActivityDto activityCreated({
  String id = 'a1',
  String actor = 'Nguyễn Thị Lan',
  DateTime? createdAt,
  int newPrice = 115000,
  String newFrom = '2026-07-01',
  String? newTo = '2026-12-31',
  String? reason,
  bool sensitiveValuesHidden = false,
  CustomerPriceRuleSourceType sourceType = CustomerPriceRuleSourceType.manual,
}) {
  return CustomerPriceRuleActivityDto(
    id: id,
    activityType: CustomerPriceRuleActivityType.created,
    actor: CustomerPriceRuleActivityActorDto(
      actorId: 'actor-$actor',
      displayName: actor,
      isSystemActor: false,
    ),
    sourceType: sourceType,
    oldValue: const {'status': 'none'},
    newValue: {
      'version': 1,
      'rule_price_minor': newPrice,
      'effective_from': newFrom,
      'effective_to': newTo,
    },
    reason: reason,
    sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
    sensitiveValuesHidden: sensitiveValuesHidden,
    createdAt: createdAt ?? DateTime.utc(2026, 7, 1, 1),
  );
}

CustomerPriceRuleActivityDto activityUpdated({
  String id = 'a5',
  String actor = 'Nguyễn Thị Lan',
  DateTime? createdAt,
  int oldPrice = 110000,
  int newPrice = 105000,
  String oldFrom = '2026-07-01',
  String newFrom = '2026-07-01',
  String? oldTo,
  String? newTo,
  String? oldNote,
  String? newNote,
  String? reason,
  bool sensitiveValuesHidden = false,
  CustomerPriceRuleSourceType sourceType = CustomerPriceRuleSourceType.manual,
}) {
  return CustomerPriceRuleActivityDto(
    id: id,
    activityType: CustomerPriceRuleActivityType.updated,
    actor: CustomerPriceRuleActivityActorDto(
      actorId: 'actor-$actor',
      displayName: actor,
      isSystemActor: false,
    ),
    sourceType: sourceType,
    oldValue: {
      'version': 1,
      'rule_price_minor': oldPrice,
      'effective_from': oldFrom,
      'effective_to': oldTo,
      'note': ?oldNote,
    },
    newValue: {
      'version': 2,
      'rule_price_minor': newPrice,
      'effective_from': newFrom,
      'effective_to': newTo,
      'note': ?newNote,
      'reason': ?reason,
    },
    reason: reason,
    sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
    sensitiveValuesHidden: sensitiveValuesHidden,
    createdAt: createdAt ?? DateTime.utc(2026, 10, 5, 3, 21),
  );
}

CustomerPriceRuleActivityDto activityDisabled({
  String id = 'a3',
  String actor = 'Trần Minh Đức',
  DateTime? createdAt,
  String? reason,
  bool sensitiveValuesHidden = false,
  CustomerPriceRuleSourceType sourceType = CustomerPriceRuleSourceType.manual,
}) {
  return CustomerPriceRuleActivityDto(
    id: id,
    activityType: CustomerPriceRuleActivityType.disabled,
    actor: CustomerPriceRuleActivityActorDto(
      actorId: 'actor-$actor',
      displayName: actor,
      isSystemActor: false,
    ),
    sourceType: sourceType,
    oldValue: const {'status': 'active', 'version': 2},
    newValue: const {'status': 'disabled', 'version': 3},
    reason: reason,
    sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
    sensitiveValuesHidden: sensitiveValuesHidden,
    createdAt: createdAt ?? DateTime.utc(2026, 9, 2, 9, 40),
  );
}

CustomerPriceRuleActivityDto activityReenabled({
  String id = 'a4',
  String actor = 'Trần Minh Đức',
  DateTime? createdAt,
  String? reason,
  bool sensitiveValuesHidden = false,
  CustomerPriceRuleSourceType sourceType = CustomerPriceRuleSourceType.manual,
}) {
  return CustomerPriceRuleActivityDto(
    id: id,
    activityType: CustomerPriceRuleActivityType.reenabled,
    actor: CustomerPriceRuleActivityActorDto(
      actorId: 'actor-$actor',
      displayName: actor,
      isSystemActor: false,
    ),
    sourceType: sourceType,
    oldValue: const {'status': 'disabled', 'version': 3},
    newValue: const {'status': 'active', 'version': 4},
    reason: reason,
    sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
    sensitiveValuesHidden: sensitiveValuesHidden,
    createdAt: createdAt ?? DateTime.utc(2026, 9, 18, 1, 5),
  );
}
