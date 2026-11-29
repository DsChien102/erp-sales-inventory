import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/presentation.dart';
import 'package:erp/features/partner/presentation/pages/partner_transform_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fake_partner_repository.dart';

void main() {
  final partner = PartnerDetailDto(
    partnerId: 'p-person-1',
    partnerType: PartnerType.person,
    status: PartnerStatus.active,
    displayName: 'Nguyễn Văn An',
    roles: const [PartnerRoleType.customer],
    availableActions: const [PartnerAvailableAction.transform],
    expectedVersion: 2,
    personProfile: const PersonProfileDto(
      fullName: 'Nguyễn Văn An',
      phone: '0901 234 567',
    ),
  );
  const organization = OrganizationProfileInput(
    organizationType: OrganizationType.company,
    organizationName: 'Công ty TNHH An Phát',
    shortName: 'An Phát',
    phone: '028 3822 5511',
    email: 'info@anphat.vn',
  );

  testWidgets('wgt_e01_u06_fr04_01 renders before and after from state', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PartnerTransformPreviewView(
            partner: partner,
            organization: organization,
            onBack: () {},
            onContinue: () {},
          ),
        ),
      ),
    );

    expect(find.textContaining('Xem trước'), findsOneWidget);
    expect(find.text('Trước khi chuyển'), findsOneWidget);
    expect(find.text('Sau khi chuyển'), findsOneWidget);
    expect(find.text('Nguyễn Văn An'), findsNWidgets(2));
    expect(find.text('Công ty TNHH An Phát'), findsOneWidget);
    expect(find.text('028 3822 5511'), findsOneWidget);
    expect(
      find.text('Người liên hệ chính (từ hồ sơ cá nhân)'),
      findsOneWidget,
    );
    expect(
      find.text('Lịch sử giao dịch và dữ liệu liên quan sẽ được giữ nguyên.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('transform_preview_back')), findsOneWidget);
    expect(
      find.byKey(const Key('transform_preview_continue')),
      findsOneWidget,
    );
    await tester.ensureVisible(
      find.byKey(const Key('transform_preview_continue')),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('wgt_e01_u06_fr04_02 emits preview actions', (tester) async {
    var backCount = 0;
    var continueCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PartnerTransformPreviewView(
            partner: partner,
            organization: organization,
            onBack: () => backCount++,
            onContinue: () => continueCount++,
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.byKey(const Key('transform_preview_back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('transform_preview_back')));
    await tester.tap(find.byKey(const Key('transform_preview_continue')));

    expect(backCount, 1);
    expect(continueCount, 1);
  });

  testWidgets('shows server error banner on preview', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PartnerTransformPreviewView(
            partner: partner,
            organization: organization,
            errorMessage: PartnerTransformCubit.duplicateUserMessage,
            onBack: () {},
            onContinue: () {},
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('transform_blocking_banner')), findsOneWidget);
    expect(find.text(PartnerTransformCubit.duplicateUserMessage), findsOneWidget);
    expect(find.textContaining('Xem trước'), findsOneWidget);
  });

  testWidgets('1280: step 2 before → after and change list', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PartnerTransformPreviewView(
            partner: partner,
            organization: organization,
            onBack: () {},
            onContinue: () {},
          ),
        ),
      ),
    );

    expect(find.text('Sẽ thay đổi'), findsOneWidget);
    expect(find.text('Loại hồ sơ'), findsOneWidget);
    expect(find.textContaining('Cá nhân'), findsWidgets);
    expect(find.textContaining('Tổ chức'), findsWidgets);
    expect(find.text('Trước khi chuyển'), findsOneWidget);
    expect(find.text('Sau khi chuyển'), findsOneWidget);
  });

  testWidgets(
    'submitting dims the body without a dark overlay; Quay lại disabled; Đang chuyển… spins',
    (tester) async {
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final repo = _SlowTransformRepo();
        final router = GoRouter(
          initialLocation: '/transform',
          routes: [
            GoRoute(path: '/', builder: (_, _) => const SizedBox()),
            GoRoute(
              path: '/transform',
              builder: (_, _) => PartnerTransformPage(partner: partner, repository: repo),
            ),
          ],
        );
        await tester.pumpWidget(MaterialApp.router(routerConfig: router));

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
          '02838225511',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('transform_continue')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('transform_preview_continue')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('transform_confirmation_confirm')));
        await tester.pump();

        expect(find.text('Đang chuyển…'), findsOneWidget);
        final backBtn = tester.widget<VButton>(
          find.byKey(const Key('transform_preview_back')),
        );
        expect(backBtn.onPressed, isNull);
        final darkOverlay = find.byWidgetPredicate(
          (w) => w is ColoredBox && w.color == const Color(0xFF0E1116),
        );
        expect(darkOverlay, findsNothing);

        repo.completer.complete('p-person-1');
        await tester.pump();
      }
    },
  );

  testWidgets('server duplicate phone returns to step 1 with the field error', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final repo = FakePartnerRepository(
      scenario: FakePartnerScenario.transformDupWarning,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: PartnerTransformPage(partner: partner, repository: repo),
      ),
    );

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
      '02838225511',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('transform_continue')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('transform_preview_continue')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('transform_confirmation_confirm')));
    await tester.pumpAndSettle();

    expect(find.text(PartnerTransformCubit.duplicatePhoneMessage), findsOneWidget);
    expect(find.byKey(const Key('transform_blocking_banner')), findsNothing);
    final nextBtn = tester.widget<VButton>(
      find.byKey(const Key('transform_continue')),
    );
    expect(nextBtn.onPressed, isNotNull);
  });
}

class _SlowTransformRepo extends FakePartnerRepository {
  final completer = Completer<String>();

  @override
  Future<String> transformToOrganization({
    required String partnerId,
    required int expectedVersion,
    required OrganizationProfileInput organizationProfile,
    bool confirmDuplicate = false,
  }) => completer.future;
}
