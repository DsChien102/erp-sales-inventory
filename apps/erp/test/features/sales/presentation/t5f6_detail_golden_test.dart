// T5-F6 Task 8 — ảnh mọi ca ở mục "Ảnh" của plan (SG-09 / 09b / 09c / 09d / 10, 390 + 1280)
// và 3 bề ngang khác (detail__paid 1024 / 900, payment-debt__returned 1024).
// Cập nhật: cd apps/erp && flutter test test/features/sales/presentation/t5f6_detail_golden_test.dart --update-goldens
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_order_detail_state.dart';
import 'package:erp/features/sales/logic/sales_order_list_state.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_cancel_dialog.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_detail_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_detail_wide.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_history_view.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_payment_debt_view.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_return_list_view.dart';
import 'package:erp/features/sales/presentation/widgets/orders/sales_order_list_wide.dart';
import 'package:erp/features/sales/data/sales_checkout_repository.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/data/sales_payment_repository.dart';
import 'package:erp/features/sales/data/sales_receipt_repository.dart';
import 'package:erp/features/sales/logic/sales_transaction_result_cubit.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_order_detail_vm.dart';
import 'package:erp/features/sales/presentation/models/sales_order_cancellation/sales_order_cancellation_vm.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_order_history_vm.dart';
import 'package:erp/features/sales/presentation/models/sales_order_settlement/sales_order_payment_vm.dart';
import 'package:erp/features/sales/presentation/widgets/common/sales_toast.dart';
import 'package:erp/features/sales/presentation/widgets/result/sales_receipt_dialog.dart';
import 'package:erp/features/sales/presentation/widgets/result/sales_result_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/sales_order_actions_sheet.dart';
import 'package:erp/features/sales/presentation/widgets/sales_result_receipt_sheet.dart';
import 'package:erp/features/sales/presentation/widgets/sales_transaction_result_action_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../receivable/presentation/receivable_test_harness.dart' show loadInterFont, repoRoot;
import '../support/fake_sales_checkout_repository.dart';
import '../support/fake_sales_order_repository.dart';
import '../support/fake_sales_payment_repository.dart';
import '../support/fake_sales_receipt_repository.dart';
import '../support/t5f4_sample_checkout.dart';
import '../support/t5f5_sample_orders.dart';
import '../support/t5f6_sample_detail.dart';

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

