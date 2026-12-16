import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/logic/einvoice_configuration_overview_cubit.dart';
import 'package:erp/features/einvoice/presentation/pages/einvoice_configuration_overview_page.dart';
import 'package:erp/features/einvoice/presentation/widgets/einvoice_configuration_overview_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_einvoice_configuration_repository.dart';
import '../../support/t8f1_samples.dart';

class _DisconnectedOverviewRepository extends FakeEInvoiceConfigurationRepository {
  _DisconnectedOverviewRepository()
      : super(scenario: FakeEInvoiceConfigurationScenario.connectionScreenDisconnected);

  var templateQueryCount = 0;

  @override
  Future<List<ProviderTemplateDto>> listTemplates({bool? invoiceWithCode, int? year}) {
    templateQueryCount += 1;
    throw StateError('template query must not run before provider is connected');
  }
}

void main() {
  Future<void> pumpOverview(
    WidgetTester tester, {
    required FakeEInvoiceConfigurationScenario scenario,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: BlocProvider(
          create: (_) => EInvoiceConfigurationOverviewCubit(
            repository: FakeEInvoiceConfigurationRepository(scenario: scenario),
          )..load(),
          child: const Scaffold(
            body: EInvoiceConfigurationOverviewView(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'wgt_e01_u04_fr09_01: D01 shows not-ready alert with no eyebrow and real automation policy',
    (tester) async {
      await pumpOverview(
        tester,
        scenario: FakeEInvoiceConfigurationScenario.configReadinessBlocked,
      );

      expect(find.byKey(const Key('wgt_e01_u04_fr09_01')), findsOneWidget);
      expect(find.byKey(const Key('btn_einvoice_complete')), findsOneWidget);
      expect(find.text('Cần hoàn tất'), findsNothing);
      expect(find.text('Chưa sẵn sàng phát hành'), findsOneWidget);
      expect(
        find.text(
          'Còn 2 điều kiện cần hoàn tất trước khi có thể phát hành hóa đơn điện tử.',
        ),
        findsOneWidget,
      );
      expect(find.text('Xem và hoàn tất'), findsOneWidget);
      expect(find.byType(VButton), findsNothing);
      expect(find.byType(VBanner), findsNothing);
      expect(find.text('Kết nối MISA'), findsOneWidget);
      expect(find.text('Chưa kết nối MISA meInvoice'), findsOneWidget);
      expect(find.text('Cấu hình phát hành'), findsOneWidget);
      expect(find.text('Chưa chọn mẫu hóa đơn mặc định'), findsOneWidget);
      expect(find.text('Tự động hóa'), findsOneWidget);
      expect(
        find.text('Phát hành thủ công · Gửi email thủ công'),
        findsOneWidget,
      );
    },
  );

  testWidgets('disconnected overview does not query provider templates', (tester) async {
    final repo = _DisconnectedOverviewRepository();
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: BlocProvider(
          create: (_) => EInvoiceConfigurationOverviewCubit(
            repository: repo,
          )..load(),
          child: const Scaffold(body: EInvoiceConfigurationOverviewView()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chưa kết nối MISA meInvoice'), findsOneWidget);
    expect(repo.templateQueryCount, 0);
  });

  testWidgets('disconnected issuance row ignores tap', (tester) async {
    var opened = false;
    final repo = _DisconnectedOverviewRepository();
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: BlocProvider(
          create: (_) => EInvoiceConfigurationOverviewCubit(
            repository: repo,
          )..load(),
          child: Scaffold(
            body: EInvoiceConfigurationOverviewView(
              onIssuanceTap: () => opened = true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('einvoice_nav_issuance')));
    await tester.pumpAndSettle();

    expect(opened, isFalse);
  });

  testWidgets(
    'wgt_e01_u04_fr09_02: D02 shows ready alert without chevron and configured nav copy',
    (tester) async {
      await pumpOverview(
        tester,
        scenario: FakeEInvoiceConfigurationScenario.configReadinessReady,
      );

      expect(find.byKey(const Key('wgt_e01_u04_fr09_02')), findsOneWidget);
      expect(find.byKey(const Key('btn_einvoice_complete')), findsNothing);
      expect(find.text('Cần hoàn tất'), findsNothing);
      expect(find.text('Xem và hoàn tất'), findsNothing);
      expect(find.text('Sẵn sàng phát hành'), findsOneWidget);
      expect(
        find.text(
          'Đã đủ điều kiện phát hành hóa đơn điện tử từ đơn hàng Hoàn tất.',
        ),
        findsOneWidget,
      );
      expect(find.text('MISA meInvoice · Đã kết nối'), findsOneWidget);
      expect(find.text('C22TAA · Có mã của cơ quan thuế'), findsOneWidget);
      expect(
        find.text('Phát hành thủ công · Gửi email thủ công'),
        findsOneWidget,
      );
    },
  );

  testWidgets('subtitle tones for check-required, reconnect-required, and template-unknown',
      (tester) async {
    // check-required -> warn
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: BlocProvider(
          create: (_) => EInvoiceConfigurationOverviewCubit(
            repository: T8F1FakeRepository(
              connectionScreen: t8ConnectionScreen(
                status: ProviderConnectionStatus.checkRequired,
              ),
              issuanceProfile: t8IssuanceProfile(
                templateId: t8Templates[0].templateId,
              ),
              readiness: t8ReadinessProviderNotConnected(),
            ),
          )..load(),
          child: const Scaffold(body: EInvoiceConfigurationOverviewView()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final colors = tester.element(find.byType(EInvoiceConfigurationOverviewView)).vColors;
    final checkText = tester.widget<Text>(find.text('MISA meInvoice · Chờ kết nối'));
    expect(checkText.style?.color, colors.warning);
    expect(find.text('Đã chọn mẫu · Chờ kết nối để kiểm tra'), findsOneWidget);

    // reconnect-required -> danger
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: BlocProvider(
          key: UniqueKey(),
          create: (_) => EInvoiceConfigurationOverviewCubit(
            repository: T8F1FakeRepository(
              connectionScreen: t8ConnectionScreen(
                status: ProviderConnectionStatus.reconnectRequired,
              ),
              issuanceProfile: t8IssuanceProfile(
                templateId: t8Templates[0].templateId,
              ),
              readiness: t8ReadinessProviderNotConnected(),
            ),
          )..load(),
          child: const Scaffold(body: EInvoiceConfigurationOverviewView()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final errText = tester.widget<Text>(find.text('MISA meInvoice · Lỗi kết nối'));
    expect(errText.style?.color, colors.danger);
    expect(find.text('Đã chọn mẫu · Kết nối lại để kiểm tra'), findsOneWidget);

    // template-unknown -> warn
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: BlocProvider(
          key: UniqueKey(),
          create: (_) => EInvoiceConfigurationOverviewCubit(
            repository: T8F1FakeRepository(
              connectionScreen: t8ConnectionScreen(
                status: ProviderConnectionStatus.connected,
              ),
              issuanceProfile: t8IssuanceProfile(templateId: t8UnknownTemplateId),
              readiness: t8ReadinessReady(),
            ),
          )..load(),
          child: const Scaffold(body: EInvoiceConfigurationOverviewView()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final missingText =
        tester.widget<Text>(find.text('Mẫu không còn trên MISA · Chọn lại'));
    expect(missingText.style?.color, colors.warning);
  });

  testWidgets('returning with message toasts and refreshes', (tester) async {
    final repo = T8F1FakeRepository(
      issuanceProfile: t8IssuanceProfile(templateId: t8Templates[0].templateId),
      readiness: t8ReadinessReady(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: EInvoiceConfigurationOverviewPage(
          repository: repo,
          onIssuanceTap: () async {
            repo.issuanceProfile = t8IssuanceProfile(
              templateId: t8Templates[2].templateId,
            );
            return 'Mẫu hóa đơn mặc định đã được cập nhật.';
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('einvoice_nav_issuance')));
    await tester.pumpAndSettle();

    expect(find.text('1C26TVE · Có mã của cơ quan thuế'), findsOneWidget);
    expect(find.text('Mẫu hóa đơn mặc định đã được cập nhật.'), findsOneWidget);
  });

  testWidgets(
    'wgt_e01_s01_01: overview maps permission denied to S01',
    (tester) async {
      await pumpOverview(
        tester,
        scenario: FakeEInvoiceConfigurationScenario.connectPermissionDenied,
      );

      expect(find.byKey(const Key('wgt_e01_s01_01')), findsOneWidget);
      expect(find.text('Không có quyền truy cập'), findsOneWidget);
      expect(find.text('Chưa sẵn sàng phát hành'), findsNothing);
    },
  );

  testWidgets(
    'wgt_e01_s02_01: overview maps load failure to S02',
    (tester) async {
      await pumpOverview(
        tester,
        scenario: FakeEInvoiceConfigurationScenario.configurationLoadFailure,
      );

      expect(find.byKey(const Key('wgt_e01_s02_01')), findsOneWidget);
      expect(find.text('Không thể tải dữ liệu'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
    },
  );
}
