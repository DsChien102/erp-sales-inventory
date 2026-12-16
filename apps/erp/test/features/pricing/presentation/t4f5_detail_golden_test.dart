// T4-F5 Task 8 — ảnh PR-08 để đối chiếu với prototype (apps/erp/test/goldens/T4/T4-F5).
// Cập nhật: cd apps/erp && flutter test test/features/pricing/presentation/t4f5_detail_golden_test.dart --update-goldens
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
import '../support/t4f1_sample_rules.dart';

final _serverToday = DateTime.utc(2026, 12, 4);

CustomerPriceRuleDetailDto _protoDetail(String variant) {
  final baseFrom = DateTime.utc(2026, 7, 1);
  String customer = 'Công ty TNHH Thú y An Phát';
  String? phone = '0283 812 4567';
  String product = 'Amoxicillin 500mg';
  String unit = 'Hộp';
  int price = 105000;
  int? listPrice = 125000;
  int? floorPrice = 98000;
  bool floorHidden = false;
  CustomerPriceRuleStatus persisted = CustomerPriceRuleStatus.active;
  CustomerPriceRuleDerivedStatus derived =
      CustomerPriceRuleDerivedStatus.applying;
  DateTime from = baseFrom;
  DateTime? to;
  List<String> warningCodes = const [];
  List<String> issueCodes = const [];
  List<String> actions = const ['edit', 'disable', 'history'];
  String? disabledByName;
  DateTime? disabledAt;
  String? disabledReason;

  switch (variant) {
    case 'below-floor':
      price = 92000;
      warningCodes = const ['below_floor_price'];
    case 'needs-review':
      customer = 'Công ty CP Dược Thú y Sài Gòn';
      phone = null;
      product = 'Vắc-xin 5 bệnh cho chó';
      unit = 'Lọ';
      price = 82000;
      listPrice = null;
      floorPrice = null;
      derived = CustomerPriceRuleDerivedStatus.needsReview;
      issueCodes = const ['product_unit_reference_inactive'];
      from = DateTime.utc(2026, 10, 10);
    case 'review-codes':
      derived = CustomerPriceRuleDerivedStatus.needsReview;
      issueCodes = const [
        'customer_reference_missing',
        'customer_reference_inactive',
        'product_unit_reference_missing',
        'product_unit_reference_inactive',
        'price_band_minor_units_invalid',
        'price_band_currency_mismatch',
      ];
    case 'disabled':
    case 'toast-disabled':
      persisted = CustomerPriceRuleStatus.disabled;
      derived = CustomerPriceRuleDerivedStatus.disabled;
      actions = const ['edit', 'reenable', 'history'];
      disabledByName = 'Trần Minh Đức';
      disabledAt = DateTime.utc(2026, 9, 2, 9, 40);
      disabledReason = 'Khách tạm ngưng nhập hàng';
    case 'disabled-no-reason':
      persisted = CustomerPriceRuleStatus.disabled;
      derived = CustomerPriceRuleDerivedStatus.disabled;
      actions = const ['edit', 'reenable', 'history'];
      disabledByName = null;
      disabledAt = DateTime.utc(2026, 9, 2, 9, 40);
      disabledReason = null;
    case 'disabled-expired':
      persisted = CustomerPriceRuleStatus.disabled;
      derived = CustomerPriceRuleDerivedStatus.disabled;
      from = DateTime.utc(2026, 3, 1);
      to = DateTime.utc(2026, 9, 30);
      actions = const ['edit', 'reenable', 'history'];
      disabledByName = 'Trần Minh Đức';
      disabledAt = DateTime.utc(2026, 9, 2, 9, 40);
      disabledReason = 'Khách tạm ngưng nhập hàng';
    case 'not-yet':
    case 'today-edge':
      derived = CustomerPriceRuleDerivedStatus.notYetEffective;
      from = DateTime.utc(2026, 12, 1);
      to = DateTime.utc(2027, 3, 31);
    case 'expired':
      derived = CustomerPriceRuleDerivedStatus.expired;
      from = DateTime.utc(2026, 3, 1);
      to = DateTime.utc(2026, 9, 30);
      actions = const ['edit', 'disable', 'history'];
    case 'floor-hidden':
      floorHidden = true;
      floorPrice = null;
    case 'no-actions':
      actions = const [];
  }

  return CustomerPriceRuleDetailDto(
    id: 'r1',
    customer: CustomerRefDto(
      customerId: 'c1',
      displayName: customer,
      phone: phone,
      status: 'active',
    ),
    productUnit: ProductUnitRefDto(
      productId: 'p1',
      productName: product,
      productUnitId: 'u1',
      unitName: unit,
      sellableStatus: 'active',
    ),
    price: MoneyDto(amountMinor: price, currencyCode: 'VND'),
    effectivePeriod: EffectivePeriodDto(effectiveFrom: from, effectiveTo: to),
    ruleType: CustomerPriceRuleType.specialPrice,
    sourceType: CustomerPriceRuleSourceType.manual,
    persistedStatus: persisted,
    derivedStatus: derived,
    validationOutcome: RuleValidationOutcomeDto(
      outcome: warningCodes.isNotEmpty ? 'warning' : 'valid',
      warningCodes: warningCodes,
      blockingCodes: const [],
      floorPriceHidden: floorHidden,
      listPrice: listPrice == null
          ? null
          : MoneyDto(amountMinor: listPrice, currencyCode: 'VND'),
      floorPrice: floorHidden || floorPrice == null
          ? null
          : MoneyDto(amountMinor: floorPrice, currencyCode: 'VND'),
    ),
    referenceHealth: CustomerPriceRuleReferenceHealthDto(
      customerState: CustomerPriceRuleReferenceState.valid,
      productUnitState: CustomerPriceRuleReferenceState.valid,
      priceBandState: CustomerPriceRulePriceBandState.current,
      issueCodes: issueCodes,
      usedStoredPriceBandSnapshot: false,
    ),
    sourceTrace: const CustomerPriceRuleSourceTraceDto(hidden: false),
    createdBy: 'u1',
    createdAt: baseFrom,
    updatedBy: 'u1',
    updatedAt: baseFrom,
    version: 3,
    availableActions: actions,
    disabledAt: disabledAt,
    disabledBy: disabledAt == null ? null : 'u2',
    disabledByName: disabledByName,
    disabledReason: disabledReason,
    serverToday: _serverToday,
  );
}

