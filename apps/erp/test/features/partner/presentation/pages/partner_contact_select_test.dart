import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/partner/presentation/pages/partner_contact_select_page.dart';
import 'package:erp/features/partner/presentation/pages/partner_contacts_page.dart';
import 'package:erp/features/partner/presentation/widgets/contacts/partner_contact_select_args.dart';
import 'package:erp/features/partner/presentation/widgets/contacts/partner_contact_select_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fake_partner_repository.dart';

class _SelectFlowRepo extends FakePartnerRepository {
  _SelectFlowRepo({this.throwOnSearch = false})
    : super(scenario: FakePartnerScenario.detailOrganizationWithContacts);

  bool throwOnSearch;
  final List<String> addedIds = [];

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
    if (throwOnSearch) {
      throw const AppException('NETWORK_ERROR');
    }
    return const PartnerSearchResultDto(
      items: [
        PartnerListItemDto(
          partnerId: 'p-contact-1',
          partnerType: PartnerType.person,
          status: PartnerStatus.active,
          displayName: 'Trần Thị B',
          roles: [PartnerRoleType.customer],
          phone: '0907654321',
        ),
        PartnerListItemDto(
          partnerId: 'p-person-1',
          partnerType: PartnerType.person,
          status: PartnerStatus.active,
          displayName: 'Nguyễn Văn A',
          roles: [PartnerRoleType.customer],
          phone: '0901111111',
          email: 'a@example.com',
        ),
        PartnerListItemDto(
          partnerId: 'p-person-2',
          partnerType: PartnerType.person,
          status: PartnerStatus.active,
          displayName: 'Phạm Thị D',
          roles: [PartnerRoleType.customer],
          phone: '0902222222',
        ),
      ],
      page: 1,
      limit: 30,
      total: 3,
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
      addedIds.add(personPartnerId);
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

void main() {
  void setTestSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  Widget buildApp(
    PartnerRepository repo, {
    String initialLocation = '/partner/p-org-1/contacts',
    Object? initialExtra,
  }) {
    final router = GoRouter(
      initialLocation: initialLocation,
      initialExtra: initialExtra,
      routes: [
        GoRoute(
          path: '/partner/:partnerId/contacts',
          builder: (context, state) => PartnerContactsPage(
            partnerId: state.pathParameters['partnerId']!,
            repository: repo,
          ),
        ),
        GoRoute(
          path: '/partner/:partnerId/contacts/select',
          builder: (context, state) {
            final extra = state.extra;
            final args = switch (extra) {
              PartnerContactSelectArgs a => a,
              List<String> ids => PartnerContactSelectArgs(
                excludePersonPartnerIds: ids,
              ),
              _ => const PartnerContactSelectArgs(),
            };
            return PartnerContactSelectPage(
              partnerId: state.pathParameters['partnerId']!,
              repository: repo,
              excludePersonPartnerIds: args.excludePersonPartnerIds,
              organizationName: args.organizationName,
            );
          },
        ),
      ],
    );
    return MaterialApp.router(routerConfig: router);
  }

  testWidgets('390: square checkboxes on the right, count line, Chọn (n) disabled at 0', (
    tester,
  ) async {
    setTestSize(tester, const Size(390, 844));
    final repo = _SelectFlowRepo();
    await tester.pumpWidget(
      buildApp(
        repo,
        initialLocation: '/partner/p-org-1/contacts/select',
        initialExtra: const PartnerContactSelectArgs(
          excludePersonPartnerIds: ['p-contact-1'],
          organizationName: 'Công ty ABC',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 cá nhân · đã chọn 0'), findsOneWidget);
    final btn = tester.widget<VButton>(find.byKey(const Key('btn_contact_select_submit')));
    expect(btn.onPressed, isNull);

    await tester.tap(find.text('Nguyễn Văn A'));
    await tester.pumpAndSettle();

    expect(find.text('2 cá nhân · đã chọn 1'), findsOneWidget);
    expect(find.text('Chọn (1)'), findsOneWidget);
  });

  testWidgets('390: subtitle Thêm vào <tổ chức> from args', (tester) async {
    setTestSize(tester, const Size(390, 844));
    final repo = _SelectFlowRepo();
    await tester.pumpWidget(
      buildApp(
        repo,
        initialLocation: '/partner/p-org-1/contacts/select',
        initialExtra: const PartnerContactSelectArgs(
          organizationName: 'Công ty ABC',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Thêm vào Công ty ABC'), findsOneWidget);
  });

  testWidgets('390: load error dims search, shows Thử lại and retries; footer only Hủy', (
    tester,
  ) async {
    setTestSize(tester, const Size(390, 844));
    final repo = _SelectFlowRepo(throwOnSearch: true);
    await tester.pumpWidget(
      buildApp(
        repo,
        initialLocation: '/partner/p-org-1/contacts/select',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Thử lại'), findsOneWidget);
    expect(find.text('Hủy'), findsOneWidget);
    expect(find.byKey(const Key('btn_contact_select_submit')), findsNothing);

    repo.throwOnSearch = false;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();

    expect(find.text('Nguyễn Văn A'), findsOneWidget);
  });

  testWidgets('1280: select opens as a dialog over the contacts table', (tester) async {
    setTestSize(tester, const Size(1280, 800));
    final repo = _SelectFlowRepo();
    await tester.pumpWidget(buildApp(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thêm người liên hệ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chọn từ cá nhân có sẵn'));
    await tester.pumpAndSettle();

    expect(find.byType(PartnerContactSelectDialog), findsOneWidget);
    expect(find.text('Chọn từ cá nhân'), findsOneWidget);
    expect(find.text('Công ty ABC'), findsWidgets);
  });

  testWidgets('1280: Chọn (2) returns two ids; Esc returns null', (tester) async {
    setTestSize(tester, const Size(1280, 800));
    final repo = _SelectFlowRepo();
    await tester.pumpWidget(buildApp(repo));
    await tester.pumpAndSettle();

    // Test Esc returns null (nothing added)
    await tester.tap(find.text('Thêm người liên hệ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chọn từ cá nhân có sẵn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nguyễn Văn A'));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byType(PartnerContactSelectDialog), findsNothing);
    expect(repo.addedIds, isEmpty);

    // Select 2 and submit
    await tester.tap(find.text('Thêm người liên hệ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chọn từ cá nhân có sẵn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nguyễn Văn A'));
    await tester.tap(find.text('Phạm Thị D'));
    await tester.pumpAndSettle();
    expect(find.text('Chọn (2)'), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_contact_select_submit')));
    await tester.pumpAndSettle();

    expect(repo.addedIds, ['p-person-1', 'p-person-2']);
    expect(find.byType(PartnerContactSelectDialog), findsNothing);
  });

  testWidgets('1280: deep link to /contacts/select still renders the page', (tester) async {
    setTestSize(tester, const Size(1280, 800));
    final repo = _SelectFlowRepo();
    await tester.pumpWidget(
      buildApp(
        repo,
        initialLocation: '/partner/p-org-1/contacts/select',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PartnerContactSelectPage), findsOneWidget);
    expect(find.textContaining('Thêm vào'), findsNothing);
    expect(find.text('Nguyễn Văn A'), findsOneWidget);
  });

  testWidgets('dialog and page hide already linked people', (tester) async {
    setTestSize(tester, const Size(1280, 800));
    final repo = _SelectFlowRepo();
    await tester.pumpWidget(buildApp(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thêm người liên hệ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chọn từ cá nhân có sẵn'));
    await tester.pumpAndSettle();

    // p-contact-1 (Trần Thị B) is already linked in detailOrganizationWithContacts
    expect(find.text('Nguyễn Văn A'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(PartnerContactSelectDialog),
        matching: find.text('Trần Thị B'),
      ),
      findsNothing,
    );
  });
}
