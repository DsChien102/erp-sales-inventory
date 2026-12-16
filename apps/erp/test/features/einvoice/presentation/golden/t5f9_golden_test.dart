// T5-F9 Task 9 — Golden tests for all 39 prototype cases × 390 / 1280 + extra cases.
// Run: cd apps/erp && flutter test test/features/einvoice/presentation/golden/t5f9_golden_test.dart --update-goldens
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/einvoice/data/einvoice_errors.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/logic/invoice_delivery_history_state.dart';
import 'package:erp/features/einvoice/logic/order_einvoice_idempotency_key_factory.dart';
import 'package:erp/features/einvoice/logic/order_einvoice_view.dart';
import 'package:erp/features/einvoice/logic/order_invoice_delivery_cubit.dart';
import 'package:erp/features/einvoice/presentation/widgets/invoice_delivery_history_view.dart';
import 'package:erp/features/einvoice/presentation/widgets/invoice_documents_action_sheet.dart';
import 'package:erp/features/einvoice/presentation/widgets/order_einvoice_section.dart';
import 'package:erp/features/einvoice/presentation/widgets/issue_invoice_confirmation_sheet.dart';
import 'package:erp/features/einvoice/presentation/widgets/post_issue_einvoice_action_sheet.dart';
import 'package:erp/features/einvoice/presentation/widgets/pre_issue_einvoice_action_sheet.dart';
import 'package:erp/features/einvoice/presentation/widgets/resend_invoice_sheet.dart';
import 'package:erp/features/einvoice/presentation/widgets/send_invoice_sheet.dart';
import 'package:erp/features/sales/logic/sales_order_detail_state.dart';
import 'package:erp/features/sales/logic/sales_order_list_state.dart';
import 'package:erp/features/sales/logic/sales_transaction_result_cubit.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_detail_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_detail_parts.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_detail_wide.dart';
import 'package:erp/features/sales/presentation/widgets/orders/sales_order_list_wide.dart';
import 'package:erp/features/sales/presentation/widgets/result/sales_result_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/result/sales_result_wide.dart';
import 'package:erp/features/sales/presentation/widgets/sales_transaction_result_action_bar.dart';
import 'package:erp/features/sales/presentation/widgets/web/sales_web_doc_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../receivable/presentation/receivable_test_harness.dart' show loadInterFont, repoRoot;
import '../../../sales/support/fake_sales_checkout_repository.dart';
import '../../../sales/support/fake_sales_order_repository.dart';
import '../../../sales/support/fake_sales_payment_repository.dart';
import '../../../sales/support/fake_sales_receipt_repository.dart';
import '../../../sales/support/t5f4_sample_checkout.dart';
import '../../../sales/support/t5f5_sample_orders.dart';
import '../../../sales/support/t5f6_sample_detail.dart';
import '../../support/fake_einvoice_configuration_repository.dart';
import '../../support/fake_einvoice_repository.dart';
import '../../support/t5f9_samples.dart';

void _noop() {}

