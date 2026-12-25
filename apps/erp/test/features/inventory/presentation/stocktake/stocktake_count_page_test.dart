import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_count_state.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_segmented.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dropdown.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_count_narrow.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_count_page.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_count_wide.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_compact_segmented.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_more_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
        home: StocktakeCountPage(
          sessionId: kT7F6Session1Id,
          onNavigate: (id, status, {bool finished = false}) {
            onNavigate?.call(id, status, finished);
          },
          onBackToList: onBackToList ?? () {},
        ),
      ),
    );
  }

  group('StocktakeCountWide (1280x800)', () {
    testWidgets('count_wide_no_code_no_blank_line', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final session = t7f7WithoutCodes(t7f7CountingSession());
      final repo = T7F7StocktakeRepository(session: session);

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      final shown = session.lines.firstWhere((l) => l.draftQty == null);
      expect(find.text(shown.productName), findsWidgets);
      expect(
        find.byWidgetPredicate((w) => w is Text && w.data == ''),
        findsNothing,
      );
    });

    testWidgets('count_wide_head', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7CountingSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      expect(find.text('Đếm mù · KK-261201-01'), findsOneWidget);
      expect(find.text('3/10'), findsOneWidget);
      expect(find.text('mặt hàng đã đếm'), findsOneWidget);
      expect(
        find.text('Số theo sổ chỉ hiện sau khi nộp lần đếm đầu.'),
        findsOneWidget,
      );

      final barSize = tester.getSize(find.byKey(const Key('count_progress_bar')));
      expect(barSize.width, 180);
      expect(barSize.height, 8);
      final fillSize = tester.getSize(find.byKey(const Key('count_progress_fill')));
      expect(fillSize.width, closeTo(180 * 0.3, 0.5));
    });

    testWidgets('count_wide_filters', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7CountingSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      expect(find.text('Chưa đếm'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(WarehouseSegmented),
          matching: find.text('7'),
        ),
        findsOneWidget,
      );
      expect(find.text('Đã đếm'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(WarehouseSegmented),
          matching: find.text('3'),
        ),
        findsOneWidget,
      );
      expect(find.text('Tất cả'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(WarehouseSegmented),
          matching: find.text('10'),
        ),
        findsOneWidget,
      );

      // Mặc định lọc Chưa đếm: 7 dòng, dòng a (đã đếm 0) không hiện
      expect(find.byKey(const Key('count_row_$kT7F7LineA')), findsNothing);
      expect(find.byKey(const Key('count_row_$kT7F7LineC')), findsOneWidget);

      await tester.tap(find.text('Đã đếm'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('count_row_$kT7F7LineA')), findsOneWidget);
      expect(find.byKey(const Key('count_row_$kT7F7LineB')), findsOneWidget);
      expect(find.byKey(const Key('count_row_$kT7F7LineD')), findsOneWidget);
      expect(find.byKey(const Key('count_row_$kT7F7LineC')), findsNothing);
    });

    testWidgets('count_wide_index_and_lot_cells', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(
        session: t7f7CountingSession(extraLines: [t7f7BravectoLine()]),
      );

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      expect(find.text('+'), findsOneWidget);
      expect(find.text('Hàng thực tế'), findsOneWidget);
      expect(find.text('TY2511'), findsOneWidget);
      expect(find.text('Không theo lô'), findsWidgets);
      expect(find.text('Bán được'), findsWidgets);

      await tester.tap(find.text('Đã đếm'));
      await tester.pumpAndSettle();
      expect(find.text('Hết hạn'), findsOneWidget);
    });

    testWidgets('count_wide_enter_next_empty', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7CountingSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      // Dòng đầu chưa đếm là C; kiểm tra nền surfaceBrand khi focus
      final rowC = tester.widget<Container>(
        find.byKey(const Key('count_row_$kT7F7LineC')),
      );
      expect(
        (rowC.decoration! as BoxDecoration).color,
        VTheme.lightTheme.extension<VColorScheme>()!.surfaceBrand,
      );

      // Gõ số vào C rồi Enter → focus sang E (D đã đếm)
      await tester.enterText(
        find.byKey(const Key('count_input_$kT7F7LineC')),
        '3',
      );
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();

      final rowE = tester.widget<Container>(
        find.byKey(const Key('count_row_$kT7F7LineE')),
      );
      expect(
        (rowE.decoration! as BoxDecoration).color,
        VTheme.lightTheme.extension<VColorScheme>()!.surfaceBrand,
      );
    });

    testWidgets('count_wide_no_result', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7CountingSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('count_wide_search')),
        'xyz',
      );
      await tester.pumpAndSettle();

      expect(find.text('Không tìm thấy sản phẩm'), findsOneWidget);
      expect(find.text('Thử mã, tên hoặc bộ lọc khác.'), findsOneWidget);
    });

    testWidgets('count_wide_all_counted_row', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final base = t7f7CountingSession();
      final allDone = StocktakeSession(
        id: base.id,
        code: base.code,
        scopeKind: base.scopeKind,
        scopeLabel: base.scopeLabel,
        counterName: base.counterName,
        reason: base.reason,
        status: base.status,
        openedAt: base.openedAt,
        lines: [
          for (final l in base.lines)
            StocktakeLine(
              lineId: l.lineId,
              productId: l.productId,
              productName: l.productName,
              productCode: l.productCode,
              lotId: l.lotId,
              lotCode: l.lotCode,
              expiryDate: l.expiryDate,
              isExpired: l.isExpired,
              uom: l.uom,
              isUnexpected: l.isUnexpected,
              draftQty: l.draftQty ?? 1,
              needsRecount: l.needsRecount,
            ),
        ],
      );
      final repo = T7F7StocktakeRepository(session: allDone);

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Đã đếm hết các mặt hàng. Kiểm lại ở "Đã đếm" hoặc nộp kết quả.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('add_unexpected_wide_non_lot', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7CountingSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      final addInput = find.byKey(const Key('count_unexpected_add_input'));
      await tester.tap(addInput);
      await tester.pumpAndSettle();
      await tester.enterText(addInput, 'Nex');
      await tester.pumpAndSettle();

      await tester.tap(find.text('NexGard Spectra M'));
      await tester.pumpAndSettle();

      expect(repo.addUnexpectedCalls, hasLength(1));
      expect(repo.addUnexpectedCalls.single.productId, kT7F7ProdNexGard);
      expect(find.byKey(const Key('count_row_$kT7F7LineX')), findsOneWidget);
      final rowXTop = tester.getTopLeft(
        find.byKey(const Key('count_row_$kT7F7LineX')),
      );
      final rowCTop = tester.getTopLeft(
        find.byKey(const Key('count_row_$kT7F7LineC')),
      );
      expect(rowXTop.dy, lessThan(rowCTop.dy));
    });

    testWidgets('add_unexpected_wide_lot_step', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7CountingSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      final addInput = find.byKey(const Key('count_unexpected_add_input'));
      await tester.tap(addInput);
      await tester.pumpAndSettle();
      await tester.enterText(addInput, 'Brav');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Bravecto chó 10–20kg'));
      await tester.pumpAndSettle();

      expect(find.text('Chọn lô sẵn có'), findsOneWidget);
      expect(find.text('Lô BV2701'), findsOneWidget);
      await tester.tap(find.text('Lô BV2701'));
      await tester.pumpAndSettle();

      expect(repo.addUnexpectedCalls, hasLength(1));
      expect(repo.addUnexpectedCalls.single.lotId, kT7F7LotBV2701);
    });

    testWidgets('dropdown_opens_above', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7CountingSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      final addInput = find.byKey(const Key('count_unexpected_add_input'));
      await tester.tap(addInput);
      await tester.pumpAndSettle();
      await tester.enterText(addInput, 'Brav');
      await tester.pumpAndSettle();

      final inputRect = tester.getRect(addInput);
      final panelRect = tester.getRect(find.byType(InventoryDropdownPanel));
      expect(panelRect.bottom, lessThan(inputRect.top));
    });

    testWidgets('count_wide_submit_confirm', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final base = t7f7CountingSession();
      final allDone = StocktakeSession(
        id: base.id,
        code: base.code,
        scopeKind: base.scopeKind,
        scopeLabel: base.scopeLabel,
        counterName: base.counterName,
        reason: base.reason,
        status: base.status,
        openedAt: base.openedAt,
        lines: [
          for (final l in base.lines)
            StocktakeLine(
              lineId: l.lineId,
              productId: l.productId,
              productName: l.productName,
              productCode: l.productCode,
              lotId: l.lotId,
              lotCode: l.lotCode,
              expiryDate: l.expiryDate,
              isExpired: l.isExpired,
              uom: l.uom,
              isUnexpected: l.isUnexpected,
              draftQty: l.draftQty ?? 1,
              needsRecount: l.needsRecount,
            ),
        ],
      );
      final repo = T7F7StocktakeRepository(session: allDone);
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

      await tester.tap(find.text('Nộp kết quả đếm'));
      await tester.pumpAndSettle();

      expect(find.text('Nộp lần đếm đầu?'), findsOneWidget);
      await tester.tap(find.text('Nộp kết quả'));
      await tester.pumpAndSettle();

      expect(repo.submitFirstCalls, hasLength(1));
      expect(navId, kT7F6Session1Id);
      expect(navStatus, StocktakeStatus.recount);
      expect(navFinished, isTrue);
    });

    testWidgets('count_wide_cancel_reason_required', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7CountingSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Hủy phiên'));
      await tester.pumpAndSettle();

      expect(find.text('Hủy phiên kiểm kê?'), findsOneWidget);
      await tester.tap(find.widgetWithText(VButton, 'Hủy phiên'));
      await tester.pump();
      expect(repo.cancelCalls, isEmpty);

      await tester.enterText(find.byType(TextField).last, 'Mở nhầm phạm vi');
      await tester.pump();
      await tester.tap(find.widgetWithText(VButton, 'Hủy phiên'));
      await tester.pumpAndSettle();

      expect(repo.cancelCalls, hasLength(1));
      expect(repo.cancelCalls.single.reason, 'Mở nhầm phạm vi');
    });

    testWidgets('count_wide_submit_error_network', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final base = t7f7CountingSession();
      final allDone = StocktakeSession(
        id: base.id,
        code: base.code,
        scopeKind: base.scopeKind,
        scopeLabel: base.scopeLabel,
        counterName: base.counterName,
        reason: base.reason,
        status: base.status,
        openedAt: base.openedAt,
        lines: [
          for (final l in base.lines)
            StocktakeLine(
              lineId: l.lineId,
              productId: l.productId,
              productName: l.productName,
              productCode: l.productCode,
              lotId: l.lotId,
              lotCode: l.lotCode,
              expiryDate: l.expiryDate,
              isExpired: l.isExpired,
              uom: l.uom,
              isUnexpected: l.isUnexpected,
              draftQty: l.draftQty ?? 1,
              needsRecount: l.needsRecount,
            ),
        ],
      );
      final repo = T7F7StocktakeRepository(session: allDone)
        ..submitFirstError = const AppException(AppErrorCode.network);

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nộp kết quả đếm'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nộp kết quả'));
      await tester.pumpAndSettle();

      expect(
        find.text('Không nộp được kết quả. Vui lòng thử lại.'),
        findsOneWidget,
      );
    });

    testWidgets('count_wide_lock_lost_conflict', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final base = t7f7CountingSession();
      final allDone = StocktakeSession(
        id: base.id,
        code: base.code,
        scopeKind: base.scopeKind,
        scopeLabel: base.scopeLabel,
        counterName: base.counterName,
        reason: base.reason,
        status: base.status,
        openedAt: base.openedAt,
        lines: [
          for (final l in base.lines)
            StocktakeLine(
              lineId: l.lineId,
              productId: l.productId,
              productName: l.productName,
              productCode: l.productCode,
              lotId: l.lotId,
              lotCode: l.lotCode,
              expiryDate: l.expiryDate,
              isExpired: l.isExpired,
              uom: l.uom,
              isUnexpected: l.isUnexpected,
              draftQty: l.draftQty ?? 1,
              needsRecount: l.needsRecount,
            ),
        ],
      );
      final repo = T7F7StocktakeRepository(session: allDone)
        ..submitFirstError = const AppException('STOCKTAKE_STATE_CHANGED');

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      repo.session = t7f7CancelledSession();
      await tester.tap(find.text('Nộp kết quả đếm'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nộp kết quả'));
      await tester.pumpAndSettle();

      expect(find.text('Phiên không còn hiệu lực'), findsOneWidget);
      expect(find.text('Về kiểm kê'), findsOneWidget);
      expect(find.text('Hủy phiên'), findsNothing);
    });

    testWidgets('count_wide_loading_error', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository()
        ..getError = const AppException(AppErrorCode.network);

      await tester.pumpWidget(buildPage(repo));
      await tester.pump();
      expect(find.byType(StocktakeCountWide), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text('Không tải được phiên kiểm kê'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
    });

    testWidgets('slash_focuses_search', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7CountingSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      // Bỏ focus khỏi ô số trước khi bấm "/"
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.slash);
      await tester.pump();

      final searchField = tester.widget<TextField>(
        find.byKey(const Key('count_wide_search')),
      );
      expect(searchField.focusNode?.hasFocus, isTrue);
    });
  });

  group('StocktakeCountNarrow (390x844)', () {
    testWidgets('count_narrow_tools_fixed', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final repo = T7F7StocktakeRepository(session: t7f7CountingSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      expect(find.byType(StocktakeCountNarrow), findsOneWidget);
      expect(find.text('Đếm mù'), findsOneWidget);
      expect(find.text('KK-261201-01 · Toàn kho'), findsOneWidget);
      expect(find.text('3/10'), findsOneWidget);
      expect(find.byType(InventoryCompactSegmented<StocktakeCountFilter>), findsOneWidget);
      expect(find.text('Chưa đếm'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);

      // Thước + 3/10 nằm ngoài ListView (cố định)
      expect(
        find.descendant(of: find.byType(ListView), matching: find.text('3/10')),
        findsNothing,
      );
    });

    testWidgets('count_narrow_rows', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final repo = T7F7StocktakeRepository(session: t7f7CountingSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      // Chuyển sang Đã đếm để thấy Tylosin lô TY2408 · Hết hạn
      await tester.tap(find.text('Đã đếm'));
      await tester.pumpAndSettle();

      expect(find.text('Tylosin 20%'), findsOneWidget);
      expect(find.textContaining('Lô TY2408'), findsOneWidget);
      expect(find.textContaining('Hết hạn'), findsOneWidget);

      final qtySize = tester.getSize(
        find.byKey(const Key('count_qty_box_$kT7F7LineB')),
      );
      expect(qtySize, const Size(112, 44));
    });

    testWidgets('count_narrow_unexpected_badge_first', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final repo = T7F7StocktakeRepository(
        session: t7f7CountingSession(extraLines: [t7f7BravectoLine(draftQty: 2)]),
      );

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Đã đếm'));
      await tester.pumpAndSettle();

      expect(find.text('Hàng thực tế'), findsOneWidget);
      final xTop = tester.getTopLeft(
        find.byKey(const Key('count_qty_box_$kT7F7LineX')),
      );
      final aTop = tester.getTopLeft(
        find.byKey(const Key('count_qty_box_$kT7F7LineA')),
      );
      expect(xTop.dy, lessThan(aTop.dy));
    });

    testWidgets('count_narrow_all_counted_card', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final base = t7f7CountingSession();
      final allDone = StocktakeSession(
        id: base.id,
        code: base.code,
        scopeKind: base.scopeKind,
        scopeLabel: base.scopeLabel,
        counterName: base.counterName,
        reason: base.reason,
        status: base.status,
        openedAt: base.openedAt,
        lines: [
          for (final l in base.lines)
            StocktakeLine(
              lineId: l.lineId,
              productId: l.productId,
              productName: l.productName,
              productCode: l.productCode,
              lotId: l.lotId,
              lotCode: l.lotCode,
              expiryDate: l.expiryDate,
              isExpired: l.isExpired,
              uom: l.uom,
              isUnexpected: l.isUnexpected,
              draftQty: l.draftQty ?? 1,
              needsRecount: l.needsRecount,
            ),
        ],
      );
      final repo = T7F7StocktakeRepository(session: allDone);

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      expect(find.text('Đã đếm hết 10 mặt hàng'), findsOneWidget);
      expect(
        find.text('Kiểm lại ở "Đã đếm" rồi nộp kết quả.'),
        findsOneWidget,
      );
    });

    testWidgets('count_narrow_add_opens_sheet', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final repo = T7F7StocktakeRepository(session: t7f7CountingSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      final addBtn = find.byKey(const Key('count_narrow_add_unexpected'));
      await tester.scrollUntilVisible(
        addBtn,
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(addBtn);
      await tester.pumpAndSettle();

      expect(find.text('Thêm hàng thực tế'), findsWidgets);
      expect(find.text('Bravecto chó 10–20kg'), findsOneWidget);
    });

    testWidgets('more_menu_cancel', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final repo = T7F7StocktakeRepository(session: t7f7CountingSession());

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(InventoryMoreMenu));
      await tester.pumpAndSettle();

      expect(find.text('Hủy phiên'), findsOneWidget);
      await tester.tap(find.text('Hủy phiên'));
      await tester.pumpAndSettle();

      expect(find.text('Hủy phiên kiểm kê?'), findsOneWidget);
    });

    testWidgets('count_narrow_submit_error_banner', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final base = t7f7CountingSession();
      final allDone = StocktakeSession(
        id: base.id,
        code: base.code,
        scopeKind: base.scopeKind,
        scopeLabel: base.scopeLabel,
        counterName: base.counterName,
        reason: base.reason,
        status: base.status,
        openedAt: base.openedAt,
        lines: [
          for (final l in base.lines)
            StocktakeLine(
              lineId: l.lineId,
              productId: l.productId,
              productName: l.productName,
              productCode: l.productCode,
              lotId: l.lotId,
              lotCode: l.lotCode,
              expiryDate: l.expiryDate,
              isExpired: l.isExpired,
              uom: l.uom,
              isUnexpected: l.isUnexpected,
              draftQty: l.draftQty ?? 1,
              needsRecount: l.needsRecount,
            ),
        ],
      );
      final repo = T7F7StocktakeRepository(session: allDone)
        ..submitFirstError = const AppException(AppErrorCode.network);

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nộp kết quả đếm'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nộp kết quả'));
      await tester.pumpAndSettle();

      expect(
        find.text('Không nộp được kết quả. Vui lòng thử lại.'),
        findsOneWidget,
      );
    });

    testWidgets('count_narrow_lock_lost_no_back', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final base = t7f7CountingSession();
      final allDone = StocktakeSession(
        id: base.id,
        code: base.code,
        scopeKind: base.scopeKind,
        scopeLabel: base.scopeLabel,
        counterName: base.counterName,
        reason: base.reason,
        status: base.status,
        openedAt: base.openedAt,
        lines: [
          for (final l in base.lines)
            StocktakeLine(
              lineId: l.lineId,
              productId: l.productId,
              productName: l.productName,
              productCode: l.productCode,
              lotId: l.lotId,
              lotCode: l.lotCode,
              expiryDate: l.expiryDate,
              isExpired: l.isExpired,
              uom: l.uom,
              isUnexpected: l.isUnexpected,
              draftQty: l.draftQty ?? 1,
              needsRecount: l.needsRecount,
            ),
        ],
      );
      final repo = T7F7StocktakeRepository(session: allDone)
        ..submitFirstError = const AppException('STOCKTAKE_STATE_CHANGED');

      await tester.pumpWidget(buildPage(repo));
      await tester.pumpAndSettle();

      repo.session = t7f7CancelledSession();
      await tester.tap(find.text('Nộp kết quả đếm'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nộp kết quả'));
      await tester.pumpAndSettle();

      expect(find.text('Phiên không còn hiệu lực'), findsOneWidget);
      expect(find.byType(InventoryMoreMenu), findsNothing);
      expect(find.byTooltip('Quay lại'), findsNothing);
    });

    testWidgets('count_narrow_loading_no_subtitle', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final repo = _PendingCountRepo();

      await tester.pumpWidget(buildPage(repo));
      await tester.pump();

      expect(find.text('Đếm mù'), findsOneWidget);
      expect(find.text('KK-261201-01 · Toàn kho'), findsNothing);
    });
  });
}

class _PendingCountRepo extends T7F7StocktakeRepository {
  @override
  Future<StocktakeSession> get(String sessionId) =>
      Completer<StocktakeSession>().future;
}
