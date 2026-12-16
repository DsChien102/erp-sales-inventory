import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_segmented.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_tabs.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

  setUp(() async {
    await getIt.reset();
    repo = _MockHubRepo();
    when(() => repo.lastSummary).thenReturn(null);
    when(() => repo.getSummary()).thenAnswer((_) async => activeSummary);
    getIt.registerSingleton<WarehouseHubRepository>(repo);
  });

  tearDown(() async {
    await getIt.reset();
  });

  Widget wrap(Widget child) => MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(body: child),
      );

  testWidgets('frame_tabs_labels_counts', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      wrap(
        const WarehouseWebFrame(
          active: WarehouseTab.stock,
          child: Text('Nội dung'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final label in [
      'Tồn kho',
      'Nhận hàng',
      'Kiểm kê',
      'Giá trị kho',
      'Báo cáo',
      'Chính sách tồn',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(
      find.descendant(
        of: find.byKey(const Key('warehouse_tab_stock')),
        matching: find.text('4'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('warehouse_tab_stocktakes')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('warehouse_tab_valuation')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('warehouse_tab_receipts')),
        matching: find.text('0'),
      ),
      findsNothing,
    );
  });

  testWidgets('frame_hidden_counts_not_activated', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    when(() => repo.getSummary()).thenAnswer((_) async => notActivatedSummary);

    await tester.pumpWidget(
      wrap(
        const WarehouseWebFrame(
          active: WarehouseTab.stock,
          child: Text('Nội dung'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kho chính · Chưa có biến động'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('warehouse_tab_stock')),
        matching: find.text('4'),
      ),
      findsNothing,
    );
  });

  testWidgets('frame_head_subtitle', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      wrap(
        const WarehouseWebFrame(
          active: WarehouseTab.stock,
          child: Text('Nội dung'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Kho chính · 8 sản phẩm · Dữ liệu đến 09:41, 01/12/2026'),
      findsOneWidget,
    );
  });

  testWidgets('frame_shows_cached_counts_then_refreshes', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    when(() => repo.lastSummary).thenReturn(activeSummary);

    await tester.pumpWidget(
      wrap(
        const WarehouseWebFrame(
          active: WarehouseTab.stock,
          child: Text('Nội dung'),
        ),
      ),
    );

    // First frame already shows cached badge count.
    expect(
      find.descendant(
        of: find.byKey(const Key('warehouse_tab_stock')),
        matching: find.text('4'),
      ),
      findsOneWidget,
    );
    verify(() => repo.getSummary()).called(1);
  });

  testWidgets('segmented_selects', (tester) async {
    int? picked;
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(
      wrap(
        WarehouseSegmented(
          items: const [
            WarehouseSegment(label: 'Tất cả', count: 8),
            WarehouseSegment(label: 'Hết hàng', count: 1),
            WarehouseSegment(label: 'Tồn thấp', count: 2),
          ],
          selected: 0,
          onSelected: (i) => picked = i,
        ),
      ),
    );

    await tester.tap(find.text('Tồn thấp'));
    await tester.pump();
    expect(picked, 2);

    await tester.pumpWidget(
      wrap(
        WarehouseSegmented(
          items: const [
            WarehouseSegment(label: 'Tất cả', count: 8),
            WarehouseSegment(label: 'Hết hàng', count: 1),
          ],
          selected: 0,
          showCounts: false,
          onSelected: (_) {},
        ),
      ),
    );
    expect(find.text('8'), findsNothing);
    handle.dispose();
  });
}
