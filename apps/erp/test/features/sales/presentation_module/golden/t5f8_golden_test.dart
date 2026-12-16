// T5-F8 Task 8 — Golden test for all 20 cases × 390 / 1280 + 3 extra widths.
// Run: cd apps/erp && flutter test test/features/sales/presentation_module/golden/t5f8_golden_test.dart --update-goldens
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_order_detail_state.dart';
import 'package:erp/features/sales/logic/sales_order_list_state.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_detail_state.dart';
import 'package:erp/features/sales/logic/sales_return_slip_view.dart';
import 'package:erp/features/sales/presentation/pages/sales_slip_preview_page.dart';
import 'package:erp/features/sales/presentation/support/sales_return_exchange_mapper.dart';
import 'package:erp/features/sales/presentation/support/sales_return_slip_pdf_controller.dart';
import 'package:erp/features/sales/presentation/support/sales_slip_pdf_generator.dart';
import 'package:erp/features/sales/presentation/widgets/common/sales_pdf_preview_scaffold.dart';
import 'package:erp/features/sales/presentation/widgets/common/sales_toast.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_detail_wide.dart';
import 'package:erp/features/sales/presentation/widgets/orders/sales_order_list_wide.dart';
import 'package:erp/features/sales/presentation/widgets/return_detail/sales_return_detail_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/return_detail/sales_return_detail_wide.dart';
import 'package:erp/features/sales/presentation/widgets/return_detail/sales_return_slip_dialog.dart';
import 'package:erp/features/sales/presentation/widgets/return_result/sales_return_result_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/return_result/sales_return_result_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont, repoRoot;
import '../../support/t5f5_sample_orders.dart';
import '../../support/t5f6_sample_detail.dart';
import '../../support/t5f8_sample_slips.dart';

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
    '${repoRoot()}/apps/erp/test/goldens/T5/T5-F8/flutter-$name-$width.png';

SalesReturnExchangeDetailState _state({
  ReturnExchangeDetailDto? dto,
  SalesReturnExchangeDetailStatus status = SalesReturnExchangeDetailStatus.loaded,
  String? screenError,
}) {
  return SalesReturnExchangeDetailState(
    orderId: 'o1',
    returnExchangeId: dto?.result.returnExchangeId ?? 'r2',
    detail: dto == null ? null : SalesReturnExchangeMapper.toDetailVm(dto),
    orderDetail: t5f8SampleOrderDetail(),
    status: status,
    screenError: screenError,
  );
}

SalesReturnSlipPdfController _controller(
  SalesReturnExchangeDetailState state, {
  Future<Uint8List> Function(SalesReturnExchangeDetailState)? generate,
}) {
  return SalesReturnSlipPdfController(
    state: state,
    generate: generate ?? (_) async => Uint8List.fromList([1]),
    printPdf: ({required context, required bytes, required name}) async {},
    sharePdf: ({required context, required bytes, required filename}) async {},
  );
}

Widget _app(Widget home) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'packages/c45_design_system/Inter',
        extensions: [VColorScheme.light],
      ),
      home: home,
    );

