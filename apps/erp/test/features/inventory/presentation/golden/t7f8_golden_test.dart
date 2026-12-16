// T7-F8 Task 12 — Golden tests đầy đủ cho Tab Giá trị kho + Chốt kỳ + Kết quả công bố (+ ảnh thêm).
// Run: cd apps/erp && flutter test test/features/inventory/presentation/golden/t7f8_golden_test.dart --update-goldens
import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/costing/costing_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/logic/costing/cost_result_view.dart';
import 'package:erp/features/inventory/logic/costing/cost_run_state.dart';
import 'package:erp/features/inventory/presentation/costing/cost_overview_page.dart';
import 'package:erp/features/inventory/presentation/costing/cost_result_page.dart';
import 'package:erp/features/inventory/presentation/costing/cost_run_narrow.dart';
import 'package:erp/features/inventory/presentation/costing/cost_run_page.dart';
import 'package:erp/features/inventory/presentation/costing/cost_run_wide.dart';
import 'package:erp/features/inventory/presentation/costing/costing_routes.dart';
import 'package:erp/features/inventory/presentation/costing/widgets/cost_compare_dialog.dart';
import 'package:erp/features/inventory/presentation/costing/widgets/cost_publish_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/t7f8_samples.dart';
import '../../support/t7f8_test_fonts.dart';

class _FakeCostingRepo implements CostingRepository {
  CostOverview overviewResult = t7f8Overview('todo');
  Object? overviewError;
  Completer<CostOverview>? overviewCompleter;
  CostRunView? runResult;
  Object? runError;
  Completer<CostRunView>? runCompleter;
  Object? publishError;

  @override
  Future<CostOverview> overview() async {
    if (overviewCompleter != null) return overviewCompleter!.future;
    if (overviewError != null) throw overviewError!;
    return overviewResult;
  }

  @override
  Future<CostRunView> getRun(String runId) async {
    if (runCompleter != null) return runCompleter!.future;
    if (runError != null) throw runError!;
    return runResult ?? t7f8ReadyRun(runId: runId);
  }

  @override
  Future<CostRunView> publish({
    required String idempotencyKey,
    required String runId,
  }) async {
    if (publishError != null) throw publishError!;
    return t7f8PublishedRun(runId: runId);
  }

