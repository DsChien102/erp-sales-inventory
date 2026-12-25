// T5-F7 Task 7 — ảnh SG-12 Đổi/trả + SG-13 Quyết toán đối chiếu với prototype
// (apps/erp/test/goldens/T5/T5-F7).
// Chạy: cd apps/erp && flutter test test/features/sales/presentation_module/golden/t5f7_golden_test.dart --update-goldens
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_session_state.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_settlement_state.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_view.dart';
import 'package:erp/features/sales/presentation/models/shared/sales_sellable_product_vm.dart';
import 'package:erp/features/sales/presentation/support/sales_exchange_product_search.dart';
import 'package:erp/features/sales/presentation/widgets/return_exchange/sales_return_create_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/return_exchange/sales_return_create_wide.dart';
import 'package:erp/features/sales/presentation/widgets/return_exchange/sales_return_settle_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/return_exchange/sales_return_settle_wide.dart';
import 'package:erp/features/sales/presentation/widgets/sales_exchange_product_picker_sheet.dart';
import 'package:erp/features/sales/presentation/widgets/sales_receivable_changed_dialog.dart';
import 'package:erp/features/sales/presentation/widgets/sales_return_confirm_settlement_sheet.dart';
import 'package:erp/features/sales/presentation/widgets/sales_return_discard_dialog.dart';
import 'package:erp/features/sales/logic/sales_transfer_account_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../iam/support/fake_payment_account_repository.dart';
import '../../../inventory/support/inventory_test_surface.dart';
import '../../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont, repoRoot;
import '../../support/t5f7_sample_returns.dart';

String _outPath(String name) =>
    '${repoRoot()}/apps/erp/test/goldens/T5/T5-F7/$name.png';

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
  final entry = (config['packages'] as List)
      .cast<Map<String, dynamic>>()
      .firstWhere((p) => p['name'] == 'lucide_icons_flutter');
  final pkgRoot = configFile.uri.resolve(entry['rootUri'] as String);
  final ttf = File.fromUri(
    Uri.parse(
      pkgRoot.toString().endsWith('/') ? '$pkgRoot' : '$pkgRoot/',
    ).resolve('assets/lucide.ttf'),
  );
  final lucideBytes = await ttf.readAsBytes();
  await (FontLoader('packages/lucide_icons_flutter/Lucide')
        ..addFont(Future.value(ByteData.view(lucideBytes.buffer))))
      .load();
}

Future<void> _pumpAndSnap(
  WidgetTester tester, {
  required Size size,
  required Widget child,
  required String name,
  Future<void> Function(BuildContext context)? overlay,
  bool settleFrames = true,
}) async {
  useInventoryTestSurface(size);
  final key = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: VTheme.lightTheme,
      builder: (_, c) => RepaintBoundary(key: key, child: c!),
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: child,
      ),
    ),
  );
  await tester.pump();
  if (settleFrames) {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }
  if (overlay != null) {
    final ctx = tester.element(
      find.descendant(
        of: find.byKey(key),
        matching: find.byType(Navigator),
      ).first,
    );
    unawaited(overlay(ctx));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }
  await expectLater(
    find.byKey(key),
    matchesGoldenFile(_outPath(name)),
  );
}

Widget _createWidget(
  SalesReturnExchangeSessionState state,
  Size size, {
  SalesExchangeProductSearch? searchController,
  bool initiallyOpenPicker = false,
}) {
  final wide = size.width >= 1024;
  final showBar = state.status == SalesReturnExchangeSessionStatus.ready ||
      state.status == SalesReturnExchangeSessionStatus.retryableFailure ||
      state.status == SalesReturnExchangeSessionStatus.stale ||
      state.status == SalesReturnExchangeSessionStatus.saving;
  return wide
      ? SalesReturnCreateWide(
          state: state,
          onBack: () {},
          onReload: () {},
          onReturnQuantityChanged: (_, _) {},
          onExchangeQuantityChanged: (_, _) {},
          searchProducts: (_) async => T5f7Samples.pickerItems,
          onAddExchangeProduct: (_) {},
          onProceed: () {},
          searchController: searchController,
          initiallyOpenPicker: initiallyOpenPicker,
        )
      : SalesReturnCreateNarrow(
          state: state,
          showProceedBar: showBar,
          onBack: () {},
          onReload: () {},
          onReturnQuantityChanged: (_, _) {},
          onExchangeQuantityChanged: (_, _) {},
          onAddExchangePressed: () {},
          onProceed: () {},
        );
}

