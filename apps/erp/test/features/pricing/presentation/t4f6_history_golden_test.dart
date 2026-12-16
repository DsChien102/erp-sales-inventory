// T4-F6 Task 6 — ảnh PR-10 để đối chiếu với prototype (apps/erp/test/goldens/T4/T4-F6).
// Cập nhật: cd apps/erp && flutter test test/features/pricing/presentation/t4f6_history_golden_test.dart --update-goldens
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
import 'package:erp/features/pricing/logic/price_rule_list_filters.dart';
import 'package:erp/features/pricing/presentation/pages/pricing_detail_page.dart';
import 'package:erp/features/pricing/presentation/pages/pricing_history_page.dart';
import 'package:erp/features/pricing/presentation/pages/pricing_list_page.dart';
import 'package:erp/features/pricing/presentation/routing/pricing_subroute_page.dart';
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
import '../support/pricing_detail_dto_builder.dart';
import '../support/t4f1_sample_rules.dart';

// 22/11/2026 09:41 ICT = 22/11/2026 02:41 UTC (TODAY của history.js:31)
final _fixedNow = DateTime.utc(2026, 11, 22, 2, 41);

CustomerPriceRuleDetailDto _protoDetail({bool longName = false}) {
  final baseFrom = DateTime.utc(2026, 7, 1);
  return CustomerPriceRuleDetailDto(
    id: 'r1',
    customer: const CustomerRefDto(
      customerId: 'c1',
      displayName: 'Công ty TNHH Thú y An Phát',
      phone: '0283 812 4567',
      status: 'active',
    ),
    productUnit: ProductUnitRefDto(
      productId: 'p1',
      productName: longName
          ? 'Dầu tắm trị ve rận cho chó mèo 250ml'
          : 'Amoxicillin 500mg',
      productUnitId: 'u1',
      unitName: longName ? 'Chai' : 'Hộp',
      sellableStatus: 'active',
    ),
    price: const MoneyDto(amountMinor: 105000, currencyCode: 'VND'),
    effectivePeriod: EffectivePeriodDto(effectiveFrom: baseFrom),
    ruleType: CustomerPriceRuleType.specialPrice,
    sourceType: CustomerPriceRuleSourceType.manual,
    persistedStatus: CustomerPriceRuleStatus.active,
    derivedStatus: CustomerPriceRuleDerivedStatus.applying,
    validationOutcome: const RuleValidationOutcomeDto(
      outcome: 'valid',
      warningCodes: [],
      blockingCodes: [],
      floorPriceHidden: false,
      listPrice: MoneyDto(amountMinor: 125000, currencyCode: 'VND'),
      floorPrice: MoneyDto(amountMinor: 98000, currencyCode: 'VND'),
    ),
    referenceHealth: const CustomerPriceRuleReferenceHealthDto(
      customerState: CustomerPriceRuleReferenceState.valid,
      productUnitState: CustomerPriceRuleReferenceState.valid,
      priceBandState: CustomerPriceRulePriceBandState.current,
      issueCodes: [],
      usedStoredPriceBandSnapshot: false,
    ),
    sourceTrace: const CustomerPriceRuleSourceTraceDto(hidden: false),
    createdBy: 'u1',
    createdAt: baseFrom,
    updatedBy: 'u1',
    updatedAt: baseFrom,
    version: 3,
    availableActions: const ['edit', 'disable', 'history'],
    serverToday: _fixedNow,
  );
}

List<CustomerPriceRuleActivityDto> _protoActivities() => [
  activityUpdated(
    id: 'a5',
    actor: 'Nguyễn Thị Lan',
    createdAt: DateTime.utc(2026, 10, 5, 3, 21), // 05/10/2026 10:21 ICT
    oldPrice: 110000,
    newPrice: 105000,
    oldFrom: '2026-07-01',
    newFrom: '2026-07-01',
    oldTo: null,
    newTo: null,
    reason: 'Theo hợp đồng đại lý Q4',
  ),
  activityReenabled(
    id: 'a4',
    actor: 'Trần Minh Đức',
    createdAt: DateTime.utc(2026, 9, 18, 1, 5), // 18/09/2026 08:05 ICT
  ),
  activityDisabled(
    id: 'a3',
    actor: 'Trần Minh Đức',
    createdAt: DateTime.utc(2026, 9, 2, 9, 40), // 02/09/2026 16:40 ICT
    reason: 'Khách tạm ngưng nhập hàng',
  ),
  activityUpdated(
    id: 'a2',
    actor: 'Nguyễn Thị Lan',
    createdAt: DateTime.utc(2026, 7, 15, 7, 12), // 15/07/2026 14:12 ICT
    oldPrice: 115000,
    newPrice: 110000,
    oldFrom: '2026-07-01',
    newFrom: '2026-07-01',
    oldTo: '2026-12-31',
    newTo: null,
    reason: '',
  ),
  activityCreated(
    id: 'a1',
    actor: 'Nguyễn Thị Lan',
    createdAt: DateTime.utc(2026, 7, 1, 1, 0), // 01/07/2026 08:00 ICT
    newPrice: 115000,
    newFrom: '2026-07-01',
    newTo: '2026-12-31',
    reason: null,
  ),
];