Future<void> _pump(WidgetTester tester, {int ticks = 4}) async {
  for (var i = 0; i < ticks; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

SalesOrderListLoaded _ordersBgState() {
  final orders = t5f5SampleOrders();
  return SalesOrderListLoaded(
    items: orders,
    hasMore: true,
    nextCursor: 'c2',
    requestGeneration: 1,
    totalMatching: 128,
    tabCounts: t5f5DefaultTabCounts,
  );
}

void _noop() {}

/// Ảnh PDF giả (chép `t5f4_checkout_golden_test.dart`) — test không có plugin in.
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

typedef _Case = ({
  SalesOrderDetailState state,
  int tab,
  bool scrollEnd,
});

SalesOrderDetailState _loaded({
  required SalesOrderDetailVm core,
  required SalesOrderPaymentVm payment,
  SalesOrderDetailSectionStatus paymentStatus = SalesOrderDetailSectionStatus.loaded,
  bool returned = false,
  bool cancelled = false,
  SalesOrderDetailSectionStatus historyStatus = SalesOrderDetailSectionStatus.loaded,
  SalesOrderDetailSectionStatus actionsStatus = SalesOrderDetailSectionStatus.loaded,
  SalesOrderCancellationVm? cancellation,
  SalesOrderDetailSectionStatus cancellationStatus = SalesOrderDetailSectionStatus.loaded,
  String? paymentErrorMessage,
}) {
  return SalesOrderDetailState(
    status: SalesOrderDetailStatus.loaded,
    core: core,
    payment: payment,
    paymentStatus: paymentStatus,
    paymentErrorMessage: paymentErrorMessage,
    history: cancelled
        ? t5f6HistoryCancelled()
        : (returned ? t5f6HistoryReturned() : t5f6HistoryDefault()),
    historyStatus: historyStatus,
    actions: cancelled
        ? null
        : (payment.paidTotalMinor > 0 ? t5f6ActionsPaid : t5f6ActionsCanCancel),
    actionsStatus: cancelled ? SalesOrderDetailSectionStatus.idle : actionsStatus,
    cancellation: cancellation,
    cancellationStatus: cancellationStatus,
  );
}

final _paid = _loaded(core: t5f6OrderO1(), payment: t5f6PayPaid);
final _unpaid = _loaded(core: t5f6OrderO2(), payment: t5f6PayDebt);
final _partial = _loaded(core: t5f6OrderO3(), payment: t5f6PayPartial);
final _offset = _loaded(core: t5f6OrderO2(), payment: t5f6PayOffset);
final _returned = _loaded(
  core: t5f6OrderO1(returned: true),
  payment: t5f6PayReturned,
  returned: true,
);
final _cancelled = _loaded(
  core: t5f6OrderO5(),
  payment: t5f6PayCancelled,
  cancelled: true,
  cancellation: t5f6CancelReason,
);

_Case _c(SalesOrderDetailState s, {int tab = 1, bool end = false}) =>
    (state: s, tab: tab, scrollEnd: end);

final Map<String, _Case> _detailCases = {
  'detail__paid': _c(_paid),
  'detail__paid-end': _c(_paid, end: true),
  'detail__unpaid': _c(_unpaid),
  'detail__walk-in': _c(
    _loaded(core: t5f6OrderWalkIn(), payment: t5f6PayWalkIn),
  ),
  'detail__returned-after': _c(_returned),
  'detail__returned-original': _c(_returned, tab: 0),
  'detail__returned-end': _c(_returned, end: true),
  'detail__cancelled': _c(_cancelled),
  'detail__cancelled-end': _c(_cancelled, end: true),
  'detail__cancelled-no-reason': _c(
    _loaded(
      core: t5f6OrderO5(),
      payment: t5f6PayCancelled,
      cancelled: true,
      cancellation: t5f6CancelNoReason,
    ),
  ),
  'detail__cancel-reason-pending': _c(
    _loaded(
      core: t5f6OrderO5(),
      payment: t5f6PayCancelled,
      cancelled: true,
      cancellationStatus: SalesOrderDetailSectionStatus.projectionPending,
    ),
  ),
  'detail__sections-loading': _c(
    _loaded(
      core: t5f6OrderO1(),
      payment: t5f6PayPaid,
      paymentStatus: SalesOrderDetailSectionStatus.loading,
      historyStatus: SalesOrderDetailSectionStatus.loading,
      actionsStatus: SalesOrderDetailSectionStatus.loading,
    ),
    end: true,
  ),
  'detail__sections-error': _c(
    _loaded(
      core: t5f6OrderO1(),
      payment: t5f6PayPaid,
      paymentStatus: SalesOrderDetailSectionStatus.error,
      historyStatus: SalesOrderDetailSectionStatus.error,
    ),
    end: true,
  ),
  'detail__payment-pending': _c(
    _loaded(
      core: t5f6OrderO1(),
      payment: t5f6PayPaid,
      paymentStatus: SalesOrderDetailSectionStatus.projectionPending,
    ),
  ),
  'detail__payment-blocked': _c(
    _loaded(
      core: t5f6OrderO1(),
      payment: t5f6PayPaid,
      paymentStatus: SalesOrderDetailSectionStatus.blocked,
    ),
  ),
  'detail__loading': _c(
    const SalesOrderDetailState(status: SalesOrderDetailStatus.loading),
  ),
  'detail__blocked': _c(
    const SalesOrderDetailState(status: SalesOrderDetailStatus.blocked),
  ),
  'detail__not-found': _c(
    const SalesOrderDetailState(status: SalesOrderDetailStatus.notFound),
  ),
  'detail__pending': _c(
    const SalesOrderDetailState(
      status: SalesOrderDetailStatus.projectionPending,
    ),
  ),
  'detail__error': _c(
    const SalesOrderDetailState(status: SalesOrderDetailStatus.error),
  ),
  // Web: "Thao tác" = chân hộp (Q19) → cùng hình với detail__paid / unpaid.
  'detail-sheet__actions': _c(_paid),
  'detail-sheet__actions-unpaid': _c(_unpaid),
};

/// Toast trên chi tiết — chữ giống `sales_order_detail_page.dart`.
const _toasts = <String, (String, String, VToastType)>{
  'detail__toast-actions': (
    'Không thể tải thao tác',
    'Vui lòng thử lại sau.',
    VToastType.warning,
  ),
  'detail__toast-precheck': (
    'Không thể tiếp tục',
    'Đơn đang có phiếu đổi/trả chưa hoàn tất.',
    VToastType.warning,
  ),
  'detail__toast-receipt': (
    'Thao tác phiếu thất bại',
    'Dịch vụ phiếu tạm thời không khả dụng. Vui lòng thử lại.',
    VToastType.danger,
  ),
};

/// SG-09b: ca → (đơn nền, tóm tắt thanh toán).
final Map<String, (SalesOrderDetailState, SalesOrderPaymentVm)> _payCases = {
  'payment-debt__paid': (_paid, t5f6PayPaid),
  'payment-debt__debt': (_unpaid, t5f6PayDebt),
  'payment-debt__partial': (_partial, t5f6PayPartial),
  'payment-debt__returned': (_returned, t5f6PayReturned),
  'payment-debt__offset': (_offset, t5f6PayOffset),
};

final Map<String, (SalesOrderDetailState, SalesOrderHistoryVm)> _historyCases = {
  'history__default': (_paid, t5f6HistoryDefault()),
  'history__returned': (_returned, t5f6HistoryReturned()),
  'history__cancelled': (_cancelled, t5f6HistoryCancelled()),
};

final Map<String, List<SalesReturnExchangeSlipItemVm>> _returnCases = {
  'returns-list__list': t5f6OrderReturnSlips,
  'returns-list__single': [t5f6Slip12],
  'returns-list__no-identity': [
    SalesReturnExchangeSlipItemVm(
      returnExchangeId: '',
      slipNumber: t5f6Slip14.slipNumber,
      typeText: t5f6Slip14.typeText,
      dateFormatted: t5f6Slip14.dateFormatted,
      statusText: t5f6Slip14.statusText,
      diffText: t5f6Slip14.diffText,
      differenceMinor: t5f6Slip14.differenceMinor,
      completedAt: t5f6Slip14.completedAt,
    ),
    t5f6Slip12,
  ],
};

SalesOrderListLoaded _bg() => _ordersBgState();

Size _sizeFor(int width) => switch (width) {
  390 => const Size(390, 844),
  1024 => const Size(1024, 768),
  _ => Size(width.toDouble(), 800),
};

void main() {
  setUpAll(() async {
    await loadInterFont();
    await _loadExtraFonts();
  });

  setUp(() async {
    await GetIt.instance.reset();
    GetIt.instance
      ..registerSingleton<SalesCheckoutRepository>(
        FakeSalesCheckoutRepository(),
      )
      ..registerSingleton<SalesOrderRepository>(FakeSalesOrderRepository())
      ..registerSingleton<SalesPaymentRepository>(FakeSalesPaymentRepository())
      ..registerSingleton<SalesReceiptRepository>(
        FakeSalesReceiptRepository(),
      );
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  final outDir = '${repoRoot()}/apps/erp/test/goldens/T5/T5-F6';

  Widget narrowDetail(SalesOrderDetailState state, {int tab = 1}) {
    return SalesOrderDetailNarrow(
      state: state,
      selectedTab: tab,
      onTab: (_) {},
      onClose: _noop,
      onOpenActions: _noop,
      onReturnExchange: _noop,
      onCancel: _noop,
      onOpenPaymentDebt: _noop,
      onOpenReturnList: _noop,
      onOpenHistory: _noop,
      onOpenReceipt: _noop,
      onOpenCustomerReceivable: state.core?.customerId != null ? _noop : null,
      onRetryPayment: _noop,
      onRetryHistory: _noop,
      onRetryCancellation: _noop,
      onRetryLoad: _noop,
    );
  }

  /// Bảng Đơn hàng (F5) + cột 84 thay thanh bên, phủ nền 0.48, hộp chi tiết
  /// giữa — giới hạn như `SalesSubroutePage` (đệm 16, cao tối đa 92%).
  Widget wideOnOrders(
    SalesOrderDetailState state, {
    int tab = 1,
    Widget? overlay,
  }) {
    final searchCtrl = TextEditingController();
    return LayoutBuilder(
      builder: (context, box) => Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Row(
              children: [
                const SizedBox(width: 84),
                Expanded(
                  child: SalesOrderListWide(
                    state: _bg(),
                    now: t5f5NowUtc,
                    searchController: searchCtrl,
                    onSearchChanged: (_) {},
                    onSearchSubmitted: (_) {},
                    onClearSearch: _noop,
                    onPreset: (_) {},
                    onOpenFilters: _noop,
                    onApplyFilters: (_) {},
                    onRefresh: () async {},
                    onRetry: _noop,
                    onLoadMore: _noop,
                    onClearFilters: _noop,
                    onOpenOrder: (_) {},
                    onCreateOrder: _noop,
                    onBlockedBack: _noop,
                  ),
                ),
              ],
            ),
            ColoredBox(
              color: VColors.neutral900.withValues(alpha: 0.48),
              child: Padding(
                padding: const EdgeInsets.all(VSpacing.space4),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 900,
                      maxHeight: box.maxHeight * 0.92,
                    ),
                    child: SalesOrderDetailWide(
                      state: state,
                      selectedTab: tab,
                      onTab: (_) {},
                      onClose: _noop,
                      onOpenActions: _noop,
                      onReturnExchange: _noop,
                      onCancel: _noop,
                      onOpenPaymentDebt: _noop,
                      onOpenReturnList: _noop,
                      onOpenHistory: _noop,
                      onOpenReceipt: _noop,
                      onOpenCustomerReceivable: state.core?.customerId != null ? _noop : null,
                      onRetryPayment: _noop,
                      onRetryHistory: _noop,
                      onRetryCancellation: _noop,
                      onRetryLoad: _noop,
                    ),
                  ),
                ),
              ),
            ),
            if (overlay != null)
              ColoredBox(
                color: VColors.neutral900.withValues(alpha: 0.48),
                child: Center(child: overlay),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> shot(
    WidgetTester tester,
    String name,
    int width,
    Widget home, {
    Future<void> Function(WidgetTester)? after,
    int ticks = 4,
  }) async {
    tester.view.physicalSize = _sizeFor(width);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: VTheme.lightTheme,
        home: home,
      ),
    );
    await _pump(tester);
    if (after != null) {
      await after(tester);
      await _pump(tester, ticks: ticks);
    }
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$outDir/flutter-$name-$width.png'),
    );
  }

  Future<void> scrollToEnd(WidgetTester tester, Type host) async {
    final scrollable = find.descendant(
      of: find.byType(host),
      matching: find.byType(Scrollable),
    );
    final target = scrollable.evaluate().length > 1 ? scrollable.at(1) : scrollable.first;
    final st = tester.state<ScrollableState>(target);
    st.position.jumpTo(st.position.maxScrollExtent);
  }

  Future<void> Function(WidgetTester) inDetail(
    void Function(BuildContext ctx) open,
    Type host,
  ) {
    return (t) async {
      open(t.element(find.byType(host)));
    };
  }

  // ---------------------------------------------------------------- SG-09
  for (final e in _detailCases.entries) {
    final c = e.value;
    testWidgets('${e.key}-390', (tester) async {
      await shot(
        tester,
        e.key,
        390,
        narrowDetail(c.state, tab: c.tab),
        after: e.key == 'detail-sheet__actions' || e.key == 'detail-sheet__actions-unpaid'
            ? inDetail((ctx) {
                final paid = (c.state.payment?.paidTotalMinor ?? 0) > 0;
                showSalesOrderActionsSheet(
                  ctx,
                  canReturnExchange: true,
                  canCancel: !paid,
                  cancelDisabledReason: paid ? 'Đơn đã có thanh toán, vui lòng đổi/trả' : null,
                );
              }, SalesOrderDetailNarrow)
            : (c.scrollEnd ? (t) => scrollToEnd(t, SalesOrderDetailNarrow) : null),
      );
    });
    testWidgets('${e.key}-1280', (tester) async {
      await shot(
        tester,
        e.key,
        1280,
        wideOnOrders(c.state, tab: c.tab),
        after: c.scrollEnd ? (t) => scrollToEnd(t, SalesOrderDetailWide) : null,
      );
    });
  }

  for (final e in _toasts.entries) {
    final (title, message, type) = e.value;
    void open(BuildContext ctx) => showSalesToast(ctx, title: title, message: message, type: type);
    testWidgets('${e.key}-390', (tester) async {
      await shot(
        tester,
        e.key,
        390,
        narrowDetail(_paid),
        after: inDetail(open, SalesOrderDetailNarrow),
        ticks: 3,
      );
    });
    testWidgets('${e.key}-1280', (tester) async {
      await shot(
        tester,
        e.key,
        1280,
        wideOnOrders(_paid),
        after: inDetail(open, SalesOrderDetailWide),
        ticks: 3,
      );
    });
  }

  testWidgets('detail-sheet__receipt-390', (tester) async {
    await shot(
      tester,
      'detail-sheet__receipt',
      390,
      narrowDetail(_paid),
      after: inDetail(
        (ctx) => showSalesResultReceiptSheet(
          ctx,
          subtitle: 'PBH-000130 · Đơn DH-000130',
        ),
        SalesOrderDetailNarrow,
      ),
    );
  });

  testWidgets('detail-sheet__receipt-1280', (tester) async {
    await shot(
      tester,
      'detail-sheet__receipt',
      1280,
      wideOnOrders(_paid),
      after: inDetail(
        (ctx) => showSalesReceiptDialog(
          ctx,
          document: t5f4SampleReceipt().document,
          onPrint: () async {},
          onShare: () async {},
          preview: _fakePdfBox,
        ),
        SalesOrderDetailWide,
      ),
    );
  });

  testWidgets('result-sheet__actions-390', (tester) async {
    final cubit = SalesTransactionResultCubit(
      idempotencyKey: 'k-1',
      storeId: 'store-1',
      salesOrderId: 'order-1',
      checkoutRepository: FakeSalesCheckoutRepository(),
      orderRepository: FakeSalesOrderRepository(),
      paymentRepository: FakeSalesPaymentRepository(),
      receiptRepository: FakeSalesReceiptRepository(),
    );
    addTearDown(cubit.close);
    await shot(
      tester,
      'result-sheet__actions',
      390,
      Scaffold(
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
        body: SalesResultNarrow(
          state: t5f4ResultState('result__paid'),
          cubit: cubit,
          onViewOrderDetail: _noop,
        ),
        bottomNavigationBar: const SalesTransactionResultActionBar(
          onGoHome: _noop,
          onCreateNewOrder: _noop,
          isErrorState: false,
          onRetryLoad: _noop,
        ),
      ),
      after: inDetail(
        (ctx) => showSalesResultReceiptSheet(
          ctx,
          subtitle: 'PBH-000130 · Đơn DH-000130',
        ),
        SalesResultNarrow,
      ),
    );
  });

  // ---------------------------------------------------------------- SG-09b
  for (final e in _payCases.entries) {
    final (bg, pay) = e.value;
    final vm = bg.core!;
    for (final width in const [390, 1280, 1024]) {
      if (width == 1024 && e.key != 'payment-debt__returned') continue;
      testWidgets('${e.key}-$width', (tester) async {
        await shot(
          tester,
          e.key,
          width,
          width == 390
              ? SalesOrderPaymentDebtNarrow(
                  orderNumber: vm.orderNumber,
                  customerName: vm.customerName,
                  payment: pay,
                )
              : wideOnOrders(
                  bg,
                  overlay: SalesOrderPaymentDebtWide(
                    orderNumber: vm.orderNumber,
                    customerName: vm.customerName,
                    payment: pay,
                    onBack: _noop,
                    onClose: _noop,
                    onOpenCounterpart: (_) {},
                  ),
                ),
        );
      });
    }
  }

  // ---------------------------------------------------------------- SG-09c
  for (final e in _historyCases.entries) {
    final (bg, history) = e.value;
    final vm = bg.core!;
    testWidgets('${e.key}-390', (tester) async {
      await shot(
        tester,
        e.key,
        390,
        SalesOrderHistoryNarrow(
          orderNumber: vm.orderNumber,
          customerName: vm.customerName,
          history: history,
          fallbackActorName: 'Phạm Thu Hà',
        ),
      );
    });
    testWidgets('${e.key}-1280', (tester) async {
      await shot(
        tester,
        e.key,
        1280,
        wideOnOrders(
          bg,
          overlay: SalesOrderHistoryWide(
            orderNumber: vm.orderNumber,
            customerName: vm.customerName,
            history: history,
            fallbackActorName: 'Phạm Thu Hà',
            onBack: _noop,
            onClose: _noop,
          ),
        ),
      );
    });
  }

  // ---------------------------------------------------------------- SG-09d
  for (final e in _returnCases.entries) {
    testWidgets('${e.key}-390', (tester) async {
      await shot(
        tester,
        e.key,
        390,
        SalesOrderReturnListNarrow(
          orderId: 'o1',
          orderNumber: 'DH-000130',
          customerName: 'Nguyễn Văn Hùng',
          returns: e.value,
          onOpenReturnDetail: (_) {},
        ),
      );
    });
    testWidgets('${e.key}-1280', (tester) async {
      await shot(
        tester,
        e.key,
        1280,
        wideOnOrders(
          _returned,
          overlay: SalesOrderReturnListWide(
            orderId: 'o1',
            orderNumber: 'DH-000130',
            customerName: 'Nguyễn Văn Hùng',
            returns: e.value,
            onOpenReturnDetail: (_) {},
            onBack: _noop,
            onClose: _noop,
          ),
        ),
      );
    });
  }

  // ---------------------------------------------------------------- SG-10
  final cancelCases = <String, Future<void> Function(WidgetTester)?>{
    'cancel__default': null,
    'cancel__typed': (t) async {
      await t.tap(find.text('Lý do khác'));
      await t.pump();
      await t.enterText(
        find.byKey(const Key('input_cancel_reason')),
        'Khách đặt nhầm, sẽ lên đơn mới',
      );
    },
    'cancel__submitting': (t) async {
      await t.tap(find.text('Tạo trùng đơn'));
      await t.pump();
      await t.tap(find.byKey(const Key('btn_cancel_sheet_confirm')));
    },
    'cancel__toast-failed': (t) async {
      await t.tap(find.text('Tạo trùng đơn'));
      await t.pump();
      await t.tap(find.byKey(const Key('btn_cancel_sheet_confirm')));
    },
  };
  for (final e in cancelCases.entries) {
    for (final width in const [390, 1280]) {
      testWidgets('${e.key}-$width', (tester) async {
        final pending = Completer<String?>();
        addTearDown(() {
          if (!pending.isCompleted) pending.complete(null);
        });
        Future<String?> onConfirm(String _) => switch (e.key) {
          'cancel__submitting' => pending.future,
          'cancel__toast-failed' => Future.value(
            'Đơn đã có phiếu đổi/trả nên không thể hủy.',
          ),
          _ => Future.value(null),
        };
        final host = width == 390 ? SalesOrderDetailNarrow : SalesOrderDetailWide;
        await shot(
          tester,
          e.key,
          width,
          width == 390 ? narrowDetail(_unpaid) : wideOnOrders(_unpaid),
          after: (t) async {
            showSalesOrderCancelDialog(
              t.element(find.byType(host)),
              vm: t5f6OrderO2(),
              onConfirm: onConfirm,
            );
            await _pump(t);
            await e.value?.call(t);
          },
        );
      });
    }
  }

  // ---------------------------------------------------- bề ngang khác (Q5, Q9)
  testWidgets('detail__paid-1024', (tester) async {
    await shot(tester, 'detail__paid', 1024, wideOnOrders(_paid));
  });
  testWidgets('detail__paid-900', (tester) async {
    await shot(tester, 'detail__paid', 900, narrowDetail(_paid));
  });
}
