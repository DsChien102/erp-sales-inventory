import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/einvoice/data/einvoice_errors.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/logic/order_einvoice_idempotency_key_factory.dart';
import 'package:erp/features/einvoice/presentation/widgets/order_einvoice_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_einvoice_configuration_repository.dart';
import '../support/fake_einvoice_repository.dart';

Widget _wrapSection({
  required FakeEInvoiceRepository repository,
  required FakeEInvoiceConfigurationRepository configRepository,
  required OrderInvoiceProjectionDto projection,
}) {
  return MaterialApp(
    theme: VTheme.lightTheme,
    home: Scaffold(
      body: Builder(
        builder: (context) => Padding(
          padding: const EdgeInsets.all(16),
          child: OrderEInvoiceSection(
            key: ValueKey(projection.issuanceDisplayState),
            salesOrderId: 'order-1',
            orderVersion: 1,
            orderCode: 'DH-000130',
            orderTotalFormatted: '441.000đ',
            initialProjection: projection,
            repository: repository,
            configurationRepository: configRepository,
            idempotencyKeyFactory: const OrderEInvoiceIdempotencyKeyFactory(),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('row tap routes by issuance state', (tester) async {
    Future<void> pumpAndTap(OrderInvoiceProjectionDto projection) async {
      final repo = FakeEInvoiceRepository(projection: projection);
      final configRepo = FakeEInvoiceConfigurationRepository();
      await tester.pumpWidget(
        _wrapSection(
          repository: repo,
          configRepository: configRepo,
          projection: projection,
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Hóa đơn điện tử'));
      await tester.pumpAndSettle();
    }

    // notIssued -> opens HD-07 with action_issue
    await pumpAndTap(
      const OrderInvoiceProjectionDto(
        salesOrderId: 'order-1',
        issuanceDisplayState: IssuanceDisplayState.notIssued,
        actions: [OrderInvoiceAction.issue],
      ),
    );
    expect(find.byKey(const Key('action_issue')), findsOneWidget);
    Navigator.of(tester.element(find.byKey(const Key('action_issue')))).pop();
    await tester.pumpAndSettle();

    // processing -> no sheet
    await pumpAndTap(
      const OrderInvoiceProjectionDto(
        salesOrderId: 'order-1',
        issuanceDisplayState: IssuanceDisplayState.processing,
        actions: [],
      ),
    );
    expect(find.byKey(const Key('action_issue')), findsNothing);
    expect(find.byKey(const Key('action_view_official')), findsNothing);

    // issued -> opens HD-09 with action_view_official
    await pumpAndTap(
      const OrderInvoiceProjectionDto(
        salesOrderId: 'order-1',
        issuanceDisplayState: IssuanceDisplayState.issued,
        deliveryDisplayState: DeliveryDisplayState.notSent,
        actions: [OrderInvoiceAction.view, OrderInvoiceAction.send],
      ),
    );
    expect(find.byKey(const Key('action_view_official')), findsOneWidget);
    Navigator.of(
      tester.element(find.byKey(const Key('action_view_official'))),
    ).pop();
    await tester.pumpAndSettle();

    // failed without retry -> no sheet
    await pumpAndTap(
      const OrderInvoiceProjectionDto(
        salesOrderId: 'order-1',
        issuanceDisplayState: IssuanceDisplayState.failed,
        actions: [],
      ),
    );
    expect(find.byKey(const Key('action_issue')), findsNothing);
  });

  testWidgets('preview failure closes sheet and toasts', (tester) async {
    final repo = FakeEInvoiceRepository(
      projection: const OrderInvoiceProjectionDto(
        salesOrderId: 'order-1',
        issuanceDisplayState: IssuanceDisplayState.notIssued,
        actions: [OrderInvoiceAction.issue],
      ),
      throwOn: {
        'requestPreview': const AppException(
          EInvoiceErrorCodes.providerUnavailable,
        ),
      },
    );
    final configRepo = FakeEInvoiceConfigurationRepository();

    await tester.pumpWidget(
      _wrapSection(
        repository: repo,
        configRepository: configRepo,
        projection: repo.projection,
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Hóa đơn điện tử'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('action_preview')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('action_preview')), findsNothing);
    expect(find.byType(VToast), findsOneWidget);
  });

  testWidgets('send context failure shows message', (tester) async {
    // Q21: lỗi đọc ngữ cảnh gửi hiện VToast đỏ (HD-09 đã đóng).
    final repo = FakeEInvoiceRepository(
      projection: const OrderInvoiceProjectionDto(
        salesOrderId: 'order-1',
        issuanceDisplayState: IssuanceDisplayState.issued,
        deliveryDisplayState: DeliveryDisplayState.notSent,
        actions: [OrderInvoiceAction.view, OrderInvoiceAction.send],
      ),
      throwOn: {
        'getSendSheetContext': const AppException(
          EInvoiceErrorCodes.providerUnavailable,
        ),
      },
    );
    final configRepo = FakeEInvoiceConfigurationRepository();

    await tester.pumpWidget(
      _wrapSection(
        repository: repo,
        configRepository: configRepo,
        projection: repo.projection,
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Hóa đơn điện tử'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('action_send')));
    await tester.pumpAndSettle();

    expect(find.byType(VToast), findsOneWidget);
  });

  testWidgets('accepted send refreshes', (tester) async {
    final repo = FakeEInvoiceRepository(
      projection: const OrderInvoiceProjectionDto(
        salesOrderId: 'order-1',
        issuanceDisplayState: IssuanceDisplayState.issued,
        deliveryDisplayState: DeliveryDisplayState.notSent,
        actions: [OrderInvoiceAction.view, OrderInvoiceAction.send],
      ),
      sendContext: const SendInvoiceSheetContextDto(
        mode: SendInvoiceSheetMode.send,
        suggestedEmail: 'buyer@fake.test',
        suggestedEmailSource: DeliveryRecipientSource.currentPartnerProfile,
        history: [],
        operationLocked: false,
        displayState: DeliveryDisplayState.notSent,
      ),
      sendResult: const SendInvoiceResultDto(
        deliveryId: 'del-1',
        status: DeliveryStatus.processing,
      ),
    );
    final configRepo = FakeEInvoiceConfigurationRepository();

    await tester.pumpWidget(
      _wrapSection(
        repository: repo,
        configRepository: configRepo,
        projection: repo.projection,
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Hóa đơn điện tử'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('action_send')));
    await tester.pumpAndSettle();

    final beforeReads = repo.calls
        .where((c) => c == 'getProjection')
        .length;

    await tester.tap(find.byKey(const Key('action_send_invoice')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('action_send_invoice')), findsNothing);
    final afterReads = repo.calls
        .where((c) => c == 'getProjection')
        .length;
    expect(afterReads, greaterThan(beforeReads));
  });

  testWidgets('action failure toasts when no sheet open', (tester) async {
    final repo = FakeEInvoiceRepository(
      projection: const OrderInvoiceProjectionDto(
        salesOrderId: 'order-1',
        issuanceDisplayState: IssuanceDisplayState.notIssued,
        actions: [OrderInvoiceAction.issue],
      ),
      throwOn: {
        'issue': const AppException(EInvoiceErrorCodes.providerUnavailable),
      },
    );
    final configRepo = FakeEInvoiceConfigurationRepository();

    await tester.pumpWidget(
      _wrapSection(
        repository: repo,
        configRepository: configRepo,
        projection: repo.projection,
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Hóa đơn điện tử'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('action_issue')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('action_confirm_issue')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('action_confirm_issue')), findsNothing);
    expect(find.byType(VToast), findsOneWidget);
  });

  testWidgets('section suppresses toast while dialog open', (tester) async {
    final repo = FakeEInvoiceRepository(
      projection: const OrderInvoiceProjectionDto(
        salesOrderId: 'order-1',
        issuanceDisplayState: IssuanceDisplayState.issued,
        deliveryDisplayState: DeliveryDisplayState.notSent,
        actions: [OrderInvoiceAction.view, OrderInvoiceAction.send],
      ),
      throwOn: {
        'requestOfficialView': const AppException(
          EInvoiceErrorCodes.providerUnavailable,
        ),
      },
    );
    final configRepo = FakeEInvoiceConfigurationRepository();

    await tester.pumpWidget(
      _wrapSection(
        repository: repo,
        configRepository: configRepo,
        projection: repo.projection,
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Hóa đơn điện tử'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('action_view_official')));
    await tester.pumpAndSettle();

    expect(find.byType(VToast), findsNothing);
    expect(
      find.byKey(const Key('wgt_einvoice_inline_error')).hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('row builder receives tappable null when processing', (tester) async {
    VoidCallback? capturedOnTap = () {};
    final repo = FakeEInvoiceRepository(
      projection: const OrderInvoiceProjectionDto(
        salesOrderId: 'order-1',
        issuanceDisplayState: IssuanceDisplayState.processing,
        actions: [],
      ),
    );
    final configRepo = FakeEInvoiceConfigurationRepository();

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: OrderEInvoiceSection(
            salesOrderId: 'order-1',
            orderVersion: 1,
            orderCode: 'DH-000130',
            initialProjection: repo.projection,
            repository: repo,
            configurationRepository: configRepo,
            rowBuilder: (context, view, onTap) {
              capturedOnTap = onTap;
              return Text(view.badgeLabel);
            },
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Đang xử lý'), findsOneWidget);
    expect(capturedOnTap, isNull);
  });

  testWidgets('wide flow opens 540 then 520 dialogs', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repo = FakeEInvoiceRepository(
      projection: const OrderInvoiceProjectionDto(
        salesOrderId: 'order-1',
        issuanceDisplayState: IssuanceDisplayState.notIssued,
        actions: [OrderInvoiceAction.issue],
      ),
    );
    final configRepo = FakeEInvoiceConfigurationRepository();

    await tester.pumpWidget(
      _wrapSection(
        repository: repo,
        configRepository: configRepo,
        projection: repo.projection,
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Hóa đơn điện tử'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_einvoice_pre_issue')), findsOneWidget);

    await tester.tap(find.byKey(const Key('action_issue')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_einvoice_confirm')), findsOneWidget);
  });
}
