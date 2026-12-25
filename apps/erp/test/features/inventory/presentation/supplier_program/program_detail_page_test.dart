import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_repository.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dropdown.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/inventory_test_surface.dart';
import '../../support/t7f8_samples.dart';
import '../../support/t7f9_samples.dart';

class _MockProgramRepo extends Mock implements SupplierProgramRepository {}

class _MockRebateRepo extends Mock implements SupplierRebateRepository {}

void main() {
  late _MockProgramRepo programRepo;
  late _MockRebateRepo rebateRepo;

  setUp(() {
    programRepo = _MockProgramRepo();
    rebateRepo = _MockRebateRepo();
    if (getIt.isRegistered<SupplierProgramRepository>()) {
      getIt.unregister<SupplierProgramRepository>();
    }
    if (getIt.isRegistered<SupplierRebateRepository>()) {
      getIt.unregister<SupplierRebateRepository>();
    }
    getIt.registerSingleton<SupplierProgramRepository>(programRepo);
    getIt.registerSingleton<SupplierRebateRepository>(rebateRepo);

    when(
      () => rebateRepo.projectedCost(
        programId: any(named: 'programId'),
        productId: any(named: 'productId'),
        extraQty: any(named: 'extraQty'),
        unitPrice: any(named: 'unitPrice'),
      ),
    ).thenAnswer((inv) async {
      final extra = (inv.namedArguments[#extraQty] as num?) ?? 0;
      return t7f9ProjectedRoyalCanin(extraQty: extra);
    });
  });

  tearDown(() {
    if (getIt.isRegistered<SupplierProgramRepository>()) {
      getIt.unregister<SupplierProgramRepository>();
    }
    if (getIt.isRegistered<SupplierRebateRepository>()) {
      getIt.unregister<SupplierRebateRepository>();
    }
  });

  Widget wrap(String id, {List<String>? pushed}) {
    return MaterialApp.router(
      theme: VTheme.lightTheme,
      routerConfig: GoRouter(
        initialLocation: '/warehouse/supplier-programs/$id',
        routes: [
          GoRoute(
            path: '/warehouse/supplier-programs',
            builder: (_, _) => const Scaffold(body: Text('List')),
          ),
          GoRoute(
            path: '/warehouse/supplier-programs/:id',
            builder: (_, state) =>
                ProgramDetailPage(programId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/warehouse/supplier-programs/:id/edit',
            builder: (_, _) {
              pushed?.add('edit');
              return const Scaffold(body: Text('Edit'));
            },
          ),
          GoRoute(
            path: '/warehouse/supplier-programs/:id/rebate',
            builder: (_, _) {
              pushed?.add('rebate');
              return const Scaffold(body: Text('Rebate'));
            },
          ),
          GoRoute(
            path: '/partner/:id',
            builder: (_, state) {
              pushed?.add('partner:${state.pathParameters['id']}');
              return const Scaffold(body: Text('Partner'));
            },
          ),
          GoRoute(
            path: '/warehouse/stock/:id',
            builder: (_, state) {
              pushed?.add('stock:${state.pathParameters['id']}');
              return const Scaffold(body: Text('Stock'));
            },
          ),
        ],
      ),
    );
  }

  group('ProgramDetailWide (1280)', () {
    testWidgets('wide_head_actions_and_progress_table_total', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      when(() => programRepo.get(kT7F8ProgRcvRebate))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgRcvRebate));

      await tester.pumpWidget(wrap(kT7F8ProgRcvRebate));
      await tester.pumpAndSettle();

      expect(find.text('Kết thúc chương trình'), findsOneWidget);
      expect(find.text('Sửa'), findsNothing);
      expect(find.text('Ghi nhận chiết khấu'), findsNothing);
      expect(find.text('Căn cứ chiết khấu'), findsOneWidget);
      expect(find.text('140 gói'), findsOneWidget);
      expect(find.text('47.880.000 đ'), findsOneWidget);
      expect(find.text('Giá vốn dự kiến'), findsOneWidget);

      // Minh Dũng: + Sửa
      when(() => programRepo.get(kT7F8ProgMdTier))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgMdTier));
      await tester.pumpWidget(wrap(kT7F8ProgMdTier));
      await tester.pumpAndSettle();
      expect(find.text('Sửa'), findsOneWidget);
      expect(find.text('Bậc giảm giá'), findsOneWidget);

      // An Việt: + Ghi nhận chiết khấu
      when(() => programRepo.get(kT7F8ProgAvRebate))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgAvRebate));
      await tester.pumpWidget(wrap(kT7F8ProgAvRebate));
      await tester.pumpAndSettle();
      expect(find.text('Ghi nhận chiết khấu'), findsOneWidget);
      expect(
        find.text('Đã đạt mốc, chờ ghi nhận chiết khấu'),
        findsOneWidget,
      );
    });

    testWidgets(
      'wide_head_buttons_same_height_on_desktop',
      (tester) async {
        useInventoryTestSurface(const Size(1280, 900));
        when(() => programRepo.get(kT7F8ProgMdTier))
            .thenAnswer((_) async => t7f9Detail(kT7F8ProgMdTier));
        await tester.pumpWidget(wrap(kT7F8ProgMdTier));
        await tester.pumpAndSettle();

        // Material: vùng nền + viền thật của nút, không tính vùng bấm.
        Rect box(String label) => tester.getRect(
              find
                  .ancestor(of: find.text(label), matching: find.byType(Material))
                  .first,
            );
        final end = box('Kết thúc chương trình');
        final edit = box('Sửa');
        expect(end.height, edit.height);
        expect(end.top, edit.top);
      },
      // Flutter tự thu nhỏ nút Material trên máy tính.
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets('wide_card_border_painted_over_total_row', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      when(() => programRepo.get(kT7F8ProgPnRebateQ3))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgPnRebateQ3));
      await tester.pumpWidget(wrap(kT7F8ProgPnRebateQ3));
      await tester.pumpAndSettle();

      // Thẻ bo góc gần nhất bọc dòng tổng nền xám: viền phải vẽ sau nền.
      final card = tester
          .widgetList<Container>(
            find.ancestor(
              of: find.text('Căn cứ chiết khấu'),
              matching: find.byType(Container),
            ),
          )
          .firstWhere((c) => c.clipBehavior == Clip.antiAlias);
      final border = card.foregroundDecoration as BoxDecoration?;
      expect(border?.border, isNotNull);
    });

    testWidgets('wide_recorded_bxgy_ended_and_info', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      when(() => programRepo.get(kT7F8ProgPnRebateQ3))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgPnRebateQ3));
      await tester.pumpWidget(wrap(kT7F8ProgPnRebateQ3));
      await tester.pumpAndSettle();
      expect(find.text('Chiết khấu đã ghi nhận'), findsOneWidget);
      expect(find.text('CK-PN-2609 · 30/09/2026'), findsOneWidget);
      expect(find.text('176.700 đ'), findsOneWidget);

      when(() => programRepo.get(kT7F8ProgPnBxgy))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgPnBxgy));
      await tester.pumpWidget(wrap(kT7F8ProgPnBxgy));
      await tester.pumpAndSettle();
      expect(find.text('Mua 10 tặng 1'), findsOneWidget);
      expect(
        find.textContaining('đã có phiếu nhận gắn nên không sửa được'),
        findsOneWidget,
      );

      when(() => programRepo.get(kT7F8ProgAvTierOld))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgAvTierOld));
      await tester.pumpWidget(wrap(kT7F8ProgAvTierOld));
      await tester.pumpAndSettle();
      expect(find.text('Kết thúc'), findsWidgets);
      expect(find.text('31/08/2026'), findsOneWidget);
    });

    testWidgets('wide_end_dialog_confirm_and_toast', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      final active = t7f9Detail(kT7F8ProgMdTier);
      final ended = t7f9Detail(kT7F8ProgMdTier);
      final endedDetail = ProgramDetail(
        row: ProgramRow(
          id: ended.row.id,
          name: ended.row.name,
          supplierId: ended.row.supplierId,
          supplierName: ended.row.supplierName,
          kind: ended.row.kind,
          status: ProgramStatus.ended,
          startedOn: ended.row.startedOn,
          endedAt: DateTime(2026, 12, 15),
          productIds: ended.row.productIds,
          productCount: ended.row.productCount,
          commonUom: ended.row.commonUom,
          tiers: ended.row.tiers,
          progressQty: ended.row.progressQty,
        ),
        revision: 2,
        isLocked: true,
        endedAt: DateTime(2026, 12, 15),
        products: ended.products,
        receipts: const [],
        baseAmountVnd: 0,
      );
      var call = 0;
      when(() => programRepo.get(kT7F8ProgMdTier)).thenAnswer((_) async {
        call++;
        return call == 1 ? active : endedDetail;
      });
      when(
        () => programRepo.end(
          idempotencyKey: any(named: 'idempotencyKey'),
          id: kT7F8ProgMdTier,
          expectedRevision: 1,
        ),
      ).thenAnswer((_) async => 2);

      await tester.pumpWidget(wrap(kT7F8ProgMdTier));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kết thúc chương trình'));
      await tester.pumpAndSettle();
      expect(
        find.text('Kết thúc chương trình "Giảm theo bậc Amox · Minh Dũng"?'),
        findsOneWidget,
      );
      await tester.tap(find.text('Kết thúc'));
      await tester.pumpAndSettle();

      expect(find.text('Đã kết thúc chương trình'), findsOneWidget);
      expect(find.text('Kết thúc chương trình'), findsNothing);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('wide_not_found_and_error', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      when(() => programRepo.get('missing')).thenThrow(Exception('fail'));
      await tester.pumpWidget(wrap('missing'));
      await tester.pumpAndSettle();
      expect(find.text('Chi tiết chương trình'), findsOneWidget);
      expect(find.text('Không tải được chương trình'), findsOneWidget);
    });

    testWidgets('wide_projected_reach_and_short', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      when(() => programRepo.get(kT7F8ProgRcvRebate))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgRcvRebate));

      await tester.pumpWidget(wrap(kT7F8ProgRcvRebate));
      await tester.pumpAndSettle();

      // Type extraQty=60, unitPrice=342000 -> reaches target 200
      final inputs = find.byType(TextField);
      await tester.enterText(inputs.at(0), '60');
      await tester.enterText(inputs.at(1), '342000');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.textContaining('Đạt mốc 200 gói sau lần mua này'), findsOneWidget);
      expect(find.text('Chiết khấu ước tính'), findsOneWidget);

      // Change Mua thêm to 40 -> short of target
      await tester.enterText(inputs.at(0), '40');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.textContaining('Còn thiếu 20 gói để đạt mốc'), findsOneWidget);
      expect(find.text('Chiết khấu ước tính'), findsNothing);
    });

    testWidgets('wide_tier_table', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      when(() => programRepo.get(kT7F8ProgMdTier))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgMdTier));

      await tester.pumpWidget(wrap(kT7F8ProgMdTier));
      await tester.pumpAndSettle();

      expect(find.text('Bậc giảm giá'), findsOneWidget);
      expect(find.text('Bậc'), findsOneWidget);
      expect(find.text('Mua từ'), findsOneWidget);
      expect(find.text('Giảm'), findsOneWidget);
      expect(find.text('3%'), findsOneWidget);
      expect(find.text('5%'), findsOneWidget);
    });

    testWidgets('wide_end_error_banner', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      when(() => programRepo.get(kT7F8ProgMdTier))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgMdTier));
      when(
        () => programRepo.end(
          idempotencyKey: any(named: 'idempotencyKey'),
          id: kT7F8ProgMdTier,
          expectedRevision: 1,
        ),
      ).thenThrow(Exception('network error'));

      await tester.pumpWidget(wrap(kT7F8ProgMdTier));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kết thúc chương trình'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kết thúc'));
      await tester.pumpAndSettle();

      expect(find.byType(VBanner), findsOneWidget);
    });

    testWidgets('wide_loading', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      final completer = Completer<ProgramDetail>();
      when(() => programRepo.get(kT7F8ProgRcvRebate))
          .thenAnswer((_) => completer.future);

      await tester.pumpWidget(wrap(kT7F8ProgRcvRebate));
      await tester.pump();

      expect(find.text('Chi tiết chương trình'), findsOneWidget);
      expect(find.text('Giá vốn dự kiến'), findsNothing);

      completer.complete(t7f9Detail(kT7F8ProgRcvRebate));
      await tester.pumpAndSettle();
      expect(find.text('Giá vốn dự kiến'), findsOneWidget);
    });

    testWidgets('wide_multi_product_select', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      final base = t7f9Detail(kT7F8ProgRcvRebate);
      final multiDetail = ProgramDetail(
        row: base.row,
        revision: base.revision,
        isLocked: base.isLocked,
        products: [
          base.products.first,
          const ProgramProduct(
            productId: 'prod-2',
            code: 'SP-000045',
            name: 'Pate Whiskas cá ngừ 85g',
            baseUom: 'lon',
          ),
        ],
        receipts: base.receipts,
        baseAmountVnd: base.baseAmountVnd,
      );
      when(() => programRepo.get(kT7F8ProgRcvRebate))
          .thenAnswer((_) async => multiDetail);

      await tester.pumpWidget(wrap(kT7F8ProgRcvRebate));
      await tester.pumpAndSettle();

      final selector = find.byKey(const Key('projected_product_select'));
      expect(selector, findsOneWidget);
      await tester.tap(selector);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(InventoryDropdownPanel),
          matching: find.text('Pate Whiskas cá ngừ 85g'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: selector,
          matching: find.text('Pate Whiskas cá ngừ 85g'),
        ),
        findsOneWidget,
      );
    });
  });

  group('ProgramDetailNarrow (390)', () {
    testWidgets('narrow_hero_rebate_receipts_and_no_bottom_when_locked_bxgy',
        (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final pushed = <String>[];
      when(() => programRepo.get(kT7F8ProgRcvRebate))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgRcvRebate));

      await tester.pumpWidget(wrap(kT7F8ProgRcvRebate, pushed: pushed));
      await tester.pumpAndSettle();

      expect(find.text('Chương trình NCC'), findsOneWidget);
      expect(find.text('140'), findsOneWidget);
      expect(find.text('/ 200 gói'), findsOneWidget);
      expect(find.text('70%'), findsOneWidget);
      expect(find.text('Phiếu đã tính (3)'), findsOneWidget);
      expect(find.text('Căn cứ chiết khấu'), findsOneWidget);

      await tester.ensureVisible(find.text('Royal Canin Việt Nam').last);
      await tester.tap(find.text('Royal Canin Việt Nam').last);
      await tester.pumpAndSettle();
      expect(pushed, contains('partner:$kT7F8SupRcv'));

      // BXGY locked: no bottom button
      when(() => programRepo.get(kT7F8ProgPnBxgy))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgPnBxgy));
      await tester.pumpWidget(wrap(kT7F8ProgPnBxgy));
      await tester.pumpAndSettle();
      expect(find.text('Sửa'), findsNothing);
      expect(find.text('Ghi nhận chiết khấu'), findsNothing);
    });

    testWidgets('narrow_hero_reached_warn', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      when(() => programRepo.get(kT7F8ProgAvRebate))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgAvRebate));

      await tester.pumpWidget(wrap(kT7F8ProgAvRebate));
      await tester.pumpAndSettle();
      expect(
        find.text('Đã đạt mốc, chờ ghi nhận chiết khấu'),
        findsOneWidget,
      );
      expect(find.text('Ghi nhận chiết khấu'), findsOneWidget);
      expect(find.text('104%'), findsOneWidget);
    });

    testWidgets('narrow_hero_offer_tier', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      when(() => programRepo.get(kT7F8ProgMdTier))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgMdTier));

      await tester.pumpWidget(wrap(kT7F8ProgMdTier));
      await tester.pumpAndSettle();

      expect(find.text('Giảm theo bậc Amox · Minh Dũng'), findsOneWidget);
      expect(find.text('Bậc giảm giá'), findsOneWidget);
      expect(find.text('3%'), findsOneWidget);
      expect(find.text('5%'), findsOneWidget);
    });

    testWidgets('narrow_sections_order', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      when(() => programRepo.get(kT7F8ProgRcvRebate))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgRcvRebate));

      await tester.pumpWidget(wrap(kT7F8ProgRcvRebate));
      await tester.pumpAndSettle();

      final projY = tester.getTopLeft(find.text('Giá vốn dự kiến')).dy;
      final rcpY = tester.getTopLeft(find.text('Phiếu đã tính (3)')).dy;
      final infoY = tester.getTopLeft(find.text('Thông tin')).dy;
      expect(projY, lessThan(rcpY));
      expect(rcpY, lessThan(infoY));
    });

    testWidgets('narrow_more_menu_end_sheet', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      when(() => programRepo.get(kT7F8ProgMdTier))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgMdTier));

      await tester.pumpWidget(wrap(kT7F8ProgMdTier));
      await tester.pumpAndSettle();

      await tester.tap(
        find.bySemanticsLabel('Thao tác khác: Kết thúc chương trình'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kết thúc chương trình'));
      await tester.pumpAndSettle();
      expect(
        find.text('Kết thúc chương trình "Giảm theo bậc Amox · Minh Dũng"?'),
        findsOneWidget,
      );
    });

    testWidgets('narrow_supplier_row_opens_partner', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final pushed = <String>[];
      when(() => programRepo.get(kT7F8ProgMdTier))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgMdTier));

      await tester.pumpWidget(wrap(kT7F8ProgMdTier, pushed: pushed));
      await tester.pumpAndSettle();

      final supText = find.text('Đại lý Thuốc thú y Minh Dũng').last;
      await tester.ensureVisible(supText);
      await tester.tap(supText);
      await tester.pumpAndSettle();
      expect(pushed, contains('partner:$kT7F8SupMd'));
    });

    testWidgets('narrow_old_frame_states', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final completer = Completer<ProgramDetail>();
      when(() => programRepo.get('loading')).thenAnswer((_) => completer.future);
      await tester.pumpWidget(wrap('loading'));
      await tester.pump();
      expect(find.text('Chương trình NCC'), findsOneWidget);
      completer.complete(t7f9Detail(kT7F8ProgMdTier));
      await tester.pumpAndSettle();

      when(() => programRepo.get('err')).thenThrow(Exception('boom'));
      await tester.pumpWidget(wrap('err'));
      await tester.pumpAndSettle();
      expect(find.text('Không tải được chương trình'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
    });
  });
}
