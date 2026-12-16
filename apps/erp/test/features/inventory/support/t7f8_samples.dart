import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';

import 't7f6_samples.dart';

final kT7F8Now = DateTime(2026, 12, 1, 9, 41);
final kT7F8Nov = DateTime(2026, 11, 1);
final kT7F8Dec = DateTime(2026, 12, 1);
final kT7F8Oct = DateTime(2026, 10, 1);
final kT7F8Sep = DateTime(2026, 9, 1);
final kT7F8Cutoff = DateTime(2026, 11, 30, 23, 59);
final kT7F8PublishedAt = DateTime(2026, 12, 1, 9, 41);

const kT7F8RunReadyId = '00000000-0000-4000-8000-000000000801';
const kT7F8RunBlockedId = '00000000-0000-4000-8000-000000000802';
const kT7F8RunStaleId = '00000000-0000-4000-8000-000000000803';
const kT7F8RunP10Id = '00000000-0000-4000-8000-000000000804';
const kT7F8RunM10Id = '00000000-0000-4000-8000-000000000805';
const kT7F8RunP09Id = '00000000-0000-4000-8000-000000000806';
const kT7F8RunSupersededId = '00000000-0000-4000-8000-000000000807';

const kT7F8SupAv = '00000000-0000-4000-8000-000000000701';
const kT7F8SupMd = '00000000-0000-4000-8000-000000000702';
const kT7F8SupPn = '00000000-0000-4000-8000-000000000703';
const kT7F8SupRcv = '00000000-0000-4000-8000-000000000704';

const kT7F8ProgAvRebate = '00000000-0000-4000-8000-000000000901';
const kT7F8ProgMdTier = '00000000-0000-4000-8000-000000000902';
const kT7F8ProgPnBxgy = '00000000-0000-4000-8000-000000000903';
const kT7F8ProgRcvRebate = '00000000-0000-4000-8000-000000000904';
const kT7F8ProgPnRebateQ3 = '00000000-0000-4000-8000-000000000905';
const kT7F8ProgAvTierOld = '00000000-0000-4000-8000-000000000906';
const kT7F8ProgSecondReached = '00000000-0000-4000-8000-000000000907';

CostRunLineView _buildLine({
  required String id,
  required String name,
  required String code,
  required String uom,
  required num oq,
  required int ou,
  required num iq,
  required int iu,
  required int rebate,
  required num sq,
  required num lq,
  required int prov,
  required int mov,
  required int? old,
}) {
  final openingValue = (oq * ou).round();
  final inboundValue = (iq * iu).round();
  final saleRec = (sq * prov).round();
  final lossRec = (lq * prov).round();
  final cogsTrueUp = (sq * (mov - prov)).round();
  final lossTrueUp = (lq * (mov - prov)).round();
  final closingQty = oq + iq - sq - lq;
  final closingValueAfter =
      openingValue + inboundValue - rebate - saleRec - cogsTrueUp - lossRec - lossTrueUp;
  final periodicAvg =
      (oq + iq) > 0 ? ((openingValue + inboundValue - rebate) / (oq + iq)).round() : null;
  return CostRunLineView(
    productId: id,
    name: name,
    code: code,
    uom: uom,
    oldOfficialUnitCost: old,
    newUnitCost: mov,
    openingQty: oq,
    openingValue: openingValue,
    inboundQty: iq,
    inboundValue: inboundValue,
    rebateValue: rebate,
    saleQty: sq,
    saleValueRecorded: saleRec,
    lossQty: lq,
    lossValueRecorded: lossRec,
    closingQty: closingQty,
    movingAvgEnd: mov,
    periodicAvg: periodicAvg,
    cogsTrueUp: cogsTrueUp,
    lossTrueUp: lossTrueUp,
    roundingAdjust: 0,
    closingValueAfter: closingValueAfter,
    lineAdjust: cogsTrueUp + lossTrueUp,
    balanceDiff: 0,
  );
}