class _GoldenHistoryRepo extends FakeCustomerPriceRuleRepository {
  _GoldenHistoryRepo({
    this.holdHistory = false,
    this.noPermission = false,
    this.failHistory = false,
    this.emptyHistory = false,
    this.longName = false,
    this.truncated = false,
  });

  final bool holdHistory;
  final bool noPermission;
  final bool failHistory;
  final bool emptyHistory;
  final bool longName;
  final bool truncated;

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
    return CustomerPriceRuleSearchResultDto(
      page: CursorPageDto(items: t4f1SampleRules(), hasMore: false),
      availableActions: const [PricingAvailableActions.createManual],
      totalCount: 24,
      quickCounts: t4f1SampleQuickCounts,
      overallCount: 24,
    );
  }

  @override
  Future<CustomerPriceRuleDetailDto> getDetail({
    required String ruleId,
    required DateTime businessDate,
  }) async {
    return _protoDetail(longName: longName);
  }

  @override
  Future<CursorPageDto<CustomerPriceRuleActivityDto>> getHistory({
    required String ruleId,
    String? cursor,
    int limit = 50,
  }) async {
    if (holdHistory && limit == 100) await Completer<void>().future;
    if (noPermission && limit == 100) {
      throw const AppException(PricingErrorCodes.noPermission);
    }
    if (failHistory && limit == 100) {
      throw const AppException(PricingErrorCodes.systemError);
    }
    if (emptyHistory && limit == 100) {
      return const CursorPageDto(items: [], hasMore: false);
    }
    if (truncated && limit == 100) {
      final offset = cursor == null ? 0 : int.tryParse(cursor) ?? 0;
      final end = (offset + 100).clamp(0, 1050);
      final base = _protoActivities();
      final pageItems = [
        for (var i = offset; i < end; i++)
          i < base.length
              ? base[i]
              : activityUpdated(
                  id: 'extra-$i',
                  createdAt: _fixedNow.subtract(Duration(days: i)),
                ),
      ];
      return CursorPageDto(
        items: pageItems,
        nextCursor: end < 1050 ? '$end' : null,
        hasMore: end < 1050,
      );
    }
    return CursorPageDto(items: _protoActivities(), hasMore: false);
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
    await tester.pump(const Duration(milliseconds: 150));
  }
}

Future<void> _capture(
  WidgetTester tester, {
  required String fileName,
  required int width,
  int? height,
  double textScale = 1.0,
  required _GoldenHistoryRepo repo,
  Future<void> Function()? act,
}) async {
  debugDisableShadows = false;
  try {
    await _captureInner(
      tester,
      fileName: fileName,
      width: width,
      height: height,
      textScale: textScale,
      repo: repo,
      act: act,
    );
  } finally {
    debugDisableShadows = true;
  }
}

