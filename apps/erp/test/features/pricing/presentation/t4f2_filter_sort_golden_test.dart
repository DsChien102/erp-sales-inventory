// T4-F2 Task 5 — ảnh PR-02 (bộ lọc + sắp xếp) đối chiếu với prototype (apps/erp/test/goldens/T4/T4-F2).
// Cập nhật: cd apps/erp && flutter test test/features/pricing/presentation/t4f2_filter_sort_golden_test.dart --update-goldens
import 'dart:convert';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/session/models/session_principal.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/core/session/session_state.dart';
import 'package:erp/core/session/session_store.dart';
import 'package:erp/features/dashboard/data/default_pair_repository.dart';
import 'package:erp/features/dashboard/presentation/store_shell.dart';
import 'package:erp/features/pricing/data/customer_price_rule_repository.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/data/pricing_errors.dart';
import 'package:erp/features/pricing/logic/price_rule_list_filters.dart';
import 'package:erp/features/pricing/presentation/pages/pricing_list_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/session/fake_session_repository.dart';
import '../../dashboard/presentation/fake_default_pair_repository.dart';
import '../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont, repoRoot;
import '../support/fake_customer_price_rule_repository.dart';
import '../support/t4f1_sample_rules.dart';

class _T4F2GoldenRepo extends FakeCustomerPriceRuleRepository {
  bool failPreview = false;

  @override
  Future<CustomerPriceRuleSearchResultDto> search({
    required DateTime businessDate,
    String? q,
    CustomerPriceRuleQuickFilter quickFilter = CustomerPriceRuleQuickFilter.all,
    List<CustomerPriceRuleDerivedStatus> statuses = const [],
    List<CustomerPriceRuleSourceType> sources = const [],
    String? customerId,
    String? productId,
    String? cursor,
    int limit = 20,
    PriceRuleSortOption sort = PriceRuleSortOption.updatedAtDesc,
    PriceRuleUpdatedWithin? updatedWithin,
  }) async {
    if (failPreview && limit == 1) {
      throw const AppException(PricingErrorCodes.systemError);
    }

    var filtered = t4f1SampleRules();
    if (statuses.isNotEmpty) {
      filtered = filtered
          .where((r) => statuses.contains(r.derivedStatus))
          .toList();
    }
    if (sources.isNotEmpty) {
      filtered = filtered
          .where((r) => sources.contains(r.sourceType))
          .toList();
    }
    final isUnfiltered =
        (q == null || q.trim().isEmpty) &&
        statuses.isEmpty &&
        sources.isEmpty &&
        updatedWithin == null;

    final totalCount =
        isUnfiltered && quickFilter == CustomerPriceRuleQuickFilter.all
        ? 24
        : filtered.length;

    return CustomerPriceRuleSearchResultDto(
      page: CursorPageDto(
        items: filtered.take(limit).toList(),
        hasMore: totalCount > filtered.length,
        nextCursor: totalCount > filtered.length ? 'c2' : null,
      ),
      availableActions: const [PricingAvailableActions.createManual],
      totalCount: totalCount,
      quickCounts: t4f1SampleQuickCounts,
      overallCount: 24,
    );
  }
}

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
  final config =
      jsonDecode(await configFile.readAsString()) as Map<String, dynamic>;
  final entry = (config['packages'] as List)
      .cast<Map<String, dynamic>>()
      .firstWhere((p) => p['name'] == 'lucide_icons_flutter');
  final pkgRoot = configFile.uri.resolve(entry['rootUri'] as String);
  final ttf = File.fromUri(
    Uri.parse(
      pkgRoot.toString().endsWith('/') ? '$pkgRoot' : '$pkgRoot/',
    ).resolve('assets/lucide.ttf'),
  );
  final lucideBytes = await ttf.readAsBytes();
  await (FontLoader('packages/lucide_icons_flutter/Lucide')
        ..addFont(Future.value(ByteData.view(lucideBytes.buffer))))
      .load();

  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot == null) return;
  final matFile = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (matFile.existsSync()) {
    final matBytes = await matFile.readAsBytes();
    await (FontLoader('MaterialIcons')
          ..addFont(Future.value(ByteData.view(matBytes.buffer))))
        .load();
  }
}

