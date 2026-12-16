import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_models.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_detail_state.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_record_state.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_top_toast.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_detail_wide.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/rebate_confirm_dialog.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/rebate_confirm_sheet.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/rebate_record_narrow.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/rebate_record_wide.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/rebate_result_dialog.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/rebate_result_narrow.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_test_surface.dart';
import '../../support/t7f8_test_fonts.dart';

const _phone = Size(390, 844);
const _web = Size(1280, 800);
const _web1024 = Size(1024, 800);

void _noop() {}
void _noopStr(String _) {}

final _date = DateTime(2026, 12, 1);

const _nobivac = RebateAllocation(
  productId: 'nob',
  name: 'Nobivac DHPPi',
  uom: 'hộp',
  paidQty: 250,
  purchaseAmountVnd: 45560000,
  rebatePartVnd: 1366800,
  onHandQty: 120,
  inventoryPartVnd: 656064,
  cogsPartVnd: 710736,
  avgCostBefore: 185000,
  avgCostAfter: 179533,
);

const _amox = RebateAllocation(
  productId: 'amx',
  name: 'Amox 500',
  uom: 'hộp',
  paidQty: 62,
  purchaseAmountVnd: 5890000,
  rebatePartVnd: 176700,
  onHandQty: 41,
  inventoryPartVnd: 116850,
  cogsPartVnd: 59850,
  avgCostBefore: 95500,
  avgCostAfter: 92650,
);

const _nobivacChanged = RebateAllocation(
  productId: 'nob',
  name: 'Nobivac DHPPi',
  uom: 'hộp',
  paidQty: 250,
  purchaseAmountVnd: 45560000,
  rebatePartVnd: 1239728,
  onHandQty: 120,
  inventoryPartVnd: 595069,
  cogsPartVnd: 644659,
  avgCostBefore: 185000,
  avgCostAfter: 180041,
);

const _amoxChanged = RebateAllocation(
  productId: 'amx',
  name: 'Amox 500',
  uom: 'hộp',
  paidQty: 62,
  purchaseAmountVnd: 5890000,
  rebatePartVnd: 160272,
  onHandQty: 41,
  inventoryPartVnd: 105986,
  cogsPartVnd: 54286,
  avgCostBefore: 95500,
  avgCostAfter: 92915,
);

RebatePreview _preview({bool changed = false}) {
  return RebatePreview(
    programId: 'av-rebate',
    programName: 'Chiết khấu đạt mốc · An Việt 2026',
    supplierName: 'Công ty TNHH Thú y An Việt',
    targetQty: 300,
    progressQty: 312,
    rebatePercent: 3,
    uom: 'hộp',
    baseAmountVnd: 51450000,
    proposedAmountVnd: 1543500,
    amountVnd: changed ? 1400000 : 1543500,
    allocations: changed
        ? const [_nobivacChanged, _amoxChanged]
        : const [_nobivac, _amox],
    inventoryPartTotal: changed ? 701055 : 772914,
    cogsPartTotal: changed ? 698945 : 770586,
  );
}

ProgramDetail _detail({ProgramStatus status = ProgramStatus.reached}) {
  final recorded = status == ProgramStatus.recorded;
  return ProgramDetail(
    row: ProgramRow(
      id: 'av-rebate',
      name: 'Chiết khấu đạt mốc · An Việt 2026',
      supplierId: 'sup-av',
      supplierName: 'Công ty TNHH Thú y An Việt',
      kind: ProgramKind.volumeRebate,
      status: status,
      startedOn: DateTime(2026, 1, 1),
      productIds: const ['nob', 'amx'],
      productCount: 2,
      commonUom: 'hộp',
      tiers: const [],
      targetQty: 300,
      rebatePercent: 3,
      progressQty: 312,
    ),
    revision: recorded ? 2 : 1,
    isLocked: true,
    products: const [
      ProgramProduct(
        productId: 'nob',
        name: 'Nobivac DHPPi',
        code: 'NB-1',
        baseUom: 'hộp',
      ),
      ProgramProduct(
        productId: 'amx',
        name: 'Amox 500',
        code: 'AMX-500',
        baseUom: 'hộp',
      ),
    ],
    receipts: [
      ProgramReceipt(
        receiptLineId: 'r1',
        paidQty: 150,
        purchaseAmountVnd: 27750000,
        createdAt: DateTime(2026, 10, 12, 9, 0),
      ),
      ProgramReceipt(
        receiptLineId: 'r2',
        paidQty: 162,
        purchaseAmountVnd: 23700000,
        createdAt: DateTime(2026, 11, 20, 9, 0),
      ),
    ],
    baseAmountVnd: 51450000,
    viewerIsOwner: true,
    rebate: recorded
        ? RecordedRebate(
            rebateId: 'reb-1',
            documentNo: 'CK-AV-2611',
            documentDate: _date,
            baseAmountVnd: 51450000,
            proposedAmountVnd: 1543500,
            rebateAmountVnd: 1543500,
            inventoryPartVnd: 772914,
            cogsPartVnd: 770586,
            recordedAt: DateTime(2026, 12, 1, 9, 41),
            recordedByName: 'Minh',
            allocations: const [_nobivac, _amox],
          )
        : null,
  );
}

