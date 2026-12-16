import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/catalog/data/product_repository.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/pricing/data/sales_pricing_repository.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/data/models/sales_draft_list_page.dart';
import 'package:erp/features/sales/data/sales_draft_repository.dart';
import 'package:erp/features/sales/presentation/navigation/sales_draft_pick_result.dart';
import 'package:erp/features/sales/presentation/navigation/sales_typed_routes.dart';
import 'package:erp/features/sales/presentation/pages/sales_order_compose_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../iam/support/iam_test_session.dart';
import '../../partner/support/scripted_partner_repository.dart';
import '../support/fake_sales_draft_repository.dart';
import '../support/recording_sales_pricing_repository.dart';

class _EmptyProductRepository implements ProductRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<Object?> _emptyPartnerScript(String op, Map<String, Object?> args) async {
  return throw UnimplementedError(op);
}

SalesOrderDraftDto _draft({
  required String id,
  String customerName = 'Nguyễn Văn Hùng',
  String? phone = '0912345678',
  String? note = 'Giao trước 16:00',
  int totalMinor = 437000,
  String savedBy = 'user-demo',
  int lines = 1,
}) {
  return SalesOrderDraftDto(
    draftId: id,
    version: 1,
    status: SalesDraftStatus.active,
    storeId: 'store-demo',
    savedAt: DateTime.utc(2026, 11, 22, 3, 24),
    savedByActorId: savedBy,
    customer: CustomerSnapshotDto(
      customerId: 'cust-$id',
      displayName: customerName,
      phoneNumber: phone,
    ),
    orderNote: note,
    pricingPreviewToken: null,
    needsRevalidation: false,
    lines: List.generate(
      lines,
      (i) => SalesOrderDraftLineDto(
        lineId: 'line-$id-$i',
        productId: 'p-$i',
        productSku: 'SKU-$i',
        productName: 'Sản phẩm $i',
        productUnitId: 'u-$i',
        unitCode: 'CAI',
        unitName: 'Cái',
        quantity: const QuantityDto(quantityMicros: QuantityDto.scale),
        appliedUnitPrice: MoneyDto(amountMinor: totalMinor ~/ lines, currencyCode: 'VND'),
        lineTotal: MoneyDto(amountMinor: totalMinor ~/ lines, currencyCode: 'VND'),
        listUnitPrice: MoneyDto(amountMinor: totalMinor ~/ lines, currencyCode: 'VND'),
        needsRevalidation: false,
      ),
    ),
    total: MoneyDto(amountMinor: totalMinor, currencyCode: 'VND'),
  );
}

