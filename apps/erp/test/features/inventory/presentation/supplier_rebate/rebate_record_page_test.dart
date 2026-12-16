import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_models.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_repository.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_center_card.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/rebate_record_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/inventory_test_surface.dart';

class _FakeSupplierProgramRepository implements SupplierProgramRepository {
  ProgramDetail detail;
  Object? getError;
  Completer<ProgramDetail>? pendingGet;

  _FakeSupplierProgramRepository(this.detail);

  @override
  Future<ProgramDetail> get(String id) async {
    if (pendingGet != null) return pendingGet!.future;
    if (getError != null) throw getError!;
    return detail;
  }

  @override
  Future<List<ProgramRow>> list() async => const [];

  @override
  Future<ProgramFormOptions> formOptions() async => const ProgramFormOptions(
        suppliers: [],
        products: [],
      );

  @override
  Future<({String id, int revision})> create({
    required String idempotencyKey,
    required ProgramPayload payload,
  }) async =>
      (id: 'p1', revision: 1);

  @override
  Future<({String id, int revision})> update({
    required String idempotencyKey,
    required String id,
    required int expectedRevision,
    required ProgramPayload payload,
  }) async =>
      (id: id, revision: expectedRevision + 1);

  @override
  Future<int> end({
    required String idempotencyKey,
    required String id,
    required int expectedRevision,
  }) async =>
      expectedRevision + 1;

  @override
  Future<List<ProgramHint?>> receiptHints({
    required String supplierId,
    required List<({String productId, num paidQty, int unitPrice})> lines,
  }) async =>
      const [];
}

class _FakeSupplierRebateRepository implements SupplierRebateRepository {
  RebatePreview previewResponse = _defaultPreview();
  RebateRecordResult? recordResponse;
  Object? previewError;
  Object? recordError;
  int previewCallCount = 0;
  int recordCallCount = 0;

  @override
  Future<RebatePreview> preview({
    required String programId,
    int? amountVnd,
  }) async {
    previewCallCount++;
    if (previewError != null) throw previewError!;
    final amt = amountVnd ?? previewResponse.proposedAmountVnd;
    if (amt != previewResponse.proposedAmountVnd) {
      final allocs = previewResponse.allocations.map((a) {
        final basePart = a.rebatePartVnd ?? 0;
        final part =
            (amt * basePart / previewResponse.proposedAmountVnd).round();
        final inv =
            (part * (a.onHandQty < a.paidQty ? a.onHandQty : a.paidQty) / a.paidQty)
                .round();
        final cogs = part - inv;
        final before = a.avgCostBefore ?? 0;
        final after = ((a.onHandQty * before - inv) / a.onHandQty).round();
        return RebateAllocation(
          productId: a.productId,
          name: a.name,
          uom: a.uom,
          paidQty: a.paidQty,
          purchaseAmountVnd: a.purchaseAmountVnd,
          rebatePartVnd: part,
          onHandQty: a.onHandQty,
          inventoryPartVnd: inv,
          cogsPartVnd: cogs,
          avgCostBefore: before,
          avgCostAfter: after,
        );
      }).toList();
      return RebatePreview(
        programId: previewResponse.programId,
        programName: previewResponse.programName,
        supplierName: previewResponse.supplierName,
        targetQty: previewResponse.targetQty,
        progressQty: previewResponse.progressQty,
        rebatePercent: previewResponse.rebatePercent,
        uom: previewResponse.uom,
        baseAmountVnd: previewResponse.baseAmountVnd,
        proposedAmountVnd: previewResponse.proposedAmountVnd,
        amountVnd: amt,
        allocations: allocs,
        inventoryPartTotal:
            allocs.fold(0, (s, a) => s + (a.inventoryPartVnd ?? 0)),
        cogsPartTotal: allocs.fold(0, (s, a) => s + (a.cogsPartVnd ?? 0)),
      );
    }
    return previewResponse;
  }

