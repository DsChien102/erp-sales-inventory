import 'dart:async';

import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:flutter_test/flutter_test.dart';

const kReceiptPn01 = '00000000-0000-4000-8000-000000000001';
const kReceiptPn02 = '00000000-0000-4000-8000-000000000002';
const kReceiptR2 = '00000000-0000-4000-8000-000000000003';
const kReceiptR3 = '00000000-0000-4000-8000-000000000004';
const kReceiptR4 = '00000000-0000-4000-8000-000000000005';
const kReceiptR5 = '00000000-0000-4000-8000-000000000006';

const kSupAv = '00000000-0000-4000-8000-000000000101';
const kSupMd = '00000000-0000-4000-8000-000000000102';
const kSupPn = '00000000-0000-4000-8000-000000000103';
const kSupLe = '00000000-0000-4000-8000-000000000104';

const kProgramAvId = '00000000-0000-4000-8000-000000000201';

const List<ReceiptSupplierOption> t7f4Suppliers = [
  ReceiptSupplierOption(
    id: kSupAv,
    name: 'Công ty TNHH Thú y An Việt',
    code: 'NCC-0012',
    isSystem: false,
  ),
  ReceiptSupplierOption(
    id: kSupMd,
    name: 'Đại lý Thuốc thú y Minh Dũng',
    code: 'NCC-0007',
    isSystem: false,
  ),
  ReceiptSupplierOption(
    id: kSupPn,
    name: 'Công ty CP Dược thú y Phương Nam',
    code: 'NCC-0021',
    isSystem: false,
  ),
  ReceiptSupplierOption(
    id: kSupLe,
    name: 'Mua lẻ / khác',
    code: null,
    isSystem: true,
  ),
];

const List<ReceiptListRow> t7f4Receipts = [
  ReceiptListRow(
    receiptId: kReceiptPn01,
    receiptNo: 'PN-261201-01',
    supplierId: kSupAv,
    supplierName: 'Công ty TNHH Thú y An Việt',
    supplierIsSystem: false,
    supplierDocNo: 'HĐ 0001498',
    businessDate: '2026-12-01',
    lineCount: 3,
    lotCount: 2,
    landedTotalVnd: 9845000,
    createdByName: 'Phạm Thu Hà',
    createdAt: '2026-12-01T08:30:00Z',
  ),
  ReceiptListRow(
    receiptId: kReceiptR2,
    receiptNo: 'PN-261128-02',
    supplierId: kSupMd,
    supplierName: 'Đại lý Thuốc thú y Minh Dũng',
    supplierIsSystem: false,
    supplierDocNo: 'HĐ 0001470',
    businessDate: '2026-11-28',
    lineCount: 2,
    lotCount: 2,
    landedTotalVnd: 7460000,
    createdByName: 'Phạm Thu Hà',
    createdAt: '2026-11-28T14:20:00Z',
  ),
  ReceiptListRow(
    receiptId: kReceiptR3,
    receiptNo: 'PN-261124-01',
    supplierId: kSupPn,
    supplierName: 'Công ty CP Dược thú y Phương Nam',
    supplierIsSystem: false,
    supplierDocNo: null,
    businessDate: '2026-11-24',
    lineCount: 1,
    lotCount: 0,
    landedTotalVnd: 1488000,
    createdByName: 'Lê Quốc Bảo',
    createdAt: '2026-11-24T10:15:00Z',
  ),
  ReceiptListRow(
    receiptId: kReceiptR4,
    receiptNo: 'PN-261120-03',
    supplierId: kSupAv,
    supplierName: 'Công ty TNHH Thú y An Việt',
    supplierIsSystem: false,
    supplierDocNo: null,
    businessDate: '2026-11-20',
    lineCount: 2,
    lotCount: 1,
    landedTotalVnd: 4662000,
    createdByName: 'Phạm Thu Hà',
    createdAt: '2026-11-20T16:00:00Z',
  ),
  ReceiptListRow(
    receiptId: kReceiptR5,
    receiptNo: 'PN-261115-01',
    supplierId: kSupLe,
    supplierName: 'Mua lẻ / khác',
    supplierIsSystem: true,
    supplierDocNo: null,
    businessDate: '2026-11-15',
    lineCount: 1,
    lotCount: 1,
    landedTotalVnd: 1392000,
    createdByName: 'Lê Quốc Bảo',
    createdAt: '2026-11-15T09:05:00Z',
  ),
];

