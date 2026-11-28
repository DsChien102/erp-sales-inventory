import 'dart:async';
import 'dart:io';
import 'dart:convert';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/session/models/session_principal.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/core/session/session_state.dart';
import 'package:erp/core/session/session_store.dart';
import 'package:erp/features/dashboard/presentation/store_shell.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/partner/logic/partner_list_cubit.dart';
import 'package:erp/features/partner/logic/partner_list_state.dart';
import 'package:erp/features/partner/logic/partner_permissions.dart';
import 'package:erp/features/partner/presentation/pages/partner_list_page.dart';
import 'package:erp/features/partner/presentation/shared/partner_search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/session/fake_session_repository.dart';
import '../../receivable/presentation/receivable_test_harness.dart' show loadInterFont, repoRoot;
import '../support/scripted_partner_repository.dart';

/// Nạp font mono (SĐT / MST / ngày) và font icon Lucide của `VIcons` để golden so
/// được với prototype; `loadInterFont` chỉ nạp Inter.
Future<void> _loadMonoAndIconFonts() async {
  final mono = FontLoader(VTypography.monoFontFamily);
  final monoDir = '${repoRoot()}/packages/c45_design_system/assets/fonts/ttf_JetBrainsMono';
  for (final f in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final bytes = await File('$monoDir/JetBrainsMono-$f.ttf').readAsBytes();
    mono.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await mono.load();

  // Đường dẫn gói lucide_icons_flutter lấy từ package_config của workspace.
  final configFile = File('${repoRoot()}/.dart_tool/package_config.json');
  final config = jsonDecode(await configFile.readAsString()) as Map<String, dynamic>;
  final entry = (config['packages'] as List).cast<Map<String, dynamic>>().firstWhere(
    (p) => p['name'] == 'lucide_icons_flutter',
  );
  final root = configFile.uri.resolve(entry['rootUri'] as String);
  final ttf = File.fromUri(
    Uri.parse(root.toString().endsWith('/') ? '$root' : '$root/').resolve('assets/lucide.ttf'),
  );
  if (!ttf.existsSync()) return;
  final bytes = await ttf.readAsBytes();
  final lucide = FontLoader('packages/lucide_icons_flutter/Lucide')
    ..addFont(Future.value(ByteData.view(bytes.buffer)));
  await lucide.load();
}

DateTime _ictDate(int day, int month, int year) => DateTime.utc(year, month, day, 3);

final _partners = <PartnerListItemDto>[
  PartnerListItemDto(
    partnerId: 'p1',
    displayName: 'Công ty TNHH Thú y An Phát',
    partnerType: PartnerType.organization,
    status: PartnerStatus.active,
    roles: const [PartnerRoleType.customer, PartnerRoleType.supplier],
    phone: '0283 812 4567',
    taxCode: '0312345678',
    updatedAt: _ictDate(21, 11, 2026),
  ),
  PartnerListItemDto(
    partnerId: 'p2',
    displayName: 'Nguyễn Văn Hùng',
    partnerType: PartnerType.person,
    status: PartnerStatus.active,
    roles: const [PartnerRoleType.customer],
    phone: '0912 345 678',
    updatedAt: _ictDate(20, 11, 2026),
  ),
  PartnerListItemDto(
    partnerId: 'p3',
    displayName: 'Đại lý Thuốc thú y Minh Tâm',
    partnerType: PartnerType.organization,
    status: PartnerStatus.active,
    roles: const [PartnerRoleType.customer],
    phone: '0292 373 1188',
    taxCode: '1801234567',
    updatedAt: _ictDate(18, 11, 2026),
  ),
  PartnerListItemDto(
    partnerId: 'p4',
    displayName: 'Công ty CP Dược Thú y Sài Gòn',
    partnerType: PartnerType.organization,
    status: PartnerStatus.active,
    roles: const [PartnerRoleType.supplier],
    phone: '0283 999 1234',
    taxCode: '0301122334-001',
    updatedAt: _ictDate(15, 11, 2026),
  ),
  PartnerListItemDto(
    partnerId: 'p5',
    displayName: 'Trần Thị Mai',
    partnerType: PartnerType.person,
    status: PartnerStatus.inactive,
    roles: const [PartnerRoleType.customer],
    phone: '0987 654 321',
    updatedAt: _ictDate(2, 11, 2026),
  ),
  PartnerListItemDto(
    partnerId: 'p6',
    displayName: 'Mua lẻ / khác',
    partnerType: PartnerType.organization,
    status: PartnerStatus.active,
    roles: const [PartnerRoleType.supplier],
    updatedAt: _ictDate(13, 11, 2026),
  ),
  PartnerListItemDto(
    partnerId: 'p7',
    displayName: 'Lê Hoàng Phúc',
    partnerType: PartnerType.person,
    status: PartnerStatus.active,
    roles: const [PartnerRoleType.customer, PartnerRoleType.supplier],
    phone: '0903 112 233',
    taxCode: '8012345678',
    updatedAt: _ictDate(28, 10, 2026),
  ),
];

final _extra = <PartnerListItemDto>[
  PartnerListItemDto(
    partnerId: 'x1',
    displayName: 'Phòng khám Thú y Bình An',
    partnerType: PartnerType.organization,
    status: PartnerStatus.active,
    roles: const [PartnerRoleType.customer],
    phone: '0292 381 2299',
    taxCode: '1801998877',
    updatedAt: _ictDate(26, 10, 2026),
  ),
  PartnerListItemDto(
    partnerId: 'x2',
    displayName: 'Võ Minh Khoa',
    partnerType: PartnerType.person,
    status: PartnerStatus.active,
    roles: const [PartnerRoleType.customer],
    phone: '0939 456 120',
    updatedAt: _ictDate(24, 10, 2026),
  ),
  PartnerListItemDto(
    partnerId: 'x3',
    displayName: 'Công ty TNHH Thức ăn chăn nuôi Mekong',
    partnerType: PartnerType.organization,
    status: PartnerStatus.active,
    roles: const [PartnerRoleType.supplier],
    phone: '0270 382 5566',
    taxCode: '1500556677',
    updatedAt: _ictDate(22, 10, 2026),
  ),
  PartnerListItemDto(
    partnerId: 'x4',
    displayName: 'Huỳnh Ngọc Ánh',
    partnerType: PartnerType.person,
    status: PartnerStatus.inactive,
    roles: const [PartnerRoleType.customer],
    phone: '0976 221 004',
    updatedAt: _ictDate(19, 10, 2026),
  ),
  PartnerListItemDto(
    partnerId: 'x5',
    displayName: 'Cửa hàng Pet Shop Ninh Kiều',
    partnerType: PartnerType.organization,
    status: PartnerStatus.active,
    roles: const [PartnerRoleType.customer],
    phone: '0292 373 6600',
    taxCode: '1801445566',
    updatedAt: _ictDate(17, 10, 2026),
  ),
];

List<PartnerListItemDto> _twentyItems() {
  final base = [..._partners, ..._extra];
  return [
    ...base,
    for (var i = 0; i < 20 - base.length; i++)
      PartnerListItemDto(
        partnerId: 'pad-$i',
        displayName: 'Đối tác mẫu ${i + 1}',
        partnerType: PartnerType.person,
        status: PartnerStatus.active,
        roles: const [PartnerRoleType.customer],
        phone: '0900 000 00$i',
        updatedAt: _ictDate(10, 10, 2026),
      ),
  ];
}

void _setupSession({
  List<String> permissions = const [PartnerPermissions.view, PartnerPermissions.create],
  String? role = 'staff',
}) {
  final session = SessionStore();
  if (role != null) {
    session.apply(
      SessionPrincipal(
        userId: 'u1',
        tenantId: 't1',
        role: role,
        isOwner: false,
        permissions: permissions,
      ),
    );
  }
  GetIt.instance.registerSingleton<SessionController>(
    SessionController(repository: FakeSessionRepository(), store: session),
  );
}

Future<void> _capture(
  WidgetTester tester, {
  required int width,
  int? height,
  required String name,
  required PartnerRepository repo,
  PartnerListCubit? cubit,
  List<String> permissions = const [PartnerPermissions.view, PartnerPermissions.create],
  String? role = 'staff',
  Future<void> Function()? act,
  bool settle = true,
  bool withShell = false,
  void Function()? verify,
}) async {
  await GetIt.instance.reset();
  _setupSession(permissions: permissions, role: role);
  GetIt.instance.registerSingleton<PartnerRepository>(repo);

  final size = width == 390
      ? const Size(390, 844)
      : Size(width.toDouble(), (height ?? 800).toDouble());
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  if (width == 390) {
    tester.view.padding = const FakeViewPadding(top: 30, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 30, bottom: 34);
  }
  addTearDown(tester.view.reset);

  final key = GlobalKey();
  final page = PartnerListPage(cubit: cubit);

  if (withShell) {
    final router = GoRouter(
      initialLocation: '/partner',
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
            GoRoute(path: '/partner', builder: (_, _) => page),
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
  } else {
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: VTheme.lightTheme,
        builder: (context, child) => RepaintBoundary(key: key, child: child),
        home: page,
      ),
    );
  }
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(const Duration(milliseconds: 300));
  }
  if (act != null) {
    await act();
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  verify?.call();

  await expectLater(
    find.byKey(key),
    matchesGoldenFile(
      '${repoRoot()}/docs/refactor/plans/P10/img/10-8l/flutter-$name-$width.png',
    ),
  );
}

