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
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_detail_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_list_page.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/supplier_compare_page.dart';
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
  @override
  Future<StockOverview> loadOverview() async => t7f1Overview();

  @override
  Future<StockDetail> loadDetail(String productId) async => t7f2Details[productId]!;
}

class _FakeRebateRepo extends Fake implements SupplierRebateRepository {
  SupplierCompare? result;
  Object? error;
  Completer<SupplierCompare>? completer;

  @override
  Future<SupplierCompare> compareSuppliers(String productId) async {
    if (completer != null) return completer!.future;
    if (error != null) throw error!;
    return result ?? t7f2CompareNob();
  }
}

Future<GoRouter> _pumpNarrowCompare(
  WidgetTester tester, {
  _FakeRebateRepo? repo,
  List<String>? pushed,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await getIt.reset();
  getIt
    ..registerSingleton<WarehouseHubRepository>(_FakeHubRepo())
    ..registerSingleton<StockRepository>(_FakeStockRepo())
    ..registerSingleton<SupplierRebateRepository>(repo ?? _FakeRebateRepo());
  addTearDown(() async => getIt.reset());

  final router = GoRouter(
    initialLocation: '/warehouse/stock/nob/suppliers',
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
              child: StockDetailPage(productId: state.pathParameters['productId']!),
            ),
            routes: [
              GoRoute(
                path: 'suppliers',
                builder: (_, state) => SupplierComparePage(
                  productId: state.pathParameters['productId']!,
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/warehouse/supplier-programs/:id',
        builder: (_, state) {
          pushed?.add(state.uri.toString());
          return const Scaffold(body: Text('Chi tiết chương trình'));
        },
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
  );
  if (repo?.completer != null) {
    await tester.pump();
  } else {
    await tester.pumpAndSettle();
  }
  return router;
}

void main() {
  group('SupplierComparePage narrow (390x844)', () {
    testWidgets('narrow_compare_cards', (tester) async {
      await _pumpNarrowCompare(tester);

      expect(find.text('So sánh nhà cung cấp'), findsOneWidget);
      expect(find.text('Nobivac DHPPi · giá theo hộp'), findsOneWidget);
      expect(
        find.text('Bình quân giá gốc / hộp · thanh ngắn hơn là rẻ hơn'),
        findsOneWidget,
      );
      expect(find.textContaining('Gần nhất 184.825 đ · 01/12'), findsOneWidget);
      expect(find.text('3 lần nhập · 250 hộp'), findsOneWidget);
      expect(find.text('Xem'), findsNWidgets(2));
      await tester.scrollUntilVisible(
        find.text('Mua lẻ / khác'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Rẻ nhất'), findsOneWidget);
      expect(find.textContaining('40 + 2 tặng hộp'), findsOneWidget);
      expect(find.text('Mua lẻ / khác'), findsOneWidget);
    });

    testWidgets('narrow_compare_view_program', (tester) async {
      final pushed = <String>[];
      await _pumpNarrowCompare(tester, pushed: pushed);
      await tester.tap(find.text('Xem').first);
      await tester.pumpAndSettle();
      expect(pushed, contains('/warehouse/supplier-programs/av-rebate'));
    });

    testWidgets('narrow_compare_resized_to_wide_opens_box', (tester) async {
      await _pumpNarrowCompare(tester);
      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('inventory_subroute_scrim')), findsOneWidget);
    });

    testWidgets('narrow_compare_loading', (tester) async {
      await _pumpNarrowCompare(
        tester,
        repo: _FakeRebateRepo()..completer = Completer<SupplierCompare>(),
      );
      expect(find.byType(InventoryLoading), findsOneWidget);
    });

    testWidgets('narrow_compare_empty', (tester) async {
      await _pumpNarrowCompare(
        tester,
        repo: _FakeRebateRepo()..result = t7f2CompareNob(empty: true),
      );
      expect(find.text('Chưa nhập sản phẩm này từ nhà cung cấp nào.'), findsOneWidget);
    });

    testWidgets('narrow_compare_error', (tester) async {
      await _pumpNarrowCompare(
        tester,
        repo: _FakeRebateRepo()..error = const AppException('NETWORK_ERROR'),
      );
      expect(find.text('Không tải được so sánh'), findsOneWidget);
    });
  });
}
