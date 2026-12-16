// T4-F3 Task 7 — ảnh PR-04 + 4 hộp để đối chiếu với prototype (apps/erp/test/goldens/T4/T4-F3).
// Cập nhật: cd apps/erp && flutter test test/features/pricing/presentation/t4f3_form_golden_test.dart --update-goldens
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
import 'package:erp/features/pricing/logic/price_rule_form_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_form_state.dart';
import 'package:erp/features/pricing/logic/price_rule_form_view.dart';
import 'package:erp/features/pricing/logic/price_rule_list_filters.dart';
import 'package:erp/features/pricing/presentation/pages/pricing_form_page.dart';
import 'package:erp/features/pricing/presentation/pages/pricing_list_page.dart';
import 'package:erp/features/pricing/presentation/routing/pricing_leave_guard.dart';
import 'package:erp/features/pricing/presentation/routing/pricing_subroute_page.dart';
import 'package:erp/features/pricing/presentation/widgets/form/price_rule_form_prompts.dart';
import 'package:erp/features/pricing/presentation/widgets/form/price_rule_overwrite_dialog.dart';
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

CustomerPriceRuleDetailDto _editRule({
  List<String> availableActions = const [
    CustomerPriceRuleAvailableActions.edit,
    CustomerPriceRuleAvailableActions.disable,
    CustomerPriceRuleAvailableActions.history,
  ],
}) {
  return CustomerPriceRuleDetailDto(
    id: 'r1',
    customer: const CustomerRefDto(
      customerId: '7c9e6679-7425-40de-944b-e07fc1f90ae7',
      displayName: 'Công ty TNHH Thú y An Phát',
      status: 'active',
    ),
    productUnit: const ProductUnitRefDto(
      productId: 'p1',
      productName: 'Amoxicillin 500mg',
      productUnitId: 'u1',
      unitName: 'Hộp',
      sellableStatus: 'active',
    ),
    price: const MoneyDto(amountMinor: 105000, currencyCode: 'VND'),
    effectivePeriod: EffectivePeriodDto(
      effectiveFrom: DateTime.utc(2026, 7, 1),
      effectiveTo: null,
    ),
    ruleType: CustomerPriceRuleType.specialPrice,
    sourceType: CustomerPriceRuleSourceType.manual,
    persistedStatus: CustomerPriceRuleStatus.active,
    derivedStatus: CustomerPriceRuleDerivedStatus.applying,
    note: 'Theo hợp đồng đại lý Q4',
    validationOutcome: const RuleValidationOutcomeDto(
      outcome: 'valid',
      warningCodes: [],
      blockingCodes: [],
      floorPriceHidden: false,
      listPrice: MoneyDto(amountMinor: 115741, currencyCode: 'VND'),
      floorPrice: MoneyDto(amountMinor: 90741, currencyCode: 'VND'),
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
    createdAt: DateTime(2026, 10, 5, 10, 21),
    updatedBy: 'u1',
    updatedAt: DateTime(2026, 10, 5, 10, 21),
    updatedByName: 'Nguyễn Thị Lan',
    version: 2,
    availableActions: availableActions,
  );
}

class _GoldenFormRepo extends FakeCustomerPriceRuleRepository {
  bool holdDetail = false;
  bool notFoundDetail = false;
  bool noPermissionDetail = false;
  bool holdCreate = false;
  bool failCreate = false;
  bool noPermissionCreate = false;
  bool duplicateCreate = false;
  bool stateChangedUpdate = false;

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
    if (holdDetail) {
      await Completer<void>().future;
    }
    if (notFoundDetail) {
      throw const AppException(PricingErrorCodes.notFound);
    }
    if (noPermissionDetail) {
      return _editRule(availableActions: const []);
    }
    return _editRule();
  }

  @override
  Future<CreateCustomerPriceRuleResult> create({
    required String customerId,
    required String productId,
    required String productUnitId,
    required int rulePriceMinor,
    required String currencyCode,
    required DateTime effectiveFrom,
    DateTime? effectiveTo,
    String? note,
    required bool acknowledgeFloorWarning,
    bool acknowledgeOverwrite = false,
    required String idempotencyKey,
  }) async {
    if (holdCreate) {
      await Completer<void>().future;
    }
    if (noPermissionCreate) {
      throw const AppException(PricingErrorCodes.noPermission);
    }
    if (failCreate) {
      throw const AppException(PricingErrorCodes.systemError);
    }
    if (duplicateCreate && !acknowledgeOverwrite) {
      throw const AppException(
        PricingErrorCodes.duplicateActiveRule,
        details: {
          'conflictingRuleId': 'r1',
          'reason': 'overwriteRequired',
          'conflictingRule': {
            'id': 'r1',
            'rulePriceMinor': 105000,
            'currencyCode': 'VND',
            'effectiveFrom': '2026-07-01',
            'effectiveTo': null,
            'derivedStatus': 'applying',
          },
        },
      );
    }
    return super.create(
      customerId: customerId,
      productId: productId,
      productUnitId: productUnitId,
      rulePriceMinor: rulePriceMinor,
      currencyCode: currencyCode,
      effectiveFrom: effectiveFrom,
      effectiveTo: effectiveTo,
      note: note,
      acknowledgeFloorWarning: acknowledgeFloorWarning,
      acknowledgeOverwrite: acknowledgeOverwrite,
      idempotencyKey: idempotencyKey,
    );
  }

  @override
  Future<CustomerPriceRuleDetailDto> update({
    required String ruleId,
    required int expectedVersion,
    required int rulePriceMinor,
    required DateTime effectiveFrom,
    DateTime? effectiveTo,
    String? note,
    required bool acknowledgeFloorWarning,
    bool acknowledgeOverwrite = false,
    String? changeReason,
  }) async {
    if (stateChangedUpdate) {
      throw const AppException(PricingErrorCodes.stateChanged);
    }
    return super.update(
      ruleId: ruleId,
      expectedVersion: expectedVersion,
      rulePriceMinor: rulePriceMinor,
      effectiveFrom: effectiveFrom,
      effectiveTo: effectiveTo,
      note: note,
      acknowledgeFloorWarning: acknowledgeFloorWarning,
      acknowledgeOverwrite: acknowledgeOverwrite,
      changeReason: changeReason,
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

Future<void> _pump(WidgetTester tester, [int steps = 4]) async {
  for (var i = 0; i < steps; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void _seedFilled(
  WidgetTester tester,
  PriceRuleFormCubit cubit, {
  int? priceMinor = 105000,
  int? listMinor = 115741,
  int? floorMinor = 90741,
  bool floorHidden = false,
  bool withUnit = true,
  DateTime? effectiveTo,
  String? note = 'Theo hợp đồng đại lý Q4',
}) {
  final unit = PriceRuleUnitOption(
    productUnitId: 'u1',
    unitName: 'Hộp',
    isBase: true,
    listPriceMinor: listMinor,
    floorPriceMinor: floorHidden ? null : floorMinor,
    floorPriceHidden: floorHidden,
  );
  cubit
    ..selectCustomer(
      customerId: 'c1',
      customerName: 'Công ty TNHH Thú y An Phát',
    )
    ..selectProduct(
      PriceRuleProductOption(
        productId: 'p1',
        productName: 'Amoxicillin 500mg',
        currencyCode: 'VND',
        units: [unit],
      ),
    );
  if (withUnit) {
    cubit.selectProductUnit(unit);
  }
  if (priceMinor != null) {
    cubit.updatePrice(priceMinor);
  }
  if (effectiveTo != null) {
    cubit.updateDates(effectiveTo: effectiveTo);
  }
  if (note != null) {
    cubit.updateNote(note);
  }
}

Future<void> _syncInputTexts(
  WidgetTester tester, {
  String? priceText,
  String? noteText,
}) async {
  if (priceText != null &&
      find.byKey(const Key('input_price_rule_price')).evaluate().isNotEmpty) {
    await tester.enterText(
      find.byKey(const Key('input_price_rule_price')),
      priceText,
    );
    await tester.pump();
  }
  if (noteText != null &&
      find.byKey(const Key('input_price_rule_note')).evaluate().isNotEmpty) {
    await tester.enterText(
      find.byKey(const Key('input_price_rule_note')),
      noteText,
    );
    await tester.pump();
  }
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump();
  for (final e in find.byType(Scrollable).evaluate()) {
    final state = (e as StatefulElement).state;
    if (state is ScrollableState && state.position.hasPixels) {
      state.position.jumpTo(0);
    }
  }
  await tester.pump();
}

/// Bóng hộp (t4.css:544) vẽ mờ như app thật: test mặc định tắt bóng ⇒ dải
/// xám đặc. Bật trước khi dựng cây, trả lại trong thân test trước khi binding
/// kiểm bất biến (cùng cách t4f2_filter_sort_golden_test.dart).
Future<void> _capture(
  WidgetTester tester, {
  required String fileName,
  required int width,
  required String targetLocation,
  Object? targetExtra,
  _GoldenFormRepo? repo,
  bool settleBeforeAct = true,
  Future<void> Function(BuildContext formCtx, PriceRuleFormCubit cubit)? act,
}) async {
  debugDisableShadows = false;
  try {
    await _captureInner(
      tester,
      fileName: fileName,
      width: width,
      targetLocation: targetLocation,
      targetExtra: targetExtra,
      repo: repo,
      settleBeforeAct: settleBeforeAct,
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
  required String targetLocation,
  Object? targetExtra,
  _GoldenFormRepo? repo,
  bool settleBeforeAct = true,
  Future<void> Function(BuildContext formCtx, PriceRuleFormCubit cubit)? act,
}) async {
  final narrow = width == 390;
  tester.view.physicalSize = Size(width.toDouble(), narrow ? 844 : 800);
  tester.view.devicePixelRatio = 1.0;
  if (narrow) {
    tester.view.padding = const FakeViewPadding(top: 30, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 30, bottom: 34);
  }
  addTearDown(tester.view.reset);

  final fake = repo ?? _GoldenFormRepo();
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

  final rootNavKey = GlobalKey<NavigatorState>();
  final captureKey = GlobalKey();
  final router = GoRouter(
    navigatorKey: rootNavKey,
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
            builder: (context, state) => const PricingListPage(),
            routes: [
              GoRoute(
                path: 'new',
                parentNavigatorKey: rootNavKey,
                onExit: PricingLeaveGuard.onExit,
                pageBuilder: (context, state) => PricingSubroutePage<void>(
                  key: state.pageKey,
                  maxWidth: 640,
                  maxHeightFactor: 0.92,
                  hideWhenCovered: true,
                  child: const PricingFormPage(),
                ),
              ),
              GoRoute(
                path: ':ruleId/edit',
                parentNavigatorKey: rootNavKey,
                onExit: PricingLeaveGuard.onExit,
                pageBuilder: (context, state) => PricingSubroutePage<void>(
                  key: state.pageKey,
                  maxWidth: 640,
                  maxHeightFactor: 0.92,
                  hideWhenCovered: true,
                  child: PricingFormPage(
                    ruleId: state.pathParameters['ruleId']!,
                    initialRule: state.extra as CustomerPriceRuleDetailDto?,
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
      builder: (context, child) => RepaintBoundary(
        key: captureKey,
        child: child,
      ),
      routerConfig: router,
    ),
  );
  await _pump(tester);

  router.push(targetLocation, extra: targetExtra);
  await _pump(tester, settleBeforeAct ? 4 : 2);

  if (act != null) {
    final formFinder = find.byType(PricingFormPage);
    final ctx = tester.element(formFinder);
    final innerFinder = find.descendant(
      of: formFinder,
      matching: find.byWidgetPredicate(
        (w) =>
            w.key == const Key('wgt_e02_u04_fr01_01') ||
            w.key == const Key('wgt_e02_u06_fr01_01'),
      ),
    );
    final targetCtx = innerFinder.evaluate().isNotEmpty
        ? tester.element(innerFinder)
        : ctx;
    final cubit = targetCtx.read<PriceRuleFormCubit>();
    await act(targetCtx, cubit);
    await _pump(tester);
  }

  final outPath = '${repoRoot()}/apps/erp/test/goldens/T4/T4-F3/$fileName';
  await expectLater(find.byKey(captureKey), matchesGoldenFile(outPath));
}

void main() {
  late DateTime Function() origToday;

  setUpAll(() async {
    await loadInterFont();
    await _loadExtraFonts();
  });

  setUp(() {
    origToday = priceRuleToday;
    priceRuleToday = () => DateTime.utc(2026, 11, 22);
  });

  tearDown(() async {
    priceRuleToday = origToday;
    await GetIt.instance.reset();
  });

  for (final width in const [390, 1280]) {
    testWidgets('$width form__new', (tester) async {
      await _capture(
        tester,
        fileName: 'flutter-form__new-$width.png',
        width: width,
        targetLocation: '/pricing/new',
      );
    });

    testWidgets('$width form__customer-picked', (tester) async {
      await _capture(
        tester,
        fileName: 'flutter-form__customer-picked-$width.png',
        width: width,
        targetLocation: '/pricing/new',
        act: (ctx, cubit) async {
          cubit
            ..selectCustomer(
              customerId: 'c1',
              customerName: 'Công ty TNHH Thú y An Phát',
            )
            ..selectProduct(
              const PriceRuleProductOption(
                productId: 'p1',
                productName: 'Amoxicillin 500mg',
                currencyCode: 'VND',
                units: [
                  PriceRuleUnitOption(
                    productUnitId: 'u1',
                    unitName: 'Hộp',
                    isBase: true,
                    listPriceMinor: 115741,
                  ),
                ],
              ),
            );
        },
      );
    });

    testWidgets('$width form__filled', (tester) async {
      await _capture(
        tester,
        fileName: 'flutter-form__filled-$width.png',
        width: width,
        targetLocation: '/pricing/new',
        act: (ctx, cubit) async {
          _seedFilled(tester, cubit);
          await _syncInputTexts(
            tester,
            priceText: '105000',
            noteText: 'Theo hợp đồng đại lý Q4',
          );
        },
      );
    });

    testWidgets('$width form__price-only-list', (tester) async {
      await _capture(
        tester,
        fileName: 'flutter-form__price-only-list-$width.png',
        width: width,
        targetLocation: '/pricing/new',
        act: (ctx, cubit) async {
          _seedFilled(
            tester,
            cubit,
            withUnit: false,
            floorHidden: true,
            floorMinor: null,
          );
          await _syncInputTexts(
            tester,
            priceText: '105000',
            noteText: 'Theo hợp đồng đại lý Q4',
          );
        },
      );
    });

    testWidgets('$width form__below-floor', (tester) async {
      await _capture(
        tester,
        fileName: 'flutter-form__below-floor-$width.png',
        width: width,
        targetLocation: '/pricing/new',
        act: (ctx, cubit) async {
          _seedFilled(tester, cubit, priceMinor: 85000);
          await _syncInputTexts(
            tester,
            priceText: '85000',
            noteText: 'Theo hợp đồng đại lý Q4',
          );
        },
      );
    });

    testWidgets('$width form__above-list', (tester) async {
      await _capture(
        tester,
        fileName: 'flutter-form__above-list-$width.png',
        width: width,
        targetLocation: '/pricing/new',
        act: (ctx, cubit) async {
          _seedFilled(tester, cubit, priceMinor: 135000);
          await _syncInputTexts(
            tester,
            priceText: '135000',
            noteText: 'Theo hợp đồng đại lý Q4',
          );
        },
      );
    });

    testWidgets('$width form__conflict', (tester) async {
      final repo = _GoldenFormRepo()..duplicateCreate = true;
      await _capture(
        tester,
        fileName: 'flutter-form__conflict-$width.png',
        width: width,
        targetLocation: '/pricing/new',
        repo: repo,
        act: (ctx, cubit) async {
          _seedFilled(tester, cubit);
          await _syncInputTexts(
            tester,
            priceText: '105000',
            noteText: 'Theo hợp đồng đại lý Q4',
          );
          unawaited(cubit.submit());
          await _pump(tester);
          await tester.tap(find.text('Hủy').last);
        },
      );
    });

    testWidgets('$width form__submitting', (tester) async {
      final repo = _GoldenFormRepo()..holdCreate = true;
      await _capture(
        tester,
        fileName: 'flutter-form__submitting-$width.png',
        width: width,
        targetLocation: '/pricing/new',
        repo: repo,
        act: (ctx, cubit) async {
          _seedFilled(tester, cubit);
          await _syncInputTexts(
            tester,
            priceText: '105000',
            noteText: 'Theo hợp đồng đại lý Q4',
          );
          unawaited(cubit.submit());
        },
      );
    });

    testWidgets('$width form__save-error', (tester) async {
      final repo = _GoldenFormRepo()..failCreate = true;
      await _capture(
        tester,
        fileName: 'flutter-form__save-error-$width.png',
        width: width,
        targetLocation: '/pricing/new',
        repo: repo,
        act: (ctx, cubit) async {
          _seedFilled(tester, cubit);
          await _syncInputTexts(
            tester,
            priceText: '105000',
            noteText: 'Theo hợp đồng đại lý Q4',
          );
          await cubit.submit();
        },
      );
    });

    testWidgets('$width form__note-long', (tester) async {
      await _capture(
        tester,
        fileName: 'flutter-form__note-long-$width.png',
        width: width,
        targetLocation: '/pricing/new',
        act: (ctx, cubit) async {
          const longNote =
              'Áp dụng theo hợp đồng đại lý quý 4/2026, số HĐ 12/2026/AP-VET, giao hàng tại kho Thủ Đức.';
          _seedFilled(
            tester,
            cubit,
            effectiveTo: DateTime.utc(2026, 12, 31),
            note: longNote,
          );
          await _syncInputTexts(
            tester,
            priceText: '105000',
            noteText: longNote,
          );
        },
      );
    });

    testWidgets('$width form__no-permission', (tester) async {
      final repo = _GoldenFormRepo()..noPermissionCreate = true;
      await _capture(
        tester,
        fileName: 'flutter-form__no-permission-$width.png',
        width: width,
        targetLocation: '/pricing/new',
        repo: repo,
        act: (ctx, cubit) async {
          _seedFilled(tester, cubit);
          await cubit.submit();
        },
      );
    });

    testWidgets('$width form-edit__edit', (tester) async {
      await _capture(
        tester,
        fileName: 'flutter-form-edit__edit-$width.png',
        width: width,
        targetLocation: '/pricing/r1/edit',
        targetExtra: _editRule(),
      );
    });

    testWidgets('$width form-edit__edit-dates', (tester) async {
      await _capture(
        tester,
        fileName: 'flutter-form-edit__edit-dates-$width.png',
        width: width,
        targetLocation: '/pricing/r1/edit',
        targetExtra: _editRule(),
        act: (ctx, cubit) async {
          cubit
            ..updatePrice(99000)
            ..updateDates(effectiveTo: DateTime.utc(2026, 12, 31));
          await _syncInputTexts(tester, priceText: '99000');
        },
      );
    });

    testWidgets('$width form-edit__edit-below', (tester) async {
      await _capture(
        tester,
        fileName: 'flutter-form-edit__edit-below-$width.png',
        width: width,
        targetLocation: '/pricing/r1/edit',
        targetExtra: _editRule(),
        act: (ctx, cubit) async {
          cubit.updatePrice(88000);
          await _syncInputTexts(tester, priceText: '88000');
        },
      );
    });

    testWidgets('$width form-edit__state-changed', (tester) async {
      final repo = _GoldenFormRepo()..stateChangedUpdate = true;
      await _capture(
        tester,
        fileName: 'flutter-form-edit__state-changed-$width.png',
        width: width,
        targetLocation: '/pricing/r1/edit',
        targetExtra: _editRule(),
        repo: repo,
        act: (ctx, cubit) async {
          cubit.updatePrice(99000);
          await _syncInputTexts(tester, priceText: '99000');
          await cubit.submit();
        },
      );
    });

    testWidgets('$width form-edit__no-permission', (tester) async {
      final repo = _GoldenFormRepo()..noPermissionDetail = true;
      await _capture(
        tester,
        fileName: 'flutter-form-edit__no-permission-$width.png',
        width: width,
        targetLocation: '/pricing/r1/edit',
        repo: repo,
      );
    });

    testWidgets('$width form-sheet__effective-to', (tester) async {
      await _capture(
        tester,
        fileName: 'flutter-form-sheet__effective-to-$width.png',
        width: width,
        targetLocation: '/pricing/new',
        act: (ctx, cubit) async {
          _seedFilled(tester, cubit);
          await _syncInputTexts(
            tester,
            priceText: '105000',
            noteText: 'Theo hợp đồng đại lý Q4',
          );
          unawaited(
            pickPriceRuleEffectiveTo(
              ctx,
              current: null,
              minDate: DateTime.utc(2026, 11, 22),
            ),
          );
        },
      );
    });

    testWidgets('$width form-sheet__overwrite', (tester) async {
      await _capture(
        tester,
        fileName: 'flutter-form-sheet__overwrite-$width.png',
        width: width,
        targetLocation: '/pricing/new',
        act: (ctx, cubit) async {
          _seedFilled(tester, cubit);
          await _syncInputTexts(
            tester,
            priceText: '105000',
            noteText: 'Theo hợp đồng đại lý Q4',
          );
          unawaited(
            confirmPriceRuleOverwrite(
              ctx,
              summary: PriceRuleOverwriteSummary(
                customerName: 'Công ty TNHH Thú y An Phát',
                productName: 'Amoxicillin 500mg',
                unitName: 'Hộp',
                conflict: PriceRuleConflictDto(
                  id: 'r1',
                  priceMinor: 105000,
                  currencyCode: 'VND',
                  effectiveFrom: DateTime.utc(2026, 7, 1),
                  effectiveTo: null,
                  derivedStatus: CustomerPriceRuleDerivedStatus.applying,
                ),
                newPriceMinor: 105000,
                currencyCode: 'VND',
                newFrom: DateTime.utc(2026, 11, 22),
                newTo: null,
                mode: PriceRuleFormMode.create,
              ),
            ),
          );
        },
      );
    });

    testWidgets('$width form-sheet__leave', (tester) async {
      await _capture(
        tester,
        fileName: 'flutter-form-sheet__leave-$width.png',
        width: width,
        targetLocation: '/pricing/new',
        act: (ctx, cubit) async {
          _seedFilled(tester, cubit);
          await _syncInputTexts(
            tester,
            priceText: '105000',
            noteText: 'Theo hợp đồng đại lý Q4',
          );
          unawaited(confirmPriceRuleLeave(ctx));
        },
      );
    });

    testWidgets('$width form-sheet__save-confirm', (tester) async {
      await _capture(
        tester,
        fileName: 'flutter-form-sheet__save-confirm-$width.png',
        width: width,
        targetLocation: '/pricing/r1/edit',
        targetExtra: _editRule(),
        act: (ctx, cubit) async {
          cubit.updatePrice(99000);
          await _syncInputTexts(tester, priceText: '99000');
          unawaited(
            confirmPriceRuleSave(
              ctx,
              oldPriceLabel: '105.000đ',
              newPriceLabel: '99.000đ',
              oldFromLabel: '01/07/2026',
              newFromLabel: '01/07/2026',
              oldToLabel: 'Không giới hạn',
              newToLabel: 'Không giới hạn',
              showOverwriteWarning: false,
            ),
          );
        },
      );
    });

    testWidgets('$width form-sheet__save-confirm-dates', (tester) async {
      await _capture(
        tester,
        fileName: 'flutter-form-sheet__save-confirm-dates-$width.png',
        width: width,
        targetLocation: '/pricing/r1/edit',
        targetExtra: _editRule(),
        act: (ctx, cubit) async {
          cubit
            ..updatePrice(99000)
            ..updateDates(effectiveTo: DateTime.utc(2026, 12, 31));
          await _syncInputTexts(tester, priceText: '99000');
          unawaited(
            confirmPriceRuleSave(
              ctx,
              oldPriceLabel: '105.000đ',
              newPriceLabel: '99.000đ',
              oldFromLabel: '01/07/2026',
              newFromLabel: '01/07/2026',
              oldToLabel: 'Không giới hạn',
              newToLabel: '31/12/2026',
              showOverwriteWarning: true,
            ),
          );
        },
      );
    });
  }

  // 5 ảnh thêm (plan mục Ảnh)
  testWidgets('390 form-edit__loading', (tester) async {
    final repo = _GoldenFormRepo()..holdDetail = true;
    await _capture(
      tester,
      fileName: 'flutter-form-edit__loading-390.png',
      width: 390,
      targetLocation: '/pricing/r1/edit',
      repo: repo,
      settleBeforeAct: false,
    );
  });

  testWidgets('1280 form-edit__loading', (tester) async {
    final repo = _GoldenFormRepo()..holdDetail = true;
    await _capture(
      tester,
      fileName: 'flutter-form-edit__loading-1280.png',
      width: 1280,
      targetLocation: '/pricing/r1/edit',
      repo: repo,
      settleBeforeAct: false,
    );
  });

  testWidgets('1280 form-edit__load-failed', (tester) async {
    final repo = _GoldenFormRepo()..notFoundDetail = true;
    await _capture(
      tester,
      fileName: 'flutter-form-edit__load-failed-1280.png',
      width: 1280,
      targetLocation: '/pricing/r404/edit',
      repo: repo,
    );
  });

  testWidgets('840 form__filled', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-form__filled-840.png',
      width: 840,
      targetLocation: '/pricing/new',
      act: (ctx, cubit) async {
        _seedFilled(tester, cubit);
        await _syncInputTexts(
          tester,
          priceText: '105000',
          noteText: 'Theo hợp đồng đại lý Q4',
        );
      },
    );
  });

  testWidgets('1280 form-sheet__save-confirm-from', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-form-sheet__save-confirm-from-1280.png',
      width: 1280,
      targetLocation: '/pricing/r1/edit',
      targetExtra: _editRule(),
      act: (ctx, cubit) async {
        cubit.updateDates(effectiveFrom: DateTime.utc(2026, 12, 1));
        unawaited(
          confirmPriceRuleSave(
            ctx,
            oldPriceLabel: '105.000đ',
            newPriceLabel: '105.000đ',
            oldFromLabel: '01/07/2026',
            newFromLabel: '01/12/2026',
            oldToLabel: 'Không giới hạn',
            newToLabel: 'Không giới hạn',
            showOverwriteWarning: true,
          ),
        );
      },
    );
  });
}
