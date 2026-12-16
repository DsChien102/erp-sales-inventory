import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/logic/default_issuance_configuration_cubit.dart';
import 'package:erp/features/einvoice/presentation/pages/default_issuance_configuration_page.dart';
import 'package:erp/features/einvoice/presentation/support/einvoice_datetime_copy.dart';
import 'package:erp/features/einvoice/presentation/widgets/default_issuance_configuration_view.dart';
import 'package:go_router/go_router.dart';

import '../../support/fake_einvoice_configuration_repository.dart';
import '../../support/t8f1_samples.dart';

class _RecordingDefaultIssuanceRepository extends FakeEInvoiceConfigurationRepository {
  _RecordingDefaultIssuanceRepository()
      : super(scenario: FakeEInvoiceConfigurationScenario.listTemplatesOk);

  String? lastTemplateId;
  String? lastSigningConfigId;
  int? lastExpectedProfileVersion;

  @override
  Future<IssuanceProfileDto> setDefaultConfiguration({
    required String templateId,
    required String signingConfigId,
    int? expectedProfileVersion,
  }) async {
    lastTemplateId = templateId;
    lastSigningConfigId = signingConfigId;
    lastExpectedProfileVersion = expectedProfileVersion;
    return super.setDefaultConfiguration(
      templateId: templateId,
      signingConfigId: signingConfigId,
      expectedProfileVersion: expectedProfileVersion,
    );
  }
}

class _NoConnectionRepo extends FakeEInvoiceConfigurationRepository {
  _NoConnectionRepo()
      : super(scenario: FakeEInvoiceConfigurationScenario.listTemplatesOk);

  @override
  Future<ProviderConnectionScreenDto> getConnectionScreen() async {
    throw Exception('boom');
  }
}