Future<void> _loadExtraFonts() async {
  final rootDir = repoRoot();

  final interDir = Directory(
    '$rootDir/packages/c45_design_system/assets/fonts/ttf_Inter',
  );
  if (interDir.existsSync()) {
    final pkgLoader = FontLoader('packages/c45_design_system/Inter');
    for (final f in interDir.listSync().whereType<File>()) {
      if (!f.path.endsWith('.ttf')) continue;
      final bytes = await f.readAsBytes();
      pkgLoader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await pkgLoader.load();
  }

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

String _goldenPath(String name, int width) =>
    '${repoRoot()}/apps/erp/test/goldens/T5/T5-F9/flutter-$name-$width.png';

SalesOrderDetailState _detailState() => SalesOrderDetailState(
  status: SalesOrderDetailStatus.loaded,
  core: t5f6OrderO1(),
  payment: t5f6PayPaid,
  paymentStatus: SalesOrderDetailSectionStatus.loaded,
  history: t5f6HistoryDefault(),
  historyStatus: SalesOrderDetailSectionStatus.loaded,
  actions: t5f6ActionsPaid,
  actionsStatus: SalesOrderDetailSectionStatus.loaded,
);

Widget _detailDocRow({
  required bool wide,
  required String badgeLabel,
  required VComponentTone badgeTone,
  String subtitle = 'Quản lý HĐĐT',
  bool warn = false,
  VoidCallback? onTap = _noop,
}) {
  return Builder(
    builder: (context) {
      final colors = context.vColors;
      if (wide) {
        return SalesWebDocRow(
          icon: VIcons.fileCheck,
          title: 'Hóa đơn điện tử',
          subtitle: subtitle,
          subtitleColor: warn ? colors.warning : null,
          trailing: VBadge(label: badgeLabel, tone: badgeTone, isSmall: true),
          onTap: onTap,
        );
      }
      return SalesDetailDocRow(
        icon: VIcons.fileCheck,
        title: 'Hóa đơn điện tử',
        subtitle: subtitle,
        subtitleColor: warn ? colors.warning : null,
        extra: VBadge(label: badgeLabel, tone: badgeTone),
        onTap: onTap,
      );
    },
  );
}

Widget _detailBackdrop({
  required bool wide,
  String badgeLabel = 'Chưa phát hành',
  VComponentTone badgeTone = VComponentTone.neutral,
  bool warn = false,
  Widget? eInvoiceSection,
}) {
  final detailState = _detailState();
  final hd =
      eInvoiceSection ??
      _detailDocRow(
        wide: wide,
        badgeLabel: badgeLabel,
        badgeTone: badgeTone,
        subtitle: warn ? 'Chưa đủ thông tin' : 'Quản lý HĐĐT',
        warn: warn,
      );
  if (!wide) {
    return SalesOrderDetailNarrow(
      state: detailState,
      selectedTab: 0,
      onTab: (_) {},
      onClose: _noop,
      onOpenActions: _noop,
      onReturnExchange: _noop,
      onCancel: _noop,
      onOpenPaymentDebt: _noop,
      onOpenReturnList: _noop,
      onOpenHistory: _noop,
      onOpenReceipt: _noop,
      eInvoiceSection: hd,
      onRetryPayment: _noop,
      onRetryHistory: _noop,
      onRetryCancellation: _noop,
      onRetryLoad: _noop,
    );
  }
  final searchCtrl = TextEditingController();
  const scrim = Color(0x7A0E1116);
  return Scaffold(
    body: Stack(
      fit: StackFit.expand,
      children: [
        SalesOrderListWide(
          state: SalesOrderListLoaded(
            items: t5f5SampleOrders(),
            hasMore: true,
            nextCursor: 'c2',
            requestGeneration: 1,
            totalMatching: 128,
            tabCounts: t5f5DefaultTabCounts,
          ),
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
        ColoredBox(
          color: scrim,
          child: Center(
            child: SalesOrderDetailWide(
              state: detailState,
              selectedTab: 0,
              onTab: (_) {},
              onClose: _noop,
              onOpenActions: _noop,
              onReturnExchange: _noop,
              onCancel: _noop,
              onOpenPaymentDebt: _noop,
              onOpenReturnList: _noop,
              onOpenHistory: _noop,
              onOpenReceipt: _noop,
              eInvoiceSection: hd,
              onRetryPayment: _noop,
              onRetryHistory: _noop,
              onRetryCancellation: _noop,
              onRetryLoad: _noop,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _overlayHost({
  required bool wide,
  required Widget overlay,
  String? sheetTitle,
  String badgeLabel = 'Chưa phát hành',
  VComponentTone badgeTone = VComponentTone.neutral,
  bool warn = false,
}) {
  const scrim = Color(0x7A0E1116);
  final backdrop = _detailBackdrop(
    wide: wide,
    badgeLabel: badgeLabel,
    badgeTone: badgeTone,
    warn: warn,
  );
  return Stack(
    fit: StackFit.expand,
    children: [
      backdrop,
      ColoredBox(
        color: scrim,
        child: wide
            ? Center(child: overlay)
            // Khung sheet thật (VBottomSheet như showVBottomSheet): tay nắm, tiêu đề + vạch (HD-09 / HD-10, Q6).
            : Align(
                alignment: Alignment.bottomCenter,
                child: VBottomSheet(title: sheetTitle, child: overlay),
              ),
      ),
    ],
  );
}

Future<void> _shoot(
  WidgetTester tester,
  String name,
  int width,
  Widget child, {
  bool settle = false,
  Future<void> Function(WidgetTester tester)? act,
}) async {
  final size = width >= 1024 ? const Size(1280, 800) : const Size(390, 844);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: VTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      // Ca màn chủ (settle) giữ ticker: OrderEInvoicePollingHost coi TickerMode tắt là
      // "đang ẩn" và không tải projection.
      home: TickerMode(
        enabled: settle,
        child: child is Scaffold ? child : Scaffold(body: child),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  if (settle) {
    // Chờ OrderEInvoiceSection tải xong projection / readiness (fake repo trả qua microtask).
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  if (act != null) {
    await act(tester);
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile(_goldenPath(name, width)),
  );
}

Future<OrderInvoiceDeliveryCubit> _makeDeliveryCubit(
  SendInvoiceSheetContextDto ctx, {
  String? caseName,
}) async {
  final repo = FakeEInvoiceRepository(sendContext: ctx);
  // Ca gửi cần trạng thái thật: đang gửi = giữ lệnh send; lỗi = send ném lỗi.
  if (caseName != null && caseName.endsWith('__submitting')) {
    repo.holdOn['send'] = Completer<void>();
  }
  if (caseName != null && caseName.endsWith('__snack-error')) {
    repo.throwOn['send'] = const AppException(EInvoiceErrorCodes.systemError);
  }
  final cubit = OrderInvoiceDeliveryCubit(
    salesOrderId: 'o1',
    repository: repo,
    idempotencyKeyFactory: const OrderEInvoiceIdempotencyKeyFactory(),
  );
  await cubit.loadContext();
  return cubit;
}

/// Trang đứng trên một route khác (như khi đẩy từ sheet) để app bar có nút quay lại.
Widget _pushedPage(Widget page) => Navigator(
  pages: [
    const MaterialPage<void>(child: SizedBox.shrink()),
    MaterialPage<void>(child: page),
  ],
  onDidRemovePage: (_) {},
);

/// Thao tác để tới đúng trạng thái prototype cho ca HD-11 / HD-12.
Future<void> Function(WidgetTester)? _deliveryAct(String caseName) {
  if (caseName == 'hd-send__invalid') {
    return (t) => t.enterText(
      find.byKey(const Key('field_recipient_email')),
      'hung.nguyen@gmail',
    );
  }
  if (caseName == 'hd-resend__invalid') {
    return (t) async {
      await t.tap(find.byKey(const Key('radio_recipient_other')));
      await t.pump();
      await t.enterText(
        find.byKey(const Key('field_recipient_email')),
        'nvhung.shop@',
      );
    };
  }
  if (caseName.endsWith('__submitting') || caseName.endsWith('__snack-error')) {
    return (t) => t.tap(find.byKey(const Key('action_send_invoice')));
  }
  return null;
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadInterFont();
    await _loadExtraFonts();
  });

  // 1. Detail host (SG-09 dựng OrderEInvoiceSection thật + rowBuilder như sales_order_detail_page.dart)
  final detailCases = <String, OrderInvoiceProjectionDto>{
    'detail__paid-end': const OrderInvoiceProjectionDto(
      salesOrderId: 'order-1',
      issuanceDisplayState: IssuanceDisplayState.notIssued,
      actions: [OrderInvoiceAction.issue],
    ),
    'detail__hd-processing': const OrderInvoiceProjectionDto(
      salesOrderId: 'order-1',
      issuanceDisplayState: IssuanceDisplayState.processing,
      actions: [],
    ),
    'detail__hd-issued': const OrderInvoiceProjectionDto(
      salesOrderId: 'order-1',
      issuanceDisplayState: IssuanceDisplayState.issued,
      deliveryDisplayState: DeliveryDisplayState.sent,
      actions: [OrderInvoiceAction.view],
    ),
    'detail__hd-failed': const OrderInvoiceProjectionDto(
      salesOrderId: 'order-1',
      issuanceDisplayState: IssuanceDisplayState.failed,
      actions: [OrderInvoiceAction.retryIssue],
    ),
  };
  for (final entry in detailCases.entries) {
    for (final w in [390, 1280]) {
      testWidgets('${entry.key} $w', (tester) async {
        final wide = w >= 1024;
        final section = OrderEInvoiceSection(
          key: const Key('btn_sg08_einvoice'),
          salesOrderId: 'order-1',
          orderVersion: 1,
          orderCode: 'DH-000130',
          orderTotalFormatted: '441.000đ',
          customerLabel: 'Nguyễn Văn Hùng',
          initialProjection: entry.value,
          hasLoadedInitialProjection: true,
          repository: FakeEInvoiceRepository(projection: entry.value),
          configurationRepository: FakeEInvoiceConfigurationRepository(),
          rowBuilder: (ctx, view, onTap) => _detailDocRow(
            wide: wide,
            badgeLabel: view.badgeLabel,
            badgeTone: view.badgeTone,
            subtitle: view.subtitle,
            warn: view.subtitleWarn,
            onTap: onTap,
          ),
        );
        await _shoot(
          tester,
          entry.key,
          w,
          _detailBackdrop(wide: wide, eInvoiceSection: section),
          settle: true,
        );
      });
    }
  }

  // 2. Result host (fallback + buyer + issued) — khung giống t5f4_checkout_golden_test.dart:348-391
  final resultCases = <String, FakeEInvoiceRepository? Function()>{
    'result__hd-fallback': () => null,
    'result__hd-buyer': () => FakeEInvoiceRepository(
      projection: const OrderInvoiceProjectionDto(
        salesOrderId: 'order-1',
        issuanceDisplayState: IssuanceDisplayState.notIssued,
        actions: [OrderInvoiceAction.issue],
      ),
      readiness: const IssuanceReadinessDto(
        level: IssuanceReadinessLevel.notReady,
        blockers: [
          ReadinessBlockerDto(
            code: 'BUYER_DATA_INCOMPLETE',
            message: 'Missing tax code',
          ),
        ],
        warnings: [],
        buyerCompletionState: BuyerCompletionStatus.open,
      ),
    ),
    'result__hd-issued': () => FakeEInvoiceRepository(
      projection: const OrderInvoiceProjectionDto(
        salesOrderId: 'order-1',
        issuanceDisplayState: IssuanceDisplayState.issued,
        deliveryDisplayState: DeliveryDisplayState.sent,
        actions: [OrderInvoiceAction.view],
      ),
    ),
  };
  for (final entry in resultCases.entries) {
    for (final w in [390, 1280]) {
      testWidgets('${entry.key} $w', (tester) async {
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
        // hd-issued không có ảnh proto: dùng mẫu khách thường của F4.
        final st = t5f4ResultState(
          entry.key == 'result__hd-issued' ? 'result__paid' : entry.key,
        );
        final repo = entry.value();
        final cfg = repo == null ? null : FakeEInvoiceConfigurationRepository();
        final Widget screen = w >= 1024
            ? Scaffold(
                body: SalesResultWide(
                  state: st,
                  cubit: cubit,
                  onViewOrderDetail: _noop,
                  onGoHome: _noop,
                  onCreateNewOrder: _noop,
                  eInvoiceRepository: repo,
                  eInvoiceConfigurationRepository: cfg,
                ),
              )
            : Scaffold(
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
                  state: st,
                  cubit: cubit,
                  onViewOrderDetail: _noop,
                  eInvoiceRepository: repo,
                  eInvoiceConfigurationRepository: cfg,
                ),
                bottomNavigationBar: SalesTransactionResultActionBar(
                  onGoHome: _noop,
                  onCreateNewOrder: _noop,
                  isErrorState: false,
                  onRetryLoad: _noop,
                ),
              );
        await _shoot(tester, entry.key, w, screen, settle: true);
      });
    }
  }

  // 3. HD-07 pre-issue (9 proto + 1 extra)
  final preCases = <String, PreIssueSheetState>{
    'hd-pre-issue__default': const PreIssueSheetState(),
    'hd-pre-issue__preview-loading': const PreIssueSheetState(isPreviewLoading: true),
    'hd-pre-issue__buyer-not-ready': const PreIssueSheetState(
      isBuyerNotReady: true,
      showBuyerCorrection: true,
    ),
    'hd-pre-issue__buyer-no-partner': const PreIssueSheetState(
      isBuyerNotReady: true,
      showBuyerCorrection: false,
    ),
    'hd-pre-issue__buyer-walk-in': const PreIssueSheetState(
      isBuyerNotReady: true,
      showBuyerCorrection: false,
    ),
    'hd-pre-issue__not-connected': const PreIssueSheetState(isProviderConnected: false),
    'hd-pre-issue__preview-unsupported': const PreIssueSheetState(isPreviewSupported: false),
    'hd-pre-issue__failed-provider': const PreIssueSheetState(
      isFailed: true,
      failureCode: 'PROVIDER_REJECTED',
      lastFailureMessage: T5F9Samples.providerRejectionMessage,
    ),
    'hd-pre-issue__failed-integrity': const PreIssueSheetState(
      isFailed: true,
      failureCode: 'COMMAND_INTEGRITY',
    ),
    'hd-pre-issue__failed-generic': const PreIssueSheetState(isFailed: true),
  };
  for (final entry in preCases.entries) {
    for (final w in [390, 1280]) {
      final wide = w >= 1024;
      testWidgets('${entry.key} $w', (tester) async {
        final s = entry.value;
        final overlay = wide
            ? PreIssueEInvoiceDialogBody(
                state: s,
                orderCode: T5F9Samples.orderCode,
                orderTotalFormatted: T5F9Samples.orderTotalFormatted,
                customerLabel: T5F9Samples.customerLabel,
              )
            : PreIssueEInvoiceActionSheet(
                state: s,
                orderCode: T5F9Samples.orderCode,
              );
        await _shoot(
          tester,
          entry.key,
          w,
          _overlayHost(
            wide: wide,
            overlay: overlay,
            badgeLabel: s.isFailed ? 'Phát hành lỗi' : 'Chưa phát hành',
            badgeTone: s.isFailed ? VComponentTone.danger : VComponentTone.neutral,
            warn: s.isBuyerNotReady,
          ),
        );
      });
    }
  }

  // 4. HD-08 confirm
  for (final entry in {
    'hd-confirm__default': T5F9Samples.confirmHsm,
    'hd-confirm__mtt': T5F9Samples.confirmMtt,
  }.entries) {
    for (final w in [390, 1280]) {
      final wide = w >= 1024;
      testWidgets('${entry.key} $w', (tester) async {
        final overlay = wide
            ? IssueInvoiceConfirmationDialogBody(summary: entry.value)
            : IssueInvoiceConfirmationSheet(summary: entry.value);
        await _shoot(tester, entry.key, w, _overlayHost(wide: wide, overlay: overlay));
      });
    }
  }

  // 5. HD-09 post-issue (+ inline error extra)
  final postCases = <String, ({PostIssueSheetState state, String? err})>{
    'hd-post-issue__not-sent': (state: const PostIssueSheetState(), err: null),
    'hd-post-issue__sent': (
      state: const PostIssueSheetState(deliveryStatus: DeliveryDisplayState.sent),
      err: null,
    ),
    'hd-post-issue__sending': (
      state: const PostIssueSheetState(deliveryStatus: DeliveryDisplayState.sending),
      err: null,
    ),
    'hd-post-issue__failed': (
      state: const PostIssueSheetState(deliveryStatus: DeliveryDisplayState.failed),
      err: null,
    ),
    'hd-post-issue__unknown': (
      state: const PostIssueSheetState(
        deliveryStatus: DeliveryDisplayState.unknown,
        hasSecondaryAttention: true,
      ),
      err: null,
    ),
    'hd-post-issue__pending': (
      state: const PostIssueSheetState(
        deliveryStatus: DeliveryDisplayState.sent,
        isDeliveryPending: true,
      ),
      err: null,
    ),
    'hd-post-issue__official-loading': (
      state: const PostIssueSheetState(isOfficialViewLoading: true),
      err: null,
    ),
    'hd-post-issue__inline-error': (
      state: const PostIssueSheetState(),
      err: 'Không thể mở hóa đơn chính thức lúc này. Vui lòng thử lại.',
    ),
  };
  for (final entry in postCases.entries) {
    for (final w in [390, 1280]) {
      final wide = w >= 1024;
      testWidgets('${entry.key} $w', (tester) async {
        final overlay = wide
            ? PostIssueEInvoiceDialogBody(
                state: entry.value.state,
                inlineError: entry.value.err,
                orderCode: T5F9Samples.orderCode,
                orderTotalFormatted: T5F9Samples.orderTotalFormatted,
                customerLabel: T5F9Samples.customerLabel,
                invoiceNumber: T5F9Samples.invoiceNumber,
                invoiceSeries: T5F9Samples.invoiceSeries,
                issuedAt: T5F9Samples.issuedAt,
                onViewOfficial: _noop,
                onDownloadPdf: _noop,
                onDownloadXml: _noop,
              )
            : PostIssueEInvoiceActionSheet(
                state: entry.value.state,
                inlineError: entry.value.err,
              );
        await _shoot(
          tester,
          entry.key,
          w,
          _overlayHost(
            wide: wide,
            overlay: overlay,
            sheetTitle: wide ? null : 'Hóa đơn điện tử',
            badgeLabel: 'Đã phát hành',
            badgeTone: VComponentTone.success,
          ),
        );
      });
    }
  }

  // 6. HD-10 documents
  for (final entry in {
    'hd-documents__idle': InvoiceDocumentsSheetState.idle,
    'hd-documents__loading-pdf': InvoiceDocumentsSheetState.loadingPdf,
    'hd-documents__loading-xml': InvoiceDocumentsSheetState.loadingXml,
  }.entries) {
    for (final w in [390, 1280]) {
      final wide = w >= 1024;
      testWidgets('${entry.key} $w', (tester) async {
        final overlay = wide
            ? PostIssueEInvoiceDialogBody(
                documentsState: entry.value,
                orderCode: T5F9Samples.orderCode,
                orderTotalFormatted: T5F9Samples.orderTotalFormatted,
                customerLabel: T5F9Samples.customerLabel,
                invoiceNumber: T5F9Samples.invoiceNumber,
                invoiceSeries: T5F9Samples.invoiceSeries,
                issuedAt: T5F9Samples.issuedAt,
                onViewOfficial: _noop,
                onDownloadPdf: _noop,
                onDownloadXml: _noop,
              )
            : InvoiceDocumentsActionSheet(state: entry.value);
        await _shoot(
          tester,
          entry.key,
          w,
          _overlayHost(
            wide: wide,
            overlay: overlay,
            sheetTitle: wide ? null : 'Tài liệu hóa đơn điện tử',
            badgeLabel: 'Đã phát hành',
            badgeTone: VComponentTone.success,
          ),
        );
      });
    }
  }

  // 7. HD-11 send
  final sendCases = <String, SendInvoiceSheetContextDto>{
    'hd-send__suggested': const SendInvoiceSheetContextDto(
      mode: SendInvoiceSheetMode.send,
      suggestedEmail: T5F9Samples.profileEmail,
      suggestedEmailSource: DeliveryRecipientSource.currentPartnerProfile,
      history: [],
      operationLocked: false,
      displayState: DeliveryDisplayState.notSent,
    ),
    'hd-send__last-used': const SendInvoiceSheetContextDto(
      mode: SendInvoiceSheetMode.send,
      suggestedEmail: T5F9Samples.otherEmail,
      suggestedEmailSource: DeliveryRecipientSource.lastSuccessfulPartnerDelivery,
      history: [],
      operationLocked: false,
      displayState: DeliveryDisplayState.notSent,
    ),
    'hd-send__empty': const SendInvoiceSheetContextDto(
      mode: SendInvoiceSheetMode.send,
      suggestedEmail: null,
      suggestedEmailSource: null,
      history: [],
      operationLocked: false,
      displayState: DeliveryDisplayState.notSent,
    ),
    'hd-send__invalid': const SendInvoiceSheetContextDto(
      mode: SendInvoiceSheetMode.send,
      suggestedEmail: null,
      suggestedEmailSource: null,
      history: [],
      operationLocked: false,
      displayState: DeliveryDisplayState.notSent,
    ),
    'hd-send__submitting': const SendInvoiceSheetContextDto(
      mode: SendInvoiceSheetMode.send,
      suggestedEmail: T5F9Samples.profileEmail,
      suggestedEmailSource: DeliveryRecipientSource.currentPartnerProfile,
      history: [],
      operationLocked: false,
      displayState: DeliveryDisplayState.sending,
    ),
    'hd-send__locked': const SendInvoiceSheetContextDto(
      mode: SendInvoiceSheetMode.send,
      suggestedEmail: T5F9Samples.profileEmail,
      suggestedEmailSource: DeliveryRecipientSource.currentPartnerProfile,
      history: [],
      operationLocked: true,
      displayState: DeliveryDisplayState.sending,
    ),
    'hd-send__snack-error': const SendInvoiceSheetContextDto(
      mode: SendInvoiceSheetMode.send,
      suggestedEmail: T5F9Samples.profileEmail,
      suggestedEmailSource: DeliveryRecipientSource.currentPartnerProfile,
      history: [],
      operationLocked: false,
      displayState: DeliveryDisplayState.notSent,
    ),
  };
  for (final entry in sendCases.entries) {
    for (final w in [390, 1280]) {
      final wide = w >= 1024;
      testWidgets('${entry.key} $w', (tester) async {
        final cubit = await _makeDeliveryCubit(entry.value, caseName: entry.key);
        addTearDown(cubit.close);
        final overlay = BlocProvider.value(
          value: cubit,
          child: OrderInvoiceSendSheet(
            sheetContext: entry.value,
            wide: wide,
            orderCode: T5F9Samples.orderCode,
            invoiceNumber: T5F9Samples.invoiceNumber,
            customerLabel: T5F9Samples.customerLabel,
          ),
        );
        await _shoot(
          tester,
          entry.key,
          w,
          _overlayHost(
            wide: wide,
            overlay: overlay,
            badgeLabel: 'Đã phát hành',
            badgeTone: VComponentTone.success,
          ),
          act: _deliveryAct(entry.key),
        );
      });
    }
  }

  // 8. HD-12 resend
  final resendCases = <String, SendInvoiceSheetContextDto>{
    'hd-resend__default': SendInvoiceSheetContextDto(
      mode: SendInvoiceSheetMode.resend,
      suggestedEmail: T5F9Samples.profileEmail,
      suggestedEmailSource: DeliveryRecipientSource.currentPartnerProfile,
      history: T5F9Samples.deliveries(),
      operationLocked: false,
      displayState: DeliveryDisplayState.unknown,
    ),
    'hd-resend__suggested-profile': SendInvoiceSheetContextDto(
      mode: SendInvoiceSheetMode.resend,
      suggestedEmail: T5F9Samples.profileEmail,
      suggestedEmailSource: DeliveryRecipientSource.currentPartnerProfile,
      history: T5F9Samples.deliveries(),
      operationLocked: false,
      displayState: DeliveryDisplayState.sent,
    ),
    'hd-resend__no-success': SendInvoiceSheetContextDto(
      mode: SendInvoiceSheetMode.resend,
      suggestedEmail: T5F9Samples.profileEmail,
      suggestedEmailSource: DeliveryRecipientSource.currentPartnerProfile,
      history: T5F9Samples.deliveriesNoSuccess(),
      operationLocked: false,
      displayState: DeliveryDisplayState.failed,
    ),
    'hd-resend__invalid': SendInvoiceSheetContextDto(
      mode: SendInvoiceSheetMode.resend,
      suggestedEmail: T5F9Samples.profileEmail,
      suggestedEmailSource: DeliveryRecipientSource.currentPartnerProfile,
      history: T5F9Samples.deliveries(),
      operationLocked: false,
      displayState: DeliveryDisplayState.unknown,
    ),
    'hd-resend__submitting': SendInvoiceSheetContextDto(
      mode: SendInvoiceSheetMode.resend,
      suggestedEmail: T5F9Samples.profileEmail,
      suggestedEmailSource: DeliveryRecipientSource.currentPartnerProfile,
      history: T5F9Samples.deliveries(),
      operationLocked: false,
      displayState: DeliveryDisplayState.sending,
    ),
  };
  for (final entry in resendCases.entries) {
    for (final w in [390, 1280]) {
      final wide = w >= 1024;
      testWidgets('${entry.key} $w', (tester) async {
        final cubit = await _makeDeliveryCubit(entry.value, caseName: entry.key);
        addTearDown(cubit.close);
        final overlay = BlocProvider.value(
          value: cubit,
          child: OrderInvoiceResendSheet(
            sheetContext: entry.value,
            wide: wide,
            orderCode: T5F9Samples.orderCode,
            invoiceNumber: T5F9Samples.invoiceNumber,
            customerLabel: T5F9Samples.customerLabel,
            onViewHistory: (_) {},
          ),
        );
        await _shoot(
          tester,
          entry.key,
          w,
          _overlayHost(
            wide: wide,
            overlay: overlay,
            badgeLabel: 'Đã phát hành',
            badgeTone: VComponentTone.success,
          ),
          act: _deliveryAct(entry.key),
        );
      });
    }
  }

  // 9. HD-13 history (narrow = page, wide = HD-12 dialog per Q19)
  final historyStates = <String, InvoiceDeliveryHistoryState>{
    'hd-history__loaded': InvoiceDeliveryHistoryState(
      status: InvoiceDeliveryHistoryStatus.loaded,
      rows: T5F9Samples.historyRows(),
    ),
    'hd-history__empty': const InvoiceDeliveryHistoryState(
      status: InvoiceDeliveryHistoryStatus.loaded,
      rows: [],
    ),
    'hd-history__error': const InvoiceDeliveryHistoryState(
      status: InvoiceDeliveryHistoryStatus.failure,
      errorMessage: 'Không tải được lịch sử gửi',
    ),
    'hd-history__loading': const InvoiceDeliveryHistoryState(
      status: InvoiceDeliveryHistoryStatus.loading,
    ),
  };
  for (final entry in historyStates.entries) {
    for (final w in [390, 1280]) {
      final wide = w >= 1024;
      testWidgets('${entry.key} $w', (tester) async {
        if (wide) {
          final ctx = SendInvoiceSheetContextDto(
            mode: SendInvoiceSheetMode.resend,
            suggestedEmail: T5F9Samples.profileEmail,
            suggestedEmailSource: DeliveryRecipientSource.currentPartnerProfile,
            history: T5F9Samples.deliveries(),
            operationLocked: false,
            displayState: DeliveryDisplayState.unknown,
          );
          final cubit = await _makeDeliveryCubit(ctx);
          addTearDown(cubit.close);
          await _shoot(
            tester,
            entry.key,
            w,
            _overlayHost(
              wide: true,
              overlay: BlocProvider.value(
                value: cubit,
                child: OrderInvoiceResendSheet(
                  sheetContext: ctx,
                  wide: true,
                  orderCode: T5F9Samples.orderCode,
                  invoiceNumber: T5F9Samples.invoiceNumber,
                  customerLabel: T5F9Samples.customerLabel,
                  onViewHistory: (_) {},
                ),
              ),
              badgeLabel: 'Đã phát hành',
              badgeTone: VComponentTone.success,
            ),
          );
        } else {
          await _shoot(
            tester,
            entry.key,
            w,
            // HD-13 là route đẩy từ sheet (MaterialPageRoute) → có route dưới, app bar hiện ←.
            _pushedPage(
              VPageScaffold(
                title: 'Lịch sử gửi hóa đơn',
                showBackButton: true,
                body: InvoiceDeliveryHistoryView(
                  state: entry.value,
                  orderCode: T5F9Samples.orderCode,
                  invoiceNumber: T5F9Samples.invoiceNumber,
                  onRetry: _noop,
                ),
              ),
            ),
          );
        }
      });
    }
  }
}
