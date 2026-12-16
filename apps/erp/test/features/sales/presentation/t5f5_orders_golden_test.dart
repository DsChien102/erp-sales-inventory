// T5-F5 Task 6 — ảnh SG-08 Đơn hàng để đối chiếu với prototype (apps/erp/test/goldens/T5/T5-F5).
// Cập nhật: cd apps/erp && flutter test test/features/sales/presentation/t5f5_orders_golden_test.dart --update-goldens
import 'dart:convert';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_order_list_filters.dart';
import 'package:erp/features/sales/logic/sales_order_list_item_vm.dart';
import 'package:erp/features/sales/logic/sales_order_list_mapper.dart';
import 'package:erp/features/sales/logic/sales_order_list_state.dart';
import 'package:erp/features/sales/logic/sales_order_saved_search_preset.dart';
import 'package:erp/features/sales/presentation/widgets/orders/sales_order_filter_sheet.dart';
import 'package:erp/features/sales/presentation/widgets/orders/sales_order_list_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/orders/sales_order_list_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../receivable/presentation/receivable_test_harness.dart' show loadInterFont, repoRoot;
import '../support/t5f5_sample_orders.dart';

Future<void> _loadExtraFonts() async {
  final rootDir = repoRoot();

  final monoDir = Directory(
    '$rootDir/packages/c45_design_system/assets/fonts/ttf_JetBrainsMono',
  );
  if (monoDir.existsSync()) {
    final loader = FontLoader('packages/c45_design_system/JetBrains Mono');
    for (final f in monoDir.listSync().whereType<File>()) {
      if (!f.path.endsWith('.ttf')) continue;
      final bytes = await f.readAsBytes();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  final configFile = File('$rootDir/.dart_tool/package_config.json');
  final config = jsonDecode(await configFile.readAsString()) as Map<String, dynamic>;
  final entry = (config['packages'] as List).cast<Map<String, dynamic>>().firstWhere(
    (p) => p['name'] == 'lucide_icons_flutter',
  );
  final pkgRoot = configFile.uri.resolve(entry['rootUri'] as String);
  final ttf = File.fromUri(
    Uri.parse(
      pkgRoot.toString().endsWith('/') ? '$pkgRoot' : '$pkgRoot/',
    ).resolve('assets/lucide.ttf'),
  );
  final lucideBytes = await ttf.readAsBytes();
  await (FontLoader(
    'packages/lucide_icons_flutter/Lucide',
  )..addFont(Future.value(ByteData.view(lucideBytes.buffer)))).load();

  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot == null) return;
  final matFile = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (matFile.existsSync()) {
    final matBytes = await matFile.readAsBytes();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.view(matBytes.buffer)))).load();
  }
}

