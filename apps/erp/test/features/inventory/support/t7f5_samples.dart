import 'dart:async';

import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import 'package:erp/features/inventory/data/models/lot_date.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import 't7f4_samples.dart';

const kProdNobivac = '00000000-0000-4000-8000-000000000301';
const kProdAmox = '00000000-0000-4000-8000-000000000302';
const kProdTylosin = '00000000-0000-4000-8000-000000000303';
const kProdFrontline = '00000000-0000-4000-8000-000000000304';

const kUnitNobivacHop = '00000000-0000-4000-8000-000000000401';
const kUnitNobivacLo = '00000000-0000-4000-8000-000000000402';
const kUnitNobivacThung = '00000000-0000-4000-8000-000000000403';
const kUnitAmoxHop = '00000000-0000-4000-8000-000000000404';
const kUnitAmoxVi = '00000000-0000-4000-8000-000000000405';
const kUnitTylosinLo = '00000000-0000-4000-8000-000000000406';
const kUnitFrontlineTuyp = '00000000-0000-4000-8000-000000000407';
const kUnitFrontlineHop = '00000000-0000-4000-8000-000000000408';

const kProgAvRebate = kProgramAvId;
const kProgMdTier = '00000000-0000-4000-8000-000000000202';
const kProgPnBxgy = '00000000-0000-4000-8000-000000000203';

const List<ReceiptSupplierOption> t7f5Suppliers = [
  ReceiptSupplierOption(
    id: kSupAv,
    name: 'Công ty TNHH Thú y An Việt',
    isSystem: false,
    lastReceiptDate: '2026-12-01',
    programStatus: 'REACHED',
  ),
  ReceiptSupplierOption(
    id: kSupMd,
    name: 'Đại lý Thuốc thú y Minh Dũng',
    isSystem: false,
    lastReceiptDate: '2026-11-28',
    programStatus: 'ACTIVE',
  ),
  ReceiptSupplierOption(
    id: kSupPn,
    name: 'Công ty CP Dược thú y Phương Nam',
    isSystem: false,
    lastReceiptDate: '2026-11-24',
    programStatus: 'ACTIVE',
  ),
  ReceiptSupplierOption(
    id: kSupLe,
    name: 'Mua lẻ / khác',
    isSystem: true,
    lastReceiptDate: '2026-11-15',
    programStatus: null,
  ),
];

const ReceiptProductOption t7f5Nobivac = ReceiptProductOption(
  id: kProdNobivac,
  name: 'Nobivac DHPPi',
  code: 'SP-000184',
  barcode: '893000184',
  baseUom: 'hộp',
  isLotTracked: true,
  expiryRequired: true,
  units: [
    ReceiptUnitOption(id: kUnitNobivacHop, name: 'hộp', rate: 1, isBase: true),
    ReceiptUnitOption(id: kUnitNobivacLo, name: 'lọ', rate: 1, isBase: false),
  ],
);

const ReceiptProductOption t7f5NobivacWithCrate = ReceiptProductOption(
  id: kProdNobivac,
  name: 'Nobivac DHPPi',
  code: 'SP-000184',
  barcode: '893000184',
  baseUom: 'hộp',
  isLotTracked: true,
  expiryRequired: true,
  units: [
    ReceiptUnitOption(id: kUnitNobivacHop, name: 'hộp', rate: 1, isBase: true),
    ReceiptUnitOption(id: kUnitNobivacThung, name: 'thùng', rate: 20, isBase: false),
  ],
);

const ReceiptProductOption t7f5Amox = ReceiptProductOption(
  id: kProdAmox,
  name: 'Amox 500',
  code: 'SP-000066',
  barcode: '893000066',
  baseUom: 'hộp',
  isLotTracked: false,
  expiryRequired: false,
  units: [
    ReceiptUnitOption(id: kUnitAmoxHop, name: 'hộp', rate: 1, isBase: true),
    ReceiptUnitOption(id: kUnitAmoxVi, name: 'vỉ', rate: 1, isBase: false),
  ],
);

const ReceiptProductOption t7f5Tylosin = ReceiptProductOption(
  id: kProdTylosin,
  name: 'Tylosin 20%',
  code: 'SP-000122',
  barcode: '893000122',
  baseUom: 'lọ',
  isLotTracked: true,
  expiryRequired: true,
  units: [
    ReceiptUnitOption(id: kUnitTylosinLo, name: 'lọ', rate: 1, isBase: true),
  ],
);

const ReceiptProductOption t7f5Frontline = ReceiptProductOption(
  id: kProdFrontline,
  name: 'Frontline Plus chó 10–20kg',
  code: 'SP-000203',
  barcode: '893000203',
  baseUom: 'tuýp',
  isLotTracked: true,
  expiryRequired: true,
  units: [
    ReceiptUnitOption(id: kUnitFrontlineTuyp, name: 'tuýp', rate: 1, isBase: true),
    ReceiptUnitOption(id: kUnitFrontlineHop, name: 'hộp', rate: 20, isBase: false),
  ],
);