  @override
  Future<RebateRecordResult> record({
    required String idempotencyKey,
    required String programId,
    required String documentNo,
    required DateTime documentDate,
    required int amountVnd,
    String? overrideReason,
  }) async {
    recordCallCount++;
    if (recordError != null) throw recordError!;
    return recordResponse ??
        RebateRecordResult(
          rebateId: 'reb-1',
          programId: programId,
          programName: previewResponse.programName,
          supplierName: previewResponse.supplierName,
          targetQty: previewResponse.targetQty,
          progressQty: previewResponse.progressQty,
          rebatePercent: previewResponse.rebatePercent,
          uom: previewResponse.uom,
          baseAmountVnd: previewResponse.baseAmountVnd,
          proposedAmountVnd: previewResponse.proposedAmountVnd,
          amountVnd: amountVnd,
          allocations: previewResponse.allocations,
          inventoryPartTotal: previewResponse.inventoryPartTotal,
          cogsPartTotal: previewResponse.cogsPartTotal,
        );
  }
  @override
  Future<SupplierCompare> compareSuppliers(String productId) async =>
      throw UnimplementedError();

  @override
  Future<ProjectedCost> projectedCost({
    required String programId,
    required String productId,
    num? extraQty,
    num? unitPrice,
  }) async =>
      throw UnimplementedError();
}

RebatePreview _defaultPreview() {
  return const RebatePreview(
    programId: 'av-rebate',
    programName: 'Chiết khấu đạt mốc · An Việt 2026',
    supplierName: 'Công ty TNHH Thú y An Việt',
    targetQty: 300,
    progressQty: 312,
    rebatePercent: 3,
    uom: 'hộp',
    baseAmountVnd: 51450000,
    proposedAmountVnd: 1543500,
    amountVnd: 1543500,
    allocations: [
      RebateAllocation(
        productId: 'nob',
        name: 'Nobivac DHPPi',
        uom: 'hộp',
        paidQty: 250,
        purchaseAmountVnd: 45560000,
        rebatePartVnd: 1366800,
        onHandQty: 120,
        inventoryPartVnd: 656064,
        cogsPartVnd: 710736,
        avgCostBefore: 185000,
        avgCostAfter: 179533,
      ),
      RebateAllocation(
        productId: 'amx',
        name: 'Amox 500',
        uom: 'hộp',
        paidQty: 62,
        purchaseAmountVnd: 5890000,
        rebatePartVnd: 176700,
        onHandQty: 41,
        inventoryPartVnd: 116850,
        cogsPartVnd: 59850,
        avgCostBefore: 95500,
        avgCostAfter: 92650,
      ),
    ],
    inventoryPartTotal: 772914,
    cogsPartTotal: 770586,
  );
}

ProgramDetail _makeDetail({
  ProgramStatus status = ProgramStatus.reached,
  ProgramKind kind = ProgramKind.volumeRebate,
}) {
  return ProgramDetail(
    row: ProgramRow(
      id: 'av-rebate',
      name: 'Chiết khấu đạt mốc · An Việt 2026',
      supplierId: 'sup-av',
      supplierName: 'Công ty TNHH Thú y An Việt',
      kind: kind,
      status: status,
      startedOn: DateTime(2026, 1, 1),
      productIds: const ['nob', 'amx'],
      productCount: 2,
      commonUom: 'hộp',
      tiers: const [],
      targetQty: 300,
      rebatePercent: 3,
      progressQty: 312,
    ),
    revision: 1,
    isLocked: true,
    products: const [
      ProgramProduct(
        productId: 'nob',
        name: 'Nobivac DHPPi',
        code: 'NB-1',
        baseUom: 'hộp',
      ),
      ProgramProduct(
        productId: 'amx',
        name: 'Amox 500',
        code: 'AMX-500',
        baseUom: 'hộp',
      ),
    ],
    receipts: const [],
    baseAmountVnd: 51450000,
    viewerIsOwner: true,
  );
}