Future<void> _pump(WidgetTester tester, {int ticks = 4}) async {
  for (var i = 0; i < ticks; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Static A5 paper mock matching returnSlipPaper layout for golden comparisons.
Widget _fakeSlipPaper(SalesReturnExchangeDetailState state, {double width = 350}) {
  final detail = state.detail!;
  final rows = SalesSlipPdfGenerator.settlementRows(detail.settlementPlan);
  final retLines = returnSlipLines(detail)
      .where((l) => l.kind == ReturnSlipLineKind.ret)
      .toList();
  final excLines = returnSlipLines(detail)
      .where((l) => l.kind == ReturnSlipLineKind.exc)
      .toList();
  final slipTime = detail.confirmedAt ?? detail.completedAt ?? detail.createdAt;
  final ict = slipTime == null ? null : VDateTime.toIct(slipTime);
  final timeText = ict == null
      ? '—'
      : '${ict.day.toString().padLeft(2, '0')}/${ict.month.toString().padLeft(2, '0')}/${ict.year} · ${ict.hour.toString().padLeft(2, '0')}:${ict.minute.toString().padLeft(2, '0')}';

  return Container(
    color: VColors.neutral150,
    alignment: Alignment.topCenter,
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
    child: Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: VColorScheme.light.borderDefault),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: VColorScheme.light.surfaceBrand,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: Text(
                  'LOGO',
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: VColorScheme.light.textBrand,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'MOSAIC RETAIL DEMO',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'CH-01',
                      style: TextStyle(fontSize: 9, color: VColors.neutral500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 16),
          const Center(
            child: Text(
              'PHIẾU ĐỔI/TRẢ',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
          Center(
            child: Text(
              '${detail.referenceNumber}  ·  Đơn DH-000130',
              style: const TextStyle(fontSize: 9, color: VColors.neutral600),
            ),
          ),
          const SizedBox(height: 8),
          _paperRow('Ngày xác nhận', timeText),
          _paperRow('Khách hàng', state.customerLabel),
          _paperRow('Số điện thoại', state.customerPhone),
          const Divider(height: 14),
          const Text(
            'Hàng trả',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          for (final l in retLines) _paperLine(l),
          if (excLines.isNotEmpty) ...[
            const SizedBox(height: 6),
            const Text(
              'Hàng đổi',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            for (final l in excLines) _paperLine(l),
          ],
          const Divider(height: 14),
          for (var i = 0; i < rows.length; i++)
            _paperRow(
              rows[i].$1,
              rows[i].$2,
              bold: i == 0,
              color: i == 0 ? VColorScheme.light.success : null,
            ),
          const Divider(height: 14),
          const Center(
            child: Text(
              'Cảm ơn quý khách!',
              style: TextStyle(fontSize: 9, color: VColors.neutral500),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _paperRow(String l, String v, {bool bold = false, Color? color}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            l,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
              color: bold ? VColorScheme.light.textPrimary : VColors.neutral700,
            ),
          ),
          Text(
            v,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: color ?? VColorScheme.light.textPrimary,
            ),
          ),
        ],
      ),
    );

Widget _paperLine(ReturnSlipLineView l) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.name,
                  style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600),
                ),
                Text(
                  '${l.qtyText} ${l.unitName} × ${MoneyFormatter.formatMinor(l.unitPriceMinor)}',
                  style: const TextStyle(fontSize: 8.5, color: VColors.neutral600),
                ),
              ],
            ),
          ),
          Text(
            MoneyFormatter.formatMinor(l.totalMinor),
            style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );

void _noop() {}