Future<void> _captureInner(
  WidgetTester tester, {
  required String fileName,
  required int width,
  int? height,
  double textScale = 1.0,
  required _GoldenHistoryRepo repo,
  Future<void> Function()? act,
}) async {
  final narrow = width < 840;
  final h = height ?? (narrow ? 844 : 800);
  tester.view.physicalSize = Size(width.toDouble(), h.toDouble());
  tester.view.devicePixelRatio = 1.0;
  if (width == 390) {
    tester.view.padding = const FakeViewPadding(top: 30, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 30, bottom: 34);
  }
  addTearDown(tester.view.reset);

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
    ..registerSingleton<CustomerPriceRuleRepository>(repo);

  final key = GlobalKey();
  final rootNavKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootNavKey,
    initialLocation: '/pricing/r1/history',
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
            builder: (context, state) => const PricingListPage(),
            routes: [
              GoRoute(
                path: ':ruleId',
                parentNavigatorKey: rootNavKey,
                pageBuilder: (context, state) => PricingSubroutePage<void>(
                  key: state.pageKey,
                  maxWidth: 760,
                  maxHeightFactor: 0.92,
                  hideWhenCovered: true,
                  child: PricingDetailPage(
                    ruleId: state.pathParameters['ruleId']!,
                  ),
                ),
                routes: [
                  GoRoute(
                    path: 'history',
                    parentNavigatorKey: rootNavKey,
                    pageBuilder: (context, state) => PricingSubroutePage<void>(
                      key: state.pageKey,
                      maxWidth: 1080,
                      maxHeightFactor: 0.92,
                      child: PricingHistoryPage(
                        ruleId: state.pathParameters['ruleId']!,
                        now: () => _fixedNow,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: VTheme.lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        routerConfig: router,
      ),
    ),
  );
  await _pump(tester);

  if (act != null) {
    await act();
    await _pump(tester);
  }

  await expectLater(
    find.byKey(key),
    matchesGoldenFile(
      '${repoRoot()}/apps/erp/test/goldens/T4/T4-F6/flutter-$fileName-$width.png',
    ),
  );
}

void main() {
  setUpAll(() async {
    await loadInterFont();
    await _loadExtraFonts();
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  for (final width in [390, 1280]) {
    testWidgets('$width history__loaded', (tester) async {
      await _capture(
        tester,
        fileName: 'history__loaded',
        width: width,
        repo: _GoldenHistoryRepo(),
      );
    });

    testWidgets('$width history__quick-price', (tester) async {
      await _capture(
        tester,
        fileName: 'history__quick-price',
        width: width,
        repo: _GoldenHistoryRepo(),
        act: () async {
          await tester.tap(
            find.byKey(const Key('price_rule_history_quick_priceEdit')),
          );
        },
      );
    });

    testWidgets('$width history__quick-toggle', (tester) async {
      await _capture(
        tester,
        fileName: 'history__quick-toggle',
        width: width,
        repo: _GoldenHistoryRepo(),
        act: () async {
          await tester.tap(
            find.byKey(const Key('price_rule_history_quick_toggle')),
          );
        },
      );
    });

    testWidgets('$width history__search', (tester) async {
      await _capture(
        tester,
        fileName: 'history__search',
        width: width,
        repo: _GoldenHistoryRepo(),
        act: () async {
          if (width < 840) {
            await tester.tap(
              find.byKey(const Key('btn_price_rule_history_search')),
            );
            await _pump(tester);
            await tester.enterText(
              find.byKey(const Key('input_price_rule_history_search')),
              'đức',
            );
          } else {
            await tester.enterText(
              find.descendant(
                of: find.byKey(const Key('input_price_rule_history_search')),
                matching: find.byType(TextField),
              ),
              'đức',
            );
          }
        },
      );
    });

    testWidgets('$width history__filtered', (tester) async {
      await _capture(
        tester,
        fileName: 'history__filtered',
        width: width,
        repo: _GoldenHistoryRepo(),
        act: () async {
          await tester.tap(
            find.byKey(const Key('btn_price_rule_history_filter')),
          );
          await _pump(tester);
          if (width < 840) {
            await tester.tap(find.widgetWithText(VChip, 'Sửa giá'));
            await tester.tap(find.widgetWithText(VChip, '90 ngày gần đây'));
            await tester.tap(find.text('Áp dụng'));
          } else {
            await tester.tap(
              find.byKey(const Key('price_rule_history_filter_type_updated')),
            );
            await tester.tap(
              find.byKey(const Key('price_rule_history_filter_time_days90')),
            );
            await tester.tap(
              find.byKey(const Key('btn_price_rule_history_filter_apply')),
            );
          }
        },
      );
    });

    testWidgets('$width history__filtered-actor', (tester) async {
      await _capture(
        tester,
        fileName: 'history__filtered-actor',
        width: width,
        repo: _GoldenHistoryRepo(),
      );
    });

    testWidgets('$width history__oldest', (tester) async {
      await _capture(
        tester,
        fileName: 'history__oldest',
        width: width,
        repo: _GoldenHistoryRepo(),
        act: () async {
          await tester.tap(
            find.byKey(const Key('btn_price_rule_history_order')),
          );
        },
      );
    });

    testWidgets('$width history__more', (tester) async {
      await _capture(
        tester,
        fileName: 'history__more',
        width: width,
        repo: _GoldenHistoryRepo(),
      );
    });

    testWidgets('$width history__empty', (tester) async {
      await _capture(
        tester,
        fileName: 'history__empty',
        width: width,
        repo: _GoldenHistoryRepo(emptyHistory: true),
      );
    });

    testWidgets('$width history__no-result', (tester) async {
      await _capture(
        tester,
        fileName: 'history__no-result',
        width: width,
        repo: _GoldenHistoryRepo(),
        act: () async {
          if (width < 840) {
            await tester.tap(
              find.byKey(const Key('btn_price_rule_history_search')),
            );
            await _pump(tester);
            await tester.enterText(
              find.byKey(const Key('input_price_rule_history_search')),
              'giá sàn',
            );
          } else {
            await tester.enterText(
              find.descendant(
                of: find.byKey(const Key('input_price_rule_history_search')),
                matching: find.byType(TextField),
              ),
              'giá sàn',
            );
          }
        },
      );
    });

    testWidgets('$width history__loading', (tester) async {
      await _capture(
        tester,
        fileName: 'history__loading',
        width: width,
        repo: _GoldenHistoryRepo(holdHistory: true),
      );
    });

    testWidgets('$width history__error', (tester) async {
      await _capture(
        tester,
        fileName: 'history__error',
        width: width,
        repo: _GoldenHistoryRepo(failHistory: true),
      );
    });

    testWidgets('$width history__no-permission', (tester) async {
      await _capture(
        tester,
        fileName: 'history__no-permission',
        width: width,
        repo: _GoldenHistoryRepo(noPermission: true),
      );
    });

    testWidgets('$width history__long-name', (tester) async {
      await _capture(
        tester,
        fileName: 'history__long-name',
        width: width,
        repo: _GoldenHistoryRepo(longName: true),
      );
    });

    testWidgets('$width history-sheet__filter', (tester) async {
      await _capture(
        tester,
        fileName: 'history-sheet__filter',
        width: width,
        repo: _GoldenHistoryRepo(),
        act: () async {
          await tester.tap(
            find.byKey(const Key('btn_price_rule_history_filter')),
          );
        },
      );
    });

    testWidgets('$width history-sheet__filter-selected', (tester) async {
      await _capture(
        tester,
        fileName: 'history-sheet__filter-selected',
        width: width,
        repo: _GoldenHistoryRepo(),
        act: () async {
          await tester.tap(
            find.byKey(const Key('btn_price_rule_history_filter')),
          );
          await _pump(tester);
          if (width < 840) {
            await tester.tap(find.widgetWithText(VChip, 'Sửa giá'));
            await tester.tap(find.widgetWithText(VChip, '30 ngày gần đây'));
          } else {
            await tester.tap(
              find.byKey(const Key('price_rule_history_filter_type_updated')),
            );
            await tester.tap(
              find.byKey(const Key('price_rule_history_filter_time_days30')),
            );
          }
        },
      );
    });

    testWidgets('$width history-sheet__activity', (tester) async {
      await _capture(
        tester,
        fileName: 'history-sheet__activity',
        width: width,
        repo: _GoldenHistoryRepo(),
        act: width < 840
            ? () async {
                await tester.tap(
                  find.byKey(const Key('price_rule_history_row_a5')),
                );
              }
            : null,
      );
    });

    testWidgets('$width history-sheet__activity-created', (tester) async {
      await _capture(
        tester,
        fileName: 'history-sheet__activity-created',
        width: width,
        repo: _GoldenHistoryRepo(),
        act: width < 840
            ? () async {
                await tester.scrollUntilVisible(
                  find.byKey(const Key('price_rule_history_row_a1')),
                  200,
                  scrollable: find
                      .descendant(
                        of: find.byKey(const Key('price_rule_history_narrow')),
                        matching: find.byType(Scrollable),
                      )
                      .first,
                );
                await tester.tap(
                  find.byKey(const Key('price_rule_history_row_a1')),
                );
              }
            : null,
      );
    });

    testWidgets('$width history__real-shape', (tester) async {
      await _capture(
        tester,
        fileName: 'history__real-shape',
        width: width,
        repo: _GoldenHistoryRepo(),
      );
    });

    testWidgets('$width history__truncated', (tester) async {
      await _capture(
        tester,
        fileName: 'history__truncated',
        width: width,
        repo: _GoldenHistoryRepo(truncated: true),
        act: width < 840
            ? () async {
                final scrollable = tester.state<ScrollableState>(
                  find
                      .descendant(
                        of: find.byKey(const Key('price_rule_history_narrow')),
                        matching: find.byType(Scrollable),
                      )
                      .first,
                );
                scrollable.position.jumpTo(
                  scrollable.position.maxScrollExtent,
                );
              }
            : null,
      );
    });
  }

  testWidgets('840 history__loaded', (tester) async {
    await _capture(
      tester,
      fileName: 'history__loaded',
      width: 840,
      repo: _GoldenHistoryRepo(),
    );
  });

  testWidgets('320 history__loaded', (tester) async {
    await _capture(
      tester,
      fileName: 'history__loaded',
      width: 320,
      height: 568,
      textScale: 1.3,
      repo: _GoldenHistoryRepo(),
    );
  });

  testWidgets('390 history-sheet__activity-disabled', (tester) async {
    await _capture(
      tester,
      fileName: 'history-sheet__activity-disabled',
      width: 390,
      repo: _GoldenHistoryRepo(),
      act: () async {
        await tester.tap(find.byKey(const Key('price_rule_history_row_a3')));
      },
    );
  });
}
