import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/data/pricing_errors.dart';
import 'package:erp/features/pricing/logic/price_rule_detail_cubit.dart';
import 'package:erp/features/pricing/presentation/routing/pricing_subroute_page.dart';
import 'package:erp/features/pricing/presentation/widgets/detail/price_rule_detail_prompts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../pricing_e2e_harness.dart';

CustomerPriceRuleDetailDto _promptRule({
  CustomerPriceRuleStatus persistedStatus = CustomerPriceRuleStatus.active,
  CustomerPriceRuleDerivedStatus derivedStatus =
      CustomerPriceRuleDerivedStatus.applying,
  List<String> availableActions = const ['edit', 'disable', 'history'],
}) {
  final from = DateTime.utc(2026, 7, 1);
  return CustomerPriceRuleDetailDto(
    id: 'r1',
    customer: const CustomerRefDto(
      customerId: 'c1',
      displayName: 'Công ty TNHH Thú y An Phát',
      status: 'active',
    ),
    productUnit: const ProductUnitRefDto(
      productId: 'p1',
      productName: 'Amoxicillin 500mg',
      productUnitId: 'u1',
      unitName: 'Hộp',
      sellableStatus: 'active',
    ),
    price: const MoneyDto(amountMinor: 105000, currencyCode: 'VND'),
    effectivePeriod: EffectivePeriodDto(effectiveFrom: from),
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
    createdAt: from,
    updatedBy: 'u1',
    updatedAt: from,
    version: 3,
    availableActions: availableActions,
  );
}

class _PromptRepo extends FakeCustomerPriceRuleRepository {
  _PromptRepo({
    super.detailResolver,
    super.reenablePrecheckScenario,
    super.reenableScenario,
  });

  Future<CustomerPriceRuleDetailDto> Function()? onDisable;
  Future<CustomerPriceRuleReenablePrecheckDto> Function()? onPrecheck;

  @override
  Future<CustomerPriceRuleDetailDto> disable({
    required String ruleId,
    required int expectedVersion,
    String? reason,
  }) async {
    calls.add(
      FakePricingCall('disable', {
        'ruleId': ruleId,
        'expectedVersion': expectedVersion,
        'reason': reason,
      }),
    );
    if (onDisable != null) return onDisable!();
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
    calls.add(
      FakePricingCall('precheckReenable', {
        'ruleId': ruleId,
        'expectedVersion': expectedVersion,
        'businessDate': businessDate,
      }),
    );
    if (onPrecheck != null) return onPrecheck!();
    return super.precheckReenable(
      ruleId: ruleId,
      expectedVersion: expectedVersion,
      businessDate: businessDate,
    );
  }
}

