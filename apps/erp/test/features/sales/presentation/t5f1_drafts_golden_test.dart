// T5-F1 Task 6 — ảnh SG-01 Đơn nháp để đối chiếu với prototype (apps/erp/test/goldens/T5/T5-F1).
// Cập nhật: cd apps/erp && flutter test test/features/sales/presentation/t5f1_drafts_golden_test.dart --update-goldens
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show PointerDeviceKind;

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_draft_list_state.dart';
import 'package:erp/features/sales/presentation/widgets/common/sales_toast.dart';
import 'package:erp/features/sales/presentation/widgets/drafts/sales_draft_list_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/drafts/sales_draft_list_wide.dart';
import 'package:erp/features/sales/presentation/widgets/sales_draft_discard_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../receivable/presentation/receivable_test_harness.dart' show loadInterFont, repoRoot;
import '../support/t5f1_sample_drafts.dart';

Future<void> _loadExtraFonts() async {
  final rootDir = repoRoot();

  // JetBrains Mono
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

  // Lucide icons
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

  // Material icons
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

SalesDraftListState _stateFor(String name) {
  final all = t5f1SampleDrafts();
  final mine = t5f1MineDrafts();
  final hung = mine.where((d) => d.customerLabel.toLowerCase().contains('hùng')).toList();

  return switch (name) {
    'drafts__loaded' || 'drafts__swipe' => SalesDraftListLoaded(
      items: mine,
      isDefaultEmpty: false,
      totalCount: 6,
      counts: t5f1Counts,
    ),
    'drafts__all' => SalesDraftListLoaded(
      items: all,
      isDefaultEmpty: false,
      scope: SalesDraftScopeFilter.all,
      totalCount: 6,
      counts: const SalesDraftCounts(mine: 4, all: 6, filtered: 6),
    ),
    'drafts__search' => SalesDraftListLoaded(
      items: hung,
      isDefaultEmpty: false,
      query: 'hùng',
      totalCount: 6,
      counts: const SalesDraftCounts(mine: 4, all: 6, filtered: 1),
    ),
    'drafts__loading' => const SalesDraftListLoading(items: [], isFirstLoad: true),
    'drafts__empty' => const SalesDraftListLoaded(
      items: [],
      isDefaultEmpty: true,
      totalCount: 0,
      counts: SalesDraftCounts(mine: 0, all: 0, filtered: 0),
    ),
    'drafts__no-result' => const SalesDraftListLoaded(
      items: [],
      isDefaultEmpty: false,
      query: 'xyz',
      totalCount: 6,
      counts: SalesDraftCounts(mine: 4, all: 6, filtered: 0),
    ),
    'drafts__error' => const SalesDraftListError('Không thể tải danh sách đơn nháp'),
    'drafts__blocked' => const SalesDraftListBlocked(),
    'drafts__more' => SalesDraftListLoaded(
      items: mine,
      isDefaultEmpty: false,
      hasMore: true,
      nextCursor: '4',
      isLoadingMore: true,
      totalCount: 6,
      counts: t5f1Counts,
    ),
    'drafts__more-error' => SalesDraftListLoaded(
      items: mine,
      isDefaultEmpty: false,
      hasMore: true,
      nextCursor: '4',
      loadMoreError: 'Không thể tải thêm đơn nháp',
      totalCount: 6,
      counts: t5f1Counts,
    ),
    'drafts__toast-deleted' => SalesDraftListLoaded(
      items: mine.where((d) => d.draftId != 'd4').toList(),
      isDefaultEmpty: false,
      totalCount: 5,
      counts: const SalesDraftCounts(mine: 3, all: 5, filtered: 3),
    ),
    'drafts__toast-delete-failed' || 'draft-sheet__discard' => SalesDraftListLoaded(
      items: mine,
      isDefaultEmpty: false,
      totalCount: 6,
      counts: t5f1Counts,
    ),
    _ => throw ArgumentError(name),
  };
}

Future<void> _capture(
  WidgetTester tester, {
  required String name,
  required int width,
}) async {
  final narrow = width == 390;
  final height = narrow ? 844 : 800;
  tester.view.physicalSize = Size(width.toDouble(), height.toDouble());
  tester.view.devicePixelRatio = 1.0;
  if (narrow) {
    tester.view.padding = const FakeViewPadding(top: 0, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 0, bottom: 34);
  }
  addTearDown(tester.view.reset);

  final state = _stateFor(name);
  final sc = TextEditingController(text: state.query ?? '');
  final scroll = ScrollController();
  addTearDown(sc.dispose);
  addTearDown(scroll.dispose);

  final key = GlobalKey();
  late BuildContext pageContext;

  Widget home = Builder(
    builder: (ctx) {
      pageContext = ctx;
      if (narrow) {
        return SalesDraftListNarrow(
          state: state,
          searchController: sc,
          scrollController: scroll,
          now: t5f1Now,
          initiallyRevealedDraftId: name == 'drafts__swipe' ? 'd1' : null,
          onBack: () {},
          onCreate: () {},
          onOpen: (_) {},
          onDiscard: (_) {},
          onScope: (_) {},
          onSearchChanged: (_) {},
          onClearSearch: () {},
          onRetry: () {},
          onLoadMore: () {},
          onRefresh: () async {},
        );
      }
      return SalesDraftListWide(
        state: state,
        searchController: sc,
        scrollController: scroll,
        now: t5f1Now,
        onBack: () {},
        onCreate: () {},
        onOpen: (_) {},
        onDiscard: (_) {},
        onScope: (_) {},
        onSearchChanged: (_) {},
        onClearSearch: () {},
        onRetry: () {},
        onLoadMore: () {},
        onRefresh: () async {},
      );
    },
  );

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: VTheme.lightTheme,
      builder: (context, child) => RepaintBoundary(key: key, child: child!),
      home: home,
    ),
  );
  await _pump(tester);

  if (name == 'drafts__swipe' && !narrow) {
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(find.byKey(const Key('card_sales_draft_d1'))));
    await _pump(tester);
  } else if (name == 'drafts__toast-deleted') {
    showSalesToast(
      pageContext,
      title: 'Đã xóa đơn nháp',
      message: 'Đơn nháp của Trần Thị Mai đã được xóa.',
      type: VToastType.success,
    );
    await _pump(tester);
  } else if (name == 'drafts__toast-delete-failed') {
    showSalesToast(
      pageContext,
      title: 'Không xóa được đơn nháp',
      message: 'Đơn nháp đã thay đổi. Vui lòng tải lại danh sách.',
      type: VToastType.danger,
    );
    await _pump(tester);
  } else if (name == 'draft-sheet__discard') {
    final d4 = t5f1SampleDrafts()[3];
    unawaited(
      showSalesDraftDiscardDialog(pageContext, item: d4, now: t5f1Now),
    );
    await _pump(tester, ticks: 6);
  }

  final filePath = '${repoRoot()}/apps/erp/test/goldens/T5/T5-F1/flutter-$name-$width.png';
  await expectLater(find.byKey(key), matchesGoldenFile(filePath));
}

void main() {
  setUpAll(() async {
    await loadInterFont();
    await _loadExtraFonts();
  });

  const cases = [
    'drafts__loaded',
    'drafts__all',
    'drafts__search',
    'drafts__loading',
    'drafts__empty',
    'drafts__no-result',
    'drafts__error',
    'drafts__blocked',
    'drafts__swipe',
    'drafts__more',
    'drafts__more-error',
    'drafts__toast-deleted',
    'drafts__toast-delete-failed',
    'draft-sheet__discard',
  ];

  for (final name in cases) {
    testWidgets('$name 390', (tester) async {
      await _capture(tester, name: name, width: 390);
    });
    testWidgets('$name 1280', (tester) async {
      await _capture(tester, name: name, width: 1280);
    });
  }

  testWidgets('drafts__loaded 1024', (tester) async {
    await _capture(tester, name: 'drafts__loaded', width: 1024);
  });

  testWidgets('drafts__loaded 840', (tester) async {
    await _capture(tester, name: 'drafts__loaded', width: 840);
  });
}