const ReceiptListRow t7f4NewRowPn02 = ReceiptListRow(
  receiptId: kReceiptPn02,
  receiptNo: 'PN-261201-02',
  supplierId: kSupAv,
  supplierName: 'Công ty TNHH Thú y An Việt',
  supplierIsSystem: false,
  supplierDocNo: 'HĐ 0001523',
  businessDate: '2026-12-01',
  lineCount: 3,
  lotCount: 3,
  landedTotalVnd: 13998000,
  createdByName: 'Phạm Thu Hà',
  createdAt: '2026-12-01T09:41:00Z',
);

const ReceiptDetail t7f4DetailPn01 = ReceiptDetail(
  header: ReceiptHeader(
    receiptId: kReceiptPn01,
    receiptNo: 'PN-261201-01',
    supplierId: kSupAv,
    supplierName: 'Công ty TNHH Thú y An Việt',
    supplierIsSystem: false,
    supplierDocNo: 'HĐ 0001498',
    businessDate: '2026-12-01',
    warehouseName: 'Kho chính',
    freightCostVnd: 257000,
    tradeDiscountVnd: 0,
    purchaseTotalVnd: 9588000,
    landedTotalVnd: 9845000,
    lineCount: 3,
    lotCount: 2,
    createdByName: 'Phạm Thu Hà',
    createdAt: '2026-12-01T08:30:00Z',
  ),
  lines: [
    ReceiptDetailLine(
      lineId: 'line-pn01-1',
      lineNo: 1,
      productId: 'nob',
      productName: 'Nobivac DHPPi',
      productCode: 'SP-000184',
      baseUom: 'hộp',
      unitName: 'hộp',
      conversionRate: 1,
      paidQty: 35,
      freeQty: 0,
      unitPriceVnd: 180000,
      grossAmountVnd: 6300000,
      programId: kProgramAvId,
      programName: 'Chiết khấu đạt mốc · An Việt 2026',
      programKind: ProgramKind.volumeRebate,
      tierDiscountVnd: 0,
      purchaseAmountVnd: 6300000,
      allocatedFreightVnd: 168867,
      allocatedDiscountVnd: 0,
      landedAmountVnd: 6468867,
      landedUnitCost: 184824.77,
      lots: [
        ReceiptDetailLot(
          lotCode: 'DH2507',
          expiryDate: '2027-11-30',
          expiryPrecision: 'DAY',
          quantity: 35,
          allocatedLandedCostVnd: 6468867,
        ),
      ],
    ),
    ReceiptDetailLine(
      lineId: 'line-pn01-2',
      lineNo: 2,
      productId: 'rc',
      productName: 'Royal Canin Mini Adult 2kg',
      productCode: 'SP-000031',
      baseUom: 'gói',
      unitName: 'gói',
      conversionRate: 1,
      paidQty: 9,
      freeQty: 0,
      unitPriceVnd: 342000,
      grossAmountVnd: 3078000,
      tierDiscountVnd: 0,
      purchaseAmountVnd: 3078000,
      allocatedFreightVnd: 82504,
      allocatedDiscountVnd: 0,
      landedAmountVnd: 3160504,
      landedUnitCost: 351167.11,
      lots: [
        ReceiptDetailLot(
          quantity: 9,
          allocatedLandedCostVnd: 3160504,
        ),
      ],
    ),
    ReceiptDetailLine(
      lineId: 'line-pn01-3',
      lineNo: 3,
      productId: 'tyl',
      productName: 'Tylosin 20%',
      productCode: 'SP-000122',
      baseUom: 'lọ',
      unitName: 'lọ',
      conversionRate: 1,
      paidQty: 3,
      freeQty: 0,
      unitPriceVnd: 70000,
      grossAmountVnd: 210000,
      tierDiscountVnd: 0,
      purchaseAmountVnd: 210000,
      allocatedFreightVnd: 5629,
      allocatedDiscountVnd: 0,
      landedAmountVnd: 215629,
      landedUnitCost: 71876.33,
      lots: [
        ReceiptDetailLot(
          lotCode: 'TY2511',
          expiryDate: '2027-11-01',
          expiryPrecision: 'MONTH',
          quantity: 3,
          allocatedLandedCostVnd: 215629,
        ),
      ],
    ),
  ],
);

