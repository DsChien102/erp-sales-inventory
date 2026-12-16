// T4-F1 Task 6 — ảnh PR-01 để đối chiếu với prototype (apps/erp/test/goldens/T4/T4-F1).
// Cập nhật: cd apps/erp && flutter test test/features/pricing/presentation/t4f1_list_golden_test.dart --update-goldens
import 'dart:async';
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
import 'package:erp/features/pricing/logic/price_rule_list_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_list_filters.dart';
import 'package:erp/features/pricing/presentation/pages/pricing_list_page.dart';
import 'package:erp/features/pricing/presentation/routing/pricing_subroute_page.dart';
import 'package:erp/features/pricing/presentation/widgets/list/price_rule_list_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/session/fake_session_repository.dart';
import '../../dashboard/presentation/fake_default_pair_repository.dart';
import '../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont, repoRoot;
import '../support/fake_customer_price_rule_repository.dart';
import '../support/t4f1_sample_rules.dart';

class _GoldenPricingRepo extends FakeCustomerPriceRuleRepository {
  bool holdFirst = false;
  bool hasMore = true;
  bool failFirst = false;
  bool failMore = false;
  bool noPermission = false;
  bool empty = false;
  bool canCreate = true;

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
    if (holdFirst && cursor == null) {
      await Completer<void>().future;
    }
    if (noPermission) {
      throw const AppException(PricingErrorCodes.noPermission);
    }
    if (failFirst && cursor == null) {
      throw const AppException(PricingErrorCodes.systemError);
    }
    if (failMore && cursor != null) {
      throw const AppException(PricingErrorCodes.systemError);
    }

    final actions = canCreate
        ? const [PricingAvailableActions.createManual]
        : const <String>[];

    if (empty) {
      return CustomerPriceRuleSearchResultDto(
        page: const CursorPageDto(items: [], hasMore: false),
        availableActions: actions,
        totalCount: 0,
        quickCounts: const PriceRuleQuickCounts(
          all: 0,
          applying: 0,
          belowFloor: 0,
        ),
        overallCount: 0,
      );
    }

    var prefiltered = t4f1SampleRules();
    if (q != null && q.trim().isNotEmpty) {
      final needle = q.trim().toLowerCase();
      prefiltered = prefiltered
          .where(
            (r) =>
                r.customer.displayName.toLowerCase().contains(needle) ||
                r.productUnit.productName.toLowerCase().contains(needle),
          )
          .toList();
    }
    if (statuses.isNotEmpty) {
      prefiltered = prefiltered
          .where((r) => statuses.contains(r.derivedStatus))
          .toList();
    }
    if (sources.isNotEmpty) {
      prefiltered = prefiltered
          .where((r) => sources.contains(r.sourceType))
          .toList();
    }

    final isUnfiltered =
        (q == null || q.trim().isEmpty) &&
        statuses.isEmpty &&
        sources.isEmpty &&
        updatedWithin == null;

    final counts = isUnfiltered
        ? t4f1SampleQuickCounts
        : PriceRuleQuickCounts(
            all: prefiltered.length,
            applying: prefiltered
                .where(
                  (r) =>
                      r.derivedStatus ==
                      CustomerPriceRuleDerivedStatus.applying,
                )
                .length,
            belowFloor: prefiltered
                .where(
                  (r) => r.validationOutcome.warningCodes.contains(
                    'below_floor_price',
                  ),
                )
                .length,
          );

    var filtered = prefiltered;
    if (quickFilter == CustomerPriceRuleQuickFilter.applying) {
      filtered = filtered
          .where(
            (r) => r.derivedStatus == CustomerPriceRuleDerivedStatus.applying,
          )
          .toList();
    } else if (quickFilter == CustomerPriceRuleQuickFilter.belowFloor) {
      filtered = filtered
          .where(
            (r) =>
                r.validationOutcome.warningCodes.contains('below_floor_price'),
          )
          .toList();
    }

