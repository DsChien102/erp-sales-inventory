// T8-F1 Task 9 — Golden tests for all 59 prototype cases × 390 / 1280 = 118 images.
// Run: cd apps/erp && flutter test test/features/einvoice/presentation/golden/t8f1_golden_test.dart --update-goldens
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
import 'package:erp/features/einvoice/data/einvoice_errors.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/presentation/routing/einvoice_settings_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/session/fake_session_repository.dart';
import '../../../dashboard/presentation/fake_default_pair_repository.dart';
import '../../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont, repoRoot;
import '../../support/t8f1_samples.dart';

Future<void> _loadFonts() async {
  await loadInterFont();
  final rootDir = repoRoot();

  final interDir = Directory(
    '$rootDir/packages/c45_design_system/assets/fonts/ttf_Inter',
  );
  if (interDir.existsSync()) {
    final pkgLoader = FontLoader('packages/c45_design_system/Inter');
    for (final f in interDir.listSync().whereType<File>()) {
      if (!f.path.endsWith('.ttf')) continue;
      final bytes = await f.readAsBytes();
      pkgLoader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await pkgLoader.load();
  }

  final monoDir = Directory(
    '$rootDir/packages/c45_design_system/assets/fonts/ttf_JetBrainsMono',
  );
  if (monoDir.existsSync()) {
    final loader = FontLoader('packages/c45_design_system/JetBrains Mono');
    // Chỉ bản thẳng của JetBrains Mono (bỏ NL / Italic) để weight 600 khớp `.t8w-mono` b.
    final monoFile = RegExp(r'/JetBrainsMono-(Regular|Medium|SemiBold|Bold)\.ttf$');
    for (final f in monoDir.listSync().whereType<File>()) {
      if (!monoFile.hasMatch(f.path)) continue;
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

  // Icon Material của thanh bên StoreShell (khuôn t2f1_list_golden_test.dart).
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot == null) return;
  final material = await File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ).readAsBytes();
  await (FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(material.buffer))))
      .load();
}

/// Chờ đủ khung hình cho hộp / sheet / menu / toast / công tắc chạy xong.
/// Không dùng `pumpAndSettle` vì vòng xoay `VLoading` chạy mãi.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

class _HangingRepo extends T8F1FakeRepository {
  _HangingRepo({
    super.connectionScreen,
    super.templates,
    super.issuanceProfile,
    super.automationPolicy,
    super.readiness,
    this.hangLoad = false,
    this.hangConnect = false,
    this.hangDisconnect = false,
    this.hangIssuanceSave = false,
    this.hangAutomationSave = false,
  });

  final bool hangLoad;
  final bool hangConnect;
  final bool hangDisconnect;
  final bool hangIssuanceSave;
  final bool hangAutomationSave;

  @override
  Future<ConfigurationReadinessDto> getConfigurationReadiness({
    IssuancePurpose? purpose,
  }) async {
    if (hangLoad) return Completer<ConfigurationReadinessDto>().future;
    return super.getConfigurationReadiness(purpose: purpose);
  }

  @override
  Future<ProviderConnectionScreenDto> getConnectionScreen() async {
    if (hangLoad) return Completer<ProviderConnectionScreenDto>().future;
    return super.getConnectionScreen();
  }

  @override
  Future<ProviderConnectionResultDto> connect({
    required String username,
    required String password,
    int? expectedConnectionVersion,
  }) async {
    if (hangConnect) return Completer<ProviderConnectionResultDto>().future;
    return super.connect(
      username: username,
      password: password,
      expectedConnectionVersion: expectedConnectionVersion,
    );
  }

  @override
  Future<ProviderConnectionResultDto> disconnect({
    required String connectionId,
    required bool confirm,
  }) async {
    if (hangDisconnect) return Completer<ProviderConnectionResultDto>().future;
    return super.disconnect(connectionId: connectionId, confirm: confirm);
  }

  @override
  Future<IssuanceProfileDto> setDefaultConfiguration({
    required String templateId,
    required String signingConfigId,
    int? expectedProfileVersion,
  }) async {
    if (hangIssuanceSave) return Completer<IssuanceProfileDto>().future;
    return super.setDefaultConfiguration(
      templateId: templateId,
      signingConfigId: signingConfigId,
      expectedProfileVersion: expectedProfileVersion,
    );
  }

