import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';

import 't7f6_samples.dart';

const kT7F7LineA = '00000000-0000-4000-8000-000000000401';
const kT7F7LineB = '00000000-0000-4000-8000-000000000402';
const kT7F7LineC = '00000000-0000-4000-8000-000000000403';
const kT7F7LineD = '00000000-0000-4000-8000-000000000404';
const kT7F7LineE = '00000000-0000-4000-8000-000000000405';
const kT7F7LineF = '00000000-0000-4000-8000-000000000406';
const kT7F7LineG = '00000000-0000-4000-8000-000000000407';
const kT7F7LineH = '00000000-0000-4000-8000-000000000408';
const kT7F7LineI = '00000000-0000-4000-8000-000000000409';
const kT7F7LineJ = '00000000-0000-4000-8000-000000000410';
const kT7F7LineX = '00000000-0000-4000-8000-000000000499';

const kT7F7ProdBravecto = '00000000-0000-4000-8000-000000000109';
const kT7F7ProdNexGard = '00000000-0000-4000-8000-000000000110';
const kT7F7ProdVitB12 = '00000000-0000-4000-8000-000000000111';
const kT7F7LotBV2701 = '00000000-0000-4000-8000-000000000207';

StocktakeLine _line({
  required String lineId,
  required String productId,
  required String productName,
  required String productCode,
  String? lotId,
  String? lotCode,
  DateTime? expiryDate,
  bool isExpired = false,
  required String uom,
  bool isUnexpected = false,
  num? draftQty,
  bool needsRecount = false,
  StocktakeLossReason? lossReason,
  num? firstQty,
  num? recountQty,
  num? bookQty,
  num? variance,
  num? adjustQty,
  int? adjustValueVnd,
}) => StocktakeLine(
  lineId: lineId,
  productId: productId,
  productName: productName,
  productCode: productCode,
  lotId: lotId,
  lotCode: lotCode,
  expiryDate: expiryDate,
  isExpired: isExpired,
  uom: uom,
  isUnexpected: isUnexpected,
  draftQty: draftQty,
  needsRecount: needsRecount,
  lossReason: lossReason,
  firstQty: firstQty,
  recountQty: recountQty,
  bookQty: bookQty,
  variance: variance,
  adjustQty: adjustQty,
  adjustValueVnd: adjustValueVnd,
);

