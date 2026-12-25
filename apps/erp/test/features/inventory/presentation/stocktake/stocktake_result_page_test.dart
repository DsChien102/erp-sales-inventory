import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_slip.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_result_dialog.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_result_narrow.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_result_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_test_surface.dart';
import '../../support/t7f6_samples.dart';
import '../../support/t7f7_samples.dart';

void main() {
  Widget buildDialogHost(
    T7F7StocktakeRepository repo, {
    bool finished = false,
    VoidCallback? onBackToList,
    VoidCallback? onViewStock,
  }) {
    return RepositoryProvider<StocktakeRepository>.value(
      key: ValueKey(repo),
      value: repo,
      child: MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: InventorySubrouteScope(
            isDialog: true,
            maxWidth: 960,
            child: Center(
              child: SizedBox(
                width: 960,
                child: Material(
                  color: VTheme.lightTheme.extension<VColorScheme>()!.surface,
                  borderRadius: BorderRadius.circular(16),
                  clipBehavior: Clip.antiAlias,
                  child: StocktakeResultPage(
                    sessionId: kT7F6Session1Id,
                    finished: finished,
                    onBackToList: onBackToList ?? () {},
                    onViewStock: onViewStock ?? () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildNarrowPage(
    T7F7StocktakeRepository repo, {
    VoidCallback? onBackToList,
    VoidCallback? onViewStock,
  }) {
    return RepositoryProvider<StocktakeRepository>.value(
      key: ValueKey(repo),
      value: repo,
      child: MaterialApp(
        theme: VTheme.lightTheme,
        home: InventorySubrouteScope(
          isDialog: false,
          maxWidth: 960,
          child: StocktakeResultPage(
            key: ValueKey(repo),
            sessionId: kT7F6Session1Id,
            finished: true,
            onBackToList: onBackToList ?? () {},
            onViewStock: onViewStock ?? () {},
          ),
        ),
      ),
    );
  }

  group('StocktakeResultDialog (1280x800)', () {
    testWidgets('result_dialog_no_code_no_blank_line', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(
        session: t7f7WithoutCodes(t7f7AdjustedSession()),
      );

      await tester.pumpWidget(buildDialogHost(repo));
      await tester.pumpAndSettle();

      expect(find.byType(StocktakeResultDialog), findsOneWidget);
      expect(
        find.byWidgetPredicate((w) => w is Text && w.data == ''),
        findsNothing,
      );
    });

    testWidgets('result_dialog_adjusted', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7AdjustedSession());

      await tester.pumpWidget(buildDialogHost(repo));
      await tester.pumpAndSettle();

      expect(find.byType(StocktakeResultDialog), findsOneWidget);
      expect(find.text('KK-261201-01'), findsWidgets);
      expect(find.text('Đã xong'), findsOneWidget);
      expect(
        find.text('Toàn kho · Kiểm kê định kỳ · ghi nhận 01/12/2026 10:15'),
        findsOneWidget,
      );
      expect(find.text('Biên bản kiểm kê'), findsOneWidget);
      expect(find.text('ĐIỀU CHỈNH VÀO TỒN KHO (2)'), findsOneWidget);
      expect(find.text('−195.500'), findsOneWidget);
      expect(find.text('−70.000'), findsOneWidget);
      expect(
        find.text('8 mặt hàng khớp sổ, không điều chỉnh.'),
        findsOneWidget,
      );
      expect(find.text('−265.500 đ'), findsOneWidget);

      expect(find.text('In biên bản'), findsOneWidget);
      expect(find.text('Xem tồn kho'), findsOneWidget);
      expect(find.widgetWithText(VButton, 'Đóng'), findsOneWidget);
    });

    testWidgets('result_dialog_matched_cancelled', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7MatchedSession());

      await tester.pumpWidget(buildDialogHost(repo));
      await tester.pumpAndSettle();

      expect(find.text('Kết quả thực tế khớp số sổ.'), findsOneWidget);
      expect(
        find.text('Không cần tạo điều chỉnh. 1 mặt hàng khớp.'),
        findsOneWidget,
      );
      expect(find.text('Xem tồn kho'), findsOneWidget);

      final cancelledRepo = T7F7StocktakeRepository(
        session: t7f7CancelledSession(),
      );
      await tester.pumpWidget(buildDialogHost(cancelledRepo));
      await tester.pumpAndSettle();

      expect(
        find.text('Phiên đã hủy, không tạo điều chỉnh.'),
        findsOneWidget,
      );
      expect(
        find.text('Toàn bộ lịch sử đếm (4/10 mặt hàng) được giữ.'),
        findsOneWidget,
      );
      expect(find.text('Xem tồn kho'), findsNothing);
    });

    testWidgets('result_toast_only_when_finished', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7F7StocktakeRepository(session: t7f7AdjustedSession());

      await tester.pumpWidget(buildDialogHost(repo, finished: false));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('inventory_top_toast_box')), findsNothing);

      final cancelledRepo = T7F7StocktakeRepository(
        session: t7f7CancelledSession(),
      );
      await tester.pumpWidget(buildDialogHost(cancelledRepo, finished: true));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('inventory_top_toast_box')), findsOneWidget);
      expect(
        find.text('Đã hủy phiên KK-261102-01 · không tạo điều chỉnh'),
        findsOneWidget,
      );
      final toast = tester.widget<VToast>(find.byType(VToast));
      expect(toast.type, VToastType.warning);
    });

    testWidgets('result_value_masked', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final base = t7f7AdjustedSession();
      final masked = StocktakeSession(
        id: base.id,
        code: base.code,
        scopeKind: base.scopeKind,
        scopeLabel: base.scopeLabel,
        counterName: base.counterName,
        reason: base.reason,
        status: base.status,
        resultKind: base.resultKind,
        openedAt: base.openedAt,
        firstSubmittedAt: base.firstSubmittedAt,
        completedAt: base.completedAt,
        completedByName: base.completedByName,
        adjustmentValueVnd: null,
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
              draftQty: l.draftQty,
              needsRecount: l.needsRecount,
              lossReason: l.lossReason,
              firstQty: l.firstQty,
              recountQty: l.recountQty,
              bookQty: l.bookQty,
              variance: l.variance,
              adjustQty: l.adjustQty,
              adjustValueVnd: null,
            ),
        ],
      );
      final repo = T7F7StocktakeRepository(session: masked);

      await tester.pumpWidget(buildDialogHost(repo));
      await tester.pumpAndSettle();

      expect(find.text('—'), findsNWidgets(3));
    });
  });

  group('StocktakeResultNarrow (390x844)', () {
    testWidgets('result_narrow_slip', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final repo = T7F7StocktakeRepository(session: t7f7AdjustedSession());

      await tester.pumpWidget(buildNarrowPage(repo));
      await tester.pumpAndSettle();

      expect(find.byType(StocktakeResultNarrow), findsOneWidget);
      expect(find.byType(InventorySlip), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const Key('inventory_slip_icon'))),
        const Size(44, 44),
      );
      expect(find.text('-265.500đ'), findsOneWidget);
      expect(
        find.text('2 dòng · Thiếu 2 · thừa 0 mặt hàng'),
        findsOneWidget,
      );
      expect(find.text('Tồn kho đã đổi'), findsOneWidget);
      expect(find.text('Lô TY2408'), findsOneWidget);
      expect(find.text('Về kiểm kê'), findsOneWidget);
      expect(find.text('Xem tồn kho'), findsOneWidget);

      final cancelledRepo = T7F7StocktakeRepository(
        session: t7f7CancelledSession(),
      );
      await tester.pumpWidget(buildNarrowPage(cancelledRepo));
      await tester.pumpAndSettle();

      expect(find.text('Đã hủy phiên'), findsOneWidget);
      expect(find.text('Về kiểm kê'), findsOneWidget);
      expect(find.text('Xem tồn kho'), findsNothing);
    });
  });

  testWidgets('result_actions_navigate', (tester) async {
    useInventoryTestSurface(const Size(1280, 800));
    var backed = 0;
    var viewedStock = 0;
    final repo = T7F7StocktakeRepository(session: t7f7AdjustedSession());

    await tester.pumpWidget(
      buildDialogHost(
        repo,
        onBackToList: () => backed++,
        onViewStock: () => viewedStock++,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Xem tồn kho'));
    expect(viewedStock, 1);
    await tester.tap(find.widgetWithText(VButton, 'Đóng'));
    expect(backed, 1);
  });
}