  @override
  Future<AutomationPolicyDto> updateAutomationPolicy({
    required int expectedPolicyVersion,
    bool? autoIssueEnabled,
    bool? autoSendEnabled,
  }) async {
    if (hangAutomationSave) return Completer<AutomationPolicyDto>().future;
    return super.updateAutomationPolicy(
      expectedPolicyVersion: expectedPolicyVersion,
      autoIssueEnabled: autoIssueEnabled,
      autoSendEnabled: autoSendEnabled,
    );
  }
}

void main() {
  setUpAll(_loadFonts);

  final widths = [
    (w: 390.0, h: 844.0, label: '390'),
    (w: 1280.0, h: 800.0, label: '1280'),
  ];

  String goldenPath(String screenCase, String widthLabel) =>
      '${repoRoot()}/apps/erp/test/goldens/T8/T8-F1/flutter-$screenCase-$widthLabel.png';

  Future<GoRouter> pumpRoute(
    WidgetTester tester, {
    required T8F1FakeRepository repo,
    required String path,
    required double width,
    required double height,
    bool hasPermission = true,
  }) async {
    final narrow = width < 1024;
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1.0;
    if (width < 1024) {
      tester.view.padding = const FakeViewPadding(top: 30, bottom: 34);
      tester.view.viewPadding = const FakeViewPadding(top: 30, bottom: 34);
    }
    addTearDown(tester.view.reset);

    final getIt = GetIt.instance;
    await getIt.reset();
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
    getIt
      ..registerSingleton<SessionController>(
        SessionController(repository: FakeSessionRepository(), store: store),
      )
      ..registerSingleton<DefaultPairRepository>(FakeDefaultPairRepository());

    // iPhone mở trang qua route cha (push) như app thật để thanh trên có nút ‹ như proto.
    final router = GoRouter(
      initialLocation: narrow ? '/more/settings' : path,
      routes: [
        GoRoute(
          path: '/more/settings',
          builder: (context, state) => const Scaffold(body: SizedBox.shrink()),
        ),
        ShellRoute(
          builder: (context, state, child) => StoreShell(
            repository: FakeSessionRepository(),
            defaultPairRepository: FakeDefaultPairRepository(),
            autoBootstrap: false,
            initialState: const SessionState(
              authStatus: AuthStatus.signedIn,
              status: TenantLoadStatus.ready,
              userDisplayName: 'Lan',
            ),
            child: child,
          ),
          routes: einvoiceSettingsRoutes(
            repository: () => repo,
            hasPermission: (_) => hasPermission,
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: VTheme.lightTheme,
        routerConfig: router,
      ),
    );
    await tester.pump();
    if (narrow) {
      unawaited(router.push(path));
    }
    await _settle(tester);
    return router;
  }

  Future<void> snap(
    WidgetTester tester,
    String screenCase,
    String widthLabel,
  ) async {
    await _settle(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(goldenPath(screenCase, widthLabel)),
    );
  }

  // ---------------- HD-01 overview (11 cases) ----------------
  final overviewCases = <String, (T8F1FakeRepository Function(), bool)>{
    'overview__not-ready': (
      () => T8F1FakeRepository(
            connectionScreen: t8ConnectionScreen(
              status: ProviderConnectionStatus.disconnected,
              maskedAccount: null,
              omitLastCheckedAt: true,
            ),
            issuanceProfile: t8IssuanceProfile(templateId: null),
            readiness: t8ReadinessProviderNotConnected(),
          ),
      true,
    ),
    'overview__not-ready-template': (
      () => T8F1FakeRepository(
            connectionScreen: t8ConnectionScreen(
              status: ProviderConnectionStatus.connected,
              lastCheckedAt: t8LastSynced,
            ),
            issuanceProfile: t8IssuanceProfile(templateId: null),
            readiness: t8ReadinessTemplateUnavailable(),
          ),
      true,
    ),
    'overview__check-required': (
      () => T8F1FakeRepository(
            connectionScreen: t8ConnectionScreen(
              status: ProviderConnectionStatus.checkRequired,
            ),
            issuanceProfile: t8IssuanceProfile(templateId: t8Templates[0].templateId),
            readiness: t8ReadinessProviderNotConnected(),
          ),
      true,
    ),
    'overview__reconnect-required': (
      () => T8F1FakeRepository(
            connectionScreen: t8ConnectionScreen(
              status: ProviderConnectionStatus.reconnectRequired,
            ),
            issuanceProfile: t8IssuanceProfile(templateId: t8Templates[0].templateId),
            automationPolicy: t8AutomationPolicy(
              autoIssueEnabled: true,
              autoSendEnabled: true,
            ),
            readiness: t8ReadinessProviderNotConnected(),
          ),
      true,
    ),
    'overview__ready-manual': (
      () => T8F1FakeRepository(
            issuanceProfile: t8IssuanceProfile(templateId: t8Templates[0].templateId),
            automationPolicy: t8AutomationPolicy(),
            readiness: t8ReadinessReady(),
          ),
      true,
    ),
    'overview__ready-auto': (
      () => T8F1FakeRepository(
            issuanceProfile: t8IssuanceProfile(templateId: t8Templates[0].templateId),
            automationPolicy: t8AutomationPolicy(
              autoIssueEnabled: true,
              autoSendEnabled: true,
            ),
            readiness: t8ReadinessReady(),
          ),
      true,
    ),
    'overview__ready-mixed': (
      () => T8F1FakeRepository(
            issuanceProfile: t8IssuanceProfile(templateId: t8Templates[1].templateId),
            automationPolicy: t8AutomationPolicy(
              autoIssueEnabled: true,
              autoSendEnabled: false,
            ),
            readiness: t8ReadinessReady(),
          ),
      true,
    ),
    'overview__template-unknown': (
      () => T8F1FakeRepository(
            issuanceProfile: t8IssuanceProfile(templateId: t8UnknownTemplateId),
            readiness: t8ReadinessReady(),
          ),
      true,
    ),
    'overview__loading': (
      () => _HangingRepo(hangLoad: true),
      true,
    ),
    'overview__error': (
      () => T8F1FakeRepository(
            queryError: const AppException(EInvoiceErrorCodes.systemError),
          ),
      true,
    ),
    'overview__no-permission': (
      () => T8F1FakeRepository(),
      false,
    ),
  };

  for (final entry in overviewCases.entries) {
    for (final s in widths) {
      testWidgets('${entry.key}-${s.label}', (tester) async {
        final (repoFn, hasPerm) = entry.value;
        await pumpRoute(
          tester,
          repo: repoFn(),
          path: '/more/einvoice',
          width: s.w,
          height: s.h,
          hasPermission: hasPerm,
        );
        await snap(tester, entry.key, s.label);
      });
    }
  }

  // ---------------- HD-02 connection (16 cases) ----------------
  T8F1FakeRepository disconnectedRepo({
    AppException? connectError,
    bool hangConnect = false,
  }) =>
      _HangingRepo(
        connectionScreen: t8ConnectionScreen(
          status: ProviderConnectionStatus.disconnected,
          maskedAccount: null,
          omitLastCheckedAt: true,
        ),
        issuanceProfile: t8IssuanceProfile(templateId: null),
        readiness: t8ReadinessProviderNotConnected(),
        hangConnect: hangConnect,
      )..connectError = connectError;

  final connectionCases = <String, Future<void> Function(WidgetTester, double, double)>{
    'connection__form': (t, w, h) async {
      await pumpRoute(t, repo: disconnectedRepo(), path: '/more/einvoice/connection', width: w, height: h);
    },
    'connection__form-filled': (t, w, h) async {
      await pumpRoute(t, repo: disconnectedRepo(), path: '/more/einvoice/connection', width: w, height: h);
      await t.enterText(find.byType(TextField).at(0), 'ketoan@anphat.vn');
      await t.enterText(find.byType(TextField).at(1), 'matkhau123');
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pump();
    },
    'connection__form-invalid': (t, w, h) async {
      await pumpRoute(t, repo: disconnectedRepo(), path: '/more/einvoice/connection', width: w, height: h);
      await t.tap(find.byKey(const Key('provider_connection_submit')));
      await t.pump();
    },
    'connection__form-submitting': (t, w, h) async {
      await pumpRoute(t, repo: disconnectedRepo(hangConnect: true), path: '/more/einvoice/connection', width: w, height: h);
      await t.enterText(find.byType(TextField).at(0), 'ketoan@anphat.vn');
      await t.enterText(find.byType(TextField).at(1), 'matkhau123');
      await t.tap(find.byKey(const Key('provider_connection_submit')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
    },
    'connection__form-reconnect': (t, w, h) async {
      final repo = T8F1FakeRepository(
        connectionScreen: t8ConnectionScreen(status: ProviderConnectionStatus.reconnectRequired),
        readiness: t8ReadinessProviderNotConnected(),
      );
      await pumpRoute(t, repo: repo, path: '/more/einvoice/connection', width: w, height: h);
      await t.tap(find.byKey(const Key('provider_connection_reconnect')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
    },
    'connection__toast-generic': (t, w, h) async {
      await pumpRoute(
        t,
        repo: disconnectedRepo(connectError: const AppException(EInvoiceErrorCodes.systemError)),
        path: '/more/einvoice/connection',
        width: w,
        height: h,
      );
      await t.enterText(find.byType(TextField).at(0), 'ketoan@anphat.vn');
      await t.enterText(find.byType(TextField).at(1), 'matkhau123');
      await t.tap(find.byKey(const Key('provider_connection_submit')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
    },
    'connection__connected': (t, w, h) async {
      final repo = T8F1FakeRepository(connectionScreen: t8ConnectionScreen());
      await pumpRoute(t, repo: repo, path: '/more/einvoice/connection', width: w, height: h);
    },
    'connection__connected-no-time': (t, w, h) async {
      final repo = T8F1FakeRepository(
        connectionScreen: t8ConnectionScreen(maskedAccount: null, omitLastCheckedAt: true),
      );
      await pumpRoute(t, repo: repo, path: '/more/einvoice/connection', width: w, height: h);
    },
    'connection__pending': (t, w, h) async {
      final repo = T8F1FakeRepository(
        connectionScreen: t8ConnectionScreen(status: ProviderConnectionStatus.checkRequired),
        readiness: t8ReadinessProviderNotConnected(),
      );
      await pumpRoute(t, repo: repo, path: '/more/einvoice/connection', width: w, height: h);
    },
    'connection__toast-became-connected': (t, w, h) async {
      final repo = T8F1FakeRepository(
        connectionScreen: t8ConnectionScreen(status: ProviderConnectionStatus.checkRequired),
        readiness: t8ReadinessProviderNotConnected(),
      );
      await pumpRoute(t, repo: repo, path: '/more/einvoice/connection', width: w, height: h);
      repo.connectionScreen = t8ConnectionScreen(status: ProviderConnectionStatus.connected);
      repo.readiness = t8ReadinessReady();
      await t.pump(const Duration(seconds: 2));
      await t.pump(const Duration(milliseconds: 300));
    },
    'connection__error': (t, w, h) async {
      final repo = T8F1FakeRepository(
        connectionScreen: t8ConnectionScreen(status: ProviderConnectionStatus.reconnectRequired),
        readiness: t8ReadinessProviderNotConnected(),
      );
      await pumpRoute(t, repo: repo, path: '/more/einvoice/connection', width: w, height: h);
    },
    'connection__toast-became-error': (t, w, h) async {
      final repo = T8F1FakeRepository(
        connectionScreen: t8ConnectionScreen(status: ProviderConnectionStatus.checkRequired),
        readiness: t8ReadinessProviderNotConnected(),
      );
      await pumpRoute(t, repo: repo, path: '/more/einvoice/connection', width: w, height: h);
      repo.connectionScreen = t8ConnectionScreen(status: ProviderConnectionStatus.reconnectRequired);
      await t.pump(const Duration(seconds: 2));
      await t.pump(const Duration(milliseconds: 300));
    },
    'connection__disconnecting': (t, w, h) async {
      final repo = _HangingRepo(
        connectionScreen: t8ConnectionScreen(),
        hangDisconnect: true,
      );
      await pumpRoute(t, repo: repo, path: '/more/einvoice/connection', width: w, height: h);
      await t.tap(find.byKey(const Key('provider_connection_disconnect')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      await t.tap(find.byKey(const Key('btn_disconnect_confirm')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
    },
    'connection__loading': (t, w, h) async {
      await pumpRoute(t, repo: _HangingRepo(hangLoad: true), path: '/more/einvoice/connection', width: w, height: h);
    },
    'connection__load-error': (t, w, h) async {
      await pumpRoute(
        t,
        repo: T8F1FakeRepository(queryError: const AppException(EInvoiceErrorCodes.systemError)),
        path: '/more/einvoice/connection',
        width: w,
        height: h,
      );
    },
    'connection__no-permission': (t, w, h) async {
      await pumpRoute(t, repo: T8F1FakeRepository(), path: '/more/einvoice/connection', width: w, height: h, hasPermission: false);
    },
  };

  for (final entry in connectionCases.entries) {
    for (final s in widths) {
      testWidgets('${entry.key}-${s.label}', (tester) async {
        await entry.value(tester, s.w, s.h);
        await snap(tester, entry.key, s.label);
      });
    }
  }

  // ---------------- HD-03 disconnect (3 cases) ----------------
  final disconnectCases = <String, ProviderConnectionStatus>{
    'disconnect__default': ProviderConnectionStatus.connected,
    'disconnect__from-error': ProviderConnectionStatus.reconnectRequired,
    'disconnect__from-pending': ProviderConnectionStatus.checkRequired,
  };
  for (final entry in disconnectCases.entries) {
    for (final s in widths) {
      testWidgets('${entry.key}-${s.label}', (tester) async {
        final repo = T8F1FakeRepository(
          connectionScreen: t8ConnectionScreen(status: entry.value),
          readiness: entry.value == ProviderConnectionStatus.connected
              ? t8ReadinessReady()
              : t8ReadinessProviderNotConnected(),
        );
        await pumpRoute(
          tester,
          repo: repo,
          path: '/more/einvoice/connection',
          width: s.w,
          height: s.h,
        );
        await tester.tap(find.byKey(const Key('provider_connection_disconnect')));
        if (entry.value != ProviderConnectionStatus.checkRequired) {
          await _settle(tester);
        } else {
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
        }
        await snap(tester, entry.key, s.label);
      });
    }
  }

  // ---------------- HD-04 issuance (16 cases) ----------------
  T8F1FakeRepository issuanceRepo({
    String? templateId,
    List<ProviderTemplateDto>? templates,
    bool omitLastCheckedAt = false,
    AppException? setDefaultError,
    bool hangSave = false,
  }) =>
      _HangingRepo(
        connectionScreen: t8ConnectionScreen(
          lastCheckedAt: t8LastSynced,
          omitLastCheckedAt: omitLastCheckedAt,
        ),
        templates: templates ?? t8Templates,
        issuanceProfile: t8IssuanceProfile(templateId: templateId),
        readiness: templateId == null ? t8ReadinessTemplateUnavailable() : t8ReadinessReady(),
        hangIssuanceSave: hangSave,
      )..setDefaultError = setDefaultError;

  final issuanceCases = <String, Future<void> Function(WidgetTester, double, double)>{
    'issuance__selected': (t, w, h) async {
      await pumpRoute(t, repo: issuanceRepo(templateId: t8Templates[0].templateId), path: '/more/einvoice/issuance', width: w, height: h);
    },
    'issuance__menu': (t, w, h) async {
      await pumpRoute(t, repo: issuanceRepo(templateId: t8Templates[0].templateId), path: '/more/einvoice/issuance', width: w, height: h);
      if (w < 1024) {
        await t.tap(find.byKey(const Key('wgt_e01_u02_fr04_01')));
        await _settle(t);
      }
    },
    'issuance__selected-other': (t, w, h) async {
      await pumpRoute(t, repo: issuanceRepo(templateId: t8Templates[0].templateId), path: '/more/einvoice/issuance', width: w, height: h);
      if (w < 1024) {
        await t.tap(find.byKey(const Key('wgt_e01_u02_fr04_01')));
        await t.pump(const Duration(milliseconds: 200));
      }
      await t.tap(find.byKey(Key('template_option_${t8Templates[2].templateId}')));
      await t.pump(const Duration(milliseconds: 200));
    },
    'issuance__leave-confirm': (t, w, h) async {
      await pumpRoute(t, repo: issuanceRepo(templateId: t8Templates[0].templateId), path: '/more/einvoice/issuance', width: w, height: h);
      if (w < 1024) {
        await t.tap(find.byKey(const Key('wgt_e01_u02_fr04_01')));
        await t.pump(const Duration(milliseconds: 200));
      }
      await t.tap(find.byKey(Key('template_option_${t8Templates[2].templateId}')));
      await t.pump(const Duration(milliseconds: 200));
      if (w < 1024) {
        await t.tap(find.byKey(const Key('btn_issuance_cancel')));
      } else {
        await t.tap(find.byKey(const Key('einvoice_nav_automation')));
      }
      await t.pump(const Duration(milliseconds: 350));
    },
    'issuance__empty': (t, w, h) async {
      await pumpRoute(t, repo: issuanceRepo(templateId: null), path: '/more/einvoice/issuance', width: w, height: h);
    },
    'issuance__empty-no-sync': (t, w, h) async {
      await pumpRoute(t, repo: issuanceRepo(templateId: null, omitLastCheckedAt: true), path: '/more/einvoice/issuance', width: w, height: h);
    },
    'issuance__no-templates': (t, w, h) async {
      await pumpRoute(t, repo: issuanceRepo(templateId: null, templates: const []), path: '/more/einvoice/issuance', width: w, height: h);
    },
    'issuance__invalid': (t, w, h) async {
      await pumpRoute(t, repo: issuanceRepo(templateId: null), path: '/more/einvoice/issuance', width: w, height: h);
      await t.tap(find.byKey(const Key('default_issuance_save')));
      await t.pump(const Duration(milliseconds: 200));
    },
    'issuance__submitting': (t, w, h) async {
      await pumpRoute(t, repo: issuanceRepo(templateId: t8Templates[0].templateId, hangSave: true), path: '/more/einvoice/issuance', width: w, height: h);
      if (w < 1024) {
        await t.tap(find.byKey(const Key('wgt_e01_u02_fr04_01')));
        await t.pump(const Duration(milliseconds: 200));
      }
      await t.tap(find.byKey(Key('template_option_${t8Templates[2].templateId}')));
      await t.pump(const Duration(milliseconds: 100));
      await t.tap(find.byKey(const Key('default_issuance_save')));
      await t.pump(const Duration(milliseconds: 100));
    },
    'issuance__toast-saved': (t, w, h) async {
      await pumpRoute(
        t,
        repo: issuanceRepo(templateId: t8Templates[0].templateId),
        path: w < 1024 ? '/more/einvoice' : '/more/einvoice/issuance',
        width: w,
        height: h,
      );
      if (w < 1024) {
        await _settle(t);
        await t.tap(find.byKey(const Key('einvoice_nav_issuance')));
        await _settle(t);
        await t.tap(find.byKey(const Key('wgt_e01_u02_fr04_01')));
        await _settle(t);
      }
      await t.tap(find.byKey(Key('template_option_${t8Templates[2].templateId}')));
      if (w < 1024) {
        await _settle(t);
      } else {
        await t.pump(const Duration(milliseconds: 200));
      }
      await t.tap(find.byKey(const Key('default_issuance_save')));
      if (w < 1024) {
        await _settle(t);
      } else {
        await t.pump(const Duration(milliseconds: 350));
      }
    },
    'issuance__toast-incompatible': (t, w, h) async {
      await pumpRoute(
        t,
        repo: issuanceRepo(
          templateId: t8Templates[0].templateId,
          setDefaultError: const AppException(EInvoiceErrorCodes.templateNotAvailable),
        ),
        path: '/more/einvoice/issuance',
        width: w,
        height: h,
      );
      if (w < 1024) {
        await t.tap(find.byKey(const Key('wgt_e01_u02_fr04_01')));
        await t.pump(const Duration(milliseconds: 200));
      }
      await t.tap(find.byKey(Key('template_option_${t8Templates[2].templateId}')));
      await t.pump(const Duration(milliseconds: 100));
      await t.tap(find.byKey(const Key('default_issuance_save')));
      await t.pump(const Duration(milliseconds: 350));
    },
    'issuance__toast-not-connected': (t, w, h) async {
      final repo = issuanceRepo(
        templateId: t8Templates[0].templateId,
        setDefaultError: const AppException(EInvoiceErrorCodes.providerNotConnected),
      );
      await pumpRoute(t, repo: repo, path: '/more/einvoice/issuance', width: w, height: h);
      if (w < 1024) {
        await t.tap(find.byKey(const Key('wgt_e01_u02_fr04_01')));
        await t.pump(const Duration(milliseconds: 200));
      }
      await t.tap(find.byKey(Key('template_option_${t8Templates[2].templateId}')));
      await t.pump(const Duration(milliseconds: 100));
      repo.connectionScreen = t8ConnectionScreen(status: ProviderConnectionStatus.reconnectRequired);
      repo.readiness = t8ReadinessProviderNotConnected();
      await t.tap(find.byKey(const Key('default_issuance_save')));
      await t.pump(const Duration(milliseconds: 350));
    },
    'issuance__toast-error': (t, w, h) async {
      await pumpRoute(
        t,
        repo: issuanceRepo(
          templateId: t8Templates[0].templateId,
          setDefaultError: const AppException(EInvoiceErrorCodes.systemError),
        ),
        path: '/more/einvoice/issuance',
        width: w,
        height: h,
      );
      if (w < 1024) {
        await t.tap(find.byKey(const Key('wgt_e01_u02_fr04_01')));
        await t.pump(const Duration(milliseconds: 200));
      }
      await t.tap(find.byKey(Key('template_option_${t8Templates[2].templateId}')));
      await t.pump(const Duration(milliseconds: 100));
      await t.tap(find.byKey(const Key('default_issuance_save')));
      await t.pump(const Duration(milliseconds: 350));
    },
    'issuance__loading': (t, w, h) async {
      await pumpRoute(t, repo: _HangingRepo(hangLoad: true), path: '/more/einvoice/issuance', width: w, height: h);
    },
    'issuance__load-error': (t, w, h) async {
      await pumpRoute(
        t,
        repo: T8F1FakeRepository(queryError: const AppException(EInvoiceErrorCodes.systemError)),
        path: '/more/einvoice/issuance',
        width: w,
        height: h,
      );
    },
    'issuance__no-permission': (t, w, h) async {
      await pumpRoute(t, repo: T8F1FakeRepository(), path: '/more/einvoice/issuance', width: w, height: h, hasPermission: false);
    },
  };

  for (final entry in issuanceCases.entries) {
    for (final s in widths) {
      testWidgets('${entry.key}-${s.label}', (tester) async {
        await entry.value(tester, s.w, s.h);
        await snap(tester, entry.key, s.label);
      });
    }
  }

  // ---------------- HD-05 automation (13 cases) ----------------
  T8F1FakeRepository autoRepo({
    bool autoIssue = false,
    bool autoSend = false,
    bool ready = true,
    AppException? updateError,
    bool hangSave = false,
  }) =>
      _HangingRepo(
        issuanceProfile: t8IssuanceProfile(
          templateId: ready ? t8Templates[0].templateId : null,
        ),
        automationPolicy: t8AutomationPolicy(
          autoIssueEnabled: autoIssue,
          autoSendEnabled: autoSend,
        ),
        readiness: ready ? t8ReadinessReady() : t8ReadinessTemplateUnavailable(),
        hangAutomationSave: hangSave,
      )..updatePolicyError = updateError;

  final automationCases = <String, Future<void> Function(WidgetTester, double, double)>{
    'automation__off': (t, w, h) async {
      await pumpRoute(t, repo: autoRepo(), path: '/more/einvoice/automation', width: w, height: h);
    },
    'automation__issue-on': (t, w, h) async {
      await pumpRoute(t, repo: autoRepo(), path: '/more/einvoice/automation', width: w, height: h);
      await t.tap(find.byKey(const Key('switch_auto_issue')));
      await t.pump(const Duration(milliseconds: 200));
    },
    // setup.js:361 — đã lưu tắt, trên màn bật cả hai (Lưu sáng).
    'automation__both-on': (t, w, h) async {
      await pumpRoute(t, repo: autoRepo(), path: '/more/einvoice/automation', width: w, height: h);
      await t.tap(find.byKey(const Key('switch_auto_issue')));
      await t.pump(const Duration(milliseconds: 100));
      await t.tap(find.byKey(const Key('switch_auto_send')));
      await t.pump(const Duration(milliseconds: 100));
    },
    'automation__not-ready': (t, w, h) async {
      await pumpRoute(t, repo: autoRepo(ready: false), path: '/more/einvoice/automation', width: w, height: h);
    },
    'automation__not-ready-on': (t, w, h) async {
      await pumpRoute(t, repo: autoRepo(ready: false, autoIssue: true), path: '/more/einvoice/automation', width: w, height: h);
    },
    'automation__submitting': (t, w, h) async {
      await pumpRoute(t, repo: autoRepo(hangSave: true), path: '/more/einvoice/automation', width: w, height: h);
      await t.tap(find.byKey(const Key('switch_auto_issue')));
      await t.pump(const Duration(milliseconds: 100));
      await t.tap(find.byKey(const Key('switch_auto_send')));
      await t.pump(const Duration(milliseconds: 100));
      await t.tap(find.byKey(const Key('automation_policy_save')));
      await t.pump(const Duration(milliseconds: 100));
    },
    'automation__toast-saved': (t, w, h) async {
      await pumpRoute(
        t,
        repo: autoRepo(),
        path: w < 1024 ? '/more/einvoice' : '/more/einvoice/automation',
        width: w,
        height: h,
      );
      if (w < 1024) {
        await _settle(t);
        await t.tap(find.byKey(const Key('einvoice_nav_automation')));
        await _settle(t);
      }
      await t.tap(find.byKey(const Key('switch_auto_issue')));
      await t.pump(const Duration(milliseconds: 100));
      await t.tap(find.byKey(const Key('switch_auto_send')));
      await t.pump(const Duration(milliseconds: 100));
      await t.tap(find.byKey(const Key('automation_policy_save')));
      if (w < 1024) {
        await _settle(t);
      } else {
        await t.pump(const Duration(milliseconds: 350));
      }
    },
    'automation__toast-not-ready': (t, w, h) async {
      final repo = autoRepo(updateError: const AppException(EInvoiceErrorCodes.configNotReady));
      await pumpRoute(t, repo: repo, path: '/more/einvoice/automation', width: w, height: h);
      await t.tap(find.byKey(const Key('switch_auto_issue')));
      await t.pump(const Duration(milliseconds: 100));
      repo.readiness = t8ReadinessTemplateUnavailable();
      repo.issuanceProfile = t8IssuanceProfile(templateId: null);
      await t.tap(find.byKey(const Key('automation_policy_save')));
      await t.pump(const Duration(milliseconds: 350));
    },
    'automation__toast-state-changed': (t, w, h) async {
      await pumpRoute(
        t,
        repo: autoRepo(updateError: const AppException(EInvoiceErrorCodes.stateChanged)),
        path: '/more/einvoice/automation',
        width: w,
        height: h,
      );
      await t.tap(find.byKey(const Key('switch_auto_issue')));
      await t.pump(const Duration(milliseconds: 100));
      await t.tap(find.byKey(const Key('switch_auto_send')));
      await t.pump(const Duration(milliseconds: 100));
      await t.tap(find.byKey(const Key('automation_policy_save')));
      await t.pump(const Duration(milliseconds: 350));
    },
    'automation__toast-error': (t, w, h) async {
      await pumpRoute(
        t,
        repo: autoRepo(updateError: const AppException(EInvoiceErrorCodes.systemError)),
        path: '/more/einvoice/automation',
        width: w,
        height: h,
      );
      await t.tap(find.byKey(const Key('switch_auto_issue')));
      await t.pump(const Duration(milliseconds: 100));
      await t.tap(find.byKey(const Key('automation_policy_save')));
      await t.pump(const Duration(milliseconds: 350));
    },
    'automation__loading': (t, w, h) async {
      await pumpRoute(t, repo: _HangingRepo(hangLoad: true), path: '/more/einvoice/automation', width: w, height: h);
    },
    'automation__load-error': (t, w, h) async {
      await pumpRoute(
        t,
        repo: T8F1FakeRepository(queryError: const AppException(EInvoiceErrorCodes.systemError)),
        path: '/more/einvoice/automation',
        width: w,
        height: h,
      );
    },
    'automation__no-permission': (t, w, h) async {
      await pumpRoute(t, repo: T8F1FakeRepository(), path: '/more/einvoice/automation', width: w, height: h, hasPermission: false);
    },
  };

  for (final entry in automationCases.entries) {
    for (final s in widths) {
      testWidgets('${entry.key}-${s.label}', (tester) async {
        await entry.value(tester, s.w, s.h);
        await snap(tester, entry.key, s.label);
      });
    }
  }
}