    if (sort == PriceRuleSortOption.priceDesc) {
      filtered = [...filtered]
        ..sort((a, b) => b.price.amountMinor.compareTo(a.price.amountMinor));
    }

    final totalCount = isUnfiltered && quickFilter == CustomerPriceRuleQuickFilter.all
        ? 24
        : isUnfiltered && quickFilter == CustomerPriceRuleQuickFilter.applying
        ? 15
        : filtered.length;
    final pageHasMore = hasMore && cursor == null && filtered.isNotEmpty && totalCount > filtered.length;

    return CustomerPriceRuleSearchResultDto(
      page: CursorPageDto(
        items: filtered,
        hasMore: pageHasMore,
        nextCursor: pageHasMore ? 'cursor-2' : null,
      ),
      availableActions: actions,
      totalCount: totalCount,
      quickCounts: counts,
      overallCount: 24,
    );
  }
}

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

  // Material icons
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

Future<void> _scrollToEnd(WidgetTester tester) async {
  final list = find.byWidgetPredicate(
    (w) => w is ListView && w.scrollDirection == Axis.vertical,
  );
  final controller = tester.widget<ListView>(list.first).controller!;
  controller.jumpTo(controller.position.maxScrollExtent);
  await _pump(tester);
  controller.jumpTo(controller.position.maxScrollExtent);
  await _pump(tester);
}

Future<void> _capture(
  WidgetTester tester, {
  required String fileName,
  required int width,
  _GoldenPricingRepo? repo,
  Future<void> Function(PriceRuleListCubit cubit)? act,
}) async {
  final narrow = width == 390;
  tester.view.physicalSize = Size(width.toDouble(), narrow ? 844 : 800);
  tester.view.devicePixelRatio = 1.0;
  if (narrow) {
    tester.view.padding = const FakeViewPadding(top: 30, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 30, bottom: 34);
  }
  addTearDown(tester.view.reset);

  final fake = repo ?? _GoldenPricingRepo();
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

  if (act != null) {
    final cubit = tester
        .element(find.byKey(const Key('wgt_e02_u01_fr01_01')))
        .read<PriceRuleListCubit>();
    await act(cubit);
    await _pump(tester);
  }

  await expectLater(
    find.byKey(key),
    matchesGoldenFile(
      '${repoRoot()}/apps/erp/test/goldens/T4/T4-F1/$fileName',
    ),
  );
}

