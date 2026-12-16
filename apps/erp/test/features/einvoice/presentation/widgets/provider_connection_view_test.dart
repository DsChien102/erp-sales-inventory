import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/logic/provider_connection_copy.dart';
import 'package:erp/features/einvoice/logic/provider_connection_cubit.dart';
import 'package:erp/features/einvoice/presentation/pages/provider_connection_page.dart';
import 'package:erp/features/einvoice/presentation/support/configuration_state_copy.dart';
import 'package:erp/features/einvoice/presentation/support/einvoice_datetime_copy.dart';
import 'package:erp/features/einvoice/presentation/widgets/provider_connection_view.dart';

import '../../../../features/receivable/presentation/receivable_test_harness.dart'
    show loadInterFont;
import '../../support/fake_einvoice_configuration_repository.dart';
import '../../support/t8f1_samples.dart';

final class _SequencedConnectionRepository extends FakeEInvoiceConfigurationRepository {
  _SequencedConnectionRepository(this.screens);

  final List<Object?> screens;
  int queryCount = 0;

  @override
  Future<ProviderConnectionResultDto> connect({
    required String username,
    required String password,
    int? expectedConnectionVersion,
  }) async {
    calls.add('connect');
    return const ProviderConnectionResultDto(
      connectionId: 'connection-1',
      status: ProviderConnectionStatus.checkRequired,
    );
  }

  @override
  Future<ProviderConnectionScreenDto> getConnectionScreen() async {
    calls.add('getConnectionScreen');
    final item = screens[queryCount < screens.length ? queryCount : screens.length - 1];
    queryCount += 1;
    if (item is Exception) {
      throw item;
    }
    return item as ProviderConnectionScreenDto;
  }
}

ProviderConnectionScreenDto _screen(ProviderConnectionStatus status) {
  return ProviderConnectionScreenDto(
    legalProfile: const LegalProfileSummaryDto(
      legalName: 'Công ty An Phú',
      taxCode: '0101234567',
    ),
    connection: ProviderConnectionSummaryDto(
      connectionId: 'connection-1',
      status: status,
      maskedAccount: 'ke***@anphu.vn',
    ),
  );
}

