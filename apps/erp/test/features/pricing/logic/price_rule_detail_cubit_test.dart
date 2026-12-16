import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/data/pricing_errors.dart';
import 'package:erp/features/pricing/presentation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pricing_e2e_harness.dart';

void main() {
  test('detail_maps_no_permission_not_found_error', () async {
    final noPermissionCubit = PriceRuleDetailCubit(
      repository: _ErrorDetailRepository(PricingErrorCodes.noPermission),
    );
    await noPermissionCubit.loadDetail(ruleId: 'fake-rule-1');
    expect(noPermissionCubit.state, isA<PriceRuleDetailNoPermission>());
    await noPermissionCubit.close();

    final notFoundCubit = PriceRuleDetailCubit(
      repository: FakeCustomerPriceRuleRepository(
        detailScenario: FakePricingScenario.ruleDetailNotFound,
      ),
    );
    await notFoundCubit.loadDetail(ruleId: 'fake-rule-1');
    expect(notFoundCubit.state, isA<PriceRuleDetailNotFound>());
    await notFoundCubit.close();

    final systemErrorCubit = PriceRuleDetailCubit(
      repository: _ErrorDetailRepository(PricingErrorCodes.systemError),
    );
    await systemErrorCubit.loadDetail(ruleId: 'fake-rule-1');
    expect(
      systemErrorCubit.state,
      isA<PriceRuleDetailError>().having(
        (s) => s.message,
        'message',
        'Không thể tải chi tiết. Vui lòng thử lại.',
      ),
    );
    await systemErrorCubit.close();
  });

  test('detail_shows_rule_when_history_fails', () async {
    final cubit = PriceRuleDetailCubit(
      repository: FakeCustomerPriceRuleRepository(
        detailScenario: FakePricingScenario.ruleDetailActive,
        historyScenario: FakePricingScenario.historySystemError,
      ),
    );

    await cubit.loadDetail(ruleId: 'fake-rule-1');

    expect(cubit.state, isA<PriceRuleDetailLoaded>());
    final loaded = cubit.state as PriceRuleDetailLoaded;
    expect(loaded.rule.id, 'fake-rule-1');
    expect(loaded.recentActivities, isEmpty);
    expect(loaded.recentFailed, isTrue);
    await cubit.close();
  });

  test('no history permission skips call', () async {
    final repo = FakeCustomerPriceRuleRepository(
      detailResolver: (_) async => _detailDto(availableActions: const ['edit']),
    );
    final cubit = PriceRuleDetailCubit(repository: repo);

    await cubit.loadDetail(ruleId: 'r1');

    expect(repo.calls.where((c) => c.method == 'getHistory'), isEmpty);
    final loaded = cubit.state as PriceRuleDetailLoaded;
    expect(loaded.recentActivities, isEmpty);
    expect(loaded.recentFailed, isFalse);
    await cubit.close();
  });

  test('history refresh after disable emits', () async {
    var disabled = false;
    final repo = _ScriptedDetailRepo(
      onGetDetail: (_) async => _detailDto(
        version: disabled ? 2 : 1,
        persistedStatus: disabled
            ? CustomerPriceRuleStatus.disabled
            : CustomerPriceRuleStatus.active,
        derivedStatus: disabled
            ? CustomerPriceRuleDerivedStatus.disabled
            : CustomerPriceRuleDerivedStatus.applying,
        availableActions: disabled
            ? const ['edit', 'reenable', 'history']
            : const ['edit', 'disable', 'history'],
      ),
      onGetHistory: (_) async => CursorPageDto(
        items: [
          if (disabled) _activity('a-dis', CustomerPriceRuleActivityType.disabled),
          _activity('a3', CustomerPriceRuleActivityType.updated),
          _activity('a2', CustomerPriceRuleActivityType.created),
          if (!disabled) _activity('a1', CustomerPriceRuleActivityType.created),
        ],
        hasMore: false,
      ),
      onDisable: (_, _, _) async {
        disabled = true;
        return _detailDto(
          version: 2,
          persistedStatus: CustomerPriceRuleStatus.disabled,
          derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
          availableActions: const ['edit', 'reenable', 'history'],
        );
      },
    );
    final cubit = PriceRuleDetailCubit(repository: repo);
    await cubit.loadDetail(ruleId: 'r1');
    expect((cubit.state as PriceRuleDetailLoaded).recentActivities, hasLength(3));

    final states = <PriceRuleDetailState>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.disableRule(ruleId: 'r1', expectedVersion: 1);
    await Future<void>.delayed(Duration.zero);

    await sub.cancel();
    final last = cubit.state as PriceRuleDetailLoaded;
    expect(last.recentActivities, hasLength(3));
    expect(last.recentActivities.first.activityType, CustomerPriceRuleActivityType.disabled);
    expect(states.last, last);
    await cubit.close();
  });

  test('refresh keeps content on error', () async {
    var shouldFail = false;
    final repo = _ScriptedDetailRepo(
      onGetDetail: (_) async {
        if (shouldFail) throw const AppException(PricingErrorCodes.systemError);
        return _detailDto();
      },
    );
    final cubit = PriceRuleDetailCubit(repository: repo);
    await cubit.loadDetail(ruleId: 'r1');
    final initial = cubit.state as PriceRuleDetailLoaded;

    final emitted = <PriceRuleDetailState>[];
    final sub = cubit.stream.listen(emitted.add);
    shouldFail = true;
    await cubit.refresh();
    await sub.cancel();

    expect(emitted.whereType<PriceRuleDetailLoading>(), isEmpty);
    expect(cubit.state, same(initial));
    await cubit.close();
  });

  test('refresh not found', () async {
    var notFound = false;
    final repo = _ScriptedDetailRepo(
      onGetDetail: (_) async {
        if (notFound) throw const AppException(PricingErrorCodes.notFound);
        return _detailDto();
      },
    );
    final cubit = PriceRuleDetailCubit(repository: repo);
    await cubit.loadDetail(ruleId: 'r1');

    notFound = true;
    await cubit.refresh();
    expect(cubit.state, isA<PriceRuleDetailNotFound>());
    await cubit.close();
  });

  test('state changed refreshes', () async {
    var serverVersion = 5;
    final repo = _ScriptedDetailRepo(
      onGetDetail: (_) async => _detailDto(version: serverVersion),
      onDisable: (_, _, _) async =>
          throw const AppException(PricingErrorCodes.stateChanged),
    );
    final cubit = PriceRuleDetailCubit(repository: repo);
    await cubit.loadDetail(ruleId: 'r1');
    serverVersion = 6;

    final res = await cubit.disableRule(ruleId: 'r1', expectedVersion: 5);
    expect(res, isNull);
    expect(
      cubit.actionErrorMessage,
      'Dữ liệu đã thay đổi. Vui lòng tải lại và thử lại.',
    );
    expect(repo.getDetailCalls, 2);
    expect((cubit.state as PriceRuleDetailLoaded).rule.version, 6);
    await cubit.close();
  });

  test('precheck state changed refreshes', () async {
    var serverVersion = 5;
    final repo = _ScriptedDetailRepo(
      onGetDetail: (_) async => _detailDto(version: serverVersion),
      onPrecheck: (_, _) async =>
          throw const AppException(PricingErrorCodes.stateChanged),
    );
    final cubit = PriceRuleDetailCubit(repository: repo);
    await cubit.loadDetail(ruleId: 'r1');
    serverVersion = 7;

    final res = await cubit.precheckReenable(ruleId: 'r1', expectedVersion: 5);
    expect(res, isNull);
    expect(repo.getDetailCalls, 2);
    expect((cubit.state as PriceRuleDetailLoaded).rule.version, 7);
    await cubit.close();
  });

  test('disable_error_restores_previous_and_sets_message', () async {
    final cubit = PriceRuleDetailCubit(
      repository: FakeCustomerPriceRuleRepository(
        detailScenario: FakePricingScenario.ruleDetailActive,
        disableScenario: FakePricingScenario.disableRuleStateChanged,
        historyScenario: FakePricingScenario.historyEmptyLegacy,
      ),
    );

    await cubit.loadDetail(ruleId: 'fake-rule-1');
    final previous = cubit.state as PriceRuleDetailLoaded;

    final result = await cubit.disableRule(
      ruleId: previous.rule.id,
      expectedVersion: previous.rule.version,
    );

    expect(result, isNull);
    expect(cubit.state, isA<PriceRuleDetailLoaded>());
    expect((cubit.state as PriceRuleDetailLoaded).rule.id, previous.rule.id);
    expect(
      cubit.actionErrorMessage,
      'Dữ liệu đã thay đổi. Vui lòng tải lại và thử lại.',
    );
    await cubit.close();
  });

  test('reenable_passes_acknowledge_overwrite', () async {
    final repo = FakeCustomerPriceRuleRepository(
      detailScenario: FakePricingScenario.ruleDetailDisabled,
      reenableScenario: FakePricingScenario.reenableOk,
      historyScenario: FakePricingScenario.historyEmptyLegacy,
    );
    final cubit = PriceRuleDetailCubit(repository: repo);
    await cubit.loadDetail(ruleId: 'fake-rule-1');
    final rule = (cubit.state as PriceRuleDetailLoaded).rule;

    final result = await cubit.reenableRule(
      ruleId: rule.id,
      expectedVersion: rule.version,
      acknowledgeFloorWarning: true,
      precheckToken: 'tok-1',
    );

    expect(result, isNotNull);
    final reenableCall = repo.calls.singleWhere((c) => c.method == 'reenable');
    expect(reenableCall.args['acknowledgeOverwrite'], isTrue);
    expect(reenableCall.args['acknowledgeFloorWarning'], isTrue);
    expect(reenableCall.args['precheckToken'], 'tok-1');
    await cubit.close();
  });
}