  @override
  Future<({CostMethod method, bool methodLocked})> setPolicy({
    required String idempotencyKey,
    required CostMethod method,
  }) async =>
      (method: method, methodLocked: false);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProgramsRepo implements SupplierProgramRepository {
  List<ProgramRow> programs = t7f8Programs();
  Object? error;

  @override
  Future<List<ProgramRow>> list() async {
    if (error != null) throw error!;
    return programs;
  }

  @override
  Future<ProgramFormOptions> formOptions() async =>
      const ProgramFormOptions(suppliers: [], products: []);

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

const _phone = Size(390, 844);
const _web = Size(1280, 800);

void main() {
  late _FakeCostingRepo costing;
  late _FakeProgramsRepo programs;

  setUpAll(() async => loadT7F8Fonts());

  void setHub({int reached = 1, int costTodo = 1}) {
    final hub = _FakeHubRepo(
      WarehouseHubSummary(
        activated: true,
        warehouseName: 'Kho chính',
        productCount: 8,
        asOf: kT7F8Now,
        problems: const WarehouseAttention(
          count: 4,
          text: '1 hết hàng · 2 tồn thấp · 1 có lô hết hạn · 1 có lô cận hạn',
        ),
        openStocktakes: 2,
        programsReached: reached,
        costRunsTodo: costTodo,
      ),
    );
    if (getIt.isRegistered<WarehouseHubRepository>()) {
      getIt.unregister<WarehouseHubRepository>();
    }
    getIt.registerSingleton<WarehouseHubRepository>(hub);
  }

  setUp(() {
    costing = _FakeCostingRepo();
    programs = _FakeProgramsRepo();
    setHub();
    if (getIt.isRegistered<SupplierProgramRepository>()) {
      getIt.unregister<SupplierProgramRepository>();
    }
    getIt.registerSingleton<SupplierProgramRepository>(programs);
  });

  Future<void> pumpBox(
    WidgetTester tester,
    Size size,
    Widget child, {
    bool settle = true,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<CostingRepository>.value(value: costing),
          RepositoryProvider<SupplierProgramRepository>.value(value: programs),
        ],
        child: MaterialApp(
          theme: VTheme.lightTheme,
          debugShowCheckedModeBanner: false,
          home: Scaffold(body: child),
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
  }

  Future<void> pumpResultDialog(
    WidgetTester tester,
    String name, {
    bool publishedExtra = false,
    bool settle = true,
  }) async {
    final router = GoRouter(
      initialLocation: '/warehouse/costing/runs/$kT7F8RunReadyId/result',
      initialExtra: publishedExtra ? const CostPublished() : null,
      routes: costingRoutes(repository: costing),
    );
    tester.view.physicalSize = _web;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      RepositoryProvider<SupplierProgramRepository>.value(
        value: programs,
        child: MaterialApp.router(
          theme: VTheme.lightTheme,
          debugShowCheckedModeBanner: false,
          routerConfig: router,
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/flutter-$name.png'),
    );
    if (publishedExtra) {
      await tester.pump(const Duration(seconds: 5));
    }
  }

  Future<void> snap(WidgetTester tester, String name) async {
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/flutter-$name.png'),
    );
  }

  // -------------------- SCR-072 Giá trị kho --------------------
  for (final c in ['todo', 'attention', 'todo-empty', 'first']) {
    testWidgets('cost-overview__$c-1280', (tester) async {
      costing.overviewResult = t7f8Overview(c);
      setHub(
        reached: 1,
        costTodo: c == 'attention' ? 2 : (c == 'todo' ? 1 : 0),
      );
      await pumpBox(tester, _web, const CostOverviewPage());
      await snap(tester, 'cost-overview__$c-1280');
    });

    testWidgets('cost-overview__$c-390', (tester) async {
      costing.overviewResult = t7f8Overview(c);
      await pumpBox(tester, _phone, const CostOverviewPage());
      await snap(tester, 'cost-overview__$c-390');
    });
  }

  testWidgets('cost-overview__loading-1280', (tester) async {
    costing.overviewCompleter = Completer<CostOverview>();
    await pumpBox(tester, _web, const CostOverviewPage(), settle: false);
    await snap(tester, 'cost-overview__loading-1280');
  });

  testWidgets('cost-overview__loading-390', (tester) async {
    costing.overviewCompleter = Completer<CostOverview>();
    await pumpBox(tester, _phone, const CostOverviewPage(), settle: false);
    await snap(tester, 'cost-overview__loading-390');
  });

  testWidgets('cost-overview__error-1280', (tester) async {
    costing.overviewError = const AppException(AppErrorCode.network);
    await pumpBox(tester, _web, const CostOverviewPage());
    await snap(tester, 'cost-overview__error-1280');
  });

  testWidgets('cost-overview__error-390', (tester) async {
    costing.overviewError = const AppException(AppErrorCode.network);
    await pumpBox(tester, _phone, const CostOverviewPage());
    await snap(tester, 'cost-overview__error-390');
  });

  testWidgets('cost-overview__done-390', (tester) async {
    costing.overviewResult = t7f8Overview('todo');
    await pumpBox(tester, _phone, const CostOverviewPage());
    await tester.tap(find.text('Đã công bố'));
    await tester.pumpAndSettle();
    await snap(tester, 'cost-overview__done-390');
  });

  testWidgets('cost-overview__method-sheet-1280', (tester) async {
    costing.overviewResult = t7f8Overview('first');
    await pumpBox(tester, _web, const CostOverviewPage());
    await tester.tap(find.text('Đổi'));
    await tester.pumpAndSettle();
    await snap(tester, 'cost-overview__method-sheet-1280');
  });

  testWidgets('cost-overview__first-change-1280', (tester) async {
    costing.overviewResult = t7f8Overview('first');
    await pumpBox(tester, _web, const CostOverviewPage());
    await tester.tap(find.text('Đổi'));
    await tester.pumpAndSettle();
    await snap(tester, 'cost-overview__first-change-1280');
  });

  testWidgets('cost-overview__method-sheet-390', (tester) async {
    costing.overviewResult = t7f8Overview('first');
    await pumpBox(tester, _phone, const CostOverviewPage());
    await tester.tap(find.byKey(const Key('cost_overview_change_method')));
    await tester.pumpAndSettle();
    await snap(tester, 'cost-overview__method-sheet-390');
  });

  testWidgets('cost-overview__programs-error-1280', (tester) async {
    costing.overviewResult = t7f8Overview('todo');
    programs.error = const AppException(AppErrorCode.network);
    await pumpBox(tester, _web, const CostOverviewPage());
    await snap(tester, 'cost-overview__programs-error-1280');
  });

  testWidgets('cost-overview__two-reached-1280', (tester) async {
    costing.overviewResult = t7f8Overview('todo-empty');
    programs.programs = t7f8Programs(twoReached: true);
    setHub(reached: 2, costTodo: 0);
    await pumpBox(tester, _web, const CostOverviewPage());
    await snap(tester, 'cost-overview__two-reached-1280');
  });

  // -------------------- SCR-074 Chốt kỳ --------------------
  for (final entry in <(String, CostRunView)>[
    ('ready', t7f8ReadyRun()),
    ('published', t7f8PublishedRun()),
    ('blocked', t7f8BlockedRun()),
    ('blocked-cleared', t7f8BlockedRun(cleared: true)),
    ('stale', t7f8StaleRun()),
    ('superseded', t7f8SupersededRun()),
  ]) {
    testWidgets('cost-run__${entry.$1}-1280', (tester) async {
      costing.runResult = entry.$2;
      await pumpBox(
        tester,
        _web,
        CostRunPage(
          runId: entry.$2.runId,
          kind: CostRunKind.periodClose,
          productCount: 8,
        ),
      );
      await snap(tester, 'cost-run__${entry.$1}-1280');
    });

    testWidgets('cost-run__${entry.$1}-390', (tester) async {
      costing.runResult = entry.$2;
      await pumpBox(
        tester,
        _phone,
        CostRunPage(
          runId: entry.$2.runId,
          kind: CostRunKind.periodClose,
          productCount: 8,
        ),
      );
      await snap(tester, 'cost-run__${entry.$1}-390');
    });
  }

  testWidgets('cost-run__draft-1280', (tester) async {
    await pumpBox(
      tester,
      _web,
      CostRunPage(
        kind: CostRunKind.periodClose,
        initialPeriod: kT7F8Nov,
        productCount: 8,
      ),
    );
    await snap(tester, 'cost-run__draft-1280');
  });

  testWidgets('cost-run__draft-mid-1280', (tester) async {
    await pumpBox(
      tester,
      _web,
      CostRunPage(
        kind: CostRunKind.midPeriod,
        initialPeriod: kT7F8Dec,
        productCount: 8,
      ),
    );
    await snap(tester, 'cost-run__draft-mid-1280');
  });

  testWidgets('cost-run__draft-390', (tester) async {
    await pumpBox(
      tester,
      _phone,
      CostRunPage(
        kind: CostRunKind.periodClose,
        initialPeriod: kT7F8Nov,
        productCount: 8,
      ),
    );
    await snap(tester, 'cost-run__draft-390');
  });

  testWidgets('cost-run__loading-1280', (tester) async {
    costing.runCompleter = Completer<CostRunView>();
    await pumpBox(
      tester,
      _web,
      const CostRunPage(runId: kT7F8RunReadyId, kind: CostRunKind.periodClose),
      settle: false,
    );
    await snap(tester, 'cost-run__loading-1280');
  });

  testWidgets('cost-run__loading-390', (tester) async {
    costing.runCompleter = Completer<CostRunView>();
    await pumpBox(
      tester,
      _phone,
      const CostRunPage(runId: kT7F8RunReadyId, kind: CostRunKind.periodClose),
      settle: false,
    );
    await snap(tester, 'cost-run__loading-390');
  });

  testWidgets('cost-run__calculating-1280', (tester) async {
    await pumpBox(
      tester,
      _web,
      CostRunWide(
        state: CostRunState(
          phase: CostRunPhase.calculating,
          kind: CostRunKind.periodClose,
          period: kT7F8Nov,
        ),
        productCount: 8,
        onCrumb: () {},
        onCalculate: () {},
        onDiscard: () {},
        onOpenPublishDialog: () {},
        onOpenCompareDialog: () {},
        onBlockerAction: (_, _) {},
        onRetry: () {},
      ),
      settle: false,
    );
    await snap(tester, 'cost-run__calculating-1280');
  });

  testWidgets('cost-run__calculating-390', (tester) async {
    await pumpBox(
      tester,
      _phone,
      CostRunNarrow(
        state: CostRunState(
          phase: CostRunPhase.calculating,
          kind: CostRunKind.periodClose,
          period: kT7F8Nov,
        ),
        productCount: 8,
        onBack: () {},
        onCalculate: () {},
        onDiscard: () {},
        onOpenPublishSheet: () {},
        onOpenProductsSheet: () {},
        onOpenDetailSheet: () {},
        onOpenCompareSheet: () {},
        onBlockerAction: (_, _) {},
        onRetry: () {},
      ),
      settle: false,
    );
    await snap(tester, 'cost-run__calculating-390');
  });

  testWidgets('cost-run__error-1280', (tester) async {
    costing.runError = const AppException(AppErrorCode.network);
    await pumpBox(
      tester,
      _web,
      const CostRunPage(runId: 'missing', kind: CostRunKind.periodClose),
    );
    await snap(tester, 'cost-run__error-1280');
  });

  testWidgets('cost-run__error-390', (tester) async {
    costing.runError = const AppException(AppErrorCode.network);
    await pumpBox(
      tester,
      _phone,
      const CostRunPage(runId: 'missing', kind: CostRunKind.periodClose),
    );
    await snap(tester, 'cost-run__error-390');
  });

  testWidgets('cost-run__publish-error-1280', (tester) async {
    costing.runResult = t7f8ReadyRun();
    costing.publishError = const AppException(AppErrorCode.network);
    await pumpBox(
      tester,
      _web,
      CostRunPage(
        runId: kT7F8RunReadyId,
        kind: CostRunKind.periodClose,
        onNavigate: (_) {},
      ),
    );
    await tester.tap(find.text('Công bố giá vốn'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(VButton, 'Công bố giá vốn').last);
    await tester.pumpAndSettle();
    await snap(tester, 'cost-run__publish-error-1280');
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('cost-run__publish-error-390', (tester) async {
    costing.runResult = t7f8ReadyRun();
    costing.publishError = const AppException(AppErrorCode.network);
    await pumpBox(
      tester,
      _phone,
      CostRunPage(
        runId: kT7F8RunReadyId,
        kind: CostRunKind.periodClose,
        onNavigate: (_) {},
      ),
    );
    await tester.tap(find.text('Công bố giá vốn'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(VButton, 'Công bố giá vốn').last);
    await tester.pumpAndSettle();
    await snap(tester, 'cost-run__publish-error-390');
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('cost-run__ready-all-1280', (tester) async {
    costing.runResult = t7f8ReadyRun();
    await pumpBox(
      tester,
      _web,
      const CostRunPage(
        runId: kT7F8RunReadyId,
        kind: CostRunKind.periodClose,
        productCount: 8,
      ),
    );
    await tester.tap(find.text('Tất cả'));
    await tester.pumpAndSettle();
    await snap(tester, 'cost-run__ready-all-1280');
  });

  testWidgets('cost-run__detail-sheet-1280', (tester) async {
    final run = t7f8ReadyRun();
    await pumpBox(
      tester,
      _web,
      CostRunWide(
        state: CostRunState(phase: CostRunPhase.loaded, run: run),
        productCount: 8,
        initialDetailView: true,
        onCrumb: () {},
        onCalculate: () {},
        onDiscard: () {},
        onOpenPublishDialog: () {},
        onOpenCompareDialog: () {},
        onBlockerAction: (_, _) {},
        onRetry: () {},
      ),
    );
    await snap(tester, 'cost-run__detail-sheet-1280');
  });

  testWidgets('cost-run__detail-1024', (tester) async {
    final run = t7f8ReadyRun();
    await pumpBox(
      tester,
      const Size(1024, 800),
      CostRunWide(
        state: CostRunState(phase: CostRunPhase.loaded, run: run),
        productCount: 8,
        initialDetailView: true,
        onCrumb: () {},
        onCalculate: () {},
        onDiscard: () {},
        onOpenPublishDialog: () {},
        onOpenCompareDialog: () {},
        onBlockerAction: (_, _) {},
        onRetry: () {},
      ),
    );
    await snap(tester, 'cost-run__detail-1024');
  });

  testWidgets('cost-run__detail-sheet-390', (tester) async {
    costing.runResult = t7f8ReadyRun();
    await pumpBox(
      tester,
      _phone,
      const CostRunPage(
        runId: kT7F8RunReadyId,
        kind: CostRunKind.periodClose,
        productCount: 8,
      ),
    );
    await tester.scrollUntilVisible(find.text('Xem chi tiết tính'), 100);
    await tester.tap(find.text('Xem chi tiết tính'));
    await tester.pumpAndSettle();
    await snap(tester, 'cost-run__detail-sheet-390');
  });

  testWidgets('cost-run__products-sheet-390', (tester) async {
    costing.runResult = t7f8ReadyRun();
    await pumpBox(
      tester,
      _phone,
      const CostRunPage(
        runId: kT7F8RunReadyId,
        kind: CostRunKind.periodClose,
        productCount: 8,
      ),
    );
    await tester.tap(find.byKey(const Key('cost_run_view_all_products')));
    await tester.pumpAndSettle();
    await snap(tester, 'cost-run__products-sheet-390');
  });

  testWidgets('cost-run__compare-sheet-390', (tester) async {
    costing.runResult = t7f8ReadyRun();
    await pumpBox(
      tester,
      _phone,
      const CostRunPage(
        runId: kT7F8RunReadyId,
        kind: CostRunKind.periodClose,
        productCount: 8,
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Xem đối chiếu theo Bình quân cuối kỳ'),
      100,
    );
    await tester.tap(find.text('Xem đối chiếu theo Bình quân cuối kỳ'));
    await tester.pumpAndSettle();
    await snap(tester, 'cost-run__compare-sheet-390');
  });

  testWidgets('cost-run__publish-sheet-390', (tester) async {
    costing.runResult = t7f8ReadyRun();
    await pumpBox(
      tester,
      _phone,
      const CostRunPage(
        runId: kT7F8RunReadyId,
        kind: CostRunKind.periodClose,
        productCount: 8,
      ),
    );
    await tester.tap(find.text('Công bố giá vốn'));
    await tester.pumpAndSettle();
    await snap(tester, 'cost-run__publish-sheet-390');
  });

  testWidgets('cost-run__more-menu-390', (tester) async {
    costing.runResult = t7f8ReadyRun();
    await pumpBox(
      tester,
      _phone,
      const CostRunPage(
        runId: kT7F8RunReadyId,
        kind: CostRunKind.periodClose,
        productCount: 8,
      ),
    );
    await tester.tap(find.byTooltip('Thao tác khác: Bỏ lần tính'));
    await tester.pumpAndSettle();
    await snap(tester, 'cost-run__more-menu-390');
  });

  testWidgets('cost-run__publish-sheet-1280', (tester) async {
    final run = t7f8ReadyRun();
    await pumpBox(
      tester,
      _web,
      Stack(
        children: [
          CostRunWide(
            state: CostRunState(phase: CostRunPhase.loaded, run: run),
            productCount: 8,
            onCrumb: () {},
            onCalculate: () {},
            onDiscard: () {},
            onOpenPublishDialog: () {},
            onOpenCompareDialog: () {},
            onBlockerAction: (_, _) {},
            onRetry: () {},
          ),
          ColoredBox(
            color: const Color(0x660E1116),
            child: Center(
              child: CostPublishDialog(
                run: run,
                onCancel: () {},
                onConfirm: () async {},
              ),
            ),
          ),
        ],
      ),
    );
    await snap(tester, 'cost-run__publish-sheet-1280');
  });

  testWidgets('cost-run__compare-sheet-1280', (tester) async {
    final run = t7f8ReadyRun();
    await pumpBox(
      tester,
      _web,
      Stack(
        children: [
          CostRunWide(
            state: CostRunState(phase: CostRunPhase.loaded, run: run),
            productCount: 8,
            onCrumb: () {},
            onCalculate: () {},
            onDiscard: () {},
            onOpenPublishDialog: () {},
            onOpenCompareDialog: () {},
            onBlockerAction: (_, _) {},
            onRetry: () {},
          ),
          ColoredBox(
            color: const Color(0x660E1116),
            child: Center(
              child: CostCompareDialog(
                run: run,
                onClose: () {},
              ),
            ),
          ),
        ],
      ),
    );
    await snap(tester, 'cost-run__compare-sheet-1280');
  });

  testWidgets('cost-run__ready-1024', (tester) async {
    costing.runResult = t7f8ReadyRun();
    await pumpBox(
      tester,
      const Size(1024, 800),
      const CostRunPage(
        runId: kT7F8RunReadyId,
        kind: CostRunKind.periodClose,
        productCount: 8,
      ),
    );
    await snap(tester, 'cost-run__ready-1024');
  });

  // -------------------- SCR-077 Kết quả --------------------
  testWidgets('cost-result__published-1280', (tester) async {
    costing.overviewResult = t7f8Overview('published');
    costing.runResult = t7f8PublishedRun();
    setHub(reached: 1, costTodo: 0);
    await pumpResultDialog(
      tester,
      'cost-result__published-1280',
      publishedExtra: true,
    );
  });

  testWidgets('cost-result__from-list-1280', (tester) async {
    costing.overviewResult = t7f8Overview('published');
    costing.runResult = t7f8PublishedRun();
    setHub(reached: 1, costTodo: 0);
    await pumpResultDialog(tester, 'cost-result__from-list-1280');
  });

  testWidgets('cost-result__not-published-1280', (tester) async {
    costing.overviewResult = t7f8Overview('todo');
    costing.runResult = t7f8ReadyRun();
    setHub(reached: 1, costTodo: 1);
    await pumpResultDialog(tester, 'cost-result__not-published-1280');
  });

  testWidgets('cost-result__loading-1280', (tester) async {
    costing.overviewResult = t7f8Overview('todo');
    costing.runCompleter = Completer<CostRunView>();
    setHub(reached: 1, costTodo: 1);
    await pumpResultDialog(
      tester,
      'cost-result__loading-1280',
      settle: false,
    );
  });

  testWidgets('cost-result__error-1280', (tester) async {
    costing.overviewResult = t7f8Overview('todo');
    costing.runError = const AppException(AppErrorCode.network);
    setHub(reached: 1, costTodo: 1);
    await pumpResultDialog(tester, 'cost-result__error-1280');
  });

  testWidgets('cost-result__published-390', (tester) async {
    costing.runResult = t7f8PublishedRun();
    await pumpBox(
      tester,
      _phone,
      const CostResultPage(runId: kT7F8RunReadyId),
    );
    await snap(tester, 'cost-result__published-390');
  });

  testWidgets('cost-result__not-published-390', (tester) async {
    costing.runResult = t7f8ReadyRun();
    await pumpBox(
      tester,
      _phone,
      const CostResultPage(runId: kT7F8RunReadyId),
    );
    await snap(tester, 'cost-result__not-published-390');
  });

  testWidgets('cost-result__loading-390', (tester) async {
    costing.runCompleter = Completer<CostRunView>();
    await pumpBox(
      tester,
      _phone,
      const CostResultPage(runId: kT7F8RunReadyId),
      settle: false,
    );
    await snap(tester, 'cost-result__loading-390');
  });

  testWidgets('cost-result__error-390', (tester) async {
    costing.runError = const AppException(AppErrorCode.network);
    await pumpBox(
      tester,
      _phone,
      const CostResultPage(runId: kT7F8RunReadyId),
    );
    await snap(tester, 'cost-result__error-390');
  });
}