void main() {
  setUpAll(loadInterFont);
  Future<void> pumpConnection(
    WidgetTester tester, {
    required FakeEInvoiceConfigurationScenario scenario,
    Duration pollInterval = const Duration(seconds: 2),
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: BlocProvider(
          create: (_) => ProviderConnectionCubit(
            repository: FakeEInvoiceConfigurationRepository(scenario: scenario),
            pollInterval: pollInterval,
          )..load(),
          child: const Scaffold(body: ProviderConnectionView()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets(
    'wgt_e01_u01_fr03_01: D04-A shows read-only seller info and credential form',
    (tester) async {
      await pumpConnection(
        tester,
        scenario: FakeEInvoiceConfigurationScenario.connectionScreenDisconnected,
      );

      expect(find.byKey(const Key('wgt_e01_u01_fr03_01')), findsOneWidget);
      expect(find.text('Thông tin kết nối'), findsOneWidget);
      expect(find.text('Nhà cung cấp'), findsOneWidget);
      expect(find.text('MISA meInvoice'), findsOneWidget);
      expect(find.text('Mã số thuế đơn vị phát hành'), findsOneWidget);
      expect(find.text('0101234567'), findsOneWidget);
      expect(
        find.text('Mã số thuế được lấy từ Hồ sơ pháp lý của Tổ chức.'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Tài khoản MISA', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('Mật khẩu MISA', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.text(
          'Mật khẩu được bảo mật và không hiển thị lại sau khi kết nối.',
        ),
        findsOneWidget,
      );
      expect(find.text('Hủy'), findsOneWidget);
      expect(find.text('Kết nối'), findsOneWidget);
      expect(find.text('App ID'), findsNothing);
      expect(find.text('Thao tác'), findsNothing);
    },
  );

  testWidgets(
    'wgt_e01_u01_fr02_01: D04-B shows connected info and Ngắt kết nối',
    (tester) async {
      await pumpConnection(
        tester,
        scenario: FakeEInvoiceConfigurationScenario.configReadinessReady,
      );

      expect(find.byKey(const Key('wgt_e01_u01_fr02_01')), findsOneWidget);
      expect(find.text('Đã kết nối'), findsOneWidget);
      expect(find.text('MISA meInvoice'), findsOneWidget);
      expect(find.text('ke***@anphu.vn'), findsOneWidget);
      expect(find.text('ketoan@anphu.vn'), findsNothing);
      expect(find.text('0101234567'), findsOneWidget);
      expect(
        find.text(EInvoiceDateTimeCopy.updatedAt(DateTime.utc(2026, 8, 5, 10, 40))),
        findsOneWidget,
      );
      expect(find.text('Ngắt kết nối'), findsOneWidget);
      expect(find.text('Thao tác'), findsNothing);
      expect(find.text('Kết nối lại'), findsNothing);
    },
  );

  testWidgets(
    'D04-C shows pending status, info banner, and Ngắt kết nối',
    (tester) async {
      await pumpConnection(
        tester,
        scenario: FakeEInvoiceConfigurationScenario.connectionScreenPending,
      );

      expect(find.text('Chờ kết nối'), findsOneWidget);
      expect(find.text('Đang chờ kết nối'), findsOneWidget);
      expect(
        find.text(
          ProviderConnectionCopy.pendingBannerDescription,
        ),
        findsOneWidget,
      );
      expect(find.text('Ngắt kết nối'), findsOneWidget);
      expect(find.text('Kết nối lại'), findsNothing);
      expect(find.text('Tải lại trạng thái'), findsNothing);
      expect(find.text('Thao tác'), findsNothing);
      expect(find.byType(VLoading), findsOneWidget);
      expect(find.byType(Divider), findsWidgets);
    },
  );

  testWidgets('pending status automatically polls and updates to connected state', (tester) async {
    final repo = _SequencedConnectionRepository([
      _screen(ProviderConnectionStatus.checkRequired),
      _screen(ProviderConnectionStatus.connected),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: BlocProvider(
          create: (_) => ProviderConnectionCubit(
            repository: repo,
          )..load(),
          child: const Scaffold(body: ProviderConnectionView()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Chờ kết nối'), findsOneWidget);
    expect(find.byType(VLoading), findsOneWidget);

    // Fast-forward 2 seconds for automatic refetch interval
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Đã kết nối'), findsOneWidget);
    expect(find.byType(VLoading), findsNothing);
  });

  testWidgets(
    'D04-D shows error status, error banner, disconnect and reconnect',
    (tester) async {
      await pumpConnection(
        tester,
        scenario: FakeEInvoiceConfigurationScenario.connectionScreenError,
      );

      expect(find.text('Lỗi kết nối'), findsOneWidget);
      expect(find.text('Không thể kết nối với MISA meInvoice'), findsOneWidget);
      expect(
        find.text(
          'Hãy kết nối lại bằng tài khoản MISA.',
        ),
        findsOneWidget,
      );
      expect(find.text('Ngắt kết nối'), findsOneWidget);
      expect(find.text('Kết nối lại'), findsOneWidget);
      expect(find.text('Thao tác'), findsNothing);
    },
  );

  testWidgets(
    'D04-D Kết nối lại enters reconnect form (D04-A mode)',
    (tester) async {
      await pumpConnection(
        tester,
        scenario: FakeEInvoiceConfigurationScenario.connectionScreenError,
      );

      await tester.tap(find.byKey(const Key('provider_connection_reconnect')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wgt_e01_u01_fr03_01')), findsOneWidget);
      expect(find.text('Kết nối lại'), findsOneWidget);
      expect(
        find.textContaining('Tài khoản MISA', findRichText: true),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'D04-A submit without credentials shows required errors',
    (tester) async {
      await pumpConnection(
        tester,
        scenario: FakeEInvoiceConfigurationScenario.connectionScreenDisconnected,
      );

      await tester.tap(find.byKey(const Key('provider_connection_submit')));
      await tester.pumpAndSettle();

      expect(find.text('Vui lòng nhập tài khoản MISA'), findsOneWidget);
      expect(find.text('Vui lòng nhập mật khẩu MISA'), findsOneWidget);
    },
  );

  testWidgets('connect shows worker-pending copy instead of connected success', (tester) async {
    await pumpConnection(
      tester,
      scenario: FakeEInvoiceConfigurationScenario.connectionScreenDisconnected,
    );

    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(VField, 'Tài khoản MISA'),
        matching: find.byType(VTextField),
      ),
      'ketoan@anphu.vn',
    );
    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(VField, 'Mật khẩu MISA'),
        matching: find.byType(VPasswordField),
      ),
      'secret',
    );
    await tester.tap(find.byKey(const Key('provider_connection_submit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Đang chờ kết nối'), findsOneWidget);
    expect(
      find.textContaining('Hệ thống đang tự động hoàn tất kết nối'),
      findsOneWidget,
    );
    expect(find.text('Đã kết nối MISA'), findsNothing);
    expect(find.text('Chờ kết nối'), findsOneWidget);
    expect(find.byType(VLoading), findsOneWidget);
  });

  testWidgets(
    'connectPermissionDenied shows S01 on connection surface',
    (tester) async {
      await pumpConnection(
        tester,
        scenario: FakeEInvoiceConfigurationScenario.connectPermissionDenied,
      );

      expect(find.byKey(const Key('wgt_e01_s01_01')), findsOneWidget);
      expect(find.text('Không có quyền truy cập'), findsOneWidget);
    },
  );

  testWidgets('B0-1 poll error keeps pending screen', (tester) async {
    final repo = _SequencedConnectionRepository([
      _screen(ProviderConnectionStatus.checkRequired),
      Exception('net'),
      _screen(ProviderConnectionStatus.connected),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: BlocProvider(
          create: (_) => ProviderConnectionCubit(
            repository: repo,
          )..load(),
          child: const Scaffold(body: ProviderConnectionView()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Chờ kết nối'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Chờ kết nối'), findsOneWidget);
    expect(find.text(ConfigurationStateCopy.loadErrorTitle), findsNothing);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Đã kết nối'), findsOneWidget);
  });

  testWidgets('B0-2 polling stops after status leaves checkRequired', (tester) async {
    final repo = _SequencedConnectionRepository([
      _screen(ProviderConnectionStatus.checkRequired),
      _screen(ProviderConnectionStatus.connected),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: BlocProvider(
          create: (_) => ProviderConnectionCubit(
            repository: repo,
          )..load(),
          child: const Scaffold(body: ProviderConnectionView()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Chờ kết nối'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Đã kết nối'), findsOneWidget);
    final n = repo.queryCount;

    await tester.pump(const Duration(seconds: 6));
    await tester.pump();

    expect(repo.queryCount, equals(n));
  });

  testWidgets('B0-3 no polling when not pending', (tester) async {
    final repo = _SequencedConnectionRepository([
      _screen(ProviderConnectionStatus.connected),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: BlocProvider(
          create: (_) => ProviderConnectionCubit(
            repository: repo,
          )..load(),
          child: const Scaffold(body: ProviderConnectionView()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Đã kết nối'), findsOneWidget);
    expect(repo.queryCount, equals(1));

    await tester.pump(const Duration(seconds: 6));
    await tester.pump();

    expect(repo.queryCount, equals(1));
  });

  testWidgets('B0-4 connect pending then polls to connected', (tester) async {
    final repo = _SequencedConnectionRepository([
      _screen(ProviderConnectionStatus.disconnected),
      _screen(ProviderConnectionStatus.connected),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: BlocProvider(
          create: (_) => ProviderConnectionCubit(
            repository: repo,
          )..load(),
          child: const Scaffold(body: ProviderConnectionView()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Kết nối'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(VField, 'Tài khoản MISA'),
        matching: find.byType(VTextField),
      ),
      'ketoan@anphu.vn',
    );
    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(VField, 'Mật khẩu MISA'),
        matching: find.byType(VPasswordField),
      ),
      'secret',
    );
    await tester.tap(find.byKey(const Key('provider_connection_submit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Chờ kết nối'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Đã kết nối'), findsOneWidget);
  });

  testWidgets('form reconnect shows current account and cancel returns to error card',
      (tester) async {
    final repo = T8F1FakeRepository(
      connectionScreen: t8ConnectionScreen(
        status: ProviderConnectionStatus.reconnectRequired,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: ProviderConnectionPage(repository: repo),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('provider_connection_reconnect')));
    await tester.pumpAndSettle();

    expect(find.text('Tài khoản đang dùng'), findsOneWidget);
    expect(find.text(t8MaskedAccount), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_provider_connection_cancel')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_e01_u01_fr02_error')), findsOneWidget);
    expect(find.text('Không thể kết nối với MISA meInvoice'), findsOneWidget);
  });

  testWidgets('info order updated time before banner', (tester) async {
    final repo = T8F1FakeRepository(
      connectionScreen: t8ConnectionScreen(
        status: ProviderConnectionStatus.checkRequired,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: ProviderConnectionPage(repository: repo),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final updatedRect = tester.getRect(
      find.text(EInvoiceDateTimeCopy.updatedAt(t8LastChecked)),
    );
    final bannerRect = tester.getRect(find.byType(VBanner));
    expect(updatedRect.top, lessThan(bannerRect.top));
  });

  testWidgets('notice toasts once and clears notice', (tester) async {
    final repo = _SequencedConnectionRepository([
      _screen(ProviderConnectionStatus.checkRequired),
      _screen(ProviderConnectionStatus.connected),
    ]);
    final cubit = ProviderConnectionCubit(repository: repo);
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: BlocProvider.value(
          value: cubit,
          child: const Scaffold(body: ProviderConnectionView()),
        ),
      ),
    );
    await cubit.load();
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Đã kết nối MISA meInvoice.'), findsOneWidget);
    expect((cubit.state as dynamic).notice, isNull);
  });

  testWidgets('disconnect from pending shows Hủy', (tester) async {
    final repo = T8F1FakeRepository(
      connectionScreen: t8ConnectionScreen(
        status: ProviderConnectionStatus.checkRequired,
      ),
    );
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: ProviderConnectionPage(repository: repo),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byKey(const Key('provider_connection_disconnect')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Hủy'), findsOneWidget);
    expect(find.text('Giữ kết nối'), findsNothing);
  });

  testWidgets('toast floats above bottom bar on iPhone', (tester) async {
    final repo = T8F1FakeRepository(
      connectionScreen: t8ConnectionScreen(
        status: ProviderConnectionStatus.disconnected,
        maskedAccount: null,
      ),
      connectError: const AppException('SYSTEM_ERROR'),
    );
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: ProviderConnectionPage(repository: repo),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(VField, 'Tài khoản MISA'),
        matching: find.byType(VTextField),
      ),
      'ketoan@anphat.vn',
    );
    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(VField, 'Mật khẩu MISA'),
        matching: find.byType(VPasswordField),
      ),
      'secret',
    );
    await tester.tap(find.byKey(const Key('provider_connection_submit')));
    await tester.pumpAndSettle();

    final toastRect = tester.getRect(find.byType(VToast));
    final barRect = tester.getRect(find.byType(ProviderConnectionBottomBar));
    expect(toastRect.bottom, lessThanOrEqualTo(barRect.top));
  });
}