final _noopFormatter = TextInputFormatter.withFunction((_, n) => n);

RebateRecordState _recordState({
  RebateRecordStatus status = RebateRecordStatus.ready,
  bool changed = false,
  bool errors = false,
  bool submitError = false,
}) {
  return RebateRecordState(
    status: status,
    program: _detail(),
    preview: status == RebateRecordStatus.ready ? _preview(changed: changed) : null,
    documentNo: errors ? '' : 'CK-AV-2611',
    documentDate: _date,
    amountText: changed ? '1.400.000' : '1.543.500',
    showErrors: errors,
    errors: errors ? const {'documentNo': 'Nhập số chứng từ'} : const {},
    errorCode: submitError ? InventoryErrorCode.periodClosed : null,
  );
}

void main() {
  setUpAll(() async {
    await loadT7F8Fonts();
  });

  Future<void> pumpBox(
    WidgetTester tester,
    Size size,
    Widget child, {
    bool settle = true,
    Future<void> Function(BuildContext context)? afterBuild,
  }) async {
    useInventoryTestSurface(size);
    debugDisableShadows = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: Builder(
          builder: (ctx) {
            if (afterBuild != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                unawaited(afterBuild(ctx));
              });
            }
            return child;
          },
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> snap(WidgetTester tester, String name) async {
    try {
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/t7f10/flutter-$name.png'),
      );
    } finally {
      debugDisableShadows = true;
    }
  }

  Widget buildWideRecord(RebateRecordState state) {
    return RebateRecordWide(
      state: state,
      docNoController: TextEditingController(text: state.documentNo),
      amountController: TextEditingController(text: state.amountText),
      reasonController: TextEditingController(text: state.reason),
      moneyFormatter: _noopFormatter,
      onBack: _noop,
      onRetry: _noop,
      onViewProgram: _noop,
      onDocNoChanged: _noopStr,
      onPickDate: _noop,
      onAmountChanged: _noopStr,
      onReasonChanged: _noopStr,
      onSubmit: _noop,
    );
  }

  Widget buildNarrowRecord(RebateRecordState state) {
    return RebateRecordNarrow(
      state: state,
      docNoController: TextEditingController(text: state.documentNo),
      amountController: TextEditingController(text: state.amountText),
      reasonController: TextEditingController(text: state.reason),
      moneyFormatter: _noopFormatter,
      onBack: _noop,
      onRetry: _noop,
      onViewProgram: _noop,
      onDocNoChanged: _noopStr,
      onPickDate: _noop,
      onAmountChanged: _noopStr,
      onReasonChanged: _noopStr,
      onSubmit: _noop,
    );
  }

  Widget buildWideResultOverlay(
    ProgramDetailState state, {
    int? previewTotal,
    bool showToast = false,
  }) {
    final bgDetail = ProgramDetailWide(
      state: ProgramDetailState(
        status: ProgramDetailStatus.ready,
        data: _detail(status: ProgramStatus.recorded),
      ),
      onCrumb: _noop,
      onBackToList: _noop,
      onRetry: _noop,
      onEdit: _noop,
      onRecordRebate: _noop,
      onEnd: _noop,
      onOpenProduct: (_) {},
    );
    return Stack(
      children: [
        bgDetail,
        Positioned.fill(
          child: ColoredBox(
            color: VColors.neutral900.withValues(alpha: 0.48),
          ),
        ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 72, 16, 16), // inventory_subroute_page.dart:246-249
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: RebateResultDialog(
                  state: state,
                  previewInventoryTotal: previewTotal,
                  onClose: _noop,
                  onGoWarehouse: _noop,
                  onRetry: _noop,
                ),
              ),
            ),
          ),
        ),
        if (showToast)
          const _ToastPreview(
            message:
                'Đã ghi nhận chiết khấu 1.543.500 đ · bình quân 2 sản phẩm đã giảm',
          ),
      ],
    );
  }

  // ===== P4 Record cases =====
  final recordCases = <String, RebateRecordState>{
    'default': _recordState(),
    'amount-changed': _recordState(changed: true),
    'errors': _recordState(errors: true),
    'submit-error': _recordState(submitError: true),
    'not-reached': _recordState(status: RebateRecordStatus.notReached),
    'stale': _recordState(status: RebateRecordStatus.stale),
    'loading': _recordState(status: RebateRecordStatus.loading),
    'error': _recordState(status: RebateRecordStatus.loadError),
  };

  for (final entry in recordCases.entries) {
    testWidgets('rebate__${entry.key}-390', (tester) async {
      await pumpBox(
        tester,
        _phone,
        buildNarrowRecord(entry.value),
        settle: entry.key != 'loading',
      );
      await snap(tester, 'rebate__${entry.key}-390');
    });

    testWidgets('rebate__${entry.key}-1280', (tester) async {
      await pumpBox(
        tester,
        _web,
        buildWideRecord(entry.value),
        settle: entry.key != 'loading',
      );
      await snap(tester, 'rebate__${entry.key}-1280');
    });
  }

  testWidgets('rebate__confirm-sheet-390', (tester) async {
    await pumpBox(
      tester,
      _phone,
      buildNarrowRecord(_recordState()),
      afterBuild: (ctx) => showRebateConfirmSheet(
        ctx,
        amountVnd: 1543500,
        affectedProductCount: 2,
      ),
    );
    await snap(tester, 'rebate__confirm-sheet-390');
  });

  testWidgets('rebate__confirm-sheet-1280', (tester) async {
    await pumpBox(
      tester,
      _web,
      buildWideRecord(_recordState()),
      afterBuild: (ctx) => showRebateConfirmDialog(
        ctx,
        amountVnd: 1543500,
        affectedProductCount: 2,
      ),
    );
    await snap(tester, 'rebate__confirm-sheet-1280');
  });

  testWidgets('rebate__default-1024', (tester) async {
    await pumpBox(tester, _web1024, buildWideRecord(_recordState()));
    await snap(tester, 'rebate__default-1024');
  });

  // ===== P4 Result cases =====
  final readyDetailState = ProgramDetailState(
    status: ProgramDetailStatus.ready,
    data: _detail(status: ProgramStatus.recorded),
  );
  const loadingDetailState = ProgramDetailState(
    status: ProgramDetailStatus.loading,
  );
  const errorDetailState = ProgramDetailState(
    status: ProgramDetailStatus.loadError,
  );

  testWidgets('rebate-result__done-390', (tester) async {
    await pumpBox(
      tester,
      _phone,
      RebateResultNarrow(
        state: readyDetailState,
        onClose: _noop,
        onGoWarehouse: _noop,
        onViewProgram: _noop,
        onRetry: _noop,
      ),
    );
    await snap(tester, 'rebate-result__done-390');
  });

  testWidgets('rebate-result__stock-changed-390', (tester) async {
    await pumpBox(
      tester,
      _phone,
      RebateResultNarrow(
        state: readyDetailState,
        previewInventoryTotal: 700000,
        onClose: _noop,
        onGoWarehouse: _noop,
        onViewProgram: _noop,
        onRetry: _noop,
      ),
    );
    await snap(tester, 'rebate-result__stock-changed-390');
  });

  testWidgets('rebate-result__loading-390', (tester) async {
    await pumpBox(
      tester,
      _phone,
      RebateResultNarrow(
        state: loadingDetailState,
        onClose: _noop,
        onGoWarehouse: _noop,
        onViewProgram: _noop,
        onRetry: _noop,
      ),
    );
    await snap(tester, 'rebate-result__loading-390');
  });

  testWidgets('rebate-result__error-390', (tester) async {
    await pumpBox(
      tester,
      _phone,
      RebateResultNarrow(
        state: errorDetailState,
        onClose: _noop,
        onGoWarehouse: _noop,
        onViewProgram: _noop,
        onRetry: _noop,
      ),
    );
    await snap(tester, 'rebate-result__error-390');
  });

  testWidgets('rebate-result__done-1280', (tester) async {
    await pumpBox(
      tester,
      _web,
      buildWideResultOverlay(readyDetailState, showToast: true),
    );
    await snap(tester, 'rebate-result__done-1280');
  });

  testWidgets('rebate-result__stock-changed-1280', (tester) async {
    await pumpBox(
      tester,
      _web,
      buildWideResultOverlay(
        readyDetailState,
        previewTotal: 700000,
        showToast: true,
      ),
    );
    await snap(tester, 'rebate-result__stock-changed-1280');
  });

  testWidgets('rebate-result__loading-1280', (tester) async {
    await pumpBox(
      tester,
      _web,
      buildWideResultOverlay(loadingDetailState),
      settle: false,
    );
    await snap(tester, 'rebate-result__loading-1280');
  });

  testWidgets('rebate-result__error-1280', (tester) async {
    await pumpBox(
      tester,
      _web,
      buildWideResultOverlay(errorDetailState),
    );
    await snap(tester, 'rebate-result__error-1280');
  });

  testWidgets('rebate-result__done-1024', (tester) async {
    await pumpBox(
      tester,
      _web1024,
      buildWideResultOverlay(readyDetailState, showToast: true),
    );
    await snap(tester, 'rebate-result__done-1024');
  });
}

class _ToastPreview extends StatefulWidget {
  const _ToastPreview({required this.message});

  final String message;

  @override
  State<_ToastPreview> createState() => _ToastPreviewState();
}

class _ToastPreviewState extends State<_ToastPreview> {
  InventoryTopToastHandle? _handle;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _handle = showInventoryTopToast(
        context,
        message: widget.message,
        type: VToastType.success,
      );
    });
  }

  @override
  void dispose() {
    _handle?.dismiss();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
