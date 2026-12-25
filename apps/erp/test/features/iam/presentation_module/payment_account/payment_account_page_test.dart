import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/iam/presentation/payment_account/payment_account_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fake_payment_account_repository.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    FakePaymentAccountRepository repository,
    Size size,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('HOME'))),
        GoRoute(
          path: '/more/payment-account',
          builder: (_, _) => PaymentAccountPage(repository: repository),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router));
    router.push('/more/payment-account');
    await tester.pumpAndSettle();
  }

  Future<void> enter(WidgetTester tester, String key, String text) async {
    await tester.enterText(
      find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField)),
      text,
    );
    await tester.pumpAndSettle();
  }

  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    testWidgets('${size.width.toInt()}: cài lần đầu, chuẩn hoá, lưu rồi quay lại', (tester) async {
      final repository = FakePaymentAccountRepository();
      await pump(tester, repository, size);
      expect(find.byKey(const Key('wgt_payment_qr_preview')), findsNothing);

      await tester.tap(find.byKey(const Key('input_payment_bank')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('input_bank_search')),
          matching: find.byType(TextField),
        ),
        'ngoai thuong viet nam',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('row_bank_970436')));
      await tester.pumpAndSettle();

      await enter(tester, 'input_payment_number', '0071 0012 34567');
      await enter(tester, 'input_payment_name', 'Nguyễn Văn Đức');
      expect(find.byKey(const Key('wgt_payment_qr_preview')), findsOneWidget);

      await tester.tap(find.byKey(const Key('btn_payment_account_save')));
      await tester.pumpAndSettle();

      expect(repository.saveVersions, [0]);
      expect(repository.account!.accountNumber, '0071001234567');
      expect(repository.account!.accountName, 'NGUYEN VAN DUC');
      expect(find.text('HOME'), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
    });
  }

  testWidgets('thiếu thông tin thì báo lỗi, không gọi lưu', (tester) async {
    final repository = FakePaymentAccountRepository();
    await pump(tester, repository, const Size(1280, 800));
    await enter(tester, 'input_payment_number', '12');
    await tester.tap(find.byKey(const Key('btn_payment_account_save')));
    await tester.pumpAndSettle();
    expect(find.text('Vui lòng chọn ngân hàng'), findsOneWidget);
    expect(find.textContaining('4–19'), findsOneWidget);
    expect(repository.saveVersions, isEmpty);
  });

  testWidgets('có thay đổi chưa lưu thì hỏi trước khi thoát', (tester) async {
    final repository = FakePaymentAccountRepository(account: samplePaymentAccount);
    await pump(tester, repository, const Size(1280, 800));
    await enter(tester, 'input_payment_name', 'AN');
    await tester.tap(find.byKey(const Key('btn_payment_account_cancel')));
    await tester.pumpAndSettle();
    expect(find.text('Bỏ thay đổi?'), findsOneWidget);
    await tester.tap(find.text('Bỏ thay đổi'));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
    expect(repository.account, samplePaymentAccount);
  });

  testWidgets('bị sửa ở nơi khác thì tải lại', (tester) async {
    final repository = FakePaymentAccountRepository(
      account: samplePaymentAccount,
      saveError: const AppException(AppErrorCode.stateChanged),
    );
    await pump(tester, repository, const Size(1280, 800));
    await enter(tester, 'input_payment_name', 'AN');
    await tester.tap(find.byKey(const Key('btn_payment_account_save')));
    await tester.pumpAndSettle();
    expect(repository.getCalls, 2);
    expect(find.text('MOSAIC RETAIL DEMO'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });
}