const ReceiptDetail t7f4DetailPn02 = ReceiptDetail(
  header: ReceiptHeader(
    receiptId: kReceiptPn02,
    receiptNo: 'PN-261201-02',
    supplierId: kSupAv,
    supplierName: 'Công ty TNHH Thú y An Việt',
    supplierIsSystem: false,
    supplierDocNo: 'HĐ 0001523',
    businessDate: '2026-12-01',
    warehouseName: 'Kho chính',
    freightCostVnd: 300000,
    tradeDiscountVnd: 150000,
    purchaseTotalVnd: 13848000,
    landedTotalVnd: 13998000,
    lineCount: 3,
    lotCount: 3,
    createdByName: 'Phạm Thu Hà',
    createdAt: '2026-12-01T09:41:00Z',
  ),
  lines: [
    ReceiptDetailLine(
      lineId: 'line-pn02-1',
      lineNo: 1,
      productId: 'nob',
      productName: 'Nobivac DHPPi',
      productCode: 'SP-000184',
      baseUom: 'hộp',
      unitName: 'hộp',
      conversionRate: 1,
      paidQty: 60,
      freeQty: 0,
      unitPriceVnd: 180000,
      grossAmountVnd: 10800000,
      programId: kProgramAvId,
      programName: 'Chiết khấu đạt mốc · An Việt 2026',
      programKind: ProgramKind.volumeRebate,
      tierDiscountVnd: 0,
      purchaseAmountVnd: 10800000,
      allocatedFreightVnd: 233969,
      allocatedDiscountVnd: 116984,
      landedAmountVnd: 10916985,
      landedUnitCost: 181949.75,
      lots: [
        ReceiptDetailLot(
          lotCode: 'DH2602',
          expiryDate: '2028-02-28',
          expiryPrecision: 'DAY',
          quantity: 40,
          allocatedLandedCostVnd: 7277990,
        ),
        ReceiptDetailLot(
          lotCode: 'DH2604',
          expiryDate: '2028-04-30',
          expiryPrecision: 'DAY',
          quantity: 20,
          allocatedLandedCostVnd: 3638995,
        ),
      ],
    ),
    ReceiptDetailLine(
      lineId: 'line-pn02-2',
      lineNo: 2,
      productId: 'amx',
      productName: 'Amox 500',
      productCode: 'SP-000066',
      baseUom: 'hộp',
      unitName: 'hộp',
      conversionRate: 1,
      paidQty: 24,
      freeQty: 0,
      unitPriceVnd: 92000,
      grossAmountVnd: 2208000,
      programId: kProgramAvId,
      programName: 'Chiết khấu đạt mốc · An Việt 2026',
      programKind: ProgramKind.volumeRebate,
      tierDiscountVnd: 0,
      purchaseAmountVnd: 2208000,
      allocatedFreightVnd: 47834,
      allocatedDiscountVnd: 23917,
      landedAmountVnd: 2231917,
      landedUnitCost: 92996.54,
      lots: [
        ReceiptDetailLot(
          quantity: 24,
          allocatedLandedCostVnd: 2231917,
        ),
      ],
    ),
    ReceiptDetailLine(
      lineId: 'line-pn02-3',
      lineNo: 3,
      productId: 'tyl',
      productName: 'Tylosin 20%',
      productCode: 'SP-000122',
      baseUom: 'lọ',
      unitName: 'lọ',
      conversionRate: 1,
      paidQty: 12,
      freeQty: 0,
      unitPriceVnd: 70000,
      grossAmountVnd: 840000,
      tierDiscountVnd: 0,
      purchaseAmountVnd: 840000,
      allocatedFreightVnd: 18198,
      allocatedDiscountVnd: 9099,
      landedAmountVnd: 849099,
      landedUnitCost: 70758.25,
      lots: [
        ReceiptDetailLot(
          lotCode: 'TY2610',
          expiryDate: '2028-10-31',
          expiryPrecision: 'DAY',
          quantity: 12,
          allocatedLandedCostVnd: 849099,
        ),
      ],
    ),
  ],
);