final class _ErrorDetailRepository extends FakeCustomerPriceRuleRepository {
  _ErrorDetailRepository(this.code);

  final String code;

  @override
  Future<CustomerPriceRuleDetailDto> getDetail({
    required String ruleId,
    required DateTime businessDate,
  }) async {
    throw AppException(code);
  }
}

final class _ScriptedDetailRepo extends FakeCustomerPriceRuleRepository {
  _ScriptedDetailRepo({
    required this.onGetDetail,
    this.onGetHistory,
    this.onDisable,
    this.onPrecheck,
  });

  final Future<CustomerPriceRuleDetailDto> Function(String ruleId) onGetDetail;
  final Future<CursorPageDto<CustomerPriceRuleActivityDto>> Function(
    String ruleId,
  )? onGetHistory;
  final Future<CustomerPriceRuleDetailDto> Function(
    String ruleId,
    int expectedVersion,
    String? reason,
  )? onDisable;
  final Future<CustomerPriceRuleReenablePrecheckDto> Function(
    String ruleId,
    int expectedVersion,
  )? onPrecheck;

  @override
  Future<CustomerPriceRuleDetailDto> getDetail({
    required String ruleId,
    required DateTime businessDate,
  }) async {
    calls.add(
      FakePricingCall('getDetail', {
        'ruleId': ruleId,
        'businessDate': businessDate,
      }),
    );
    return onGetDetail(ruleId);
  }