List<CustomerPriceRuleActivityDto> _protoActivities() => [
  CustomerPriceRuleActivityDto(
    id: 'a5',
    activityType: CustomerPriceRuleActivityType.updated,
    actor: const CustomerPriceRuleActivityActorDto(
      actorId: 'u1',
      displayName: 'Nguyễn Thị Lan',
      isSystemActor: false,
    ),
    sourceType: CustomerPriceRuleSourceType.manual,
    oldValue: const {'rule_price_minor': 110000},
    newValue: const {'rule_price_minor': 105000},
    reason: 'Theo hợp đồng đại lý Q4',
    sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
    sensitiveValuesHidden: false,
    createdAt: DateTime.utc(2026, 10, 5, 3, 21),
  ),
  CustomerPriceRuleActivityDto(
    id: 'a4',
    activityType: CustomerPriceRuleActivityType.reenabled,
    actor: const CustomerPriceRuleActivityActorDto(
      actorId: 'u2',
      displayName: 'Trần Minh Đức',
      isSystemActor: false,
    ),
    sourceType: CustomerPriceRuleSourceType.manual,
    oldValue: const {'rule_price_minor': 110000},
    newValue: const {'rule_price_minor': 110000},
    reason: '',
    sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
    sensitiveValuesHidden: false,
    createdAt: DateTime.utc(2026, 9, 18, 1, 5),
  ),
  CustomerPriceRuleActivityDto(
    id: 'a3',
    activityType: CustomerPriceRuleActivityType.disabled,
    actor: const CustomerPriceRuleActivityActorDto(
      actorId: 'u2',
      displayName: 'Trần Minh Đức',
      isSystemActor: false,
    ),
    sourceType: CustomerPriceRuleSourceType.manual,
    oldValue: const {'rule_price_minor': 110000},
    newValue: const {'rule_price_minor': 110000},
    reason: 'Khách tạm ngưng nhập hàng',
    sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
    sensitiveValuesHidden: false,
    createdAt: DateTime.utc(2026, 9, 2, 9, 40),
  ),
];

class _GoldenDetailRepo extends FakeCustomerPriceRuleRepository {
  _GoldenDetailRepo({
    required this.variant,
    this.holdDetail = false,
    this.detailError,
    this.emptyHistory = false,
    this.failHistory = false,
    this.holdDisable = false,
    this.holdPrecheck = false,
    this.precheckOutcome,
    this.failPrecheck = false,
    this.failReenable = false,
  });