/// Nền giả web (mục "Lệch có chủ đích" + R1 điểm 8): bảng Đơn hàng (mẫu F5)
/// phủ nền 0.48, [withDetail] thêm hộp chi tiết 900 đơn "Sau đổi/trả" (mẫu
/// F6, như `t5f6_detail_golden_test.dart`), rồi [dialog] (SG-15 hộp 640) phủ
/// thêm một lớp — như prototype `main.js:302-318`.
Widget _ordersBackdrop({bool withDetail = true, Widget? dialog}) {
  final searchCtrl = TextEditingController();
  const scrim = Color(0x7A0E1116); // rgba(14,17,22,.48)
  final detailState = SalesOrderDetailState(
    status: SalesOrderDetailStatus.loaded,
    core: t5f6OrderO1(returned: true),
    payment: t5f6PayReturned,
    paymentStatus: SalesOrderDetailSectionStatus.loaded,
    history: t5f6HistoryReturned(),
    historyStatus: SalesOrderDetailSectionStatus.loaded,
    actions: t5f6ActionsPaid,
    actionsStatus: SalesOrderDetailSectionStatus.loaded,
  );
  return LayoutBuilder(
    builder: (context, box) => Scaffold(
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
          if (withDetail)
            ColoredBox(
              color: scrim,
              child: Padding(
                padding: const EdgeInsets.all(VSpacing.space4),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 900,
                      maxHeight: box.maxHeight * 0.92,
                    ),
                    child: SalesOrderDetailWide(
                      state: detailState,
                      selectedTab: 1,
                      onTab: (_) {},
                      onClose: _noop,
                      onOpenActions: _noop,
                      onReturnExchange: _noop,
                      onCancel: _noop,
                      onOpenPaymentDebt: _noop,
                      onOpenReturnList: _noop,
                      onOpenHistory: _noop,
                      onOpenReceipt: _noop,
                      onOpenCustomerReceivable: _noop,
                      onRetryPayment: _noop,
                      onRetryHistory: _noop,
                      onRetryCancellation: _noop,
                      onRetryLoad: _noop,
                    ),
                  ),
                ),
              ),
            ),
          if (dialog != null)
            ColoredBox(
              color: withDetail ? const Color(0x330E1116) : scrim,
              child: Padding(
                padding: const EdgeInsets.all(VSpacing.space4),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 640,
                      maxHeight: box.maxHeight * 0.9,
                    ),
                    child: dialog,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// SG-15 hộp 640 trên bảng + hộp chi tiết.
Widget _wideBackdrop(Widget dialog) => _ordersBackdrop(dialog: dialog);

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadInterFont();
    await _loadExtraFonts();
  });

  // ---- SG-14 Result ----
  final resultCases = <(String, SalesReturnExchangeDetailState)>[
    ('return-result__collect', _state(dto: t5f8CollectSlip())),
    ('return-result__refund', _state(dto: t5f8RefundSlip())),
    ('return-result__offset', _state(dto: t5f8OffsetSlip())),
    (
      'return-result__processing',
      _state(dto: t5f8CollectSlip(status: ReturnExchangeStatus.processing)),
    ),
    (
      'return-result__loading',
      _state(status: SalesReturnExchangeDetailStatus.loading),
    ),
    (
      'return-result__failure',
      _state(
        status: SalesReturnExchangeDetailStatus.failure,
        screenError: 'Không tải được chi tiết phiếu.',
      ),
    ),
    (
      'return-result__not-found',
      _state(
        status: SalesReturnExchangeDetailStatus.notFound,
        screenError: 'Phiếu không tồn tại.',
      ),
    ),
    (
      'return-result__pending',
      _state(
        status: SalesReturnExchangeDetailStatus.projectionPending,
        screenError: 'Phiếu đang được cập nhật.',
      ),
    ),
  ];

  for (final (name, st) in resultCases) {
    testWidgets('golden $name 390', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = _controller(st);
      addTearDown(ctrl.dispose);

      await tester.pumpWidget(
        _app(
          SalesReturnResultNarrow(
            state: st,
            controller: ctrl,
            onGoHome: () {},
            onViewOrderDetail: () {},
            onViewSlip: () {},
            onRetry: () {},
            onViewCustomerReceivable: () {},
          ),
        ),
      );
      await _pump(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath(name, 390)),
      );
    });

    testWidgets('golden $name 1280', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _app(
          SalesReturnResultWide(
            state: st,
            onGoHome: () {},
            onViewOrderDetail: () {},
            onViewSlipDetail: () {},
            onRetry: () {},
            onViewCustomerReceivable: () {},
          ),
        ),
      );
      await _pump(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath(name, 1280)),
      );
    });
  }

  // Extra widths for SG-14 offset
  for (final width in [1024, 900]) {
    testWidgets('golden return-result__offset $width', (tester) async {
      tester.view.physicalSize = Size(width.toDouble(), 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final st = _state(dto: t5f8OffsetSlip());
      final ctrl = _controller(st);
      addTearDown(ctrl.dispose);

      await tester.pumpWidget(
        _app(
          width >= 1024
              ? SalesReturnResultWide(
                  state: st,
                  onGoHome: () {},
                  onViewOrderDetail: () {},
                  onViewSlipDetail: () {},
                  onRetry: () {},
                  onViewCustomerReceivable: () {},
                )
              : SalesReturnResultNarrow(
                  state: st,
                  controller: ctrl,
                  onGoHome: () {},
                  onViewOrderDetail: () {},
                  onViewSlip: () {},
                  onRetry: () {},
                  onViewCustomerReceivable: () {},
                ),
        ),
      );
      await _pump(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath('return-result__offset', width)),
      );
    });
  }

  // ---- SG-15 Detail ----
  final detailCases = <(String, SalesReturnExchangeDetailState)>[
    ('return-detail__collect', _state(dto: t5f8CollectSlip())),
    ('return-detail__refund', _state(dto: t5f8RefundSlip())),
    (
      'return-detail__loading',
      _state(status: SalesReturnExchangeDetailStatus.loading),
    ),
    (
      'return-detail__error',
      _state(
        status: SalesReturnExchangeDetailStatus.failure,
        screenError: 'Không tải được chi tiết phiếu.',
      ),
    ),
    ('return-detail-sheet__actions', _state(dto: t5f8CollectSlip())),
  ];

  for (final (name, st) in detailCases) {
    testWidgets('golden $name 390', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = _controller(st);
      addTearDown(ctrl.dispose);

      await tester.pumpWidget(
        _app(
          SalesReturnDetailNarrow(
            state: st,
            controller: ctrl,
            onBack: () {},
            onOpenSourceOrder: () {},
            onViewSlip: () {},
            onRetry: () {},
            onOpenCustomerReceivable: () {},
          ),
        ),
      );
      await _pump(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath(name, 390)),
      );
    });

    testWidgets('golden $name 1280', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = _controller(st);
      addTearDown(ctrl.dispose);

      await tester.pumpWidget(
        _app(
          _wideBackdrop(
            SalesReturnDetailWide(
              state: st,
              controller: ctrl,
              onBack: () {},
              onClose: () {},
              onOpenSourceOrder: () {},
              onOpenSlipDialog: () {},
              onRetry: () {},
            ),
          ),
        ),
      );
      await _pump(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath(name, 1280)),
      );
    });
  }

  testWidgets('golden return-detail__collect 1024', (tester) async {
    tester.view.physicalSize = const Size(1024, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final st = _state(dto: t5f8CollectSlip());
    final ctrl = _controller(st);
    addTearDown(ctrl.dispose);

    await tester.pumpWidget(
      _app(
        _wideBackdrop(
          SalesReturnDetailWide(
            state: st,
            controller: ctrl,
            onBack: () {},
            onClose: () {},
            onOpenSourceOrder: () {},
            onOpenSlipDialog: () {},
            onRetry: () {},
          ),
        ),
      ),
    );
    await _pump(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(_goldenPath('return-detail__collect', 1024)),
    );
  });

  // SG-15 toast-pdf
  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    final width = size.width.toInt();
    testWidgets('golden return-detail__toast-pdf $width', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final st = _state(dto: t5f8CollectSlip());
      final ctrl = _controller(st);
      addTearDown(ctrl.dispose);

      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                showSalesToast(
                  context,
                  title: 'Xuất PDF thất bại',
                  message: 'Không tạo được file PDF. Vui lòng thử lại.',
                  type: VToastType.danger,
                );
              });
              return width >= 1024
                  ? _wideBackdrop(
                      SalesReturnDetailWide(
                        state: st,
                        controller: ctrl,
                        onBack: () {},
                        onClose: () {},
                        onOpenSourceOrder: () {},
                        onOpenSlipDialog: () {},
                        onRetry: () {},
                      ),
                    )
                  : SalesReturnDetailNarrow(
                      state: st,
                      controller: ctrl,
                      onBack: () {},
                      onOpenSourceOrder: () {},
                      onViewSlip: () {},
                      onRetry: () {},
                      onOpenCustomerReceivable: () {},
                    );
            },
          ),
        ),
      );
      await _pump(tester, ticks: 8);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath('return-detail__toast-pdf', width)),
      );
    });
  }

  // ---- SG-16 / SG-16b Preview ----
  final slipDataCases = <(String, SalesReturnExchangeDetailState)>[
    ('return-slip__collect', _state(dto: t5f8CollectSlip())),
    ('return-slip__refund', _state(dto: t5f8RefundSlip())),
    ('return-slip__offset', _state(dto: t5f8OffsetSlip())),
  ];

  for (final (name, st) in slipDataCases) {
    testWidgets('golden $name 390', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = _controller(st);
      addTearDown(ctrl.dispose);

      await tester.pumpWidget(
        _app(
          SalesSlipPreviewPage(
            detail: st.detail!,
            orderNumber: st.orderNumber,
            customerDisplayName: st.customerLabel,
            controller: ctrl,
            preview: (_) => _fakeSlipPaper(st),
          ),
        ),
      );
      await _pump(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath(name, 390)),
      );
    });

    testWidgets('golden $name 1280', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = _controller(st);
      addTearDown(ctrl.dispose);

      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                showSalesReturnSlipDialog(
                  context,
                  state: st,
                  controller: ctrl,
                  preview: (_) => _fakeSlipPaper(st, width: 420),
                );
              });
              return _ordersBackdrop(withDetail: false);
            },
          ),
        ),
      );
      await _pump(tester, ticks: 8);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath(name, 1280)),
      );
    });
  }

  // Slip loading / pdf-loading / error (390 + 1280)
  for (final kind in ['loading', 'pdf-loading', 'error']) {
    final name = 'return-slip__$kind';
    final st = _state(dto: t5f8CollectSlip());

    testWidgets('golden $name 390', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      Widget body;
      if (kind == 'loading') {
        body = SalesPdfPreviewScaffold(
          pageKey: const Key('wgt_sg13_slip_preview_loading'),
          title: 'Phiếu đổi/trả',
          bytes: () async => Uint8List(0),
          fileName: 'return.pdf',
          buttonsEnabled: false,
          bodyOverride: Center(
            child: SizedBox(
              width: 36,
              height: 36,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: VColorScheme.light.success,
              ),
            ),
          ),
        );
      } else if (kind == 'pdf-loading') {
        body = SalesPdfPreviewScaffold(
          pageKey: const Key('wgt_sg13_slip_preview_page'),
          title: 'Phiếu đổi/trả',
          subtitle: 'DT-000014 · Đơn DH-000130',
          bytes: () => Completer<Uint8List>().future,
          fileName: 'DT-000014.pdf',
          buttonsEnabled: false,
        );
      } else {
        body = SalesPdfPreviewScaffold(
          pageKey: const Key('wgt_sg13_slip_preview_error'),
          title: 'Phiếu đổi/trả',
          bytes: () async => Uint8List(0),
          fileName: 'return.pdf',
          showBottomBar: false,
          bodyOverride: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Không tải được phiếu đổi/trả để xem trước.',
                    textAlign: TextAlign.center,
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w400,
                      color: VColorScheme.light.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  VButton(
                    label: 'Thử lại',
                    tone: VComponentTone.success,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        );
      }

      await tester.pumpWidget(_app(body));
      await _pump(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath(name, 390)),
      );
    });

    testWidgets('golden $name 1280', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ctrl = _controller(
        st,
        generate: (_) {
          if (kind == 'error') return Future.error(Exception('fail'));
          return Completer<Uint8List>().future;
        },
      );
      addTearDown(ctrl.dispose);

      WidgetBuilder? previewBuilder;
      if (kind == 'loading') {
        previewBuilder = (_) => Center(
              child: SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: VColorScheme.light.success,
                ),
              ),
            );
      } else if (kind == 'pdf-loading') {
        previewBuilder = (_) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: VColorScheme.light.success,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Đang tạo bản xem trước PDF...',
                    style: VTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w400,
                      color: VColorScheme.light.textSecondary,
                    ),
                  ),
                ],
              ),
            );
      }

      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                showSalesReturnSlipDialog(
                  context,
                  state: st,
                  controller: ctrl,
                  preview: previewBuilder,
                  buttonsEnabled: false,
                );
              });
              return _ordersBackdrop(withDetail: false);
            },
          ),
        ),
      );
      await _pump(tester, ticks: 8);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath(name, 1280)),
      );
    });
  }
}
