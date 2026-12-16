import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/pricing/data/customer_price_rule_repository.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/data/pricing_errors.dart';
import 'package:erp/features/pricing/presentation/pages/pricing_detail_page.dart';
import 'package:erp/features/pricing/presentation/routing/pricing_subroute_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../pricing_e2e_harness.dart';
import '../support/pricing_detail_dto_builder.dart';

class _ScriptedRepo extends FakeCustomerPriceRuleRepository {
  _ScriptedRepo({
    super.detailResolver,
    super.reenableScenario,
    super.reenablePrecheckScenario,
  });

  CustomerPriceRuleReenablePrecheckDto? customPrecheck;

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
    if (customPrecheck != null) return customPrecheck!;
    return super.precheckReenable(
      ruleId: ruleId,
      expectedVersion: expectedVersion,
      businessDate: businessDate,
    );
  }
}

void _setPhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpDetailApp(
  WidgetTester tester,
  _ScriptedRepo repo, {
  String ruleId = 'r1',
  WidgetBuilder? editBuilder,
}) async {
  final getIt = GetIt.instance;
  await getIt.reset();
  getIt.registerSingleton<CustomerPriceRuleRepository>(repo);

  final router = GoRouter(
    initialLocation: '/pricing/$ruleId',
    routes: [
      GoRoute(
        path: '/pricing',
        builder: (context, state) => const Scaffold(body: Text('list')),
        routes: [
          GoRoute(
            path: ':ruleId',
            pageBuilder: (context, state) => PricingSubroutePage<void>(
              key: state.pageKey,
              maxWidth: 760,
              maxHeightFactor: 0.92,
              hideWhenCovered: true,
              child: PricingDetailPage(
                ruleId: state.pathParameters['ruleId']!,
                arrival: switch (state.extra) {
                  final PricingDetailArrival a => a,
                  _ => null,
                },
              ),
            ),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (context, state) =>
                    editBuilder?.call(context) ??
                    const Scaffold(body: Text('edit')),
              ),
              GoRoute(
                path: 'history',
                builder: (context, state) =>
                    const Scaffold(body: Text('history')),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  await tester.pumpWidget(
    MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
  );
  await tester.pumpAndSettle();
}

void main() {
  tearDown(() async {
    await tearDownPricingE2E();
  });

  testWidgets('t0_disable_payload', (tester) async {
    _setPhoneSize(tester);
    final repo = _ScriptedRepo(
      detailResolver: (_) async => buildPricingDetailDto(
        id: 'r1',
        availableActions: const ['edit', 'disable', 'history'],
      ),
    );
    await _pumpDetailApp(tester, repo);

    // T4-F5 Q8: mở "Tắt giá riêng" qua "Nâng cao".
    await tester.ensureVisible(
      find.byKey(const Key('btn_price_rule_detail_advanced')),
    );
    await tester.tap(find.byKey(const Key('btn_price_rule_detail_advanced')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('btn_price_rule_disable')));
    await tester.tap(find.byKey(const Key('btn_price_rule_disable')));
    await tester.pumpAndSettle();

    // Nhập lý do có khoảng trắng hai đầu
    await tester.enterText(find.byType(TextField), '  Khách ngưng  ');
    await tester.pump();
    await tester.tap(find.widgetWithText(VButton, 'Tắt giá riêng'));
    await tester.pumpAndSettle();

    var disableCalls = repo.calls.where((c) => c.method == 'disable').toList();
    expect(disableCalls.length, 1);
    expect(disableCalls.single.args['expectedVersion'], 1);
    expect(disableCalls.single.args['reason'], 'Khách ngưng');

    // Lý do rỗng -> reason null
    repo.calls.clear();
    await _pumpDetailApp(tester, repo);
    // T4-F5 Q8: mở "Tắt giá riêng" qua "Nâng cao".
    await tester.ensureVisible(
      find.byKey(const Key('btn_price_rule_detail_advanced')),
    );
    await tester.tap(find.byKey(const Key('btn_price_rule_detail_advanced')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('btn_price_rule_disable')));
    await tester.tap(find.byKey(const Key('btn_price_rule_disable')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(VButton, 'Tắt giá riêng'));
    await tester.pumpAndSettle();

    disableCalls = repo.calls.where((c) => c.method == 'disable').toList();
    expect(disableCalls.length, 1);
    expect(disableCalls.single.args['reason'], isNull);
  });

  testWidgets('t0_reenable_payload', (tester) async {
    _setPhoneSize(tester);
    final repo = _ScriptedRepo(
      detailResolver: (_) async => buildPricingDetailDto(
        id: 'r1',
        persistedStatus: CustomerPriceRuleStatus.disabled,
        derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
        availableActions: const ['edit', 'reenable', 'history'],
      ),
    )..customPrecheck = CustomerPriceRuleReenablePrecheckDto(
        ruleVersion: 8,
        precheckToken: 'tk',
        businessDate: DateTime.utc(2026, 12, 4),
        validationOutcome: const RuleValidationOutcomeDto(
          outcome: 'valid',
          warningCodes: [],
          blockingCodes: [],
          floorPriceHidden: false,
        ),
      );
    await _pumpDetailApp(tester, repo);

    // T4-F5 Q8: mở "Bật lại giá riêng" từ chân trang.
    await tester.tap(find.byKey(const Key('btn_price_rule_reenable')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_price_rule_reenable_confirm')));
    await tester.pumpAndSettle();

    final reenableCalls = repo.calls.where((c) => c.method == 'reenable').toList();
    expect(reenableCalls.length, 1);
    expect(reenableCalls.single.args['expectedVersion'], 8);
    expect(reenableCalls.single.args['precheckToken'], 'tk');
    expect(reenableCalls.single.args['acknowledgeFloorWarning'], isFalse);
    expect(reenableCalls.single.args['acknowledgeOverwrite'], isTrue);
  });

  testWidgets('t0_reenable_floor_ack', (tester) async {
    _setPhoneSize(tester);
    final repo = _ScriptedRepo(
      detailResolver: (_) async => buildPricingDetailDto(
        id: 'r1',
        persistedStatus: CustomerPriceRuleStatus.disabled,
        derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
        availableActions: const ['edit', 'reenable', 'history'],
      ),
      reenablePrecheckScenario: FakePricingScenario.reenablePrecheckWarning,
      reenableScenario: FakePricingScenario.reenableFloorOverrideOk,
    );
    await _pumpDetailApp(tester, repo);

    // T4-F5 Q8: mở "Bật lại giá riêng" từ chân trang.
    await tester.tap(find.byKey(const Key('btn_price_rule_reenable')));
    await tester.pumpAndSettle();

    final confirmBtn = tester.widget<VButton>(
      find.byKey(const Key('btn_price_rule_reenable_confirm')),
    );
    expect(confirmBtn.onPressed, isNull);

    await tester.tap(find.byType(VCheckbox));
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_price_rule_reenable_confirm')));
    await tester.pumpAndSettle();

    final reenableCalls = repo.calls.where((c) => c.method == 'reenable').toList();
    expect(reenableCalls.length, 1);
    expect(reenableCalls.single.args['acknowledgeFloorWarning'], isTrue);
  });

  testWidgets('t0_reenable_blocked_text', (tester) async {
    _setPhoneSize(tester);
    final repo = _ScriptedRepo(
      detailResolver: (_) async => buildPricingDetailDto(
        id: 'r1',
        persistedStatus: CustomerPriceRuleStatus.disabled,
        derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
        availableActions: const ['edit', 'reenable', 'history'],
      ),
      reenablePrecheckScenario:
          FakePricingScenario.reenablePrecheckBlockedExpired,
    );
    await _pumpDetailApp(tester, repo);

    // T4-F5 Q8: mở "Bật lại giá riêng" từ chân trang.
    await tester.tap(find.byKey(const Key('btn_price_rule_reenable')));
    await tester.pumpAndSettle();

    expect(find.text('Không thể bật lại'), findsOneWidget);
    expect(
      find.text('Giá riêng đã hết hiệu lực, không thể bật lại.'),
      findsOneWidget,
    );
  });

  testWidgets('t0_edit_return_reloads', (tester) async {
    _setPhoneSize(tester);
    final dto = buildPricingDetailDto(
      id: 'r1',
      availableActions: const ['edit', 'disable', 'history'],
    );
    final repo = _ScriptedRepo(detailResolver: (_) async => dto);
    await _pumpDetailApp(
      tester,
      repo,
      editBuilder: (context) => Scaffold(
        body: VButton(
          label: 'Hoàn tất sửa',
          onPressed: () => context.pop(dto),
        ),
      ),
    );

    expect(repo.getDetailCalls, 1);

    // T4-F5 Q8: mở "Sửa" từ thanh trên.
    await tester.tap(find.byKey(const Key('btn_price_rule_detail_edit')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hoàn tất sửa'));
    await tester.pumpAndSettle();

    expect(repo.getDetailCalls, 2);
  });

  testWidgets('t0_detail_states_text', (tester) async {
    _setPhoneSize(tester);

    // NOT_FOUND
    final notFoundRepo = _ScriptedRepo(
      detailResolver: (_) async =>
          throw const AppException(PricingErrorCodes.notFound),
    );
    await _pumpDetailApp(tester, notFoundRepo);
    expect(find.text('Không tìm thấy'), findsOneWidget);
    expect(
      find.text('Mức giá riêng này không tồn tại hoặc đã bị xóa.'),
      findsOneWidget,
    );

    // NO_PERMISSION
    final noPermRepo = _ScriptedRepo(
      detailResolver: (_) async =>
          throw const AppException(PricingErrorCodes.noPermission),
    );
    await _pumpDetailApp(tester, noPermRepo);
    expect(find.text('Không có quyền truy cập'), findsOneWidget);

    // Disabled + empty reason + migration source
    final disabledRepo = _ScriptedRepo(
      detailResolver: (_) async => buildPricingDetailDto(
        id: 'r1',
        sourceType: CustomerPriceRuleSourceType.migration,
        persistedStatus: CustomerPriceRuleStatus.disabled,
        derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
        disabledAt: DateTime.utc(2026, 9, 2, 9, 40),
        disabledByName: 'Trần Minh Đức',
        disabledReason: '',
        availableActions: const ['edit', 'reenable', 'history'],
      ),
    );
    await _pumpDetailApp(tester, disabledRepo);
    expect(find.text('Người tắt'), findsOneWidget);
    expect(find.text('Trần Minh Đức'), findsOneWidget);
    expect(find.text('Lý do'), findsOneWidget);
    expect(find.text('Không có'), findsOneWidget);
    expect(find.text('Hệ thống'), findsWidgets);
  });
}