const List<ReceiptProductOption> t7f5Products = [
  t7f5Nobivac,
  t7f5Amox,
  t7f5Tylosin,
  t7f5Frontline,
];

const List<KnownLot> t7f5KnownLots = [
  KnownLot(
    productId: kProdNobivac,
    code: 'DH2602',
    expiry: LotDate(year: 2028, month: 2, day: 28),
  ),
  KnownLot(
    productId: kProdNobivac,
    code: 'DH2604',
    expiry: LotDate(year: 2028, month: 4, day: 30),
  ),
];

ReceiptFormOptions t7f5FormOptions({
  List<ReceiptSupplierOption>? suppliers,
  List<ReceiptProductOption>? products,
  List<KnownLot>? lots,
}) {
  return ReceiptFormOptions(
    warehouseName: 'Kho chính',
    today: '2026-12-01',
    suppliers: suppliers ?? t7f5Suppliers,
    products: products ?? t7f5Products,
    lots: lots ?? t7f5KnownLots,
  );
}

const ProgramHint t7f5HintAvRebate = ProgramHint(
  programId: kProgAvRebate,
  programName: 'Chiết khấu đạt mốc · An Việt 2026',
  kind: ProgramKind.volumeRebate,
  rebate: (progress: 212, target: 300, wouldReach: false),
);

const ProgramHint t7f5HintMdTier = ProgramHint(
  programId: kProgMdTier,
  programName: 'Giảm theo bậc Amox · Minh Dũng',
  kind: ProgramKind.tierDiscount,
  tier: (minQty: 100, percent: 3, discountVnd: 342000),
  nextTier: (minQty: 300, percent: 5, missingQty: 180),
);

const ProgramHint t7f5HintPnBxgy = ProgramHint(
  programId: kProgPnBxgy,
  programName: 'Mua 10 tặng 1 Frontline · Phương Nam',
  kind: ProgramKind.buyXGetY,
  buyQty: 10,
  freeQty: 1,
  suggestedFreeQty: 2,
);

class T7f5FakeGoodsReceiptRepository extends Fake
    implements GoodsReceiptRepository {
  T7f5FakeGoodsReceiptRepository({
    ReceiptFormOptions? options,
    this.formOptionsError,
    this.formOptionsPending,
    this.recordError,
    this.recordPending,
    RecordReceiptResult? recordResult,
  })  : _options = options ?? t7f5FormOptions(),
        recordResult = recordResult ?? t7f4ResultPn02Success;

  ReceiptFormOptions _options;
  set options(ReceiptFormOptions v) => _options = v;
  Object? formOptionsError;
  Completer<ReceiptFormOptions>? formOptionsPending;
  Object? recordError;
  Completer<RecordReceiptResult>? recordPending;
  RecordReceiptResult recordResult;

  final _recordedController = StreamController<String>.broadcast();
  int formOptionsCallCount = 0;
  int recordCallCount = 0;
  String? lastIdempotencyKey;
  Map<String, dynamic>? lastPayload;

  @override
  Stream<String> get recorded => _recordedController.stream;

  void emitRecorded(String id) {
    _recordedController.add(id);
  }

  @override
  Future<ReceiptFormOptions> formOptions() async {
    formOptionsCallCount++;
    if (formOptionsPending != null) {
      return formOptionsPending!.future;
    }
    if (formOptionsError != null) {
      throw formOptionsError!;
    }
    return _options;
  }

  @override
  Future<RecordReceiptResult> record({
    required String idempotencyKey,
    required Map<String, dynamic> payload,
  }) async {
    recordCallCount++;
    lastIdempotencyKey = idempotencyKey;
    lastPayload = payload;
    if (recordPending != null) {
      return recordPending!.future;
    }
    if (recordError != null) {
      throw recordError!;
    }
    _recordedController.add(recordResult.receiptId);
    return recordResult;
  }

  void dispose() {
    _recordedController.close();
  }
}