/// 8 dòng mẫu chép nguyên costing.js:59-80.
List<CostRunLineView> t7f8RunLines() => [
      _buildLine(
        id: kT7F6ProdNobivac,
        name: 'Nobivac DHPPi',
        code: 'SP-000184',
        uom: 'hộp',
        oq: 80,
        ou: 182000,
        iq: 71,
        iu: 188000,
        rebate: 0,
        sq: 31,
        lq: 0,
        prov: 184000,
        mov: 185000,
        old: null,
      ),
      _buildLine(
        id: kT7F6ProdAmox,
        name: 'Amox 500',
        code: 'SP-000066',
        uom: 'hộp',
        oq: 50,
        ou: 95000,
        iq: 24,
        iu: 96500,
        rebate: 0,
        sq: 33,
        lq: 0,
        prov: 95500,
        mov: 95500,
        old: 96000,
      ),
      _buildLine(
        id: kT7F6ProdEnro,
        name: 'Enrofloxacin 10%',
        code: 'SP-000091',
        uom: 'chai',
        oq: 6,
        ou: 61000,
        iq: 0,
        iu: 0,
        rebate: 0,
        sq: 6,
        lq: 0,
        prov: 61000,
        mov: 61000,
        old: 62000,
      ),
      _buildLine(
        id: kT7F6ProdTylosin,
        name: 'Tylosin 20%',
        code: 'SP-000122',
        uom: 'lọ',
        oq: 14,
        ou: 73500,
        iq: 0,
        iu: 0,
        rebate: 0,
        sq: 0,
        lq: 0,
        prov: 73500,
        mov: 73500,
        old: 74000,
      ),
      _buildLine(
        id: kT7F6ProdOxy,
        name: 'Oxytetracycline LA',
        code: 'SP-000147',
        uom: 'chai',
        oq: 0,
        ou: 0,
        iq: 31,
        iu: 49200,
        rebate: 37200,
        sq: 20,
        lq: 0,
        prov: 48000,
        mov: 48000,
        old: 48000,
      ),
      _buildLine(
        id: kT7F6ProdFrontline,
        name: 'Frontline Plus chó 10–20kg',
        code: 'SP-000203',
        uom: 'tuýp',
        oq: 18,
        ou: 127000,
        iq: 24,
        iu: 131000,
        rebate: 0,
        sq: 6,
        lq: 0,
        prov: 128000,
        mov: 129500,
        old: 128000,
      ),
      _buildLine(
        id: kT7F6ProdRoyalCanin,
        name: 'Royal Canin Mini Adult 2kg',
        code: 'SP-000031',
        uom: 'gói',
        oq: 25,
        ou: 342000,
        iq: 0,
        iu: 0,
        rebate: 0,
        sq: 5,
        lq: 0,
        prov: 342000,
        mov: 340000,
        old: 342000,
      ),
      _buildLine(
        id: kT7F6ProdWhiskas,
        name: 'Pate Whiskas cá ngừ 85g',
        code: 'SP-000045',
        uom: 'lon',
        oq: 0,
        ou: 0,
        iq: 96,
        iu: 14600,
        rebate: 0,
        sq: 0,
        lq: 0,
        prov: 14600,
        mov: 14600,
        old: 14500,
      ),
    ];

CostTotals t7f8Totals([List<CostRunLineView>? lines]) {
  final list = lines ?? t7f8RunLines();
  final closingValue = list.fold<int>(0, (s, l) => s + l.closingValueAfter);
  final cogsValue =
      list.fold<int>(0, (s, l) => s + l.saleValueRecorded + l.cogsTrueUp);
  final cogsAdjust = list.fold<int>(0, (s, l) => s + l.cogsTrueUp);
  final valueAdjust =
      -list.fold<int>(0, (s, l) => s + l.lossTrueUp + l.cogsTrueUp);
  final balanceOk = list.every((l) => l.balanceDiff == 0);
  return CostTotals(
    closingValue: closingValue,
    cogsValue: cogsValue,
    cogsAdjust: cogsAdjust,
    valueAdjust: valueAdjust,
    balanceOk: balanceOk,
  );
}

CostAlt t7f8Alt([List<CostRunLineView>? lines]) {
  final list = lines ?? t7f8RunLines();
  return CostAlt(
    method: CostMethod.periodic,
    closingValue: list.fold<int>(
      0,
      (s, l) => s + (l.closingQty * (l.periodicAvg ?? 0)).round(),
    ),
    cogsValue: list.fold<int>(
      0,
      (s, l) => s + (l.saleQty * (l.periodicAvg ?? 0)).round(),
    ),
  );
}

CostRunView t7f8ReadyRun({
  String runId = kT7F8RunReadyId,
  CostRunKind kind = CostRunKind.periodClose,
  DateTime? periodMonth,
  List<CostRunLineView>? lines,
}) {
  final l = lines ?? t7f8RunLines();
  return CostRunView(
    runId: runId,
    code: 'GV-2611-01',
    kind: kind,
    periodMonth: periodMonth ?? kT7F8Nov,
    status: CostRunStatus.readyForReview,
    method: CostMethod.moving,
    fromSequence: 0,
    cutOffSequence: 120,
    cutOffAt: kT7F8Cutoff,
    createdAt: DateTime(2026, 12, 1, 9, 0),
    blockers: const [],
    productCount: l.length,
    changedCount: l.where((e) => e.changed).length,
    totals: t7f8Totals(l),
    alt: t7f8Alt(l),
    lines: l,
  );
}