void main() {
  setUpAll(() async {
    await loadInterFont();
    await _loadMonoAndIconFonts();
  });

  PartnerRepository loadedRepo({int total = 48, List<PartnerListItemDto>? items}) =>
      ScriptedPartnerRepository(
        onCall: (_, _) => PartnerSearchResultDto(
          items: items ?? [..._partners, ..._extra],
          page: 1,
          limit: 20,
          total: total,
        ),
      );

  for (final width in [390, 1280]) {
    testWidgets('$width list__loaded', (tester) async {
      await _capture(
        tester,
        width: width,
        name: 'list__loaded',
        // Prototype: 48 đối tác, còn trang sau ("Cuộn xuống để tải thêm").
        repo: loadedRepo(total: 48, items: _twentyItems()),
        verify: width == 1280
            ? () {
                // list-web.css:31 `.wp-search { flex: 0 1 340px }`; nhãn sắp xếp không bị cắt.
                expect(tester.getSize(find.byType(PartnerSearchField)).width, 340);
                expect(
                  tester
                      .renderObject<RenderParagraph>(find.text('Cập nhật gần nhất'))
                      .didExceedMaxLines,
                  isFalse,
                );
              }
            : null,
      );
    });

    testWidgets('$width list__loading', (tester) async {
      final pending = Completer<PartnerSearchResultDto>();
      await _capture(
        tester,
        width: width,
        name: 'list__loading',
        repo: ScriptedPartnerRepository(onCall: (_, _) => pending.future),
        settle: false,
      );
    });

    testWidgets('$width list__search', (tester) async {
      await _capture(
        tester,
        width: width,
        name: 'list__search',
        repo: loadedRepo(total: 1, items: [_partners.first]),
        act: () async {
          await tester.enterText(find.byKey(const Key('input_partner_search')), 'An Phát');
          await tester.pump(const Duration(milliseconds: 350));
        },
      );
    });

    testWidgets('$width list__quick-filter', (tester) async {
      await _capture(
        tester,
        width: width,
        name: 'list__quick-filter',
        repo: loadedRepo(total: 3, items: _partners.take(3).toList()),
        act: () async {
          await tester.tap(find.text('Khách hàng').first);
        },
      );
    });

    testWidgets('$width list__filtered', (tester) async {
      final repo = loadedRepo(total: 2, items: _partners.take(2).toList());
      final cubit = PartnerListCubit(repository: repo);
      await cubit.fetchPartners();
      cubit.applySelection(
        const PartnerFilterSelection(
          role: PartnerRoleFilter.customer,
          partnerType: PartnerType.organization,
          status: PartnerStatus.active,
        ),
      );
      await cubit.stream.firstWhere((s) => s is PartnerListLoaded);
      await _capture(
        tester,
        width: width,
        name: 'list__filtered',
        repo: repo,
        cubit: cubit,
      );
      await cubit.close();
    });

    testWidgets('$width list__end', (tester) async {
      await _capture(
        tester,
        width: width,
        name: 'list__end',
        repo: loadedRepo(total: _partners.length, items: _partners),
      );
    });

    testWidgets('$width list__more', (tester) async {
      final page2 = Completer<PartnerSearchResultDto>();
      final repo = ScriptedPartnerRepository(
        onCall: (_, args) {
          if (args['page'] == 1) {
            return PartnerSearchResultDto(
              items: _twentyItems(),
              page: 1,
              limit: 20,
              total: 48,
            );
          }
          return page2.future;
        },
      );
      final cubit = PartnerListCubit(repository: repo);
      await cubit.fetchPartners();
      unawaited(cubit.fetchPartners());
      await _capture(
        tester,
        width: width,
        name: 'list__more',
        repo: repo,
        cubit: cubit,
        settle: false,
      );
      await cubit.close();
    });

    testWidgets('$width list__empty', (tester) async {
      await _capture(
        tester,
        width: width,
        name: 'list__empty',
        repo: loadedRepo(total: 0, items: const []),
      );
    });

    testWidgets('$width list__empty-no-create', (tester) async {
      await _capture(
        tester,
        width: width,
        name: 'list__empty-no-create',
        repo: loadedRepo(total: 0, items: const []),
        role: null,
        permissions: const [PartnerPermissions.view],
      );
    });

    testWidgets('$width list__filter-empty', (tester) async {
      final repo = loadedRepo(total: 0, items: const []);
      final cubit = PartnerListCubit(repository: repo);
      await cubit.fetchPartners();
      cubit.applySelection(
        const PartnerFilterSelection(status: PartnerStatus.inactive),
      );
      await cubit.stream.firstWhere((s) => s is PartnerListLoaded);
      await _capture(
        tester,
        width: width,
        name: 'list__filter-empty',
        repo: repo,
        cubit: cubit,
      );
      await cubit.close();
    });

    testWidgets('$width list__no-result', (tester) async {
      await _capture(
        tester,
        width: width,
        name: 'list__no-result',
        repo: loadedRepo(total: 0, items: const []),
        act: () async {
          await tester.enterText(find.byKey(const Key('input_partner_search')), 'xyz999');
          await tester.pump(const Duration(milliseconds: 350));
        },
      );
    });

    testWidgets('$width list__error', (tester) async {
      await _capture(
        tester,
        width: width,
        name: 'list__error',
        repo: ScriptedPartnerRepository(
          onCall: (_, _) => throw const AppException(AppErrorCode.network),
        ),
      );
    });

    testWidgets('$width list__view-only', (tester) async {
      await _capture(
        tester,
        width: width,
        name: 'list__view-only',
        repo: loadedRepo(total: 48, items: _twentyItems()),
        role: null,
        permissions: const [PartnerPermissions.view],
      );
    });

    testWidgets('$width list__no-permission', (tester) async {
      await _capture(
        tester,
        width: width,
        name: 'list__no-permission',
        repo: loadedRepo(total: 0, items: const []),
        role: null,
        permissions: const [],
      );
    });

    testWidgets('$width filter__filter', (tester) async {
      await _capture(
        tester,
        width: width,
        name: 'filter__filter',
        repo: loadedRepo(total: 48, items: _twentyItems()),
        act: () async {
          await tester.tap(
            width == 390 ? find.byIcon(VIcons.tune.value) : find.text('Bộ lọc'),
          );
        },
      );
    });

    testWidgets('$width filter__filter-selected', (tester) async {
      // Nền khớp 4 lọc đang chọn (KH, tổ chức, đang hoạt động, 7 ngày).
      final repo = loadedRepo(total: 1, items: [_partners.first]);
      final cubit = PartnerListCubit(repository: repo);
      await cubit.fetchPartners();
      cubit.applySelection(
        const PartnerFilterSelection(
          role: PartnerRoleFilter.customer,
          partnerType: PartnerType.organization,
          status: PartnerStatus.active,
          updatedTime: PartnerUpdatedTimeFilter.last7Days,
        ),
      );
      await cubit.stream.firstWhere((s) => s is PartnerListLoaded);
      await _capture(
        tester,
        width: width,
        name: 'filter__filter-selected',
        repo: repo,
        cubit: cubit,
        act: () async {
          await tester.tap(
            width == 390 ? find.byIcon(VIcons.tune.value) : find.text('Bộ lọc'),
          );
        },
      );
      await cubit.close();
    });

    testWidgets('$width filter__sort', (tester) async {
      await _capture(
        tester,
        width: width,
        name: 'filter__sort',
        repo: loadedRepo(total: 48, items: _twentyItems()),
        act: () async {
          await tester.tap(
            width == 390 ? find.text('Sắp xếp') : find.text('Cập nhật gần nhất'),
          );
        },
      );
    });

    testWidgets('$width create-type__default', (tester) async {
      await _capture(
        tester,
        width: width,
        name: 'create-type__default',
        repo: loadedRepo(total: 48, items: _twentyItems()),
        act: () async {
          await tester.tap(find.byKey(const Key('btn_create_partner')));
        },
      );
    });
  }

  testWidgets('900 list__loaded', (tester) async {
    await _capture(
      tester,
      width: 900,
      height: 900,
      name: 'list__loaded',
      repo: loadedRepo(total: 48, items: _twentyItems()),
    );
  });

  testWidgets('900 list__filtered', (tester) async {
    final repo = loadedRepo(total: 2, items: _partners.take(2).toList());
    final cubit = PartnerListCubit(repository: repo);
    await cubit.fetchPartners();
    cubit.applySelection(
      const PartnerFilterSelection(
        role: PartnerRoleFilter.customer,
        partnerType: PartnerType.organization,
        status: PartnerStatus.active,
      ),
    );
    await cubit.stream.firstWhere((s) => s is PartnerListLoaded);
    await _capture(
      tester,
      width: 900,
      height: 900,
      name: 'list__filtered',
      repo: repo,
      cubit: cubit,
    );
    await cubit.close();
  });

  testWidgets('1280 list__shell', (tester) async {
    await _capture(
      tester,
      width: 1280,
      name: 'list__shell',
      repo: loadedRepo(total: 48, items: _twentyItems()),
      withShell: true,
    );
  });
}
