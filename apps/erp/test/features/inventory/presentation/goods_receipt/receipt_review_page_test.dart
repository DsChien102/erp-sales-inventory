import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_cubit.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_review_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/inventory_test_surface.dart';
import '../../support/t7f4_samples.dart';
import '../../support/t7f5_samples.dart';

void main() {
  Future<ReceiptDraftCubit> createDoneCubit({
    T7f5FakeGoodsReceiptRepository? receiptRepo,
    T7f5FakeSupplierProgramRepository? programRepo,
    String set = 'done',
    int freight = 300000,
    int discount = 150000,
  }) async {
    final cubit = ReceiptDraftCubit(
      repository: receiptRepo ?? T7f5FakeGoodsReceiptRepository(),
      programs: programRepo ?? T7f5FakeSupplierProgramRepository(),
    );
    await seedT7f5Draft(cubit, set);
    cubit.setFreightVnd(freight);
    cubit.setDiscountVnd(discount);
    await cubit.prepareReview();
    return cubit;
  }

  Widget buildApp(ReceiptDraftCubit cubit) {
    final router = GoRouter(
      initialLocation: '/warehouse/receipts/new/review',
      routes: [
        GoRoute(
          path: '/warehouse/receipts',
          builder: (context, state) => const Scaffold(body: Text('TAB')),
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
              builder: (context, state) => const Scaffold(body: Text('LINES')),
            ),
            GoRoute(
              path: '/warehouse/receipts/new/review',
              builder: (context, state) => ReceiptReviewPage(
                onSuccess: (r) => context.go('/result/${r.receiptId}'),
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/result/:id',
          builder: (context, state) => Scaffold(
            body: Text('RESULT_${state.pathParameters['id']}'),
          ),
        ),
      ],
    );
    return MaterialApp.router(
      theme: VTheme.lightTheme,
      routerConfig: router,
    );
  }

  group('ReceiptReviewPage Wide (1280)', () {
    testWidgets('review_wide_default', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createDoneCubit();
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      expect(find.text('3 mặt hàng · 3 lô'), findsOneWidget);
      expect(find.text('Sửa hàng thực nhận'), findsOneWidget);
      expect(find.text('60 hộp'), findsOneWidget);
      expect(find.text('10.800.000'), findsOneWidget);
      expect(find.text('+233.970'), findsOneWidget);
      expect(find.text('−116.986'), findsOneWidget);
      expect(find.text('10.916.984'), findsOneWidget);
      expect(find.text('181.950'), findsOneWidget);
      expect(find.text('/ hộp'), findsAtLeastNWidgets(1));
      expect(find.textContaining('DH2602'), findsOneWidget);
      expect(find.text('Không theo lô'), findsOneWidget);
      expect(
        find.text('Chi phí và chiết khấu chia cho từng dòng theo tỷ lệ giá mua.'),
        findsOneWidget,
      );
      expect(find.text('Giá mua (sau ưu đãi)'), findsOneWidget);
      expect(find.text('13.848.000 đ'), findsOneWidget);
      expect(find.text('13.998.000 đ'), findsOneWidget);
      expect(
        find.text('Ghi nhận xong: tăng tồn kho và cập nhật giá vốn theo giá gốc.'),
        findsOneWidget,
      );
      expect(find.widgetWithText(VButton, 'Quay lại'), findsOneWidget);
      expect(find.widgetWithText(VButton, 'Ghi nhận'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('review_wide_edit_freight_live', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createDoneCubit();
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('receipt_freight_cost')),
        '0',
      );
      await tester.pumpAndSettle();

      expect(find.text('13.698.000 đ'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('review_wide_discount_too_large', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createDoneCubit(discount: 99000000);
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      expect(
        find.text('Chiết khấu không được lớn hơn tổng giá mua và chi phí'),
        findsOneWidget,
      );
      expect(find.text('—'), findsAtLeastNWidgets(3));
      expect(
        find.text('Ghi nhận xong: tăng tồn kho và cập nhật giá vốn theo giá gốc.'),
        findsNothing,
      );
      final btn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Ghi nhận'),
      );
      expect(btn.onPressed, isNull);
      await cubit.close();
    });

    testWidgets('review_wide_attention', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final prog = T7f5FakeSupplierProgramRepository();
      final cubit = await createDoneCubit(programRepo: prog);
      prog.setHint(
        kSupAv,
        kProdNobivac,
        const ProgramHint(
          programId: 'new-rebate',
          programName: 'Chiết khấu mới',
          kind: ProgramKind.volumeRebate,
          rebate: (progress: 0, target: 100, wouldReach: false),
        ),
      );
      await cubit.prepareReview();
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      expect(find.text('Ưu đãi đã cập nhật'), findsOneWidget);
      expect(
        find.text(
          'Nobivac DHPPi giờ được tính vào "Chiết khấu mới" (không đổi giá mua).',
        ),
        findsOneWidget,
      );
      await cubit.close();
    });

    testWidgets('review_wide_network_error_retry', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7f5FakeGoodsReceiptRepository(
        recordError: const AppException('NETWORK_ERROR', serverMessage: 'offline'),
      );
      final cubit = await createDoneCubit(receiptRepo: repo);
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VButton, 'Ghi nhận'));
      await tester.pumpAndSettle();

      expect(find.text('Chưa ghi nhận được do mất kết nối.'), findsOneWidget);
      final firstKey = repo.lastIdempotencyKey;
      expect(firstKey, isNotNull);

      repo.recordError = null;
      await tester.tap(find.widgetWithText(VButton, 'Thử lại'));
      await tester.pumpAndSettle();

      expect(repo.recordCallCount, 2);
      expect(repo.lastIdempotencyKey, firstKey);
      await cubit.close();
    });

    testWidgets('review_wide_submitting', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final completer = Completer<RecordReceiptResult>();
      final repo = T7f5FakeGoodsReceiptRepository(recordPending: completer);
      final cubit = await createDoneCubit(receiptRepo: repo);
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VButton, 'Ghi nhận'));
      await tester.pump();

      final backBtn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Quay lại'),
      );
      expect(backBtn.onPressed, isNull);

      final submitBtn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Ghi nhận'),
      );
      expect(submitBtn.isLoading, isTrue);

      completer.complete(repo.recordResult);
      await tester.pumpAndSettle();
      await cubit.close();
    });

    testWidgets('review_wide_edit_lines_link', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createDoneCubit();
      final router = GoRouter(
        initialLocation: '/warehouse/receipts/new/lines',
        routes: [
          ShellRoute(
            builder: (context, state, child) =>
                BlocProvider.value(value: cubit, child: child),
            routes: [
              GoRoute(
                path: '/warehouse/receipts/new/lines',
                builder: (context, state) => Scaffold(
                  body: TextButton(
                    onPressed: () =>
                        context.push('/warehouse/receipts/new/review'),
                    child: const Text('GO_REVIEW'),
                  ),
                ),
              ),
              GoRoute(
                path: '/warehouse/receipts/new/review',
                builder: (context, state) => ReceiptReviewPage(
                  onSuccess: (_) {},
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
      await tester.tap(find.text('GO_REVIEW'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sửa hàng thực nhận'));
      await tester.pumpAndSettle();
      expect(find.text('GO_REVIEW'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('review_wide_tier_note', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final cubit = await createDoneCubit(
        set: 'editor_untracked',
        freight: 0,
        discount: 0,
      );
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      expect(find.text('đã giảm 342.000'), findsOneWidget);
      await cubit.close();
    });
  });

  for (final (label, size) in [
    ('wide', const Size(1280, 800)),
    ('narrow', const Size(390, 844)),
  ]) {
    testWidgets('review_${label}_zero_is_placeholder', (tester) async {
      useInventoryTestSurface(size);
      final cubit = await createDoneCubit(freight: 0, discount: 0);
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      for (final key in ['receipt_freight_cost', 'receipt_trade_discount']) {
        final finder = find.byKey(Key(key));
        TextField field() => tester.widget<TextField>(finder);
        expect(field().controller!.text, isEmpty);
        expect(field().decoration!.hintText, '0');

        await tester.enterText(finder, '5');
        await tester.pumpAndSettle();
        expect(field().controller!.text, '5');
      }
      expect(cubit.state.draft.freightVnd, 5);
      expect(cubit.state.draft.discountVnd, 5);

      // Xoá hết thì về 0, ô trống lại.
      await tester.enterText(find.byKey(const Key('receipt_freight_cost')), '');
      await tester.pumpAndSettle();
      expect(cubit.state.draft.freightVnd, 0);
      await cubit.close();
    });
  }

  group('ReceiptReviewPage Narrow (390)', () {
    testWidgets('review_narrow_default', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await createDoneCubit();
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      expect(find.text('Nhận hàng'), findsOneWidget);
      expect(
        find.text('Công ty TNHH Thú y An Việt · HĐ 0001523'),
        findsOneWidget,
      );
      expect(find.text('Giá mua'), findsOneWidget);
      expect(find.text('13.848.000 đ'), findsOneWidget);
      expect(find.text('Chi phí (+)'), findsOneWidget);
      expect(find.text('300.000 đ'), findsOneWidget);
      expect(find.text('Chiết khấu (−)'), findsOneWidget);
      expect(find.text('150.000 đ'), findsOneWidget);
      expect(find.text('Chi phí thu mua'), findsOneWidget);
      expect(find.text('Chiết khấu thương mại'), findsOneWidget);
      expect(find.text('Giá gốc từng mặt hàng'), findsOneWidget);
      expect(find.text('đã phân bổ'), findsOneWidget);
      expect(
        find.text(
          '60 hộp · 181.950 đ/hộp · Tính vào Chiết khấu đạt mốc · An Việt 2026',
        ),
        findsOneWidget,
      );
      expect(find.text('10.916.984 đ'), findsOneWidget);
      expect(find.text('Tổng giá gốc'), findsOneWidget);
      expect(find.text('13.998.000 đ'), findsOneWidget);
      expect(
        find.widgetWithText(VButton, 'Ghi nhận và tăng tồn'),
        findsOneWidget,
      );
      await cubit.close();
    });

    testWidgets('review_narrow_too_large', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await createDoneCubit(discount: 99000000);
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      expect(
        find.text('Lớn hơn tổng giá mua và chi phí'),
        findsOneWidget,
      );
      expect(
        find.text('Chiết khấu không được lớn hơn tổng giá mua và chi phí'),
        findsOneWidget,
      );
      expect(find.text('—'), findsAtLeastNWidgets(1));
      final btn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Ghi nhận và tăng tồn'),
      );
      expect(btn.onPressed, isNull);
      await cubit.close();
    });

    testWidgets('review_narrow_submitting', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final completer = Completer<RecordReceiptResult>();
      final repo = T7f5FakeGoodsReceiptRepository(recordPending: completer);
      final cubit = await createDoneCubit(receiptRepo: repo);
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VButton, 'Ghi nhận và tăng tồn'));
      await tester.pump();

      expect(find.widgetWithText(VButton, 'Đang ghi nhận'), findsOneWidget);
      completer.complete(repo.recordResult);
      await tester.pumpAndSettle();
      await cubit.close();
    });

    testWidgets('review_narrow_network_error', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final repo = T7f5FakeGoodsReceiptRepository(
        recordError: const AppException('NETWORK_ERROR', serverMessage: 'offline'),
      );
      final cubit = await createDoneCubit(receiptRepo: repo);
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VButton, 'Ghi nhận và tăng tồn'));
      await tester.pumpAndSettle();

      expect(find.text('Chưa ghi nhận được do mất kết nối.'), findsOneWidget);
      expect(find.widgetWithText(VButton, 'Thử lại'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('review_narrow_line_sheet', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await createDoneCubit();
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nobivac DHPPi'));
      await tester.pumpAndSettle();

      expect(find.text('Chi tiết dòng hàng'), findsOneWidget);
      expect(find.text('Mã: SP-000184 · ĐVT: hộp'), findsOneWidget);
      expect(find.text('Đơn giá mua'), findsOneWidget);
      expect(find.text('180.000 đ'), findsOneWidget);
      expect(find.text('SL thanh toán'), findsOneWidget);
      expect(find.text('60 hộp'), findsWidgets);
      expect(find.text('Tổng nhận'), findsOneWidget);
      expect(find.textContaining('Giảm bậc'), findsNothing);
      expect(find.text('Thành tiền mua'), findsOneWidget);
      expect(find.text('10.800.000 đ'), findsOneWidget);
      expect(find.text('Chi tiết lô (2)'), findsOneWidget);
      expect(find.text('DH2602'), findsOneWidget);
      expect(find.text('40 hộp'), findsOneWidget);
      expect(find.text('28/02/2028'), findsOneWidget);
      expect(find.widgetWithText(VButton, 'Đóng'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('review_line_sheet_tier_row', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await createDoneCubit(
        set: 'editor_untracked',
        freight: 0,
        discount: 0,
      );
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Amox 500'));
      await tester.pumpAndSettle();

      expect(find.text('Giảm bậc (3%)'), findsOneWidget);
      expect(find.text('-342.000 đ'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('review_line_sheet_untracked_no_lots', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final cubit = await createDoneCubit();
      await tester.pumpWidget(buildApp(cubit));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Amox 500'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Chi tiết lô'), findsNothing);
      await cubit.close();
    });
  });
}
