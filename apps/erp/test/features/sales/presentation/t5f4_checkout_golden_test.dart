// T5-F4 Task 8 — ảnh SG-06 / SG-07 / SG-16 đối chiếu prototype (apps/erp/test/goldens/T5/T5-F4).
// Cập nhật: cd apps/erp && flutter test test/features/sales/presentation/t5f4_checkout_golden_test.dart --update-goldens
import 'dart:convert';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/data/sales_checkout_repository.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/data/sales_payment_repository.dart';
import 'package:erp/features/sales/data/sales_receipt_repository.dart';
import 'package:erp/features/sales/logic/sales_transaction_result_cubit.dart';
import 'package:erp/features/sales/logic/sales_transfer_account_cubit.dart';
import 'package:erp/features/sales/logic/sales_transaction_result_state.dart';
import 'package:erp/features/sales/presentation/pages/sales_checkout_invalid_entry_page.dart';
import 'package:erp/features/sales/presentation/pages/sales_order_slip_preview_page.dart';
import 'package:erp/features/sales/presentation/pages/sales_receipt_preview_page.dart';
import 'package:erp/features/sales/presentation/widgets/checkout/sales_checkout_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/checkout/sales_checkout_wide.dart';
import 'package:erp/features/sales/presentation/widgets/result/sales_receipt_dialog.dart';
import 'package:erp/features/sales/presentation/widgets/result/sales_result_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/result/sales_result_wide.dart';
import 'package:erp/features/sales/presentation/widgets/sales_checkout_finalize_sheets.dart';
import 'package:erp/features/sales/presentation/widgets/sales_result_failure_view.dart';
import 'package:erp/features/sales/presentation/widgets/sales_result_loading_view.dart';
import 'package:erp/features/sales/presentation/widgets/sales_transaction_result_action_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../iam/support/fake_payment_account_repository.dart';
import '../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont, repoRoot;
import '../support/fake_sales_checkout_repository.dart';
import '../support/fake_sales_order_repository.dart';
import '../support/fake_sales_payment_repository.dart';
import '../support/fake_sales_receipt_repository.dart';
import '../support/t5f4_sample_checkout.dart';

