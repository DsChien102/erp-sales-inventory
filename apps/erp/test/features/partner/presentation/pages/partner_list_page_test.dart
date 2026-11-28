import 'package:erp/features/partner/logic/partner_permissions.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/partner/presentation/shared/partner_table.dart';
import 'package:erp/features/partner/presentation/widgets/list/partner_role_segment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/session/session_controller.dart';
import '../../../../core/session/fake_session_repository.dart';
import 'package:erp/core/session/session_store.dart';
import 'package:erp/core/session/models/session_principal.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import '../../support/fake_partner_repository.dart';
import '../../support/scripted_partner_repository.dart';
import 'package:erp/features/partner/presentation/pages/partner_create_page.dart';
import 'package:erp/features/partner/presentation/pages/partner_list_page.dart';
import 'package:c45_design_system/design_system.dart';

void main() {
  final getIt = GetIt.instance;

  setUp(() async {
    await getIt.reset();
  });

  Widget buildTestableWidget({
    required PartnerRepository partnerModule,
    required List<String> permissions,
    // INTERIM: any member (role != null) has full feature access. Pass
    // role: null to simulate a non-member (feature screens are locked).
    String? role = 'staff',
  }) {
    final session = SessionStore();
    if (role != null) {
      session.apply(
        SessionPrincipal(
          userId: 'user-1',
          tenantId: 'tenant-1',
          role: role,
          isOwner: false,
          permissions: permissions,
        ),
      );
    }

    getIt
      ..registerSingleton<PartnerRepository>(partnerModule)
      ..registerSingleton<SessionController>(
        SessionController(repository: FakeSessionRepository(), store: session),
      );

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const PartnerListPage(),
        ),
        GoRoute(
          path: '/partner/new',
          builder: (context, state) {
            final partnerType = state.extra as PartnerType;
            return PartnerCreatePage(
              partnerType: partnerType,
              repository: partnerModule,
              onCreated: (partnerId) => context.pop(partnerId),
              onOpenExisting: (_) {},
            );
          },
        ),
      ],
    );

    return MaterialApp.router(routerConfig: router);
  }

  testWidgets('wgt_e01_u02_fr01_02: FAB opens create action sheet', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(
        partnerModule: FakePartnerRepository(scenario: FakePartnerScenario.searchEmpty),
        permissions: const [
          PartnerPermissions.view,
          PartnerPermissions.create,
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_e01_u02_fr01_02')), findsOneWidget);
    expect(find.byKey(const Key('btn_create_partner')), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_create_partner')));
    await tester.pumpAndSettle();

    expect(find.text('Thêm KH & NCC mới'), findsOneWidget);
    expect(find.text('Tạo cá nhân'), findsOneWidget);
    expect(find.text('Tạo tổ chức'), findsOneWidget);
  });

  testWidgets('wgt_e01_u02_scn07_01: locks the screen for a non-member', (
    tester,
  ) async {
    // INTERIM policy: a user with no tenant membership (role == null) has no
    // feature access, so the partner screen shows the locked state.
    await tester.pumpWidget(
      buildTestableWidget(
        partnerModule: FakePartnerRepository(scenario: FakePartnerScenario.searchEmpty),
        role: null,
        permissions: const [],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('btn_create_partner')), findsNothing);
    expect(find.text('Bạn không có quyền xem\nKH & NCC'), findsOneWidget);
  });

  testWidgets('wgt_e01_u02_fr01_03: selecting organization opens create page', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestableWidget(
        partnerModule: FakePartnerRepository(scenario: FakePartnerScenario.searchEmpty),
        permissions: const [
          PartnerPermissions.view,
          PartnerPermissions.create,
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_create_partner')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('partner_create_organization')));
    await tester.pumpAndSettle();

    expect(find.text('Tạo tổ chức'), findsWidgets);
    expect(find.text('3. Thông tin tổ chức'), findsOneWidget);
  });

  group('Task 0 behavior preservation', () {
    void setMobileViewport(WidgetTester tester) {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }

    ScriptedPartnerRepository makeScriptedRepo({List<PartnerListItemDto>? items}) {
      final list =
          items ??
          [
            PartnerListItemDto(
              partnerId: 'p-1',
              displayName: 'Công ty An Phát',
              partnerType: PartnerType.organization,
              status: PartnerStatus.active,
              roles: const [PartnerRoleType.customer],
              phone: '0901234567',
              updatedAt: DateTime(2026, 11, 21),
            ),
          ];
      return ScriptedPartnerRepository(
        onCall: (method, args) {
          if (method == 'search') {
            final query = args['query'] as String?;
            if (query != null && query == 'notfound') {
              return const PartnerSearchResultDto(items: [], page: 1, limit: 20, total: 0);
            }
            return PartnerSearchResultDto(
              items: list,
              page: (args['page'] as int?) ?? 1,
              limit: (args['limit'] as int?) ?? 20,
              total: list.length,
            );
          }
          return null;
        },
      );
    }

    testWidgets('T0: no create permission hides FAB and empty-state add', (tester) async {
      setMobileViewport(tester);
      await tester.pumpWidget(
        buildTestableWidget(
          partnerModule: FakePartnerRepository(scenario: FakePartnerScenario.searchEmpty),
          role: null,
          permissions: const [PartnerPermissions.view],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('btn_create_partner')), findsNothing);
      expect(find.text('Thêm KH & NCC'), findsNothing);
    });

    testWidgets('T0: typing searches once after 300 ms', (tester) async {
      setMobileViewport(tester);
      final repo = makeScriptedRepo();
      await tester.pumpWidget(
        buildTestableWidget(
          partnerModule: repo,
          permissions: const [PartnerPermissions.view],
        ),
      );
      await tester.pumpAndSettle();

      final initialCalls = repo.callsOf('search').length;
      await tester.enterText(find.byKey(const Key('input_partner_search')), 'An');
      await tester.pump(const Duration(milliseconds: 200));
      expect(repo.callsOf('search').length, initialCalls);

      // Code cũ debounce 500 ms; code mới 300 ms.
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(repo.callsOf('search').length, initialCalls + 1);
      expect(repo.callsOf('search').last.args['query'], 'An');
    });

    testWidgets('T0: role chip Khách hàng filters by customer', (tester) async {
      setMobileViewport(tester);
      final repo = makeScriptedRepo();
      await tester.pumpWidget(
        buildTestableWidget(
          partnerModule: repo,
          permissions: const [PartnerPermissions.view],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Khách hàng'));
      await tester.pumpAndSettle();

      expect(repo.callsOf('search').last.args['role'], PartnerRoleType.customer);
    });

    testWidgets('T0: sort Tên A-Z sends display_name_asc', (tester) async {
      setMobileViewport(tester);
      final repo = makeScriptedRepo();
      await tester.pumpWidget(
        buildTestableWidget(
          partnerModule: repo,
          permissions: const [PartnerPermissions.view],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sắp xếp'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tên A-Z'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Áp dụng'));
      await tester.pumpAndSettle();

      expect(repo.callsOf('search').last.args['sort'], 'display_name_asc');
    });

    testWidgets('T0: no-result shows Xóa từ khóa and clears query', (tester) async {
      setMobileViewport(tester);
      final repo = makeScriptedRepo();
      await tester.pumpWidget(
        buildTestableWidget(
          partnerModule: repo,
          permissions: const [PartnerPermissions.view],
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('input_partner_search')), 'notfound');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      expect(find.text('Xóa từ khóa'), findsOneWidget);
      await tester.tap(find.text('Xóa từ khóa'));
      await tester.pumpAndSettle();

      expect(repo.callsOf('search').last.args['query'], anyOf(isNull, ''));
      expect(find.text('Công ty An Phát'), findsOneWidget);
    });
  });

  group('Task 3 PT-01 narrow & wide', () {
    void setViewport(WidgetTester tester, Size size) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }

    Widget buildRouterApp({
      required PartnerRepository repo,
      List<String> permissions = const [PartnerPermissions.view, PartnerPermissions.create],
      String? role = 'staff',
    }) {
      final session = SessionStore();
      if (role != null) {
        session.apply(
          SessionPrincipal(
            userId: 'user-1',
            tenantId: 'tenant-1',
            role: role,
            isOwner: false,
            permissions: permissions,
          ),
        );
      }
      getIt
        ..registerSingleton<PartnerRepository>(repo)
        ..registerSingleton<SessionController>(
          SessionController(repository: FakeSessionRepository(), store: session),
        );
      final router = GoRouter(
        initialLocation: '/partner',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(body: Text('Trang chủ')),
          ),
          GoRoute(path: '/partner', builder: (_, _) => const PartnerListPage()),
        ],
      );
      return MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router);
    }

    List<PartnerListItemDto> sampleItems(int count) => List.generate(
      count,
      (i) => PartnerListItemDto(
        partnerId: 'p-$i',
        displayName: 'Công ty $i An Phát',
        partnerType: PartnerType.organization,
        status: i == 1 ? PartnerStatus.inactive : PartnerStatus.active,
        roles: const [PartnerRoleType.customer, PartnerRoleType.supplier],
        phone: '0283 812 4567',
        taxCode: '0312345678',
        updatedAt: DateTime.utc(2026, 11, 21, 10),
      ),
    );

    testWidgets(
      '390: compact contacts list rows: initials, name, dd/MM, subtitle, meta; inactive pill only',
      (tester) async {
        setViewport(tester, const Size(390, 844));
        final repo = ScriptedPartnerRepository(
          onCall: (_, _) => PartnerSearchResultDto(
            items: sampleItems(2),
            page: 1,
            limit: 20,
            total: 2,
          ),
        );
        await tester.pumpWidget(buildRouterApp(repo: repo));
        await tester.pumpAndSettle();

        expect(find.text('CP'), findsNWidgets(2));
        expect(find.text('21/11'), findsNWidgets(2));
        expect(find.text('Tổ chức · KH & NCC'), findsNWidgets(2));
        expect(find.text('0283 812 4567 · MST 0312345678'), findsNWidgets(2));
        expect(find.text('Ngừng hoạt động'), findsOneWidget);
        expect(find.text('Đang hoạt động'), findsNothing);
      },
    );

    testWidgets('390: filter button shows count and brand border', (tester) async {
      setViewport(tester, const Size(390, 844));
      final repo = ScriptedPartnerRepository(
        onCall: (_, _) => PartnerSearchResultDto(
          items: sampleItems(1),
          page: 1,
          limit: 20,
          total: 1,
        ),
      );
      await tester.pumpWidget(buildRouterApp(repo: repo));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Khách hàng'));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('390: load error dims tools and retries', (tester) async {
      setViewport(tester, const Size(390, 844));
      var fail = true;
      final repo = ScriptedPartnerRepository(
        onCall: (_, _) {
          if (fail) throw const AppException(AppErrorCode.network);
          return PartnerSearchResultDto(items: sampleItems(1), page: 1, limit: 20, total: 1);
        },
      );
      await tester.pumpWidget(buildRouterApp(repo: repo));
      await tester.pumpAndSettle();

      expect(find.text('Không tải được danh sách'), findsOneWidget);
      final ignore = tester.widget<IgnorePointer>(
        find
            .ancestor(
              of: find.byKey(const Key('input_partner_search')),
              matching: find.byType(IgnorePointer),
            )
            .first,
      );
      expect(ignore.ignoring, isTrue);

      fail = false;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Công ty 0 An Phát'), findsOneWidget);
    });

    testWidgets('390 and 1280: filtered empty shows Xóa lọc and clears', (tester) async {
      for (final size in [const Size(390, 844), const Size(1280, 800)]) {
        setViewport(tester, size);
        await getIt.reset();
        final repo = ScriptedPartnerRepository(
          onCall: (_, args) {
            if (args['role'] != null) {
              return const PartnerSearchResultDto(items: [], page: 1, limit: 20, total: 0);
            }
            return PartnerSearchResultDto(items: sampleItems(1), page: 1, limit: 20, total: 1);
          },
        );
        await tester.pumpWidget(buildRouterApp(repo: repo));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Khách hàng'));
        await tester.pumpAndSettle();
        expect(find.text('Không có KH & NCC khớp bộ lọc đang chọn.'), findsOneWidget);
        expect(find.text('Xóa lọc'), findsWidgets);

        await tester.tap(find.text('Xóa lọc').last);
        await tester.pumpAndSettle();
        expect(find.text('Công ty 0 An Phát'), findsOneWidget);
      }
    });

    testWidgets('1280: table with six headers, FAB absent, header add button', (tester) async {
      setViewport(tester, const Size(1280, 800));
      final repo = ScriptedPartnerRepository(
        onCall: (_, _) =>
            PartnerSearchResultDto(items: sampleItems(1), page: 1, limit: 20, total: 1),
      );
      await tester.pumpWidget(buildRouterApp(repo: repo));
      await tester.pumpAndSettle();

      expect(find.byType(PartnerTable), findsOneWidget);
      for (final h in [
        'Tên đối tác',
        'Vai trò',
        'Số điện thoại',
        'Mã số thuế',
        'Cập nhật',
        'Trạng thái',
      ]) {
        expect(find.text(h), findsOneWidget);
      }
      expect(find.byType(VFloatingActionButton), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('btn_create_partner')),
          matching: find.text('Thêm KH & NCC'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('1280: active filter chips remove one filter and Xóa lọc clears all', (
      tester,
    ) async {
      setViewport(tester, const Size(1280, 800));
      final repo = ScriptedPartnerRepository(
        onCall: (_, _) =>
            PartnerSearchResultDto(items: sampleItems(1), page: 1, limit: 20, total: 1),
      );
      await tester.pumpWidget(buildRouterApp(repo: repo));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Khách hàng'));
      await tester.pumpAndSettle();
      expect(find.text('1 kết quả phù hợp'), findsOneWidget);
      expect(find.bySemanticsLabel('Bỏ lọc Khách hàng'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Bỏ lọc Khách hàng'));
      await tester.pumpAndSettle();
      expect(repo.callsOf('search').last.args['role'], isNull);

      await tester.tap(find.text('Nhà cung cấp'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xóa lọc'));
      await tester.pumpAndSettle();
      expect(repo.callsOf('search').last.args['role'], isNull);
    });

    testWidgets('1280: sort menu applies on select and shows check', (tester) async {
      setViewport(tester, const Size(1280, 800));
      final repo = ScriptedPartnerRepository(
        onCall: (_, _) =>
            PartnerSearchResultDto(items: sampleItems(1), page: 1, limit: 20, total: 1),
      );
      await tester.pumpWidget(buildRouterApp(repo: repo));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cập nhật gần nhất'));
      await tester.pumpAndSettle();
      expect(find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.check), findsOneWidget);

      await tester.tap(find.text('Tên A-Z'));
      await tester.pumpAndSettle();
      expect(repo.callsOf('search').last.args['sort'], 'display_name_asc');
    });

    testWidgets('1280: footer counts and loads more near the end', (tester) async {
      setViewport(tester, const Size(1280, 800));
      final repo = ScriptedPartnerRepository(
        onCall: (_, args) {
          final page = args['page'] as int;
          if (page == 1) {
            return PartnerSearchResultDto(items: sampleItems(20), page: 1, limit: 20, total: 25);
          }
          return PartnerSearchResultDto(items: sampleItems(5), page: 2, limit: 20, total: 25);
        },
      );
      await tester.pumpWidget(buildRouterApp(repo: repo));
      await tester.pumpAndSettle();

      expect(find.text('Đang hiện 20 / 25 đối tác'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -1000));
      await tester.pumpAndSettle();

      expect(repo.callsOf('search').where((c) => c.args['page'] == 2).length, 1);
      expect(find.text('Đã ở cuối danh sách'), findsOneWidget);
    });

    testWidgets('840x900: tax code column hidden, no overflow', (tester) async {
      setViewport(tester, const Size(840, 900));
      final repo = ScriptedPartnerRepository(
        onCall: (_, _) =>
            PartnerSearchResultDto(items: sampleItems(1), page: 1, limit: 20, total: 1),
      );
      await tester.pumpWidget(buildRouterApp(repo: repo));
      await tester.pumpAndSettle();

      expect(find.text('Mã số thuế'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('840x900: toolbar wraps to two rows, search at least 200 wide', (tester) async {
      setViewport(tester, const Size(840, 900));
      final repo = ScriptedPartnerRepository(
        onCall: (_, _) =>
            PartnerSearchResultDto(items: sampleItems(1), page: 1, limit: 20, total: 1),
      );
      await tester.pumpWidget(buildRouterApp(repo: repo));
      await tester.pumpAndSettle();

      final searchRect = tester.getRect(find.byKey(const Key('input_partner_search')));
      final segRect = tester.getRect(find.byType(PartnerRoleSegment));
      expect(searchRect.width, greaterThanOrEqualTo(200));
      expect(segRect.top, greaterThan(searchRect.bottom));
    });

    testWidgets('1280: toolbar stays one row', (tester) async {
      setViewport(tester, const Size(1280, 800));
      final repo = ScriptedPartnerRepository(
        onCall: (_, _) =>
            PartnerSearchResultDto(items: sampleItems(1), page: 1, limit: 20, total: 1),
      );
      await tester.pumpWidget(buildRouterApp(repo: repo));
      await tester.pumpAndSettle();

      final searchCenterY = tester.getCenter(find.byKey(const Key('input_partner_search'))).dy;
      final segCenterY = tester.getCenter(find.byType(PartnerRoleSegment)).dy;
      expect((searchCenterY - segCenterY).abs(), lessThan(4));

      // Bề rộng ô tìm 340 kiểm ở partner_list_golden_test (cần font Inter thật).

      // Viên số trên "Bộ lọc" cao 20, không giãn theo nút.
      await tester.tap(
        find.descendant(of: find.byType(PartnerRoleSegment), matching: find.text('Khách hàng')),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(const ValueKey('partner_filter_count_badge'))).height,
        20,
      );
    });

    testWidgets('load more failure shows a toast and keeps rows (390 and 1280)', (tester) async {
      for (final size in [const Size(390, 844), const Size(1280, 800)]) {
        setViewport(tester, size);
        await getIt.reset();
        final repo = ScriptedPartnerRepository(
          onCall: (_, args) {
            if (args['page'] == 1) {
              return PartnerSearchResultDto(items: sampleItems(20), page: 1, limit: 20, total: 40);
            }
            throw const AppException(AppErrorCode.network);
          },
        );
        await tester.pumpWidget(buildRouterApp(repo: repo));
        await tester.pumpAndSettle();

        await tester.drag(find.byType(ListView), const Offset(0, -3000));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.textContaining('Không tải thêm được'), findsOneWidget);
        expect(
          find.text(
            'Không tải thêm được: ${const AppException(AppErrorCode.network).userMessage()}',
          ),
          findsOneWidget,
        );
        expect(find.text('Công ty 19 An Phát'), findsOneWidget);
        await tester.pumpAndSettle(const Duration(seconds: 6));
      }
    });

    testWidgets(
      'load more failure: toast once while staying at the end; leave and re-enter retries',
      (tester) async {
        setViewport(tester, const Size(390, 844));
        var failPage2 = true;
        final repo = ScriptedPartnerRepository(
          onCall: (_, args) {
            if (args['page'] == 1) {
              return PartnerSearchResultDto(items: sampleItems(20), page: 1, limit: 20, total: 25);
            }
            if (failPage2) throw const AppException(AppErrorCode.network);
            return PartnerSearchResultDto(items: sampleItems(5), page: 2, limit: 20, total: 25);
          },
        );
        await tester.pumpWidget(buildRouterApp(repo: repo));
        await tester.pumpAndSettle();

        await tester.drag(find.byType(ListView), const Offset(0, -3000));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.textContaining('Không tải thêm được'), findsOneWidget);
        await tester.pumpAndSettle(const Duration(seconds: 6));

        // Cuộn tiếp ở cuối không gọi lại page 2.
        await tester.drag(find.byType(ListView), const Offset(0, -200));
        await tester.pumpAndSettle();
        expect(repo.callsOf('search').where((c) => c.args['page'] == 2).length, 1);

        // Kéo lên ra khỏi vùng cuối rồi kéo xuống lại → thử lại thành công.
        failPage2 = false;
        await tester.drag(find.byType(ListView), const Offset(0, 3000));
        await tester.pumpAndSettle();
        await tester.drag(find.byType(ListView), const Offset(0, -3000));
        await tester.pumpAndSettle();
        expect(repo.callsOf('search').where((c) => c.args['page'] == 2).length, 2);
        await tester.drag(find.byType(ListView), const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(find.text('Đã ở cuối danh sách'), findsOneWidget);
      },
    );

    testWidgets('390: no permission shows Về Trang chủ and goes home', (tester) async {
      setViewport(tester, const Size(390, 844));
      final repo = FakePartnerRepository();
      await tester.pumpWidget(buildRouterApp(repo: repo, role: null, permissions: const []));
      await tester.pumpAndSettle();

      expect(find.text('Về Trang chủ'), findsOneWidget);
      await tester.tap(find.text('Về Trang chủ'));
      await tester.pumpAndSettle();
      expect(find.text('Trang chủ'), findsOneWidget);
    });

    testWidgets('320 at text scale 2.0 does not overflow', (tester) async {
      setViewport(tester, const Size(320, 640));
      final repo = ScriptedPartnerRepository(
        onCall: (_, _) =>
            PartnerSearchResultDto(items: sampleItems(2), page: 1, limit: 20, total: 2),
      );
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: buildRouterApp(repo: repo),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
