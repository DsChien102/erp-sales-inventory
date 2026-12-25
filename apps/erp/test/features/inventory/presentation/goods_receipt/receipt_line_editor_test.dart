import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_cubit.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_line_editor_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/inventory_test_surface.dart';
import '../../support/t7f4_samples.dart';
import '../../support/t7f5_samples.dart';

void main() {
  Widget buildApp(
    ReceiptDraftCubit cubit, {
    required String lineKey,
  }) {
    final router = GoRouter(
      initialLocation: '/warehouse/receipts/new/lines',
      routes: [
        GoRoute(
          path: '/warehouse/stock/:id/suppliers',
          builder: (context, state) => Scaffold(
            body: Text('COMPARE_${state.pathParameters['id']}'),
          ),
        ),
        ShellRoute(
          builder: (context, state, child) =>
              BlocProvider.value(value: cubit, child: child),
          routes: [
            GoRoute(
              path: '/warehouse/receipts/new',
              builder: (context, state) => const Scaffold(body: Text('HEADER')),
            ),
            GoRoute(
              path: '/warehouse/receipts/new/lines',
              builder: (context, state) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => context.push(
                      '/warehouse/receipts/new/lines/editor?key=$lineKey',
                    ),
                    child: const Text('OPEN_EDITOR'),
                  ),
                ),
              ),
            ),
            GoRoute(
              path: '/warehouse/receipts/new/lines/editor',
              builder: (context, state) => ReceiptLineEditorPage(
                lineKey: state.uri.queryParameters['key'] ?? '',
                onDone: () => context.pop(),
              ),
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

  Future<ReceiptDraftCubit> seed(
    String set, {
    T7f5FakeSupplierProgramRepository? programRepo,
  }) async {
    final cubit = ReceiptDraftCubit(
      repository: T7f5FakeGoodsReceiptRepository(),
      programs: programRepo ?? T7f5FakeSupplierProgramRepository(),
    );
    await seedT7f5Draft(cubit, set);
    return cubit;
  }

  group('ReceiptLineEditorPage (390 & 1280 redirect)', () {
    testWidgets('editor_narrow_lots', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await seed('editor_lots');
      final key = cubit.state.draft.lines.first.key;
      await tester.pumpWidget(buildApp(cubit, lineKey: key));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OPEN_EDITOR'));
      await tester.pumpAndSettle();

      expect(find.text('Frontline Plus chó 10–20kg'), findsOneWidget);
      expect(find.text('SP-000203 · tuýp'), findsOneWidget);
      expect(find.text('So sánh giá nhà cung cấp'), findsOneWidget);
      expect(find.text('Lô thực nhận'), findsOneWidget);
      expect(find.text('2 lô'), findsOneWidget);
      expect(find.text('Lô 1'), findsOneWidget);
      expect(find.byTooltip('Xoá lô'), findsNWidgets(2));
      expect(find.text('+ Ngày sản xuất'), findsNWidgets(2));
      expect(find.text('+ Thêm lô khác'), findsOneWidget);
      expect(find.text('Giá & ưu đãi'), findsOneWidget);
      expect(find.text('Giá mua / tuýp *'), findsOneWidget);
      expect(find.text('Trong đó hàng tặng'), findsOneWidget);
      expect(find.text('Mua 10 tặng 1 Frontline · Phương Nam'), findsOneWidget);
      expect(find.text('Tặng 2 tuýp (mua 10 tặng 1)'), findsOneWidget);
      expect(find.text('Tổng nhận'), findsOneWidget);
      expect(find.text('22 tuýp'), findsOneWidget);
      expect(find.text('Thành tiền'), findsOneWidget);
      expect(find.text('2.500.000 đ'), findsOneWidget);
      expect(find.text('Xoá khỏi lần nhận'), findsOneWidget);
      expect(find.widgetWithText(VButton, 'Xong'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('editor_narrow_untracked_tier', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await seed('editor_untracked');
      final key = cubit.state.draft.lines.first.key;
      await tester.pumpWidget(buildApp(cubit, lineKey: key));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OPEN_EDITOR'));
      await tester.pumpAndSettle();

      expect(find.text('Số lượng'), findsOneWidget);
      expect(find.text('Số lượng nhận *'), findsOneWidget);
      expect(find.text('% giảm theo bậc'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('editor_narrow_auto_filled_free', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final programs = T7f5FakeSupplierProgramRepository()
        ..setHint(kSupMd, kProdAmox, t7f5HintPnBxgy); // mua 10 tặng 1
      final cubit = ReceiptDraftCubit(
        repository: T7f5FakeGoodsReceiptRepository(),
        programs: programs,
      );
      await cubit.load();
      cubit.selectSupplier(t7f5Suppliers[1]);
      final key = cubit.addProduct(kProdAmox, kUnitAmoxHop);
      await tester.pumpWidget(buildApp(cubit, lineKey: key));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OPEN_EDITOR'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextField); // SL nhận, giá mua, hàng tặng
      TextField free() => tester.widget<TextField>(fields.at(2));
      expect(free().controller!.text, isEmpty);
      expect(free().decoration!.hintText, '0');

      await tester.enterText(fields.first, '11');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(free().controller!.text, '1');
      await cubit.close();
    });

    testWidgets('editor_narrow_expiry_digits_only', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await seed('editor_incomplete');
      final key = cubit.state.draft.lines.first.key;
      await tester.pumpWidget(buildApp(cubit, lineKey: key));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OPEN_EDITOR'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+ Ngày sản xuất'));
      await tester.pumpAndSettle();

      final dates = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.hintText == 'dd/mm/yyyy',
      );
      expect(dates, findsNWidgets(2)); // hạn dùng, ngày sản xuất
      await tester.enterText(dates.at(0), '30a062027');
      await tester.enterText(dates.at(1), '062025');
      final lot = cubit.state.draft.lines.first.lots.first;
      expect(lot.expiryText, '30/06/2027');
      expect(lot.manufactureText, '06/2025');
      await cubit.close();
    });

    testWidgets('editor_narrow_free_error', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await seed('editor_free_error');
      final key = cubit.state.draft.lines.first.key;
      await tester.pumpWidget(buildApp(cubit, lineKey: key));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OPEN_EDITOR'));
      await tester.pumpAndSettle();

      expect(
        find.text('Hàng tặng phải nhỏ hơn số lượng nhận'),
        findsWidgets,
      );
      final btn = tester.widget<VButton>(find.widgetWithText(VButton, 'Xong'));
      expect(btn.onPressed, isNull);
      await cubit.close();
    });

    testWidgets('editor_narrow_incomplete', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await seed('editor_incomplete');
      final key = cubit.state.draft.lines.first.key;
      await tester.pumpWidget(buildApp(cubit, lineKey: key));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OPEN_EDITOR'));
      await tester.pumpAndSettle();

      expect(find.text('Nhập mã lô'), findsOneWidget);
      final btn = tester.widget<VButton>(find.widgetWithText(VButton, 'Xong'));
      expect(btn.onPressed, isNull);
      await cubit.close();
    });

    testWidgets('editor_narrow_offer_loading', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final completer = Completer<List<ProgramHint?>>();
      final prog = T7f5FakeSupplierProgramRepository();
      final cubit = await seed('editor_lots', programRepo: prog);
      prog.hintsCompleter = completer;
      unawaited(cubit.refreshAllHints());
      final key = cubit.state.draft.lines.first.key;
      await tester.pumpWidget(buildApp(cubit, lineKey: key));
      await tester.pump();
      await tester.tap(find.text('OPEN_EDITOR'));
      await tester.pump();
      await tester.pump();

      expect(find.byType(VSkeleton), findsOneWidget);
      completer.complete([null]);
      await tester.pumpAndSettle();
      await cubit.close();
    });

    testWidgets('editor_narrow_mfg_link', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await seed('editor_lots');
      final key = cubit.state.draft.lines.first.key;
      await tester.pumpWidget(buildApp(cubit, lineKey: key));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OPEN_EDITOR'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('+ Ngày sản xuất').first);
      await tester.pumpAndSettle();
      expect(find.text('Ngày sản xuất'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('editor_narrow_add_remove_lot', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await seed('editor_lots');
      final key = cubit.state.draft.lines.first.key;
      await tester.pumpWidget(buildApp(cubit, lineKey: key));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OPEN_EDITOR'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('+ Thêm lô khác'));
      await tester.tap(find.text('+ Thêm lô khác'));
      await tester.pumpAndSettle();
      expect(cubit.state.draft.lines.first.lots.length, 3);

      await tester.tap(find.byTooltip('Xoá lô').last);
      await tester.pumpAndSettle();
      expect(cubit.state.draft.lines.first.lots.length, 2);
      await cubit.close();
    });

    testWidgets('editor_narrow_delete_pops', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await seed('editor_lots');
      final key = cubit.state.draft.lines.first.key;
      await tester.pumpWidget(buildApp(cubit, lineKey: key));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OPEN_EDITOR'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Xoá khỏi lần nhận'));
      await tester.tap(find.text('Xoá khỏi lần nhận'));
      await tester.pumpAndSettle();

      expect(cubit.state.draft.lines, isEmpty);
      expect(find.text('OPEN_EDITOR'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('editor_narrow_done_pops', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await seed('editor_lots');
      final key = cubit.state.draft.lines.first.key;
      await tester.pumpWidget(buildApp(cubit, lineKey: key));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OPEN_EDITOR'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VButton, 'Xong'));
      await tester.pumpAndSettle();
      expect(find.text('OPEN_EDITOR'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('editor_missing_key_pops', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await seed('editor_lots');
      await tester.pumpWidget(buildApp(cubit, lineKey: 'non_existent'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OPEN_EDITOR'));
      await tester.pumpAndSettle();

      expect(find.text('OPEN_EDITOR'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('editor_wide_redirects_lines', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await seed('several');
      final tylKey = cubit.state.draft.lines[2].key;
      final router = GoRouter(
        initialLocation: '/warehouse/receipts/new/lines/editor?key=$tylKey',
        routes: [
          ShellRoute(
            builder: (context, state, child) =>
                BlocProvider.value(value: cubit, child: child),
            routes: [
              GoRoute(
                path: '/warehouse/receipts/new',
                builder: (context, state) => const Scaffold(body: Text('HEADER')),
              ),
              GoRoute(
                path: '/warehouse/receipts/new/lines',
                builder: (context, state) => const Scaffold(body: Text('LINES_WIDE')),
              ),
              GoRoute(
                path: '/warehouse/receipts/new/lines/editor',
                builder: (context, state) => ReceiptLineEditorPage(
                  lineKey: state.uri.queryParameters['key'] ?? '',
                  onDone: () {},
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

      expect(find.text('LINES_WIDE'), findsOneWidget);
      expect(cubit.state.selectedLineKey, tylKey);
      await cubit.close();
    });
  });
}