class T7f5FakeSupplierProgramRepository extends Fake
    implements SupplierProgramRepository {
  T7f5FakeSupplierProgramRepository({
    this.rebatePercent = 5,
    this.hintsCompleter,
  });

  num? rebatePercent;
  Completer<List<ProgramHint?>>? hintsCompleter;
  int hintsCallCount = 0;
  int getCallCount = 0;
  String? lastSupplierId;
  List<({String productId, num paidQty, int unitPrice})>? lastLines;

  final Map<String, Map<String, ProgramHint?>> _hintsBySupplierAndProduct = {
    kSupAv: {
      kProdNobivac: t7f5HintAvRebate,
      kProdAmox: t7f5HintAvRebate,
    },
    kSupMd: {
      kProdAmox: t7f5HintMdTier,
    },
    kSupPn: {
      kProdFrontline: t7f5HintPnBxgy,
    },
  };

  void setHint(String supplierId, String productId, ProgramHint? hint) {
    _hintsBySupplierAndProduct.putIfAbsent(supplierId, () => {})[productId] =
        hint;
  }

  @override
  Future<List<ProgramHint?>> receiptHints({
    required String supplierId,
    required List<({String productId, num paidQty, int unitPrice})> lines,
  }) async {
    hintsCallCount++;
    lastSupplierId = supplierId;
    lastLines = lines;
    if (hintsCompleter != null) {
      return hintsCompleter!.future;
    }
    final map = _hintsBySupplierAndProduct[supplierId] ?? const {};
    return [for (final l in lines) map[l.productId]];
  }

  @override
  Future<ProgramDetail> get(String id) async {
    getCallCount++;
    return ProgramDetail(
      row: ProgramRow(
        id: id,
        name: 'Chiết khấu đạt mốc · An Việt 2026',
        supplierId: kSupAv,
        supplierName: 'Công ty TNHH Thú y An Việt',
        kind: ProgramKind.volumeRebate,
        status: ProgramStatus.reached,
        startedOn: DateTime(2026, 11, 1),
        productIds: const [kProdNobivac, kProdAmox],
        productCount: 2,
        tiers: const [],
        targetQty: 300,
        rebatePercent: rebatePercent,
        progressQty: 212,
      ),
      revision: 1,
      isLocked: false,
      products: const [],
      receipts: const [],
      baseAmountVnd: 0,
    );
  }
}

/// Dựng nháp mẫu theo tên ca trong prototype (`several` | `first` | `done` | `empty` | `editor_lots` | `editor_untracked` | `editor_free_error` | `editor_incomplete`).
Future<void> seedT7f5Draft(
  ReceiptDraftCubit cubit,
  String set, {
  String docNo = 'HĐ 0001523',
}) async {
  await cubit.load();
  if (set == 'editor_lots' || set == 'editor_free_error') {
    cubit.selectSupplier(t7f5Suppliers[2]); // Phương Nam
    cubit.setDocNo('PG-1127');
    final k = cubit.addProduct(kProdFrontline, kUnitFrontlineTuyp);
    cubit.addLot(k);
    final lots = cubit.state.draft.lines.first.lots;
    cubit.updateLine(
      k,
      (l) => l.copyWith(
        unitPriceVnd: 125000,
        freeQty: set == 'editor_free_error' ? 22 : 2,
        freeEdited: true,
        lots: [
          lots[0].copyWith(code: 'FP2611', expiryText: '30/11/2028', quantity: 12),
          lots[1].copyWith(code: 'FP2612', expiryText: '31/12/2028', quantity: 10),
        ],
      ),
    );
    await cubit.refreshAllHints();
    cubit.selectLine(k);
    return;
  }
  if (set == 'editor_untracked') {
    cubit.selectSupplier(t7f5Suppliers[1]); // Minh Dũng
    cubit.setDocNo('HĐ 0000871');
    final k = cubit.addProduct(kProdAmox, kUnitAmoxHop);
    final lot = cubit.state.draft.lines.first.lots.first;
    cubit.updateLine(
      k,
      (l) => l.copyWith(
        unitPriceVnd: 95000,
        tierPercent: 3,
        lots: [lot.copyWith(quantity: 120)],
      ),
    );
    await cubit.refreshAllHints();
    cubit.selectLine(k);
    return;
  }

  cubit.selectSupplier(t7f5Suppliers[0]); // An Việt
  cubit.setDocNo(docNo);
  if (set == 'empty') return;

  if (set == 'first' || set == 'editor_incomplete') {
    final k = cubit.addProduct(kProdTylosin, kUnitTylosinLo);
    cubit.selectLine(k);
    return;
  }

  // Nobivac (2 lô)
  final kNob = cubit.addProduct(kProdNobivac, kUnitNobivacHop);
  cubit.addLot(kNob);
  final nobLots = cubit.state.draft.lines.first.lots;
  cubit.updateLine(
    kNob,
    (l) => l.copyWith(
      unitPriceVnd: 180000,
      lots: [
        nobLots[0].copyWith(code: 'DH2602', expiryText: '28/02/2028', quantity: 40),
        nobLots[1].copyWith(code: 'DH2604', expiryText: '30/04/2028', quantity: 20),
      ],
    ),
  );

  // Amox (không theo lô)
  final kAmox = cubit.addProduct(kProdAmox, kUnitAmoxHop);
  final amoxLot = cubit.state.draft.lines[1].lots.first;
  cubit.updateLine(
    kAmox,
    (l) => l.copyWith(
      unitPriceVnd: 92000,
      lots: [amoxLot.copyWith(quantity: 24)],
    ),
  );

  // Tylosin
  final kTyl = cubit.addProduct(kProdTylosin, kUnitTylosinLo);
  final tylLot = cubit.state.draft.lines[2].lots.first;
  cubit.updateLine(
    kTyl,
    (l) => l.copyWith(
      unitPriceVnd: 70000,
      lots: [
        tylLot.copyWith(
          code: 'TY2610',
          expiryText: set == 'done' ? '31/10/2028' : '',
          quantity: 12,
        ),
      ],
    ),
  );

  await cubit.refreshAllHints();
  cubit.openLines();
}
