import 'package:erp/features/partner/presentation/pages/partner_create_page.dart';
import 'package:erp/features/partner/presentation/pages/partner_detail_page.dart';
import 'package:erp/features/partner/logic/partner_permissions.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/session/session_controller.dart';
import '../../../../core/session/fake_session_repository.dart';
import 'package:erp/core/session/session_store.dart';
import 'package:erp/core/session/models/session_principal.dart';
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
    String initialLocation = '/partner/p-1',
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
          path: '/partner/:partnerId/edit',
          builder: (context, state) {
            final partnerId = state.pathParameters['partnerId']!;
            return PartnerCreatePage.edit(
              partnerId: partnerId,
              repository: partnerModule,
              onUpdated: (_) {
                if (context.mounted) context.pop(true);
              },
              onOpenExisting: (_) {},
            );
          },
        ),
        GoRoute(
          path: '/partner/:partnerId',
          builder: (context, state) {
            final partnerId = state.pathParameters['partnerId']!;
            return PartnerDetailPage(
              partnerId: partnerId,
              repository: partnerModule,
            );
          },
        ),
      ],
    );

    return MaterialApp.router(routerConfig: router);
  }

  testWidgets(
    'e2e_e01_u03_fr01_01: detail opens edit, saves person update, returns',
    (tester) async {
      await tester.pumpWidget(
        buildRouter(
          partnerModule: FakePartnerRepository(
            scenario: FakePartnerScenario.detailPersonActive,
          ),
          permissions: const [
            PartnerPermissions.view,
            PartnerPermissions.detailView,
            PartnerPermissions.update,
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wgt_e01_u04_fr01_01')), findsOneWidget);
      expect(find.text('Chỉnh sửa'), findsOneWidget);

      await tester.tap(find.text('Chỉnh sửa'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wgt_e01_u03_fr01_01')), findsOneWidget);
      expect(find.text('Chỉnh sửa cá nhân'), findsOneWidget);
      expect(find.text('Lưu thay đổi'), findsOneWidget);
      expect(find.textContaining('Người liên hệ chính'), findsNothing);

      // Save stays disabled until the form is dirty.
      expect(
        tester.widget<VButton>(find.byKey(const Key('btn_save_view'))).onPressed,
        isNull,
      );

      await tester.ensureVisible(find.byKey(const Key('input_full_name')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('input_full_name')),
        'Trần Thị Hoa',
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<VButton>(find.byKey(const Key('btn_save_view'))).onPressed,
        isNotNull,
      );

      await tester.tap(find.byKey(const Key('btn_save_view')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wgt_e01_u04_fr01_01')), findsOneWidget);
      expect(find.byKey(const Key('wgt_e01_u03_fr01_01')), findsNothing);
      expect(find.text('Đã cập nhật hồ sơ KH & NCC'), findsOneWidget);
    },
  );

  testWidgets(
    'e2e_e01_u03_fr01_01: organization edit form opens from detail',
    (tester) async {
      await tester.pumpWidget(
        buildRouter(
          partnerModule: FakePartnerRepository(
            scenario: FakePartnerScenario.detailOrganizationWithContacts,
          ),
          permissions: const [
            PartnerPermissions.view,
            PartnerPermissions.detailView,
            PartnerPermissions.update,
          ],
          initialLocation: '/partner/p-org-1',
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Chỉnh sửa'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wgt_e01_u03_fr01_01')), findsOneWidget);
      expect(find.text('Chỉnh sửa tổ chức'), findsOneWidget);
      expect(find.text('Lưu thay đổi'), findsOneWidget);
      expect(find.textContaining('Người liên hệ chính'), findsNothing);

      await tester.ensureVisible(find.byKey(const Key('input_organization_name')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('input_organization_name')), findsOneWidget);
    },
  );

  testWidgets(
    'e2e_e01_u03_fr01_01: edit action disabled without update available',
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
      expect(find.text('Chỉnh sửa'), findsNothing);
    },
  );
}
