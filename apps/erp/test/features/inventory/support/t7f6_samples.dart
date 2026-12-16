import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:flutter_test/flutter_test.dart';

final kT7F6Now = DateTime(2026, 12, 1, 9, 41);

const kT7F6Session1Id = '00000000-0000-4000-8000-000000000301';
const kT7F6Session2Id = '00000000-0000-4000-8000-000000000302';
const kT7F6Session3Id = '00000000-0000-4000-8000-000000000303';
const kT7F6Session4Id = '00000000-0000-4000-8000-000000000304';
const kT7F6Session5Id = '00000000-0000-4000-8000-000000000305';

const kT7F6ProdAmox = '00000000-0000-4000-8000-000000000101';
const kT7F6ProdEnro = '00000000-0000-4000-8000-000000000102';
const kT7F6ProdFrontline = '00000000-0000-4000-8000-000000000103';
const kT7F6ProdNobivac = '00000000-0000-4000-8000-000000000104';
const kT7F6ProdOxy = '00000000-0000-4000-8000-000000000105';
const kT7F6ProdWhiskas = '00000000-0000-4000-8000-000000000106';
const kT7F6ProdRoyalCanin = '00000000-0000-4000-8000-000000000107';
const kT7F6ProdTylosin = '00000000-0000-4000-8000-000000000108';

const kT7F6LotDH2507 = '00000000-0000-4000-8000-000000000201';
const kT7F6LotDH2509 = '00000000-0000-4000-8000-000000000202';
const kT7F6LotFP2606 = '00000000-0000-4000-8000-000000000203';
const kT7F6LotTY2408 = '00000000-0000-4000-8000-000000000204';
const kT7F6LotTY2511 = '00000000-0000-4000-8000-000000000205';
const kT7F6LotWK2603 = '00000000-0000-4000-8000-000000000206';

const kT7F6UserBao = '00000000-0000-4000-8000-000000000001';
const kT7F6UserHa = '00000000-0000-4000-8000-000000000002';

List<StocktakeListRow> t7f6SampleSessions() => [
  StocktakeListRow(
    id: kT7F6Session1Id,
    code: 'KK-261201-01',
    scopeLabel: 'Toàn kho',
    counterName: 'Lê Quốc Bảo',
    status: StocktakeStatus.counting,
    openedAt: DateTime(2026, 12, 1, 8, 30),
    lineCount: 10,
    countedCount: 3,
    varianceCount: 0,
  ),
  StocktakeListRow(
    id: kT7F6Session2Id,
    code: 'KK-261128-02',
    scopeLabel: 'Tylosin 20%',
    counterName: 'Phạm Thu Hà',
    status: StocktakeStatus.recount,
    openedAt: DateTime(2026, 11, 28, 16, 5),
    lineCount: 2,
    countedCount: 2,
    varianceCount: 1,
  ),
  StocktakeListRow(
    id: kT7F6Session3Id,
    code: 'KK-261115-01',
    scopeLabel: 'Toàn kho',
    counterName: 'Lê Quốc Bảo',
    status: StocktakeStatus.completed,
    openedAt: DateTime(2026, 11, 15, 7, 45),
    lineCount: 10,
    countedCount: 10,
    varianceCount: 2,
  ),
  StocktakeListRow(
    id: kT7F6Session4Id,
    code: 'KK-261110-01',
    scopeLabel: 'Nobivac DHPPi · Lô DH2507',
    counterName: 'Phạm Thu Hà',
    status: StocktakeStatus.completed,
    openedAt: DateTime(2026, 11, 10, 9, 12),
    lineCount: 1,
    countedCount: 1,
    varianceCount: 0,
  ),
  StocktakeListRow(
    id: kT7F6Session5Id,
    code: 'KK-261102-01',
    scopeLabel: 'Toàn kho',
    counterName: 'Lê Quốc Bảo',
    status: StocktakeStatus.cancelled,
    openedAt: DateTime(2026, 11, 2, 14, 30),
    lineCount: 10,
    countedCount: 4,
    varianceCount: 0,
  ),
];