void main() {
  setUpAll(() async {
    await loadInterFont();
    await _loadExtraFonts();
  });

  for (final width in [390, 1280]) {
    group('$width', () {
      testWidgets('list__loaded', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-list__loaded-$width.png',
          width: width,
        );
      });

      testWidgets('list__loading', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-list__loading-$width.png',
          width: width,
          repo: _GoldenPricingRepo()..holdFirst = true,
        );
      });

      testWidgets('list__search', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-list__search-$width.png',
          width: width,
          act: (cubit) async {
            await tester.enterText(
              find.byKey(const Key('input_price_rule_search')),
              'An Phát',
            );
            await tester.pump(const Duration(milliseconds: 400));
            FocusManager.instance.primaryFocus?.unfocus();
          },
        );
      });

      testWidgets('list__chip-applying', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-list__chip-applying-$width.png',
          width: width,
          act: (cubit) async {
            cubit.applyQuickFilter(CustomerPriceRuleQuickFilter.applying);
          },
        );
      });

      testWidgets('list__chip-below', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-list__chip-below-$width.png',
          width: width,
          act: (cubit) async {
            cubit.applyQuickFilter(CustomerPriceRuleQuickFilter.belowFloor);
          },
        );
      });

      testWidgets('list__filtered', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-list__filtered-$width.png',
          width: width,
          act: (cubit) async {
            cubit.applyAdvancedFilter(
              const PriceRuleAdvancedFilter(
                status: CustomerPriceRuleDerivedStatus.disabled,
                source: CustomerPriceRuleSourceType.manual,
              ),
            );
          },
        );
      });

      testWidgets('list__sorted', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-list__sorted-$width.png',
          width: width,
          act: (cubit) async {
            cubit.applySort(PriceRuleSortOption.priceDesc);
          },
        );
      });

      testWidgets('list__more', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-list__more-$width.png',
          width: width,
          repo: _GoldenPricingRepo()..hasMore = true,
          act: (_) => _scrollToEnd(tester),
        );
      });

      testWidgets('list__end', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-list__end-$width.png',
          width: width,
          repo: _GoldenPricingRepo()..hasMore = false,
          act: (_) => _scrollToEnd(tester),
        );
      });

      testWidgets('list__empty', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-list__empty-$width.png',
          width: width,
          repo: _GoldenPricingRepo()..empty = true,
        );
      });

      testWidgets('list__no-result', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-list__no-result-$width.png',
          width: width,
          act: (cubit) async {
            await tester.enterText(
              find.byKey(const Key('input_price_rule_search')),
              'xyz',
            );
            await tester.pump(const Duration(milliseconds: 400));
            FocusManager.instance.primaryFocus?.unfocus();
          },
        );
      });

      testWidgets('list__error', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-list__error-$width.png',
          width: width,
          repo: _GoldenPricingRepo()..failFirst = true,
        );
      });

      testWidgets('list__error-more', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-list__error-more-$width.png',
          width: width,
          repo: _GoldenPricingRepo()
            ..hasMore = true
            ..failMore = true,
          act: (cubit) async {
            await cubit.fetchRules();
            await _pump(tester);
            await _scrollToEnd(tester);
          },
        );
      });

      testWidgets('list__no-permission', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-list__no-permission-$width.png',
          width: width,
          repo: _GoldenPricingRepo()..noPermission = true,
        );
      });

      testWidgets('list__no-create', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-list__no-create-$width.png',
          width: width,
          repo: _GoldenPricingRepo()..canCreate = false,
        );
      });
    });
  }

  testWidgets('list__loaded 1024', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-list__loaded-1024.png',
      width: 1024,
    );
  });

  testWidgets('list__loaded 840', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-list__loaded-840.png',
      width: 840,
    );
  });

  testWidgets('dialog-frame-1280', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final fake = _GoldenPricingRepo();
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

    final cubit = PriceRuleListCubit(repository: fake)..fetchRules();
    addTearDown(cubit.close);

    final key = GlobalKey();
    final rootKey = GlobalKey<NavigatorState>();
    final router = GoRouter(
      navigatorKey: rootKey,
      initialLocation: '/pricing/r1',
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
              builder: (_, _) => BlocProvider.value(
                value: cubit,
                child: Scaffold(
                  body: PriceRuleListWide(
                    searchController: TextEditingController(),
                    onSearchChanged: (_) {},
                    scrollController: ScrollController(),
                    onOpen: (_) {},
                    onCreate: () {},
                    onFilterApplied: (_) {},
                    onSortSelected: (_) {},
                    onClearQuery: () {},
                    onBack: () {},
                    selectedId: 'r1',
                  ),
                ),
              ),
              routes: [
                GoRoute(
                  path: ':ruleId',
                  parentNavigatorKey: rootKey,
                  pageBuilder: (context, state) => PricingSubroutePage<void>(
                    key: state.pageKey,
                    maxWidth: 760,
                    child: Container(
                      width: 760,
                      height: 600,
                      decoration: BoxDecoration(
                        color: context.vColors.surface,
                        borderRadius: BorderRadius.circular(VRadius.card),
                      ),
                    ),
                  ),
                ),
              ],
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

    await expectLater(
      find.byKey(key),
      matchesGoldenFile(
        '${repoRoot()}/apps/erp/test/goldens/T4/T4-F1/flutter-dialog-frame-1280.png',
      ),
    );
  });
}
