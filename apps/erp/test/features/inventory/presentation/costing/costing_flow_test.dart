import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/costing/costing_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/presentation/costing/cost_result_page.dart';
import 'package:erp/features/inventory/presentation/costing/cost_run_page.dart';
import 'package:erp/features/inventory/presentation/costing/costing_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/t7f8_samples.dart';
import '../../support/t7f8_test_fonts.dart';

class _FakeCostingRepo implements CostingRepository {
  CostOverview overviewResult = t7f8Overview('todo');
  final Map<String, CostRunView> runs = {
    kT7F8RunReadyId: t7f8ReadyRun(),
    kT7F8RunBlockedId: t7f8BlockedRun(),
    kT7F8RunP10Id: t7f8PublishedRun(runId: kT7F8RunP10Id),
  };
  int createCalls = 0;

  @override
  Future<CostOverview> overview() async => overviewResult;

  @override
  Future<CostRunView> getRun(String runId) async =>
      runs[runId] ?? t7f8PublishedRun(runId: runId);

  @override
  Future<CostRunView> createRun({
    required String idempotencyKey,
    required CostRunKind kind,
  }) async {
    createCalls++;
    return t7f8ReadyRun();
  }

  @override
  Future<CostRunView> publish({
    required String idempotencyKey,
    required String runId,
  }) async {
    final pub = t7f8PublishedRun(runId: runId);
    runs[runId] = pub;
    overviewResult = t7f8Overview('published');
    return pub;
  }

