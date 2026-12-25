import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/core/router/session_refresh.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/core/session/session_state.dart';
import 'package:erp/features/dashboard/data/default_pair_repository.dart';
import 'package:erp/features/dashboard/data/home_repository.dart';
import 'package:erp/features/tenant_context/presentation/tenant_access_lost_listener.dart';
import 'package:erp/features/tenant_context/presentation/tenant_context_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/dashboard/presentation/fake_default_pair_repository.dart';
import '../../features/dashboard/support/fake_home_repository.dart';
import '../../features/iam/support/fake_iam_backend.dart';
import '../session/fake_session_repository.dart';

void main() {
  setUp(() async => getIt.reset());

  tearDown(() async => getIt.reset());

  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    testWidgets('${size.width.toInt()}: mở app khi bị tạm ngừng ra màn tạm ngừng, không lỗi', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = FakeSessionRepository(scenario: FakeIamScenario.tenantsSingle)
        ..suspendMembership('org-001');
      final session = SessionController(
        repository: repository,
        initialState: const SessionState(authStatus: AuthStatus.signedIn, userId: 'user-1'),
      );
      addTearDown(session.close);
      getIt
        ..registerSingleton<DefaultPairRepository>(FakeDefaultPairRepository())
        ..registerSingleton<HomeRepository>(FakeHomeRepository())
        ..registerSingleton<SessionController>(session);
      sessionRefresh.attach(session);

      appRouter.go('/');
      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: appRouter),
      );
      // Đi từng khung hình: lỗi chỉ xuất hiện khi khung cửa hàng đang chạy hiệu ứng đóng.
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 20));
        expect(tester.takeException(), isNull, reason: 'khung hình $i');
      }
      expect(find.text('Bạn đã bị tạm ngừng truy cập'), findsOneWidget);
    });
  }

  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    testWidgets('${size.width.toInt()}: còn tổ chức khác thì đóng màn cũ, về Trang chủ và báo', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = FakeSessionRepository();
      final session = SessionController(
        repository: repository,
        initialState: const SessionState(authStatus: AuthStatus.signedIn, userId: 'user-1'),
      );
      addTearDown(session.close);
      getIt
        ..registerSingleton<DefaultPairRepository>(FakeDefaultPairRepository())
        ..registerSingleton<HomeRepository>(FakeHomeRepository())
        ..registerSingleton<SessionController>(session);
      sessionRefresh.attach(session);

      appRouter.go('/');
      await tester.pumpWidget(
        MaterialApp.router(
          theme: VTheme.lightTheme,
          routerConfig: appRouter,
          builder: (_, child) => TenantAccessLostListener(
            session: session,
            router: appRouter,
            child: child!,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(session.state.current?.tenantId, 'org-001');

      // Đang ở màn khác, có hộp đang mở.
      appRouter.go('/more/settings');
      await tester.pumpAndSettle();
      showDialog<void>(
        context: appRouter.routerDelegate.navigatorKey.currentContext!,
        builder: (_) => const Text('HOP_CU'),
      );
      await tester.pumpAndSettle();

      repository.suspendMembership('org-001');
      await session.bootstrap();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('HOP_CU'), findsNothing);
      expect(appRouter.routerDelegate.currentConfiguration.uri.path, '/');
      expect(find.text('Bạn đã bị tạm ngừng ở "Thú y Minh Phát"'), findsOneWidget);
      expect(find.textContaining('tổ chức "Phòng khám Minh Tâm"'), findsOneWidget);

      await tester.tap(find.text('Đã hiểu'));
      await tester.pumpAndSettle();
      expect(find.text('Đã hiểu'), findsNothing);
      expect(session.state.accessLostNotice, isNull);
    });
  }

  testWidgets('mở "Chọn tổ chức" luôn tải lại danh sách', (tester) async {
    final repository = FakeSessionRepository();
    final session = SessionController(repository: repository);
    addTearDown(session.close);
    await session.bootstrap();
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: BlocProvider.value(
          value: session,
          child: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => openTenantContextSelector(context),
                child: const Text('MO'),
              ),
            ),
          ),
        ),
      ),
    );
    repository.suspendMembership('org-002');
    await tester.tap(find.text('MO'));
    await tester.pumpAndSettle();
    expect(find.text('Thú y Minh Phát'), findsOneWidget);
    expect(find.text('Phòng khám Minh Tâm'), findsNothing);
  });
}