Future<void> _pump(WidgetTester tester, {int ticks = 4}) async {
  for (var i = 0; i < ticks; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

SalesOrderListState _stateFor(String name) {
  final all = t5f5SampleOrders();
  List<SalesOrderListItemVm> byIds(List<String> ids) => all.where((o) => ids.contains(o.salesOrderId)).toList();

  return switch (name) {
    'orders__loaded' || 'orders-filter__default' || 'orders-filter__selected' => SalesOrderListLoaded(
      items: all,
      hasMore: true,
      nextCursor: 'c2',
      requestGeneration: 1,
      totalMatching: 128,
      tabCounts: t5f5DefaultTabCounts,
    ),
    'orders__outstanding' => SalesOrderListLoaded(
      items: byIds(['o2', 'o3']),
      hasMore: false,
      requestGeneration: 1,
      preset: SalesOrderSavedSearchPreset.outstandingReceivable,
      totalMatching: 7,
      tabCounts: t5f5DefaultTabCounts,
    ),
    'orders__filtered' => SalesOrderListLoaded(
      items: byIds(['o1', 'o2', 'o4', 'o7']),
      hasMore: false,
      requestGeneration: 1,
      timeFilter: SalesOrderListTimeFilter.today,
      lifecycleFilter: SalesOrderListLifecycleFilter.completed,
      totalMatching: 4,
      tabCounts: const SalesOrderTabCounts(all: 4, outstanding: 7, eInvoicePending: 12),
    ),
    'orders__search' => SalesOrderListLoaded(
      items: byIds(['o2', 'o7']),
      hasMore: false,
      requestGeneration: 1,
      query: 'mai',
      totalMatching: 2,
      tabCounts: const SalesOrderTabCounts(all: 2, outstanding: 7, eInvoicePending: 12),
    ),
    'orders__loading' => const SalesOrderListLoading(
      items: [],
      isFirstLoad: true,
    ),
    'orders__empty' => const SalesOrderListLoaded(
      items: [],
      hasMore: false,
      requestGeneration: 1,
      totalMatching: 0,
      isDefaultScopeEmpty: true,
      tabCounts: SalesOrderTabCounts(all: 0, outstanding: 0, eInvoicePending: 0),
    ),
    'orders__no-result' => const SalesOrderListLoaded(
      items: [],
      hasMore: false,
      requestGeneration: 1,
      query: 'xyz',
      totalMatching: 0,
      tabCounts: SalesOrderTabCounts(all: 0, outstanding: 7, eInvoicePending: 12),
    ),
    'orders__no-result-filter' => const SalesOrderListLoaded(
      items: [],
      hasMore: false,
      requestGeneration: 1,
      lifecycleFilter: SalesOrderListLifecycleFilter.cancelled,
      timeFilter: SalesOrderListTimeFilter.today,
      totalMatching: 0,
      tabCounts: SalesOrderTabCounts(all: 0, outstanding: 7, eInvoicePending: 12),
    ),
    'orders__error' => const SalesOrderListError('Không thể tải danh sách đơn hàng.'),
    'orders__blocked' => const SalesOrderListBlocked(),
    'orders__load-more' => SalesOrderListLoaded(
      items: all,
      hasMore: true,
      nextCursor: 'c2',
      isLoadingMore: true,
      requestGeneration: 1,
      totalMatching: 128,
      tabCounts: t5f5DefaultTabCounts,
    ),
    'orders__load-more-error' => SalesOrderListLoaded(
      items: all,
      hasMore: true,
      nextCursor: 'c2',
      loadMoreError: 'Không thể tải thêm đơn hàng. Vui lòng thử lại.',
      requestGeneration: 1,
      totalMatching: 128,
      tabCounts: t5f5DefaultTabCounts,
    ),
    _ => throw ArgumentError('Unknown case: $name'),
  };
}

const _cases = <String>[
  'orders__loaded',
  'orders__outstanding',
  'orders__filtered',
  'orders__search',
  'orders__loading',
  'orders__empty',
  'orders__no-result',
  'orders__no-result-filter',
  'orders__error',
  'orders__blocked',
  'orders__load-more',
  'orders__load-more-error',
  'orders-filter__default',
  'orders-filter__selected',
];

const _selectedFilters = SalesOrderListFilters(
  time: SalesOrderListTimeFilter.today,
  lifecycle: SalesOrderListLifecycleFilter.completed,
  settlement: SalesOrderListSettlementFilter.outstandingReceivable,
  postSale: SalesOrderListPostSaleFilter.hasReturnExchange,
  eInvoice: SalesOrderListEInvoiceFilter.pending,
);

void main() {
  setUpAll(() async {
    await loadInterFont();
    await _loadExtraFonts();
  });

  final outDir = '${repoRoot()}/apps/erp/test/goldens/T5/T5-F5';

  Future<void> captureNarrow(
    WidgetTester tester,
    String name, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = _stateFor(name);
    final controller = TextEditingController(text: state.query);
    addTearDown(controller.dispose);
    final navKey = GlobalKey<NavigatorState>();

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Navigator(
            key: navKey,
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (_) => SalesOrderListNarrow(
                state: state,
                now: t5f5NowUtc,
                searchController: controller,
                onSearchChanged: (_) {},
                onSearchSubmitted: (_) {},
                onClearSearch: () {},
                onPreset: (_) {},
                onOpenFilters: () {},
                onRefresh: () async {},
                onRetry: () {},
                onLoadMore: () {},
                onClearFilters: () {},
                onOpenOrder: (_) {},
                onCreateOrder: () {},
                onBlockedBack: () {},
              ),
            ),
          ),
          bottomNavigationBar: Container(
            height: 56,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
            ),
          ),
        ),
      ),
    );
    await _pump(tester);

    if (name == 'orders__load-more' || name == 'orders__load-more-error') {
      final list = find.byKey(const Key('list_sales_orders'));
      await tester.drag(list, const Offset(0, -1000));
      await _pump(tester);
    }

    if (name.startsWith('orders-filter__')) {
      final isSel = name == 'orders-filter__selected';
      showSalesOrderFilterSheet(
        navKey.currentContext!,
        initial: isSel ? _selectedFilters : const SalesOrderListFilters.none(),
        initialCount: isSel ? 4 : 128,
        count: (_) async => isSel ? 4 : 128,
      );
      await _pump(tester, ticks: 6);
    }

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$outDir/flutter-$name-${size.width.toInt()}.png'),
    );
  }

  Future<void> captureWide(
    WidgetTester tester,
    String name, {
    Size size = const Size(1280, 800),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = name == 'orders-filter__selected'
        ? SalesOrderListLoaded(
            items: t5f5SampleOrders(),
            hasMore: true,
            nextCursor: 'c2',
            requestGeneration: 1,
            totalMatching: 128,
            tabCounts: t5f5DefaultTabCounts,
            timeFilter: _selectedFilters.time,
            lifecycleFilter: _selectedFilters.lifecycle,
            settlementFilter: _selectedFilters.settlement,
            postSaleFilter: _selectedFilters.postSale,
            eInvoiceFilter: _selectedFilters.eInvoice,
          )
        : _stateFor(name);

    final controller = TextEditingController(text: state.query);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: VTheme.lightTheme,
        home: Row(
          children: [
            const ColoredBox(
              color: Color(0xFFFFFFFF),
              child: SizedBox(width: 84, height: double.infinity),
            ),
            Expanded(
              child: Navigator(
                onGenerateRoute: (_) => MaterialPageRoute<void>(
                  builder: (_) => SalesOrderListWide(
                    state: state,
                    now: t5f5NowUtc,
                    searchController: controller,
                    onSearchChanged: (_) {},
                    onSearchSubmitted: (_) {},
                    onClearSearch: () {},
                    onPreset: (_) {},
                    onOpenFilters: () {},
                    onApplyFilters: (_) {},
                    onRefresh: () async {},
                    onRetry: () {},
                    onLoadMore: () {},
                    onClearFilters: () {},
                    onOpenOrder: (_) {},
                    onCreateOrder: () {},
                    onBlockedBack: () {},
                    initiallyShowFilterPanel: name.startsWith('orders-filter__'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    await _pump(tester);

    if (name == 'orders__load-more' || name == 'orders__load-more-error') {
      final list = find.byKey(const Key('list_sales_orders'));
      await tester.drag(list, const Offset(0, -1000));
      await _pump(tester);
    }

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$outDir/flutter-$name-${size.width.toInt()}.png'),
    );
  }

  for (final name in _cases) {
    testWidgets('$name 390', (tester) => captureNarrow(tester, name));
    testWidgets('$name 1280', (tester) => captureWide(tester, name));
  }

  testWidgets('orders__loaded 1024', (tester) {
    return captureWide(tester, 'orders__loaded', size: const Size(1024, 768));
  });
  testWidgets('orders-filter__default 1024', (tester) {
    return captureWide(tester, 'orders-filter__default', size: const Size(1024, 768));
  });
  testWidgets('orders__loaded 900', (tester) {
    return captureNarrow(tester, 'orders__loaded', size: const Size(900, 768));
  });
}