  @override
  Future<void> discard({
    required String idempotencyKey,
    required String runId,
  }) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProgramsRepo implements SupplierProgramRepository {
  @override
  Future<List<ProgramRow>> list() async => t7f8Programs();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHubRepo implements WarehouseHubRepository {
  _FakeHubRepo(this.summary);

  final WarehouseHubSummary summary;

  @override
  WarehouseHubSummary? get lastSummary => summary;

  @override
  Future<WarehouseHubSummary> getSummary() async => summary;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakeCostingRepo costing;
  late _FakeProgramsRepo programs;
  late _FakeHubRepo hub;

  setUpAll(() async => loadT7F8Fonts());

  setUp(() {
    costing = _FakeCostingRepo();
    programs = _FakeProgramsRepo();
    hub = _FakeHubRepo(
      const WarehouseHubSummary(
        activated: true,
        warehouseName: 'Kho chính',
        productCount: 8,
        programsReached: 1,
        costRunsTodo: 1,
      ),
    );
    if (getIt.isRegistered<WarehouseHubRepository>()) {
      getIt.unregister<WarehouseHubRepository>();
    }
    getIt.registerSingleton<WarehouseHubRepository>(hub);
  });

  GoRouter buildRouter({String initialLocation = '/warehouse/costing'}) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        ...costingRoutes(repository: costing),
        GoRoute(
          path: '/warehouse/stocktakes',
          builder: (_, _) => const Scaffold(body: Text('ST_STUB')),
        ),
        GoRoute(
          path: '/warehouse/supplier-programs/:id/rebate',
          builder: (_, s) =>
              Scaffold(body: Text('REBATE_STUB:${s.pathParameters['id']}')),
        ),
        GoRoute(
          path: '/warehouse/supplier-programs',
          builder: (_, _) => const Scaffold(body: Text('PROGRAMS_STUB')),
        ),
      ],
    );
  }

  Widget wrapRouter(GoRouter router, Size size) {
    return RepositoryProvider<SupplierProgramRepository>.value(
      value: programs,
      child: MaterialApp.router(
        theme: VTheme.lightTheme,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQueryData(size: size),
          child: child!,
        ),
      ),
    );
  }

  testWidgets('open_published_row_read_only opens CostRunPage, not ResultPage',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final router = buildRouter();
    await tester.pumpWidget(wrapRouter(router, const Size(1280, 900)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('cost_run_row_$kT7F8RunP10Id')));
    await tester.pumpAndSettle();

    expect(find.byType(CostRunPage), findsOneWidget);
    expect(find.byType(CostResultPage), findsNothing);
    expect(find.text('Đã công bố'), findsOneWidget);
    expect(find.text('Công bố giá vốn'), findsNothing);
  });

  testWidgets('continue_close_opens_existing_run without calling createRun',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final router = buildRouter();
    await tester.pumpWidget(wrapRouter(router, const Size(1280, 900)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tiếp tục chốt kỳ 11/2026'));
    await tester.pumpAndSettle();

    expect(find.byType(CostRunPage), findsOneWidget);
    expect(costing.createCalls, 0);
  });

  testWidgets('publish_wide_lands_on_tab_dialog with toast and refreshed tab',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final router = buildRouter();
    await tester.pumpWidget(wrapRouter(router, const Size(1280, 900)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Xem và công bố'));
    await tester.pumpAndSettle();
    expect(find.byType(CostRunPage), findsOneWidget);

    await tester.tap(find.text('Công bố giá vốn'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(VButton, 'Công bố giá vốn').last);
    await tester.pumpAndSettle();

    expect(find.byType(CostResultPage), findsOneWidget);
    expect(find.byType(CostRunPage), findsNothing);
    expect(
      find.text('Đã công bố giá vốn 11/2026 · giá vốn mới đã có hiệu lực'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('result_from_url_no_toast', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final router = buildRouter(
      initialLocation: '/warehouse/costing/runs/$kT7F8RunP10Id/result',
    );
    await tester.pumpWidget(wrapRouter(router, const Size(1280, 900)));
    await tester.pumpAndSettle();

    expect(find.byType(CostResultPage), findsOneWidget);
    expect(
      find.text('Đã công bố giá vốn 11/2026 · giá vốn mới đã có hiệu lực'),
      findsNothing,
    );
  });

  testWidgets('rebate_task_opens_program_rebate', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final router = buildRouter();
    await tester.pumpWidget(wrapRouter(router, const Size(1280, 900)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ghi nhận'));
    await tester.pumpAndSettle();
    expect(find.text('REBATE_STUB:$kT7F8ProgAvRebate'), findsOneWidget);
  });

  testWidgets('create_close_opens_draft', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    costing.overviewResult = t7f8Overview('first');
    final router = buildRouter();
    await tester.pumpWidget(wrapRouter(router, const Size(1280, 900)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chốt kỳ 11/2026'));
    await tester.pumpAndSettle();
    expect(find.byType(CostRunPage), findsOneWidget);
    expect(find.text('Tính giá vốn kỳ 11/2026'), findsOneWidget);
    expect(costing.createCalls, 0);
  });

  testWidgets('publish_narrow_lands_on_slip', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final router = buildRouter();
    await tester.pumpWidget(wrapRouter(router, const Size(390, 844)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('cost_run_card_$kT7F8RunReadyId')));
    await tester.pumpAndSettle();
    expect(find.byType(CostRunPage), findsOneWidget);

    await tester.tap(find.text('Công bố giá vốn'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(VButton, 'Công bố giá vốn').last);
    await tester.pumpAndSettle();
    expect(find.byType(CostResultPage), findsOneWidget);
    expect(find.text('3 sản phẩm có điều chỉnh'), findsOneWidget);
  });

  testWidgets('discard_back_to_tab', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final router = buildRouter();
    await tester.pumpWidget(wrapRouter(router, const Size(1280, 900)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Xem và công bố'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bỏ lần tính'));
    await tester.pumpAndSettle();
    expect(find.byType(CostRunPage), findsNothing);
    expect(find.text('Cần bạn xử lý'), findsNothing);
  });

  testWidgets('blocker_action_routes to stocktakes', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    costing.overviewResult = t7f8Overview('attention');
    final router = buildRouter();
    await tester.pumpWidget(wrapRouter(router, const Size(1280, 900)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mở kiểm kê'));
    await tester.pumpAndSettle();
    expect(find.text('ST_STUB'), findsOneWidget);
  });

  testWidgets('narrow_switch_to_programs navigates to programs list',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final router = buildRouter();
    await tester.pumpWidget(wrapRouter(router, const Size(390, 844)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('warehouse_switch_1')));
    await tester.pumpAndSettle();
    expect(find.text('PROGRAMS_STUB'), findsOneWidget);
  });
}