CostRunView t7f8PublishedRun({
  String runId = kT7F8RunReadyId,
  CostRunKind kind = CostRunKind.periodClose,
  DateTime? periodMonth,
  DateTime? publishedAt,
}) {
  final l = t7f8RunLines();
  return CostRunView(
    runId: runId,
    code: 'GV-2611-01',
    kind: kind,
    periodMonth: periodMonth ?? kT7F8Nov,
    status: CostRunStatus.published,
    method: CostMethod.moving,
    fromSequence: 0,
    cutOffSequence: 120,
    cutOffAt: kT7F8Cutoff,
    createdAt: DateTime(2026, 12, 1, 9, 0),
    publishedAt: publishedAt ?? kT7F8PublishedAt,
    blockers: const [],
    productCount: l.length,
    changedCount: l.where((e) => e.changed).length,
    totals: t7f8Totals(l),
    alt: t7f8Alt(l),
    lines: l,
  );
}

CostRunView t7f8BlockedRun({
  String runId = kT7F8RunBlockedId,
  bool cleared = false,
  CostRunKind kind = CostRunKind.periodClose,
  DateTime? periodMonth,
}) {
  final blockers = cleared
      ? const <CostBlocker>[]
      : const [
          CostBlocker(code: 'STOCKTAKE_OPEN'),
          CostBlocker(code: 'LEDGER_MISMATCH', productCount: 1),
        ];
  return CostRunView(
    runId: runId,
    code: 'GV-2611-01',
    kind: kind,
    periodMonth: periodMonth ?? kT7F8Nov,
    status: CostRunStatus.blocked,
    method: CostMethod.moving,
    fromSequence: 0,
    cutOffSequence: 120,
    cutOffAt: kT7F8Cutoff,
    createdAt: DateTime(2026, 12, 1, 9, 0),
    blockers: blockers,
    productCount: 8,
    changedCount: 0,
    totals: const CostTotals(
      closingValue: 0,
      cogsValue: 0,
      cogsAdjust: 0,
      valueAdjust: 0,
      balanceOk: true,
    ),
    alt: const CostAlt(
      method: CostMethod.periodic,
      closingValue: 0,
      cogsValue: 0,
    ),
    lines: const [],
  );
}

CostRunView t7f8StaleRun({String runId = kT7F8RunStaleId}) {
  final l = t7f8RunLines();
  return CostRunView(
    runId: runId,
    code: 'GV-2612-01',
    kind: CostRunKind.periodClose,
    periodMonth: kT7F8Nov,
    status: CostRunStatus.stale,
    method: CostMethod.moving,
    fromSequence: 0,
    cutOffSequence: 120,
    cutOffAt: kT7F8Cutoff,
    createdAt: DateTime(2026, 12, 1, 9, 0),
    blockers: const [],
    productCount: l.length,
    changedCount: l.where((e) => e.changed).length,
    totals: t7f8Totals(l),
    alt: t7f8Alt(l),
    lines: l,
  );
}

CostRunView t7f8SupersededRun({String runId = kT7F8RunSupersededId}) {
  return CostRunView(
    runId: runId,
    code: 'GV-2611-00',
    kind: CostRunKind.periodClose,
    periodMonth: kT7F8Nov,
    status: CostRunStatus.superseded,
    method: CostMethod.moving,
    fromSequence: 0,
    cutOffSequence: 120,
    cutOffAt: kT7F8Cutoff,
    createdAt: DateTime(2026, 11, 30, 20, 0),
    blockers: const [],
    productCount: 8,
    changedCount: 0,
    totals: const CostTotals(
      closingValue: 0,
      cogsValue: 0,
      cogsAdjust: 0,
      valueAdjust: 0,
      balanceOk: true,
    ),
    alt: const CostAlt(
      method: CostMethod.periodic,
      closingValue: 0,
      cogsValue: 0,
    ),
    lines: const [],
  );
}

CostRunRow t7f8RowReady() => CostRunRow(
      runId: kT7F8RunReadyId,
      code: 'GV-2611-01',
      kind: CostRunKind.periodClose,
      periodMonth: kT7F8Nov,
      status: CostRunStatus.readyForReview,
      productCount: 8,
      blockerCount: 0,
      valueAdjustVnd: -30000,
      createdAt: DateTime(2026, 12, 1, 9, 0),
    );

