import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_cubit.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_lines_page.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_inline_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/inventory_test_surface.dart';
import '../../support/t7f4_samples.dart';
import '../../support/t7f5_samples.dart';

void main() {
  Future<ReceiptDraftCubit> createSeededCubit({
    required String set,
    T7f5FakeGoodsReceiptRepository? receiptRepo,
    T7f5FakeSupplierProgramRepository? programRepo,
  }) async {
    final cubit = ReceiptDraftCubit(
      repository: receiptRepo ?? T7f5FakeGoodsReceiptRepository(),
      programs: programRepo ?? T7f5FakeSupplierProgramRepository(),
    );
    await seedT7f5Draft(cubit, set);
    return cubit;
  }

  Widget buildApp(
    ReceiptDraftCubit cubit, {
    String initialLocation = '/warehouse/receipts/new/lines',
  }) {
    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/warehouse/receipts',
          builder: (context, state) => const Scaffold(body: Text('TAB_RECEIPTS')),
        ),
        GoRoute(
          path: '/warehouse/stock/:id/suppliers',
          builder: (context, state) => Scaffold(
            body: Text('COMPARE_${state.pathParameters['id']}'),
          ),
        ),
        ShellRoute(
          builder: (context, state, child) => BlocProvider.value(
            value: cubit,
            child: child,
          ),
          routes: [
            GoRoute(
              path: '/warehouse/receipts/new',
              builder: (context, state) => const Scaffold(body: Text('HEADER_STEP')),
            ),
            GoRoute(
              path: '/warehouse/receipts/new/lines',
              builder: (context, state) => ReceiptLinesPage(
                onEditLine: (k) =>
                    context.push('/warehouse/receipts/new/lines/editor?key=$k'),
                onContinue: () => context.push('/warehouse/receipts/new/review'),
              ),
            ),
            GoRoute(
              path: '/warehouse/receipts/new/review',
              builder: (context, state) => const Scaffold(body: Text('REVIEW_STEP')),
            ),
          ],
        ),
      ],
    );
    return MaterialApp.router(
      theme: VTheme.lightTheme,
      routerConfig: router,
    );
  }

  /// Số ô trong ngăn sửa đang tô đỏ.
  int badFields(WidgetTester tester) => tester
      .widgetList<ReceiptInlineField>(find.byType(ReceiptInlineField))
      .where((f) => f.isBad)
      .length;

  Color? textColor(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text)).style?.color;

  group('ReceiptLinesPage Wide (1280)', () {
    testWidgets('lines_wide_several', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createSeededCubit(set: 'several');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      expect(find.text('Công ty TNHH Thú y An Việt'), findsOneWidget);
      expect(find.text('HĐ 0001523'), findsOneWidget);
      expect(find.text('01/12/2026'), findsOneWidget);
      expect(find.text('Kho chính'), findsOneWidget);

      expect(find.text('Nobivac DHPPi'), findsOneWidget);
      expect(find.textContaining('Tính vào Chiết khấu đạt mốc · An Việt 2026'), findsWidgets);
      expect(find.text('60 hộp'), findsOneWidget);
      expect(find.text('180.000'), findsOneWidget);
      expect(find.text('10.800.000'), findsOneWidget);
      expect(find.text('Không theo lô'), findsOneWidget);
      expect(find.textContaining('Thiếu hạn dùng'), findsWidgets);
      expect(find.text('13.848.000 đ'), findsWidgets);

      // Drawer open on Tylosin
      expect(find.text('Tylosin 20%'), findsNWidgets(2));
      expect(find.textContaining('theo lô, bắt buộc hạn dùng'), findsOneWidget);
      expect(find.text('So sánh NCC'), findsOneWidget);
      expect(find.text('Nhập hạn dùng như trên bao bì'), findsOneWidget);
      expect(find.text('Thêm lô khác'), findsOneWidget);
      expect(find.text('Nhà cung cấp chưa có ưu đãi cho sản phẩm này.'), findsOneWidget);
      expect(find.text('Xoá dòng'), findsOneWidget);
      expect(find.text('Nhập hạn dùng'), findsNothing); // đã báo dưới ô

      final saveBtn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Lưu dòng'),
      );
      expect(saveBtn.onPressed, isNull);

      expect(find.text('Còn 1 mặt hàng chưa xử lý'), findsOneWidget);
      final contBtn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Tiếp tục: Rà soát'),
      );
      expect(contBtn.onPressed, isNull);
      await cubit.close();
    });

    testWidgets('lines_wide_done_idle', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createSeededCubit(set: 'done');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      expect(find.text('Bấm một dòng để sửa'), findsOneWidget);
      final contBtn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Tiếp tục: Rà soát'),
      );
      expect(contBtn.onPressed, isNotNull);
      await cubit.close();
    });

    testWidgets('lines_wide_empty', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createSeededCubit(set: 'empty');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      expect(
        find.text('Chưa có mặt hàng nào. Tìm sản phẩm ở dưới để thêm.'),
        findsOneWidget,
      );
      expect(find.text('Thêm ít nhất một mặt hàng'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('lines_wide_new_line_not_red', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createSeededCubit(set: 'first');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      // Vừa chọn sản phẩm: chỉ nhắc, chưa ô nào đỏ; vẫn chưa lưu được.
      expect(badFields(tester), 0);
      expect(find.text('Phải nhỏ hơn SL nhận'), findsNothing);
      expect(find.text('Nhập mã lô'), findsOneWidget); // chỉ ở chân ngăn
      expect(textColor(tester, 'Nhập mã lô'), isNot(VColorScheme.light.danger));
      expect(
        tester.widget<VButton>(find.widgetWithText(VButton, 'Lưu dòng')).onPressed,
        isNull,
      );

      // Đóng dở rồi mở lại: lúc này mới báo đỏ mọi chỗ thiếu.
      final key = cubit.state.draft.lines.first.key;
      await tester.tap(find.byTooltip('Đóng'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('receipt_draft_row_$key')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Thiếu mã lô'), findsOneWidget);
      expect(find.textContaining('Thiếu hạn dùng'), findsOneWidget);
      expect(find.text('Nhập mã lô'), findsOneWidget); // chỉ dưới ô
      expect(badFields(tester), 4); // mã lô, hạn dùng, SL, đơn giá
      await cubit.close();
    });

    testWidgets('lines_wide_red_after_leaving_field', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = ReceiptDraftCubit(
        repository: T7f5FakeGoodsReceiptRepository(),
        programs: T7f5FakeSupplierProgramRepository(),
      );
      await cubit.load();
      cubit.selectSupplier(t7f5Suppliers[1]);
      final key = cubit.addProduct(kProdAmox, kUnitAmoxHop);
      cubit.selectLine(key);
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();
      final qty = find.byKey(Key('drawer_untracked_qty_$key'));
      final price = find.byKey(Key('drawer_price_$key'));
      final free = find.byKey(Key('drawer_free_$key'));
      expect(badFields(tester), 0);

      // Dấu * của ô bắt buộc màu đỏ, chữ nhãn thì không.
      final label = tester.widget<Text>(find.text('SL nhận *'));
      final star = (label.textSpan! as TextSpan).children!.single as TextSpan;
      expect(star.text, ' *');
      expect(star.style?.color, VColorScheme.light.danger);
      expect(label.style?.color, isNot(VColorScheme.light.danger));

      // Đi qua ô mà không gõ gì: không đỏ.
      await tester.showKeyboard(qty);
      await tester.showKeyboard(price);
      await tester.pumpAndSettle();
      expect(badFields(tester), 0);

      // Gõ rồi xoá trống, rời ô: chỉ ô đó đỏ.
      await tester.enterText(qty, '5');
      await tester.enterText(qty, '');
      await tester.pumpAndSettle();
      expect(badFields(tester), 0); // còn đang ở trong ô
      await tester.showKeyboard(price);
      await tester.pumpAndSettle();
      expect(badFields(tester), 1);
      // Ô số lượng không có câu báo riêng nên chân ngăn vẫn nhắc.
      expect(find.text('Nhập số lượng nhận.'), findsOneWidget);

      // SL tặng quá SL nhận: báo khi rời ô, sửa đúng thì hết ngay.
      await tester.enterText(qty, '10');
      await tester.enterText(free, '10');
      await tester.showKeyboard(price);
      await tester.pumpAndSettle();
      expect(find.text('Phải nhỏ hơn SL nhận'), findsOneWidget);
      await tester.enterText(free, '2');
      await tester.pumpAndSettle();
      expect(find.text('Phải nhỏ hơn SL nhận'), findsNothing);
      expect(badFields(tester), 0);

      await tester.pump(const Duration(milliseconds: 500));
      await cubit.close();
    });

    testWidgets('lines_wide_tap_row_selects', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createSeededCubit(set: 'several');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      final amoxKey = cubit.state.draft.lines[1].key;
      await tester.tap(find.byKey(Key('receipt_draft_row_$amoxKey')));
      await tester.pumpAndSettle();

      expect(cubit.state.selectedLineKey, amoxKey);
      expect(find.text('Chiết khấu đạt mốc · An Việt 2026'), findsOneWidget);
      expect(
        find.text('Số lượng nhập lần này được tính vào tiến độ chương trình; giá mua không đổi.'),
        findsOneWidget,
      );
      await cubit.close();
    });

    testWidgets('lines_wide_edit_live', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createSeededCubit(set: 'several');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(Key('drawer_lot_expiry_${cubit.state.draft.lines[2].lots.first.key}')),
        '31/10/2028',
      );
      await tester.pumpAndSettle();

      final saveBtn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Lưu dòng'),
      );
      expect(saveBtn.onPressed, isNotNull);

      await tester.tap(find.widgetWithText(VButton, 'Lưu dòng'));
      await tester.pumpAndSettle();
      expect(find.text('Bấm một dòng để sửa'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('lines_wide_expiry_digits_only', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createSeededCubit(set: 'several');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();
      String expiry() => cubit.state.draft.lines[2].lots.first.expiryText;
      final field = find.byKey(
        Key('drawer_lot_expiry_${cubit.state.draft.lines[2].lots.first.key}'),
      );

      await tester.enterText(field, 'abc');
      expect(expiry(), isEmpty);
      await tester.enterText(field, '30062027');
      expect(expiry(), '30/06/2027');
      await tester.enterText(field, '');
      await tester.enterText(field, '062027');
      expect(expiry(), '06/2027');
      await tester.pumpAndSettle();
      expect(
        tester.widget<VButton>(find.widgetWithText(VButton, 'Lưu dòng')).onPressed,
        isNotNull,
      );
      await cubit.close();
    });

    testWidgets('lines_wide_close_drawer', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createSeededCubit(set: 'several');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Đóng'));
      await tester.pumpAndSettle();
      expect(find.text('Bấm một dòng để sửa'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('lines_wide_untracked_tier', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createSeededCubit(set: 'editor_untracked');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      expect(find.textContaining('Giảm 3%'), findsOneWidget);
      expect(find.text('−342.000 đ'), findsOneWidget);
      expect(find.text('11.058.000 đ'), findsWidgets);
      expect(find.text('% giảm theo bậc'), findsOneWidget);
      expect(find.text('Giảm theo bậc Amox · Minh Dũng'), findsOneWidget);
      expect(find.text('Đang áp bậc từ 100: giảm 3%'), findsOneWidget);
      expect(find.text('Nhập thêm 180 hộp để được giảm 5%'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('lines_wide_lots_free', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createSeededCubit(set: 'editor_lots');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      expect(find.text('Lô 1'), findsOneWidget);
      expect(find.text('Lô 2'), findsOneWidget);
      expect(find.text('Trong đó hàng tặng'), findsOneWidget);
      expect(find.text('Không tính tiền. Không có thì bỏ trống.'), findsOneWidget);
      expect(find.text('Xoá lô'), findsNWidgets(2));
      expect(find.text('gồm 2 tặng'), findsOneWidget);

      await tester.tap(find.text('Xoá lô').last);
      await tester.pumpAndSettle();
      expect(find.text('Lô 1'), findsNothing);
      await cubit.close();
    });

    testWidgets('lines_wide_auto_filled_offer', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final programs = T7f5FakeSupplierProgramRepository()
        ..setHint(kSupMd, kProdAmox, t7f5HintPnBxgy); // mua 10 tặng 1
      final cubit = ReceiptDraftCubit(
        repository: T7f5FakeGoodsReceiptRepository(),
        programs: programs,
      );
      await cubit.load();
      cubit.selectSupplier(t7f5Suppliers[1]);
      final key = cubit.addProduct(kProdAmox, kUnitAmoxHop);
      cubit.selectLine(key);
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();
      final qty = find.byKey(Key('drawer_untracked_qty_$key'));
      final free = find.byKey(Key('drawer_free_$key'));
      String text(Finder f) => tester.widget<TextField>(f).controller!.text;
      Future<void> enter(Finder f, String v) async {
        await tester.enterText(f, v);
        await tester.pump(const Duration(milliseconds: 500)); // chờ lấy ưu đãi
        await tester.pumpAndSettle();
      }

      // Số 0 chỉ là gợi ý mờ.
      expect(text(free), isEmpty);
      expect(tester.widget<TextField>(free).decoration!.hintText, '0');

      await enter(qty, '10');
      expect(text(free), isEmpty);
      await enter(qty, '11');
      expect(text(free), '1');

      // Đã tự sửa thì app không ghi đè nữa.
      await enter(free, '2');
      await enter(qty, '33');
      expect(text(free), '2');
      await cubit.close();
    });

    testWidgets('lines_wide_tier_follows_offer', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final programs = T7f5FakeSupplierProgramRepository();
      final cubit = await createSeededCubit(
        set: 'editor_untracked',
        programRepo: programs,
      );
      final key = cubit.state.draft.lines.first.key;
      cubit.updateLine(key, (l) => l.copyWith(unitPriceVnd: 9500));
      await tester.pumpWidget(buildApp(cubit));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      final tier = find.byKey(Key('drawer_tier_$key'));
      String text() => tester.widget<TextField>(tier).controller!.text;
      expect(text(), '3');

      programs.setHint(
        kSupMd,
        kProdAmox,
        const ProgramHint(
          programId: kProgMdTier,
          programName: 'Giảm theo bậc Amox · Minh Dũng',
          kind: ProgramKind.tierDiscount,
          tier: (minQty: 300, percent: 5, discountVnd: 1425000),
        ),
      );
      await tester.enterText(find.byKey(Key('drawer_untracked_qty_$key')), '300');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(text(), '5');

      // Gõ số lẻ kiểu Việt Nam.
      await tester.enterText(tier, '2,5');
      await tester.pumpAndSettle();
      expect(cubit.state.draft.lines.first.tierPercent, 2.5);
      await cubit.close();
    });

    testWidgets('lines_wide_free_error', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createSeededCubit(set: 'editor_free_error');
      cubit.openLines(); // vào lại bước 2 với dòng còn sai
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      expect(find.text('Phải nhỏ hơn SL nhận'), findsOneWidget);
      final saveBtn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Lưu dòng'),
      );
      expect(saveBtn.onPressed, isNull);
      await cubit.close();
    });

    testWidgets('lines_wide_offer_loading', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final completer = Completer<List<ProgramHint?>>();
      final programRepo = T7f5FakeSupplierProgramRepository();
      final cubit = await createSeededCubit(
        set: 'several',
        programRepo: programRepo,
      );
      programRepo.hintsCompleter = completer;
      unawaited(cubit.refreshAllHints());
      await tester.pumpWidget(buildApp(cubit));
      await tester.pump();

      expect(find.byType(VSkeleton), findsWidgets);
      completer.complete([null, null, null]);
      await tester.pumpAndSettle();
      await cubit.close();
    });

    testWidgets('lines_wide_dropdown', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createSeededCubit(set: 'several');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('add_product_search')), 'SP-');
      await tester.pumpAndSettle();

      expect(find.text('Đã có trong phiếu · thêm lô'), findsNWidgets(2));
      expect(find.text('Đã có trong phiếu'), findsOneWidget); // Amox untracked

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(cubit.state.draft.lines[0].lots.length, 3);
      expect(cubit.state.selectedLineKey, cubit.state.draft.lines[0].key);
      await cubit.close();
    });

    testWidgets('lines_wide_dropdown_new_product', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createSeededCubit(set: 'several');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('add_product_search')), 'Frontline');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Frontline Plus chó 10–20kg'));
      await tester.pumpAndSettle();

      expect(cubit.state.draft.lines.length, 4);
      expect(cubit.state.selectedLineKey, cubit.state.draft.lines.last.key);
      await cubit.close();
    });

    testWidgets('lines_wide_dropdown_keys', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createSeededCubit(set: 'several');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('add_product_search')), 'SP-');
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      // 3rd item = Tylosin
      expect(cubit.state.draft.lines[2].lots.length, 2);

      await tester.enterText(find.byKey(const Key('add_product_search')), 'SP-');
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Đã có trong phiếu · thêm lô'), findsNothing);
      await cubit.close();
    });

    testWidgets('lines_wide_slash_focus', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createSeededCubit(set: 'several');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.slash);
      await tester.pump();
      final addField = tester.widget<TextField>(
        find.byKey(const Key('add_product_search')),
      );
      expect(addField.focusNode?.hasFocus, isTrue);

      // When focused in expiry field, '/' goes into expiry, not add_product_search
      final expFinder = find.byKey(
        Key('drawer_lot_expiry_${cubit.state.draft.lines[2].lots.first.key}'),
      );
      await tester.tap(expFinder);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.slash);
      await tester.pump();
      expect(addField.focusNode?.hasFocus, isFalse);
      await cubit.close();
    });

    testWidgets('lines_wide_unit_chips', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7f5FakeGoodsReceiptRepository(
        options: t7f5FormOptions(products: [t7f5NobivacWithCrate, t7f5Amox]),
      );
      final cubit = ReceiptDraftCubit(
        repository: repo,
        programs: T7f5FakeSupplierProgramRepository(),
      );
      await cubit.load();
      cubit.selectSupplier(t7f5Suppliers[0]);
      final k = cubit.addProduct(kProdNobivac, kUnitNobivacHop);
      cubit.updateLine(
        k,
        (l) => l.copyWith(
          unitPriceVnd: 180000,
          lots: [l.lots.first.copyWith(code: 'L1', expiryText: '28/02/2028', quantity: 10)],
        ),
      );
      cubit.selectLine(k);

      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      expect(find.text('đơn vị cơ sở'), findsOneWidget);
      expect(find.text('= 20 hộp'), findsOneWidget);

      await tester.tap(find.text('= 20 hộp'));
      await tester.pumpAndSettle();

      expect(find.text('Đơn giá / thùng *'), findsOneWidget);
      expect(cubit.state.draft.lines.first.unitPriceVnd, 0);
      await cubit.close();
    });

    testWidgets('lines_wide_delete_line', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createSeededCubit(set: 'several');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Xoá dòng'));
      await tester.pumpAndSettle();

      expect(cubit.state.draft.lines.length, 2);
      expect(find.text('Bấm một dòng để sửa'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('lines_wide_continue', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createSeededCubit(set: 'done');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VButton, 'Tiếp tục: Rà soát'));
      await tester.pumpAndSettle();
      expect(find.text('REVIEW_STEP'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('lines_wide_back', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createSeededCubit(set: 'done');
      await tester.pumpWidget(buildApp(cubit, initialLocation: '/warehouse/receipts/new'));
      await tester.pumpAndSettle();
      // Push to lines
      final ctx = tester.element(find.text('HEADER_STEP'));
      GoRouter.of(ctx).push('/warehouse/receipts/new/lines');
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VButton, 'Quay lại'));
      await tester.pumpAndSettle();
      expect(find.text('HEADER_STEP'), findsOneWidget);
      expect(cubit.state.draft.supplier?.id, kSupAv);
      await cubit.close();
    });

    testWidgets('lines_wide_1024', (tester) async {
      useInventoryTestSurface(const Size(1024, 768));
      final cubit = await createSeededCubit(set: 'several');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      expect(find.text('Tylosin 20%'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
      await cubit.close();
    });
  });

  group('ReceiptLinesPage Narrow (390)', () {
    testWidgets('lines_narrow_several', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await createSeededCubit(set: 'several');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      expect(find.text('Nhận hàng'), findsOneWidget);
      expect(
        find.text('Công ty TNHH Thú y An Việt · HĐ 0001523'),
        findsOneWidget,
      );
      expect(find.text('Hàng nhận'), findsOneWidget);
      expect(find.text('Thêm sản phẩm: tên, mã, mã vạch'), findsOneWidget);
      expect(find.text('3 mặt hàng'), findsOneWidget);
      expect(find.text('1 cần bổ sung'), findsOneWidget);
      expect(
        find.text('2 lô · 60 hộp · Tính vào Chiết khấu đạt mốc · An Việt 2026'),
        findsOneWidget,
      );
      expect(find.text('10.800.000 đ'), findsOneWidget);
      expect(find.text('1 lô · 12 lọ'), findsOneWidget);
      expect(find.text('Nhập hạn dùng'), findsOneWidget);
      expect(find.text('Còn 1 mặt hàng chưa xử lý'), findsOneWidget);
      expect(find.text('Giá mua'), findsOneWidget);
      expect(find.text('13.848.000 đ'), findsOneWidget);

      final btn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Tiếp tục'),
      );
      expect(btn.onPressed, isNull);
      await cubit.close();
    });

    testWidgets('lines_narrow_done', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await createSeededCubit(set: 'done');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      expect(find.text('Đủ thông tin'), findsOneWidget);
      final btn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Tiếp tục'),
      );
      expect(btn.onPressed, isNotNull);
      await cubit.close();
    });

    testWidgets('lines_narrow_empty', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await createSeededCubit(set: 'empty');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      expect(find.text('Chưa có mặt hàng nào'), findsOneWidget);
      expect(find.text('Tìm sản phẩm ở trên để thêm.'), findsOneWidget);
      expect(find.text('Thêm ít nhất một mặt hàng'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('lines_narrow_first', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await createSeededCubit(set: 'first');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      expect(find.text('—'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('product_sheet_lists_and_filters', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await createSeededCubit(set: 'empty');
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Thêm sản phẩm: tên, mã, mã vạch'));
      await tester.pumpAndSettle();

      expect(find.text('Chọn sản phẩm'), findsOneWidget);
      expect(find.text('SP-000184 · hộp, lọ'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('product_sheet_search')),
        'amox',
      );
      await tester.pumpAndSettle();
      expect(find.text('Amox 500'), findsOneWidget);
      expect(find.text('Nobivac DHPPi'), findsNothing);
      await cubit.close();
    });

    testWidgets('product_sheet_unit_sheet', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final repo = T7f5FakeGoodsReceiptRepository(
        options: t7f5FormOptions(products: [t7f5NobivacWithCrate, t7f5Tylosin]),
      );
      final cubit = await createSeededCubit(set: 'empty', receiptRepo: repo);
      final router = GoRouter(
        initialLocation: '/warehouse/receipts/new/lines',
        routes: [
          ShellRoute(
            builder: (context, state, child) =>
                BlocProvider.value(value: cubit, child: child),
            routes: [
              GoRoute(
                path: '/warehouse/receipts/new/lines',
                builder: (context, state) => ReceiptLinesPage(
                  onEditLine: (k) => context.push(
                    '/warehouse/receipts/new/lines/editor?key=$k',
                  ),
                  onContinue: () {},
                ),
              ),
              GoRoute(
                path: '/warehouse/receipts/new/lines/editor',
                builder: (context, state) => Scaffold(
                  body: Text('EDITOR_${state.uri.queryParameters['key']}'),
                ),
              ),
            ],
          ),
        ],
      );
      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Thêm sản phẩm: tên, mã, mã vạch'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nobivac DHPPi'));
      await tester.pumpAndSettle();

      expect(find.text('Chọn đơn vị nhập'), findsOneWidget);
      expect(find.text('Đơn vị cơ sở'), findsOneWidget);
      expect(find.text('Hệ số: 20'), findsOneWidget);

      await tester.tap(find.text('thùng'));
      await tester.pumpAndSettle();
      expect(
        find.text('EDITOR_${cubit.state.draft.lines.first.key}'),
        findsOneWidget,
      );
      await cubit.close();
    });

    testWidgets('product_sheet_single_unit_direct', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await createSeededCubit(set: 'empty');
      final router = GoRouter(
        initialLocation: '/warehouse/receipts/new/lines',
        routes: [
          ShellRoute(
            builder: (context, state, child) =>
                BlocProvider.value(value: cubit, child: child),
            routes: [
              GoRoute(
                path: '/warehouse/receipts/new/lines',
                builder: (context, state) => ReceiptLinesPage(
                  onEditLine: (k) => context.push(
                    '/warehouse/receipts/new/lines/editor?key=$k',
                  ),
                  onContinue: () {},
                ),
              ),
              GoRoute(
                path: '/warehouse/receipts/new/lines/editor',
                builder: (context, state) => Scaffold(
                  body: Text('EDITOR_${state.uri.queryParameters['key']}'),
                ),
              ),
            ],
          ),
        ],
      );
      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Thêm sản phẩm: tên, mã, mã vạch'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tylosin 20%'));
      await tester.pumpAndSettle();

      expect(find.text('Chọn đơn vị nhập'), findsNothing);
      expect(
        find.text('EDITOR_${cubit.state.draft.lines.first.key}'),
        findsOneWidget,
      );
      await cubit.close();
    });
  });
}
