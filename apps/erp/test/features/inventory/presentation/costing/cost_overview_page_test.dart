import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/costing/costing_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/presentation/costing/cost_overview_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f8_samples.dart';

class _FakeCostingRepo implements CostingRepository {
  CostOverview? overviewResult;
  Object? overviewError;
  CostMethod? changedMethod;

  @override
  Future<CostOverview> overview() async {
    if (overviewError != null) throw overviewError!;
    return overviewResult!;
  }

  @override
  Future<({CostMethod method, bool methodLocked})> setPolicy({
    required String idempotencyKey,
    required CostMethod method,
  }) async {
    changedMethod = method;
    return (method: method, methodLocked: false);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProgramsRepo implements SupplierProgramRepository {
  List<ProgramRow> programs = const [];
  Object? error;

  @override
  Future<List<ProgramRow>> list() async {
    if (error != null) throw error!;
    return programs;
  }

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

Widget _wrap({
  required Size size,
  required _FakeCostingRepo costing,
  required _FakeProgramsRepo programs,
  required _FakeHubRepo hub,
  required Widget child,
}) {
  if (getIt.isRegistered<WarehouseHubRepository>()) {
    getIt.unregister<WarehouseHubRepository>();
  }
  getIt.registerSingleton<WarehouseHubRepository>(hub);
  return MultiRepositoryProvider(
    providers: [
      RepositoryProvider<CostingRepository>.value(value: costing),
      RepositoryProvider<SupplierProgramRepository>.value(value: programs),
      RepositoryProvider<WarehouseHubRepository>.value(value: hub),
    ],
    child: MaterialApp(
      theme: VTheme.lightTheme,
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: Scaffold(body: child),
      ),
    ),
  );
}

void main() {
  for (final size in const [Size(1280, 900), Size(390, 844)]) {
    testWidgets('không có quyền: báo đúng lý do ${size.width}', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _wrap(
          size: size,
          costing: _FakeCostingRepo()
            ..overviewError =
                const AppException(InventoryErrorCode.permissionDenied),
          programs: _FakeProgramsRepo(),
          hub: _FakeHubRepo(
            WarehouseHubSummary(
              activated: true,
              warehouseName: 'Kho chính',
              productCount: 8,
            ),
          ),
          child: const CostOverviewPage(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Bạn chưa có quyền xem giá vốn'), findsOneWidget);
      expect(find.text('Không tải được dữ liệu giá vốn'), findsNothing);
    });
  }

  testWidgets('wide_todo shows strip, continue close button, and opens ready run',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    CostRunRow? opened;
    final costing = _FakeCostingRepo()..overviewResult = t7f8Overview('todo');
    final programs = _FakeProgramsRepo()..programs = t7f8Programs();
    final hub = _FakeHubRepo(
      WarehouseHubSummary(
        activated: true,
        warehouseName: 'Kho chính',
        productCount: 8,
        asOf: kT7F8Now,
        programsReached: 1,
        costRunsTodo: 1,
      ),
    );

    await tester.pumpWidget(
      _wrap(
        size: const Size(1280, 900),
        costing: costing,
        programs: programs,
        hub: hub,
        child: CostOverviewPage(
          onOpenRun: (row) => opened = row,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Cần bạn xử lý'), findsOneWidget);
    expect(find.text('Công bố giá vốn kỳ 11/2026'), findsOneWidget);
    expect(find.text('Ghi nhận chiết khấu đạt mốc'), findsOneWidget);
    expect(find.text('Tiếp tục chốt kỳ 11/2026'), findsOneWidget);
    expect(find.text('Cập nhật giữa kỳ'), findsNothing);

    // badge_equals_strip: tab valuation shows 2 (1 reached + 1 todo)
    expect(
      find.descendant(
        of: find.byKey(const Key('warehouse_tab_valuation')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Xem và công bố'));
    await tester.pump();
    expect(opened?.runId, kT7F8RunReadyId);
  });

  testWidgets('wide_attention_block_card shows blockers and mid period action',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final costing = _FakeCostingRepo()
      ..overviewResult = t7f8Overview('attention');
    final programs = _FakeProgramsRepo()..programs = t7f8Programs();
    final hub = _FakeHubRepo(
      WarehouseHubSummary(
        activated: true,
        warehouseName: 'Kho chính',
        productCount: 8,
        asOf: kT7F8Now,
        programsReached: 1,
        costRunsTodo: 2,
      ),
    );

    await tester.pumpWidget(
      _wrap(
        size: const Size(1280, 900),
        costing: costing,
        programs: programs,
        hub: hub,
        child: const CostOverviewPage(key: ValueKey('published')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chốt kỳ 11/2026 đang bị chặn'), findsOneWidget);
    expect(find.text('Có phiên kiểm kê chưa ghi nhận'), findsOneWidget);
    expect(find.text('Mở kiểm kê'), findsOneWidget);
    expect(find.text('Cập nhật giữa kỳ'), findsOneWidget);
    expect(find.text('Cập nhật giá vốn 12/2026 cần tính lại'), findsOneWidget);
  });

  testWidgets('wide_first_change_link and wide_published_hides_close',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final costing = _FakeCostingRepo()..overviewResult = t7f8Overview('first');
    final programs = _FakeProgramsRepo()..programs = t7f8Programs();
    final hub = _FakeHubRepo(
      const WarehouseHubSummary(
        activated: true,
        warehouseName: 'Kho chính',
        productCount: 8,
        programsReached: 1,
      ),
    );

    await tester.pumpWidget(
      _wrap(
        size: const Size(1280, 900),
        costing: costing,
        programs: programs,
        hub: hub,
        child: const CostOverviewPage(key: ValueKey('first')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Đổi'), findsOneWidget);
    expect(find.text('Không có công việc giá vốn'), findsOneWidget);
    expect(find.text('Chốt kỳ 11/2026'), findsOneWidget);

    await tester.tap(find.text('Đổi'));
    await tester.pumpAndSettle();
    expect(find.text('Chọn phương pháp giá vốn'), findsOneWidget);
    Navigator.of(tester.element(find.text('Chọn phương pháp giá vốn'))).pop();
    await tester.pumpAndSettle();

    costing.overviewResult = t7f8Overview('published');
    await tester.pumpWidget(
      _wrap(
        size: const Size(1280, 900),
        costing: costing,
        programs: programs,
        hub: hub,
        child: const CostOverviewPage(key: ValueKey('published')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(VButton, 'Chốt kỳ 11/2026'), findsNothing);
    expect(find.widgetWithText(VButton, 'Tiếp tục chốt kỳ 11/2026'), findsNothing);
  });

  testWidgets('wide_programs_card and wide_loading_error', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final costing = _FakeCostingRepo()..overviewResult = t7f8Overview('todo');
    final programs = _FakeProgramsRepo()..programs = t7f8Programs();
    final hub = _FakeHubRepo(
      const WarehouseHubSummary(
        activated: true,
        warehouseName: 'Kho chính',
        productCount: 8,
        programsReached: 1,
        costRunsTodo: 1,
      ),
    );

    await tester.pumpWidget(
      _wrap(
        size: const Size(1280, 900),
        costing: costing,
        programs: programs,
        hub: hub,
        child: const CostOverviewPage(key: ValueKey('published')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chương trình nhà cung cấp'), findsOneWidget);
    expect(find.text('Tạo chương trình'), findsOneWidget);
    expect(find.text('Xem tất cả 6 chương trình'), findsOneWidget);

    costing.overviewError = Exception('boom');
    await tester.pumpWidget(
      _wrap(
        size: const Size(1280, 900),
        costing: costing,
        programs: programs,
        hub: hub,
        child: const CostOverviewPage(key: ValueKey('err')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Không tải được dữ liệu giá vốn'), findsOneWidget);
    expect(find.text('Chương trình nhà cung cấp'), findsNothing);
  });

  testWidgets('narrow_todo_card and narrow_done_segment', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final costing = _FakeCostingRepo()..overviewResult = t7f8Overview('todo');
    final programs = _FakeProgramsRepo()..programs = t7f8Programs();
    final hub = _FakeHubRepo(const WarehouseHubSummary(activated: true));

    await tester.pumpWidget(
      _wrap(
        size: const Size(390, 844),
        costing: costing,
        programs: programs,
        hub: hub,
        child: const CostOverviewPage(key: ValueKey('published')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Giá trị kho'), findsOneWidget);
    expect(find.text('Sẵn sàng công bố'), findsOneWidget);
    expect(find.text('\u221230.000 đ'), findsOneWidget);
    expect(
      find.text('Mở lần tính để xem từng sản phẩm trước khi công bố.'),
      findsOneWidget,
    );
    expect(find.text('Tiếp tục chốt kỳ 11/2026'), findsOneWidget);

    await tester.tap(find.text('Đã công bố'));
    await tester.pumpAndSettle();
    expect(find.text('Công bố 03/11/2026'), findsOneWidget);
  });

  testWidgets('narrow_todo_empty switches to done', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final costing = _FakeCostingRepo()
      ..overviewResult = t7f8Overview('todo-empty');
    final programs = _FakeProgramsRepo()..programs = t7f8Programs();
    final hub = _FakeHubRepo(const WarehouseHubSummary(activated: true));

    await tester.pumpWidget(
      _wrap(
        size: const Size(390, 844),
        costing: costing,
        programs: programs,
        hub: hub,
        child: const CostOverviewPage(key: ValueKey('published')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Không còn việc cần làm'), findsOneWidget);
    expect(find.text('Công bố gần nhất'), findsOneWidget);
    await tester.tap(find.text('Xem tất cả'));
    await tester.pumpAndSettle();
    expect(find.text('Công bố 16/10/2026'), findsOneWidget);
  });

  testWidgets('narrow_first_policy_row opens canvas method sheet',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final costing = _FakeCostingRepo()..overviewResult = t7f8Overview('first');
    final programs = _FakeProgramsRepo()..programs = t7f8Programs();
    final hub = _FakeHubRepo(const WarehouseHubSummary(activated: true));

    await tester.pumpWidget(
      _wrap(
        size: const Size(390, 844),
        costing: costing,
        programs: programs,
        hub: hub,
        child: const CostOverviewPage(key: ValueKey('published')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Phương pháp giá vốn'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cost_overview_change_method')));
    await tester.pumpAndSettle();
    expect(find.text('Chọn phương pháp giá vốn'), findsOneWidget);
    expect(find.text('Lưu'), findsOneWidget);
  });

  testWidgets('row_tap_opens_run on wide table', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    CostRunRow? opened;
    final costing = _FakeCostingRepo()..overviewResult = t7f8Overview('todo');
    final programs = _FakeProgramsRepo()..programs = t7f8Programs();
    final hub = _FakeHubRepo(
      const WarehouseHubSummary(
        activated: true,
        warehouseName: 'Kho chính',
        productCount: 8,
        programsReached: 1,
        costRunsTodo: 1,
      ),
    );
    await tester.pumpWidget(
      _wrap(
        size: const Size(1280, 900),
        costing: costing,
        programs: programs,
        hub: hub,
        child: CostOverviewPage(onOpenRun: (row) => opened = row),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cost_run_row_$kT7F8RunP10Id')));
    await tester.pump();
    expect(opened?.runId, kT7F8RunP10Id);
  });

  testWidgets('badge_equals_strip matches 3 tasks in attention', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final costing = _FakeCostingRepo()
      ..overviewResult = t7f8Overview('attention');
    final programs = _FakeProgramsRepo()..programs = t7f8Programs();
    final hub = _FakeHubRepo(
      const WarehouseHubSummary(
        activated: true,
        warehouseName: 'Kho chính',
        productCount: 8,
        programsReached: 1,
        costRunsTodo: 2,
      ),
    );
    await tester.pumpWidget(
      _wrap(
        size: const Size(1280, 900),
        costing: costing,
        programs: programs,
        hub: hub,
        child: const CostOverviewPage(key: ValueKey('badge_strip')),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('warehouse_tab_valuation')),
        matching: find.text('3'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('narrow_footer_actions and narrow_loading_error_no_footer',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final costing = _FakeCostingRepo()
      ..overviewResult = t7f8Overview('attention');
    final programs = _FakeProgramsRepo()..programs = t7f8Programs();
    final hub = _FakeHubRepo(const WarehouseHubSummary(activated: true));
    await tester.pumpWidget(
      _wrap(
        size: const Size(390, 844),
        costing: costing,
        programs: programs,
        hub: hub,
        child: const CostOverviewPage(key: ValueKey('nfoot')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cập nhật giữa kỳ'), findsOneWidget);
    expect(find.text('Tiếp tục chốt kỳ 11/2026'), findsOneWidget);

    costing.overviewError = Exception('fail');
    await tester.pumpWidget(
      _wrap(
        size: const Size(390, 844),
        costing: costing,
        programs: programs,
        hub: hub,
        child: const CostOverviewPage(key: ValueKey('nerr')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Không tải được dữ liệu giá vốn'), findsOneWidget);
    expect(find.text('Tiếp tục chốt kỳ 11/2026'), findsNothing);
    expect(find.text('Cập nhật giữa kỳ'), findsNothing);
  });
}