CostRunRow t7f8RowBlocked() => CostRunRow(
      runId: kT7F8RunBlockedId,
      code: 'GV-2611-01',
      kind: CostRunKind.periodClose,
      periodMonth: kT7F8Nov,
      status: CostRunStatus.blocked,
      productCount: 0,
      blockerCount: 2,
      blockers: const [
        CostBlocker(code: 'STOCKTAKE_OPEN'),
        CostBlocker(code: 'LEDGER_MISMATCH', productCount: 1),
      ],
      valueAdjustVnd: null,
      createdAt: DateTime(2026, 12, 1, 9, 0),
    );

CostRunRow t7f8RowStale() => CostRunRow(
      runId: kT7F8RunStaleId,
      code: 'GV-2612-01',
      kind: CostRunKind.midPeriod,
      periodMonth: kT7F8Dec,
      status: CostRunStatus.stale,
      productCount: 3,
      blockerCount: 0,
      valueAdjustVnd: -42000,
      createdAt: DateTime(2026, 12, 1, 8, 30),
    );

List<CostRunRow> t7f8DoneRows() => [
      CostRunRow(
        runId: kT7F8RunP10Id,
        code: 'GV-2610-02',
        kind: CostRunKind.periodClose,
        periodMonth: kT7F8Oct,
        status: CostRunStatus.published,
        productCount: 8,
        blockerCount: 0,
        valueAdjustVnd: 118500,
        publishedAt: DateTime(2026, 11, 3),
        createdAt: DateTime(2026, 11, 3, 9, 0),
      ),
      CostRunRow(
        runId: kT7F8RunM10Id,
        code: 'GV-2610-01',
        kind: CostRunKind.midPeriod,
        periodMonth: kT7F8Oct,
        status: CostRunStatus.published,
        productCount: 6,
        blockerCount: 0,
        valueAdjustVnd: -26000,
        publishedAt: DateTime(2026, 10, 16),
        createdAt: DateTime(2026, 10, 16, 14, 0),
      ),
      CostRunRow(
        runId: kT7F8RunP09Id,
        code: 'GV-2609-01',
        kind: CostRunKind.periodClose,
        periodMonth: kT7F8Sep,
        status: CostRunStatus.published,
        productCount: 7,
        blockerCount: 0,
        valueAdjustVnd: 0,
        publishedAt: DateTime(2026, 10, 2),
        createdAt: DateTime(2026, 10, 2, 10, 0),
      ),
    ];

CostRunRow t7f8RowPublishedNov() => CostRunRow(
      runId: kT7F8RunReadyId,
      code: 'GV-2611-01',
      kind: CostRunKind.periodClose,
      periodMonth: kT7F8Nov,
      status: CostRunStatus.published,
      productCount: 8,
      blockerCount: 0,
      valueAdjustVnd: -30000,
      publishedAt: kT7F8PublishedAt,
      createdAt: DateTime(2026, 12, 1, 9, 0),
    );

/// `caseName`: todo | attention | todo-empty | published | first
CostOverview t7f8Overview([String caseName = 'todo']) {
  final done = t7f8DoneRows();
  return switch (caseName) {
    'attention' => CostOverview(
        method: CostMethod.moving,
        methodLocked: true,
        openPeriod: kT7F8Dec,
        periodToClose: kT7F8Nov,
        hasPendingRun: false,
        runs: [t7f8RowBlocked(), t7f8RowStale(), ...done],
      ),
    'todo-empty' => CostOverview(
        method: CostMethod.moving,
        methodLocked: true,
        openPeriod: kT7F8Dec,
        periodToClose: null,
        hasPendingRun: false,
        runs: done,
      ),
    'published' => CostOverview(
        method: CostMethod.moving,
        methodLocked: true,
        openPeriod: kT7F8Dec,
        periodToClose: null,
        hasPendingRun: false,
        runs: [t7f8RowPublishedNov(), ...done],
      ),
    'first' => CostOverview(
        method: CostMethod.moving,
        methodLocked: false,
        openPeriod: kT7F8Nov,
        periodToClose: kT7F8Nov,
        hasPendingRun: false,
        runs: const [],
      ),
    _ => CostOverview(
        method: CostMethod.moving,
        methodLocked: true,
        openPeriod: kT7F8Dec,
        periodToClose: kT7F8Nov,
        hasPendingRun: true,
        runs: [t7f8RowReady(), ...done],
      ),
  };
}