List<StocktakeLine> _baseLines({
  Map<String, num?> drafts = const {},
  bool withBook = false,
  Map<String, num> firstOverrides = const {},
  Map<String, num> recountOverrides = const {},
  Map<String, StocktakeLossReason> reasons = const {},
  Map<String, num> adjustOverrides = const {},
  Map<String, int> adjustValueOverrides = const {},
}) {
  final raw = [
    (
      id: kT7F7LineA,
      pid: kT7F6ProdEnro,
      name: 'Enrofloxacin 10%',
      code: 'SP-000091',
      lotId: null,
      lotCode: null,
      exp: null,
      isExp: false,
      uom: 'chai',
      book: 0,
    ),
    (
      id: kT7F7LineB,
      pid: kT7F6ProdTylosin,
      name: 'Tylosin 20%',
      code: 'SP-000122',
      lotId: kT7F6LotTY2408,
      lotCode: 'TY2408',
      exp: DateTime(2026, 10, 31),
      isExp: true,
      uom: 'lọ',
      book: 11,
    ),
    (
      id: kT7F7LineC,
      pid: kT7F6ProdTylosin,
      name: 'Tylosin 20%',
      code: 'SP-000122',
      lotId: kT7F6LotTY2511,
      lotCode: 'TY2511',
      exp: DateTime(2027, 11, 30),
      isExp: false,
      uom: 'lọ',
      book: 3,
    ),
    (
      id: kT7F7LineD,
      pid: kT7F6ProdAmox,
      name: 'Amox 500',
      code: 'SP-000066',
      lotId: null,
      lotCode: null,
      exp: null,
      isExp: false,
      uom: 'hộp',
      book: 41,
    ),
    (
      id: kT7F7LineE,
      pid: kT7F6ProdNobivac,
      name: 'Nobivac DHPPi',
      code: 'SP-000184',
      lotId: kT7F6LotDH2509,
      lotCode: 'DH2509',
      exp: DateTime(2027, 9, 20),
      isExp: false,
      uom: 'hộp',
      book: 50,
    ),
    (
      id: kT7F7LineF,
      pid: kT7F6ProdNobivac,
      name: 'Nobivac DHPPi',
      code: 'SP-000184',
      lotId: kT7F6LotDH2507,
      lotCode: 'DH2507',
      exp: DateTime(2027, 5, 15),
      isExp: false,
      uom: 'hộp',
      book: 70,
    ),
    (
      id: kT7F7LineG,
      pid: kT7F6ProdFrontline,
      name: 'Frontline Plus chó 10–20kg',
      code: 'SP-000203',
      lotId: kT7F6LotFP2606,
      lotCode: 'FP2606',
      exp: DateTime(2027, 6, 30),
      isExp: false,
      uom: 'tuýp',
      book: 36,
    ),
    (
      id: kT7F7LineH,
      pid: kT7F6ProdRoyalCanin,
      name: 'Royal Canin Mini Adult 2kg',
      code: 'SP-000031',
      lotId: null,
      lotCode: null,
      exp: null,
      isExp: false,
      uom: 'gói',
      book: 18,
    ),
    (
      id: kT7F7LineI,
      pid: kT7F6ProdWhiskas,
      name: 'Pate Whiskas cá ngừ 85g',
      code: 'SP-000045',
      lotId: kT7F6LotWK2603,
      lotCode: 'WK2603',
      exp: DateTime(2027, 3, 1),
      isExp: false,
      uom: 'lon',
      book: 96,
    ),
    (
      id: kT7F7LineJ,
      pid: kT7F6ProdOxy,
      name: 'Oxytetracycline LA',
      code: 'SP-000147',
      lotId: null,
      lotCode: null,
      exp: null,
      isExp: false,
      uom: 'chai',
      book: 11,
    ),
  ];

  return raw
      .map((r) {
        final first = firstOverrides[r.id] ?? (withBook ? r.book : null);
        final variance = first != null ? first - r.book : null;
        final needsRecount = variance != null && variance != 0;
        return _line(
          lineId: r.id,
          productId: r.pid,
          productName: r.name,
          productCode: r.code,
          lotId: r.lotId,
          lotCode: r.lotCode,
          expiryDate: r.exp,
          isExpired: r.isExp,
          uom: r.uom,
          draftQty: drafts[r.id],
          bookQty: withBook ? r.book : null,
          firstQty: first,
          variance: variance,
          needsRecount: needsRecount,
          recountQty: recountOverrides[r.id],
          lossReason: reasons[r.id],
          adjustQty: adjustOverrides[r.id],
          adjustValueVnd: adjustValueOverrides[r.id],
        );
      })
      .toList(growable: false);
}

StocktakeSession t7f7CountingSession({List<StocktakeLine>? extraLines}) {
  final lines = [
    ..._baseLines(drafts: {kT7F7LineA: 0, kT7F7LineB: 11, kT7F7LineD: 39}),
    ...?extraLines,
  ];
  return StocktakeSession(
    id: kT7F6Session1Id,
    code: 'KK-261201-01',
    scopeKind: StocktakeScopeKind.all,
    scopeLabel: 'Toàn kho',
    counterName: 'Lê Quốc Bảo',
    reason: 'Kiểm kê định kỳ',
    status: StocktakeStatus.counting,
    openedAt: DateTime(2026, 12, 1, 8, 30),
    lines: lines,
  );
}