StocktakeFormOptions t7f6SampleFormOptions({
  List<StocktakeOpenSession> openSessions = const [],
}) => StocktakeFormOptions(
  allCount: 10,
  products: const [
    StocktakeProductOption(
      id: kT7F6ProdAmox,
      name: 'Amox 500',
      code: 'SP-000066',
      uom: 'hộp',
      lineCount: 1,
    ),
    StocktakeProductOption(
      id: kT7F6ProdEnro,
      name: 'Enrofloxacin 10%',
      code: 'SP-000091',
      uom: 'chai',
      lineCount: 1,
    ),
    StocktakeProductOption(
      id: kT7F6ProdFrontline,
      name: 'Frontline Plus chó 10–20kg',
      code: 'SP-000203',
      uom: 'tuýp',
      lineCount: 1,
    ),
    StocktakeProductOption(
      id: kT7F6ProdNobivac,
      name: 'Nobivac DHPPi',
      code: 'SP-000184',
      uom: 'hộp',
      lineCount: 2,
    ),
    StocktakeProductOption(
      id: kT7F6ProdOxy,
      name: 'Oxytetracycline LA',
      code: 'SP-000147',
      uom: 'chai',
      lineCount: 1,
    ),
    StocktakeProductOption(
      id: kT7F6ProdWhiskas,
      name: 'Pate Whiskas cá ngừ 85g',
      code: 'SP-000045',
      uom: 'lon',
      lineCount: 1,
    ),
    StocktakeProductOption(
      id: kT7F6ProdRoyalCanin,
      name: 'Royal Canin Mini Adult 2kg',
      code: 'SP-000031',
      uom: 'gói',
      lineCount: 1,
    ),
    StocktakeProductOption(
      id: kT7F6ProdTylosin,
      name: 'Tylosin 20%',
      code: 'SP-000122',
      uom: 'lọ',
      lineCount: 2,
    ),
  ],
  lots: [
    StocktakeLotOption(
      id: kT7F6LotFP2606,
      productId: kT7F6ProdFrontline,
      productName: 'Frontline Plus chó 10–20kg',
      code: 'SP-000203',
      lotCode: 'FP2606',
      expiryDate: DateTime(2027, 6, 30),
      expiryPrecision: 'DAY',
      isExpired: false,
      uom: 'tuýp',
    ),
    StocktakeLotOption(
      id: kT7F6LotDH2507,
      productId: kT7F6ProdNobivac,
      productName: 'Nobivac DHPPi',
      code: 'SP-000184',
      lotCode: 'DH2507',
      expiryDate: DateTime(2027, 5, 15),
      expiryPrecision: 'DAY',
      isExpired: false,
      uom: 'hộp',
    ),
    StocktakeLotOption(
      id: kT7F6LotDH2509,
      productId: kT7F6ProdNobivac,
      productName: 'Nobivac DHPPi',
      code: 'SP-000184',
      lotCode: 'DH2509',
      expiryDate: DateTime(2027, 9, 20),
      expiryPrecision: 'DAY',
      isExpired: false,
      uom: 'hộp',
    ),
    StocktakeLotOption(
      id: kT7F6LotWK2603,
      productId: kT7F6ProdWhiskas,
      productName: 'Pate Whiskas cá ngừ 85g',
      code: 'SP-000045',
      lotCode: 'WK2603',
      expiryDate: DateTime(2027, 3, 1),
      expiryPrecision: 'DAY',
      isExpired: false,
      uom: 'lon',
    ),
    StocktakeLotOption(
      id: kT7F6LotTY2408,
      productId: kT7F6ProdTylosin,
      productName: 'Tylosin 20%',
      code: 'SP-000122',
      lotCode: 'TY2408',
      expiryDate: DateTime(2026, 10, 31),
      expiryPrecision: 'DAY',
      isExpired: true,
      uom: 'lọ',
    ),
    StocktakeLotOption(
      id: kT7F6LotTY2511,
      productId: kT7F6ProdTylosin,
      productName: 'Tylosin 20%',
      code: 'SP-000122',
      lotCode: 'TY2511',
      expiryDate: DateTime(2027, 11, 30),
      expiryPrecision: 'DAY',
      isExpired: false,
      uom: 'lọ',
    ),
  ],
  members: const [
    StocktakeMember(
      userId: kT7F6UserBao,
      name: 'Lê Quốc Bảo',
      roleLabel: 'Nhân viên kho',
    ),
    StocktakeMember(
      userId: kT7F6UserHa,
      name: 'Phạm Thu Hà',
      roleLabel: 'Chủ cửa hàng',
    ),
  ],
  me: kT7F6UserBao,
  openSessions: openSessions,
);

const kT7F6OpenAllSession = StocktakeOpenSession(
  sessionId: kT7F6Session1Id,
  code: 'KK-261201-01',
  scopeLabel: 'Toàn kho',
  status: StocktakeStatus.counting,
  scopeKind: StocktakeScopeKind.all,
  productIds: [
    kT7F6ProdAmox,
    kT7F6ProdEnro,
    kT7F6ProdFrontline,
    kT7F6ProdNobivac,
    kT7F6ProdOxy,
    kT7F6ProdWhiskas,
    kT7F6ProdRoyalCanin,
    kT7F6ProdTylosin,
  ],
);

typedef OpenStocktakeCall = ({
  String idempotencyKey,
  StocktakeScopeKind kind,
  String? productId,
  String? lotId,
  String counterUserId,
  String reason,
});

class FakeStocktakeRepository extends Fake implements StocktakeRepository {
  FakeStocktakeRepository({
    List<StocktakeListRow>? sessions,
    StocktakeFormOptions? formOptions,
    this.listError,
    this.formOptionsError,
    this.openResult,
  }) : sessions = sessions ?? t7f6SampleSessions(),
       formOptionsData = formOptions ?? t7f6SampleFormOptions();

  List<StocktakeListRow> sessions;
  StocktakeFormOptions formOptionsData;
  Object? listError;
  Object? formOptionsError;
  Object? openError;
  OpenStocktakeResult? openResult;
  final List<OpenStocktakeCall> openCalls = [];
  int listCallCount = 0;
  int formOptionsCallCount = 0;

  @override
  Future<List<StocktakeListRow>> list() async {
    listCallCount++;
    final err = listError;
    if (err != null) throw err;
    return sessions;
  }

  @override
  Future<StocktakeFormOptions> formOptions() async {
    formOptionsCallCount++;
    final err = formOptionsError;
    if (err != null) throw err;
    return formOptionsData;
  }

  @override
  Future<OpenStocktakeResult> open({
    required String idempotencyKey,
    required StocktakeScopeKind kind,
    String? productId,
    String? lotId,
    required String counterUserId,
    required String reason,
  }) async {
    openCalls.add((
      idempotencyKey: idempotencyKey,
      kind: kind,
      productId: productId,
      lotId: lotId,
      counterUserId: counterUserId,
      reason: reason,
    ));
    final err = openError;
    if (err != null) throw err;
    return openResult ??
        const OpenStocktakeResult(
          sessionId: kT7F6Session1Id,
          code: 'KK-261201-01',
        );
  }
}