  final String variant;
  final bool holdDetail;
  final AppException? detailError;
  final bool emptyHistory;
  final bool failHistory;
  final bool holdDisable;
  final bool holdPrecheck;
  final RuleValidationOutcomeDto? precheckOutcome;
  final bool failPrecheck;
  final bool failReenable;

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
    if (holdDetail) await Completer<void>().future;
    if (detailError != null) throw detailError!;
    return _protoDetail(variant);
  }

  @override
  Future<CursorPageDto<CustomerPriceRuleActivityDto>> getHistory({
    required String ruleId,
    String? cursor,
    int limit = 50,
  }) async {
    if (failHistory) throw const AppException(PricingErrorCodes.systemError);
    if (emptyHistory) return const CursorPageDto(items: [], hasMore: false);
    return CursorPageDto(items: _protoActivities(), hasMore: false);
  }

  @override
  Future<CustomerPriceRuleDetailDto> disable({
    required String ruleId,
    required int expectedVersion,
    String? reason,
  }) async {
    if (holdDisable) await Completer<void>().future;
    return _protoDetail('disabled');
  }

  @override
  Future<CustomerPriceRuleReenablePrecheckDto> precheckReenable({
    required String ruleId,
    required int expectedVersion,
    required DateTime businessDate,
  }) async {
    if (holdPrecheck) await Completer<void>().future;
    if (failPrecheck) throw const AppException(PricingErrorCodes.systemError);
    return CustomerPriceRuleReenablePrecheckDto(
      ruleVersion: expectedVersion,
      precheckToken: 'tk',
      businessDate: businessDate,
      validationOutcome: precheckOutcome ??
          const RuleValidationOutcomeDto(
            outcome: 'valid',
            warningCodes: [],
            blockingCodes: [],
            floorPriceHidden: false,
          ),
    );
  }

  @override
  Future<CustomerPriceRuleDetailDto> reenable({
    required String ruleId,
    required int expectedVersion,
    required DateTime businessDate,
    String? precheckToken,
    required bool acknowledgeFloorWarning,
    bool acknowledgeOverwrite = false,
  }) async {
    if (failReenable) throw const AppException(PricingErrorCodes.systemError);
    return _protoDetail('applying');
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
  required _GoldenDetailRepo repo,
  Future<void> Function()? act,
  PricingDetailArrival? arrival,
}) async {
  // Như t4f3_form_golden_test: test mặc định vẽ BoxShadow không mờ (dải xám
  // cứng dưới hộp) — bật bóng thật khi chụp.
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
      arrival: arrival,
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
  required _GoldenDetailRepo repo,
  Future<void> Function()? act,
  PricingDetailArrival? arrival,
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
  final router = GoRouter(
    initialLocation: width >= 840 ? '/pricing' : '/pricing/r1',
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
            routes: [
              GoRoute(
                path: ':ruleId',
                pageBuilder: (context, state) => PricingSubroutePage<void>(
                  key: state.pageKey,
                  maxWidth: 760,
                  maxHeightFactor: 0.92,
                  hideWhenCovered: true,
                  child: PricingDetailPage(
                    ruleId: state.pathParameters['ruleId']!,
                    arrival: arrival,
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
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: RepaintBoundary(key: key, child: child!),
      ),
      routerConfig: router,
    ),
  );
  await _pump(tester);

  if (width >= 840) {
    // Mở r1 từ bảng để dòng r1 tô xanh (F1 Q18).
    await tester.tap(find.text('Công ty TNHH Thú y An Phát').first);
    await _pump(tester);
  }

  if (act != null) {
    await act();
    await _pump(tester);
  }

  await expectLater(
    find.byKey(key),
    matchesGoldenFile(
      '${repoRoot()}/apps/erp/test/goldens/T4/T4-F5/$fileName',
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
      for (final variant in [
        'applying',
        'below-floor',
        'needs-review',
        'disabled',
        'disabled-no-reason',
        'not-yet',
        'expired',
        'floor-hidden',
        'no-actions',
      ]) {
        testWidgets('detail__$variant', (tester) async {
          await _capture(
            tester,
            fileName: 'flutter-detail__$variant-$width.png',
            width: width,
            repo: _GoldenDetailRepo(variant: variant),
          );
        });
      }

      testWidgets('detail__no-history', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-detail__no-history-$width.png',
          width: width,
          repo: _GoldenDetailRepo(variant: 'applying', emptyHistory: true),
        );
      });

      testWidgets('detail__loading', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-detail__loading-$width.png',
          width: width,
          repo: _GoldenDetailRepo(variant: 'applying', holdDetail: true),
        );
      });

      testWidgets('detail__not-found', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-detail__not-found-$width.png',
          width: width,
          repo: _GoldenDetailRepo(
            variant: 'applying',
            detailError: const AppException(PricingErrorCodes.notFound),
          ),
        );
      });

      testWidgets('detail__no-permission', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-detail__no-permission-$width.png',
          width: width,
          repo: _GoldenDetailRepo(
            variant: 'applying',
            detailError: const AppException(PricingErrorCodes.noPermission),
          ),
        );
      });

      testWidgets('detail__error', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-detail__error-$width.png',
          width: width,
          repo: _GoldenDetailRepo(
            variant: 'applying',
            detailError: const AppException(PricingErrorCodes.systemError),
          ),
        );
      });

      testWidgets('detail__toast-created', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-detail__toast-created-$width.png',
          width: width,
          repo: _GoldenDetailRepo(variant: 'applying'),
          // T4-F5 Review 1: đi đúng lối thật — chi tiết tự báo toast khi mở
          // với `PricingDetailArrival.created`.
          arrival: PricingDetailArrival.created,
        );
      });

      testWidgets('detail__toast-disabled', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-detail__toast-disabled-$width.png',
          width: width,
          repo: _GoldenDetailRepo(variant: 'toast-disabled'),
          act: () async {
            final ctx = tester.element(
              find.byKey(
                Key(
                  width < 840
                      ? 'btn_price_rule_detail_back'
                      : 'price_rule_detail_wide',
                ),
              ),
            );
            VToast.show(
              ctx,
              title: 'Đã tắt giá riêng',
              message: 'Giá riêng sẽ không áp dụng cho đơn hàng mới.',
              type: VToastType.success,
            );
          },
        );
      });

      testWidgets('detail__toast-reenable-error', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-detail__toast-reenable-error-$width.png',
          width: width,
          repo: _GoldenDetailRepo(variant: 'disabled', failReenable: true),
          act: () async {
            await tester.tap(find.byKey(const Key('btn_price_rule_reenable')));
            await _pump(tester);
            await tester.tap(
              find.byKey(const Key('btn_price_rule_reenable_confirm')),
            );
            await _pump(tester);
          },
        );
      });

      testWidgets('detail-sheet__actions', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-detail-sheet__actions-$width.png',
          width: width,
          repo: _GoldenDetailRepo(variant: 'applying'),
          act: width < 840
              ? () async {
                  await tester.ensureVisible(
                    find.byKey(const Key('btn_price_rule_detail_advanced')),
                  );
                  await tester.tap(
                    find.byKey(const Key('btn_price_rule_detail_advanced')),
                  );
                }
              : null,
        );
      });

      testWidgets('detail-sheet__actions-disabled', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-detail-sheet__actions-disabled-$width.png',
          width: width,
          repo: _GoldenDetailRepo(variant: 'disabled'),
        );
      });

      testWidgets('detail-sheet__disable', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-detail-sheet__disable-$width.png',
          width: width,
          repo: _GoldenDetailRepo(variant: 'applying'),
          act: () async {
            if (width < 840) {
              await tester.ensureVisible(
                find.byKey(const Key('btn_price_rule_detail_advanced')),
              );
              await tester.tap(
                find.byKey(const Key('btn_price_rule_detail_advanced')),
              );
              await _pump(tester);
              await tester.ensureVisible(
                find.byKey(const Key('btn_price_rule_disable')),
              );
            }
            await tester.tap(find.byKey(const Key('btn_price_rule_disable')));
          },
        );
      });

      testWidgets('detail-sheet__disable-submitting', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-detail-sheet__disable-submitting-$width.png',
          width: width,
          repo: _GoldenDetailRepo(variant: 'applying', holdDisable: true),
          act: () async {
            if (width < 840) {
              await tester.ensureVisible(
                find.byKey(const Key('btn_price_rule_detail_advanced')),
              );
              await tester.tap(
                find.byKey(const Key('btn_price_rule_detail_advanced')),
              );
              await _pump(tester);
              await tester.ensureVisible(
                find.byKey(const Key('btn_price_rule_disable')),
              );
            }
            await tester.tap(find.byKey(const Key('btn_price_rule_disable')));
            await _pump(tester);
            await tester.enterText(
              find.byKey(const Key('input_price_rule_disable_reason')),
              'Khách tạm ngưng nhập hàng',
            );
            await tester.tap(
              find.byKey(const Key('btn_price_rule_disable_confirm')),
            );
          },
        );
      });

      testWidgets('detail-sheet__reenable-loading', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-detail-sheet__reenable-loading-$width.png',
          width: width,
          repo: _GoldenDetailRepo(variant: 'disabled', holdPrecheck: true),
          act: () async {
            await tester.tap(find.byKey(const Key('btn_price_rule_reenable')));
          },
        );
      });

      testWidgets('detail-sheet__reenable', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-detail-sheet__reenable-$width.png',
          width: width,
          repo: _GoldenDetailRepo(variant: 'disabled'),
          act: () async {
            await tester.tap(find.byKey(const Key('btn_price_rule_reenable')));
          },
        );
      });

      testWidgets('detail-sheet__reenable-below', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-detail-sheet__reenable-below-$width.png',
          width: width,
          repo: _GoldenDetailRepo(
            variant: 'disabled',
            precheckOutcome: const RuleValidationOutcomeDto(
              outcome: 'warning',
              warningCodes: ['below_floor_price'],
              blockingCodes: [],
              floorPriceHidden: false,
            ),
          ),
          act: () async {
            await tester.tap(find.byKey(const Key('btn_price_rule_reenable')));
          },
        );
      });

      testWidgets('detail-sheet__reenable-below-ack', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-detail-sheet__reenable-below-ack-$width.png',
          width: width,
          repo: _GoldenDetailRepo(
            variant: 'disabled',
            precheckOutcome: const RuleValidationOutcomeDto(
              outcome: 'warning',
              warningCodes: ['below_floor_price'],
              blockingCodes: [],
              floorPriceHidden: false,
            ),
          ),
          act: () async {
            await tester.tap(find.byKey(const Key('btn_price_rule_reenable')));
            await _pump(tester);
            await tester.tap(
              find.byKey(const Key('chk_price_rule_reenable_ack')),
            );
          },
        );
      });

      testWidgets('detail-sheet__reenable-blocked', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-detail-sheet__reenable-blocked-$width.png',
          width: width,
          repo: _GoldenDetailRepo(
            variant: 'disabled-expired',
            precheckOutcome: const RuleValidationOutcomeDto(
              outcome: 'blocked',
              warningCodes: [],
              blockingCodes: ['effective_period_expired'],
              floorPriceHidden: false,
            ),
          ),
          act: () async {
            await tester.tap(find.byKey(const Key('btn_price_rule_reenable')));
          },
        );
      });

      testWidgets('detail-sheet__reenable-error', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-detail-sheet__reenable-error-$width.png',
          width: width,
          repo: _GoldenDetailRepo(variant: 'disabled', failPrecheck: true),
          act: () async {
            await tester.tap(find.byKey(const Key('btn_price_rule_reenable')));
          },
        );
      });

      testWidgets('detail__review-codes', (tester) async {
        await _capture(
          tester,
          fileName: 'flutter-detail__review-codes-$width.png',
          width: width,
          repo: _GoldenDetailRepo(variant: 'review-codes'),
        );
      });
    });
  }

  testWidgets('detail__applying-320', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-detail__applying-320.png',
      width: 320,
      height: 568,
      textScale: 1.3,
      repo: _GoldenDetailRepo(variant: 'applying'),
    );
  });

  testWidgets('detail__applying-840', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-detail__applying-840.png',
      width: 840,
      height: 800,
      repo: _GoldenDetailRepo(variant: 'applying'),
    );
  });

  testWidgets('detail__history-failed-390', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-detail__history-failed-390.png',
      width: 390,
      repo: _GoldenDetailRepo(variant: 'applying', failHistory: true),
    );
  });

  testWidgets('detail-sheet__reenable-blocked-other-1280', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-detail-sheet__reenable-blocked-other-1280.png',
      width: 1280,
      repo: _GoldenDetailRepo(
        variant: 'disabled',
        precheckOutcome: const RuleValidationOutcomeDto(
          outcome: 'blocked',
          warningCodes: [],
          blockingCodes: ['customer_reference_invalid'],
          floorPriceHidden: false,
        ),
      ),
      act: () async {
        await tester.tap(find.byKey(const Key('btn_price_rule_reenable')));
      },
    );
  });

  testWidgets('detail__today-edge-390', (tester) async {
    await _capture(
      tester,
      fileName: 'flutter-detail__today-edge-390.png',
      width: 390,
      repo: _GoldenDetailRepo(variant: 'today-edge'),
    );
  });
}
