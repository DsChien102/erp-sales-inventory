import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/stock/stock_repository.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_models.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_repository.dart';
import 'package:erp/features/inventory/logic/stock/stock_detail_view.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_detail_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_list_page.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/supplier_compare_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/t7f1_samples.dart';

class _FakeHubRepo extends Fake implements WarehouseHubRepository {
  @override
  WarehouseHubSummary? get lastSummary => t7f1HubSummary();

  @override
  Future<WarehouseHubSummary> getSummary() async => t7f1HubSummary();
}

class _FakeStockRepo extends Fake implements StockRepository {
  int detailCalls = 0;

  @override
  Future<StockOverview> loadOverview() async => t7f1Overview();

  @override
  Future<StockDetail> loadDetail(String productId) async {
    detailCalls++;
    return t7f2Details[productId]!;
  }
}

class _FakeRebateRepo extends Fake implements SupplierRebateRepository {
  SupplierCompare? result;
  Object? error;
  Completer<SupplierCompare>? completer;
  int compareCalls = 0;

  @override
  Future<SupplierCompare> compareSuppliers(String productId) async {
    compareCalls++;
    if (completer != null) return completer!.future;
    if (error != null) throw error!;
    return result ?? t7f2CompareNob();
  }
}

Future<({GoRouter router, _FakeStockRepo stockRepo, _FakeRebateRepo rebateRepo})>
    _pumpCompareWide(
  WidgetTester tester, {
  String initialLocation = '/warehouse/stock/nob',
  StockDetailView initialView = StockDetailView.detail,
  _FakeRebateRepo? rebateRepo,
  List<String>? pushed,
}) async {
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final stockRepo = _FakeStockRepo();
  final rRepo = rebateRepo ?? _FakeRebateRepo();

  await getIt.reset();
  getIt
    ..registerSingleton<WarehouseHubRepository>(_FakeHubRepo())
    ..registerSingleton<StockRepository>(stockRepo)
    ..registerSingleton<SupplierRebateRepository>(rRepo);
  addTearDown(() async => getIt.reset());

  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/warehouse/stock',
        builder: (_, _) => const StockListPage(),
        routes: [
          GoRoute(
            path: ':productId',
            pageBuilder: (_, state) => InventorySubroutePage(
              key: state.pageKey,
              maxWidth: 900,
              child: StockDetailPage(
                productId: state.pathParameters['productId']!,
                initialView:
                    state.uri.queryParameters['view'] == 'suppliers'
                        ? StockDetailView.suppliers
                        : initialView,
              ),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/warehouse/supplier-programs/new',
        builder: (context, state) {
          pushed?.add(state.uri.toString());
          return Scaffold(
            body: ElevatedButton(
              onPressed: () => context.pop(),
              child: const Text('Xong thêm ưu đãi'),
            ),
          );
        },
      ),
      GoRoute(
        path: '/warehouse/supplier-programs/:id',
        builder: (context, state) {
          pushed?.add(state.uri.toString());
          return Scaffold(
            body: ElevatedButton(
              onPressed: () => context.pop(),
              child: const Text('Đóng chương trình'),
            ),
          );
        },
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
  );
  if (rRepo.completer != null) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  } else {
    await tester.pumpAndSettle();
  }
  return (router: router, stockRepo: stockRepo, rebateRepo: rRepo);
}

void main() {
  group('SupplierCompareWide (1280x800)', () {
    testWidgets('web_compare_single_scrim', (tester) async {
      final ctx = await _pumpCompareWide(tester);
      expect(ctx.stockRepo.detailCalls, 1);

      await tester.tap(find.text('So sánh nhà cung cấp'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('inventory_subroute_scrim')), findsOneWidget);
      expect(find.text('Chi tiết tồn'), findsOneWidget);
      expect(find.text('So sánh nhà cung cấp'), findsOneWidget);
      expect(find.text('Nobivac DHPPi · SP-000184 · giá theo hộp'), findsOneWidget);
      expect(find.text('Đóng'), findsOneWidget);
      expect(find.text('Xem thẻ kho'), findsNothing);

      await tester.tap(find.byKey(const Key('stock_detail_back_to_detail')));
      await tester.pumpAndSettle();
      expect(ctx.stockRepo.detailCalls, 1);
      expect(find.text('Xem thẻ kho'), findsOneWidget);
    });

    testWidgets('web_compare_rows', (tester) async {
      await _pumpCompareWide(tester, initialView: StockDetailView.suppliers);
      expect(find.byType(SupplierCompareWide), findsOneWidget);
      expect(find.text('184.825 đ'), findsOneWidget);
      expect(find.text('01/12'), findsOneWidget);
      expect(find.text('182.916 đ'), findsOneWidget);
      expect(find.textContaining('+0,8%'), findsOneWidget);
      expect(find.text('250 hộp'), findsOneWidget);
      expect(find.text('3 lần nhập'), findsOneWidget);
      expect(find.text('Chiết khấu đạt mốc · An Việt 2026'), findsOneWidget);
      expect(find.text('Đạt mốc'), findsOneWidget);
      expect(find.text('312 / 300 hộp'), findsOneWidget);
      expect(find.text('Xem chương trình'), findsNWidgets(2));
      expect(find.text('Đang có chương trình khác: Giảm theo bậc Amox · Minh Dũng'), findsOneWidget);
      expect(find.text('Rẻ nhất'), findsOneWidget);
      expect(find.text('Thấp nhất'), findsOneWidget);
      expect(find.text('40 + 2 hộp'), findsOneWidget);
      expect(find.text('1 lần nhập · có tặng'), findsOneWidget);
      expect(find.text('Chưa có ưu đãi'), findsOneWidget);
      expect(find.text('Thêm ưu đãi'), findsOneWidget);
    });

    testWidgets('web_compare_note', (tester) async {
      await _pumpCompareWide(tester, initialView: StockDetailView.suppliers);
      expect(
        find.text('Rẻ nhất tính theo bình quân giá gốc các lần nhập. "Mua lẻ / khác" là hàng nhập không gắn nhà cung cấp.'),
        findsOneWidget,
      );
    });

    testWidgets('web_compare_view_program', (tester) async {
      final pushed = <String>[];
      await _pumpCompareWide(
        tester,
        initialView: StockDetailView.suppliers,
        pushed: pushed,
      );
      await tester.tap(find.text('Xem chương trình').first);
      await tester.pumpAndSettle();
      expect(pushed, contains('/warehouse/supplier-programs/av-rebate'));
      expect(find.text('Đóng chương trình').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Đóng chương trình'));
      await tester.pumpAndSettle();
      expect(find.byType(SupplierCompareWide).hitTestable(), findsOneWidget);
    });

    testWidgets('web_compare_add_offer_reloads', (tester) async {
      final pushed = <String>[];
      final ctx = await _pumpCompareWide(
        tester,
        initialView: StockDetailView.suppliers,
        pushed: pushed,
      );
      expect(ctx.rebateRepo.compareCalls, 1);
      await tester.tap(find.text('Thêm ưu đãi'));
      await tester.pumpAndSettle();
      expect(pushed, contains('/warehouse/supplier-programs/new?supplierId=vm&productId=nob'));
      await tester.tap(find.text('Xong thêm ưu đãi'));
      await tester.pumpAndSettle();
      expect(ctx.rebateRepo.compareCalls, 2);
    });

    testWidgets('web_compare_empty', (tester) async {
      await _pumpCompareWide(
        tester,
        initialView: StockDetailView.suppliers,
        rebateRepo: _FakeRebateRepo()..result = t7f2CompareNob(empty: true),
      );
      expect(find.text('Chưa nhập sản phẩm này từ nhà cung cấp nào'), findsOneWidget);
      expect(find.text('So sánh sẽ có sau phiếu nhận đầu tiên.'), findsOneWidget);
    });

    testWidgets('web_compare_error_retry', (tester) async {
      final repo = _FakeRebateRepo()..error = const AppException('NETWORK_ERROR');
      await _pumpCompareWide(
        tester,
        initialView: StockDetailView.suppliers,
        rebateRepo: repo,
      );
      expect(find.text('Không tải được so sánh'), findsOneWidget);
      repo.error = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Rẻ nhất'), findsOneWidget);
    });

    testWidgets('masked_compare_no_cheapest', (tester) async {
      await _pumpCompareWide(
        tester,
        initialView: StockDetailView.suppliers,
        rebateRepo: _FakeRebateRepo()..result = t7f2CompareNob(masked: true),
      );
      expect(find.text('Rẻ nhất'), findsNothing);
    });
  });
}