Future<void> _loadExtraFonts() async {
  final rootDir = repoRoot();
  final monoDir = Directory(
    '$rootDir/packages/c45_design_system/assets/fonts/ttf_JetBrainsMono',
  );
  if (monoDir.existsSync()) {
    final loader = FontLoader('packages/c45_design_system/JetBrains Mono');
    for (final f in monoDir.listSync().whereType<File>()) {
      if (!f.path.endsWith('.ttf')) continue;
      final bytes = await f.readAsBytes();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  final configFile = File('$rootDir/.dart_tool/package_config.json');
  final config = jsonDecode(await configFile.readAsString()) as Map<String, dynamic>;
  final entry = (config['packages'] as List).cast<Map<String, dynamic>>().firstWhere(
    (p) => p['name'] == 'lucide_icons_flutter',
  );
  final pkgRoot = configFile.uri.resolve(entry['rootUri'] as String);
  final ttf = File.fromUri(
    Uri.parse(
      pkgRoot.toString().endsWith('/') ? '$pkgRoot' : '$pkgRoot/',
    ).resolve('assets/lucide.ttf'),
  );
  final lucideBytes = await ttf.readAsBytes();
  await (FontLoader(
    'packages/lucide_icons_flutter/Lucide',
  )..addFont(Future.value(ByteData.view(lucideBytes.buffer)))).load();
}

Future<void> _pump(WidgetTester tester, {int ticks = 3}) async {
  for (var i = 0; i < ticks; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void _noop() {}

SalesTransactionResultCubit _makeResultCubit() => SalesTransactionResultCubit(
  idempotencyKey: 'k-1',
  storeId: 'store-1',
  salesOrderId: 'order-1',
  checkoutRepository: FakeSalesCheckoutRepository(),
  orderRepository: FakeSalesOrderRepository(),
  paymentRepository: FakeSalesPaymentRepository(),
  receiptRepository: FakeSalesReceiptRepository(),
);

Widget _fakePdfBox(BuildContext context) {
  return Center(
    child: Container(
      width: 340,
      height: 480,
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: VColors.neutral200),
        boxShadow: [
          BoxShadow(
            color: VColors.neutral900.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PHIẾU BÁN HÀNG',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 6),
          Text('PBH-000130 · Đơn DH-000130', style: TextStyle(fontSize: 12)),
          Divider(height: 24),
          Text('Khách hàng: Nguyễn Văn Hùng', style: TextStyle(fontSize: 12)),
          SizedBox(height: 8),
          Text('Dầu tắm trị ve rận 250ml  2 × 125.000đ', style: TextStyle(fontSize: 11)),
          Text('Hạt Royal Canin 1kg        1 × 126.000đ', style: TextStyle(fontSize: 11)),
          Text('Vitamin cho mèo 60 viên    1 × 65.000đ', style: TextStyle(fontSize: 11)),
          Spacer(),
          Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Tổng cộng', style: TextStyle(fontWeight: FontWeight.w700)),
              Text('441.000đ', style: TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() {
  setUpAll(() async {
    await loadInterFont();
    await _loadExtraFonts();
  });

  setUp(() async {
    await GetIt.instance.reset();
    GetIt.instance
      ..registerSingleton<SalesCheckoutRepository>(FakeSalesCheckoutRepository())
      ..registerSingleton<SalesOrderRepository>(FakeSalesOrderRepository())
      ..registerSingleton<SalesPaymentRepository>(FakeSalesPaymentRepository())
      ..registerSingleton<SalesReceiptRepository>(FakeSalesReceiptRepository());
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  final root = repoRoot();
  String goldenPath(String name, int width) =>
      '$root/apps/erp/test/goldens/T5/T5-F4/flutter-$name-$width.png';

  Future<void> capture(
    WidgetTester tester,
    String caseName,
    int width,
    Widget child, {
    Future<void> Function(WidgetTester)? afterPump,
  }) async {
    final size = width == 390 ? const Size(390, 844) : const Size(1280, 800);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: VTheme.lightTheme,
        home: RepaintBoundary(child: child),
      ),
    );
    await _pump(tester);
    if (afterPump != null) {
      await afterPump(tester);
      await _pump(tester);
    }

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(goldenPath(caseName, width)),
    );
  }

  const checkoutCases = [
    'checkout__cash',
    'checkout__walk-in',
    'checkout__bank',
    'checkout__bank-code',
    'checkout__mixed',
    'checkout__mixed-big',
    'checkout__walk-in-bank',
    'checkout__debt',
    'checkout__debt-dated',
    'checkout__debt-zero',
    'checkout__over',
    'checkout__prechecking',
    'checkout__precheck-error',
    'checkout__finalizing',
    'checkout__recovering',
    'checkout__unknown',
    'checkout__blocked-finalize',
  ];

  const resultCases = [
    'result__paid',
    'result__debt',
    'result__unpaid',
    'result__mixed',
    'result__walk-in',
    'result__partial',
    'result__receipt-generating',
    'result__receipt-error',
    'result__hd-fallback',
    'result__hd-buyer',
    'result__loading',
    'result__failure',
  ];

  for (final name in checkoutCases) {
    for (final width in const [390, 1280]) {
      testWidgets('golden $name $width', (tester) async {
        final state = t5f4CheckoutState(name);
        final args = t5f4DraftArgs(
          total: state.vm.provisionalTotalAmountMinor,
          isWalkIn: state.vm.isWalkIn,
        );
        final codeCtrl = TextEditingController(text: state.vm.transactionCode ?? '');
        addTearDown(codeCtrl.dispose);

        final widget = width == 390
            ? SalesCheckoutNarrow(
                state: state,
                args: args,
                now: t5f4Now,
                transactionCodeController: codeCtrl,
                onMode: (_) {},
                onCashChanged: (_) {},
                onBankChanged: (_) {},
                onEditAmount: ({required bool isCash}) {},
                onPercent: (_) {},
                onCodeChanged: (_) {},
                onDueDate: (_) {},
                onContinue: _noop,
                onRetryPrecheck: _noop,
                onCheckAgain: _noop,
                onBackToCompose: _noop,
                onBack: _noop,
              )
            : SalesCheckoutWide(
                state: state,
                args: args,
                now: t5f4Now,
                transactionCodeController: codeCtrl,
                onMode: (_) {},
                onCashChanged: (_) {},
                onBankChanged: (_) {},
                onPercent: (_) {},
                onCodeChanged: (_) {},
                onDueDate: (_) {},
                onContinue: _noop,
                onRetryPrecheck: _noop,
                onCheckAgain: _noop,
                onBackToCompose: _noop,
                onBack: _noop,
              );
        await capture(
          tester,
          name,
          width,
          BlocProvider(
            create: (_) => SalesTransferAccountCubit(
              repository: FakePaymentAccountRepository(account: samplePaymentAccount),
              canSetUp: true,
            )..load(),
            child: widget,
          ),
        );
      });
    }
  }

  for (final width in const [390, 1280]) {
    testWidgets('golden checkout__invalid $width', (tester) async {
      await capture(tester, 'checkout__invalid', width, const SalesCheckoutInvalidEntryPage());
    });

    testWidgets('golden checkout-sheet__finalize $width', (tester) async {
      final state = t5f4CheckoutState('checkout__cash');
      final args = t5f4DraftArgs();
      final codeCtrl = TextEditingController();
      addTearDown(codeCtrl.dispose);
      final bg = width == 390
          ? SalesCheckoutNarrow(
              state: state,
              args: args,
              now: t5f4Now,
              transactionCodeController: codeCtrl,
              onMode: (_) {},
              onCashChanged: (_) {},
              onBankChanged: (_) {},
              onEditAmount: ({required bool isCash}) {},
              onPercent: (_) {},
              onCodeChanged: (_) {},
              onDueDate: (_) {},
              onContinue: _noop,
              onRetryPrecheck: _noop,
              onCheckAgain: _noop,
              onBackToCompose: _noop,
              onBack: _noop,
            )
          : SalesCheckoutWide(
              state: state,
              args: args,
              now: t5f4Now,
              transactionCodeController: codeCtrl,
              onMode: (_) {},
              onCashChanged: (_) {},
              onBankChanged: (_) {},
              onPercent: (_) {},
              onCodeChanged: (_) {},
              onDueDate: (_) {},
              onContinue: _noop,
              onRetryPrecheck: _noop,
              onCheckAgain: _noop,
              onBackToCompose: _noop,
              onBack: _noop,
            );
      await capture(
        tester,
        'checkout-sheet__finalize',
        width,
        bg,
        afterPump: (t) async {
          final ctx = t.element(find.byKey(const Key('wgt_sg05_checkout_page')));
          showSalesCheckoutFinalizeSheet(ctx);
        },
      );
    });
  }

  for (final name in resultCases) {
    for (final width in const [390, 1280]) {
      testWidgets('golden $name $width', (tester) async {
        final cubit = _makeResultCubit();
        addTearDown(cubit.close);
        final state = t5f4ResultState(name);
        final isFailure = state.status == SalesTransactionResultStatus.failure;
        final isLoading = state.status == SalesTransactionResultStatus.loading;

        final widget = width == 390
            ? Scaffold(
                backgroundColor: VColors.neutral50,
                appBar: AppBar(
                  backgroundColor: Colors.white,
                  elevation: 0,
                  automaticallyImplyLeading: false,
                  title: const Text(
                    'Kết quả bán hàng',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: VColors.neutral900,
                    ),
                  ),
                ),
                body: isLoading
                    ? const SalesResultLoadingView()
                    : (isFailure
                          ? const SalesResultFailureView(
                              message:
                                  'Đơn đã được tạo. Thử tải lại và không thanh toán lại.',
                              onRetry: _noop,
                            )
                          : SalesResultNarrow(
                              state: state,
                              cubit: cubit,
                              onViewOrderDetail: _noop,
                            )),
                bottomNavigationBar: SalesTransactionResultActionBar(
                  onGoHome: _noop,
                  onCreateNewOrder: _noop,
                  isErrorState: isFailure,
                  onRetryLoad: _noop,
                ),
              )
            : Scaffold(
                body: SalesResultWide(
                  state: state,
                  cubit: cubit,
                  onViewOrderDetail: _noop,
                  onGoHome: _noop,
                  onCreateNewOrder: _noop,
                ),
              );
        await capture(tester, name, width, widget);
      });
    }
  }

  for (final width in const [390, 1280]) {
    testWidgets('golden receipt__paid $width', (tester) async {
      final doc = t5f4SampleReceipt().document;
      if (width == 390) {
        await capture(
          tester,
          'receipt__paid',
          width,
          SalesReceiptPreviewPage(
            document: doc,
            onPrint: (_) async {},
            onShare: (_) async {},
            preview: _fakePdfBox,
            pdfFuture: Future.value(Uint8List(0)),
          ),
        );
      } else {
        await capture(
          tester,
          'receipt__paid',
          width,
          const Scaffold(body: SizedBox.shrink()),
          afterPump: (t) async {
            final ctx = t.element(find.byType(Scaffold));
            showSalesReceiptDialog(
              ctx,
              document: doc,
              onPrint: () async {},
              onShare: () async {},
              preview: _fakePdfBox,
            );
          },
        );
      }
    });
  }

  testWidgets('golden receipt__invalid 390', (tester) async {
    await capture(
      tester,
      'receipt__invalid',
      390,
      const SalesOrderSlipPreviewPage(orderId: 'order-1'),
    );
  });
}