List<ProgramRow> t7f8Programs({bool twoReached = false}) => [
      ProgramRow(
        id: kT7F8ProgAvRebate,
        name: 'Chiết khấu đạt mốc · An Việt 2026',
        supplierId: kT7F8SupAv,
        supplierName: 'Công ty TNHH Thú y An Việt',
        kind: ProgramKind.volumeRebate,
        status: ProgramStatus.reached,
        startedOn: DateTime(2026, 9, 1),
        productIds: const [kT7F6ProdNobivac, kT7F6ProdAmox],
        productCount: 2,
        commonUom: 'hộp',
        tiers: const [],
        targetQty: 300,
        rebatePercent: 3,
        progressQty: 312,
      ),
      if (twoReached)
        ProgramRow(
          id: kT7F8ProgSecondReached,
          name: 'Chiết khấu quý 4 · Minh Dũng',
          supplierId: kT7F8SupMd,
          supplierName: 'Đại lý Thuốc thú y Minh Dũng',
          kind: ProgramKind.volumeRebate,
          status: ProgramStatus.reached,
          startedOn: DateTime(2026, 10, 1),
          productIds: const [kT7F6ProdAmox],
          productCount: 1,
          commonUom: 'hộp',
          tiers: const [],
          targetQty: 100,
          rebatePercent: 2,
          progressQty: 110,
        ),
      ProgramRow(
        id: kT7F8ProgMdTier,
        name: 'Giảm theo bậc Amox · Minh Dũng',
        supplierId: kT7F8SupMd,
        supplierName: 'Đại lý Thuốc thú y Minh Dũng',
        kind: ProgramKind.tierDiscount,
        status: ProgramStatus.active,
        startedOn: DateTime(2026, 11, 15),
        productIds: const [kT7F6ProdAmox],
        productCount: 1,
        commonUom: 'hộp',
        tiers: const [
          ProgramTier(minQty: 100, discountPercent: 3),
          ProgramTier(minQty: 300, discountPercent: 5),
        ],
        progressQty: 0,
      ),
      ProgramRow(
        id: kT7F8ProgPnBxgy,
        name: 'Mua 10 tặng 1 Frontline',
        supplierId: kT7F8SupPn,
        supplierName: 'Công ty CP Dược thú y Phương Nam',
        kind: ProgramKind.buyXGetY,
        status: ProgramStatus.active,
        startedOn: DateTime(2026, 11, 1),
        productIds: const [kT7F6ProdFrontline],
        productCount: 1,
        commonUom: 'tuýp',
        tiers: const [],
        buyQty: 10,
        freeQty: 1,
        progressQty: 0,
      ),
      ProgramRow(
        id: kT7F8ProgRcvRebate,
        name: 'Tích luỹ Royal Canin Q4',
        supplierId: kT7F8SupRcv,
        supplierName: 'Royal Canin Việt Nam',
        kind: ProgramKind.volumeRebate,
        status: ProgramStatus.active,
        startedOn: DateTime(2026, 10, 1),
        productIds: const [kT7F6ProdRoyalCanin],
        productCount: 1,
        commonUom: 'gói',
        tiers: const [],
        targetQty: 200,
        rebatePercent: 2,
        progressQty: 140,
      ),
      ProgramRow(
        id: kT7F8ProgPnRebateQ3,
        name: 'Chiết khấu đạt mốc Q3 · Phương Nam',
        supplierId: kT7F8SupPn,
        supplierName: 'Công ty CP Dược thú y Phương Nam',
        kind: ProgramKind.volumeRebate,
        status: ProgramStatus.recorded,
        startedOn: DateTime(2026, 7, 1),
        productIds: const [kT7F6ProdAmox],
        productCount: 1,
        commonUom: 'hộp',
        tiers: const [],
        targetQty: 60,
        rebatePercent: 3,
        progressQty: 62,
      ),
      ProgramRow(
        id: kT7F8ProgAvTierOld,
        name: 'Giảm theo bậc Nobivac 2025',
        supplierId: kT7F8SupAv,
        supplierName: 'Công ty TNHH Thú y An Việt',
        kind: ProgramKind.tierDiscount,
        status: ProgramStatus.ended,
        startedOn: DateTime(2025, 3, 1),
        productIds: const [kT7F6ProdNobivac],
        productCount: 1,
        commonUom: 'hộp',
        tiers: const [
          ProgramTier(minQty: 50, discountPercent: 2),
        ],
        progressQty: 0,
      ),
    ];
