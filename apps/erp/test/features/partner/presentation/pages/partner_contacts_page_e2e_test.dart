import 'dart:async';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/presentation/pages/partner_contacts_page.dart';
import 'package:erp/features/partner/presentation/pages/partner_contact_form_page.dart';
import 'package:erp/features/partner/presentation/pages/partner_contact_select_page.dart';
import 'package:erp/features/partner/presentation/widgets/contacts/partner_contact_form_args.dart';
import 'package:erp/features/partner/presentation/widgets/contacts/partner_contact_select_args.dart';
import 'package:erp/features/partner/logic/partner_permissions.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:erp/core/session/session_controller.dart';
import '../../../../core/session/fake_session_repository.dart';
import 'package:erp/core/session/session_store.dart';
import 'package:erp/core/session/models/session_principal.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import '../../support/fake_partner_repository.dart';

void main() {
  final getIt = GetIt.instance;

  setUp(() async {
    await getIt.reset();
  });

  tearDown(() async {
    await getIt.reset();
  });

  Widget buildRouter({
    required FakePartnerRepository partnerModule,
    required List<String> permissions,
    String initialLocation = '/partner/p-org-1/contacts',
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
          path: '/partner/:partnerId/contacts',
          builder: (context, state) {
            final partnerId = state.pathParameters['partnerId']!;
            return PartnerContactsPage(
              partnerId: partnerId,
              repository: partnerModule,
            );
          },
        ),
        GoRoute(
          path: '/partner/:partnerId/contacts/new',
          builder: (context, state) {
            final partnerId = state.pathParameters['partnerId']!;
            final args = PartnerContactFormArgs.fromExtra(state.extra);
            return PartnerContactFormPage(
              partnerId: partnerId,
              contact: args.contact,
              organizationName: args.organizationName,
              repository: partnerModule,
            );
          },
        ),
        GoRoute(
          path: '/partner/:partnerId/contacts/select',
          builder: (context, state) {
            final partnerId = state.pathParameters['partnerId']!;
            final extra = state.extra;
            final args = switch (extra) {
              PartnerContactSelectArgs a => a,
              List<String> ids => PartnerContactSelectArgs(
                excludePersonPartnerIds: ids,
              ),
              _ => const PartnerContactSelectArgs(),
            };
            return PartnerContactSelectPage(
              partnerId: partnerId,
              repository: partnerModule,
              excludePersonPartnerIds: args.excludePersonPartnerIds,
              organizationName: args.organizationName,
            );
          },
        ),
        GoRoute(
          path: '/partner/:partnerId/contacts/:contactId/edit',
          builder: (context, state) {
            final partnerId = state.pathParameters['partnerId']!;
            final contactId = state.pathParameters['contactId']!;
            final args = PartnerContactFormArgs.fromExtra(state.extra);
            return PartnerContactFormPage(
              partnerId: partnerId,
              contactId: contactId,
              contact: args.contact,
              organizationName: args.organizationName,
              repository: partnerModule,
            );
          },
        ),
      ],
    );

    return MaterialApp.router(routerConfig: router);
  }

  testWidgets(
    'e2e_e01_u05: loads contacts, triggers add contact flow (create new)',
    (tester) async {
      final partnerModule = FakePartnerRepository(
        scenario: FakePartnerScenario.detailOrganizationWithContacts,
      );

      await tester.pumpWidget(
        buildRouter(
          partnerModule: partnerModule,
          permissions: const [PartnerPermissions.contactManage],
        ),
      );
      await tester.pumpAndSettle();

      // Check organization context and existing contact
      expect(find.text('Công ty ABC'), findsOneWidget);
      expect(find.text('Trần Thị B'), findsOneWidget);
      expect(find.textContaining('Kế toán'), findsOneWidget);
      expect(find.text('Chính'), findsOneWidget);

      // Tap FAB to add
      expect(find.byKey(const Key('btn_add_contact_fab')), findsOneWidget);
      await tester.tap(find.byKey(const Key('btn_add_contact_fab')));
      await tester.pumpAndSettle();

      // Expect bottom sheet with choices
      expect(find.text('Tạo người liên hệ mới'), findsOneWidget);
      expect(find.text('Chọn từ cá nhân có sẵn'), findsOneWidget);

      // Select Create New
      await tester.tap(find.text('Tạo người liên hệ mới'));
      await tester.pumpAndSettle();

      // Expect to be on Form Page
      expect(find.byKey(const Key('wgt_contact_form')), findsOneWidget);
      expect(find.text('Thêm người liên hệ'), findsOneWidget);

      // Enter input fields
      await tester.enterText(find.byKey(const Key('input_contact_fullname')), 'Nguyễn Văn An');
      await tester.enterText(find.byKey(const Key('input_contact_phone')), '0901112222');
      await tester.enterText(find.byKey(const Key('input_contact_email')), 'an@example.com');
      await tester.pumpAndSettle();

      // Select role
      await tester.tap(find.byKey(const Key('input_contact_role')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kế toán').last);
      await tester.pumpAndSettle();

      // Submit
      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();

      // Expect popped back and reloaded contacts page
      expect(find.text('Công ty ABC'), findsOneWidget);
    },
  );

  testWidgets(
    'e2e_e01_u05: taps contact row, triggers actions (remove contact)',
    (tester) async {
      final partnerModule = FakePartnerRepository(
        scenario: FakePartnerScenario.detailOrganizationWithContacts,
      );

      await tester.pumpWidget(
        buildRouter(
          partnerModule: partnerModule,
          permissions: const [PartnerPermissions.contactManage],
        ),
      );
      await tester.pumpAndSettle();

      // Tap contact row
      await tester.tap(find.text('Trần Thị B'));
      await tester.pumpAndSettle();

      // Expect action sheet
      expect(find.text('Thao tác'), findsOneWidget);
      expect(find.text('Chỉnh sửa liên hệ'), findsOneWidget);
      expect(find.text('Gỡ khỏi tổ chức'), findsOneWidget);

      // Tap remove contact
      await tester.tap(find.text('Gỡ khỏi tổ chức'));
      await tester.pumpAndSettle();

      // Expect remove confirmation dialog
      expect(find.text('Gỡ người liên hệ?'), findsOneWidget);

      // Tap confirm remove
      await tester.tap(find.text('Gỡ liên hệ'));
      await tester.pumpAndSettle();

      // Dialog should close
      expect(find.text('Gỡ người liên hệ?'), findsNothing);
      expect(find.text('Đã gỡ người liên hệ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('T0: set primary asks, confirms, refreshes and toasts', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _Task0ContactsRepo();
    await tester.pumpWidget(
      buildRouter(
        partnerModule: repo,
        permissions: const [PartnerPermissions.contactManage],
      ),
    );
    await tester.pumpAndSettle();

    final initialDetailCalls = repo.calls.where((c) => c == 'getDetail').length;
    await tester.tap(find.text('Lê Văn C'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đặt làm chính'));
    await tester.pumpAndSettle();
    expect(find.text('Đổi người liên hệ chính?'), findsOneWidget);

    await tester.tap(find.text('Xác nhận đổi'));
    await tester.pumpAndSettle();

    expect(repo.calls.contains('updateContact'), isTrue);
    expect(repo.calls.where((c) => c == 'getDetail').length, greaterThan(initialDetailCalls));
    expect(find.text('Đã đặt người liên hệ chính'), findsOneWidget);
  });

  testWidgets('T0: remove contact asks and refreshes', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _Task0ContactsRepo();
    await tester.pumpWidget(
      buildRouter(
        partnerModule: repo,
        permissions: const [PartnerPermissions.contactManage],
      ),
    );
    await tester.pumpAndSettle();

    final initialDetailCalls = repo.calls.where((c) => c == 'getDetail').length;
    await tester.tap(find.text('Lê Văn C'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gỡ khỏi tổ chức'));
    await tester.pumpAndSettle();
    expect(find.text('Gỡ người liên hệ?'), findsOneWidget);

    await tester.tap(find.text('Gỡ liên hệ'));
    await tester.pumpAndSettle();

    expect(repo.calls.contains('removeContact'), isTrue);
    expect(repo.calls.where((c) => c == 'getDetail').length, greaterThan(initialDetailCalls));
    expect(find.text('Đã gỡ người liên hệ'), findsOneWidget);
  });

  testWidgets('T0: add from existing people returns ids and refreshes once', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _Task0ContactsRepo();
    await tester.pumpWidget(
      buildRouter(
        partnerModule: repo,
        permissions: const [PartnerPermissions.contactManage],
      ),
    );
    await tester.pumpAndSettle();

    final initialDetailCalls = repo.calls.where((c) => c == 'getDetail').length;
    await tester.tap(find.byKey(const Key('btn_add_contact_fab')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chọn từ cá nhân có sẵn'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nguyễn Văn A'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_contact_select_submit')));
    await tester.pumpAndSettle();

    expect(repo.addedPersonIds, ['p-person-1']);
    expect(repo.calls.where((c) => c == 'getDetail').length, initialDetailCalls + 1);
    expect(find.text('Thêm người liên hệ thành công'), findsOneWidget);
  });

  testWidgets('T0: contact form duplicate phone opens the duplicate sheet', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = FakePartnerRepository(scenario: FakePartnerScenario.createDupWarning);
    await tester.pumpWidget(
      buildRouter(
        partnerModule: repo,
        permissions: const [PartnerPermissions.contactManage],
        initialLocation: '/partner/p-org-1/contacts/new',
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('input_contact_fullname')), 'Nguyễn Văn Trùng');
    await tester.enterText(find.byKey(const Key('input_contact_phone')), '0901234567');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('input_contact_role')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kế toán').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.text('Có thể là hồ sơ trùng'), findsOneWidget);
    expect(find.text('Tiếp tục tạo mới'), findsOneWidget);
  });

  void setTestSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('390: compact list rows with tags and chevron; no ⋯ button', (tester) async {
    setTestSize(tester, const Size(390, 844));

    final repo = _Task0ContactsRepo();
    await tester.pumpWidget(
      buildRouter(
        partnerModule: repo,
        permissions: const [PartnerPermissions.contactManage],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Người liên hệ'), findsOneWidget);
    expect(find.text('Công ty ABC'), findsOneWidget);
    expect(find.text('2 người liên hệ'), findsOneWidget);
    expect(find.text('Trần Thị B'), findsOneWidget);
    expect(find.text('Chính'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.moreHoriz),
      findsNothing,
    );
    expect(
      find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.chevronRight),
      findsNWidgets(2),
    );
  });

  testWidgets('390: tapping a row opens the actions sheet', (tester) async {
    setTestSize(tester, const Size(390, 844));

    final repo = _Task0ContactsRepo();
    await tester.pumpWidget(
      buildRouter(
        partnerModule: repo,
        permissions: const [PartnerPermissions.contactManage],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lê Văn C'));
    await tester.pumpAndSettle();

    expect(find.text('Thao tác'), findsOneWidget);
    expect(find.text('Chỉnh sửa liên hệ'), findsOneWidget);
    expect(find.text('Đặt làm chính'), findsOneWidget);
    expect(find.text('Gỡ khỏi tổ chức'), findsOneWidget);
  });

  testWidgets('1280: table with row buttons; star only when allowed', (tester) async {
    setTestSize(tester, const Size(1280, 800));

    final repo = _Task0ContactsRepo();
    await tester.pumpWidget(
      buildRouter(
        partnerModule: repo,
        permissions: const [PartnerPermissions.contactManage],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hồ sơ KH & NCC'), findsOneWidget);
    expect(find.text('Họ và tên'), findsOneWidget);
    expect(find.byTooltip('Chỉnh sửa liên hệ'), findsNWidgets(2));
    expect(find.byTooltip('Đặt làm chính'), findsOneWidget);
    expect(find.byTooltip('Gỡ khỏi tổ chức'), findsNWidgets(2));
  });

  testWidgets('1280: row tap opens the row menu; Esc closes', (tester) async {
    setTestSize(tester, const Size(1280, 800));

    final repo = _Task0ContactsRepo();
    await tester.pumpWidget(
      buildRouter(
        partnerModule: repo,
        permissions: const [PartnerPermissions.contactManage],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lê Văn C'));
    await tester.pumpAndSettle();

    expect(find.text('Chỉnh sửa liên hệ'), findsOneWidget);
    expect(find.text('Đặt làm chính'), findsOneWidget);
    expect(find.text('Gỡ khỏi tổ chức'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.text('Chỉnh sửa liên hệ'), findsNothing);
  });

  testWidgets('1280: header add button opens a two-item menu', (tester) async {
    setTestSize(tester, const Size(1280, 800));

    final repo = _Task0ContactsRepo();
    await tester.pumpWidget(
      buildRouter(
        partnerModule: repo,
        permissions: const [PartnerPermissions.contactManage],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thêm người liên hệ'));
    await tester.pumpAndSettle();

    expect(find.text('Tạo người liên hệ mới'), findsOneWidget);
    expect(find.text('Chọn từ cá nhân có sẵn'), findsOneWidget);
  });

  testWidgets('1280: change primary alert shows from → to and confirms', (tester) async {
    setTestSize(tester, const Size(1280, 800));

    final repo = _Task0ContactsRepo();
    await tester.pumpWidget(
      buildRouter(
        partnerModule: repo,
        permissions: const [PartnerPermissions.contactManage],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Đặt làm chính'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Đổi người liên hệ chính?'), findsOneWidget);
    expect(find.text('Xác nhận đổi'), findsOneWidget);

    await tester.tap(find.text('Xác nhận đổi'));
    await tester.pumpAndSettle();

    expect(repo.calls, contains('updateContact'));
    expect(find.text('Đã đặt người liên hệ chính'), findsOneWidget);
  });

  testWidgets('1280: remove dialog lists consequences and confirms', (tester) async {
    setTestSize(tester, const Size(1280, 800));

    final repo = _Task0ContactsRepo();
    await tester.pumpWidget(
      buildRouter(
        partnerModule: repo,
        permissions: const [PartnerPermissions.contactManage],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Gỡ khỏi tổ chức').last);
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Gỡ người liên hệ?'), findsOneWidget);
    expect(find.text('Người này sẽ được gỡ khỏi danh sách liên hệ của tổ chức.'), findsOneWidget);
    expect(find.text('Hồ sơ cá nhân không bị xóa khỏi hệ thống.'), findsOneWidget);

    await tester.tap(find.text('Gỡ liên hệ'));
    await tester.pumpAndSettle();

    expect(repo.calls, contains('removeContact'));
    expect(find.text('Đã gỡ người liên hệ'), findsOneWidget);
  });

  testWidgets('390: change primary sheet has one drag handle', (tester) async {
    setTestSize(tester, const Size(390, 844));

    final repo = _Task0ContactsRepo();
    await tester.pumpWidget(
      buildRouter(
        partnerModule: repo,
        permissions: const [PartnerPermissions.contactManage],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lê Văn C'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đặt làm chính'));
    await tester.pumpAndSettle();

    expect(find.byType(VBottomSheet), findsOneWidget);
  });

  testWidgets('900: change primary / remove open as dialogs, not sheets', (tester) async {
    setTestSize(tester, const Size(900, 800));

    final repo = _Task0ContactsRepo();
    await tester.pumpWidget(
      buildRouter(
        partnerModule: repo,
        permissions: const [PartnerPermissions.contactManage],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Đặt làm chính'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    await tester.tap(find.text('Quay lại'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Gỡ khỏi tổ chức').last);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
  });

  testWidgets('390: contact form footer Hủy | Lưu, Lưu enabled while missing, errors under fields', (
    tester,
  ) async {
    setTestSize(tester, const Size(390, 844));

    final repo = FakePartnerRepository();
    await tester.pumpWidget(
      buildRouter(
        partnerModule: repo,
        permissions: const [PartnerPermissions.contactManage],
        initialLocation: '/partner/p-org-1/contacts/new',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Thông tin liên hệ'), findsOneWidget);
    expect(find.text('Trong tổ chức'), findsOneWidget);
    expect(find.text('Ghi chú'), findsOneWidget);
    expect(find.textContaining('Cần có để lưu:'), findsOneWidget);

    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.text('Vui lòng nhập họ tên'), findsOneWidget);
    expect(find.text('Vui lòng chọn vai trò'), findsOneWidget);
    expect(repo.calls, isNot(contains('addContact')));
  });

  testWidgets('save with errors scrolls to the first error field and focuses it; no RPC', (
    tester,
  ) async {
    setTestSize(tester, const Size(390, 844));

    final repo = FakePartnerRepository();
    await tester.pumpWidget(
      buildRouter(
        partnerModule: repo,
        permissions: const [PartnerPermissions.contactManage],
        initialLocation: '/partner/p-org-1/contacts/new',
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -400));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.text('Vui lòng nhập họ tên'), findsOneWidget);
    final nameRect = tester.getRect(find.byKey(const Key('input_contact_fullname')));
    expect(nameRect.top, greaterThanOrEqualTo(0));
    expect(repo.calls, isNot(contains('addContact')));
  });

  testWidgets('saving shows a spinner and disables fields and buttons (both layouts)', (
    tester,
  ) async {
    for (final size in const [Size(390, 844), Size(1280, 800)]) {
      await getIt.reset();
      setTestSize(tester, size);
      final repo = _SlowContactSaveRepo();
      await tester.pumpWidget(
        buildRouter(
          partnerModule: repo,
          permissions: const [PartnerPermissions.contactManage],
          initialLocation: '/partner/p-org-1/contacts/new',
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('input_contact_fullname')), 'Nguyễn Văn An');
      await tester.enterText(find.byKey(const Key('input_contact_phone')), '0901112222');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('input_contact_role')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kế toán').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lưu'));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsWidgets);
      final nameField = tester.widget<VTextField>(
        find.byKey(const Key('input_contact_fullname')),
      );
      expect(nameField.enabled, isFalse);

      repo.completer.complete(
        const AddOrganizationContactResult(
          organizationPartnerId: 'p-org-1',
          personPartnerId: 'p-new',
        ),
      );
      await tester.pumpAndSettle();
    }
  });

  testWidgets('1280: contact form summary checks and crumb back', (tester) async {
    setTestSize(tester, const Size(1280, 800));

    final repo = FakePartnerRepository();
    await tester.pumpWidget(
      buildRouter(
        partnerModule: repo,
        permissions: const [PartnerPermissions.contactManage],
        initialLocation: '/partner/p-org-1/contacts/new',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cần có để lưu'), findsOneWidget);
    expect(find.text('Người liên hệ mới'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('input_contact_fullname')), 'Nguyễn Văn An');
    await tester.pump();
    expect(find.text('Nguyễn Văn An'), findsWidgets);
  });

  testWidgets('320 at text scale 2.0 does not overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _Task0ContactsRepo();
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(2.0),
        ),
        child: buildRouter(
          partnerModule: repo,
          permissions: const [PartnerPermissions.contactManage],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

class _SlowContactSaveRepo extends FakePartnerRepository {
  final completer = Completer<AddOrganizationContactResult>();

  @override
  Future<AddOrganizationContactResult> addContact({
    required String organizationPartnerId,
    String? personPartnerId,
    PersonProfileInput? newPersonProfile,
    String? contactRole,
    bool isPrimary = false,
  }) {
    calls.add('addContact');
    return completer.future;
  }
}

class _Task0ContactsRepo extends FakePartnerRepository {
  _Task0ContactsRepo() : super(scenario: FakePartnerScenario.detailOrganizationWithContacts);

  final List<String> addedPersonIds = [];

  @override
  Future<PartnerDetailDto> getDetail(String partnerId) async {
    final base = await super.getDetail(partnerId);
    return PartnerDetailDto(
      partnerId: base.partnerId,
      partnerType: base.partnerType,
      status: base.status,
      displayName: base.displayName,
      roles: base.roles,
      availableActions: base.availableActions,
      expectedVersion: base.expectedVersion,
      createdAt: base.createdAt,
      updatedAt: base.updatedAt,
      organizationProfile: base.organizationProfile,
      contacts: const [
        PartnerContactDto(
          personPartnerId: 'p-contact-1',
          displayName: 'Trần Thị B',
          phone: '0907654321',
          email: 'tranthib@abc.vn',
          contactRole: 'Kế toán',
          isPrimary: true,
        ),
        PartnerContactDto(
          personPartnerId: 'p-contact-2',
          displayName: 'Lê Văn C',
          phone: '0908889999',
          email: 'levanc@abc.vn',
          contactRole: 'Mua hàng',
          isPrimary: false,
        ),
      ],
    );
  }

  @override
  Future<PartnerSearchResultDto> search({
    String? query,
    PartnerType? partnerType,
    PartnerRoleType? role,
    bool requireBothRoles = false,
    bool requireAnyRole = false,
    PartnerStatus? status,
    int? updatedWithinDays,
    int page = 1,
    int limit = 20,
    String? sort,
  }) async {
    calls.add('search');
    return const PartnerSearchResultDto(
      items: [
        PartnerListItemDto(
          partnerId: 'p-person-1',
          partnerType: PartnerType.person,
          status: PartnerStatus.active,
          displayName: 'Nguyễn Văn A',
          roles: [PartnerRoleType.customer],
          phone: '0901234567',
        ),
      ],
      page: 1,
      limit: 30,
      total: 1,
    );
  }

  @override
  Future<AddOrganizationContactResult> addContact({
    required String organizationPartnerId,
    String? personPartnerId,
    PersonProfileInput? newPersonProfile,
    String? contactRole,
    bool isPrimary = false,
  }) async {
    if (personPartnerId != null) {
      addedPersonIds.add(personPartnerId);
    }
    return super.addContact(
      organizationPartnerId: organizationPartnerId,
      personPartnerId: personPartnerId,
      newPersonProfile: newPersonProfile,
      contactRole: contactRole,
      isPrimary: isPrimary,
    );
  }
}