  @override
  Future<CursorPageDto<CustomerPriceRuleActivityDto>> getHistory({
    required String ruleId,
    String? cursor,
    int limit = 50,
  }) async {
    calls.add(
      FakePricingCall('getHistory', {
        'ruleId': ruleId,
        'cursor': cursor,
        'limit': limit,
      }),
    );
    if (onGetHistory != null) return onGetHistory!(ruleId);
    return super.getHistory(ruleId: ruleId, cursor: cursor, limit: limit);
  }

  @override
  Future<CustomerPriceRuleDetailDto> disable({
    required String ruleId,
    required int expectedVersion,
    String? reason,
  }) async {
    if (onDisable != null) return onDisable!(ruleId, expectedVersion, reason);
    return super.disable(
      ruleId: ruleId,
      expectedVersion: expectedVersion,
      reason: reason,
    );
  }

  @override
  Future<CustomerPriceRuleReenablePrecheckDto> precheckReenable({
    required String ruleId,
    required int expectedVersion,
    required DateTime businessDate,
  }) async {
    if (onPrecheck != null) return onPrecheck!(ruleId, expectedVersion);
    return super.precheckReenable(
      ruleId: ruleId,
      expectedVersion: expectedVersion,
      businessDate: businessDate,
    );
  }
}

CustomerPriceRuleDetailDto _detailDto({
  int version = 1,
  CustomerPriceRuleStatus persistedStatus = CustomerPriceRuleStatus.active,
  CustomerPriceRuleDerivedStatus derivedStatus =
      CustomerPriceRuleDerivedStatus.applying,
  List<String> availableActions = const ['edit', 'disable', 'history'],
}) {
  final at = DateTime.utc(2026, 7, 1);
  return CustomerPriceRuleDetailDto(
    id: 'r1',
    customer: const CustomerRefDto(
      customerId: 'c1',
      displayName: 'An Phát',
      status: 'active',
    ),
    productUnit: const ProductUnitRefDto(
      productId: 'p1',
      productName: 'Amoxicillin',
      productUnitId: 'u1',
      unitName: 'Hộp',
      sellableStatus: 'active',
    ),
    price: const MoneyDto(amountMinor: 105000, currencyCode: 'VND'),
    effectivePeriod: EffectivePeriodDto(effectiveFrom: at),
    ruleType: CustomerPriceRuleType.specialPrice,
    sourceType: CustomerPriceRuleSourceType.manual,
    persistedStatus: persistedStatus,
    derivedStatus: derivedStatus,
    validationOutcome: const RuleValidationOutcomeDto(
      outcome: 'valid',
      warningCodes: [],
      blockingCodes: [],
      floorPriceHidden: false,
    ),
    referenceHealth: const CustomerPriceRuleReferenceHealthDto(
      customerState: CustomerPriceRuleReferenceState.valid,
      productUnitState: CustomerPriceRuleReferenceState.valid,
      priceBandState: CustomerPriceRulePriceBandState.current,
      issueCodes: [],
      usedStoredPriceBandSnapshot: false,
    ),
    sourceTrace: const CustomerPriceRuleSourceTraceDto(hidden: false),
    createdBy: 'u1',
    createdAt: at,
    updatedBy: 'u1',
    updatedAt: at,
    version: version,
    availableActions: availableActions,
  );
}

CustomerPriceRuleActivityDto _activity(
  String id,
  CustomerPriceRuleActivityType type,
) {
  return CustomerPriceRuleActivityDto(
    id: id,
    activityType: type,
    actor: const CustomerPriceRuleActivityActorDto(
      actorId: 'u1',
      displayName: 'Đức',
      isSystemActor: false,
    ),
    sourceType: CustomerPriceRuleSourceType.manual,
    createdAt: DateTime.utc(2026, 10, 5),
    oldValue: const {},
    newValue: const {},
    reason: null,
    sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
    sensitiveValuesHidden: false,
  );
}
