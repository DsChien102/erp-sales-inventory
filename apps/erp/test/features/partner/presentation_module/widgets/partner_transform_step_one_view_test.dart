import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/presentation.dart';

void main() {
  final partner = PartnerDetailDto(
    partnerId: 'p-person-1',
    partnerType: PartnerType.person,
    status: PartnerStatus.active,
    displayName: 'Nguyễn Văn An',
    roles: const [PartnerRoleType.customer],
    availableActions: const [PartnerAvailableAction.transform],
    expectedVersion: 1,
    personProfile: const PersonProfileDto(
      fullName: 'Nguyễn Văn An',
      phone: '0901 234 567',
    ),
  );

  Widget buildSubject({
    ValueChanged<OrganizationProfileInput>? onContinue,
    VoidCallback? onCancel,
    OrganizationProfileInput? initialValue,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: PartnerTransformStepOneView(
          partner: partner,
          onCancel: onCancel ?? () {},
          onContinue: onContinue ?? (_) {},
          initialValue: initialValue,
        ),
      ),
    );
  }

  testWidgets('wgt_e01_u06_fr02_01 renders fields and current person', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());

    expect(find.text('Thông tin tổ chức (mới)'), findsOneWidget);
    expect(find.textContaining('Thông tin tổ chức'), findsWidgets);
    expect(find.textContaining('Bước 1/3'), findsOneWidget);
    expect(find.text('Loại tổ chức'), findsOneWidget);
    expect(find.text('Chọn loại tổ chức'), findsOneWidget);
    expect(find.text('Nguyễn Văn An'), findsOneWidget);
    expect(find.text('0901 234 567'), findsOneWidget);
    expect(
      find.text('Cá nhân hiện tại sẽ được lưu làm người liên hệ chính'),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('transform_organization_name')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('transform_phone')), findsOneWidget);
    expect(find.byKey(const Key('transform_email')), findsOneWidget);
    expect(find.byKey(const Key('transform_tax_code')), findsOneWidget);
  });

  testWidgets('wgt_e01_u06_fr03_01 enables continue after required fields', (
    tester,
  ) async {
    OrganizationProfileInput? submitted;
    await tester.pumpWidget(
      buildSubject(onContinue: (value) => submitted = value),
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
    await tester.pump();

    expect(
      tester.widget<VButton>(find.byKey(const Key('transform_continue'))).onPressed,
      isNotNull,
    );
    await tester.ensureVisible(find.byKey(const Key('transform_continue')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('transform_continue')));

    expect(submitted?.organizationType, OrganizationType.company);
    expect(submitted?.organizationName, 'Công ty TNHH An Phát');
    expect(submitted?.phone, '02838225511');
  });

  testWidgets('transform validates phone, email, and tax code', (tester) async {
    await tester.pumpWidget(buildSubject());

    await tester.tap(find.byKey(const Key('transform_organization_type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Công ty').last);
    await tester.enterText(
      find.byKey(const Key('transform_organization_name')),
      'Công ty An Phát',
    );
    await tester.enterText(
      find.byKey(const Key('transform_phone')),
      '02838225511abc',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('transform_email')),
        matching: find.byType(EditableText),
      ),
      'not-an-email',
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Email không hợp lệ'), findsNothing);
    await tester.enterText(
      find.byKey(const Key('transform_tax_code')),
      '01A0 12-34.56',
    );
    await tester.ensureVisible(find.byKey(const Key('transform_continue')));
    await tester.tap(find.byKey(const Key('transform_continue')));
    await tester.pump();

    expect(find.text('Email không hợp lệ'), findsOneWidget);
    expect(find.text('MST phải có 10 số, 12 số hoặc dạng 10-3 số'), findsOneWidget);
  });

  testWidgets(
    'wgt_e01_u06_fr05_01 shows blocking banner and field errors on invalid continue',
    (tester) async {
      var submitCount = 0;
      await tester.pumpWidget(
        buildSubject(onContinue: (_) => submitCount++),
      );

      await tester.ensureVisible(find.byKey(const Key('transform_continue')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('transform_continue')));
      await tester.pump();

      expect(find.byKey(const Key('transform_blocking_banner')), findsOneWidget);
      expect(
        find.text(
          'Không thể chuyển đổi khi thiếu thông tin bắt buộc hoặc dữ liệu bị trùng.',
        ),
        findsOneWidget,
      );
      expect(find.text('Vui lòng chọn loại tổ chức'), findsOneWidget);
      expect(find.text('Vui lòng nhập tên tổ chức'), findsOneWidget);
      expect(find.text('Vui lòng nhập số điện thoại'), findsOneWidget);
      expect(
        tester.widget<VButton>(find.byKey(const Key('transform_continue'))).onPressed,
        isNull,
      );
      expect(submitCount, 0);
    },
  );

  testWidgets('wgt_e01_u06_fr06_01 cancel leaves without submitting', (
    tester,
  ) async {
    var cancelled = false;
    var submitCount = 0;
    await tester.pumpWidget(
      buildSubject(
        onCancel: () => cancelled = true,
        onContinue: (_) => submitCount++,
      ),
    );

    await tester.ensureVisible(find.byKey(const Key('transform_cancel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('transform_cancel')));

    expect(cancelled, isTrue);
    expect(submitCount, 0);
  });

  testWidgets('transform fields use separate labels and compact controls', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());

    final nameField = find.descendant(
      of: find.byKey(const Key('transform_organization_name')),
      matching: find.byType(VTextField),
    );
    final phoneField = find.descendant(
      of: find.byKey(const Key('transform_phone')),
      matching: find.byType(VPhoneField),
    );

    expect(
      tester
          .widgetList<TextField>(
            find.descendant(
              of: nameField,
              matching: find.byType(TextField),
            ),
          )
          .first
          .decoration
          ?.label,
      isNull,
    );
    expect(tester.getSize(nameField).height, VTextField.controlHeight);
    expect(tester.getSize(nameField).width, tester.getSize(phoneField).width);
    expect(
      find.byKey(const Key('transform_organization_name_label')),
      findsOneWidget,
    );
  });

  testWidgets('stepper has connectors and actions follow the contact card', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(buildSubject());

    expect(find.byKey(const Key('transform_step_bar_1')), findsOneWidget);
    expect(find.byKey(const Key('transform_step_bar_2')), findsOneWidget);
    expect(find.byKey(const Key('transform_step_bar_3')), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byKey(const Key('transform_cancel')),
        matching: find.byType(SafeArea),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: find.byKey(const Key('transform_continue')),
        matching: find.byType(SafeArea),
      ),
      findsOneWidget,
    );
    expect(find.text('Nguyễn Văn An'), findsOneWidget);
    expect(find.byKey(const Key('transform_cancel')), findsOneWidget);
    expect(find.byKey(const Key('transform_continue')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('390: three progress bars and Bước 1/3 label, no handle-like bar', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(buildSubject());

    expect(find.byKey(const Key('transform_step_bar_1')), findsOneWidget);
    expect(find.byKey(const Key('transform_step_bar_2')), findsOneWidget);
    expect(find.byKey(const Key('transform_step_bar_3')), findsOneWidget);
    expect(find.textContaining('Bước 1/3'), findsOneWidget);
    final handleLike = find.byElementPredicate(
      (el) => el.widget is Container && el.size == const Size(96, 4),
    );
    expect(handleLike, findsNothing);
  });

  testWidgets('1280: stepper keeps transform_step_connector_1/2', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(buildSubject());

    expect(find.byKey(const Key('transform_step_connector_1')), findsOneWidget);
    expect(find.byKey(const Key('transform_step_connector_2')), findsOneWidget);
  });

  testWidgets('390: fields use standard labels; footer lists missing items', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(buildSubject());

    expect(
      find.text('Cần có để tiếp tục: loại tổ chức, tên tổ chức, SĐT tổ chức'),
      findsOneWidget,
    );
    expect(find.byType(VFieldLabel), findsWidgets);
  });

  testWidgets('1280: horizontal stepper, two-column grid, side summary with Tiếp', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(buildSubject());

    expect(find.text('Cần có để tiếp tục'), findsOneWidget);
    expect(find.text('Thông tin tổ chức'), findsOneWidget);
    expect(find.text('Xem trước'), findsOneWidget);
    expect(find.text('Xác nhận'), findsOneWidget);
    expect(find.byKey(const Key('transform_continue')), findsOneWidget);
  });

  testWidgets('320 at text scale 2.0 does not overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(2.0),
        ),
        child: buildSubject(),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('restores organization draft when returning from preview', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildSubject(
        initialValue: const OrganizationProfileInput(
          organizationType: OrganizationType.businessHousehold,
          organizationName: 'Hộ kinh doanh An Phát',
          phone: '0909 111 222',
        ),
      ),
    );

    expect(find.text('Hộ kinh doanh'), findsOneWidget);
    expect(find.text('Hộ kinh doanh An Phát'), findsOneWidget);
    expect(find.text('0909 111 222'), findsOneWidget);
  });

  testWidgets('G8 (KI-13): step one cancel button is labelled "Huỷ"', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const Key('transform_cancel')),
        matching: find.text('Huỷ'),
      ),
      findsOneWidget,
    );
    expect(find.text('Bỏ qua'), findsNothing);
  });
}
