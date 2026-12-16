import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/pricing/data/customer_price_rule_repository.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/data/pricing_errors.dart';
import 'package:erp/features/pricing/presentation/pages/pricing_detail_page.dart';
import 'package:erp/features/pricing/presentation/widgets/detail/price_rule_detail_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../partner/support/fake_partner_repository.dart';
import '../../pricing_e2e_harness.dart';
import '../../support/pricing_detail_dto_builder.dart';

class _DetailE2ERepo extends FakeCustomerPriceRuleRepository {
  _DetailE2ERepo({
    super.reenablePrecheckScenario,
  });

  CustomerPriceRuleDetailDto Function(String id)? onDetail;
  Future<CursorPageDto<CustomerPriceRuleActivityDto>> Function(String id)?
  onHistory;
  Future<CustomerPriceRuleDetailDto> Function(
    String id,
    int version,
    String? reason,
  )?
  onDisable;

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
    if (onDetail != null) return onDetail!(ruleId);
    return super.getDetail(ruleId: ruleId, businessDate: businessDate);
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
    if (onHistory != null) return onHistory!(ruleId);
    return super.getHistory(ruleId: ruleId, cursor: cursor, limit: limit);
  }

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
    if (onDisable != null) return onDisable!(ruleId, expectedVersion, reason);
    return super.disable(
      ruleId: ruleId,
      expectedVersion: expectedVersion,
      reason: reason,
    );
  }
}