void main() {
  late FakeSalesDraftRepository draftRepo;

  setUp(() async {
    await GetIt.instance.reset();
    draftRepo = FakeSalesDraftRepository();
    GetIt.instance.registerSingleton<SalesDraftRepository>(draftRepo);
    GetIt.instance.registerSingleton<SessionController>(
      testSessionController(
        tenantId: 'tenant-demo',
        userId: 'user-demo',
        activeStoreId: 'store-demo',
      ),
    );
    GetIt.instance.registerSingleton<ProductRepository>(_EmptyProductRepository());
    GetIt.instance.registerSingleton<PartnerRepository>(
      ScriptedPartnerRepository(onCall: _emptyPartnerScript),
    );
    GetIt.instance.registerSingleton<SalesPricingRepository>(RecordingSalesPricingRepository());
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  Future<void> pumpDraftsApp(
    WidgetTester tester, {
    String initialLocation = '/host',
    ValueChanged<SalesDraftPickResult?>? onResult,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/host',
          builder: (context, state) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  final result = await const SalesDraftsRoute().push<SalesDraftPickResult?>(context);
                  onResult?.call(result);
                },
                child: const Text('OPEN_DRAFTS'),
              ),
            ),
          ),
        ),
        ...$appRoutes,
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        theme: VTheme.lightTheme,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openFromHost(WidgetTester tester) async {
    await tester.tap(find.text('OPEN_DRAFTS'));
    await tester.pumpAndSettle();
  }

  testWidgets('t0_tap_row_pops_existing', (tester) async {
    draftRepo.listItems = [_draft(id: 'd1')];
    SalesDraftPickResult? picked;
    await pumpDraftsApp(tester, onResult: (r) => picked = r);
    await openFromHost(tester);

    await tester.tap(find.text('Nguyễn Văn Hùng'));
    await tester.pumpAndSettle();

    expect(
      picked,
      isA<SalesDraftPickExisting>().having((r) => r.draftId, 'draftId', 'd1'),
    );
  });

  testWidgets('t0_create_pops_new', (tester) async {
    draftRepo.listItems = [_draft(id: 'd1')];
    SalesDraftPickResult? picked;
    await pumpDraftsApp(tester, onResult: (r) => picked = r);
    await openFromHost(tester);

    await tester.tap(find.byKey(const Key('btn_create_sales_draft')));
    await tester.pumpAndSettle();

    expect(picked, const SalesDraftPickNew());
  });

  testWidgets('t0_create_without_pop_opens_compose', (tester) async {
    draftRepo.listItems = [_draft(id: 'd1')];
    await pumpDraftsApp(tester, initialLocation: '/sales/drafts');

    await tester.tap(find.byKey(const Key('btn_create_sales_draft')));
    await tester.pumpAndSettle();

    expect(find.byType(SalesOrderComposePage), findsOneWidget);
  });

  testWidgets('t0_search_debounced_400', (tester) async {
    draftRepo.listItems = [_draft(id: 'd1')];
    await pumpDraftsApp(tester, initialLocation: '/sales/drafts');
    final before = draftRepo.listCalls.length;

    await tester.enterText(find.byType(TextField), 'hùng');
    await tester.pump(const Duration(milliseconds: 399));
    expect(draftRepo.listCalls.length, before);

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    expect(draftRepo.listCalls.length, before + 1);
    expect(draftRepo.listCalls.last.search, 'hùng');
  });

  testWidgets('t0_scope_all_sends_null', (tester) async {
    draftRepo.listItems = [_draft(id: 'd1')];
    await pumpDraftsApp(tester, initialLocation: '/sales/drafts');

    await tester.tap(find.text('Tất cả đơn nháp'));
    await tester.pumpAndSettle();

    expect(draftRepo.listCalls.last.createdByUserId, isNull);
  });

  testWidgets('t0_scroll_loads_more', (tester) async {
    final items = List.generate(
      25,
      (i) => _draft(id: 'd$i', customerName: 'Khách $i'),
    );
    draftRepo.onListPage = (call) {
      final isFirst = call.cursor == null;
      return SalesDraftListPage(
        items: (isFirst ? items : [_draft(id: 'd25', customerName: 'Khách 25')])
            .map((d) => SalesDraftListEntry(draft: d, createdByUserId: d.savedByActorId))
            .toList(),
        hasMore: isFirst,
        totalCount: 26,
        nextCursor: isFirst ? '25' : null,
      );
    };
    await pumpDraftsApp(tester, initialLocation: '/sales/drafts');

    await tester.drag(find.byKey(const Key('list_sales_drafts_mine')), const Offset(0, -4000));
    await tester.pumpAndSettle();

    expect(
      draftRepo.listCalls.where((c) => c.cursor == '25').length,
      1,
    );
  });

  testWidgets('t0_discard_confirm_cancels_and_toasts', (tester) async {
    draftRepo.listItems = [_draft(id: 'd1')];
    await pumpDraftsApp(tester, initialLocation: '/sales/drafts');

    await tester.drag(find.text('Nguyễn Văn Hùng'), const Offset(-200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_delete_draft_confirm')));
    await tester.pumpAndSettle();

    expect(draftRepo.cancelCalls.length, 1);
    expect(find.text('Đơn nháp của Nguyễn Văn Hùng đã được xóa.'), findsOneWidget);
  });

  testWidgets('t0_blocked_copy', (tester) async {
    draftRepo.listError = const AppException(
      'NO_PERMISSION',
      serverMessage: 'Forbidden',
    );
    await pumpDraftsApp(tester, initialLocation: '/sales/drafts');

    expect(find.text('Không thể mở đơn nháp'), findsOneWidget);
    expect(find.byKey(const Key('wgt_e01_u01_blocked')), findsOneWidget);
  });

  testWidgets('t0_empty_copy', (tester) async {
    draftRepo.listItems = const [];
    await pumpDraftsApp(tester, initialLocation: '/sales/drafts');

    expect(find.text('Chưa có đơn nháp'), findsOneWidget);
    expect(find.text('Các đơn được lưu nháp sẽ xuất hiện tại đây.'), findsOneWidget);
  });

  testWidgets('t0_no_result_clear', (tester) async {
    draftRepo.listItems = [_draft(id: 'd1')];
    await pumpDraftsApp(tester, initialLocation: '/sales/drafts');

    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text("Không có đơn nháp phù hợp với 'xyz'."), findsOneWidget);

    await tester.tap(find.text('Xóa tìm kiếm'));
    await tester.pumpAndSettle();

    expect(draftRepo.listCalls.last.search, isNull);
  });
}