Widget _settleWidget(SalesReturnExchangeSettlementState state, Size size) {
  final wide = size.width >= 1024;
  final showBar = state.effectiveSettlement != null &&
      (state.status == SalesReturnExchangeSettlementStatus.ready ||
          state.status == SalesReturnExchangeSettlementStatus.stale ||
          state.status == SalesReturnExchangeSettlementStatus.retryableFailure ||
          state.status == SalesReturnExchangeSettlementStatus.confirming);
  final page = wide
      ? SalesReturnSettleWide(
          state: state,
          onBack: () {},
          onBackToReturn: () {},
          onReload: () {},
          onSettledNowChanged: (_) {},
          onPaymentMethodChanged: (_) {},
          onDueDateChanged: (_) {},
          onToggleOffsetTarget: (_) {},
          onConfirm: () {},
          today: DateTime(2026, 11, 26),
        )
      : SalesReturnSettleNarrow(
          state: state,
          showConfirmBar: showBar,
          onBack: () {},
          onBackToReturn: () {},
          onReload: () {},
          onSettledNowChanged: (_) {},
          onPaymentMethodChanged: (_) {},
          onPickDueDate: () {},
          onToggleOffsetTarget: (_) {},
          onConfirm: () {},
          today: DateTime(2026, 11, 26),
        );
  return BlocProvider(
    create: (_) => SalesTransferAccountCubit(
      repository: FakePaymentAccountRepository(account: samplePaymentAccount),
      canSetUp: true,
    )..load(),
    child: page,
  );
}

SalesExchangeProductSearch _searchFor(String kind) {
  final neverCompleter = Completer<List<SalesProductSelection>>();
  final ctrl = SalesExchangeProductSearch(
    searchProducts: (_) async {
      switch (kind) {
        case 'loading':
          return neverCompleter.future;
        case 'empty':
          return const [];
        case 'error':
          throw Exception('network error');
        default:
          return T5f7Samples.pickerItems;
      }
    },
    debounceDuration: Duration.zero,
  );
  return ctrl;
}