void main() {
  testWidgets('no synced line when connection read fails', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: BlocProvider(
          create: (_) => DefaultIssuanceConfigurationCubit(repository: _NoConnectionRepo())..load(),
          child: const Scaffold(body: DefaultIssuanceConfigurationView()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_e01_u02_fr04_01')), findsOneWidget);
    expect(find.textContaining('Đồng bộ gần nhất'), findsNothing);
  });

  Future<void> pumpIssuance(
    WidgetTester tester, {
    required FakeEInvoiceConfigurationScenario scenario,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: BlocProvider(
          create: (_) => DefaultIssuanceConfigurationCubit(
            repository: FakeEInvoiceConfigurationRepository(scenario: scenario),
          )..load(),
          child: const Scaffold(body: DefaultIssuanceConfigurationView()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'wgt_e01_u02_fr04_01: D05 shows template select and info without signing field',
    (tester) async {
      await pumpIssuance(
        tester,
        scenario: FakeEInvoiceConfigurationScenario.listTemplatesOk,
      );

      expect(find.byKey(const Key('wgt_e01_u02_fr04_01')), findsOneWidget);
      expect(
        find.text(
          'Chọn mẫu hóa đơn mặc định khi phát hành hóa đơn điện tử. Hình thức ký số theo mẫu đã chọn.',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('Mẫu hóa đơn', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.text(
          EInvoiceDateTimeCopy.syncedAt(
            FakeEInvoiceConfigurationFixtures.connectedScreen().connection.lastCheckedAt!,
          ),
        ),
        findsOneWidget,
      );
      expect(find.text('Thông tin mẫu'), findsOneWidget);
      expect(find.text('Ký hiệu'), findsOneWidget);
      expect(find.text('C22TAA'), findsWidgets);
      expect(find.text('Cấp mã'), findsOneWidget);
      expect(find.text('Có mã của cơ quan thuế'), findsOneWidget);
      expect(find.text('Loại hóa đơn'), findsOneWidget);
      expect(find.text('Hóa đơn GTGT'), findsOneWidget);
      expect(find.text('Hình thức ký số'), findsNothing);
      expect(find.text('Hủy'), findsOneWidget);
      expect(find.text('Lưu'), findsOneWidget);
    },
  );

  testWidgets(
    'D05 missing profile hides template info card until a template is selected',
    (tester) async {
      await pumpIssuance(
        tester,
        scenario: FakeEInvoiceConfigurationScenario.configReadinessBlocked,
      );

      expect(
        find.textContaining('Mẫu hóa đơn', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Ký hiệu'), findsNothing);
    },
  );

  testWidgets(
    'selecting template and tapping save dispatches SetDefaultIssuanceConfigurationCommand with expected payload and version',
    (tester) async {
      final repo = _RecordingDefaultIssuanceRepository();

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: BlocProvider(
            create: (_) => DefaultIssuanceConfigurationCubit(repository: repo)..load(),
            child: const Scaffold(body: DefaultIssuanceConfigurationView()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open select dropdown and choose second template
      await tester.tap(find.byKey(const Key('wgt_e01_u02_fr04_01')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('C26TAA').last);
      await tester.pumpAndSettle();

      // Tap Save
      await tester.tap(find.byKey(const Key('default_issuance_save')));
      await tester.pumpAndSettle();

      expect(
        repo.calls.where((c) => c == 'setDefaultConfiguration'),
        hasLength(1),
      );
      expect(repo.lastTemplateId, 'tpl-2');
      expect(repo.lastSigningConfigId, 'sign-hsm');
      expect(repo.lastExpectedProfileVersion, 1);
    },
  );

  testWidgets(
    'selecting an MTT template derives the no-sign configuration',
    (tester) async {
      final repo = _RecordingDefaultIssuanceRepository();

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: BlocProvider(
            create: (_) => DefaultIssuanceConfigurationCubit(repository: repo)..load(),
            child: const Scaffold(body: DefaultIssuanceConfigurationView()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('wgt_e01_u02_fr04_01')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2C25MYY').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('default_issuance_save')));
      await tester.pumpAndSettle();

      expect(
        repo.calls.where((c) => c == 'setDefaultConfiguration'),
        hasLength(1),
      );
      expect(repo.lastTemplateId, 'tpl-mtt');
      expect(repo.lastSigningConfigId, 'sign-nosign');
    },
  );

  testWidgets(
    'displays permission denied state when loading templates without manageConfiguration permission',
    (tester) async {
      await pumpIssuance(
        tester,
        scenario: FakeEInvoiceConfigurationScenario.listTemplatesPermissionDenied,
      );

      expect(find.byKey(const Key('wgt_e01_s01_01')), findsOneWidget);
    },
  );

  testWidgets('save disabled when unchanged', (tester) async {
    final repo = T8F1FakeRepository(
      issuanceProfile: t8IssuanceProfile(templateId: t8Templates[0].templateId),
      templates: t8Templates,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: DefaultIssuanceConfigurationPage(repository: repo),
      ),
    );
    await tester.pumpAndSettle();

    final btn = tester.widget<VButton>(find.byKey(const Key('default_issuance_save')));
    expect(btn.onPressed, isNull);
  });

  testWidgets('no templates banner disables save', (tester) async {
    final repo = T8F1FakeRepository(
      issuanceProfile: t8IssuanceProfile(templateId: null),
      templates: const [],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: DefaultIssuanceConfigurationPage(repository: repo),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chưa có mẫu hóa đơn'), findsOneWidget);
    expect(find.byKey(const Key('wgt_e01_u02_fr04_01')), findsNothing);
    final btn = tester.widget<VButton>(find.byKey(const Key('default_issuance_save')));
    expect(btn.onPressed, isNull);
  });

  testWidgets('saved pops with message and clean back leaves without confirm',
      (tester) async {
    final repo = T8F1FakeRepository(
      issuanceProfile: t8IssuanceProfile(templateId: t8Templates[0].templateId),
      templates: t8Templates,
    );
    Object? poppedResult;
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                poppedResult = await context.push('/issuance');
              },
              child: const Text('Go'),
            ),
          ),
        ),
        GoRoute(
          path: '/issuance',
          builder: (_, _) => DefaultIssuanceConfigurationPage(repository: repo),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('wgt_e01_u02_fr04_01')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('template_option_${t8Templates[2].templateId}')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('default_issuance_save')));
    await tester.pumpAndSettle();

    expect(poppedResult, 'Mẫu hóa đơn mặc định đã được cập nhật.');
    expect(find.text('Bỏ thay đổi?'), findsNothing);
  });

  testWidgets('back when dirty asks once', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = T8F1FakeRepository(
      issuanceProfile: t8IssuanceProfile(templateId: t8Templates[0].templateId),
      templates: t8Templates,
    );
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: ElevatedButton(
              onPressed: () => context.push('/issuance'),
              child: const Text('Go'),
            ),
          ),
        ),
        GoRoute(
          path: '/issuance',
          builder: (_, _) => DefaultIssuanceConfigurationPage(repository: repo),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('wgt_e01_u02_fr04_01')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('template_option_${t8Templates[2].templateId}')));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Quay lại'));
    await tester.pumpAndSettle();

    expect(find.text('Bỏ thay đổi?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_leave_keep')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_e01_u02_fr04_01')), findsOneWidget);

    await tester.tap(find.byTooltip('Quay lại'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_leave_discard')));
    await tester.pumpAndSettle();
    expect(find.text('Go'), findsOneWidget);
  });
}