StocktakeSession t7f7RecountSession() => StocktakeSession(
  id: kT7F6Session1Id,
  code: 'KK-261201-01',
  scopeKind: StocktakeScopeKind.all,
  scopeLabel: 'Toàn kho',
  counterName: 'Lê Quốc Bảo',
  reason: 'Kiểm kê định kỳ',
  status: StocktakeStatus.recount,
  openedAt: DateTime(2026, 12, 1, 8, 30),
  firstSubmittedAt: DateTime(2026, 12, 1, 9, 45),
  lines: _baseLines(
    withBook: true,
    firstOverrides: {kT7F7LineD: 39, kT7F7LineB: 10},
  ),
);

StocktakeSession t7f7AdjustedSession() => StocktakeSession(
  id: kT7F6Session1Id,
  code: 'KK-261201-01',
  scopeKind: StocktakeScopeKind.all,
  scopeLabel: 'Toàn kho',
  counterName: 'Lê Quốc Bảo',
  reason: 'Kiểm kê định kỳ',
  status: StocktakeStatus.completed,
  resultKind: StocktakeResultKind.adjusted,
  openedAt: DateTime(2026, 12, 1, 8, 30),
  firstSubmittedAt: DateTime(2026, 12, 1, 9, 45),
  completedAt: DateTime(2026, 12, 1, 10, 15),
  completedByName: 'Phạm Thu Hà',
  adjustmentValueVnd: -265500,
  lines: _baseLines(
    withBook: true,
    firstOverrides: {kT7F7LineD: 39, kT7F7LineB: 10},
    recountOverrides: {kT7F7LineD: 39, kT7F7LineB: 10},
    reasons: {
      kT7F7LineD: StocktakeLossReason.loss,
      kT7F7LineB: StocktakeLossReason.expired,
    },
    adjustOverrides: {kT7F7LineD: -2, kT7F7LineB: -1},
    adjustValueOverrides: {kT7F7LineD: -195500, kT7F7LineB: -70000},
  ),
);

StocktakeSession t7f7MatchedSession() => StocktakeSession(
  id: kT7F6Session4Id,
  code: 'KK-261110-01',
  scopeKind: StocktakeScopeKind.lot,
  scopeLabel: 'Nobivac DHPPi · Lô DH2507',
  counterName: 'Phạm Thu Hà',
  reason: 'Kiểm kê định kỳ',
  status: StocktakeStatus.completed,
  resultKind: StocktakeResultKind.matched,
  openedAt: DateTime(2026, 11, 10, 9, 12),
  firstSubmittedAt: DateTime(2026, 11, 10, 9, 40),
  completedAt: DateTime(2026, 11, 10, 9, 40),
  completedByName: 'Phạm Thu Hà',
  adjustmentValueVnd: 0,
  lines: [
    _line(
      lineId: kT7F7LineF,
      productId: kT7F6ProdNobivac,
      productName: 'Nobivac DHPPi',
      productCode: 'SP-000184',
      lotId: kT7F6LotDH2507,
      lotCode: 'DH2507',
      expiryDate: DateTime(2027, 5, 15),
      uom: 'hộp',
      bookQty: 70,
      firstQty: 70,
      variance: 0,
    ),
  ],
);

StocktakeSession t7f7CancelledSession() => StocktakeSession(
  id: kT7F6Session5Id,
  code: 'KK-261102-01',
  scopeKind: StocktakeScopeKind.all,
  scopeLabel: 'Toàn kho',
  counterName: 'Lê Quốc Bảo',
  reason: 'Kiểm kê định kỳ',
  status: StocktakeStatus.cancelled,
  openedAt: DateTime(2026, 11, 2, 14, 30),
  cancelledAt: DateTime(2026, 11, 2, 14, 52),
  cancelReason: 'Mở nhầm phạm vi',
  lines: _baseLines(
    drafts: {kT7F7LineA: 0, kT7F7LineB: 11, kT7F7LineC: 3, kT7F7LineD: 39},
  ),
);

