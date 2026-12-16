import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/dashboard/presentation/widgets/erp_bottom_navigation.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/stock/stock_repository.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_repository.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_frame.dart';
import 'package:erp/features/inventory/presentation/stock_policy/stock_policy_page.dart';
import 'package:erp/features/inventory/presentation/stock_policy/stock_policy_wide.dart';
import 'package:erp/features/inventory/presentation/stock_policy/stock_threshold_single_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_router_harness.dart';
import '../../support/t7f1_samples.dart';
import '../../support/t7f3_fake_repo.dart';

class _CountingStockRepo extends Fake implements StockRepository {
  int detailCalls = 0;

  @override
  Future<StockOverview> loadOverview() async => t7f1Overview();

  @override
  Future<StockDetail> loadDetail(String productId) async {
    detailCalls++;
    return t7f2Details[productId] ?? t7f2Details['amx']!;
  }
}

void main() {
  late FakeT7F3PolicyRepository policyRepo;

  setUp(() async {
    await setUpInventoryRouterTest();
    policyRepo = FakeT7F3PolicyRepository();
    getIt.unregister<StockPolicyRepository>();
    getIt.registerSingleton<StockPolicyRepository>(policyRepo);
  });

  tearDown(() async {
    await tearDownInventoryRouterTest();
  });

  group('StockPolicyRoutes', () {
    testWidgets('tab_route_wide_in_frame', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      expect(find.byType(WarehouseWebFrame), findsOneWidget);
      expect(find.byType(StockPolicyWide), findsOneWidget);
      expect(find.byType(VAppBar), findsNothing);
    });

    testWidgets('tab_route_query_expiry', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy?tab=expiry',
      );
      await tester.pumpAndSettle();

      expect(find.text('Số ngày cận hạn mặc định'), findsOneWidget);
    });

    testWidgets('route_has_no_bottom_tabs_390', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      expect(find.byType(StockPolicyPage), findsOneWidget);
      expect(find.byType(ErpBottomNavigation), findsNothing);
      expect(find.text('Chính sách tồn & cận hạn'), findsOneWidget);
    });

    testWidgets('go_opens_tab_and_box', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy/product/amx',
      );
      await tester.pumpAndSettle();

      expect(find.byType(StockPolicyWide), findsOneWidget);
      expect(find.byType(StockThresholdSinglePage), findsOneWidget);
      expect(find.byKey(const Key('inventory_subroute_scrim')), findsOneWidget);
      expect(find.text('Amox 500'), findsWidgets);
    });

    testWidgets('push_from_detail_stacks_560', (tester) async {
      final stockRepo = _CountingStockRepo();
      getIt.unregister<StockRepository>();
      getIt.registerSingleton<StockRepository>(stockRepo);

      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock/amx',
      );
      await tester.pumpAndSettle();
      expect(stockRepo.detailCalls, 1);

      await tester.tap(find.byKey(const Key('stock_detail_threshold')));
      await tester.pumpAndSettle();

      // Hộp 560 trên cùng, không dựng StockPolicyWide
      expect(find.byType(StockThresholdSinglePage), findsOneWidget);
      expect(find.byType(StockPolicyWide), findsNothing);

      // Hộp 900 vẫn được vẽ (không Offstage) nhưng không hit-test được
      final detailClose = find.byKey(const Key('stock_detail_close'));
      expect(detailClose, findsOneWidget);
      expect(detailClose.hitTestable(), findsNothing);
      final detailRect = tester.getRect(detailClose);
      expect(const Rect.fromLTWH(0, 0, 1280, 800).overlaps(detailRect), isTrue);

      // Esc đóng hộp 560 trước, hộp 900 còn
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(StockThresholdSinglePage), findsNothing);
      expect(detailClose.hitTestable(), findsOneWidget);

      // Mở lại và Lưu -> làm mới chi tiết tồn
      await tester.tap(find.byKey(const Key('stock_detail_threshold')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('threshold_dialog_save_btn')));
      await tester.pumpAndSettle();
      expect(find.byType(StockThresholdSinglePage), findsNothing);
      expect(detailClose.hitTestable(), findsOneWidget);
      expect(stockRepo.detailCalls, 2);
    });

    testWidgets('narrow_single_full_page', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy/product/amx',
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(StockThresholdSinglePage),
          matching: find.byType(VAppBar),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(StockThresholdSinglePage),
          matching: find.text('Amox 500'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(StockThresholdSinglePage),
          matching: find.text('Ngưỡng tồn'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('inventory_subroute_scrim')), findsNothing);
    });

    testWidgets('setup_area_redirects_to_stock_policy', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/area/setup',
      );
      await tester.pumpAndSettle();

      expect(find.byType(StockPolicyPage), findsOneWidget);
      expect(appRouter.routeInformationProvider.value.uri.path, '/warehouse/stock-policy');
    });
  });
}
