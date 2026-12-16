import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_models.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_view.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_slip.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/rebate_result_page.dart';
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

ProgramDetail _recordedDetail({int inventoryPartVnd = 772914}) {
  return ProgramDetail(
    row: ProgramRow(
      id: 'av-rebate',
      name: 'Chiết khấu đạt mốc · An Việt 2026',
      supplierId: 'sup-av',
      supplierName: 'Công ty TNHH Thú y An Việt',
      kind: ProgramKind.volumeRebate,
      status: ProgramStatus.recorded,
      startedOn: DateTime(2026, 1, 1),
      productIds: const ['nob', 'amx'],
      productCount: 2,
      commonUom: 'hộp',
      tiers: const [],
      targetQty: 300,
      rebatePercent: 3,
      progressQty: 312,
    ),
    revision: 2,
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
    rebate: RecordedRebate(
      rebateId: 'reb-1',
      documentNo: 'CK-AV-2611',
      documentDate: DateTime(2026, 12, 1),
      baseAmountVnd: 51450000,
      proposedAmountVnd: 1543500,
      rebateAmountVnd: 1543500,
      inventoryPartVnd: inventoryPartVnd,
      cogsPartVnd: 770586,
      recordedAt: DateTime(2026, 12, 1, 9, 41),
      recordedByName: 'Minh',
      allocations: const [
        RebateAllocation(
          productId: 'nob',
          name: 'Nobivac DHPPi',
          uom: 'hộp',
          paidQty: 250,
          onHandQty: 120,
          rebatePartVnd: 1366800,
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
          onHandQty: 41,
          rebatePartVnd: 176700,
          inventoryPartVnd: 116850,
          cogsPartVnd: 59850,
          avgCostBefore: 95500,
          avgCostAfter: 92650,
        ),
      ],
    ),
  );
}