StocktakeUnexpectedOptions t7f7UnexpectedOptions() => StocktakeUnexpectedOptions(
  products: [
    StocktakeUnexpectedProduct(
      id: kT7F7ProdBravecto,
      name: 'Bravecto chó 10–20kg',
      code: 'SP-000210',
      uom: 'viên',
      trackingMode: 'lot',
      lots: [
        StocktakeUnexpectedLot(
          id: kT7F7LotBV2701,
          lotCode: 'BV2701',
          expiryDate: DateTime(2027, 1, 31),
          expiryPrecision: 'DAY',
        ),
      ],
    ),
    const StocktakeUnexpectedProduct(
      id: kT7F7ProdNexGard,
      name: 'NexGard Spectra M',
      code: 'SP-000215',
      uom: 'viên',
      trackingMode: 'none',
      lots: [],
    ),
    const StocktakeUnexpectedProduct(
      id: kT7F7ProdVitB12,
      name: 'Vitamin B12 thú y',
      code: 'SP-000233',
      uom: 'lọ',
      trackingMode: 'none',
      lots: [],
    ),
  ],
);

StocktakeLine t7f7BravectoLine({num? draftQty}) => _line(
  lineId: kT7F7LineX,
  productId: kT7F7ProdBravecto,
  productName: 'Bravecto chó 10–20kg',
  productCode: 'SP-000210',
  lotId: kT7F7LotBV2701,
  lotCode: 'BV2701',
  expiryDate: DateTime(2027, 1, 31),
  uom: 'viên',
  isUnexpected: true,
  draftQty: draftQty,
);

StocktakeLine t7f7NexGardLine({num? draftQty}) => _line(
  lineId: kT7F7LineX,
  productId: kT7F7ProdNexGard,
  productName: 'NexGard Spectra M',
  productCode: 'SP-000215',
  uom: 'viên',
  isUnexpected: true,
  draftQty: draftQty,
);

typedef SaveDraftCall = ({String sessionId, String lineId, num? quantity});
typedef AddUnexpectedCall = ({
  String sessionId,
  String productId,
  String? lotId,
  String? lotCode,
  DateTime? expiryDate,
  String? expiryPrecision,
});
typedef SubmitCountsCall = ({
  String idempotencyKey,
  String sessionId,
  List<StocktakeCountInput> counts,
});
typedef CancelStocktakeCall = ({
  String idempotencyKey,
  String sessionId,
  String reason,
});

class T7F7StocktakeRepository extends FakeStocktakeRepository {
  T7F7StocktakeRepository({
    super.sessions,
    super.formOptions,
    super.listError,
    super.formOptionsError,
    super.openResult,
    StocktakeSession? session,
    Map<String, StocktakeSession>? sessionsById,
    StocktakeUnexpectedOptions? unexpected,
  }) : session = session ?? t7f7CountingSession(),
       sessionsById = sessionsById ?? {},
       unexpected = unexpected ?? t7f7UnexpectedOptions();

  StocktakeSession session;
  final Map<String, StocktakeSession> sessionsById;
  StocktakeUnexpectedOptions unexpected;

  Object? getError;
  Object? saveDraftError;
  Object? unexpectedOptionsError;
  Object? addUnexpectedError;
  Object? submitFirstError;
  Object? submitRecountError;
  Object? cancelError;

  StocktakeSubmitResult submitFirstResult = const StocktakeSubmitResult(
    status: StocktakeStatus.recount,
  );
  StocktakeSubmitResult submitRecountResult = const StocktakeSubmitResult(
    status: StocktakeStatus.completed,
    resultKind: StocktakeResultKind.adjusted,
  );
  StocktakeStatus cancelResult = StocktakeStatus.cancelled;
  StocktakeLine? addUnexpectedResult;

  final List<String> getCalls = [];
  final List<SaveDraftCall> saveDraftCalls = [];
  final List<String> unexpectedOptionsCalls = [];
  final List<AddUnexpectedCall> addUnexpectedCalls = [];
  final List<SubmitCountsCall> submitFirstCalls = [];
  final List<SubmitCountsCall> submitRecountCalls = [];
  final List<CancelStocktakeCall> cancelCalls = [];

  @override
  Future<StocktakeSession> get(String sessionId) async {
    getCalls.add(sessionId);
    final err = getError;
    if (err != null) throw err;
    return sessionsById[sessionId] ?? session;
  }

