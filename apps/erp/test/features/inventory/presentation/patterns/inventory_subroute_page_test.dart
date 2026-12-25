import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/dashboard/presentation/widgets/erp_bottom_navigation.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/stock/stock_repository.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_list_page.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/inventory_router_harness.dart';

class _CountingStockRepo extends Fake implements StockRepository {
  int detailCalls = 0;

  @override
  Future<StockOverview> loadOverview() async => StockOverview(
        asOf: DateTime(2026, 12, 1, 9, 41),
        warehouseName: 'Kho chính',
        products: const [
          StockOverviewItem(
            productId: 'nob',
            name: 'Nobivac DHPPi',
            code: 'SP-000184',
            barcode: '8938500001012',
            uom: 'hộp',
            isLotTracked: true,
            physical: 120,
            available: 120,
            hasNearExpiry: true,
            threshold: 30,
            targetLevel: 80,
          ),
        ],
      );

  @override
  Future<StockDetail> loadDetail(String productId) async {
    detailCalls++;
    return StockDetail(
      asOf: DateTime(2026, 12, 1, 9, 41),
      warehouseName: 'Kho chính',
      isOwner: true,
      productId: productId,
      name: 'Nobivac DHPPi',
      code: 'SP-000184',
      uom: 'hộp',
      isLotTracked: true,
      physical: 120,
      available: 120,
      expiredQuantity: 0,
      threshold: 30,
      target: 80,
    );
  }
}

class _BoxBody extends StatefulWidget {
  const _BoxBody({
    required this.onMount,
    this.onScope,
  });

  final VoidCallback onMount;
  final ValueChanged<InventorySubrouteScope?>? onScope;

  @override
  State<_BoxBody> createState() => _BoxBodyState();
}

class _BoxBodyState extends State<_BoxBody> {
  @override
  void initState() {
    super.initState();
    widget.onMount();
  }

