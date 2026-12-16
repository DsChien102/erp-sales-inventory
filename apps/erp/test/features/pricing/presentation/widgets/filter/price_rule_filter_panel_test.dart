import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/session/models/session_principal.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/core/session/session_state.dart';
import 'package:erp/core/session/session_store.dart';
import 'package:erp/features/dashboard/data/default_pair_repository.dart';
import 'package:erp/features/dashboard/presentation/store_shell.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_list_filters.dart';
import 'package:erp/features/pricing/presentation/widgets/filter/price_rule_filter_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/session/fake_session_repository.dart';
import '../../../../dashboard/presentation/fake_default_pair_repository.dart';

void main() {
  tearDown(() async {
    await GetIt.instance.reset();
  });

  void setSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  Future<void> pumpInStoreShell(
    WidgetTester tester, {
    required Size size,
    required PriceRuleAdvancedFilter applied,
    required ValueChanged<PriceRuleAdvancedFilter> onApply,
    double textScale = 1.0,
    bool useShell = true,
  }) async {
    setSize(tester, size);
    await GetIt.instance.reset();
    final store = SessionStore()
      ..apply(
        const SessionPrincipal(
          userId: 'u1',
          tenantId: 't1',
          role: 'owner',
          isOwner: true,
          permissions: [],
        ),
      );
    GetIt.instance
      ..registerSingleton<SessionController>(
        SessionController(repository: FakeSessionRepository(), store: store),
      )
      ..registerSingleton<DefaultPairRepository>(FakeDefaultPairRepository());

    Widget body = Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(top: 163, left: 260),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PriceRuleFilterPanelAnchor(
              applied: applied,
              onApply: onApply,
              builder: (context, controller) => InkWell(
                key: const Key('btn_price_rule_filter'),
                onTap: () => controller.isOpen
                    ? controller.close()
                    : controller.open(),
                child: const SizedBox(
                  width: 96,
                  height: 40,
                  child: Center(child: Text('Bộ lọc')),
                ),
              ),
            ),
            const SizedBox(height: 120),
            const SizedBox(
              key: Key('outside_target'),
              width: 100,
              height: 40,
            ),
          ],
        ),
      ),
    );

    if (!useShell) {
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
            ),
            child: child!,
          ),
          home: body,
        ),
      );
      await tester.pumpAndSettle();
      return;
    }

    final router = GoRouter(
      initialLocation: '/pricing',
      routes: [
        ShellRoute(
          builder: (context, state, child) => StoreShell(
            repository: FakeSessionRepository(),
            autoBootstrap: false,
            initialState: const SessionState(
              authStatus: AuthStatus.signedIn,
              status: TenantLoadStatus.ready,
              userDisplayName: 'Lan',
            ),
            child: child,
          ),
          routes: [
            GoRoute(
              path: '/pricing',
              builder: (_, _) => body,
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        theme: VTheme.lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('panel under filter button, rows and foot', (tester) async {
    await pumpInStoreShell(
      tester,
      size: const Size(1280, 800),
      applied: PriceRuleAdvancedFilter.empty,
      onApply: (_) {},
    );

    final btnRect = tester.getRect(
      find.byKey(const Key('btn_price_rule_filter')),
    );
    await tester.tap(find.byKey(const Key('btn_price_rule_filter')));
    await tester.pumpAndSettle();

    final panelFinder = find.byKey(const Key('price_rule_filter_panel'));
    expect(panelFinder, findsOneWidget);

    final panelRect = tester.getRect(panelFinder);
    expect(panelRect.top, closeTo(btnRect.bottom + 7, 1.0));
    expect(panelRect.left, closeTo(btnRect.left, 1.0));
    expect(panelRect.width, closeTo(680, 1.0));

    expect(find.text('Trạng thái'), findsOneWidget);
    expect(find.text('Cảnh báo'), findsOneWidget);
    expect(find.text('Nguồn tạo'), findsOneWidget);
    expect(find.text('Thời gian cập nhật'), findsOneWidget);
    expect(find.text('7 ngày gần đây'), findsOneWidget);
    expect(find.text('30 ngày gần đây'), findsOneWidget);
    expect(find.text('Mọi lúc'), findsOneWidget);
    expect(find.text('Nhập Excel'), findsNothing);
    expect(find.text('Đang chọn 0 bộ lọc'), findsOneWidget);
    expect(find.text('Đặt lại'), findsOneWidget);
    expect(find.text('Áp dụng'), findsOneWidget);
  });

  testWidgets('draft count in foot', (tester) async {
    var applyCount = 0;
    await pumpInStoreShell(
      tester,
      size: const Size(1280, 800),
      applied: PriceRuleAdvancedFilter.empty,
      onApply: (_) => applyCount++,
    );

    await tester.tap(find.byKey(const Key('btn_price_rule_filter')));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('price_rule_filter_status_disabled')),
    );
    await tester.tap(
      find.byKey(const ValueKey('price_rule_filter_source_manual')),
    );
    await tester.tap(
      find.byKey(const ValueKey('price_rule_filter_updatedWithin_last30Days')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Đang chọn 3 bộ lọc'), findsOneWidget);
    expect(applyCount, 0);
  });

  testWidgets('apply calls onFilterApplied and closes', (tester) async {
    PriceRuleAdvancedFilter? applied;
    await pumpInStoreShell(
      tester,
      size: const Size(1280, 800),
      applied: PriceRuleAdvancedFilter.empty,
      onApply: (f) => applied = f,
    );

    await tester.tap(find.byKey(const Key('btn_price_rule_filter')));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('price_rule_filter_status_disabled')),
    );
    await tester.tap(
      find.byKey(const ValueKey('price_rule_filter_source_manual')),
    );
    await tester.tap(
      find.byKey(const ValueKey('price_rule_filter_updatedWithin_last30Days')),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_price_rule_filter_apply')));
    await tester.pumpAndSettle();

    expect(
      applied,
      const PriceRuleAdvancedFilter(
        status: CustomerPriceRuleDerivedStatus.disabled,
        source: CustomerPriceRuleSourceType.manual,
        updatedWithin: PriceRuleUpdatedWithin.last30Days,
      ),
    );
    expect(find.byKey(const Key('price_rule_filter_panel')), findsNothing);
  });

  testWidgets('reset clears draft only', (tester) async {
    var applyCount = 0;
    await pumpInStoreShell(
      tester,
      size: const Size(1280, 800),
      applied: const PriceRuleAdvancedFilter(
        status: CustomerPriceRuleDerivedStatus.disabled,
      ),
      onApply: (_) => applyCount++,
    );

    await tester.tap(find.byKey(const Key('btn_price_rule_filter')));
    await tester.pumpAndSettle();
    expect(find.text('Đang chọn 1 bộ lọc'), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_price_rule_filter_reset')));
    await tester.pumpAndSettle();

    expect(find.text('Đang chọn 0 bộ lọc'), findsOneWidget);
    expect(find.byKey(const Key('price_rule_filter_panel')), findsOneWidget);
    expect(applyCount, 0);
  });

  testWidgets('esc and outside tap discard', (tester) async {
    var applyCount = 0;
    await pumpInStoreShell(
      tester,
      size: const Size(1280, 800),
      applied: PriceRuleAdvancedFilter.empty,
      onApply: (_) => applyCount++,
    );

    // Esc discards
    await tester.tap(find.byKey(const Key('btn_price_rule_filter')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('price_rule_filter_status_disabled')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Đang chọn 1 bộ lọc'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('price_rule_filter_panel')), findsNothing);
    expect(applyCount, 0);

    // Reopen -> draft == applied (0)
    await tester.tap(find.byKey(const Key('btn_price_rule_filter')));
    await tester.pumpAndSettle();
    expect(find.text('Đang chọn 0 bộ lọc'), findsOneWidget);

    // Outside tap discards
    await tester.tap(
      find.byKey(const ValueKey('price_rule_filter_source_manual')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Đang chọn 1 bộ lọc'), findsOneWidget);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('price_rule_filter_panel')), findsNothing);
    expect(applyCount, 0);
  });

  testWidgets('panel stays inside window at 840', (tester) async {
    await pumpInStoreShell(
      tester,
      size: const Size(840, 800),
      applied: PriceRuleAdvancedFilter.empty,
      onApply: (_) {},
      useShell: false,
    );

    await tester.tap(find.byKey(const Key('btn_price_rule_filter')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final panelRect = tester.getRect(
      find.byKey(const Key('price_rule_filter_panel')),
    );
    expect(panelRect.right, lessThanOrEqualTo(840));
    expect(panelRect.left, greaterThanOrEqualTo(0));
    expect(panelRect.width, closeTo(680, 1.0));
  });

  testWidgets('text scale 1.3 no overflow', (tester) async {
    await pumpInStoreShell(
      tester,
      size: const Size(1280, 800),
      applied: PriceRuleAdvancedFilter.empty,
      onApply: (_) {},
      textScale: 1.3,
    );

    await tester.tap(find.byKey(const Key('btn_price_rule_filter')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('price_rule_filter_panel')), findsOneWidget);
  });
}