const RecordReceiptResult t7f4ResultPn02Success = RecordReceiptResult(
  receiptId: kReceiptPn02,
  receiptNo: 'PN-261201-02',
  supplierName: 'Công ty TNHH Thú y An Việt',
  supplierDocNo: 'HĐ 0001523',
  businessDate: '2026-12-01',
  lineCount: 3,
  lotCount: 3,
  landedTotalVnd: 13998000,
  createdByName: 'Phạm Thu Hà',
  stockChanges: [
    K4StockChangeData(
      productName: 'Nobivac DHPPi',
      baseUom: 'hộp',
      before: 120,
      after: 180,
    ),
    K4StockChangeData(
      productName: 'Amox 500',
      baseUom: 'hộp',
      before: 41,
      after: 65,
    ),
    K4StockChangeData(
      productName: 'Tylosin 20%',
      baseUom: 'lọ',
      before: 14,
      after: 26,
    ),
  ],
  reachedPrograms: [],
);

const RecordReceiptResult t7f4ResultPn02Reached = RecordReceiptResult(
  receiptId: kReceiptPn02,
  receiptNo: 'PN-261201-02',
  supplierName: 'Công ty TNHH Thú y An Việt',
  supplierDocNo: 'HĐ 0001523',
  businessDate: '2026-12-01',
  lineCount: 3,
  lotCount: 3,
  landedTotalVnd: 13998000,
  createdByName: 'Phạm Thu Hà',
  stockChanges: [
    K4StockChangeData(
      productName: 'Nobivac DHPPi',
      baseUom: 'hộp',
      before: 120,
      after: 180,
    ),
    K4StockChangeData(
      productName: 'Amox 500',
      baseUom: 'hộp',
      before: 41,
      after: 65,
    ),
    K4StockChangeData(
      productName: 'Tylosin 20%',
      baseUom: 'lọ',
      before: 14,
      after: 26,
    ),
  ],
  reachedPrograms: [
    ReceiptReachedProgram(
      programId: kProgramAvId,
      name: 'Chiết khấu đạt mốc · An Việt 2026',
    ),
  ],
);

class FakeGoodsReceiptRepository extends Fake implements GoodsReceiptRepository {
  FakeGoodsReceiptRepository({
    List<ReceiptListRow>? rows,
    Map<String, ReceiptDetail>? details,
    this.suppliers = t7f4Suppliers,
    this.listError,
    this.formOptionsError,
    this.detailError,
    this.listPending,
    this.detailPending,
    this.recordResult,
  })  : rows = rows ?? List<ReceiptListRow>.from(t7f4Receipts),
        details = details ??
            {
              kReceiptPn01: t7f4DetailPn01,
              kReceiptPn02: t7f4DetailPn02,
            };

  List<ReceiptListRow> rows;
  final Map<String, ReceiptDetail> details;
  final List<ReceiptSupplierOption> suppliers;
  Object? listError;
  Object? formOptionsError;
  Object? detailError;
  Completer<List<ReceiptListRow>>? listPending;
  Completer<ReceiptDetail>? detailPending;
  RecordReceiptResult? recordResult;

  final _recordedController = StreamController<String>.broadcast();
  int listCallCount = 0;
  String? lastListSupplierId;
  int? lastListLimit;
  int formOptionsCallCount = 0;
  int getCallCount = 0;
  String? lastGetId;

  @override
  Stream<String> get recorded => _recordedController.stream;

  void emitRecorded(String id) {
    _recordedController.add(id);
  }

  Future<void> dispose() => _recordedController.close();

  @override
  Future<List<ReceiptListRow>> list({
    String? supplierId,
    int limit = 100,
  }) async {
    listCallCount++;
    lastListSupplierId = supplierId;
    lastListLimit = limit;
    if (listPending != null) return listPending!.future;
    if (listError != null) throw listError!;
    return List<ReceiptListRow>.from(rows);
  }

  @override
  Future<ReceiptFormOptions> formOptions() async {
    formOptionsCallCount++;
    if (formOptionsError != null) throw formOptionsError!;
    return ReceiptFormOptions(
      warehouseName: 'Kho chính',
      today: '2026-12-01',
      suppliers: suppliers,
      products: const [],
      lots: const [],
    );
  }

  @override
  Future<ReceiptDetail> get(String receiptId) async {
    getCallCount++;
    lastGetId = receiptId;
    if (detailPending != null) return detailPending!.future;
    if (detailError != null) throw detailError!;
    final d = details[receiptId];
    if (d == null) throw StateError('Not found in fake: $receiptId');
    return d;
  }

  @override
  Future<RecordReceiptResult> record({
    required String idempotencyKey,
    required Map<String, dynamic> payload,
  }) async {
    final res = recordResult ?? t7f4ResultPn02Success;
    _recordedController.add(res.receiptId);
    return res;
  }
}