void main() {
  setUpAll(() async {
    await loadInterFont();
    await _loadExtraFonts();
  });

  final createCases = <String, SalesReturnExchangeSessionState>{
    'loading': T5f7Samples.createState(status: SalesReturnExchangeSessionStatus.loading),
    'empty': T5f7Samples.createState(),
    'return-only': T5f7Samples.createState(qty: {'l3': 1}),
    'max': T5f7Samples.createState(qty: {'l3': 1, 'l2': 6}),
    'exchange': T5f7Samples.createState(qty: {'l1': 1}, withExchange: true),
    'saving': T5f7Samples.createState(
      status: SalesReturnExchangeSessionStatus.saving,
      qty: {'l1': 1},
      withExchange: true,
    ),
    'stale-price': T5f7Samples.createState(
      status: SalesReturnExchangeSessionStatus.stale,
      qty: {'l1': 1},
      withExchange: true,
      screenError: 'Giá món đổi đã thay đổi. Đã cập nhật giá mới, vui lòng kiểm tra lại.',
    ),
    'after-returns': T5f7Samples.createState(
      qty: {'l2': 2},
      prior: {'l1': 1, 'l3': 1},
    ),
    'blocked': T5f7Samples.createState(
      status: SalesReturnExchangeSessionStatus.blocked,
      blockers: const [
        SalesBlockerDto(
          code: 'PENDING_RETURN',
          message: 'Đơn đang có phiếu đổi/trả chưa hoàn tất.',
        ),
      ],
    ),
    'error': const SalesReturnExchangeSessionState(
      orderId: 'o1',
      orderNumber: 'DH-000130',
      customerDisplayName: 'Nguyễn Văn Hùng',
      status: SalesReturnExchangeSessionStatus.failure,
      screenError: 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.',
    ),
  };

  for (final entry in createCases.entries) {
    for (final size in const [Size(390, 844), Size(1280, 800)]) {
      testWidgets('return-create__${entry.key}-${size.width.toInt()}', (tester) async {
        await _pumpAndSnap(
          tester,
          size: size,
          child: _createWidget(entry.value, size),
          name: 'flutter-return-create__${entry.key}-${size.width.toInt()}',
        );
      });
    }
  }

  for (final kind in const ['picker', 'picker-loading', 'picker-empty', 'picker-error']) {
    final searchKind = kind.replaceFirst('picker-', '').replaceFirst('picker', 'ready');
    for (final size in const [Size(390, 844), Size(1280, 800)]) {
      testWidgets('return-create-sheet__$kind-${size.width.toInt()}', (tester) async {
        final search = _searchFor(searchKind);
        addTearDown(search.dispose);
        unawaited(search.runNow(''));
        if (searchKind != 'loading') {
          await tester.pump();
        }
        final baseState = T5f7Samples.createState(qty: {'l3': 1});
        await _pumpAndSnap(
          tester,
          size: size,
          child: _createWidget(
            baseState,
            size,
            searchController: search,
            initiallyOpenPicker: size.width >= 1024,
          ),
          name: 'flutter-return-create-sheet__$kind-${size.width.toInt()}',
          overlay: size.width < 1024
              ? (ctx) => showSalesExchangeProductPickerSheet(
                    ctx,
                    searchProducts: (_) async => T5f7Samples.pickerItems,
                    searchController: search,
                  )
              : null,
        );
      });
    }
  }

  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    testWidgets('return-create-sheet__discard-${size.width.toInt()}', (tester) async {
      final baseState = T5f7Samples.createState(qty: {'l1': 1}, withExchange: true);
      await _pumpAndSnap(
        tester,
        size: size,
        child: _createWidget(baseState, size),
        name: 'flutter-return-create-sheet__discard-${size.width.toInt()}',
        overlay: (ctx) => showSalesReturnDiscardDialog(ctx),
      );
    });
  }

  final settleCases = <String, SalesReturnExchangeSettlementState>{
    'collect': T5f7Samples.settleCollectState(collect: 23000, settledNow: 23000),
    'collect-bank': T5f7Samples.settleCollectState(
      collect: 23000,
      settledNow: 23000,
      method: SalesPaymentMethod.manualBankTransfer,
    ),
    'collect-partial': T5f7Samples.settleCollectState(collect: 23000, settledNow: 10000),
    'collect-dated': T5f7Samples.settleCollectState(
      collect: 23000,
      settledNow: 10000,
      dueDate: DateTime(2026, 11, 30),
    ),
    'walk-in': T5f7Samples.settleCollectState(collect: 23000, walkIn: true),
    'zero': T5f7Samples.settleCollectState(collect: 0),
    'refund': T5f7Samples.settleEntitledState(),
    'refund-debt': T5f7Samples.settleEntitledState(
      reduceOwnDebt: 95000,
      orderNum: 'DH-000129',
      cusName: 'Trần Thị Mai',
    ),
    'refund-offset': T5f7Samples.settleEntitledState(
      candidates: T5f7Samples.offsetCandidates,
      selectedIds: const {'o18', 'o22'},
    ),
    'refund-offset-deselect': T5f7Samples.settleEntitledState(
      candidates: T5f7Samples.offsetCandidates,
      selectedIds: const {'o18'},
    ),
    'confirm-price': T5f7Samples.settleCollectState(
      status: SalesReturnExchangeSettlementStatus.stale,
      priceChanged: true,
      screenError: 'Giá món đổi đã thay đổi. Vui lòng quay lại màn đổi/trả để cập nhật giá.',
    ),
    'confirming': T5f7Samples.settleCollectState(
      status: SalesReturnExchangeSettlementStatus.confirming,
    ),
    'loading': const SalesReturnExchangeSettlementState(
      orderId: 'o1',
      returnExchangeId: 'r2',
      orderNumber: 'DH-000130',
      customerDisplayName: 'Nguyễn Văn Hùng',
      status: SalesReturnExchangeSettlementStatus.loading,
    ),
    'blocked': const SalesReturnExchangeSettlementState(
      orderId: 'o1',
      returnExchangeId: 'r2',
      orderNumber: 'DH-000130',
      customerDisplayName: 'Nguyễn Văn Hùng',
      status: SalesReturnExchangeSettlementStatus.blocked,
      blockers: [
        SalesBlockerDto(
          code: 'PENDING_RETURN',
          message: 'Đơn đang có phiếu đổi/trả chưa hoàn tất.',
        ),
      ],
    ),
    'error': const SalesReturnExchangeSettlementState(
      orderId: 'o1',
      returnExchangeId: 'r2',
      orderNumber: 'DH-000130',
      customerDisplayName: 'Nguyễn Văn Hùng',
      status: SalesReturnExchangeSettlementStatus.failure,
      screenError: 'Không quyết toán được phiếu đổi/trả. Vui lòng thử lại.',
    ),
  };

  for (final entry in settleCases.entries) {
    for (final size in const [Size(390, 844), Size(1280, 800)]) {
      testWidgets('return-settle__${entry.key}-${size.width.toInt()}', (tester) async {
        await _pumpAndSnap(
          tester,
          size: size,
          child: _settleWidget(entry.value, size),
          name: 'flutter-return-settle__${entry.key}-${size.width.toInt()}',
        );
      });
    }
  }

  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    testWidgets('return-settle-sheet__confirm-${size.width.toInt()}', (tester) async {
      final st = settleCases['collect-dated']!;
      await _pumpAndSnap(
        tester,
        size: size,
        child: _settleWidget(st, size),
        name: 'flutter-return-settle-sheet__confirm-${size.width.toInt()}',
        overlay: (ctx) => showSalesReturnConfirmSettlement(
          ctx,
          copy: returnConfirmCopy(st, wide: size.width >= 1024),
        ),
      );
    });

    testWidgets('return-settle-sheet__confirm-offset-${size.width.toInt()}', (tester) async {
      final st = settleCases['refund-offset']!;
      await _pumpAndSnap(
        tester,
        size: size,
        child: _settleWidget(st, size),
        name: 'flutter-return-settle-sheet__confirm-offset-${size.width.toInt()}',
        overlay: (ctx) => showSalesReturnConfirmSettlement(
          ctx,
          copy: returnConfirmCopy(st, wide: size.width >= 1024),
        ),
      );
    });

    testWidgets('return-settle-sheet__receivable-changed-${size.width.toInt()}', (tester) async {
      final st = settleCases['refund-offset']!;
      await _pumpAndSnap(
        tester,
        size: size,
        child: _settleWidget(st, size),
        name: 'flutter-return-settle-sheet__receivable-changed-${size.width.toInt()}',
        overlay: (ctx) => showDialog<void>(
          context: ctx,
          barrierDismissible: false,
          builder: (_) => const SalesReceivableChangedDialog(
            title: 'Công nợ của khách vừa thay đổi. Hãy tải lại quyết toán.',
          ),
        ),
      );
    });
  }

  // 3 ca bề ngang khác (plan)
  testWidgets('return-create__exchange-1024', (tester) async {
    await _pumpAndSnap(
      tester,
      size: const Size(1024, 768),
      child: _createWidget(createCases['exchange']!, const Size(1024, 768)),
      name: 'flutter-return-create__exchange-1024',
    );
  });

  testWidgets('return-create__exchange-900', (tester) async {
    await _pumpAndSnap(
      tester,
      size: const Size(900, 768),
      child: _createWidget(createCases['exchange']!, const Size(900, 768)),
      name: 'flutter-return-create__exchange-900',
    );
  });

  testWidgets('return-settle__collect-dated-1024', (tester) async {
    await _pumpAndSnap(
      tester,
      size: const Size(1024, 768),
      child: _settleWidget(settleCases['collect-dated']!, const Size(1024, 768)),
      name: 'flutter-return-settle__collect-dated-1024',
    );
  });
}
