import 'package:erp/features/inventory/data/models/lot_date.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/logic/stock/stock_detail_view.dart';
import 'package:erp/features/inventory/logic/stock/stock_list_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 12, 1);

  test('lot_timeline_near', () {
    const lot = StockLot(
      lotId: 'l-dh2509',
      code: 'DH2509',
      expiry: LotDate(year: 2026, month: 12, day: 30),
      physical: 50,
      isExpired: false,
      isNearExpiry: true,
      daysToExpiry: 29,
    );
    final v = lotTimelineView(lot, nearDays: 60, today: today)!;
    expect(v.headline, 'Còn 29 ngày');
    expect(v.tone, LotTimelineTone.warning);
    expect(v.expired, isFalse);
    expect(v.nearStartLabel, '31/10');
    expect(v.expiryLabel, '30/12');
    expect(v.todayLabel, '01/12/2026');
    expect(v.note, 'vẫn đủ điều kiện bán theo chính sách hiện tại.');
    expect(v.pos, closeTo((31 + 120) / 180, 0.001));
    expect(v.sellable, 50);
  });

  test('lot_timeline_expired', () {
    const lot = StockLot(
      lotId: 'l-ty2408',
      code: 'TY2408',
      expiry: LotDate(year: 2026, month: 10, day: 31),
      physical: 11,
      isExpired: true,
      isNearExpiry: false,
      daysToExpiry: -31,
    );
    final v = lotTimelineView(lot, nearDays: 30, today: today)!;
    expect(v.headline, 'Đã hết hạn 31 ngày');
    expect(v.tone, LotTimelineTone.danger);
    expect(v.expired, isTrue);
    expect(v.pos, 1.0);
    expect(v.sellable, 0);
    expect(v.note, 'lượng của lô này không đủ điều kiện bán.');
  });

  test('lot_timeline_month_precision', () {
    const lot = StockLot(
      lotId: 'l-ty2511',
      code: 'TY2511',
      expiry: LotDate(year: 2027, month: 11),
      physical: 3,
    );
    final v = lotTimelineView(lot, nearDays: 30, today: today)!;
    expect(v.tone, LotTimelineTone.ok);
    expect(v.headline, 'Còn 364 ngày');
    expect(v.expiryLabel, '30/11');
  });

  test('lot_timeline_no_expiry', () {
    const lot = StockLot(
      lotId: 'l-no',
      code: 'NOEXP',
      physical: 5,
    );
    expect(lotTimelineView(lot, nearDays: 30, today: today), isNull);
  });

  test('lot_timeline_null_near_days_uses_30', () {
    const lot = StockLot(
      lotId: 'l-dh2509',
      code: 'DH2509',
      expiry: LotDate(year: 2026, month: 12, day: 30),
      physical: 50,
      isNearExpiry: true,
    );
    final withNull = lotTimelineView(lot, nearDays: null, today: today)!;
    final with30 = lotTimelineView(lot, nearDays: 30, today: today)!;
    expect(withNull.nearStartLabel, with30.nearStartLabel);
    expect(withNull.pos, with30.pos);
  });

  test('lot_timeline_zero_days', () {
    const lot = StockLot(
      lotId: 'l-zero',
      code: 'ZERO',
      expiry: LotDate(year: 2026, month: 12, day: 30),
      physical: 10,
    );
    final v = lotTimelineView(lot, nearDays: 0, today: today)!;
    expect(v.pos.isFinite, isTrue);
    expect(v.pos, inInclusiveRange(0.0, 1.0));
  });

  test('web_sort_lots', () {
    const a = StockLot(
      lotId: '1',
      code: 'A',
      expiry: LotDate(year: 2027, month: 1, day: 1),
      physical: 1,
    );
    const a2 = StockLot(
      lotId: '2',
      code: 'A2',
      expiry: LotDate(year: 2027, month: 2, day: 1),
      physical: 1,
    );
    const b = StockLot(
      lotId: '3',
      code: 'B',
      expiry: LotDate(year: 2026, month: 12, day: 30),
      physical: 1,
      isNearExpiry: true,
    );
    const c = StockLot(
      lotId: '4',
      code: 'C',
      expiry: LotDate(year: 2026, month: 10, day: 31),
      physical: 1,
      isExpired: true,
    );
    final sorted = webSortLots([a, a2, b, c]);
    expect(sorted.map((e) => e.code).toList(), ['C', 'B', 'A', 'A2']);
  });

  test('meter_for_matches_overview', () {
    const amox = StockOverviewItem(
      productId: 'amx',
      name: 'Amox 500',
      code: 'SP-000066',
      uom: 'hộp',
      isLotTracked: false,
      physical: 41,
      available: 41,
      threshold: 50,
      targetLevel: 80,
    );
    final fromOverview = stockMeterView(amox);
    final fromFor = stockMeterFor(available: 41, threshold: 50, target: 80);
    expect(fromFor.hasPolicy, fromOverview.hasPolicy);
    expect(fromFor.fill, fromOverview.fill);
    expect(fromFor.tick, fromOverview.tick);
    expect(fromFor.tone, fromOverview.tone);
    expect(fromFor.threshold, fromOverview.threshold);
    expect(fromFor.cap, fromOverview.cap);
  });
}