Future<BuildContext> _pumpHost(
  WidgetTester tester, {
  required bool isDialog,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  late BuildContext hostContext;
  await tester.pumpWidget(
    MaterialApp(
      theme: VTheme.lightTheme,
      home: PricingSubrouteScope(
        isDialog: isDialog,
        maxWidth: 760,
        child: Scaffold(
          body: Builder(
            builder: (context) {
              hostContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    ),
  );
  return hostContext;
}

void main() {
  testWidgets('narrow opens sheets, wide opens dialogs', (tester) async {
    final repo = _PromptRepo(detailResolver: (_) async => _promptRule());
    final cubit = PriceRuleDetailCubit(repository: repo);
    addTearDown(cubit.close);
    await cubit.loadDetail(ruleId: 'r1');

    final narrowCtx = await _pumpHost(tester, isDialog: false);
    unawaited(
      promptPriceRuleDisable(
        narrowCtx,
        rule: _promptRule(),
        cubit: cubit,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tắt giá riêng'), findsWidgets);
    expect(find.byKey(const Key('wgt_e02_u07_fr01_01')), findsOneWidget);
    expect(find.byKey(const Key('price_rule_disable_dialog')), findsNothing);

    Navigator.of(narrowCtx).pop();
    await tester.pumpAndSettle();

    final wideCtx = await _pumpHost(
      tester,
      isDialog: true,
      size: const Size(1280, 800),
    );
    unawaited(
      promptPriceRuleDisable(
        wideCtx,
        rule: _promptRule(),
        cubit: cubit,
      ),
    );
    await tester.pumpAndSettle();
    final dialogFinder = find.byKey(const Key('price_rule_disable_dialog'));
    expect(dialogFinder, findsOneWidget);
    expect(find.byKey(const Key('wgt_e02_u07_fr01_01')), findsOneWidget);
    expect(tester.getSize(dialogFinder).width, closeTo(480, 1));
  });

  testWidgets('disable texts kept', (tester) async {
    final repo = _PromptRepo(detailResolver: (_) async => _promptRule());
    final cubit = PriceRuleDetailCubit(repository: repo);
    addTearDown(cubit.close);
    await cubit.loadDetail(ruleId: 'r1');

    final ctx = await _pumpHost(tester, isDialog: false);
    unawaited(
      promptPriceRuleDisable(ctx, rule: _promptRule(), cubit: cubit),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tắt giá riêng?'), findsOneWidget);
    expect(
      find.text(
        'Giá riêng sẽ không còn áp dụng cho đơn hàng mới. Lịch sử vẫn được giữ lại.',
      ),
      findsOneWidget,
    );
    expect(find.text('105.000đ / Hộp'), findsOneWidget);
    expect(find.text('Lý do tắt (không bắt buộc)'), findsOneWidget);
    expect(find.text('Giữ giá riêng'), findsOneWidget);
    expect(
      find.byKey(const Key('btn_price_rule_disable_confirm')),
      findsOneWidget,
    );
  });

  testWidgets('disable reason capped 500', (tester) async {
    final repo = _PromptRepo(detailResolver: (_) async => _promptRule());
    final cubit = PriceRuleDetailCubit(repository: repo);
    addTearDown(cubit.close);
    await cubit.loadDetail(ruleId: 'r1');

    final ctx = await _pumpHost(
      tester,
      isDialog: true,
      size: const Size(1280, 800),
    );
    unawaited(
      promptPriceRuleDisable(ctx, rule: _promptRule(), cubit: cubit),
    );
    await tester.pumpAndSettle();

    final longText = 'a' * 600;
    await tester.enterText(
      find.byKey(const Key('input_price_rule_disable_reason')),
      longText,
    );
    await tester.pump();
    final tf = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('input_price_rule_disable_reason')),
        matching: find.byType(TextField),
      ),
    );
    expect(tf.controller?.text.length, 500);
  });

  testWidgets('disable done / failed / cancel', (tester) async {
    final repo = _PromptRepo(detailResolver: (_) async => _promptRule());
    final cubit = PriceRuleDetailCubit(repository: repo);
    addTearDown(cubit.close);
    await cubit.loadDetail(ruleId: 'r1');

    final ctx = await _pumpHost(
      tester,
      isDialog: true,
      size: const Size(1280, 800),
    );

    final fCancel = promptPriceRuleDisable(ctx, rule: _promptRule(), cubit: cubit);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_price_rule_disable_cancel')));
    await tester.pumpAndSettle();
    expect(await fCancel, PriceRulePromptOutcome.cancelled);

    final fDone = promptPriceRuleDisable(ctx, rule: _promptRule(), cubit: cubit);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_price_rule_disable_confirm')));
    await tester.pumpAndSettle();
    expect(await fDone, PriceRulePromptOutcome.done);

    repo.onDisable = () async => throw const AppException(PricingErrorCodes.systemError);
    final fFailed = promptPriceRuleDisable(ctx, rule: _promptRule(), cubit: cubit);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_price_rule_disable_confirm')));
    await tester.pumpAndSettle();
    expect(await fFailed, PriceRulePromptOutcome.failed);
    expect(find.byKey(const Key('price_rule_disable_dialog')), findsNothing);
  });

  testWidgets('cannot dismiss while submitting', (tester) async {
    final completer = Completer<CustomerPriceRuleDetailDto>();
    final repo = _PromptRepo(
      detailResolver: (_) async => _promptRule(),
    )..onDisable = () => completer.future;
    final cubit = PriceRuleDetailCubit(repository: repo);
    addTearDown(cubit.close);
    await cubit.loadDetail(ruleId: 'r1');

    final ctx = await _pumpHost(
      tester,
      isDialog: true,
      size: const Size(1280, 800),
    );
    final fut = promptPriceRuleDisable(ctx, rule: _promptRule(), cubit: cubit);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_price_rule_disable_confirm')));
    await tester.pump();

    expect(find.text('Đang tắt...'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.tapAt(const Offset(10, 10));
    await tester.pump();
    expect(find.byKey(const Key('price_rule_disable_dialog')), findsOneWidget);

    completer.complete(_promptRule(
      persistedStatus: CustomerPriceRuleStatus.disabled,
      derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
    ));
    await tester.pumpAndSettle();
    expect(await fut, PriceRulePromptOutcome.done);
  });

  testWidgets('reenable loading, error retry', (tester) async {
    var fail = true;
    final completer = Completer<CustomerPriceRuleReenablePrecheckDto>();
    final repo = _PromptRepo(
      detailResolver: (_) async => _promptRule(
        persistedStatus: CustomerPriceRuleStatus.disabled,
        derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
        availableActions: const ['edit', 'reenable', 'history'],
      ),
    )..onPrecheck = () async {
        if (fail) {
          fail = false;
          throw const AppException(PricingErrorCodes.systemError);
        }
        return completer.future;
      };
    final cubit = PriceRuleDetailCubit(repository: repo);
    addTearDown(cubit.close);
    await cubit.loadDetail(ruleId: 'r1');

    final ctx = await _pumpHost(
      tester,
      isDialog: true,
      size: const Size(1280, 800),
    );
    unawaited(
      promptPriceRuleReenable(
        ctx,
        rule: _promptRule(
          persistedStatus: CustomerPriceRuleStatus.disabled,
          derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
          availableActions: const ['edit', 'reenable', 'history'],
        ),
        cubit: cubit,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Không thể kiểm tra'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_price_rule_reenable_retry')));
    await tester.pump();
    expect(find.byType(VSkeleton), findsWidgets);

    completer.complete(
      CustomerPriceRuleReenablePrecheckDto(
        ruleVersion: 3,
        precheckToken: 'tk',
        businessDate: DateTime.utc(2026, 12, 4),
        validationOutcome: const RuleValidationOutcomeDto(
          outcome: 'valid',
          warningCodes: [],
          blockingCodes: [],
          floorPriceHidden: false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bật lại giá riêng?'), findsOneWidget);
  });

  testWidgets('reenable ok note', (tester) async {
    final rule = _promptRule(
      persistedStatus: CustomerPriceRuleStatus.disabled,
      derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
      availableActions: const ['edit', 'reenable', 'history'],
    );
    final repo = _PromptRepo(detailResolver: (_) async => rule);
    final cubit = PriceRuleDetailCubit(repository: repo);
    addTearDown(cubit.close);
    await cubit.loadDetail(ruleId: 'r1');

    final narrowCtx = await _pumpHost(tester, isDialog: false);
    unawaited(promptPriceRuleReenable(narrowCtx, rule: rule, cubit: cubit));
    await tester.pumpAndSettle();
    expect(find.byType(VBanner), findsOneWidget);
    expect(
      find.text(
        'Bật lại giá riêng này sẽ tự động ghi đè (xoá) giá riêng trùng (nếu có).',
      ),
      findsOneWidget,
    );

    Navigator.of(narrowCtx).pop();
    await tester.pumpAndSettle();

    final wideCtx = await _pumpHost(
      tester,
      isDialog: true,
      size: const Size(1280, 800),
    );
    unawaited(promptPriceRuleReenable(wideCtx, rule: rule, cubit: cubit));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'Bật lại giá riêng này sẽ tự động ghi đè (xoá) giá riêng trùng (nếu có).',
      ),
      findsOneWidget,
    );
  });

  testWidgets('reenable below floor ack', (tester) async {
    final rule = _promptRule(
      persistedStatus: CustomerPriceRuleStatus.disabled,
      derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
      availableActions: const ['edit', 'reenable', 'history'],
    );
    final repo = _PromptRepo(
      detailResolver: (_) async => rule,
      reenablePrecheckScenario: FakePricingScenario.reenablePrecheckWarning,
      reenableScenario: FakePricingScenario.reenableFloorOverrideOk,
    );
    final cubit = PriceRuleDetailCubit(repository: repo);
    addTearDown(cubit.close);
    await cubit.loadDetail(ruleId: 'r1');

    final ctx = await _pumpHost(
      tester,
      isDialog: true,
      size: const Size(1280, 800),
    );
    final fut = promptPriceRuleReenable(ctx, rule: rule, cubit: cubit);
    await tester.pumpAndSettle();

    final btnFinder = find.byKey(const Key('btn_price_rule_reenable_confirm'));
    expect(tester.widget<VButton>(btnFinder).onPressed, isNull);

    await tester.tap(find.byKey(const Key('chk_price_rule_reenable_ack')));
    await tester.pump();
    expect(tester.widget<VButton>(btnFinder).onPressed, isNotNull);

    await tester.tap(btnFinder);
    await tester.pumpAndSettle();
    expect(await fut, PriceRulePromptOutcome.done);
    final call = repo.calls.singleWhere((c) => c.method == 'reenable');
    expect(call.args['acknowledgeFloorWarning'], isTrue);
  });

  testWidgets('reenable blocked expired offers edit', (tester) async {
    final rule = _promptRule(
      persistedStatus: CustomerPriceRuleStatus.disabled,
      derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
      availableActions: const ['edit', 'reenable', 'history'],
    );
    final repo = _PromptRepo(
      detailResolver: (_) async => rule,
      reenablePrecheckScenario:
          FakePricingScenario.reenablePrecheckBlockedExpired,
    );
    final cubit = PriceRuleDetailCubit(repository: repo);
    addTearDown(cubit.close);
    await cubit.loadDetail(ruleId: 'r1');

    final ctx = await _pumpHost(
      tester,
      isDialog: true,
      size: const Size(1280, 800),
    );
    final fut = promptPriceRuleReenable(ctx, rule: rule, cubit: cubit);
    await tester.pumpAndSettle();

    expect(find.text('Không thể bật lại'), findsOneWidget);
    expect(
      find.text('Giá riêng đã hết hiệu lực, không thể bật lại.'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('btn_price_rule_reenable_edit')));
    await tester.pumpAndSettle();
    expect(await fut, PriceRulePromptOutcome.edit);
  });

  testWidgets('reenable blocked other no edit', (tester) async {
    final rule = _promptRule(
      persistedStatus: CustomerPriceRuleStatus.disabled,
      derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
      availableActions: const ['edit', 'reenable', 'history'],
    );
    final repo = _PromptRepo(
      detailResolver: (_) async => rule,
      reenablePrecheckScenario:
          FakePricingScenario.reenablePrecheckBlockedReference,
    );
    final cubit = PriceRuleDetailCubit(repository: repo);
    addTearDown(cubit.close);
    await cubit.loadDetail(ruleId: 'r1');

    final ctx = await _pumpHost(
      tester,
      isDialog: true,
      size: const Size(1280, 800),
    );
    unawaited(promptPriceRuleReenable(ctx, rule: rule, cubit: cubit));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('btn_price_rule_reenable_edit')), findsNothing);
    expect(find.byKey(const Key('btn_price_rule_reenable_cancel')), findsOneWidget);
  });
}
