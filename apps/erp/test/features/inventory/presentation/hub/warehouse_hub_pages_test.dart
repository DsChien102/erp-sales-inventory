import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_hub_cubit.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_hub_page.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockHubRepo extends Mock implements WarehouseHubRepository {}

void main() {
  late _MockHubRepo repo;

  final activeSummary = WarehouseHubSummary(
    activated: true,
    warehouseName: 'Kho chính',
    productCount: 8,
    asOf: DateTime(2026, 12, 1, 9, 41),
    problems: const WarehouseAttention(
      count: 4,
      text: '1 hết hàng · 2 tồn thấp · 1 có lô hết hạn · 1 có lô cận hạn',
    ),
    openStocktakes: 2,
    programsReached: 1,
    costPeriodToClose: DateTime(2026, 11, 1),
    costRunsPending: 1,
    costRunsTodo: 1,
  );

  const notActivatedSummary = WarehouseHubSummary(
    activated: false,
    warehouseName: 'Kho chính',
    productCount: 0,
  );

  setUp(() {
    repo = _MockHubRepo();
    when(() => repo.lastSummary).thenReturn(null);
  });

  Future<String?> pumpHub(
    WidgetTester tester, {
    required WarehouseHubRepository repository,
    Size size = const Size(390, 844),
    void Function(String route)? onNavigate,
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    String? lastLocation;
    final router = GoRouter(
      initialLocation: '/warehouse',
      routes: [
        GoRoute(
          path: '/warehouse',
          builder: (_, _) => WarehouseHubPage(
            cubit: WarehouseHubCubit(repository: repository),
          ),
        ),
        for (final tab in WarehouseTab.values)
          GoRoute(
            path: tab.route,
            builder: (_, state) {
              lastLocation = state.uri.toString();
              onNavigate?.call(lastLocation!);
              return Scaffold(
                body: Text('route:${state.uri}'),
              );
            },
          ),
        GoRoute(
          path: '/warehouse/receipts/new',
          builder: (_, state) {
            lastLocation = state.uri.toString();
            onNavigate?.call(lastLocation!);
            return const Scaffold(body: Text('new-receipt'));
          },
        ),
        GoRoute(
          path: '/more',
          builder: (_, _) {
            lastLocation = '/more';
            onNavigate?.call('/more');
            return const Scaffold(body: Text('more-page'));
          },
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        theme: VTheme.lightTheme,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
    return lastLocation;
  }

  testWidgets('hub_tile_min_height_120', (tester) async {
    when(() => repo.getSummary()).thenAnswer((_) async => activeSummary);
    await pumpHub(tester, repository: repo);

    for (final tab in WarehouseTab.values) {
      final h = tester.getSize(find.byKey(Key('hub_tile_${tab.name}'))).height;
      expect(h, greaterThanOrEqualTo(120), reason: tab.name); // Q23
    }
    // Cùng hàng cao bằng nhau.
    expect(
      tester.getSize(find.byKey(const Key('hub_tile_stock'))).height,
      tester.getSize(find.byKey(const Key('hub_tile_receipts'))).height,
    );
  });

  testWidgets('hub_grid_six_tiles', (tester) async {
    when(() => repo.getSummary()).thenAnswer((_) async => activeSummary);
    await pumpHub(tester, repository: repo);

    for (final tab in WarehouseTab.values) {
      expect(find.byKey(Key('hub_tile_${tab.name}')), findsOneWidget);
      expect(find.text(tab.label), findsOneWidget);
    }

    expect(find.text('8 sản phẩm · 4 cần chú ý'), findsOneWidget);
    expect(find.text('Nhận hàng theo chứng từ nhà cung cấp'), findsOneWidget);
    expect(find.text('2 phiên đang dở'), findsOneWidget);
    expect(find.text('1 chương trình đạt mốc · 1 lần tính chờ công bố'), findsOneWidget);
    expect(find.text('Thẻ kho, biến động, lãi gộp, nhập hàng theo NCC'), findsOneWidget);
    expect(find.text('Ngưỡng tồn và số ngày cận hạn'), findsOneWidget);

    expect(
      find.descendant(
        of: find.byKey(const Key('hub_tile_stock')),
        matching: find.text('4'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('hub_tile_stocktakes')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('hub_tile_valuation')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('hub_tile_opens_route', (tester) async {
    when(() => repo.getSummary()).thenAnswer((_) async => activeSummary);
    for (final tab in WarehouseTab.values) {
      String? visited;
      await pumpHub(
        tester,
        repository: repo,
        onNavigate: (r) => visited = r,
      );
      await tester.ensureVisible(find.byKey(Key('hub_tile_${tab.name}')));
      await tester.tap(find.byKey(Key('hub_tile_${tab.name}')));
      await tester.pumpAndSettle();
      expect(visited, tab.route);
    }
  });

  testWidgets('hub_search_opens_stock_focused', (tester) async {
    when(() => repo.getSummary()).thenAnswer((_) async => activeSummary);
    String? visited;
    await pumpHub(tester, repository: repo, onNavigate: (r) => visited = r);

    await tester.tap(find.byKey(const Key('hub_search')));
    await tester.pumpAndSettle();
    expect(visited, '/warehouse/stock?focus=1');
  });

  testWidgets('hub_not_activated_banner', (tester) async {
    when(() => repo.getSummary()).thenAnswer((_) async => notActivatedSummary);
    String? visited;
    await pumpHub(tester, repository: repo, onNavigate: (r) => visited = r);

    expect(find.text('Kho chưa có hàng'), findsOneWidget);
    expect(find.text('Chưa có hàng trong kho'), findsOneWidget);
    expect(find.text('Kho chính · Chưa có biến động'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('hub_tile_stock')),
        matching: find.text('4'),
      ),
      findsNothing,
    );

    await tester.tap(find.text('Lập phiếu nhận'));
    await tester.pumpAndSettle();
    expect(visited, '/warehouse/receipts/new');
  });

  testWidgets('hub_error_retry', (tester) async {
    var calls = 0;
    when(() => repo.getSummary()).thenAnswer((_) async {
      calls++;
      if (calls == 1) throw const AppException(AppErrorCode.network);
      return activeSummary;
    });

    await pumpHub(tester, repository: repo);
    expect(find.text('Chưa tải được Kho'), findsOneWidget);

    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hub_tile_stock')), findsOneWidget);
    expect(calls, 2);
  });

  testWidgets('hub_no_attention_quick_actions', (tester) async {
    when(() => repo.getSummary()).thenAnswer((_) async => activeSummary);
    await pumpHub(tester, repository: repo);

    expect(find.text('Cần chú ý'), findsNothing);
    expect(find.text('Quản lý kho'), findsNothing);
    expect(find.byType(VQuickActionButton), findsNothing);
  });

  testWidgets('hub_back_goes_more', (tester) async {
    when(() => repo.getSummary()).thenAnswer((_) async => activeSummary);
    String? visited;
    await pumpHub(tester, repository: repo, onNavigate: (r) => visited = r);

    await tester.tap(find.byTooltip('Quay lại'));
    await tester.pumpAndSettle();
    expect(visited, '/more');
  });

  testWidgets('hub_appbar_subtitle', (tester) async {
    when(() => repo.getSummary()).thenAnswer((_) async => activeSummary);
    await pumpHub(tester, repository: repo);

    expect(
      find.text('Kho chính · 8 sản phẩm · Dữ liệu đến 09:41, 01/12/2026'),
      findsOneWidget,
    );
  });
}
