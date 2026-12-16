import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/core/session/session_store.dart';
import 'package:erp/features/dashboard/data/default_pair_repository.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/pricing/data/customer_price_rule_repository.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_form_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_form_state.dart';
import 'package:erp/features/pricing/logic/price_rule_form_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../auth/support/scripted_auth.dart';
import '../../../dashboard/presentation/fake_default_pair_repository.dart';
import '../../../partner/support/fake_partner_repository.dart';
import '../../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont;
import '../../pricing_e2e_harness.dart';
import '../../support/pricing_detail_dto_builder.dart';

base class _AllowAllSessionStore extends SessionStore {
  @override
  bool hasPermission(String code) => true;

  @override
  bool get isOwner => true;

  @override
  String? get tenantId => 'tenant-test';
}

Future<FakeCustomerPriceRuleRepository> _pumpApp(
  WidgetTester tester, {
  Size size = const Size(1280, 800),
  String location = '/pricing',
  FakePricingScenario detailScenario = FakePricingScenario.ruleDetailActive,
  FakePricingScenario createScenario = FakePricingScenario.createRuleOk,
  FakePricingScenario updateScenario = FakePricingScenario.updateRuleOk,
  Future<CustomerPriceRuleDetailDto> Function(String ruleId)? detailResolver,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await getIt.reset();
  final session = loginSession(store: _AllowAllSessionStore());
  session.applySignedInUser('user-1');
  final repo = FakeCustomerPriceRuleRepository(
    detailScenario: detailScenario,
    createScenario: createScenario,
    updateScenario: updateScenario,
    detailResolver: detailResolver,
  );
  getIt
    ..registerSingleton<SessionController>(session)
    ..registerSingleton<DefaultPairRepository>(FakeDefaultPairRepository())
    ..registerSingleton<CustomerPriceRuleRepository>(repo)
    ..registerSingleton<PartnerRepository>(FakePartnerRepository());

  appRouter.go(location);
  await tester.pumpWidget(
    MaterialApp.router(theme: VTheme.lightTheme, routerConfig: appRouter),
  );
  await tester.pump();
  return repo;
}

void main() {
  late DateTime Function() origToday;

  setUpAll(loadInterFont);

  setUp(() {
    origToday = priceRuleToday;
    priceRuleToday = () => DateTime.utc(2026, 11, 22);
  });

  tearDown(() async {
    priceRuleToday = origToday;
    try {
      appRouter.go('/');
    } catch (_) {}
    await getIt.reset();
  });

  testWidgets('new opens as dialog over list on web', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800), location: '/pricing');
    await tester.pumpAndSettle();

    appRouter.push('/pricing/new');
    await tester.pumpAndSettle();

    final wideFinder = find.byKey(const Key('price_rule_form_wide'));
    expect(wideFinder, findsOneWidget);
    final rect = tester.getRect(wideFinder);
    expect(rect.width, closeTo(640, 1));
    expect(rect.height, lessThanOrEqualTo(800 * 0.92 + 0.5));
    expect(
      find.byKey(const Key('wgt_e02_u01_fr01_01'), skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('new is full page on iPhone', (tester) async {
    await _pumpApp(tester, size: const Size(390, 844), location: '/pricing');
    await tester.pumpAndSettle();

    appRouter.push('/pricing/new');
    await tester.pumpAndSettle();

    final narrowFinder = find.byKey(const Key('price_rule_form_narrow'));
    expect(narrowFinder, findsOneWidget);
    expect(tester.getSize(narrowFinder), const Size(390, 844));
  });

  testWidgets('edit deep link loads by id', (tester) async {
    final completer = Completer<CustomerPriceRuleDetailDto>();
    final repo = await _pumpApp(
      tester,
      size: const Size(1280, 800),
      location: '/pricing/r1/edit',
      detailResolver: (_) => completer.future,
    );

    expect(find.byKey(const Key('price_rule_form_skeleton')), findsOneWidget);

    completer.complete(
      buildPricingDetailDto(
        id: 'r1',
        priceMinor: 105000,
        note: 'Ghi chú r1',
        availableActions: const [CustomerPriceRuleAvailableActions.edit],
      ),
    );
    await tester.pumpAndSettle();

    // Deep link `/pricing/r1/edit` dựng cả `:ruleId` (detail) ở dưới + form sửa ở trên → 2 lần getDetail.
    expect(repo.getDetailCalls, 2);
    expect(find.byKey(const Key('wgt_e02_u06_fr01_01')), findsOneWidget);
    expect(find.text('105.000'), findsOneWidget);
  });

  testWidgets('edit with extra does not reload', (tester) async {
    final repo = await _pumpApp(
      tester,
      size: const Size(1280, 800),
      location: '/pricing',
    );
    await tester.pumpAndSettle();

    final dto = buildPricingDetailDto(
      id: 'r1',
      priceMinor: 105000,
      availableActions: const [CustomerPriceRuleAvailableActions.edit],
    );
    appRouter.push('/pricing/r1/edit', extra: dto);
    await tester.pumpAndSettle();

    expect(repo.getDetailCalls, 0);
    expect(find.byKey(const Key('wgt_e02_u06_fr01_01')), findsOneWidget);
  });

  testWidgets('edit not found shows blocked', (tester) async {
    await _pumpApp(
      tester,
      size: const Size(1280, 800),
      location: '/pricing',
      detailScenario: FakePricingScenario.ruleDetailNotFound,
    );
    await tester.pumpAndSettle();

    appRouter.push('/pricing/r404/edit');
    await tester.pumpAndSettle();

    expect(find.text('Không tìm thấy giá riêng'), findsOneWidget);
    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();

    expect(find.text('Không tìm thấy giá riêng'), findsNothing);
    expect(find.byKey(const Key('wgt_e02_u01_fr01_01')), findsOneWidget);
  });

  testWidgets('edit no permission stays', (tester) async {
    await _pumpApp(
      tester,
      size: const Size(1280, 800),
      location: '/pricing/r1/edit',
      detailResolver: (_) async =>
          buildPricingDetailDto(id: 'r1', availableActions: const []),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bạn không có quyền sửa giá riêng'), findsOneWidget);
  });

  testWidgets('pick route shows above dialog', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800), location: '/pricing');
    await tester.pumpAndSettle();

    appRouter.push('/pricing/new');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_price_rule_pick_customer')));
    await tester.pumpAndSettle();

    // T4-F4 Q11: hộp chọn khách nằm trên hộp form tại root navigator.
    final pickDialog = find.byKey(const Key('price_rule_customer_pick_dialog'));
    expect(pickDialog, findsOneWidget);
    final hit = tester.hitTestOnBinding(const Offset(640, 400));
    final hitTargets = hit.path.map((e) => e.target).toList();
    final pickRender = tester.renderObject(pickDialog);
    expect(hitTargets.contains(pickRender), isTrue);
  });

  testWidgets('leave dialog keeps form behind', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800), location: '/pricing');
    await tester.pumpAndSettle();

    appRouter.push('/pricing/new');
    await tester.pumpAndSettle();

    final cubit = tester
        .element(find.byKey(const Key('wgt_e02_u04_fr01_01')))
        .read<PriceRuleFormCubit>();
    cubit.updatePrice(99000);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.text('Rời khỏi màn hình?'), findsOneWidget);
    expect(find.byKey(const Key('price_rule_form_wide')), findsOneWidget);
  });

  testWidgets('conflict link shows above dialog', (tester) async {
    await _pumpApp(
      tester,
      size: const Size(1280, 800),
      location: '/pricing',
      createScenario: FakePricingScenario.createRuleDuplicate,
    );
    await tester.pumpAndSettle();

    appRouter.push('/pricing/new');
    await tester.pumpAndSettle();

    final cubit = tester
        .element(find.byKey(const Key('wgt_e02_u04_fr01_01')))
        .read<PriceRuleFormCubit>();
    cubit
      ..selectCustomer(customerId: 'c1', customerName: 'Khách 1')
      ..selectProduct(
        const PriceRuleProductOption(
          productId: 'p1',
          productName: 'SP 1',
          currencyCode: 'VND',
          units: [],
        ),
      )
      ..selectProductUnit(
        const PriceRuleUnitOption(
          productUnitId: 'u1',
          unitName: 'Hộp',
          isBase: true,
        ),
      )
      ..updatePrice(105000);
    await tester.pump();

    // Kích submit → DUPLICATE → hộp/sheet ghi đè → Hủy
    unawaited(cubit.submit());
    await tester.pumpAndSettle();
    expect(find.text('Tự động ghi đè giá trùng?'), findsOneWidget);
    await tester.tap(find.text('Hủy').last);
    await tester.pumpAndSettle();

    final link = find.byKey(const Key('btn_price_rule_view_conflict'));
    expect(link, findsOneWidget);
    await tester.tap(link);
    await tester.pumpAndSettle();

    // Chi tiết ở trên, form ẩn (hideWhenCovered)
    expect(find.byKey(const Key('wgt_e02_u03_fr01_01')), findsOneWidget);
    expect(find.byKey(const Key('price_rule_form_wide')), findsNothing);
    expect(
      find.byKey(const Key('price_rule_form_wide'), skipOffstage: false),
      findsOneWidget,
    );

    appRouter.pop();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('price_rule_form_wide')), findsOneWidget);
    expect(cubit.state, isA<PriceRuleFormEditing>());
    expect((cubit.state as PriceRuleFormEditing).rulePriceMinor, 105000);
  });

  testWidgets('detail opens as dialog over list on web', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800), location: '/pricing');
    await tester.pumpAndSettle();

    appRouter.push('/pricing/rule-1');
    await tester.pumpAndSettle();

    final detailFinder = find.byKey(const Key('wgt_e02_u03_fr01_01'));
    expect(detailFinder, findsOneWidget);
    expect(tester.getRect(detailFinder).width, closeTo(760, 1));
    expect(
      find.byKey(const Key('wgt_e02_u01_fr01_01'), skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('edit from detail hides detail dialog', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800), location: '/pricing');
    await tester.pumpAndSettle();

    appRouter.push('/pricing/rule-1');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_e02_u03_fr01_01')), findsOneWidget);

    final dto = buildPricingDetailDto(
      id: 'rule-1',
      priceMinor: 105000,
      availableActions: const [CustomerPriceRuleAvailableActions.edit],
    );
    appRouter.push('/pricing/rule-1/edit', extra: dto);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('price_rule_form_wide')), findsOneWidget);
    expect(find.byKey(const Key('wgt_e02_u03_fr01_01')), findsNothing);
    expect(
      find.byKey(const Key('wgt_e02_u03_fr01_01'), skipOffstage: false),
      findsOneWidget,
    );

    appRouter.pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_e02_u03_fr01_01')), findsOneWidget);
  });

  testWidgets('history from detail stacks on root', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800), location: '/pricing');
    await tester.pumpAndSettle();

    appRouter.push('/pricing/rule-1');
    await tester.pumpAndSettle();

    appRouter.push('/pricing/rule-1/history');
    await tester.pumpAndSettle();

    final historyFinder = find.byKey(const Key('wgt_e02_u10_fr01_01'));
    expect(historyFinder, findsOneWidget);
    expect(tester.getRect(historyFinder).width, closeTo(1080, 1));
  });

  testWidgets('browser back asks before leaving', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800), location: '/pricing/new');
    await tester.pumpAndSettle();

    final cubit = tester
        .element(find.byKey(const Key('wgt_e02_u04_fr01_01')))
        .read<PriceRuleFormCubit>();
    cubit.updatePrice(99000);
    await tester.pump();

    appRouter.go('/pricing');
    await tester.pumpAndSettle();

    expect(find.text('Rời khỏi màn hình?'), findsOneWidget);
    await tester.tap(find.text('Ở lại chỉnh sửa'));
    await tester.pumpAndSettle();

    expect(
      appRouter.routerDelegate.currentConfiguration.uri.path,
      '/pricing/new',
    );
    expect((cubit.state as PriceRuleFormEditing).rulePriceMinor, 99000);

    appRouter.go('/pricing');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rời khỏi'));
    await tester.pumpAndSettle();

    expect(appRouter.routerDelegate.currentConfiguration.uri.path, '/pricing');
  });

  testWidgets('esc and scrim ask when dirty', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800), location: '/pricing');
    await tester.pumpAndSettle();

    // Chưa nhập → chạm nền mờ đóng ngay không hỏi
    appRouter.push('/pricing/new');
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('price_rule_form_wide')), findsNothing);
    expect(find.text('Rời khỏi màn hình?'), findsNothing);

    // Đã nhập → Esc hỏi
    appRouter.push('/pricing/new');
    await tester.pumpAndSettle();
    final cubit = tester
        .element(find.byKey(const Key('wgt_e02_u04_fr01_01')))
        .read<PriceRuleFormCubit>();
    cubit.updatePrice(99000);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Rời khỏi màn hình?'), findsOneWidget);
  });

  testWidgets('untouched new form leaves without asking', (tester) async {
    await _pumpApp(tester, size: const Size(390, 844), location: '/pricing');
    await tester.pumpAndSettle();

    appRouter.push('/pricing/new');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_price_rule_form_back')));
    await tester.pumpAndSettle();

    expect(find.text('Rời khỏi màn hình?'), findsNothing);
    expect(find.byKey(const Key('wgt_e02_u01_fr01_01')), findsOneWidget);
  });

  testWidgets('leave asks exactly once (390)', (tester) async {
    await _pumpApp(tester, size: const Size(390, 844), location: '/pricing');
    await tester.pumpAndSettle();

    appRouter.push('/pricing/new');
    await tester.pumpAndSettle();

    final cubit = tester
        .element(find.byKey(const Key('wgt_e02_u04_fr01_01')))
        .read<PriceRuleFormCubit>();
    cubit.updatePrice(99000);
    await tester.pump();

    await tester.tap(find.byKey(const Key('btn_price_rule_form_back')));
    await tester.pumpAndSettle();

    expect(find.text('Rời khỏi màn hình?'), findsOneWidget);
    await tester.tap(find.text('Rời khỏi'));
    await tester.pumpAndSettle();

    expect(find.text('Rời khỏi màn hình?'), findsNothing);
    expect(find.byKey(const Key('wgt_e02_u04_fr01_01')), findsNothing);
  });

  testWidgets('leave asks exactly once (1280)', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800), location: '/pricing');
    await tester.pumpAndSettle();

    appRouter.push('/pricing/new');
    await tester.pumpAndSettle();

    final cubit = tester
        .element(find.byKey(const Key('wgt_e02_u04_fr01_01')))
        .read<PriceRuleFormCubit>();
    cubit.updatePrice(99000);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.text('Rời khỏi màn hình?'), findsOneWidget);
    await tester.tap(find.text('Rời khỏi'));
    await tester.pumpAndSettle();

    expect(find.text('Rời khỏi màn hình?'), findsNothing);
    expect(find.byKey(const Key('wgt_e02_u04_fr01_01')), findsNothing);
  });

  testWidgets('save success closes without asking', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800), location: '/pricing');
    await tester.pumpAndSettle();

    appRouter.push('/pricing/new', extra: true);
    await tester.pumpAndSettle();

    final cubit = tester
        .element(find.byKey(const Key('wgt_e02_u04_fr01_01')))
        .read<PriceRuleFormCubit>();
    cubit
      ..selectCustomer(customerId: 'c1', customerName: 'Khách 1')
      ..selectProduct(
        const PriceRuleProductOption(
          productId: 'p1',
          productName: 'SP 1',
          currencyCode: 'VND',
          units: [],
        ),
      )
      ..selectProductUnit(
        const PriceRuleUnitOption(
          productUnitId: 'u1',
          unitName: 'Hộp',
          isBase: true,
        ),
      )
      ..updatePrice(105000);
    await tester.pump();

    await cubit.submit();
    await tester.pumpAndSettle();

    expect(find.text('Rời khỏi màn hình?'), findsNothing);
    expect(find.byKey(const Key('wgt_e02_u04_fr01_01')), findsNothing);
  });

  testWidgets('blocked close does not ask', (tester) async {
    await _pumpApp(
      tester,
      size: const Size(1280, 800),
      location: '/pricing',
      detailResolver: (_) async =>
          buildPricingDetailDto(id: 'r1', availableActions: const []),
    );
    await tester.pumpAndSettle();

    appRouter.push('/pricing/r1/edit');
    await tester.pumpAndSettle();

    expect(find.text('Bạn không có quyền sửa giá riêng'), findsOneWidget);
    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();

    expect(find.text('Rời khỏi màn hình?'), findsNothing);
    expect(find.byKey(const Key('wgt_e02_u01_fr01_01')), findsOneWidget);
  });

  testWidgets('resize keeps form', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800), location: '/pricing');
    await tester.pumpAndSettle();

    appRouter.push('/pricing/new');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('price_rule_form_wide')), findsOneWidget);

    final textField = find.byType(TextField).first;
    await tester.enterText(textField, '99.000');
    await tester.pump();

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('price_rule_form_narrow')), findsOneWidget);
    expect(find.text('99.000'), findsOneWidget);
  });

  testWidgets('success toast survives pop', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800), location: '/pricing');
    await tester.pumpAndSettle();

    // T4-F5 Review 1: tạo từ nút "Thêm giá riêng" của danh sách — danh sách
    // nhận `pop(rule)` rồi mở chi tiết với `PricingDetailArrival.created`;
    // chi tiết báo toast (form không còn báo qua messenger gốc).
    await tester.tap(find.byKey(const Key('btn_create_price_rule')).first);
    await tester.pumpAndSettle();

    final cubit = tester
        .element(find.byKey(const Key('wgt_e02_u04_fr01_01')))
        .read<PriceRuleFormCubit>();
    cubit
      ..selectCustomer(customerId: 'c1', customerName: 'Khách 1')
      ..selectProduct(
        const PriceRuleProductOption(
          productId: 'p1',
          productName: 'SP 1',
          currencyCode: 'VND',
          units: [],
        ),
      )
      ..selectProductUnit(
        const PriceRuleUnitOption(
          productUnitId: 'u1',
          unitName: 'Hộp',
          isBase: true,
        ),
      )
      ..updatePrice(105000);
    await tester.pump();

    await cubit.submit();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_e02_u04_fr01_01')), findsNothing);
    expect(find.byKey(const Key('wgt_e02_u03_fr01_01')), findsOneWidget);
    expect(
      find.text('Đã tạo giá riêng thành công').hitTestable(),
      findsOneWidget,
    );
  });
}