Future<void> _pumpRouter(
  WidgetTester tester,
  _DetailE2ERepo repo, {
  Size size = const Size(390, 844),
  String initialLocation = '/pricing/r1',
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final getIt = GetIt.instance;
  await getIt.reset();
  getIt.registerSingleton<CustomerPriceRuleRepository>(repo);
  getIt.registerSingleton<PartnerRepository>(FakePartnerRepository());

  await tester.pumpWidget(buildPricingRouter(initialLocation: initialLocation));
  await tester.pumpAndSettle();
}

CustomerPriceRuleActivityDto _disabledActivity() => CustomerPriceRuleActivityDto(
  id: 'a-dis',
  activityType: CustomerPriceRuleActivityType.disabled,
  actor: const CustomerPriceRuleActivityActorDto(
    actorId: 'u2',
    displayName: 'Trần Minh Đức',
    isSystemActor: false,
  ),
  sourceType: CustomerPriceRuleSourceType.manual,
  oldValue: const {},
  newValue: const {},
  reason: 'Khách tạm ngưng',
  sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
  sensitiveValuesHidden: false,
  createdAt: DateTime.utc(2026, 9, 2, 9, 40),
);

void main() {
  tearDown(() async {
    await tearDownPricingE2E();
  });

  testWidgets('iPhone disable flow', (tester) async {
    var disabled = false;
    final repo = _DetailE2ERepo()
      ..onDetail = ((id) => buildPricingDetailDto(
        id: id,
        version: disabled ? 2 : 1,
        persistedStatus: disabled
            ? CustomerPriceRuleStatus.disabled
            : CustomerPriceRuleStatus.active,
        derivedStatus: disabled
            ? CustomerPriceRuleDerivedStatus.disabled
            : CustomerPriceRuleDerivedStatus.applying,
        disabledAt: disabled ? DateTime.utc(2026, 9, 2, 9, 40) : null,
        disabledByName: disabled ? 'Trần Minh Đức' : null,
        disabledReason: disabled ? 'Khách tạm ngưng' : null,
        availableActions: disabled
            ? const ['edit', 'reenable', 'history']
            : const ['edit', 'disable', 'history'],
      ))
      ..onDisable = (id, ver, reason) async {
        disabled = true;
        return buildPricingDetailDto(
          id: id,
          version: 2,
          persistedStatus: CustomerPriceRuleStatus.disabled,
          derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
          disabledAt: DateTime.utc(2026, 9, 2, 9, 40),
          disabledByName: 'Trần Minh Đức',
          disabledReason: reason,
          availableActions: const ['edit', 'reenable', 'history'],
        );
      };

    await _pumpRouter(tester, repo, size: const Size(390, 844));
    await tester.ensureVisible(
      find.byKey(const Key('btn_price_rule_detail_advanced')),
    );
    await tester.tap(find.byKey(const Key('btn_price_rule_detail_advanced')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('btn_price_rule_disable')));
    await tester.tap(find.byKey(const Key('btn_price_rule_disable')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('input_price_rule_disable_reason')),
      'Khách tạm ngưng',
    );
    await tester.tap(find.byKey(const Key('btn_price_rule_disable_confirm')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      find.text('Giá riêng sẽ không áp dụng cho đơn hàng mới.'),
      findsOneWidget,
    );
    final footerBtn = find.byKey(const Key('btn_price_rule_reenable'));
    expect(footerBtn, findsOneWidget);

    final toastRect = tester.getRect(
      find.text('Giá riêng sẽ không áp dụng cho đơn hàng mới.'),
    );
    final footerRect = tester.getRect(footerBtn);
    expect(toastRect.bottom, lessThan(footerRect.top));
  });

  testWidgets('web disable over detail', (tester) async {
    var disabled = false;
    final repo = _DetailE2ERepo()
      ..onDetail = ((id) => buildPricingDetailDto(
        id: id,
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
      ))
      ..onDisable = (id, ver, reason) async {
        disabled = true;
        return buildPricingDetailDto(
          id: id,
          version: 2,
          persistedStatus: CustomerPriceRuleStatus.disabled,
          derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
          availableActions: const ['edit', 'reenable', 'history'],
        );
      };

    await _pumpRouter(tester, repo, size: const Size(1280, 800));
    await tester.tap(find.byKey(const Key('btn_price_rule_disable')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('price_rule_disable_dialog')), findsOneWidget);
    // Q6: hộp chi tiết vẫn paint phía sau
    expect(
      find.byType(PriceRuleDetailWide, skipOffstage: false),
      findsOneWidget,
    );
    expect(find.byKey(const Key('price_rule_detail_wide')), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_price_rule_disable_confirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('price_rule_disable_dialog')), findsNothing);
    expect(find.text('Giá riêng đã tắt'), findsOneWidget);
  });

  testWidgets('after disable shows disabled info', (tester) async {
    var disabled = false;
    final repo = _DetailE2ERepo()
      ..onDetail = ((id) => buildPricingDetailDto(
        id: id,
        version: disabled ? 2 : 1,
        persistedStatus: disabled
            ? CustomerPriceRuleStatus.disabled
            : CustomerPriceRuleStatus.active,
        derivedStatus: disabled
            ? CustomerPriceRuleDerivedStatus.disabled
            : CustomerPriceRuleDerivedStatus.applying,
        disabledAt: disabled ? DateTime.utc(2026, 9, 2, 9, 40) : null,
        disabledByName: disabled ? 'Trần Minh Đức' : null,
        availableActions: disabled
            ? const ['edit', 'reenable', 'history']
            : const ['edit', 'disable', 'history'],
      ))
      ..onHistory = ((id) async => CursorPageDto(
        items: disabled ? [_disabledActivity()] : const [],
        hasMore: false,
      ))
      ..onDisable = (id, ver, reason) async {
        disabled = true;
        return buildPricingDetailDto(
          id: id,
          version: 2,
          persistedStatus: CustomerPriceRuleStatus.disabled,
          derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
          disabledAt: DateTime.utc(2026, 9, 2, 9, 40),
          disabledByName: 'Trần Minh Đức',
          availableActions: const ['edit', 'reenable', 'history'],
        );
      };

    await _pumpRouter(tester, repo, size: const Size(1280, 800));
    await tester.tap(find.byKey(const Key('btn_price_rule_disable')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_price_rule_disable_confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Người tắt'), findsOneWidget);
    expect(find.text('Trần Minh Đức'), findsWidgets);
    expect(find.text('Tắt giá riêng'), findsWidgets);
  });

  testWidgets('stale version then retry succeeds', (tester) async {
    var version = 1;
    var failFirst = true;
    final repo = _DetailE2ERepo()
      ..onDetail = ((id) => buildPricingDetailDto(
        id: id,
        version: version,
        availableActions: const ['edit', 'disable', 'history'],
      ))
      ..onDisable = (id, ver, reason) async {
        if (failFirst) {
          failFirst = false;
          version = 2;
          throw const AppException(PricingErrorCodes.stateChanged);
        }
        return buildPricingDetailDto(
          id: id,
          version: 3,
          persistedStatus: CustomerPriceRuleStatus.disabled,
          derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
          availableActions: const ['edit', 'reenable', 'history'],
        );
      };

    await _pumpRouter(tester, repo, size: const Size(1280, 800));
    await tester.tap(find.byKey(const Key('btn_price_rule_disable')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_price_rule_disable_confirm')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      find.text('Dữ liệu đã thay đổi. Vui lòng tải lại và thử lại.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('price_rule_detail_skeleton')), findsNothing);

    await tester.tap(find.byKey(const Key('btn_price_rule_disable')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_price_rule_disable_confirm')));
    await tester.pumpAndSettle();

    final disableCalls = repo.calls.where((c) => c.method == 'disable').toList();
    expect(disableCalls, hasLength(2));
    expect(disableCalls[0].args['expectedVersion'], 1);
    expect(disableCalls[1].args['expectedVersion'], 2);
  });

  testWidgets('reenable blocked edit opens form', (tester) async {
    final repo = _DetailE2ERepo(
      reenablePrecheckScenario:
          FakePricingScenario.reenablePrecheckBlockedExpired,
    )..onDetail = ((id) => buildPricingDetailDto(
        id: id,
        persistedStatus: CustomerPriceRuleStatus.disabled,
        derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
        availableActions: const ['edit', 'reenable', 'history'],
      ));

    await _pumpRouter(tester, repo, size: const Size(1280, 800));
    await tester.tap(find.byKey(const Key('btn_price_rule_reenable')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_price_rule_reenable_edit')));
    await tester.pumpAndSettle();

    final router = GoRouter.of(
      tester.element(find.byType(Scaffold).last),
    );
    expect(
      router.routerDelegate.currentConfiguration.matches.last.matchedLocation,
      '/pricing/r1/edit',
    );
    expect(find.text('Phòng khám A'), findsWidgets);
  });

  testWidgets('edit return refreshes silently', (tester) async {
    final dto = buildPricingDetailDto(
      id: 'r1',
      availableActions: const ['edit', 'disable', 'history'],
    );
    final repo = _DetailE2ERepo()..onDetail = (_) => dto;

    final getIt = GetIt.instance;
    await getIt.reset();
    getIt.registerSingleton<CustomerPriceRuleRepository>(repo);

    final router = GoRouter(
      initialLocation: '/pricing/r1',
      routes: [
        GoRoute(
          path: '/pricing',
          builder: (_, _) => const Scaffold(body: Text('list')),
          routes: [
            GoRoute(
              path: ':ruleId',
              builder: (_, s) => PricingDetailPage(
                ruleId: s.pathParameters['ruleId']!,
              ),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (ctx, _) => Scaffold(
                    body: VButton(
                      label: 'Done',
                      onPressed: () => ctx.pop(dto),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();
    expect(repo.getDetailCalls, 1);

    await tester.tap(find.byKey(const Key('btn_price_rule_detail_edit')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(repo.getDetailCalls, 2);
  });

  testWidgets('history link opens history', (tester) async {
    final repo = _DetailE2ERepo()
      ..onDetail = ((id) => buildPricingDetailDto(
        id: id,
        availableActions: const ['edit', 'disable', 'history'],
      ));
    await _pumpRouter(tester, repo, size: const Size(390, 844));
    await tester.ensureVisible(
      find.byKey(const Key('btn_price_rule_detail_history')),
    );
    await tester.tap(find.byKey(const Key('btn_price_rule_detail_history')));
    await tester.pumpAndSettle();

    final router = GoRouter.of(tester.element(find.byType(Scaffold).last));
    expect(
      router.routerDelegate.currentConfiguration.matches.last.matchedLocation,
      '/pricing/r1/history',
    );
  });

  testWidgets('back and close', (tester) async {
    final repo = _DetailE2ERepo()
      ..onDetail = ((id) => buildPricingDetailDto(id: id));

    await _pumpRouter(tester, repo, size: const Size(390, 844));
    await tester.tap(find.byKey(const Key('btn_price_rule_detail_back')));
    await tester.pumpAndSettle();
    expect(
      GoRouter.of(tester.element(find.byType(Scaffold).last))
          .routeInformationProvider
          .value
          .uri
          .path,
      '/pricing',
    );

    await _pumpRouter(tester, repo, size: const Size(1280, 800));
    await tester.tap(find.bySemanticsLabel('Đóng'));
    await tester.pumpAndSettle();
    expect(
      GoRouter.of(tester.element(find.byType(Scaffold).last))
          .routeInformationProvider
          .value
          .uri
          .path,
      '/pricing',
    );
  });

  testWidgets('actions follow availableActions', (tester) async {
    for (final size in [const Size(390, 844), const Size(1280, 800)]) {
      for (final actions in [
        <String>[],
        ['edit'],
        ['disable'],
        ['reenable'],
        ['history'],
        ['edit', 'disable', 'history'],
      ]) {
        final repo = _DetailE2ERepo()
          ..onDetail = ((id) => buildPricingDetailDto(
            id: id,
            availableActions: actions,
          ));
        await _pumpRouter(tester, repo, size: size);

        expect(
          find.byKey(const Key('btn_price_rule_detail_edit')),
          actions.contains('edit') ? findsOneWidget : findsNothing,
        );
        expect(
          find.byKey(const Key('btn_price_rule_reenable')),
          actions.contains('reenable') ? findsOneWidget : findsNothing,
        );
        expect(
          find.byKey(const Key('btn_price_rule_detail_history')),
          actions.contains('history') ? findsOneWidget : findsNothing,
        );
      }
    }
  });

  testWidgets('resize keeps state', (tester) async {
    final repo = _DetailE2ERepo()
      ..onDetail = ((id) => buildPricingDetailDto(
        id: id,
        availableActions: const ['edit', 'disable', 'history'],
      ));
    await _pumpRouter(tester, repo, size: const Size(1280, 800));
    expect(find.byKey(const Key('price_rule_detail_wide')), findsOneWidget);
    expect(repo.getDetailCalls, 1);

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('price_rule_detail_narrow')), findsOneWidget);
    expect(repo.getDetailCalls, 1);
  });
}
