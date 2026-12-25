import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/vietqr/vietqr_code.dart';
import 'package:erp/features/sales/logic/sales_transfer_account_cubit.dart';
import 'package:erp/features/sales/presentation/widgets/transfer_qr/sales_transfer_qr.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../iam/support/fake_payment_account_repository.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    FakePaymentAccountRepository repository,
    Widget child, {
    bool owner = true,
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: BlocProvider(
              create: (_) => SalesTransferAccountCubit(repository: repository, canSetUp: owner)..load(),
              child: ListView(padding: const EdgeInsets.all(16), children: [child]),
            ),
          ),
        ),
        GoRoute(
          path: '/more/payment-account',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () {
                repository.account = samplePaymentAccount;
                context.pop();
              },
              child: const Text('SAVE'),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router));
    await tester.pumpAndSettle();
  }

  const card = SalesTransferQrCard(amountMinor: 26000, content: 'Thanh toan 0912345678');

  test('nội dung chuyển khoản', () {
    expect(checkoutTransferContent(isWalkIn: true), 'Thanh toan khach le');
    expect(checkoutTransferContent(isWalkIn: false, phone: '0912 345 678'), 'Thanh toan 0912345678');
    expect(checkoutTransferContent(isWalkIn: false), 'Thanh toan don hang');
    expect(returnTransferContent('DH2612210001'), 'Thanh toan DH2612210001');
    expect(returnTransferContent('DH202612210001X'), 'DH202612210001X');
  });

  testWidgets('iPhone: mã đúng số tiền, phóng to được', (tester) async {
    await pump(tester, FakePaymentAccountRepository(account: samplePaymentAccount), card);
    final payload = tester.widget<VietQrCode>(find.byKey(const Key('wgt_transfer_qr'))).payload;
    expect(payload, contains('0006970436' '01130071001234567'));
    expect(payload, contains('540526000'));
    expect(payload, contains('Thanh toan 0912345678'));
    expect(find.text('26.000đ'), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_transfer_qr_zoom')));
    await tester.pumpAndSettle();
    final zoom = tester.widget<VietQrCode>(find.byKey(const Key('wgt_transfer_qr_zoom')));
    expect(zoom.payload, payload);
    expect(tester.takeException(), isNull);
  });

  testWidgets('iPhone: Kết hợp chưa nhập chuyển khoản thì nhắc, không có mã', (tester) async {
    await pump(
      tester,
      FakePaymentAccountRepository(account: samplePaymentAccount),
      const SalesTransferQrCard(amountMinor: 0, content: 'x'),
    );
    expect(find.byType(VietQrCode), findsNothing);
    expect(find.textContaining('Nhập số tiền chuyển khoản'), findsOneWidget);
  });

  testWidgets('Chủ chưa cài: Thiết lập xong quay lại thì có mã', (tester) async {
    await pump(tester, FakePaymentAccountRepository(), card);
    expect(find.text('Chưa có tài khoản nhận tiền'), findsOneWidget);
    await tester.tap(find.text('Thiết lập'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SAVE'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_transfer_qr')), findsOneWidget);
  });

  testWidgets('Nhân viên chưa cài: không có nút Thiết lập', (tester) async {
    await pump(tester, FakePaymentAccountRepository(), card, owner: false);
    expect(find.text('Thiết lập'), findsNothing);
    expect(find.textContaining('Nhờ chủ cửa hàng'), findsOneWidget);
  });

  testWidgets('lỗi tải: thử lại được', (tester) async {
    final repository = FakePaymentAccountRepository(
      account: samplePaymentAccount,
      getError: const AppException(AppErrorCode.network),
    );
    await pump(tester, repository, card);
    repository.getError = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_transfer_qr')), findsOneWidget);
  });

  testWidgets('web: sao chép số tài khoản; khung bật/tắt không làm mất con trỏ', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      call,
    ) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final showQr = ValueNotifier(false);
    addTearDown(showQr.dispose);
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pump(
      tester,
      FakePaymentAccountRepository(account: samplePaymentAccount),
      ValueListenableBuilder(
        valueListenable: showQr,
        builder: (_, show, _) => SalesTransferQrLayout(
          fields: TextField(focusNode: focus),
          qr: show ? const SalesTransferQrPanel(amountMinor: 26000, content: 'Thanh toan') : null,
        ),
      ),
      size: const Size(1280, 800),
    );
    focus.requestFocus();
    await tester.pump();
    showQr.value = true;
    await tester.pumpAndSettle();
    expect(focus.hasFocus, isTrue);

    await tester.tap(find.byTooltip('Sao chép số tài khoản'));
    await tester.pump();
    expect(copied, '0071001234567');
    await tester.pump(const Duration(seconds: 10));
  });
}
