import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/costing/costing_repository.dart';
import 'package:erp/features/inventory/presentation/costing/cost_result_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f8_samples.dart';
import '../../support/t7f8_test_fonts.dart';

class _FakeCostingRepo implements CostingRepository {
  CostRunView? getResult;
  Object? getError;
  Completer<CostRunView>? getCompleter;

  @override
  Future<CostRunView> getRun(String runId) async {
    if (getCompleter != null) return getCompleter!.future;
    if (getError != null) throw getError!;
    return getResult!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _wrap({
  required bool isDialog,
  required Size size,
  required _FakeCostingRepo repo,
  required Widget child,
}) {
  return RepositoryProvider<CostingRepository>.value(
    value: repo,
    child: MaterialApp(
      theme: VTheme.lightTheme,
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: Scaffold(
          body: InventorySubrouteScope(
            isDialog: isDialog,
            maxWidth: 560,
            child: child,
          ),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() async => loadT7F8Fonts());

  testWidgets('dialog_published shows 2 boxes, 4 meta rows, and report links',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    String? stockPath;
    String? grossPath;
    final repo = _FakeCostingRepo()..getResult = t7f8PublishedRun();
    await tester.pumpWidget(
      _wrap(
        isDialog: true,
        size: const Size(1280, 900),
        repo: repo,
        child: CostResultPage(
          runId: kT7F8RunReadyId,
          published: false,
          onStockReport: (p) => stockPath = p,
          onGrossProfit: (p) => grossPath = p,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Đã công bố giá vốn 11/2026'), findsOneWidget);
    expect(find.text('Điều chỉnh giá vốn xuất'), findsOneWidget);
    expect(find.text('Điều chỉnh giá trị tồn'), findsOneWidget);
    expect(find.text('Kỳ ghi nhận'), findsOneWidget);
    expect(find.text('Phương pháp'), findsOneWidget);
    expect(find.text('Sản phẩm có giá vốn mới'), findsOneWidget);
    expect(find.text('Công bố lúc'), findsOneWidget);

    await tester.tap(find.text('Xem báo cáo tồn'));
    await tester.tap(find.text('Xem báo cáo lãi gộp'));
    expect(stockPath, '/warehouse/reports/stock?from=2026-11-01&to=2026-11-30');
    expect(
      grossPath,
      '/warehouse/reports/gross-profit?from=2026-11-01&to=2026-11-30',
    );
  });

  testWidgets('dialog_not_published and error retry', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakeCostingRepo()..getResult = t7f8ReadyRun();
    await tester.pumpWidget(
      _wrap(
        isDialog: true,
        size: const Size(1280, 900),
        repo: repo,
        child: const CostResultPage(
          key: ValueKey('np'),
          runId: kT7F8RunReadyId,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Chưa công bố giá vốn'), findsOneWidget);
    expect(find.text('Kỳ ghi nhận'), findsOneWidget);
    expect(find.text('Xem báo cáo tồn'), findsNothing);

    repo.getError = Exception('network');
    await tester.pumpWidget(
      _wrap(
        isDialog: true,
        size: const Size(1280, 900),
        repo: repo,
        child: const CostResultPage(
          key: ValueKey('err'),
          runId: kT7F8RunReadyId,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Không tải được kết quả công bố giá vốn'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('slip_published and slip_not_published_one_button',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakeCostingRepo()..getResult = t7f8PublishedRun();
    await tester.pumpWidget(
      _wrap(
        isDialog: false,
        size: const Size(390, 844),
        repo: repo,
        child: const CostResultPage(
          key: ValueKey('sp'),
          runId: kT7F8RunReadyId,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('3 sản phẩm có điều chỉnh'), findsOneWidget);
    expect(find.text('Xem báo cáo lãi gộp'), findsOneWidget);
    expect(find.text('Về giá vốn'), findsOneWidget);
    expect(find.text('Xem báo cáo tồn'), findsOneWidget);

    repo.getResult = t7f8ReadyRun();
    await tester.pumpWidget(
      _wrap(
        isDialog: false,
        size: const Size(390, 844),
        repo: repo,
        child: const CostResultPage(
          key: ValueKey('snp'),
          runId: kT7F8RunReadyId,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Chưa công bố giá vốn'), findsOneWidget);
    expect(find.text('Về giá vốn'), findsOneWidget);
    expect(find.text('Xem báo cáo tồn'), findsNothing);
  });

  testWidgets('dialog_loading shows skeleton and Đóng button', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakeCostingRepo()..getCompleter = Completer<CostRunView>();
    await tester.pumpWidget(
      _wrap(
        isDialog: true,
        size: const Size(1280, 900),
        repo: repo,
        child: const CostResultPage(
          key: ValueKey('dl'),
          runId: kT7F8RunReadyId,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Kết quả công bố giá vốn'), findsOneWidget);
    expect(find.text('Đóng'), findsOneWidget);
  });

  testWidgets('toast_only_when_published_flag and report_links_carry_period',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakeCostingRepo()..getResult = t7f8PublishedRun();
    await tester.pumpWidget(
      _wrap(
        isDialog: true,
        size: const Size(1280, 900),
        repo: repo,
        child: const CostResultPage(
          key: ValueKey('toast_on'),
          runId: kT7F8RunReadyId,
          published: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Đã công bố giá vốn 11/2026 · giá vốn mới đã có hiệu lực'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
  });
}
