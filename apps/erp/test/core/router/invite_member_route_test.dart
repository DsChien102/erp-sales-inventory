import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/iam/iam_codes.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/core/session/session_store.dart';
import 'package:erp/features/dashboard/data/default_pair_repository.dart';
import 'package:erp/features/dashboard/data/home_repository.dart';
import 'package:erp/features/iam/data/invitation_repository.dart';
import 'package:erp/features/iam/data/member_repository.dart';
import 'package:erp/features/iam/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/auth/support/scripted_auth.dart';
import '../../features/dashboard/presentation/fake_default_pair_repository.dart';
import '../../features/dashboard/support/fake_home_repository.dart';
import '../../features/iam/support/fake_iam_backend.dart';

base class _OwnerStore extends SessionStore {
  @override
  bool hasPermission(String code) =>
      {IamPermissions.memberView, IamPermissions.memberInvite}.contains(code);

  @override
  bool get isOwner => true;

  @override
  String? get tenantId => 'tenant-test';
}

void main() {
  setUp(() async {
    await getIt.reset();
    final backend = FakeIamBackend(scenario: FakeIamScenario.usersSearchOk);
    final session = loginSession(store: _OwnerStore())..applySignedInUser('user-1');
    getIt
      ..registerSingleton<DefaultPairRepository>(FakeDefaultPairRepository())
      ..registerSingleton<HomeRepository>(FakeHomeRepository())
      ..registerSingleton<MemberRepository>(FakeMemberRepository(backend))
      ..registerSingleton<InvitationRepository>(FakeInvitationRepository(backend))
      ..registerSingleton<SessionController>(session);
  });

  tearDown(() async {
    appRouter.go('/');
    await getIt.reset();
  });

  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    testWidgets('${size.width.toInt()}: Người dùng → Mời → chi tiết lời mời không nhân đôi khung',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: appRouter),
      );
      appRouter.go('/more/users-and-roles');
      await tester.pumpAndSettle();
      appRouter.push('/more/users');
      await tester.pumpAndSettle();
      final invited = appRouter.push<bool>('/more/users/invite');
      await tester.pumpAndSettle();
      expect(find.byType(OrganizationInviteMemberPage), findsOneWidget);

      appRouter.push('/more/users/invitations/inv-1');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(OrganizationInvitationDetailPage), findsOneWidget);

      // Quay lại: chi tiết → form mời → danh sách, form trả kết quả cho danh sách.
      appRouter.pop();
      await tester.pumpAndSettle();
      appRouter.pop(true);
      await tester.pumpAndSettle();
      expect(await invited, isTrue);
      expect(find.byType(OrganizationUsersPage), findsOneWidget);
    });
  }
}