Widget _buildApp({
  required String initialLocation,
  ValueChanged<String>? onNav,
}) {
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/warehouse/supplier-programs/:id',
        builder: (context, state) {
          onNav?.call('detail');
          return const Scaffold(body: Text('DETAIL'));
        },
        routes: [
          GoRoute(
            path: 'rebate',
            builder: (context, state) => RebateRecordPage(
              programId: state.pathParameters['id']!,
            ),
            routes: [
              GoRoute(
                path: 'result',
                builder: (context, state) {
                  onNav?.call('result');
                  return const Scaffold(body: Text('RESULT'));
                },
              ),
            ],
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

void main() {
  late _FakeSupplierProgramRepository programs;
  late _FakeSupplierRebateRepository rebates;

  setUp(() async {
    await getIt.reset();
    programs = _FakeSupplierProgramRepository(_makeDetail());
    rebates = _FakeSupplierRebateRepository();
    getIt.registerSingleton<SupplierProgramRepository>(programs);
    getIt.registerSingleton<SupplierRebateRepository>(rebates);
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> pumpRebate(
    WidgetTester tester,
    Size size, {
    ValueChanged<String>? onNav,
  }) async {
    useInventoryTestSurface(size);
    await tester.pumpWidget(
      _buildApp(
        initialLocation: '/warehouse/supplier-programs/av-rebate/rebate',
        onNav: onNav,
      ),
    );
    await tester.pumpAndSettle();
  }

  group('Web P4 (1280 / 1024)', () {
    testWidgets('wide_strip_four_numbers', (tester) async {
      await pumpRebate(tester, const Size(1280, 800));
      expect(find.text('Kho · Chương trình nhà cung cấp'), findsOneWidget);
      expect(find.text('Ghi nhận chiết khấu'), findsOneWidget);
      expect(find.text('312 / 300 hộp'), findsOneWidget);
      expect(find.text('51.450.000 đ'), findsOneWidget);
      expect(find.text('3%'), findsOneWidget);
      final proposed = tester.widget<Text>(find.text('1.543.500 đ').first);
      expect(proposed.style?.color, VTheme.lightTheme.extension<VColorScheme>()!.textBrand);
    });

    testWidgets('wide_doc_row_three_fields', (tester) async {
      await pumpRebate(tester, const Size(1280, 800));
      expect(find.text('Chứng từ chiết khấu'), findsOneWidget);
      final dateField = find.byKey(const Key('rebate_date_field'));
      expect(dateField, findsOneWidget);
      expect(tester.getSize(dateField).width, 200);
    });

    testWidgets('wide_equal_shows_check_bang_de_xuat', (tester) async {
      await pumpRebate(tester, const Size(1280, 800));
      expect(find.text('Bằng đề xuất'), findsOneWidget);
      expect(find.text('Lý do khác đề xuất'), findsNothing);
    });

    testWidgets('wide_diff_shows_reason_and_signed_text', (tester) async {
      await pumpRebate(tester, const Size(1280, 800));
      await tester.enterText(
        find.byKey(const Key('rebate_amount_field')),
        '1400000',
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('Khác đề xuất \u2212143.500 đ'), findsOneWidget);
      expect(find.textContaining('Lý do khác đề xuất'), findsOneWidget);
      expect(find.text('1.239.728'), findsOneWidget);
    });

    testWidgets('wide_errors_red_under_field', (tester) async {
      await pumpRebate(tester, const Size(1280, 800));
      await tester.tap(find.text('Ghi nhận 1.543.500 đ'));
      await tester.pumpAndSettle();

      expect(find.text('Nhập số chứng từ'), findsOneWidget);
    });

    testWidgets('wide_table_six_cols_and_total', (tester) async {
      await pumpRebate(tester, const Size(1280, 800));
      expect(find.text('Phân bổ (xem trước)'), findsOneWidget);
      expect(find.text('Sản phẩm'), findsOneWidget);
      expect(find.text('Tồn / mua'), findsOneWidget);
      expect(find.text('Chiết khấu (đ)'), findsOneWidget);
      expect(find.text('Giảm giá trị tồn (đ)'), findsOneWidget);
      expect(find.text('Giảm giá vốn (đ)'), findsOneWidget);
      expect(find.text('Bình quân (đ/hộp)'), findsOneWidget);
      expect(find.text('Tổng'), findsOneWidget);
      expect(find.text('Nobivac DHPPi'), findsOneWidget);
      expect(find.text('Amox 500'), findsOneWidget);
      expect(find.text('772.914'), findsOneWidget);
      expect(find.text('770.586'), findsOneWidget);
    });

    testWidgets('wide_button_shows_entered_amount', (tester) async {
      await pumpRebate(tester, const Size(1280, 800));
      expect(find.text('Ghi nhận 1.543.500 đ'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('rebate_amount_field')),
        '1400000',
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text('Ghi nhận 1.400.000 đ'), findsOneWidget);
    });

    testWidgets('wide_submit_error_banner_above_footer', (tester) async {
      rebates.recordError = const AppException(AppErrorCode.network);
      await pumpRebate(tester, const Size(1280, 800));
      await tester.enterText(
        find.byKey(const Key('rebate_doc_no_field')),
        'CK-AV-2611',
      );
      await tester.pump();
      await tester.tap(find.text('Ghi nhận 1.543.500 đ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ghi nhận'));
      await tester.pumpAndSettle();

      expect(find.byType(VBanner), findsOneWidget);
      expect(
        find.text('Không ghi nhận được chiết khấu. Thử lại.'),
        findsOneWidget,
      );
    });

    testWidgets('wide_cancel_pops', (tester) async {
      String? lastNav;
      await pumpRebate(tester, const Size(1280, 800), onNav: (v) => lastNav = v);
      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(lastNav, 'detail');
    });

    testWidgets('wide_not_reached_center_card', (tester) async {
      programs.detail = _makeDetail(status: ProgramStatus.active);
      await pumpRebate(tester, const Size(1280, 800));
      expect(find.byType(InventoryCenterCard), findsOneWidget);
      expect(
        find.text('Chương trình chưa đạt mốc hoặc đã ghi nhận.'),
        findsOneWidget,
      );
      expect(find.text('Về chương trình'), findsOneWidget);
    });

    testWidgets('wide_stale_center_card_view_program', (tester) async {
      rebates.recordError =
          const AppException(InventoryErrorCode.programNotReached);
      await pumpRebate(tester, const Size(1280, 800));
      await tester.enterText(
        find.byKey(const Key('rebate_doc_no_field')),
        'CK-AV-2611',
      );
      await tester.pump();
      await tester.tap(find.text('Ghi nhận 1.543.500 đ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ghi nhận'));
      await tester.pumpAndSettle();

      expect(find.byType(InventoryCenterCard), findsOneWidget);
      expect(
        find.text('Chương trình đã được ghi nhận chiết khấu'),
        findsOneWidget,
      );
      expect(find.text('Xem chương trình'), findsOneWidget);
    });

    testWidgets('wide_loading_skeleton', (tester) async {
      programs.pendingGet = Completer<ProgramDetail>();
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        _buildApp(
          initialLocation: '/warehouse/supplier-programs/av-rebate/rebate',
        ),
      );
      await tester.pump();
      expect(find.byType(VSkeleton), findsWidgets);
      programs.pendingGet!.complete(_makeDetail());
      await tester.pumpAndSettle();
    });

    testWidgets('wide_load_error_retry', (tester) async {
      programs.getError = const AppException(AppErrorCode.network);
      await pumpRebate(tester, const Size(1280, 800));
      expect(find.byType(InventoryCenterCard), findsOneWidget);
      expect(find.text('Không tải được chương trình'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);

      programs.getError = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Chứng từ chiết khấu'), findsOneWidget);
    });

    testWidgets('wide_1024_table_no_clip', (tester) async {
      await pumpRebate(tester, const Size(1024, 800));
      expect(tester.takeException(), isNull);
      expect(find.text('Nobivac DHPPi'), findsOneWidget);
      expect(find.text('Bình quân (đ/hộp)'), findsOneWidget);
    });

    testWidgets('wide_submit_opens_dialog_520_no_close', (tester) async {
      await pumpRebate(tester, const Size(1280, 800));
      await tester.enterText(
        find.byKey(const Key('rebate_doc_no_field')),
        'CK-AV-2611',
      );
      await tester.pump();
      await tester.tap(find.text('Ghi nhận 1.543.500 đ'));
      await tester.pumpAndSettle();

      final frame =
          tester.widget<InventoryDialogFrame>(find.byType(InventoryDialogFrame));
      expect(frame.width, 520);
      expect(frame.showClose, isFalse);
      expect(find.text('Ghi nhận chiết khấu 1.543.500 đ?'), findsOneWidget);
    });

    testWidgets('dialog_title_uses_entered_amount', (tester) async {
      await pumpRebate(tester, const Size(1280, 800));
      await tester.enterText(
        find.byKey(const Key('rebate_doc_no_field')),
        'CK-AV-2611',
      );
      await tester.enterText(
        find.byKey(const Key('rebate_amount_field')),
        '1400000',
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('rebate_reason_field')),
        'NCC trừ hàng trả lại',
      );
      await tester.pump();
      await tester.tap(find.text('Ghi nhận 1.400.000 đ'));
      await tester.pumpAndSettle();

      expect(find.text('Ghi nhận chiết khấu 1.400.000 đ?'), findsOneWidget);
    });

    testWidgets('dialog_cancel_keeps_form', (tester) async {
      await pumpRebate(tester, const Size(1280, 800));
      await tester.enterText(
        find.byKey(const Key('rebate_doc_no_field')),
        'CK-AV-2611',
      );
      await tester.pump();
      await tester.tap(find.text('Ghi nhận 1.543.500 đ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Huỷ'));
      await tester.pumpAndSettle();

      expect(find.byType(InventoryDialogFrame), findsNothing);
      expect(rebates.recordCallCount, 0);
      expect(find.text('CK-AV-2611'), findsOneWidget);
    });

    testWidgets('dialog_confirm_calls_record', (tester) async {
      final navs = <String>[];
      await pumpRebate(tester, const Size(1280, 800), onNav: navs.add);
      await tester.enterText(
        find.byKey(const Key('rebate_doc_no_field')),
        'CK-AV-2611',
      );
      await tester.pump();
      await tester.tap(find.text('Ghi nhận 1.543.500 đ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ghi nhận'));
      await tester.pumpAndSettle();

      expect(rebates.recordCallCount, 1);
      expect(navs, contains('result'));
    });
  });

  group('iPhone P4 (390)', () {
    testWidgets('narrow_hero_amount_and_compare', (tester) async {
      await pumpRebate(tester, const Size(390, 844));
      expect(find.text('Số tiền ghi nhận '), findsNothing);
      expect(find.text('Đề xuất'), findsOneWidget);
      expect(find.text('Chênh'), findsOneWidget);
      expect(find.text('Bằng đề xuất'), findsOneWidget);
      expect(
        find.text(
          '3% × 51.450.000 đ tiền mua · đã mua 312 / 300 hộp · Công ty TNHH Thú y An Việt',
        ),
        findsOneWidget,
      );
    });

    testWidgets('narrow_diff_warn_and_reason_row', (tester) async {
      await pumpRebate(tester, const Size(390, 844));
      await tester.enterText(
        find.byKey(const Key('rebate_amount_field')),
        '1400000',
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('\u2212143.500 đ'), findsOneWidget);
      expect(find.textContaining('Lý do khác đề xuất'), findsOneWidget);
    });

    testWidgets('narrow_errors_under_group', (tester) async {
      await pumpRebate(tester, const Size(390, 844));
      await tester.tap(find.text('Ghi nhận 1.543.500 đ'));
      await tester.pumpAndSettle();
      expect(find.text('Nhập số chứng từ'), findsOneWidget);
    });

    testWidgets('narrow_date_row_opens_picker', (tester) async {
      await pumpRebate(tester, const Size(390, 844));
      await tester.tap(find.byKey(const Key('rebate_date_field')));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
    });

    testWidgets('narrow_alloc_bar_two_segments', (tester) async {
      await pumpRebate(tester, const Size(390, 844));
      final bar = find.byKey(const Key('rebate_alloc_bar_nob'));
      expect(bar, findsOneWidget);
      final expanded = find.descendant(
        of: bar,
        matching: find.byType(Expanded),
      );
      expect(expanded, findsNWidgets(2));
      final first = tester.widget<Expanded>(expanded.at(0));
      final second = tester.widget<Expanded>(expanded.at(1));
      expect(first.flex, 656064);
      expect(second.flex, 710736);
    });

    testWidgets('narrow_total_row', (tester) async {
      await pumpRebate(tester, const Size(390, 844));
      expect(find.text('Tổng'), findsOneWidget);
      expect(find.text('tồn 772.914 · giá vốn 770.586'), findsOneWidget);
    });

    testWidgets('narrow_single_button_with_amount', (tester) async {
      await pumpRebate(tester, const Size(390, 844));
      expect(find.text('Ghi nhận 1.543.500 đ'), findsOneWidget);
      expect(find.text('Hủy'), findsNothing);
      expect(find.text('Huỷ'), findsNothing);
    });

    testWidgets('narrow_submit_error_banner_above_button', (tester) async {
      rebates.recordError = const AppException(AppErrorCode.network);
      await pumpRebate(tester, const Size(390, 844));
      await tester.enterText(
        find.byKey(const Key('rebate_doc_no_field')),
        'CK-AV-2611',
      );
      await tester.pump();
      await tester.tap(find.text('Ghi nhận 1.543.500 đ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ghi nhận'));
      await tester.pumpAndSettle();

      expect(find.byType(VBanner), findsOneWidget);
      expect(
        find.text('Không ghi nhận được chiết khấu. Thử lại.'),
        findsOneWidget,
      );
    });

    testWidgets('narrow_confirm_sheet', (tester) async {
      await pumpRebate(tester, const Size(390, 844));
      await tester.enterText(
        find.byKey(const Key('rebate_doc_no_field')),
        'CK-AV-2611',
      );
      await tester.pump();
      await tester.tap(find.text('Ghi nhận 1.543.500 đ'));
      await tester.pumpAndSettle();

      expect(find.byType(InventoryDialogFrame), findsNothing);
      expect(find.text('Ghi nhận chiết khấu 1.543.500 đ?'), findsOneWidget);
      expect(find.text('Huỷ'), findsOneWidget);
      expect(find.text('Ghi nhận'), findsOneWidget);
    });

    testWidgets('narrow_not_reached_locked', (tester) async {
      programs.detail = _makeDetail(status: ProgramStatus.active);
      await pumpRebate(tester, const Size(390, 844));
      expect(find.byType(InventoryLocked), findsOneWidget);
      expect(find.text('Về chương trình'), findsOneWidget);
    });

    testWidgets('narrow_stale', (tester) async {
      rebates.recordError =
          const AppException(InventoryErrorCode.programNotReached);
      await pumpRebate(tester, const Size(390, 844));
      await tester.enterText(
        find.byKey(const Key('rebate_doc_no_field')),
        'CK-AV-2611',
      );
      await tester.pump();
      await tester.tap(find.text('Ghi nhận 1.543.500 đ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ghi nhận'));
      await tester.pumpAndSettle();

      expect(find.byType(InventoryStale), findsOneWidget);
      expect(find.text('Xem chương trình'), findsOneWidget);
    });

    testWidgets('narrow_loading', (tester) async {
      programs.pendingGet = Completer<ProgramDetail>();
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(
        _buildApp(
          initialLocation: '/warehouse/supplier-programs/av-rebate/rebate',
        ),
      );
      await tester.pump();
      expect(find.byType(InventoryLoading), findsOneWidget);
      programs.pendingGet!.complete(_makeDetail());
      await tester.pumpAndSettle();
    });

    testWidgets('narrow_load_error', (tester) async {
      programs.getError = const AppException(AppErrorCode.network);
      await pumpRebate(tester, const Size(390, 844));
      expect(find.byType(InventoryEmpty), findsOneWidget);
      expect(find.text('Không tải được chương trình'), findsOneWidget);
    });
  });
}
