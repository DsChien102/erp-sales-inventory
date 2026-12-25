import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/costing/costing_repository.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/presentation/costing/cost_run_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f8_samples.dart';
import '../../support/t7f8_test_fonts.dart';

class _FakeCostingRepo implements CostingRepository {
  CostRunView? getResult;
  CostRunView? createResult;
  CostRunView? publishResult;
  Object? getError;
  Object? overviewError;
  CostMethod method = CostMethod.moving;
  Object? publishError;
  int publishCalls = 0;
  int discardCalls = 0;

  @override
  Future<CostOverview> overview() async {
    if (overviewError != null) throw overviewError!;
    return CostOverview(
      method: method,
      methodLocked: false,
      hasPendingRun: false,
      runs: const [],
    );
  }

  @override
  Future<CostRunView> getRun(String runId) async {
    if (getError != null) throw getError!;
    return getResult!;
  }

  @override
  Future<CostRunView> createRun({
    required String idempotencyKey,
    required CostRunKind kind,
  }) async {
    return createResult!;
  }

  @override
  Future<CostRunView> publish({
    required String idempotencyKey,
    required String runId,
  }) async {
    publishCalls++;
    if (publishError != null) throw publishError!;
    return publishResult ?? t7f8PublishedRun();
  }

  @override
  Future<void> discard({
    required String idempotencyKey,
    required String runId,
  }) async {
    discardCalls++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _wrap({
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
        child: Scaffold(body: child),
      ),
    ),
  );
}