  @override
  Future<void> saveDraft({
    required String sessionId,
    required String lineId,
    num? quantity,
  }) async {
    saveDraftCalls.add((
      sessionId: sessionId,
      lineId: lineId,
      quantity: quantity,
    ));
    final err = saveDraftError;
    if (err != null) throw err;
  }

  @override
  Future<StocktakeUnexpectedOptions> unexpectedOptions(String sessionId) async {
    unexpectedOptionsCalls.add(sessionId);
    final err = unexpectedOptionsError;
    if (err != null) throw err;
    return unexpected;
  }

  @override
  Future<StocktakeLine> addUnexpected({
    required String sessionId,
    required String productId,
    String? lotId,
    String? lotCode,
    DateTime? expiryDate,
    String? expiryPrecision,
  }) async {
    addUnexpectedCalls.add((
      sessionId: sessionId,
      productId: productId,
      lotId: lotId,
      lotCode: lotCode,
      expiryDate: expiryDate,
      expiryPrecision: expiryPrecision,
    ));
    final err = addUnexpectedError;
    if (err != null) throw err;
    if (addUnexpectedResult != null) return addUnexpectedResult!;
    if (productId == kT7F7ProdBravecto) return t7f7BravectoLine();
    return t7f7NexGardLine();
  }

  @override
  Future<StocktakeSubmitResult> submitFirst({
    required String idempotencyKey,
    required String sessionId,
    required List<StocktakeCountInput> counts,
  }) async {
    submitFirstCalls.add((
      idempotencyKey: idempotencyKey,
      sessionId: sessionId,
      counts: counts,
    ));
    final err = submitFirstError;
    if (err != null) throw err;
    return submitFirstResult;
  }

  @override
  Future<StocktakeSubmitResult> submitRecount({
    required String idempotencyKey,
    required String sessionId,
    required List<StocktakeCountInput> counts,
  }) async {
    submitRecountCalls.add((
      idempotencyKey: idempotencyKey,
      sessionId: sessionId,
      counts: counts,
    ));
    final err = submitRecountError;
    if (err != null) throw err;
    return submitRecountResult;
  }

  @override
  Future<StocktakeStatus> cancel({
    required String idempotencyKey,
    required String sessionId,
    required String reason,
  }) async {
    cancelCalls.add((
      idempotencyKey: idempotencyKey,
      sessionId: sessionId,
      reason: reason,
    ));
    final err = cancelError;
    if (err != null) throw err;
    return cancelResult;
  }
}

/// Cùng phiên [s] nhưng mọi mặt hàng không có mã (cửa hàng bỏ trống ô mã).
StocktakeSession t7f7WithoutCodes(StocktakeSession s) => StocktakeSession(
  id: s.id,
  code: s.code,
  scopeKind: s.scopeKind,
  scopeLabel: s.scopeLabel,
  counterName: s.counterName,
  reason: s.reason,
  status: s.status,
  resultKind: s.resultKind,
  openedAt: s.openedAt,
  firstSubmittedAt: s.firstSubmittedAt,
  completedAt: s.completedAt,
  completedByName: s.completedByName,
  cancelledAt: s.cancelledAt,
  cancelReason: s.cancelReason,
  adjustmentValueVnd: s.adjustmentValueVnd,
  stockChanges: s.stockChanges,
  lines: [
    for (final l in s.lines)
      _line(
        productCode: '',
        lineId: l.lineId,
        productId: l.productId,
        productName: l.productName,
        lotId: l.lotId,
        lotCode: l.lotCode,
        expiryDate: l.expiryDate,
        isExpired: l.isExpired,
        uom: l.uom,
        isUnexpected: l.isUnexpected,
        draftQty: l.draftQty,
        needsRecount: l.needsRecount,
        lossReason: l.lossReason,
        firstQty: l.firstQty,
        recountQty: l.recountQty,
        bookQty: l.bookQty,
        variance: l.variance,
        adjustQty: l.adjustQty,
        adjustValueVnd: l.adjustValueVnd,
      ),
  ],
);
