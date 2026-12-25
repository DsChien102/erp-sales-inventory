import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_recount_narrow.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_recount_page.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_recount_wide.dart';
import 'package:erp/features/inventory/presentation/stocktake/widgets/stocktake_chip.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_compact_segmented.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_more_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_test_surface.dart';
import '../../support/t7f6_samples.dart';
import '../../support/t7f7_samples.dart';

void main() {
  Widget buildPage(
    T7F7StocktakeRepository repo, {
    void Function(String id, StocktakeStatus status, bool finished)?
    onNavigate,
    VoidCallback? onBackToList,
  }) {
    return RepositoryProvider<StocktakeRepository>.value(
      value: repo,
      child: MaterialApp(
        theme: VTheme.lightTheme,
        home: StocktakeRecountPage(
          sessionId: kT7F6Session1Id,
          onNavigate: (id, status, {bool finished = false}) {
            onNavigate?.call(id, status, finished);
          },
          onBackToList: onBackToList ?? () {},
        ),
      ),
    );
  }

  group('StocktakeRecountWide (1280x800)', () {
    testWidgets('recount_wide_no_code_no_blank_line', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final session = t7f7WithoutCodes(t7f7RecountSession());
      final repo = T7F7StocktakeRepository(session: session);

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      final shown = session.lines.firstWhere((l) => l.needsRecount);
      expect(find.text(shown.productName), findsWidgets);
      expect(
        find.byWidgetPredicate((w) => w is Text && w.data == ''),
        findsNothing,
      );
    });

    testWidgets('recount_wide_summary', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7RecountSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      expect(find.byType(StocktakeRecountWide), findsOneWidget);
      expect(find.text('Đếm lại · KK-261201-01'), findsOneWidget);

      final twoFinder = find.text('2');
      expect(twoFinder, findsWidgets);
      final warnText = tester.widget<Text>(
        find.byKey(const Key('recount_summary_var_count')),
      );
      expect(
        warnText.style?.color,
        VTheme.lightTheme.extension<VColorScheme>()!.warning,
      );
      expect(find.text('mặt hàng lệch'), findsOneWidget);
      expect(find.text('khớp sổ'), findsOneWidget);
      expect(
        find.text('Kết quả lần đếm đầu được giữ nguyên trong lịch sử.'),
        findsOneWidget,
      );
    });

    testWidgets('recount_wide_rows', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7RecountSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      expect(find.text('41 hộp'), findsOneWidget);
      expect(find.text('39 hộp'), findsOneWidget);
      expect(find.text('Thiếu 2 hộp'), findsOneWidget);
      expect(find.text('Vẫn 39'), findsOneWidget);
      expect(find.text('Vẫn 10'), findsOneWidget);

      // Chip "Hết hạn" chọn sẵn ở Tylosin (lineB)
      final expiredChip = tester.widget<StocktakeChip>(
        find.descendant(
          of: find.byKey(const Key('recount_row_$kT7F7LineB')),
          matching: find.widgetWithText(StocktakeChip, 'Hết hạn'),
        ),
      );
      expect(expiredChip.selected, isTrue);

      // Bấm "Vẫn 39" điền ô của Amox (lineD)
      await tester.tap(find.text('Vẫn 39'));
      await tester.pumpAndSettle();

      final inputD = tester.widget<TextField>(
        find.byKey(const Key('recount_input_$kT7F7LineD')),
      );
      expect(inputD.controller?.text, '39');
    });

    testWidgets('recount_wide_filter_matched', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7RecountSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Khớp'));
      await tester.pumpAndSettle();

      expect(find.text('Khớp'), findsWidgets);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('sang dòng tiếp'), findsNothing);
    });

    testWidgets('recount_wide_filter_all', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7RecountSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tất cả'));
      await tester.pumpAndSettle();

      final varTop = tester.getTopLeft(
        find.byKey(const Key('recount_row_$kT7F7LineB')),
      );
      final matchTop = tester.getTopLeft(
        find.byKey(const Key('recount_row_$kT7F7LineA')),
      );
      expect(varTop.dy, lessThan(matchTop.dy));
    });

    testWidgets('recount_wide_reason_hides_when_equal_book', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7RecountSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byKey(const Key('recount_row_$kT7F7LineD')),
          matching: find.byType(StocktakeChip),
        ),
        findsNWidgets(3),
      );

      await tester.enterText(
        find.byKey(const Key('recount_input_$kT7F7LineD')),
        '41',
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byKey(const Key('recount_row_$kT7F7LineD')),
          matching: find.byType(StocktakeChip),
        ),
        findsNothing,
      );
    });

    testWidgets('recount_wide_confirm_submit', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7RecountSession());
      String? navId;
      StocktakeStatus? navStatus;
      bool? navFinished;

      await tester.pumpWidget(
        buildPage(
          repo,
          onNavigate: (id, s, f) {
            navId = id;
            navStatus = s;
            navFinished = f;
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Vẫn 39'));
      await tester.tap(find.text('Vẫn 10'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ghi nhận điều chỉnh'));
      await tester.pumpAndSettle();

      expect(find.text('Ghi nhận điều chỉnh?'), findsOneWidget);
      await tester.tap(find.widgetWithText(VButton, 'Ghi nhận'));
      await tester.pumpAndSettle();

      expect(repo.submitRecountCalls, hasLength(1));
      expect(navId, kT7F6Session1Id);
      expect(navStatus, StocktakeStatus.completed);
      expect(navFinished, isTrue);
    });

    testWidgets('recount_wide_submit_error', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7RecountSession())
        ..submitRecountError = const AppException(AppErrorCode.network);

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Vẫn 39'));
      await tester.tap(find.text('Vẫn 10'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ghi nhận điều chỉnh'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(VButton, 'Ghi nhận'));
      await tester.pumpAndSettle();

      expect(
        find.text('Không ghi nhận được. Vui lòng thử lại.'),
        findsOneWidget,
      );
    });

    testWidgets('recount_wide_lock_lost', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7RecountSession())
        ..submitRecountError = const AppException('STOCKTAKE_STATE_CHANGED');

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Vẫn 39'));
      await tester.tap(find.text('Vẫn 10'));
      await tester.pumpAndSettle();

      repo.session = t7f7CancelledSession();
      await tester.tap(find.text('Ghi nhận điều chỉnh'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(VButton, 'Ghi nhận'));
      await tester.pumpAndSettle();

      expect(find.text('Phiên không còn hiệu lực'), findsOneWidget);
      expect(
        find.text('Phiên đã bị hủy hoặc đã mở khóa. Số đã đếm vẫn được lưu.'),
        findsOneWidget,
      );
      expect(find.text('Về kiểm kê'), findsOneWidget);
    });

    testWidgets('recount_wide_1024_scrolls', (tester) async {
      useInventoryTestSurface(const Size(1024, 800));
      final repo = T7F7StocktakeRepository(session: t7f7RecountSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final hScroll = find.byKey(const Key('recount_wide_hscroll'));
      expect(hScroll, findsOneWidget);
      final scrollWidget = tester.widget<SingleChildScrollView>(hScroll);
      expect(scrollWidget.scrollDirection, Axis.horizontal);
    });
  });

  group('StocktakeRecountNarrow (390x844)', () {
    testWidgets('recount_narrow_strip', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final repo = T7F7StocktakeRepository(session: t7f7RecountSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      expect(find.byType(StocktakeRecountNarrow), findsOneWidget);
      expect(find.text('Chênh lệch và đếm lại'), findsOneWidget);
      expect(find.text('KK-261201-01 · Đếm lại lần 1'), findsOneWidget);
      expect(find.text('Mặt hàng lệch'), findsOneWidget);
      expect(find.text('Khớp'), findsOneWidget);
      expect(find.text('Đã đếm lại'), findsOneWidget);
      expect(find.text('0/2'), findsOneWidget);

      await tester.tap(find.text('Khớp'));
      await tester.pumpAndSettle();

      expect(find.text('Mặt hàng khớp'), findsOneWidget);
      expect(find.text('8 mặt hàng · Đếm được bằng số theo sổ'), findsOneWidget);
      expect(find.widgetWithText(VButton, 'Đóng'), findsNothing);

      await tester.tap(find.byKey(const Key('inventory_canvas_sheet_close')));
      await tester.pumpAndSettle();
      expect(find.text('Mặt hàng khớp'), findsNothing);
    });

    testWidgets('recount_narrow_card', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final repo = T7F7StocktakeRepository(session: t7f7RecountSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      final colBook = tester.getTopLeft(find.text('Theo sổ'));
      final val41 = tester.getTopLeft(find.text('41'));
      expect(val41.dx, closeTo(colBook.dx, 1.5));

      await tester.tap(find.text('Vẫn 39 hộp'));
      await tester.pumpAndSettle();
      final inputD = tester.widget<TextField>(
        find.byKey(const Key('recount_input_$kT7F7LineD')),
      );
      expect(inputD.controller?.text, '39');
      expect(
        find.byType(InventoryCompactSegmented<StocktakeLossReason>),
        findsNWidgets(2),
      );
    });

    testWidgets('recount_narrow_surplus_then_loss', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      const surplusLine = StocktakeLine(
        lineId: 's1',
        productId: kT7F6ProdAmox,
        productName: 'Amox 500',
        productCode: 'SP-000066',
        isExpired: false,
        uom: 'hộp',
        isUnexpected: false,
        needsRecount: true,
        bookQty: 41,
        firstQty: 42,
        variance: 1,
      );
      final repo = T7F7StocktakeRepository(
        session: StocktakeSession(
          id: kT7F6Session1Id,
          code: 'KK-261201-01',
          scopeKind: StocktakeScopeKind.all,
          scopeLabel: 'Toàn kho',
          counterName: 'Lê Quốc Bảo',
          reason: 'Kiểm kê định kỳ',
          status: StocktakeStatus.recount,
          openedAt: DateTime(2026, 12, 1, 8, 30),
          lines: const [surplusLine],
        ),
      );

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      expect(
        find.byType(InventoryCompactSegmented<StocktakeLossReason>),
        findsNothing,
      );

      await tester.enterText(
        find.byKey(const Key('recount_input_s1')),
        '39',
      );
      await tester.pumpAndSettle();

      expect(
        find.byType(InventoryCompactSegmented<StocktakeLossReason>),
        findsOneWidget,
      );
    });

    testWidgets('recount_narrow_submit_error_banner', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final repo = T7F7StocktakeRepository(session: t7f7RecountSession())
        ..submitRecountError = const AppException(AppErrorCode.network);

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Vẫn 39 hộp'));
      await tester.tap(find.text('Vẫn 10 lọ'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ghi nhận điều chỉnh'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(VButton, 'Ghi nhận'));
      await tester.pumpAndSettle();

      expect(
        find.text('Không ghi nhận được. Vui lòng thử lại.'),
        findsOneWidget,
      );
    });

    testWidgets('recount_narrow_lock_lost', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final repo = T7F7StocktakeRepository(session: t7f7RecountSession())
        ..submitRecountError = const AppException('STOCKTAKE_STATE_CHANGED');

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Vẫn 39 hộp'));
      await tester.tap(find.text('Vẫn 10 lọ'));
      await tester.pumpAndSettle();

      repo.session = t7f7CancelledSession();
      await tester.tap(find.text('Ghi nhận điều chỉnh'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(VButton, 'Ghi nhận'));
      await tester.pumpAndSettle();

      expect(find.text('Phiên không còn hiệu lực'), findsOneWidget);
      expect(find.byType(InventoryMoreMenu), findsNothing);
    });
  });
}