void main() {
  setUpAll(() async => loadT7F8Fonts());

  testWidgets('wide_ready_strip, filter, detail toggle, compare & publish dialogs',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakeCostingRepo()..getResult = t7f8ReadyRun();
    await tester.pumpWidget(
      _wrap(
        size: const Size(1280, 900),
        repo: repo,
        child: CostRunPage(
          runId: kT7F8RunReadyId,
          kind: CostRunKind.periodClose,
          onNavigate: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 4-cell strip
    expect(find.text('Giá trị tồn cuối'), findsOneWidget);
    expect(find.text('Giá vốn xuất'), findsOneWidget);
    expect(find.text('Ghi khi công bố · giá vốn xuất'), findsOneWidget);
    expect(find.text('Ghi khi công bố · giá trị tồn'), findsOneWidget);
    expect(find.text('5 sản phẩm còn lại giữ giá vốn, không tạo điều chỉnh'), findsOneWidget);

    // Filter Tất cả shows Giá tạm
    await tester.tap(find.text('Tất cả'));
    await tester.pumpAndSettle();
    expect(find.text('Giá tạm'), findsOneWidget);

    // Detail toggle shows 10-column table + Tổng + Khớp
    await tester.tap(find.text('Chi tiết tính'));
    await tester.pumpAndSettle();
    expect(find.text('Tổng'), findsOneWidget);
    expect(find.text('Kiểm cân bằng: Khớp'), findsOneWidget);

    // Compare dialog
    await tester.tap(find.text('Đối chiếu Bình quân cuối kỳ'));
    await tester.pumpAndSettle();
    expect(find.text('Đối chiếu theo Bình quân cuối kỳ'), findsOneWidget);
    expect(find.text('Đang dùng'), findsOneWidget);
    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();

    // Publish dialog -> confirm calls publish once
    await tester.tap(find.text('Công bố giá vốn'));
    await tester.pumpAndSettle();
    expect(find.text('Công bố giá vốn kỳ 11/2026?'), findsOneWidget);
    expect(find.text('3 SẢN PHẨM ĐỔI GIÁ VỐN · 5 GIỮ NGUYÊN'), findsOneWidget);
    await tester.tap(find.widgetWithText(VButton, 'Công bố giá vốn').last);
    await tester.pumpAndSettle();
    expect(repo.publishCalls, 1);
  });

  testWidgets('wide_published_read_only has badge and no footer',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakeCostingRepo()..getResult = t7f8PublishedRun();
    await tester.pumpWidget(
      _wrap(
        size: const Size(1280, 900),
        repo: repo,
        child: const CostRunPage(
          runId: kT7F8RunReadyId,
          kind: CostRunKind.periodClose,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Đã công bố'), findsOneWidget);
    expect(find.text('Đã ghi · giá vốn xuất'), findsOneWidget);
    expect(find.text('Công bố giá vốn'), findsNothing);
    expect(find.text('Bỏ lần tính'), findsNothing);
  });

  testWidgets('wide_draft_card shows 3 facts for close and 2 for mid period',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakeCostingRepo();
    await tester.pumpWidget(
      _wrap(
        size: const Size(1280, 900),
        repo: repo,
        child: CostRunPage(
          key: const ValueKey('close'),
          kind: CostRunKind.periodClose,
          initialPeriod: DateTime(2026, 11, 1),
          productCount: 8,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tính giá vốn kỳ 11/2026'), findsOneWidget);
    expect(find.text('30/11/2026 · 23:59'), findsOneWidget);

    await tester.pumpWidget(
      _wrap(
        size: const Size(1280, 900),
        repo: repo,
        child: CostRunPage(
          key: const ValueKey('mid'),
          kind: CostRunKind.midPeriod,
          initialPeriod: DateTime(2026, 12, 1),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Thời điểm chốt'), findsNothing);
  });

  for (final size in const [Size(1280, 900), Size(390, 844)]) {
    testWidgets('draft dùng phương pháp của cửa hàng ${size.width}',
        (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repo = _FakeCostingRepo()..method = CostMethod.periodic;
      await tester.pumpWidget(
        _wrap(
          size: size,
          repo: repo,
          child: const CostRunPage(kind: CostRunKind.midPeriod),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Bình quân cuối kỳ'), findsOneWidget);
      expect(find.textContaining('Bình quân liên hoàn —'), findsNothing);
    });

    testWidgets('draft không có quyền ${size.width}', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repo = _FakeCostingRepo()
        ..overviewError =
            const AppException(InventoryErrorCode.permissionDenied);
      await tester.pumpWidget(
        _wrap(
          size: size,
          repo: repo,
          child: const CostRunPage(kind: CostRunKind.midPeriod),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Bạn chưa có quyền xem giá vốn'), findsOneWidget);
      expect(find.text('Tính giá vốn'), findsNothing);
    });
  }

  testWidgets('wide_blocked_strip and cleared and stale and superseded and error',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakeCostingRepo()..getResult = t7f8BlockedRun();
    await tester.pumpWidget(
      _wrap(
        size: const Size(1280, 900),
        repo: repo,
        child: const CostRunPage(
          key: ValueKey('blk'),
          runId: kT7F8RunBlockedId,
          kind: CostRunKind.periodClose,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Còn 2 việc chặn'), findsOneWidget);
    expect(find.text('Mở kiểm kê'), findsOneWidget);
    expect(find.text('Tính lại'), findsOneWidget);

    repo.getResult = t7f8BlockedRun(cleared: true);
    await tester.pumpWidget(
      _wrap(
        size: const Size(1280, 900),
        repo: repo,
        child: const CostRunPage(
          key: ValueKey('cleared'),
          runId: kT7F8RunBlockedId,
          kind: CostRunKind.periodClose,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Đã xử lý hết việc chặn'), findsOneWidget);
    expect(find.text('Chờ tính lại'), findsOneWidget);

    repo.getResult = t7f8StaleRun();
    await tester.pumpWidget(
      _wrap(
        size: const Size(1280, 900),
        repo: repo,
        child: const CostRunPage(
          key: ValueKey('stale'),
          runId: kT7F8RunStaleId,
          kind: CostRunKind.periodClose,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dữ liệu đầu vào đã thay đổi'), findsOneWidget);

    repo.getResult = t7f8SupersededRun();
    await tester.pumpWidget(
      _wrap(
        size: const Size(1280, 900),
        repo: repo,
        child: const CostRunPage(
          key: ValueKey('sup'),
          runId: kT7F8RunSupersededId,
          kind: CostRunKind.periodClose,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Lần tính đã được thay'), findsOneWidget);

    repo.getError = const AppException(AppErrorCode.network);
    await tester.pumpWidget(
      _wrap(
        size: const Size(1280, 900),
        repo: repo,
        child: const CostRunPage(
          key: ValueKey('err'),
          runId: 'missing',
          kind: CostRunKind.periodClose,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Không tải được lần tính giá vốn'), findsOneWidget);
  });

  testWidgets('narrow_ready_hero, products sheet, detail sheet, publish sheet',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakeCostingRepo()..getResult = t7f8ReadyRun();
    await tester.pumpWidget(
      _wrap(
        size: const Size(390, 844),
        repo: repo,
        child: CostRunPage(
          runId: kT7F8RunReadyId,
          kind: CostRunKind.periodClose,
          onNavigate: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Thay đổi sẽ ghi khi công bố'), findsOneWidget);
    expect(find.text('Xem 8 sản phẩm'), findsOneWidget);

    await tester.tap(find.byKey(const Key('cost_run_view_all_products')));
    await tester.pumpAndSettle();
    expect(find.text('Theo sản phẩm'), findsNWidgets(2));
    await tester.tap(find.byKey(const Key('inventory_canvas_sheet_close')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Xem chi tiết tính'), 100);
    await tester.tap(find.text('Xem chi tiết tính'));
    await tester.pumpAndSettle();
    expect(find.text('Kiểm cân bằng: Khớp'), findsOneWidget);
    await tester.tap(find.byKey(const Key('inventory_canvas_sheet_close')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Công bố giá vốn'));
    await tester.pumpAndSettle();
    expect(find.text('Công bố giá vốn?'), findsOneWidget);
    await tester.tap(find.widgetWithText(VButton, 'Công bố giá vốn').last);
    await tester.pumpAndSettle();
    expect(repo.publishCalls, 1);
  });

  testWidgets('narrow_published_no_footer_no_menu', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakeCostingRepo()..getResult = t7f8PublishedRun();
    await tester.pumpWidget(
      _wrap(
        size: const Size(390, 844),
        repo: repo,
        child: const CostRunPage(
          runId: kT7F8RunReadyId,
          kind: CostRunKind.periodClose,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Đã ghi khi công bố'), findsOneWidget);
    expect(find.text('Công bố giá vốn'), findsNothing);
    expect(find.byTooltip('Thao tác khác: Bỏ lần tính'), findsNothing);
  });

  testWidgets('narrow_draft_steps and narrow_blocked_steps_warn',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakeCostingRepo();
    await tester.pumpWidget(
      _wrap(
        size: const Size(390, 844),
        repo: repo,
        child: CostRunPage(
          key: const ValueKey('ndraft'),
          kind: CostRunKind.midPeriod,
          initialPeriod: DateTime(2026, 12, 1),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Rà soát'), findsOneWidget);
    expect(find.text('Thời điểm chốt'), findsNothing);

    repo.getResult = t7f8BlockedRun();
    await tester.pumpWidget(
      _wrap(
        size: const Size(390, 844),
        repo: repo,
        child: const CostRunPage(
          key: ValueKey('nblk'),
          runId: kT7F8RunBlockedId,
          kind: CostRunKind.periodClose,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('!'), findsOneWidget);
    expect(find.text('Còn 2 việc chặn'), findsOneWidget);
    expect(find.text('Mở kiểm kê'), findsOneWidget);
  });

  testWidgets('wide_publish_error_toast and discard_link', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakeCostingRepo()
      ..getResult = t7f8ReadyRun()
      ..publishError = const AppException(AppErrorCode.network);
    await tester.pumpWidget(
      _wrap(
        size: const Size(1280, 900),
        repo: repo,
        child: CostRunPage(
          runId: kT7F8RunReadyId,
          kind: CostRunKind.periodClose,
          onNavigate: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Công bố giá vốn'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(VButton, 'Công bố giá vốn').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bỏ lần tính'));
    await tester.pumpAndSettle();
    expect(repo.discardCalls, 1);
  });

  testWidgets('narrow_more_menu_discard and narrow_old_frame_cases',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakeCostingRepo()..getResult = t7f8ReadyRun();
    await tester.pumpWidget(
      _wrap(
        size: const Size(390, 844),
        repo: repo,
        child: CostRunPage(
          key: const ValueKey('nmore'),
          runId: kT7F8RunReadyId,
          kind: CostRunKind.periodClose,
          onNavigate: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Thao tác khác: Bỏ lần tính'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bỏ lần tính'));
    await tester.pumpAndSettle();
    expect(repo.discardCalls, 1);

    repo.getResult = t7f8StaleRun();
    await tester.pumpWidget(
      _wrap(
        size: const Size(390, 844),
        repo: repo,
        child: const CostRunPage(
          key: ValueKey('nstale'),
          runId: kT7F8RunStaleId,
          kind: CostRunKind.periodClose,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dữ liệu đầu vào đã thay đổi'), findsOneWidget);
    expect(find.text('Tạo lần tính kế tiếp'), findsOneWidget);

    repo.getResult = t7f8SupersededRun();
    await tester.pumpWidget(
      _wrap(
        size: const Size(390, 844),
        repo: repo,
        child: const CostRunPage(
          key: ValueKey('nsup'),
          runId: kT7F8RunSupersededId,
          kind: CostRunKind.periodClose,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Lần tính đã được thay'), findsOneWidget);
  });
}