Widget _buildRouterApp({
  required bool isDialog,
  RebateRecorded? recorded,
  List<String>? navs,
}) {
  final router = GoRouter(
    initialLocation: '/warehouse/supplier-programs/av-rebate/rebate/result',
    routes: [
      GoRoute(
        path: '/warehouse',
        builder: (context, state) {
          navs?.add('warehouse');
          return const Scaffold(body: Text('WAREHOUSE'));
        },
      ),
      GoRoute(
        path: '/warehouse/supplier-programs/:id',
        builder: (context, state) {
          navs?.add('detail');
          return const Scaffold(body: Text('DETAIL'));
        },
        routes: [
          GoRoute(
            path: 'rebate/result',
            builder: (context, state) {
              final page = RebateResultPage(
                programId: state.pathParameters['id']!,
                recorded: recorded,
              );
              if (!isDialog) return page;
              return InventorySubrouteScope(
                isDialog: true,
                maxWidth: 600,
                child: Scaffold(body: Center(child: page)),
              );
            },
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

  setUp(() async {
    await getIt.reset();
    programs = _FakeSupplierProgramRepository(_recordedDetail());
    getIt.registerSingleton<SupplierProgramRepository>(programs);
  });

  tearDown(() async {
    await getIt.reset();
  });

  group('Web dialog result (1280)', () {
    testWidgets('dialog_600_title_sentence', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(_buildRouterApp(isDialog: true));
      await tester.pumpAndSettle();

      final frame =
          tester.widget<InventoryDialogFrame>(find.byType(InventoryDialogFrame));
      expect(frame.width, 600);
      expect(find.text('Đã ghi nhận chiết khấu'), findsOneWidget);
      expect(
        find.text(
          '1.543.500 đ từ Công ty TNHH Thú y An Việt cho chương trình "Chiết khấu đạt mốc · An Việt 2026".',
        ),
        findsOneWidget,
      );
    });

    testWidgets('dialog_two_numbers', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(_buildRouterApp(isDialog: true));
      await tester.pumpAndSettle();

      expect(find.text('Giảm giá trị tồn'), findsOneWidget);
      expect(find.text('772.914 đ'), findsOneWidget);
      expect(find.text('Giảm giá vốn hàng đã bán'), findsOneWidget);
      expect(find.text('770.586 đ'), findsOneWidget);
    });

    testWidgets('dialog_table_cols_with_decrease', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(_buildRouterApp(isDialog: true));
      await tester.pumpAndSettle();

      expect(find.text('TỒN KHO ĐÃ ĐỔI'), findsOneWidget);
      expect(find.text('Bình quân cũ (đ/hộp)'), findsOneWidget);
      expect(find.text('Bình quân mới'), findsOneWidget);
      expect(find.text('Giảm'), findsOneWidget);
      expect(find.text('\u22125.467'), findsOneWidget);
      expect(find.text('\u22122.850'), findsOneWidget);
    });

    testWidgets('dialog_stock_changed_note', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        _buildRouterApp(
          isDialog: true,
          recorded: const RebateRecorded(previewInventoryTotal: 700000),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Tồn đã đổi từ lúc xem trước, số đã tính lại theo tồn hiện tại.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('dialog_doc_row', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(_buildRouterApp(isDialog: true));
      await tester.pumpAndSettle();

      expect(find.text('Chứng từ'), findsOneWidget);
      expect(find.text('CK-AV-2611 · 01/12/2026'), findsOneWidget);
    });

    testWidgets('dialog_close_pops', (tester) async {
      final navs = <String>[];
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(_buildRouterApp(isDialog: true, navs: navs));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Đóng'));
      await tester.pumpAndSettle();
      expect(navs, contains('detail'));
    });

    testWidgets('dialog_ve_kho_goes_warehouse', (tester) async {
      final navs = <String>[];
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(_buildRouterApp(isDialog: true, navs: navs));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Về Kho'));
      await tester.pumpAndSettle();
      expect(navs, contains('warehouse'));
    });

    testWidgets('dialog_loading', (tester) async {
      programs.pendingGet = Completer<ProgramDetail>();
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(_buildRouterApp(isDialog: true));
      await tester.pump();

      expect(find.text('Kết quả ghi nhận chiết khấu'), findsOneWidget);
      expect(find.byType(VSkeleton), findsWidgets);
      programs.pendingGet!.complete(_recordedDetail());
      await tester.pumpAndSettle();
    });

    testWidgets('dialog_error_retry', (tester) async {
      programs.getError = const AppException(AppErrorCode.network);
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(_buildRouterApp(isDialog: true));
      await tester.pumpAndSettle();

      expect(find.text('Không tải được kết quả chiết khấu'), findsOneWidget);
      programs.getError = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Đã ghi nhận chiết khấu'), findsOneWidget);
    });

    testWidgets('toast_once_when_recorded', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        _buildRouterApp(
          isDialog: true,
          recorded: const RebateRecorded(previewInventoryTotal: 772914),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Đã ghi nhận chiết khấu 1.543.500 đ · bình quân 2 sản phẩm đã giảm',
        ),
        findsOneWidget,
      );
    });

    testWidgets('no_toast_without_flag', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(_buildRouterApp(isDialog: true));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('bình quân 2 sản phẩm đã giảm'),
        findsNothing,
      );
    });
  });

  group('iPhone slip result (390)', () {
    testWidgets('slip_amount_and_two_boxes', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(_buildRouterApp(isDialog: false));
      await tester.pumpAndSettle();

      expect(find.byType(InventorySlip), findsOneWidget);
      expect(find.text('Số tiền ghi nhận'), findsOneWidget);
      expect(find.text('1.543.500 đ'), findsOneWidget);
      expect(find.text('Giảm giá trị tồn'), findsOneWidget);
      expect(find.text('Giảm giá vốn đã bán'), findsOneWidget);
    });

    testWidgets('slip_avg_strike_to_new', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(_buildRouterApp(isDialog: false));
      await tester.pumpAndSettle();

      expect(find.text('Giá vốn đã đổi'), findsOneWidget);
      expect(find.text('Bình quân · hộp'), findsNWidgets(2));
      final oldPrice = tester.widget<Text>(find.text('185.000'));
      expect(oldPrice.style?.decoration, TextDecoration.lineThrough);
      expect(find.text('179.533'), findsOneWidget);
    });

    testWidgets('slip_meta_doc_date', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(_buildRouterApp(isDialog: false));
      await tester.pumpAndSettle();

      expect(find.text('Chứng từ'), findsOneWidget);
      expect(find.text('CK-AV-2611'), findsOneWidget);
      expect(find.text('Ngày chứng từ'), findsOneWidget);
      expect(find.text('01/12/2026'), findsOneWidget);
    });

    testWidgets('slip_stock_changed_line', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(
        _buildRouterApp(
          isDialog: false,
          recorded: const RebateRecorded(previewInventoryTotal: 700000),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Tồn đã đổi từ lúc xem trước, số đã tính lại theo tồn hiện tại.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('slip_buttons', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(_buildRouterApp(isDialog: false));
      await tester.pumpAndSettle();

      expect(find.text('Về Kho'), findsOneWidget);
      expect(find.text('Xem chương trình'), findsOneWidget);
    });

    testWidgets('narrow_loading_no_close', (tester) async {
      programs.pendingGet = Completer<ProgramDetail>();
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(_buildRouterApp(isDialog: false));
      await tester.pump();

      expect(find.byType(InventoryLoading), findsOneWidget);
      expect(find.byTooltip('Đóng'), findsNothing);
      programs.pendingGet!.complete(_recordedDetail());
      await tester.pumpAndSettle();
    });

    testWidgets('narrow_error', (tester) async {
      programs.getError = const AppException(AppErrorCode.network);
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(_buildRouterApp(isDialog: false));
      await tester.pumpAndSettle();

      expect(find.byType(InventoryEmpty), findsOneWidget);
      expect(find.text('Không tải được kết quả chiết khấu'), findsOneWidget);
    });
  });
}