Future<void> _pump(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _capture(
  WidgetTester tester, {
  required String fileName,
  required int width,
  _T4F2GoldenRepo? repo,
  required Future<void> Function(WidgetTester tester) act,
}) async {
  final narrow = width == 390;
  tester.view.physicalSize = Size(width.toDouble(), narrow ? 844 : 800);
  tester.view.devicePixelRatio = 1.0;
  if (narrow) {
    tester.view.padding = const FakeViewPadding(top: 30, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 30, bottom: 34);
  }
  addTearDown(tester.view.reset);

  final fake = repo ?? _T4F2GoldenRepo();
  await GetIt.instance.reset();
  final store = SessionStore()
    ..apply(
      const SessionPrincipal(
        userId: 'u1',
        tenantId: 't1',
        role: 'owner',
        isOwner: true,
        permissions: [],
      ),
    );
  GetIt.instance
    ..registerSingleton<SessionController>(
      SessionController(repository: FakeSessionRepository(), store: store),
    )
    ..registerSingleton<DefaultPairRepository>(FakeDefaultPairRepository())
    ..registerSingleton<CustomerPriceRuleRepository>(fake);

  final key = GlobalKey();
  // flutter_test vẽ BoxShadow thành khối đặc; tắt để bóng bảng nổi / menu
  // mờ như app thật (cùng cách T2-F4). Trả lại trong thân test, trước khi
  // binding kiểm bất biến.
  debugDisableShadows = false;
  final router = GoRouter(
    initialLocation: '/pricing',
    routes: [
      ShellRoute(
        builder: (context, state, child) => StoreShell(
          repository: FakeSessionRepository(),
          autoBootstrap: false,
          initialState: const SessionState(
            authStatus: AuthStatus.signedIn,
            status: TenantLoadStatus.ready,
            userDisplayName: 'Lan',
          ),
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/pricing',
            builder: (_, _) => const PricingListPage(),
          ),
        ],
      ),
    ],
  );

  await tester.pumpWidget(
    MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: VTheme.lightTheme,
      builder: (context, child) => RepaintBoundary(key: key, child: child),
      routerConfig: router,
    ),
  );
  await _pump(tester);

  await act(tester);
  await _pump(tester);

  await expectLater(
    find.byKey(key),
    matchesGoldenFile(
      '${repoRoot()}/apps/erp/test/goldens/T4/T4-F2/$fileName',
    ),
  );
  debugDisableShadows = true;
}

void main() {
  setUpAll(() async {
    await loadInterFont();
    await _loadExtraFonts();
  });

  for (final width in [390, 1280]) {
    group('$width', () {
      testWidgets('filter__default', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-filter__default-$width.png',
          width: width,
          act: (tester) async {
            await tester.tap(find.byKey(const Key('btn_price_rule_filter')));
          },
        );
      });

      testWidgets('filter__selected', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-filter__selected-$width.png',
          width: width,
          act: (tester) async {
            await tester.tap(find.byKey(const Key('btn_price_rule_filter')));
            await _pump(tester);
            await tester.tap(
              find.byKey(const ValueKey('price_rule_filter_status_disabled')),
            );
            await tester.pump();
            await tester.tap(
              find.byKey(const ValueKey('price_rule_filter_source_manual')),
            );
            await tester.pump();
            await tester.tap(
              find.byKey(
                const ValueKey('price_rule_filter_updatedWithin_last30Days'),
              ),
            );
            await tester.pump(const Duration(milliseconds: 300));
          },
        );
      });

      testWidgets('sort__default', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-sort__default-$width.png',
          width: width,
          act: (tester) async {
            await tester.tap(find.byKey(const Key('btn_price_rule_sort')));
          },
        );
      });
    });
  }

  testWidgets('filter__panel-840', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-filter__panel-840.png',
      width: 840,
      act: (tester) async {
        await tester.tap(find.byKey(const Key('btn_price_rule_filter')));
      },
    );
  });

  testWidgets('filter__count-error-390', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-filter__count-error-390.png',
      width: 390,
      repo: _T4F2GoldenRepo()..failPreview = true,
      act: (tester) async {
        await tester.tap(find.byKey(const Key('btn_price_rule_filter')));
        await _pump(tester);
        await tester.tap(
          find.byKey(const ValueKey('price_rule_filter_status_disabled')),
        );
        await tester.pump(const Duration(milliseconds: 300));
      },
    );
  });
}
