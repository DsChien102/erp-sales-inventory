import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:erp/core/widgets/profile_block/profile_block.dart';
import 'package:erp/features/partner/presentation/pages/partner_detail_page.dart';
import 'package:erp/features/partner/presentation/pages/partner_list_page.dart';
import 'package:erp/features/partner/presentation/pages/partner_transform_page.dart';
import 'package:erp/features/partner/presentation/widgets/partner_detail_formatters.dart';
import 'package:erp/features/partner/logic/partner_permissions.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:erp/core/session/session_controller.dart';
import '../../../../core/session/fake_session_repository.dart';
import 'package:erp/core/session/session_store.dart';
import 'package:erp/core/session/models/session_principal.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import '../../support/fake_partner_repository.dart';
import '../../support/scripted_partner_repository.dart';
import 'package:erp/features/partner/presentation.dart';

void main() {
  final getIt = GetIt.instance;

  setUp(() async {
    await getIt.reset();
  });

  tearDown(() async {
    await getIt.reset();
  });

  Widget buildRouter({
    required PartnerRepository partnerModule,
    required List<String> permissions,
    String initialLocation = '/',
    VoidCallback? onMutated,
  }) {
    final session = SessionStore()
      ..apply(
        SessionPrincipal(
          userId: 'user-1',
          tenantId: 'tenant-1',
          role: 'staff',
          isOwner: false,
          permissions: permissions,
        ),
      );

    getIt
      ..registerSingleton<PartnerRepository>(partnerModule)
      ..registerSingleton<SessionController>(
        SessionController(repository: FakeSessionRepository(), store: session),
      );

    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const PartnerListPage(),
        ),
        GoRoute(
          path: '/partner',
          builder: (context, state) => const PartnerListPage(),
        ),
        GoRoute(
          path: '/partner/:partnerId/transform',
          builder: (context, state) => PartnerTransformPage(
            partner: state.extra! as PartnerDetailDto,
            repository: partnerModule,
          ),
        ),
        GoRoute(
          path: '/partner/:partnerId/edit',
          builder: (context, state) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => context.pop(true),
                child: const Text('Lưu giả'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/partner/:partnerId',
          builder: (context, state) {
            final partnerId = state.pathParameters['partnerId']!;
            final showTransformSuccessToast = state.uri.queryParameters['transformed'] == '1';
            return PartnerDetailPage(
              partnerId: partnerId,
              repository: partnerModule,
              showTransformSuccessToast: showTransformSuccessToast,
              onMutated: onMutated,
            );
          },
        ),
      ],
    );

    return MaterialApp.router(routerConfig: router);
  }

  testWidgets(
    'wgt_e01_u06_fr01_01: eligible person opens transform step one',
    (tester) async {
      await tester.pumpWidget(
        buildRouter(
          partnerModule: FakePartnerRepository(
            scenario: FakePartnerScenario.detailPersonActive,
          ),
          permissions: const [
            PartnerPermissions.detailView,
            PartnerPermissions.transform,
          ],
          initialLocation: '/partner/p-person-1',
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Thao tác'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chuyển thành tổ chức'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wgt_e01_u06_fr01_01')), findsOneWidget);
      expect(find.text('Thông tin tổ chức (mới)'), findsOneWidget);
      expect(find.text('Nguyễn Văn A'), findsNWidgets(2));
      expect(find.text('0901234567'), findsOneWidget);

      await tester.tap(find.byKey(const Key('transform_organization_type')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Công ty').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('transform_organization_name')),
        'Công ty TNHH An Phát',
      );
      await tester.enterText(
        find.byKey(const Key('transform_phone')),
        '028 3822 5511',
      );
      await tester.ensureVisible(
        find.byKey(const Key('transform_continue')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('transform_continue')));
      await tester.pumpAndSettle();

      expect(find.text('Xem trước chuyển đổi'), findsOneWidget);
      expect(find.text('Trước khi chuyển'), findsOneWidget);
      expect(find.text('Sau khi chuyển'), findsOneWidget);
      expect(find.text('Công ty TNHH An Phát'), findsOneWidget);
      expect(find.text('028 3822 5511'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('transform_preview_continue')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('transform_preview_continue')));
      await tester.pumpAndSettle();

      expect(find.text('Xác nhận chuyển thành tổ chức?'), findsOneWidget);
      await tester.tap(
        find.byKey(const Key('transform_confirmation_confirm')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wgt_e01_u04_fr01_01')), findsOneWidget);
      expect(find.byKey(const Key('toast_partner_transform_success')), findsOneWidget);
      expect(find.text('Đã chuyển đổi thành công.'), findsOneWidget);
    },
  );

  testWidgets(
    'wgt_e01_u06_fr01_02: transform action is hidden when unavailable',
    (tester) async {
      await tester.pumpWidget(
        buildRouter(
          partnerModule: FakePartnerRepository(
            scenario: FakePartnerScenario.searchEmpty,
          ),
          permissions: const [PartnerPermissions.detailView],
          initialLocation: '/partner/p-person-2',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Thao tác'), findsNothing);
      expect(find.text('Chuyển thành tổ chức'), findsNothing);
    },
  );

  testWidgets(
    'primary contact cannot transform and can open its organization',
    (tester) async {
      await tester.pumpWidget(
        buildRouter(
          partnerModule: FakePartnerRepository(
            scenario: FakePartnerScenario.detailPersonPrimaryContact,
          ),
          permissions: const [
            PartnerPermissions.detailView,
            PartnerPermissions.transform,
          ],
          initialLocation: '/partner/p-contact-primary',
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Thao tác'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chuyển thành tổ chức'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('transform_primary_contact_blocked_sheet')),
        findsOneWidget,
      );
      expect(find.text('Không thể chuyển thành tổ chức'), findsOneWidget);
      expect(find.textContaining('Công ty Minh Phát'), findsOneWidget);
      expect(find.byKey(const Key('wgt_e01_u06_fr01_01')), findsNothing);

      await tester.tap(
        find.byKey(const Key('transform_blocked_view_organization')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('transform_primary_contact_blocked_sheet')),
        findsNothing,
      );
      expect(find.byKey(const Key('wgt_e01_u04_fr01_01')), findsOneWidget);
    },
  );

  testWidgets(
    'primary contact cannot be deleted and can open its organization',
    (tester) async {
      await tester.pumpWidget(
        buildRouter(
          partnerModule: FakePartnerRepository(
            scenario: FakePartnerScenario.detailPersonPrimaryContact,
          ),
          permissions: const [
            PartnerPermissions.detailView,
            PartnerPermissions.delete,
          ],
          initialLocation: '/partner/p-contact-primary',
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Thao tác'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xóa hồ sơ'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('delete_primary_contact_blocked_sheet')),
        findsOneWidget,
      );
      expect(find.text('Không thể xóa hồ sơ'), findsOneWidget);
      expect(find.textContaining('Công ty Minh Phát'), findsOneWidget);
      expect(find.textContaining('Hãy đổi hoặc gỡ'), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('delete_blocked_view_organization')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('delete_primary_contact_blocked_sheet')),
        findsNothing,
      );
      expect(find.byKey(const Key('wgt_e01_u04_fr01_01')), findsOneWidget);
    },
  );

  testWidgets(
    'e2e_e01_u06_fr01_01: transform NO_PERMISSION shows blocked state',
    (tester) async {
      final partner = PartnerDetailDto(
        partnerId: 'p-person-1',
        partnerType: PartnerType.person,
        status: PartnerStatus.active,
        displayName: 'Nguyễn Văn A',
        roles: const [PartnerRoleType.customer],
        availableActions: const [PartnerAvailableAction.transform],
        expectedVersion: 1,
        personProfile: const PersonProfileDto(
          fullName: 'Nguyễn Văn A',
          phone: '0901234567',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: PartnerTransformPage(
            partner: partner,
            repository: FakePartnerRepository(
              scenario: FakePartnerScenario.transformPermissionDenied,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('transform_organization_type')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Công ty').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('transform_organization_name')),
        'Công ty TNHH An Phát',
      );
      await tester.enterText(
        find.byKey(const Key('transform_phone')),
        '028 3822 5511',
      );
      await tester.ensureVisible(find.byKey(const Key('transform_continue')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('transform_continue')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('transform_preview_continue')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('transform_preview_continue')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('transform_confirmation_confirm')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('transform_blocked_no_permission')), findsOneWidget);
      expect(find.text('Không có quyền chuyển đổi'), findsOneWidget);
    },
  );

  testWidgets(
    'e2e_e01_u06_fr01_01: transform DUPLICATE returns to step one with field error',
    (tester) async {
      final partner = PartnerDetailDto(
        partnerId: 'p-person-1',
        partnerType: PartnerType.person,
        status: PartnerStatus.active,
        displayName: 'Nguyễn Văn A',
        roles: const [PartnerRoleType.customer],
        availableActions: const [PartnerAvailableAction.transform],
        expectedVersion: 1,
        personProfile: const PersonProfileDto(
          fullName: 'Nguyễn Văn A',
          phone: '0901234567',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: PartnerTransformPage(
            partner: partner,
            repository: FakePartnerRepository(
              scenario: FakePartnerScenario.transformDupWarning,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('transform_organization_type')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Công ty').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('transform_organization_name')),
        'Công ty TNHH An Phát',
      );
      await tester.enterText(
        find.byKey(const Key('transform_phone')),
        '028 3822 5511',
      );
      await tester.ensureVisible(find.byKey(const Key('transform_continue')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('transform_continue')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('transform_preview_continue')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('transform_preview_continue')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('transform_confirmation_confirm')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chuyển thành tổ chức'), findsOneWidget);
      expect(find.text('Thông tin tổ chức (mới)'), findsOneWidget);
      expect(find.text('Xem trước chuyển đổi'), findsNothing);
      expect(find.byKey(const Key('transform_blocking_banner')), findsNothing);
      expect(
        find.text(PartnerTransformCubit.duplicatePhoneMessage),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'e2e_e01_u04_fr01_01: list opens person detail with type role status',
    (tester) async {
      await tester.pumpWidget(
        buildRouter(
          partnerModule: FakePartnerRepository(
            scenario: FakePartnerScenario.defaultMixed,
          ),
          permissions: const [
            PartnerPermissions.view,
            PartnerPermissions.detailView,
            PartnerPermissions.create,
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Nguyễn Văn A'), findsWidgets);

      await tester.tap(find.textContaining('Nguyễn Văn A').first);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wgt_e01_u04_fr01_01')), findsOneWidget);
      expect(find.text('Nguyễn Văn A'), findsWidgets);
      expect(find.textContaining('Cá nhân'), findsWidgets);
      expect(find.textContaining('Khách hàng'), findsWidgets);
      expect(find.text('Đang hoạt động'), findsOneWidget);

      expect(find.text('Thông tin cá nhân'), findsOneWidget);
      expect(find.text('Danh xưng'), findsOneWidget);
      expect(find.text('Ông'), findsOneWidget);
      expect(find.text('Họ và tên'), findsOneWidget);
      expect(find.text('SĐT chính'), findsOneWidget);
      expect(find.text('0901234567'), findsWidgets);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('nguyenvana@example.com'), findsWidgets);

      await tester.ensureVisible(find.text('Hóa đơn / thuế'));
      expect(find.text('MST'), findsOneWidget);
      expect(find.text('0101234567'), findsWidgets);
      expect(find.text('Địa chỉ xuất hóa đơn'), findsOneWidget);
      expect(find.text('12 Nguyễn Huệ, Quận 1, TP.HCM'), findsOneWidget);

      expect(find.text('Chỉnh sửa'), findsOneWidget);
      expect(find.textContaining('Thao tác'), findsOneWidget);
    },
  );

  testWidgets(
    'e2e_e01_u04_fr01_01: organization detail shows contacts card',
    (tester) async {
      await tester.pumpWidget(
        buildRouter(
          partnerModule: FakePartnerRepository(
            scenario: FakePartnerScenario.detailOrganizationWithContacts,
          ),
          permissions: const [
            PartnerPermissions.view,
            PartnerPermissions.detailView,
          ],
          initialLocation: '/partner/p-org-1',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wgt_e01_u04_fr01_01')), findsOneWidget);
      expect(find.text('Công ty ABC'), findsWidgets);
      expect(find.textContaining('Tổ chức'), findsWidgets);
      expect(find.textContaining('KH & NCC'), findsWidgets);
      expect(find.text('Thông tin tổ chức'), findsOneWidget);
      expect(find.text('Người liên hệ'), findsOneWidget);
      expect(find.text('Hóa đơn / thuế'), findsOneWidget);
      expect(find.text('Địa chỉ giao hàng'), findsOneWidget);
      expect(find.text('Ghi chú'), findsOneWidget);

      expect(find.text('Loại tổ chức'), findsOneWidget);
      expect(find.text('Công ty'), findsOneWidget);
      expect(find.text('Tên tổ chức'), findsOneWidget);
      expect(find.text('SĐT chính'), findsWidgets);
      expect(find.text('0901234567'), findsWidgets);
      expect(find.text('Email'), findsWidgets);
      expect(find.text('contact@abc.vn'), findsWidgets);

      expect(find.text('Trần Thị B'), findsWidgets);
      expect(find.text('Chính'), findsOneWidget);
      expect(find.text('Thêm người liên hệ'), findsOneWidget);
      expect(find.text('Xem tất cả (1)'), findsOneWidget);
    },
  );

  testWidgets(
    'e2e_e01_u04_fr01_01: deleted partner shows not-found state',
    (tester) async {
      await tester.pumpWidget(
        buildRouter(
          partnerModule: FakePartnerRepository(
            scenario: FakePartnerScenario.detailDeleted,
          ),
          permissions: const [
            PartnerPermissions.view,
            PartnerPermissions.detailView,
          ],
          initialLocation: '/partner/p-deleted',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Không tìm thấy hồ sơ'), findsOneWidget);
      expect(find.text('Nguyễn Văn A'), findsNothing);
    },
  );

  testWidgets(
    'G6 (KI-10): loaded profile has no "Lịch sử gần đây" card, keeps history link',
    (tester) async {
      await tester.pumpWidget(
        buildRouter(
          partnerModule: FakePartnerRepository(
            scenario: FakePartnerScenario.detailPersonActive,
          ),
          permissions: const [
            PartnerPermissions.view,
            PartnerPermissions.detailView,
          ],
          initialLocation: '/partner/p-person-1',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nguyễn Văn A'), findsWidgets);
      expect(find.text('Lịch sử gần đây'), findsNothing);
      expect(find.text('Tính năng đang phát triển'), findsNothing);
      expect(find.text('Lịch sử thao tác'), findsOneWidget);
    },
  );

  group('PT-07 banner thiếu thông tin theo loại hồ sơ (TH-03 9.3)', () {
    const permissions = [PartnerPermissions.view, PartnerPermissions.detailView];

    Future<void> open(WidgetTester tester, PartnerDetailDto dto) async {
      await tester.pumpWidget(
        buildRouter(
          partnerModule: ScriptedPartnerRepository(onCall: (_, _) => dto),
          permissions: permissions,
          initialLocation: '/partner/${dto.partnerId}',
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('cá nhân thiếu MST và địa chỉ hóa đơn → "Thiếu MST và địa chỉ hóa đơn."', (
      tester,
    ) async {
      await open(
        tester,
        PartnerDetailDto(
          partnerId: 'p-1',
          partnerType: PartnerType.person,
          status: PartnerStatus.active,
          displayName: 'Nguyễn Văn A',
          roles: const [PartnerRoleType.customer],
          availableActions: const [],
          expectedVersion: 1,
          personProfile: const PersonProfileDto(fullName: 'Nguyễn Văn A', phone: '0901234567'),
        ),
      );

      expect(find.text('Hồ sơ còn thiếu thông tin'), findsOneWidget);
      expect(find.textContaining('Thiếu MST và địa chỉ hóa đơn.'), findsOneWidget);
    });

    testWidgets('tổ chức thiếu MST, tên và địa chỉ hóa đơn → liệt kê đủ 3 mục', (tester) async {
      await open(
        tester,
        PartnerDetailDto(
          partnerId: 'p-2',
          partnerType: PartnerType.organization,
          status: PartnerStatus.active,
          displayName: 'Công ty ABC',
          roles: const [PartnerRoleType.customer],
          availableActions: const [],
          expectedVersion: 1,
          organizationProfile: const OrganizationProfileDto(
            organizationType: OrganizationType.company,
            organizationName: 'Công ty ABC',
            phone: '0901234567',
          ),
        ),
      );

      expect(find.text('Hồ sơ còn thiếu thông tin'), findsOneWidget);
      expect(
        find.textContaining('Thiếu MST, tên xuất hóa đơn và địa chỉ hóa đơn.'),
        findsOneWidget,
      );
    });

    testWidgets('hồ sơ đủ thông tin → không có banner', (tester) async {
      await tester.pumpWidget(
        buildRouter(
          partnerModule: FakePartnerRepository(
            scenario: FakePartnerScenario.detailPersonActive,
          ),
          permissions: permissions,
          initialLocation: '/partner/p-person-1',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hồ sơ còn thiếu thông tin'), findsNothing);
    });

    testWidgets('chỉ là người liên hệ (không vai trò) → "Không phải hồ sơ đối tác"', (
      tester,
    ) async {
      await open(
        tester,
        PartnerDetailDto(
          partnerId: 'p-3',
          partnerType: PartnerType.person,
          status: PartnerStatus.active,
          displayName: 'Trần Thị B',
          roles: const [],
          availableActions: const [],
          expectedVersion: 1,
          personProfile: const PersonProfileDto(fullName: 'Trần Thị B', phone: '0907654321'),
        ),
      );

      expect(find.text('Không phải hồ sơ đối tác'), findsOneWidget);
      expect(find.text('Hồ sơ còn thiếu thông tin'), findsNothing);
    });
  });

  group('T0: behavior preservation on 390x844', () {
    void setPhoneViewport(WidgetTester tester) {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }

    testWidgets('T0: deactivate with reason calls RPC once and shows toast', (tester) async {
      setPhoneViewport(tester);
      var status = PartnerStatus.active;
      final repo = ScriptedPartnerRepository(
        onCall: (method, args) {
          if (method == 'getDetail') {
            return PartnerDetailDto(
              partnerId: 'p-1',
              partnerType: PartnerType.person,
              status: status,
              displayName: 'Nguyễn Văn A',
              roles: const [PartnerRoleType.customer],
              availableActions: const [
                PartnerAvailableAction.update,
                PartnerAvailableAction.deactivate,
              ],
              expectedVersion: 1,
              personProfile: const PersonProfileDto(fullName: 'Nguyễn Văn A', phone: '0901234567'),
            );
          }
          if (method == 'deactivate') {
            status = PartnerStatus.inactive;
            return const PartnerVersionResult(partnerId: 'p-1', expectedVersion: 2);
          }
          return null;
        },
      );

      await tester.pumpWidget(
        buildRouter(
          partnerModule: repo,
          permissions: const [
            PartnerPermissions.detailView,
            PartnerPermissions.update,
            PartnerPermissions.statusManage,
          ],
          initialLocation: '/partner/p-1',
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Thao tác'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('action_toggle_status')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('deactivate_reason_input')), 'Nghỉ bán');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('deactivate_confirm')));
      await tester.pumpAndSettle();

      final calls = repo.callsOf('deactivate').toList();
      expect(calls, hasLength(1));
      expect(calls.single.args['reason'], 'Nghỉ bán');
      expect(find.byKey(const Key('wgt_e02_u01_fr02_01')), findsOneWidget);
      expect(find.text('Đã ngừng hoạt động KH & NCC.'), findsOneWidget);
    });

    testWidgets('T0: delete blocked offers deactivate when active', (tester) async {
      setPhoneViewport(tester);
      final repo = ScriptedPartnerRepository(
        onCall: (method, args) {
          if (method == 'getDetail') {
            return PartnerDetailDto(
              partnerId: 'p-1',
              partnerType: PartnerType.person,
              status: PartnerStatus.active,
              displayName: 'Nguyễn Văn A',
              roles: const [PartnerRoleType.customer],
              availableActions: const [
                PartnerAvailableAction.delete,
                PartnerAvailableAction.deactivate,
              ],
              expectedVersion: 1,
              personProfile: const PersonProfileDto(fullName: 'Nguyễn Văn A', phone: '0901234567'),
            );
          }
          if (method == 'checkDeleteEligibility') {
            return const DeleteEligibilityDto(eligible: false, reason: 'HAS_TRANSACTIONS');
          }
          return null;
        },
      );

      await tester.pumpWidget(
        buildRouter(
          partnerModule: repo,
          permissions: const [
            PartnerPermissions.detailView,
            PartnerPermissions.delete,
            PartnerPermissions.statusManage,
          ],
          initialLocation: '/partner/p-1',
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Thao tác'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('action_delete')));
      await tester.pumpAndSettle();

      expect(find.text('Không thể xóa hồ sơ'), findsOneWidget);
      expect(find.text('Ngừng hoạt động'), findsOneWidget);
    });

    testWidgets('T0: primary-contact delete block opens the organization', (tester) async {
      setPhoneViewport(tester);
      await tester.pumpWidget(
        buildRouter(
          partnerModule: FakePartnerRepository(
            scenario: FakePartnerScenario.detailPersonPrimaryContact,
          ),
          permissions: const [PartnerPermissions.detailView, PartnerPermissions.delete],
          initialLocation: '/partner/p-contact-primary',
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Thao tác'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('action_delete')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('delete_primary_contact_blocked_sheet')), findsOneWidget);
      await tester.tap(find.byKey(const Key('delete_blocked_view_organization')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wgt_e01_u04_fr01_01')), findsOneWidget);
    });

    testWidgets('T0: edit success shows the updated toast and calls onMutated', (tester) async {
      setPhoneViewport(tester);
      var mutatedCount = 0;
      await tester.pumpWidget(
        buildRouter(
          partnerModule: FakePartnerRepository(scenario: FakePartnerScenario.detailPersonActive),
          permissions: const [PartnerPermissions.detailView, PartnerPermissions.update],
          initialLocation: '/partner/p-person-1',
          onMutated: () => mutatedCount++,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Chỉnh sửa'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lưu giả'));
      await tester.pumpAndSettle();

      expect(mutatedCount, 1);
      expect(find.text('Đã cập nhật hồ sơ KH & NCC'), findsOneWidget);
    });

    testWidgets('T0: system partner has no action bar', (tester) async {
      setPhoneViewport(tester);
      final repo = ScriptedPartnerRepository(
        onCall: (method, args) {
          if (method == 'getDetail') {
            return PartnerDetailDto(
              partnerId: 'p-sys',
              partnerType: PartnerType.person,
              status: PartnerStatus.active,
              displayName: 'Khách lẻ',
              roles: const [PartnerRoleType.customer],
              availableActions: const [],
              expectedVersion: 1,
              isSystem: true,
              personProfile: const PersonProfileDto(fullName: 'Khách lẻ', phone: ''),
            );
          }
          return null;
        },
      );

      await tester.pumpWidget(
        buildRouter(
          partnerModule: repo,
          permissions: const [PartnerPermissions.detailView],
          initialLocation: '/partner/p-sys',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chỉnh sửa'), findsNothing);
      expect(find.text('Thao tác'), findsNothing);
    });
  });

  group('Task 3: PT-07 narrow and wide layouts', () {
    void setViewport(WidgetTester tester, Size size) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }

    test('invoice badge label keeps the old wording', () {
      const personMissing = PartnerDetailDto(
        partnerId: 'p-1',
        partnerType: PartnerType.person,
        status: PartnerStatus.active,
        displayName: 'A',
        roles: [PartnerRoleType.customer],
        availableActions: [],
        expectedVersion: 1,
        personProfile: PersonProfileDto(fullName: 'A', phone: '0901234567'),
      );
      expect(partnerInvoiceBadgeLabel(personMissing), 'Thiếu MST và địa chỉ');

      const orgMissing = PartnerDetailDto(
        partnerId: 'o-1',
        partnerType: PartnerType.organization,
        status: PartnerStatus.active,
        displayName: 'Org',
        roles: [PartnerRoleType.customer],
        availableActions: [],
        expectedVersion: 1,
        organizationProfile: OrganizationProfileDto(
          organizationType: OrganizationType.company,
          organizationName: 'Org',
          phone: '0901234567',
        ),
      );
      expect(partnerInvoiceBadgeLabel(orgMissing), 'Thiếu MST, tên HĐ và địa chỉ');
    });

    testWidgets(
      '390: everything open; empty info rows hidden; empty sections grouped as Chưa có thông tin',
      (
        tester,
      ) async {
        setViewport(tester, const Size(390, 844));
        final repo = ScriptedPartnerRepository(
          onCall: (m, _) => m == 'getDetail'
              ? const PartnerDetailDto(
                  partnerId: 'p-1',
                  partnerType: PartnerType.person,
                  status: PartnerStatus.active,
                  displayName: 'Nguyễn Văn A',
                  roles: [PartnerRoleType.customer],
                  availableActions: [PartnerAvailableAction.update],
                  expectedVersion: 1,
                  personProfile: PersonProfileDto(
                    fullName: 'Nguyễn Văn A',
                    phone: '0901234567',
                  ),
                )
              : null,
        );
        await tester.pumpWidget(
          buildRouter(
            partnerModule: repo,
            permissions: const [PartnerPermissions.detailView, PartnerPermissions.update],
            initialLocation: '/partner/p-1',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Họ và tên'), findsOneWidget);
        expect(find.text('Tên thường gọi'), findsNothing);
        expect(find.text('Chưa có thông tin'), findsOneWidget);
        expect(find.text('Hóa đơn / thuế'), findsOneWidget);
        expect(find.text('Địa chỉ giao hàng'), findsOneWidget);
        expect(find.text('Ghi chú'), findsOneWidget);
      },
    );

    testWidgets('390: Chưa có thông tin + Thêm opens edit', (tester) async {
      setViewport(tester, const Size(390, 844));
      final repo = ScriptedPartnerRepository(
        onCall: (m, _) => m == 'getDetail'
            ? const PartnerDetailDto(
                partnerId: 'p-1',
                partnerType: PartnerType.person,
                status: PartnerStatus.active,
                displayName: 'Nguyễn Văn A',
                roles: [PartnerRoleType.customer],
                availableActions: [PartnerAvailableAction.update],
                expectedVersion: 1,
                personProfile: PersonProfileDto(
                  fullName: 'Nguyễn Văn A',
                  phone: '0901234567',
                ),
              )
            : null,
      );
      await tester.pumpWidget(
        buildRouter(
          partnerModule: repo,
          permissions: const [PartnerPermissions.detailView, PartnerPermissions.update],
          initialLocation: '/partner/p-1',
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Thêm').first);
      await tester.tap(find.text('Thêm').first);
      await tester.pumpAndSettle();
      expect(find.text('Lưu giả'), findsOneWidget);
    });

    testWidgets('390: missing banner Bổ sung opens edit', (tester) async {
      setViewport(tester, const Size(390, 844));
      final repo = ScriptedPartnerRepository(
        onCall: (m, _) => m == 'getDetail'
            ? const PartnerDetailDto(
                partnerId: 'p-1',
                partnerType: PartnerType.person,
                status: PartnerStatus.active,
                displayName: 'Nguyễn Văn A',
                roles: [PartnerRoleType.customer],
                availableActions: [PartnerAvailableAction.update],
                expectedVersion: 1,
                personProfile: PersonProfileDto(
                  fullName: 'Nguyễn Văn A',
                  phone: '0901234567',
                ),
              )
            : null,
      );
      await tester.pumpWidget(
        buildRouter(
          partnerModule: repo,
          permissions: const [PartnerPermissions.detailView, PartnerPermissions.update],
          initialLocation: '/partner/p-1',
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Bổ sung'));
      await tester.pumpAndSettle();
      expect(find.text('Lưu giả'), findsOneWidget);
    });

    testWidgets('390: receivable error leaves a single gap between neighbours', (tester) async {
      setViewport(tester, const Size(390, 844));
      final repo = ScriptedPartnerRepository(
        onCall: (m, _) => m == 'getDetail'
            ? const PartnerDetailDto(
                partnerId: 'p-1',
                partnerType: PartnerType.person,
                status: PartnerStatus.active,
                displayName: 'Nguyễn Văn A',
                roles: [PartnerRoleType.customer],
                availableActions: [PartnerAvailableAction.update],
                expectedVersion: 1,
                personProfile: PersonProfileDto(
                  fullName: 'Nguyễn Văn A',
                  phone: '0901234567',
                  taxCode: '0101234567',
                  invoice: InvoiceProfileInput(invoiceAddress: '1 Lê Lợi'),
                ),
              )
            : null,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: PartnerDetailPage(
            partnerId: 'p-1',
            repository: repo,
            customerSection: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final phoneBottom = tester.getBottomLeft(find.text('0901234567').first).dy;
      final infoTop = tester.getTopLeft(find.text('Thông tin cá nhân')).dy;
      final gapWithShrink = infoTop - phoneBottom;

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: PartnerDetailPage(
            partnerId: 'p-1',
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final phoneBottomNoCustomer = tester.getBottomLeft(find.text('0901234567').first).dy;
      final infoTopNoCustomer = tester.getTopLeft(find.text('Thông tin cá nhân')).dy;
      expect(gapWithShrink, infoTopNoCustomer - phoneBottomNoCustomer);
    });

    testWidgets('1280: receivable error leaves no double gap in the side column', (tester) async {
      setViewport(tester, const Size(1280, 800));
      final repo = FakePartnerRepository(
        scenario: FakePartnerScenario.detailOrganizationWithContacts,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: PartnerDetailPage(
            partnerId: 'p-org-1',
            repository: repo,
            customerSection: (_, _, _) => const SizedBox.shrink(),
            supplierSections: (_, _, layout) => [
              ProfileBlock(
                layout: layout,
                title: 'Khối NCC',
                child: const Text('Nội dung NCC'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final contactsCard = tester.getRect(
        find.ancestor(of: find.text('Người liên hệ'), matching: find.byType(Container)).first,
      );
      final supplierCard = tester.getRect(
        find.ancestor(of: find.text('Khối NCC'), matching: find.byType(Container)).first,
      );
      expect(supplierCard.top - contactsCard.bottom, closeTo(16.0, 1.0));
    });

    testWidgets(
      '1280: crumb, header actions, two columns, no bottom bar, no app bar; content > 720',
      (
        tester,
      ) async {
        setViewport(tester, const Size(1280, 800));
        await tester.pumpWidget(
          buildRouter(
            partnerModule: FakePartnerRepository(
              scenario: FakePartnerScenario.detailOrganizationWithContacts,
            ),
            permissions: const [
              PartnerPermissions.detailView,
              PartnerPermissions.update,
              PartnerPermissions.historyView,
            ],
            initialLocation: '/partner/p-org-1',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('KH & NCC'), findsOneWidget);
        expect(find.text('Hồ sơ KH & NCC'), findsOneWidget);
        expect(find.text('Lịch sử thao tác'), findsOneWidget);
        expect(find.text('Chỉnh sửa'), findsOneWidget);
        expect(find.byType(PartnerDetailFooter), findsNothing);
        expect(find.byType(AppBar), findsNothing);

        final scrollRect = tester.getRect(find.byType(SingleChildScrollView).first);
        expect(scrollRect.width, greaterThan(720));

        await tester.tap(find.text('KH & NCC'));
        await tester.pumpAndSettle();
        expect(find.byType(PartnerListPage), findsOneWidget);
      },
    );

    testWidgets('1280: system partner shows only Lịch sử thao tác and no add contact', (
      tester,
    ) async {
      setViewport(tester, const Size(1280, 800));
      final repo = ScriptedPartnerRepository(
        onCall: (m, _) => m == 'getDetail'
            ? const PartnerDetailDto(
                partnerId: 'p-sys',
                partnerType: PartnerType.organization,
                status: PartnerStatus.active,
                displayName: 'Mua lẻ / khác',
                roles: [PartnerRoleType.customer, PartnerRoleType.supplier],
                availableActions: [PartnerAvailableAction.viewHistory],
                expectedVersion: 1,
                isSystem: true,
                organizationProfile: OrganizationProfileDto(
                  organizationType: OrganizationType.other,
                  organizationName: 'Mua lẻ / khác',
                  phone: '0900000000',
                ),
              )
            : null,
      );
      await tester.pumpWidget(
        buildRouter(
          partnerModule: repo,
          permissions: const [PartnerPermissions.detailView, PartnerPermissions.historyView],
          initialLocation: '/partner/p-sys',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lịch sử thao tác'), findsOneWidget);
      expect(find.text('Chỉnh sửa'), findsNothing);
      expect(find.text('Thao tác'), findsNothing);
      expect(find.text('Thêm người liên hệ'), findsNothing);
    });

    testWidgets('390: system organization contacts card has no Thêm người liên hệ', (tester) async {
      setViewport(tester, const Size(390, 844));
      final repo = ScriptedPartnerRepository(
        onCall: (m, _) => m == 'getDetail'
            ? const PartnerDetailDto(
                partnerId: 'p-sys',
                partnerType: PartnerType.organization,
                status: PartnerStatus.active,
                displayName: 'Mua lẻ / khác',
                roles: [PartnerRoleType.customer],
                availableActions: [PartnerAvailableAction.viewHistory],
                expectedVersion: 1,
                isSystem: true,
                organizationProfile: OrganizationProfileDto(
                  organizationType: OrganizationType.other,
                  organizationName: 'Mua lẻ / khác',
                  phone: '0900000000',
                ),
              )
            : null,
      );
      await tester.pumpWidget(
        buildRouter(
          partnerModule: repo,
          permissions: const [PartnerPermissions.detailView],
          initialLocation: '/partner/p-sys',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Người liên hệ'), findsOneWidget);
      expect(find.text('Thêm người liên hệ'), findsNothing);
    });

    testWidgets('390: toast sits above the action bar, not over it', (tester) async {
      setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        buildRouter(
          partnerModule: FakePartnerRepository(scenario: FakePartnerScenario.detailPersonActive),
          permissions: const [PartnerPermissions.detailView, PartnerPermissions.update],
          initialLocation: '/partner/p-person-1',
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Chỉnh sửa'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lưu giả'));
      await tester.pumpAndSettle();

      final toastRect = tester.getRect(find.byType(VToast));
      final footerRect = tester.getRect(find.byType(PartnerDetailFooter));
      expect(toastRect.bottom, lessThanOrEqualTo(footerRect.top - 8));
    });

    testWidgets('1280: toast sits bottom-right, 360 wide', (tester) async {
      setViewport(tester, const Size(1280, 800));
      await tester.pumpWidget(
        buildRouter(
          partnerModule: FakePartnerRepository(scenario: FakePartnerScenario.detailPersonActive),
          permissions: const [PartnerPermissions.detailView, PartnerPermissions.update],
          initialLocation: '/partner/p-person-1',
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Chỉnh sửa'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lưu giả'));
      await tester.pumpAndSettle();

      final toastRect = tester.getRect(find.byType(VToast));
      expect(toastRect.width, closeTo(360, 2));
      expect(1280 - toastRect.right, closeTo(24, 2));
    });

    testWidgets('320 at text scale 2.0 does not overflow', (tester) async {
      setViewport(tester, const Size(320, 844));
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: buildRouter(
            partnerModule: FakePartnerRepository(
              scenario: FakePartnerScenario.detailOrganizationWithContacts,
            ),
            permissions: const [PartnerPermissions.detailView, PartnerPermissions.update],
            initialLocation: '/partner/p-org-1',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('Task 4: 1280 web action menu & dialogs', () {
    void setWebViewport(WidgetTester tester) {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }

    testWidgets(
      '1280: deactivate dialog has two consequences, reason collapsed, Thêm lý do & Esc',
      (
        tester,
      ) async {
        setWebViewport(tester);
        final repo = ScriptedPartnerRepository(
          onCall: (m, _) {
            if (m == 'getDetail') {
              return const PartnerDetailDto(
                partnerId: 'p-1',
                partnerType: PartnerType.person,
                status: PartnerStatus.active,
                displayName: 'Nguyễn Văn A',
                roles: [PartnerRoleType.customer],
                availableActions: [
                  PartnerAvailableAction.transform,
                  PartnerAvailableAction.deactivate,
                  PartnerAvailableAction.delete,
                ],
                expectedVersion: 1,
                primaryContactOrganizationId: 'org-1',
                primaryContactOrganizationName: 'Công ty Minh Phát',
                personProfile: PersonProfileDto(fullName: 'Nguyễn Văn A', phone: '0901234567'),
              );
            }
            if (m == 'deactivate') {
              return const PartnerVersionResult(partnerId: 'p-1', expectedVersion: 2);
            }
            return null;
          },
        );

        await tester.pumpWidget(
          buildRouter(
            partnerModule: repo,
            permissions: const [
              PartnerPermissions.detailView,
              PartnerPermissions.statusManage,
              PartnerPermissions.delete,
            ],
            initialLocation: '/partner/p-1',
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Thao tác'));
        await tester.pumpAndSettle();
        expect(find.text('Chuyển hồ sơ cá nhân hiện tại sang hồ sơ tổ chức.'), findsOneWidget);
        expect(find.text('Xóa hồ sơ'), findsOneWidget);

        await tester.tap(find.text('Ngừng hoạt động'));
        await tester.pumpAndSettle();

        expect(find.text('Ngừng hoạt động KH & NCC?'), findsOneWidget);
        expect(find.text('Hồ sơ và lịch sử vẫn được giữ lại.'), findsOneWidget);
        expect(find.text('Thêm lý do (không bắt buộc)'), findsOneWidget);
        expect(find.byKey(const Key('deactivate_primary_contact_warning')), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(repo.callsOf('deactivate'), isEmpty);

        await tester.tap(find.text('Thao tác'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ngừng hoạt động'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Thêm lý do (không bắt buộc)'));
        await tester.pumpAndSettle();
        final longReason = 'A' * 200;
        await tester.enterText(find.byType(TextField), longReason);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ngừng hoạt động').last);
        await tester.pumpAndSettle();

        final calls = repo.callsOf('deactivate').toList();
        expect(calls, hasLength(1));
        expect(calls.single.args['reason'], longReason);
      },
    );

    testWidgets('1280: delete dialog confirm is danger and returns to /partner', (tester) async {
      setWebViewport(tester);
      final repo = ScriptedPartnerRepository(
        onCall: (m, _) {
          if (m == 'getDetail') {
            return const PartnerDetailDto(
              partnerId: 'p-1',
              partnerType: PartnerType.person,
              status: PartnerStatus.active,
              displayName: 'Nguyễn Văn A',
              roles: [PartnerRoleType.customer],
              availableActions: [PartnerAvailableAction.delete],
              expectedVersion: 1,
              personProfile: PersonProfileDto(fullName: 'Nguyễn Văn A', phone: '0901234567'),
            );
          }
          if (m == 'checkDeleteEligibility') {
            return const DeleteEligibilityDto(eligible: true);
          }
          if (m == 'softDelete') {
            return const PartnerVersionResult(partnerId: 'p-1', expectedVersion: 2);
          }
          return null;
        },
      );

      await tester.pumpWidget(
        buildRouter(
          partnerModule: repo,
          permissions: const [PartnerPermissions.detailView, PartnerPermissions.delete],
          initialLocation: '/partner/p-1',
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Thao tác'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xóa hồ sơ'));
      await tester.pumpAndSettle();
      expect(find.text('Xóa hồ sơ KH & NCC?'), findsOneWidget);

      await tester.tap(find.text('Xóa hồ sơ').last);
      await tester.pumpAndSettle();
      expect(find.byType(PartnerListPage), findsOneWidget);
      expect(find.text('Đã xóa hồ sơ KH & NCC.'), findsOneWidget);
    });

    testWidgets('1280: delete blocked alert offers Ngừng hoạt động only when active', (
      tester,
    ) async {
      setWebViewport(tester);
      final repo = ScriptedPartnerRepository(
        onCall: (m, _) {
          if (m == 'getDetail') {
            return const PartnerDetailDto(
              partnerId: 'p-1',
              partnerType: PartnerType.person,
              status: PartnerStatus.active,
              displayName: 'Nguyễn Văn A',
              roles: [PartnerRoleType.customer],
              availableActions: [
                PartnerAvailableAction.delete,
                PartnerAvailableAction.deactivate,
              ],
              expectedVersion: 1,
              personProfile: PersonProfileDto(fullName: 'Nguyễn Văn A', phone: '0901234567'),
            );
          }
          if (m == 'checkDeleteEligibility') {
            return const DeleteEligibilityDto(eligible: false, reason: 'HAS_TRANSACTIONS');
          }
          return null;
        },
      );

      await tester.pumpWidget(
        buildRouter(
          partnerModule: repo,
          permissions: const [
            PartnerPermissions.detailView,
            PartnerPermissions.delete,
            PartnerPermissions.statusManage,
          ],
          initialLocation: '/partner/p-1',
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Thao tác'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xóa hồ sơ'));
      await tester.pumpAndSettle();

      expect(find.text('Không thể xóa hồ sơ'), findsOneWidget);
      expect(find.text('Ngừng hoạt động'), findsOneWidget);
    });
  });

  group('Review 10-8n (R1, R5, R11)', () {
    void setSize(WidgetTester tester, Size size) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }

    PartnerDetailDto org({
      List<PartnerRoleType> roles = const [PartnerRoleType.customer, PartnerRoleType.supplier],
      List<PartnerAvailableAction> actions = const [
        PartnerAvailableAction.update,
        PartnerAvailableAction.manageContacts,
      ],
    }) => PartnerDetailDto(
      partnerId: 'p-org',
      partnerType: PartnerType.organization,
      status: PartnerStatus.active,
      displayName: 'Công ty An Phát',
      roles: roles,
      availableActions: actions,
      expectedVersion: 1,
      organizationProfile: const OrganizationProfileDto(
        organizationType: OrganizationType.company,
        organizationName: 'Công ty An Phát',
        phone: '02838124567',
      ),
    );

    PartnerDetailDto person({
      PartnerStatus status = PartnerStatus.active,
      List<PartnerAvailableAction> actions = const [PartnerAvailableAction.update],
      String? primaryOrgId,
    }) => PartnerDetailDto(
      partnerId: 'p-1',
      partnerType: PartnerType.person,
      status: status,
      displayName: 'Nguyễn Văn A',
      roles: const [PartnerRoleType.customer],
      availableActions: actions,
      expectedVersion: 1,
      primaryContactOrganizationId: primaryOrgId,
      primaryContactOrganizationName: primaryOrgId == null ? null : 'Công ty An Phát',
      personProfile: const PersonProfileDto(fullName: 'Nguyễn Văn A', phone: '0901234567'),
    );

    Widget block(ProfileBlockLayout layout, String title) =>
        ProfileBlock(layout: layout, title: title, child: Text('$title nội dung'));

    Future<void> pumpDetail(
      WidgetTester tester,
      PartnerRepository repo, {
      String initial = '/partner/p-1',
      Widget Function(BuildContext, PartnerDetailDto, ProfileBlockLayout)? customerSection,
      List<Widget> Function(BuildContext, PartnerDetailDto, ProfileBlockLayout)? supplierSections,
      VoidCallback? onMutated,
    }) async {
      final router = GoRouter(
        initialLocation: initial,
        routes: [
          GoRoute(
            path: '/partner',
            builder: (_, _) => const Scaffold(body: Text('Danh sách giả')),
          ),
          GoRoute(
            path: '/partner/:id/contacts/new',
            builder: (_, _) => const Scaffold(body: Text('Form tạo liên hệ')),
          ),
          GoRoute(
            path: '/partner/:id',
            builder: (_, state) => PartnerDetailPage(
              key: ValueKey(state.pathParameters['id']),
              partnerId: state.pathParameters['id']!,
              repository: repo,
              onMutated: onMutated,
              customerSection: customerSection,
              supplierSections: supplierSections,
            ),
          ),
        ],
      );
      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();
    }

    Rect cardOf(WidgetTester tester, String title) => tester.getRect(
      find.ancestor(of: find.text(title), matching: find.byType(Container)).first,
    );

    testWidgets('1280: first blocks of both columns are top-aligned (R1)', (tester) async {
      setSize(tester, const Size(1280, 800));
      final repo = ScriptedPartnerRepository(
        onCall: (m, _) => m == 'getDetail' ? org() : null,
      );
      await pumpDetail(
        tester,
        repo,
        initial: '/partner/p-org',
        customerSection: (_, _, layout) => block(layout, 'Công nợ'),
        supplierSections: (_, _, layout) => [block(layout, 'Khối NCC')],
      );
      expect(cardOf(tester, 'Công nợ').top, cardOf(tester, 'Thông tin tổ chức').top);
    });

    testWidgets('1280: receivable hidden → contacts card is top-aligned with the left column', (
      tester,
    ) async {
      setSize(tester, const Size(1280, 800));
      final repo = ScriptedPartnerRepository(
        onCall: (m, _) => m == 'getDetail' ? org() : null,
      );
      await pumpDetail(
        tester,
        repo,
        initial: '/partner/p-org',
        customerSection: (_, _, _) => const SizedBox.shrink(),
      );
      expect(cardOf(tester, 'Người liên hệ').top, cardOf(tester, 'Thông tin tổ chức').top);
    });

    testWidgets('1920: body is capped at 1120 and centered (R3)', (tester) async {
      setSize(tester, const Size(1920, 900));
      final repo = ScriptedPartnerRepository(
        onCall: (m, _) => m == 'getDetail' ? org() : null,
      );
      await pumpDetail(
        tester,
        repo,
        initial: '/partner/p-org',
        customerSection: (_, _, layout) => block(layout, 'Công nợ'),
      );
      final left = cardOf(tester, 'Thông tin tổ chức');
      final right = cardOf(tester, 'Công nợ');
      expect(right.right - left.left, closeTo(1120 - 64, 1));
      expect(left.left, closeTo((1920 - 1056) / 2, 1));
    });

    testWidgets(
      '1280: person customer with only receivable keeps two columns after receivable error',
      (
        tester,
      ) async {
        setSize(tester, const Size(1280, 800));
        final repo = ScriptedPartnerRepository(
          onCall: (m, _) => m == 'getDetail' ? person() : null,
        );
        await pumpDetail(
          tester,
          repo,
          customerSection: (_, _, _) => const SizedBox.shrink(),
        );
        // Hai cột: trái = (1056 − 16) × 1.5 / 2.5 = 624; một cột sẽ là 720.
        expect(cardOf(tester, 'Thông tin cá nhân').width, closeTo(624, 1));
      },
    );

    testWidgets(
      '1280: Chỉnh sửa disabled without update permission; Thao tác hidden with no actions',
      (
        tester,
      ) async {
        setSize(tester, const Size(1280, 800));
        final repo = ScriptedPartnerRepository(
          onCall: (m, _) =>
              m == 'getDetail' ? person(actions: const [PartnerAvailableAction.viewHistory]) : null,
        );
        await pumpDetail(tester, repo);
        final edit = tester.widget<VButton>(find.widgetWithText(VButton, 'Chỉnh sửa'));
        expect(edit.onPressed, isNull);
        expect(find.text('Thao tác'), findsNothing);
        expect(find.text('Lịch sử thao tác'), findsOneWidget);
      },
    );

    testWidgets(
      '1280: inactive shows warning banner (wgt_e02_u01_fr02_01) and Kích hoạt lại in the menu',
      (
        tester,
      ) async {
        setSize(tester, const Size(1280, 800));
        final repo = ScriptedPartnerRepository(
          onCall: (m, _) => m == 'getDetail'
              ? person(
                  status: PartnerStatus.inactive,
                  actions: const [PartnerAvailableAction.reactivate],
                )
              : null,
        );
        await pumpDetail(tester, repo);
        expect(find.byKey(const Key('wgt_e02_u01_fr02_01')), findsOneWidget);
        await tester.tap(find.text('Thao tác'));
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byKey(const Key('action_toggle_status')),
            matching: find.text('Kích hoạt lại'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('1280: Xem tổ chức goes to the organization', (tester) async {
      setSize(tester, const Size(1280, 800));
      final repo = ScriptedPartnerRepository(
        onCall: (m, args) {
          if (m != 'getDetail') return null;
          return args['partnerId'] == 'p-org'
              ? org()
              : person(actions: const [PartnerAvailableAction.delete], primaryOrgId: 'p-org');
        },
      );
      await pumpDetail(tester, repo);
      await tester.tap(find.text('Thao tác'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xóa hồ sơ'));
      await tester.pumpAndSettle();
      expect(find.text('Không thể xóa hồ sơ'), findsOneWidget);
      await tester.tap(find.text('Xem tổ chức'));
      await tester.pumpAndSettle();
      expect(repo.callsOf('getDetail').last.args['partnerId'], 'p-org');
      expect(find.text('Công ty An Phát'), findsWidgets);
    });

    testWidgets('1280: add contact menu opens create without the method sheet', (tester) async {
      setSize(tester, const Size(1280, 800));
      final repo = ScriptedPartnerRepository(
        onCall: (m, _) => m == 'getDetail' ? org() : null,
      );
      await pumpDetail(tester, repo, initial: '/partner/p-org');
      await tester.tap(find.text('Thêm người liên hệ'));
      await tester.pumpAndSettle();
      expect(find.text('Chọn từ cá nhân có sẵn'), findsOneWidget);
      await tester.tap(find.text('Tạo người liên hệ mới'));
      await tester.pumpAndSettle();
      expect(find.byType(PartnerContactAddMethodSheet), findsNothing);
      expect(find.text('Form tạo liên hệ'), findsOneWidget);
    });

    testWidgets('390: receivable row sits right after the banners', (tester) async {
      setSize(tester, const Size(390, 844));
      final repo = ScriptedPartnerRepository(
        onCall: (m, _) => m == 'getDetail' ? person() : null,
      );
      await pumpDetail(
        tester,
        repo,
        customerSection: (_, _, layout) => block(layout, 'Công nợ'),
      );
      final banner = tester.getRect(find.byType(PartnerMissingBanner));
      final recv = tester.getRect(find.text('Công nợ'));
      final info = tester.getRect(find.text('Thông tin cá nhân'));
      expect(recv.top, greaterThan(banner.bottom));
      expect(recv.top, lessThan(info.top));
    });

    testWidgets('390: after deactivate the page keeps content and footer while reloading (R11)', (
      tester,
    ) async {
      setSize(tester, const Size(390, 844));
      var status = PartnerStatus.active;
      Completer<PartnerDetailDto>? reload;
      final repo = ScriptedPartnerRepository(
        onCall: (m, _) {
          if (m == 'getDetail') {
            final dto = person(
              status: status,
              actions: const [PartnerAvailableAction.update, PartnerAvailableAction.deactivate],
            );
            if (reload != null) return reload!.future;
            return dto;
          }
          if (m == 'deactivate') {
            status = PartnerStatus.inactive;
            reload = Completer<PartnerDetailDto>();
            return const PartnerVersionResult(partnerId: 'p-1', expectedVersion: 2);
          }
          return null;
        },
      );
      await pumpDetail(tester, repo);

      await tester.tap(find.textContaining('Thao tác'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('action_toggle_status')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('deactivate_confirm')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(PartnerDetailSkeleton), findsNothing);
      expect(find.byType(PartnerDetailFooter), findsOneWidget);
      expect(find.text('Đã ngừng hoạt động KH & NCC.'), findsOneWidget);

      reload!.complete(
        person(
          status: PartnerStatus.inactive,
          actions: const [PartnerAvailableAction.update, PartnerAvailableAction.reactivate],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('wgt_e02_u01_fr02_01')), findsOneWidget);
    });

    testWidgets('1280: delete success → list, toast 360 wide, onMutated once (Review Focus 3)', (
      tester,
    ) async {
      setSize(tester, const Size(1280, 800));
      var mutated = 0;
      final repo = ScriptedPartnerRepository(
        onCall: (m, _) {
          if (m == 'getDetail') return person(actions: const [PartnerAvailableAction.delete]);
          if (m == 'checkDeleteEligibility') return const DeleteEligibilityDto(eligible: true);
          if (m == 'softDelete') {
            return const PartnerVersionResult(partnerId: 'p-1', expectedVersion: 2);
          }
          return null;
        },
      );
      await pumpDetail(tester, repo, onMutated: () => mutated++);
      await tester.tap(find.text('Thao tác'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xóa hồ sơ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xóa hồ sơ').last);
      await tester.pumpAndSettle();

      expect(find.text('Danh sách giả'), findsOneWidget);
      expect(find.byType(PartnerDetailPage), findsNothing);
      expect(mutated, 1);
      final toast = tester.getRect(find.byType(VToast));
      expect(toast.width, closeTo(360, 1));
      expect(toast.right, closeTo(1280 - 24, 1));
    });
  });
}
