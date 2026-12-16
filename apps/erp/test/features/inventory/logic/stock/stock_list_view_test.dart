import 'package:erp/features/inventory/data/models/lot_date.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/logic/stock/stock_list_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const enro = StockOverviewItem(
    productId: 'enro',
    name: 'Enrofloxacin 10%',
    code: 'SP-000091',
    uom: 'lọ',
    isLotTracked: false,
    physical: 0,
    available: 0,
    threshold: 10,
    targetLevel: 30,
  );

  const amox = StockOverviewItem(
    productId: 'amox',
    name: 'Amoxicillin 15%',
    code: 'SP-000010',
    uom: 'hộp',
    isLotTracked: false,
    physical: 41,
    available: 41,
    threshold: 50,
    targetLevel: 80,
  );

  const nobivac = StockOverviewItem(
    productId: 'nobivac',
    name: 'Nobivac DHPPi',
    code: 'SP-000184',
    uom: 'hộp',
    isLotTracked: true,
    physical: 120,
    available: 120,
    hasNearExpiry: true,
    threshold: 30,
    targetLevel: 80,
    nearestLot: StockLot(
      lotId: 'l-dh',
      code: 'DH2509',
      expiry: LotDate(year: 2026, month: 12, day: 30),
      physical: 40,
      isNearExpiry: true,
      daysToExpiry: 29,
    ),
  );

  const tylo = StockOverviewItem(
    productId: 'tylo',
    name: 'Tylosin 20%',
    code: 'SP-000122',
    uom: 'lọ',
    isLotTracked: true,
    physical: 14,
    available: 3,
    hasExpired: true,
    threshold: 8,
    targetLevel: 24,
    nearestLot: StockLot(
      lotId: 'l-ty',
      code: 'TY2408',
      expiry: LotDate(year: 2026, month: 10, day: 31),
      physical: 11,
      isExpired: true,
      daysToExpiry: -31,
    ),
  );

  const oxy = StockOverviewItem(
    productId: 'oxy',
    name: 'Oxytetracycline',
    code: 'SP-000200',
    uom: 'chai',
    isLotTracked: false,
    physical: 12,
    available: 12,
  );

  const zeroCap = StockOverviewItem(
    productId: 'z',
    name: 'Zero',
    code: 'SP-0',
    uom: 'cái',
    isLotTracked: false,
    physical: 0,
    available: 0,
    threshold: 0,
    targetLevel: 0,
  );

  test('meter_tones', () {
    final e = stockMeterView(enro);
    expect(e.hasPolicy, isTrue);
    expect(e.tone, StockMeterTone.danger);
    expect(e.fill, 0);
    expect(e.tick, closeTo(1 / 3, 0.0001));

    final a = stockMeterView(amox);
    expect(a.tone, StockMeterTone.warning);
    expect(a.fill, closeTo(0.5125, 0.0001));

    final n = stockMeterView(nobivac);
    expect(n.tone, StockMeterTone.ok);
    expect(n.fill, 1);
  });

  test('meter_none_without_policy', () {
    final m = stockMeterView(oxy);
    expect(m.hasPolicy, isFalse);
    expect(stockThresholdLabel(oxy), 'Chưa đặt');
    expect(stockThresholdLabel(enro), '10 / 30');
  });

  test('meter_cap_zero', () {
    final m = stockMeterView(zeroCap);
    expect(m.hasPolicy, isTrue);
    expect(m.fill, 0);
    expect(m.tick, 0);
  });

  test('lot_note_expired', () {
    final note = stockLotNote(tylo);
    expect(note, isNotNull);
    expect(note!.tone, StockLotNoteTone.danger);
    expect(note.text, 'Lô TY2408 hết hạn 31/10/2026 · 11 lọ');
  });

  test('lot_note_near', () {
    final note = stockLotNote(nobivac);
    expect(note, isNotNull);
    expect(note!.tone, StockLotNoteTone.warning);
    expect(note.text, 'Lô DH2509 hết hạn 30/12/2026 · còn 29 ngày');
  });

  test('lot_note_month_precision', () {
    const item = StockOverviewItem(
      productId: 'm',
      name: 'Month lot',
      code: 'SP-M',
      uom: 'hộp',
      isLotTracked: true,
      physical: 10,
      available: 10,
      nearestLot: StockLot(
        lotId: 'l-m',
        code: 'M2711',
        expiry: LotDate(year: 2027, month: 11),
        physical: 10,
      ),
    );
    expect(stockLotNote(item), isNull);
  });
}
