import 'package:erp/features/partner/presentation/pages/partner_create_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:c45_design_system/design_system.dart';
import '../../support/fake_partner_repository.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';

void main() {
  testWidgets('wgt_e01_u02_fr07_01: success shows toast and hands off id', (
    tester,
  ) async {
    var createdId = '';
    await tester.pumpWidget(
      MaterialApp(
        home: PartnerCreatePage(
          partnerType: PartnerType.person,
          repository: FakePartnerRepository(
            scenario: FakePartnerScenario.createPersonOk,
          ),
          onCreated: (id) => createdId = id,
          onOpenExisting: (_) {},
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('role_customer')));
    if (find.byKey(const Key('btn_next')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const Key('btn_next')));
    }
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('input_full_name')),
      'Nguyễn Văn Minh',
    );
    await tester.enterText(
      find.byKey(const Key('input_phone')),
      '0901234567',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_save_view')));
    await tester.pumpAndSettle();

    expect(createdId, 'p-new-1');
  });

  testWidgets('wgt_e01_u02_fr03_01: organization create success hands off id', (
    tester,
  ) async {
    var createdId = '';
    await tester.pumpWidget(
      MaterialApp(
        home: PartnerCreatePage(
          partnerType: PartnerType.organization,
          repository: FakePartnerRepository(
            scenario: FakePartnerScenario.createOrganizationOk,
          ),
          onCreated: (id) => createdId = id,
          onOpenExisting: (_) {},
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('role_supplier')));
    if (find.byKey(const Key('btn_next')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const Key('btn_next')));
    }
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('input_organization_name')),
      'Công ty TNHH An Phát',
    );
    await tester.enterText(
      find.byKey(const Key('input_phone')),
      '02812345678',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_save_view')));
    await tester.pumpAndSettle();

    expect(createdId, 'p-new-2');
  });

  testWidgets('wgt_e01_u03_fr01_01: edit success hands off updated id', (
    tester,
  ) async {
    var updatedId = '';
    await tester.pumpWidget(
      MaterialApp(
        home: PartnerCreatePage.edit(
          partnerId: 'p-1',
          repository: FakePartnerRepository(
            scenario: FakePartnerScenario.detailPersonActive,
          ),
          onUpdated: (id) => updatedId = id,
          onOpenExisting: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lưu thay đổi'), findsOneWidget);
    expect(find.textContaining('Người liên hệ chính'), findsNothing);
    expect(
      tester.widget<VButton>(find.byKey(const Key('btn_save_view'))).onPressed,
      isNull,
    );

    await tester.enterText(
      find.byKey(const Key('input_full_name')),
      'Nguyễn Văn B',
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<VButton>(find.byKey(const Key('btn_save_view'))).onPressed,
      isNotNull,
    );
    await tester.tap(find.byKey(const Key('btn_save_view')));
    await tester.pumpAndSettle();

    expect(updatedId, 'p-1');
  });

  testWidgets('dirty back opens leave confirmation', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => PartnerCreatePage(
              partnerType: PartnerType.person,
              repository: FakePartnerRepository(),
              onCreated: (_) {},
              onOpenExisting: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('role_customer')));
    await tester.pump();

    await tester.tap(find.byTooltip('Quay lại'));
    await tester.pumpAndSettle();

    expect(find.text('Rời khỏi màn hình?'), findsOneWidget);
    expect(find.text('Ở lại chỉnh sửa'), findsOneWidget);
    expect(find.text('Rời khỏi'), findsOneWidget);
  });

  testWidgets('T0: save disabled until role, name and phone', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PartnerCreatePage(
          partnerType: PartnerType.person,
          repository: FakePartnerRepository(
            scenario: FakePartnerScenario.createPersonOk,
          ),
          onCreated: (_) {},
          onOpenExisting: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<VButton>(find.byKey(const Key('btn_save_view'))).onPressed,
      isNull,
    );

    await tester.tap(find.byKey(const Key('role_customer')));
    await tester.pump();
    expect(
      tester.widget<VButton>(find.byKey(const Key('btn_save_view'))).onPressed,
      isNull,
    );

    if (find.byKey(const Key('input_full_name')).evaluate().isEmpty) {
      await tester.tap(find.byKey(const Key('btn_next')));
      await tester.pumpAndSettle();
    }
    await tester.enterText(
      find.byKey(const Key('input_full_name')),
      'Nguyễn Văn Minh',
    );
    await tester.pump();
    expect(
      tester.widget<VButton>(find.byKey(const Key('btn_save_view'))).onPressed,
      isNull,
    );

    await tester.enterText(
      find.byKey(const Key('input_phone')),
      '0901234567',
    );
    await tester.pump();
    expect(
      tester.widget<VButton>(find.byKey(const Key('btn_save_view'))).onPressed,
      isNotNull,
    );
  });

  testWidgets(
    'T0: possible duplicate → Tiếp tục tạo mới sends confirmDuplicate',
    (tester) async {
      var createdId = '';
      await tester.pumpWidget(
        MaterialApp(
          home: PartnerCreatePage(
            partnerType: PartnerType.person,
            repository: FakePartnerRepository(
              scenario: FakePartnerScenario.createDupWarning,
            ),
            onCreated: (id) => createdId = id,
            onOpenExisting: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('role_customer')));
      if (find.byKey(const Key('input_full_name')).evaluate().isEmpty) {
        await tester.tap(find.byKey(const Key('btn_next')));
        await tester.pumpAndSettle();
      }
      await tester.enterText(
        find.byKey(const Key('input_full_name')),
        'Nguyễn Văn Trùng',
      );
      await tester.enterText(
        find.byKey(const Key('input_phone')),
        '0901234567',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn_save_view')));
      await tester.pumpAndSettle();

      expect(find.text('Có thể là hồ sơ trùng'), findsOneWidget);
      await tester.tap(find.text('Tiếp tục tạo mới'));
      await tester.pumpAndSettle();

      expect(createdId, 'p-new-dup');
    },
  );

  testWidgets('T0: edit without change keeps save disabled', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PartnerCreatePage.edit(
          partnerId: 'p-1',
          repository: FakePartnerRepository(
            scenario: FakePartnerScenario.detailPersonActive,
          ),
          onUpdated: (_) {},
          onOpenExisting: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<VButton>(find.byKey(const Key('btn_save_view'))).onPressed,
      isNull,
    );
  });

  testWidgets('T0: leaving with changes asks, without changes pops', (
    tester,
  ) async {
    var poppedClean = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                TextButton(
                  onPressed: () async {
                    await Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => PartnerCreatePage(
                          partnerType: PartnerType.person,
                          repository: FakePartnerRepository(),
                          onCreated: (_) {},
                          onOpenExisting: (_) {},
                        ),
                      ),
                    );
                    poppedClean = true;
                  },
                  child: const Text('open'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(poppedClean, isTrue);
    expect(find.text('Rời khỏi màn hình?'), findsNothing);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('role_customer')));
    await tester.pump();
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(find.text('Rời khỏi màn hình?'), findsOneWidget);
  });

  testWidgets(
    'edit title while loading follows partnerType, falls back to KH & NCC',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: PartnerCreatePage.edit(
            partnerId: 'p-org',
            partnerType: PartnerType.organization,
            repository: FakePartnerRepository(
              scenario: FakePartnerScenario.detailOrganizationWithContacts,
            ),
            onUpdated: (_) {},
            onOpenExisting: (_) {},
          ),
        ),
      );
      expect(find.text('Chỉnh sửa tổ chức'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Chỉnh sửa tổ chức'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: PartnerCreatePage.edit(
            key: const ValueKey('edit-no-type'),
            partnerId: 'p-org',
            repository: FakePartnerRepository(
              scenario: FakePartnerScenario.detailOrganizationWithContacts,
            ),
            onUpdated: (_) {},
            onOpenExisting: (_) {},
          ),
        ),
      );
      expect(find.text('Chỉnh sửa KH & NCC'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Chỉnh sửa tổ chức'), findsOneWidget);
    },
  );

  testWidgets('1280: crumb asks to leave once when dirty', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: PartnerCreatePage(
          partnerType: PartnerType.person,
          repository: FakePartnerRepository(),
          onCreated: (_) {},
          onOpenExisting: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('role_customer')));
    await tester.pump();

    await tester.tap(find.text('KH & NCC'));
    await tester.tap(find.text('KH & NCC'));
    await tester.pumpAndSettle();

    expect(find.text('Rời khỏi màn hình?'), findsOneWidget);
  });

  testWidgets(
    '1280: opened directly (nothing to pop) — crumb and Rời khỏi call onExit (R2)',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      var exits = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: PartnerCreatePage(
            partnerType: PartnerType.person,
            repository: FakePartnerRepository(),
            onCreated: (_) {},
            onOpenExisting: (_) {},
            onExit: () => exits++,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Chưa nhập: đi luôn.
      await tester.tap(find.text('KH & NCC'));
      await tester.pumpAndSettle();
      expect(exits, 1);

      // Đã nhập: hỏi, "Rời khỏi" → onExit.
      await tester.tap(find.byKey(const Key('role_customer')));
      await tester.pump();
      await tester.tap(find.text('KH & NCC'));
      await tester.pumpAndSettle();
      expect(find.text('Rời khỏi màn hình?'), findsOneWidget);
      await tester.tap(find.text('Rời khỏi'));
      await tester.pumpAndSettle();
      expect(exits, 2);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('1280: leave dialog Rời khỏi pops the page; Ở lại keeps', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    var popped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                await Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => PartnerCreatePage(
                      partnerType: PartnerType.person,
                      repository: FakePartnerRepository(),
                      onCreated: (_) {},
                      onOpenExisting: (_) {},
                    ),
                  ),
                );
                popped = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('role_customer')));
    await tester.pump();

    await tester.tap(find.text('KH & NCC'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ở lại chỉnh sửa'));
    await tester.pumpAndSettle();
    expect(popped, isFalse);
    expect(find.byKey(const Key('wgt_e01_u02_fr02_01')), findsOneWidget);

    await tester.tap(find.text('KH & NCC'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rời khỏi'));
    await tester.pumpAndSettle();
    expect(popped, isTrue);
  });
}