  @override
  Widget build(BuildContext context) {
    final scope = InventorySubrouteScope.maybeOf(context);
    widget.onScope?.call(scope);
    return Scaffold(
      body: Column(
        children: [
          Text('scope:${scope?.isDialog}'),
          ElevatedButton(
            onPressed: () => context.push('/warehouse/reports/stock/nob?back=stock'),
            child: const Text('Xem thẻ kho'),
          ),
          ElevatedButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const AlertDialog(title: Text('Dialog trên hộp')),
            ),
            child: const Text('Mở hộp thoại'),
          ),
          IconButton(
            tooltip: 'Đóng hộp',
            onPressed: () {},
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}

GoRouter _buildMiniRouter({
  required VoidCallback onMount,
  ValueChanged<InventorySubrouteScope?>? onScope,
}) {
  return GoRouter(
    initialLocation: '/warehouse/stock',
    routes: [
      ShellRoute(
        builder: (context, state, child) => Scaffold(
          body: Row(
            children: [
              SizedBox(
                width: 84,
                child: ElevatedButton(
                  key: const Key('side_nav_btn'),
                  onPressed: () {},
                  child: const Text('Nav'),
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
        routes: [
          GoRoute(
            path: '/warehouse/stock',
            builder: (_, _) => const SizedBox(
              key: Key('stock_table_bg'),
              child: Text('Bảng tồn kho'),
            ),
            routes: [
              GoRoute(
                path: ':productId',
                pageBuilder: (context, state) => InventorySubroutePage(
                  key: state.pageKey,
                  name: 'warehouse.stock.detail',
                  maxWidth: 900,
                  child: _BoxBody(onMount: onMount, onScope: onScope),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/warehouse/stock-policy/product/:productId',
            pageBuilder: (context, state) => InventorySubroutePage(
              key: state.pageKey,
              name: 'warehouse.stock_policy.product',
              maxWidth: 560,
              child: Scaffold(
                body: Center(
                  child: ElevatedButton(
                    key: const Key('upper_box_close'),
                    onPressed: () => context.pop(true),
                    child: const Text('Hộp 560'),
                  ),
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/warehouse/reports/stock/:productId',
            builder: (context, _) => Scaffold(
              body: Column(
                children: [
                  const Text('Trang thẻ kho'),
                  ElevatedButton(
                    key: const Key('report_back_btn'),
                    onPressed: () => context.pop(),
                    child: const Text('Quay lại'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

void main() {
  group('InventorySubroutePage', () {
    testWidgets('box_covers_side_nav_1280', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      InventorySubrouteScope? seenScope;
      var mounts = 0;
      final router = _buildMiniRouter(
        onMount: () => mounts++,
        onScope: (s) => seenScope = s,
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();

      router.push('/warehouse/stock/nob');
      await tester.pumpAndSettle();

      expect(seenScope?.isDialog, isTrue);
      final scrimRect = tester.getRect(find.byKey(const Key('inventory_subroute_scrim')));
      expect(scrimRect, const Rect.fromLTWH(0, 0, 1280, 800));
      expect(find.byKey(const Key('stock_table_bg')), findsOneWidget);
      expect(
        find.byKey(const Key('side_nav_btn')).hitTestable(),
        findsNothing,
      );
      expect(mounts, 1);
    });

    testWidgets('box_tooltip_hover_in_and_out', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = _buildMiniRouter(onMount: () {});
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();
      router.push('/warehouse/stock/nob');
      await tester.pumpAndSettle();

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byTooltip('Đóng hộp')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Đóng hộp'), findsOneWidget);

      await mouse.moveTo(Offset.zero);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Đóng hộp'), findsNothing);
    });

    testWidgets('box_size_and_height', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = _buildMiniRouter(onMount: () {});
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();
      router.push('/warehouse/stock/nob');
      await tester.pumpAndSettle();

      final boxRect = tester.getRect(find.byType(_BoxBody));
      expect(boxRect.width, 900);
      expect(boxRect.height, lessThanOrEqualTo(800 - 48));
    });

    testWidgets('box_push_shell_route_then_back', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var mounts = 0;
      final router = _buildMiniRouter(onMount: () => mounts++);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();
      router.push('/warehouse/stock/nob');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Xem thẻ kho'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Trang thẻ kho').hitTestable(), findsOneWidget);
      expect(find.byType(_BoxBody, skipOffstage: false), findsOneWidget);
      expect(find.byType(_BoxBody).hitTestable(), findsNothing);

      await tester.tap(find.byKey(const Key('report_back_btn')));
      await tester.pumpAndSettle();

      expect(find.byType(_BoxBody).hitTestable(), findsOneWidget);
      expect(mounts, 1);
    });

    testWidgets('scrim_tap_and_escape_close', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = _buildMiniRouter(onMount: () {});
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();

      router.push('/warehouse/stock/nob');
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/warehouse/stock');

      router.push('/warehouse/stock/nob');
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/warehouse/stock');
    });

    testWidgets('dialog_over_box', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = _buildMiniRouter(onMount: () {});
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();
      router.push('/warehouse/stock/nob');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mở hộp thoại'));
      await tester.pumpAndSettle();
      expect(find.text('Dialog trên hộp').hitTestable(), findsOneWidget);
    });

    testWidgets('narrow_full_page', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      InventorySubrouteScope? seenScope;
      final router = _buildMiniRouter(
        onMount: () {},
        onScope: (s) => seenScope = s,
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();
      router.push('/warehouse/stock/nob');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('inventory_subroute_scrim')), findsNothing);
      expect(seenScope?.isDialog, isFalse);
      expect(find.byType(ErpBottomNavigation), findsNothing);
    });

    testWidgets('resize_box_to_page_keeps_state', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var mounts = 0;
      final router = _buildMiniRouter(onMount: () => mounts++);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();
      router.push('/warehouse/stock/nob');
      await tester.pumpAndSettle();
      final stateBefore = tester.state(find.byType(_BoxBody));

      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      final stateAfter = tester.state(find.byType(_BoxBody));

      expect(identical(stateBefore, stateAfter), isTrue);
      expect(mounts, 1);
    });

    testWidgets('box_over_box_keeps_lower_painted', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = _buildMiniRouter(onMount: () {});
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();
      router.push('/warehouse/stock/nob');
      await tester.pumpAndSettle();

      router.push('/warehouse/stock-policy/product/nob');
      await tester.pumpAndSettle();

      // Hộp trên hit-test được
      expect(find.byKey(const Key('upper_box_close')).hitTestable(), findsOneWidget);
      // Hộp dưới vẫn được vẽ (không Offstage), nằm trong màn hình, nhưng không hit-test được
      final lowerFinder = find.byType(_BoxBody);
      expect(lowerFinder, findsOneWidget);
      expect(lowerFinder.hitTestable(), findsNothing);
      final lowerRect = tester.getRect(lowerFinder);
      expect(lowerRect.width, 900);
      expect(const Rect.fromLTWH(0, 0, 1280, 800).overlaps(lowerRect), isTrue);

      await tester.tap(find.byKey(const Key('upper_box_close')));
      await tester.pumpAndSettle();
      expect(find.byType(_BoxBody).hitTestable(), findsOneWidget);
    });

    testWidgets('shell_route_over_box_hides_box', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = _buildMiniRouter(onMount: () {});
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();
      router.push('/warehouse/stock/nob');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Xem thẻ kho'));
      await tester.pumpAndSettle();

      // Route thường đè lên -> hộp dưới bị ẩn (Offstage)
      expect(find.byType(_BoxBody), findsNothing);
      expect(find.byType(_BoxBody, skipOffstage: false), findsOneWidget);
    });
  });

  group('Real appRouter integration', () {
    setUp(() async {
      await setUpInventoryRouterTest();
    });

    tearDown(() async {
      await tearDownInventoryRouterTest();
    });

    testWidgets('real_router_box_covers_shell_and_keeps_table', (tester) async {
      final repo = _CountingStockRepo();
      getIt.unregister<StockRepository>();
      getIt.registerSingleton<StockRepository>(repo);

      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock/nob',
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('inventory_subroute_scrim')), findsOneWidget);
      expect(find.byType(StockListPage), findsOneWidget);
      expect(repo.detailCalls, 1);
      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/warehouse/stock/nob',
      );
    });

    testWidgets('top_inset_aligns_top', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = GoRouter(
        initialLocation: '/box',
        routes: [
          GoRoute(
            path: '/box',
            pageBuilder: (_, s) => InventorySubroutePage<void>(
              key: s.pageKey,
              maxWidth: 960,
              topInset: 88,
              child: const SizedBox(
                key: Key('top_inset_box_child'),
                height: 900,
                child: Text('Nội dung hộp'),
              ),
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();

      final rect = tester.getRect(find.byKey(const Key('top_inset_box_child')));
      expect(rect.top, 88);
      expect(rect.height, 800 - 88 - 32);
      expect(rect.bottom, 768);
    });
  });
}
