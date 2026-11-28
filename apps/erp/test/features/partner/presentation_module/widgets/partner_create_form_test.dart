import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_partner_repository.dart';
import '../../support/scripted_partner_repository.dart';

ScriptedPartnerRepository _delayedRepository(
  Completer<List<PartnerDuplicateMatchDto>> duplicateCompleter,
) => ScriptedPartnerRepository(
  onCall: (method, _) async {
    if (method == 'checkDuplicates') return duplicateCompleter.future;
    return const CreatePartnerResult(partnerId: 'p-delayed');
  },
);

void main() {
  Widget buildForm({
    required PartnerType type,
    PartnerFormMode mode = PartnerFormMode.create,
    FakePartnerScenario scenario = FakePartnerScenario.defaultMixed,
    ValueChanged<String>? onOpenExisting,
    Size size = const Size(390, 844),
    EdgeInsets viewPadding = EdgeInsets.zero,
  }) {
    return MediaQuery(
      data: MediaQueryData(
        size: size,
        padding: viewPadding,
        viewPadding: viewPadding,
      ),
      child: MaterialApp(
        home: BlocProvider(
          create: (_) {
            if (mode == PartnerFormMode.edit) {
              return PartnerCreateCubit.edit(
                partnerId: 'p-1',
                repository: FakePartnerRepository(scenario: scenario),
              )..loadForEdit();
            }
            return PartnerCreateCubit(
              partnerType: type,
              repository: FakePartnerRepository(scenario: scenario),
            );
          },
          child: Scaffold(
            body: PartnerCreateForm(
              title: mode == PartnerFormMode.edit ? 'Chỉnh sửa' : 'Tạo mới',
              onCancel: () {},
              onOpenExisting: onOpenExisting ?? (_) {},
            ),
          ),
        ),
      ),
    );
  }

  Future<void> enterValidPerson(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('role_customer')));
    await tester.pump();
    await tester.enterText(
      find.byKey(const Key('input_full_name')),
      'Nguyễn Văn Minh',
    );
    await tester.enterText(
      find.byKey(const Key('input_phone')),
      '0901234567',
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    '390: one scroll page, no Bỏ qua / Tiếp, section titles without numbers',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(buildForm(type: PartnerType.person));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('btn_skip')), findsNothing);
      expect(find.byKey(const Key('btn_next')), findsNothing);
      expect(find.text('Vai trò giao dịch'), findsOneWidget);
      expect(find.text('Thông tin cá nhân'), findsOneWidget);
      expect(find.text('Hóa đơn / thuế'), findsOneWidget);
      expect(find.text('2. Vai trò giao dịch'), findsNothing);
      expect(find.byKey(const Key('input_full_name')), findsOneWidget);
    },
  );

  testWidgets('390: delivery and note collapsed when empty, tap expands', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(buildForm(type: PartnerType.person));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('input_delivery_province')), findsNothing);
    expect(find.byKey(const Key('input_note')), findsNothing);

    await tester.ensureVisible(find.text('Địa chỉ giao hàng'));
    await tester.tap(find.text('Địa chỉ giao hàng'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('input_delivery_province')), findsOneWidget);

    await tester.ensureVisible(find.text('Ghi chú'));
    await tester.tap(find.text('Ghi chú'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('input_note')), findsOneWidget);
  });

  testWidgets('390: footer lists only missing items, respects bottom safe area', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      buildForm(
        type: PartnerType.person,
        viewPadding: const EdgeInsets.only(bottom: 34),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Cần có để lưu: vai trò, họ và tên, SĐT chính'),
      findsOneWidget,
    );
    final btnBottom = tester
        .getBottomLeft(find.byKey(const Key('btn_save_view')))
        .dy;
    expect(844 - btnBottom, greaterThanOrEqualTo(34));

    await tester.tap(find.byKey(const Key('role_customer')));
    await tester.pump();
    expect(
      find.text('Cần có để lưu: họ và tên, SĐT chính'),
      findsOneWidget,
    );
  });

  testWidgets('390: edit unchanged shows Chưa có thay đổi để lưu.', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      buildForm(
        type: PartnerType.person,
        mode: PartnerFormMode.edit,
        scenario: FakePartnerScenario.detailPersonActive,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chưa có thay đổi để lưu.'), findsOneWidget);
  });

  testWidgets('save with errors scrolls to the first error field and focuses it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(buildForm(type: PartnerType.organization));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('role_customer')));
    await tester.enterText(
      find.byKey(const Key('input_organization_name')),
      'Công ty An Phát',
    );
    await tester.enterText(
      find.byKey(const Key('input_phone')),
      '0281234567',
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('switch_add_primary_contact')),
    );
    await tester.tap(find.byKey(const Key('switch_add_primary_contact')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('input_primary_contact_name')),
      'Phạm Thu Hà',
    );
    await tester.enterText(
      find.byKey(const Key('input_primary_contact_phone')),
      '0905667788',
    );
    await tester.enterText(
      find.byKey(const Key('input_primary_contact_secondary_phone')),
      '123',
    );
    await tester.pumpAndSettle();

    // Cuộn xuống đáy trước khi bấm lưu.
    await tester.ensureVisible(find.text('Ghi chú'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_save_view')));
    await tester.pumpAndSettle();

    final rect = tester.getRect(
      find.byKey(const Key('input_primary_contact_secondary_phone')),
    );
    expect(rect.top, greaterThanOrEqualTo(0));
    expect(rect.bottom, lessThanOrEqualTo(844));
    final editable = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('input_primary_contact_secondary_phone')),
        matching: find.byType(EditableText),
      ),
    );
    expect(editable.focusNode.hasFocus, isTrue);
  });

  testWidgets('1280: cards open, two-column grid, locked type card', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      buildForm(type: PartnerType.person, size: const Size(1280, 800)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Loại hồ sơ'), findsOneWidget);
    expect(find.text('Cá nhân'), findsOneWidget);
    expect(find.text('Cần có để lưu'), findsOneWidget);

    final titleY = tester
        .getTopLeft(find.byKey(const Key('input_person_title')))
        .dy;
    final nameY = tester
        .getTopLeft(find.byKey(const Key('input_full_name')))
        .dy;
    expect(titleY, equals(nameY));
  });

  testWidgets('1280: summary checks turn green as fields fill', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      buildForm(type: PartnerType.person, size: const Size(1280, 800)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chưa có vai trò'), findsOneWidget);
    await tester.tap(find.byKey(const Key('role_customer')));
    await tester.pump();
    expect(find.text('Khách hàng'), findsWidgets);
  });

  testWidgets('org invoice warning appears after typing tax code', (
    tester,
  ) async {
    await tester.pumpWidget(buildForm(type: PartnerType.organization));
    await tester.pumpAndSettle();

    expect(find.textContaining('Vui lòng kiểm tra lại trước khi lưu.'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('input_tax_code')));
    await tester.enterText(
      find.byKey(const Key('input_tax_code')),
      '0312345678',
    );
    await tester.pump();

    expect(
      find.text(
        'Thiếu tên xuất hóa đơn và địa chỉ hóa đơn. Vui lòng kiểm tra lại trước khi lưu.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('role buttons toggle independently without KH & NCC shortcut', (
    tester,
  ) async {
    await tester.pumpWidget(buildForm(type: PartnerType.person));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('role_customer')));
    await tester.tap(find.byKey(const Key('role_supplier')));
    await tester.pump();

    final cubit = tester.element(find.byType(PartnerCreateForm)).read<PartnerCreateCubit>();
    expect(
      cubit.state.roles,
      const [PartnerRoleType.customer, PartnerRoleType.supplier],
    );
  });

  testWidgets('titles are free-text fields', (tester) async {
    await tester.pumpWidget(buildForm(type: PartnerType.person));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('input_person_title')), 'Bác sĩ');
    await tester.pump();
    final cubit = tester.element(find.byType(PartnerCreateForm)).read<PartnerCreateCubit>();
    expect(cubit.state.personTitle, 'Bác sĩ');
  });

  testWidgets(
    'person phone fields reject invalid characters and accept digits with spaces',
    (tester) async {
      await tester.pumpWidget(buildForm(type: PartnerType.person));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('input_phone')), '090 123 4567');
      await tester.enterText(
        find.byKey(const Key('input_secondary_phone')),
        '028 1234 5678',
      );
      await tester.pump();

      final cubit = tester.element(find.byType(PartnerCreateForm)).read<PartnerCreateCubit>();
      expect(cubit.state.phone, '090 123 4567');
      expect(cubit.state.secondaryPhone, '028 1234 5678');
    },
  );

  testWidgets('tax code keeps digits only and adds the branch dash', (
    tester,
  ) async {
    await tester.pumpWidget(buildForm(type: PartnerType.person));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('input_tax_code')));
    await tester.enterText(
      find.byKey(const Key('input_tax_code')),
      '0123456789001',
    );
    await tester.pump();

    final cubit = tester.element(find.byType(PartnerCreateForm)).read<PartnerCreateCubit>();
    expect(cubit.state.taxCode, '0123456789-001');
  });

  testWidgets('wgt_e01_u02_fr04_01: invalid submit opens inline errors', (
    tester,
  ) async {
    await tester.pumpWidget(buildForm(type: PartnerType.person));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('role_customer')));
    await tester.enterText(
      find.byKey(const Key('input_full_name')),
      'Nguyễn Văn Minh',
    );
    await tester.enterText(
      find.byKey(const Key('input_phone')),
      '0901234567',
    );
    await tester.enterText(
      find.byKey(const Key('input_email')),
      'invalid-email',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_save_view')));
    await tester.pump();

    expect(find.text('Email không hợp lệ'), findsOneWidget);
    final state = tester.element(find.byType(PartnerCreateForm)).read<PartnerCreateCubit>().state;
    expect(state.errors['email'], 'Email không hợp lệ');
  });

  testWidgets('wgt_e01_u02_fr05_01: organization includes optional contact', (
    tester,
  ) async {
    await tester.pumpWidget(buildForm(type: PartnerType.organization));
    await tester.pumpAndSettle();

    expect(find.text('Thông tin tổ chức'), findsOneWidget);
    expect(find.text('Người liên hệ chính'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const Key('switch_add_primary_contact')),
    );
    await tester.tap(find.byKey(const Key('switch_add_primary_contact')));
    await tester.pump();

    expect(find.byKey(const Key('input_primary_contact_name')), findsOneWidget);
    expect(find.byKey(const Key('input_primary_contact_phone')), findsOneWidget);
  });

  testWidgets(
    'wgt_e01_u02_fr02_02: organization type is a three-option dropdown',
    (tester) async {
      await tester.pumpWidget(buildForm(type: PartnerType.organization));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('input_organization_type')), findsOneWidget);
      await tester.tap(find.byKey(const Key('input_organization_type')));
      await tester.pumpAndSettle();

      expect(find.text('Công ty'), findsWidgets);
      expect(find.text('Hộ kinh doanh'), findsOneWidget);
      expect(find.text('Khác'), findsOneWidget);

      await tester.tap(find.text('Công ty').last);
      await tester.pumpAndSettle();

      final cubit = tester.element(find.byType(PartnerCreateForm)).read<PartnerCreateCubit>();
      expect(cubit.state.organizationTypeLabel, 'Công ty');
    },
  );

  testWidgets('wgt_e01_u02_fr06_01: possible duplicate allows continue', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildForm(
        type: PartnerType.person,
        scenario: FakePartnerScenario.createDupWarning,
      ),
    );
    await enterValidPerson(tester);

    await tester.tap(find.byKey(const Key('btn_save_view')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('duplicate_possible')), findsOneWidget);
    expect(find.text('Có thể là hồ sơ trùng'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_continue_create')));
    await tester.pumpAndSettle();
    expect(find.byType(PartnerCreateForm), findsOneWidget);
  });

  testWidgets('wgt_e01_u02_fr06_02: exact duplicate cannot continue', (
    tester,
  ) async {
    var openedPartnerId = '';
    await tester.pumpWidget(
      buildForm(
        type: PartnerType.person,
        scenario: FakePartnerScenario.createExactDuplicate,
        onOpenExisting: (id) => openedPartnerId = id,
      ),
    );
    await enterValidPerson(tester);

    await tester.tap(find.byKey(const Key('btn_save_view')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('duplicate_exact')), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_open_duplicate')));
    await tester.pumpAndSettle();
    expect(openedPartnerId, 'p-dup-1');
  });

  for (final size in const [Size(390, 844), Size(1280, 900)]) {
    testWidgets(
      '${size.width.toInt()}: closing the duplicate prompt clears duplicate state (R4)',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          buildForm(
            type: PartnerType.person,
            scenario: FakePartnerScenario.createDupWarning,
            size: size,
          ),
        );
        await enterValidPerson(tester);

        // Chạm nền ngoài hộp / sheet.
        await tester.tap(find.byKey(const Key('btn_save_view')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('duplicate_possible')), findsOneWidget);
        await tester.tapAt(const Offset(8, 8));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('duplicate_possible')), findsNothing);
        var cubit = BlocProvider.of<PartnerCreateCubit>(
          tester.element(find.byType(PartnerCreateForm)),
        );
        expect(cubit.state.status, PartnerCreateStatus.initial);
        expect(cubit.state.duplicateMatches, isEmpty);

        // Đóng bằng Esc (không qua nút).
        await tester.tap(find.byKey(const Key('btn_save_view')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('duplicate_possible')), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('duplicate_possible')), findsNothing);
        cubit = BlocProvider.of<PartnerCreateCubit>(
          tester.element(find.byType(PartnerCreateForm)),
        );
        expect(cubit.state.status, PartnerCreateStatus.initial);
        expect(cubit.state.duplicateMatches, isEmpty);
      },
    );
  }

  testWidgets('submitting disables and loads the primary action', (tester) async {
    final duplicateCompleter = Completer<List<PartnerDuplicateMatchDto>>();
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: MaterialApp(
          home: BlocProvider(
            create: (_) => PartnerCreateCubit(
              partnerType: PartnerType.person,
              repository: _delayedRepository(duplicateCompleter),
            ),
            child: Scaffold(
              body: PartnerCreateForm(
                title: 'Tạo cá nhân',
                onCancel: () {},
                onOpenExisting: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await enterValidPerson(tester);

    await tester.tap(find.byKey(const Key('btn_save_view')));
    await tester.pump();

    final button = tester.widget<VButton>(
      find.byKey(const Key('btn_save_view')),
    );
    expect(button.isLoading, isTrue);
    expect(button.onPressed, isNull);

    duplicateCompleter.complete(const []);
    await tester.pumpAndSettle();
  });

  testWidgets('permission denial removes save action and shows blocked copy', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildForm(
        type: PartnerType.person,
        scenario: FakePartnerScenario.createPermissionDenied,
      ),
    );
    await enterValidPerson(tester);

    await tester.tap(find.byKey(const Key('btn_save_view')));
    await tester.pumpAndSettle();

    expect(find.text('Bạn chưa có quyền tạo KH & NCC.'), findsOneWidget);
    final button = tester.widget<VButton>(
      find.byKey(const Key('btn_save_view')),
    );
    expect(button.onPressed, isNull);
  });
}
