import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/logic/reports/report_status.dart';
import 'package:erp/features/inventory/logic/reports/report_view.dart';
import 'package:flutter_test/flutter_test.dart';

StockReportRow _row({
  String id = 'p1',
  num opening = 10,
  num inQty = 0,
  num outQty = 0,
  num closing = 10,
}) =>
    StockReportRow(
      productId: id,
      name: 'SP $id',
      code: id,
      uom: 'hộp',
      openingQty: opening,
      inQty: inQty,
      outQty: outQty,
      closingQty: closing,
    );

StockCard _card({
  int? closingValue = 15725000,
  List<StockCardLine> rows = const [],
}) =>
    StockCard(
      product: const StockCardProduct(
        productId: 'p1',
        name: 'Nobivac DHPPi',
        code: 'SP-000184',
        uom: 'hộp',
        isLotTracked: true,
      ),
      from: DateTime(2026, 11, 1),
      to: DateTime(2026, 11, 30),
      asOf: DateTime(2026, 12, 1, 9, 41),
      financialMasked: closingValue == null,
      lots: const [],
      summary: const StockCardSummary(
        openingQty: 85,
        inQty: 31,
        outQty: 31,
        closingQty: 85,
      ),
      closingValue: closingValue,
      rows: rows,
    );

StockCardLine _line() => StockCardLine(
      movementId: 'm1',
      businessDate: DateTime(2026, 11, 25),
      recordedAt: DateTime(2026, 11, 25, 15, 22),
      movementKind: 'SALE',
      intentType: 'SALES_ORDER',
      docCode: 'DH-261125-0047',
      lotCode: 'DH2509',
      quantityDelta: -13,
      balanceAfter: 55,
      actorName: 'Lê Quốc Bảo',
    );

MovementDetail _movement({
  bool lotTracked = true,
  String? lotCode = 'DH2509',
  String kind = 'SALE',
  String intent = 'SALES_ORDER',
  String? reason,
  String docCode = 'DH-261125-0047',
  num delta = -13,
  num before = 68,
  num after = 55,
  String uom = 'hộp',
}) =>
    MovementDetail(
      movementId: 'm1',
      product: StockCardProduct(
        productId: 'p1',
        name: lotTracked ? 'Nobivac DHPPi' : 'Amox 500',
        code: 'SP-000184',
        uom: uom,
        isLotTracked: lotTracked,
      ),
      lotCode: lotCode,
      movementKind: kind,
      reason: reason,
      intentType: intent,
      quantityDelta: delta,
      beforeQty: before,
      afterQty: after,
      businessDate: DateTime(2026, 11, 25),
      recordedAt: DateTime(2026, 11, 25, 15, 22),
      actorName: 'Lê Quốc Bảo',
      valueAmount: -2392000,
      source: MovementSource(kind: 'ORDER', docCode: docCode, orderId: 'o1'),
    );

void main() {
  test('idle_row', () {
    expect(stockReportRowIdle(_row(inQty: 0, outQty: 0)), isTrue);
    expect(stockReportRowIdle(_row(inQty: 1, outQty: 0)), isFalse);
    expect(stockReportRowIdle(_row(inQty: 0, outQty: 2)), isFalse);
  });

  test('moved_count', () {
    final rows = [
      _row(id: 'a', inQty: 35, outQty: 0, closing: 45),
      _row(id: 'b', inQty: 0, outQty: 0, closing: 10),
      _row(id: 'c', inQty: 0, outQty: 2, closing: 8),
    ];
    expect(stockReportMovedCount(rows), 2);
  });

  test('closing_delta_signs', () {
    expect(closingDeltaText(_row(opening: 85, closing: 120)), '+35');
    expect(closingDeltaText(_row(opening: 13, closing: 11)), '−2');
    expect(closingDeltaText(_row(opening: 10, closing: 10)), isNull);
  });

  test('as_of_short_this_month_time', () {
    final today = DateTime(2026, 12, 1);
    final asOf = DateTime(2026, 12, 1, 9, 41);
    expect(
      reportAsOfShort(ReportPeriod.thisMonth(today), asOf, today),
      '09:41',
    );
  });

  test('as_of_short_last_month_date', () {
    final today = DateTime(2026, 12, 1);
    final asOf = DateTime(2026, 12, 1, 9, 41);
    expect(
      reportAsOfShort(ReportPeriod.lastMonth(today), asOf, today),
      '01/12',
    );
  });

  test('card_value_hidden_when_lot_or_empty', () {
    expect(
      stockCardShowsValue(_card(closingValue: 15725000, rows: [_line()])),
      isTrue,
    );
    expect(
      stockCardShowsValue(
        _card(closingValue: 15725000, rows: [_line()]),
        lotId: 'l1',
      ),
      isFalse,
    );
    expect(
      stockCardShowsValue(_card(closingValue: 15725000, rows: const [])),
      isFalse,
    );
    // Masked (closingValue null due to permission, not lot filter): still shows cell with "—"
    expect(
      stockCardShowsValue(_card(closingValue: null, rows: [_line()])),
      isTrue,
    );
  });

  test('all_lots_qty', () {
    final lots = [
      const StockCardLot(lotId: 'l1', lotCode: 'DH2509', closingQty: 50),
      const StockCardLot(lotId: 'l2', lotCode: 'DH2507', closingQty: 35),
    ];
    expect(stockCardAllLotsQty(lots), 85);
  });

  test('edge_label', () {
    expect(
      stockCardEdgeLabel('Tồn đầu kỳ', DateTime(2026, 11, 1)),
      'Tồn đầu kỳ · 01/11/2026',
    );
    expect(
      stockCardEdgeLabel('Tồn cuối kỳ', DateTime(2026, 11, 30)),
      'Tồn cuối kỳ · 30/11/2026',
    );
  });

  test('movement_title_count_expired', () {
    final m = _movement(
      kind: 'COUNT_LOSS',
      intent: 'STOCKTAKE',
      reason: 'EXPIRED',
      docCode: 'KK-261201-02',
    );
    expect(movementTitle(m), 'Hết hạn KK-261201-02');
  });

  test('product_line_no_lot', () {
    expect(movementProductLine(_movement()), 'Nobivac DHPPi · Lô DH2509');
    expect(
      movementProductLine(_movement(lotTracked: false, lotCode: null)),
      'Amox 500',
    );
    expect(
      movementProductLine(_movement(lotTracked: false, lotCode: 'X1')),
      'Amox 500',
    );
  });

  test('change_text_three_ways', () {
    expect(
      movementChangeText(_movement(delta: -13, before: 68, after: 55)),
      'Tồn giảm 13 hộp',
    );
    expect(
      movementChangeText(_movement(delta: 30, before: 55, after: 85)),
      'Tồn tăng 30 hộp',
    );
    expect(
      movementChangeText(_movement(delta: 0, before: 10, after: 10)),
      'Tồn không đổi',
    );
    expect(
      movementBalanceText(_movement(delta: -13, before: 68, after: 55)),
      'Số dư sau biến động: 55 hộp',
    );
    expect(
      movementSignedWithUom(_movement(delta: -13)),
      '−13 hộp',
    );
    expect(
      movementSignedWithUom(_movement(delta: 30)),
      '+30 hộp',
    );
    expect(
      movementSignedWithUom(_movement(delta: 0)),
      '0 hộp',
    );
  });

  test('meter_keep', () {
    final r = movementMeter(68, 55);
    expect(r.keep, closeTo(0.81, 0.001));
    expect(r.change, closeTo(0.19, 0.001));
  });

  test('meter_zero_before', () {
    final r = movementMeter(0, 30);
    expect(r.keep, 0);
    expect(r.change, 1);
  });

  test('meter_both_zero', () {
    final r = movementMeter(0, 0);
    expect(r.keep, 1);
    expect(r.change, 0);
  });

  test('money_no_space', () {
    expect(moneyNoSpace(39856100), '39.856.100đ');
    expect(moneyNoSpace(0), '0đ');
    expect(moneyNoSpace(-1000), '\u22121.000đ');
  });

  test('stocktake_source_route', () {
    expect(
      MovementSource.fromJson({
        'kind': 'STOCKTAKE',
        'doc_code': 'KK-1',
        'target': {'session_id': 's1'},
      }).route,
      '/warehouse/stocktakes/s1/result',
    );
    expect(
      MovementSource.fromJson({
        'kind': 'STOCKTAKE',
        'doc_code': 'KK-1',
        'target': null,
      }).route,
      isNull,
    );
  });

  test('denied_message_from_exception', () {
    const ex = AppException(
      InventoryErrorCode.permissionDenied,
      serverMessage: 'Bạn không có quyền xem báo cáo.',
    );
    final res = classifyReportError(ex, fallback: 'fallback');
    expect(res.status, ReportStatus.denied);
    expect(res.message, ex.userMessage());
  });

  group('T7-F12 pure helpers', () {
    test('gross_profit_bar_shares_valid', () {
      final s = grossProfitBarShares(
        net: 16955000,
        cogs: 12017500,
        loss: 368000,
        after: 4569500,
      );
      expect(s, isNotNull);
      expect(s!.cogs, closeTo(0.7088, 1e-4));
      expect(s.loss, closeTo(0.0217, 1e-4));
      expect(s.after, closeTo(0.2695, 1e-4));
    });

    test('gross_profit_bar_shares_zero_net_or_negative_returns_null', () {
      expect(
        grossProfitBarShares(net: 0, cogs: 0, loss: 0, after: 0),
        isNull,
      );
      expect(
        grossProfitBarShares(net: 1000, cogs: 900, loss: 200, after: -100),
        isNull,
      );
      expect(
        grossProfitBarShares(net: 1000, cogs: -10, loss: 0, after: 1010),
        isNull,
      );
    });

    test('supplier_share_of_max', () {
      expect(supplierShareOfMax(0, 0), 0);
      expect(supplierShareOfMax(7460000, 7460000), 1.0);
      expect(supplierShareOfMax(3730000, 7460000), closeTo(0.5, 1e-4));
      expect(supplierShareOfMax(-100, 1000), 0);
    });

    test('supplier_share_pct', () {
      expect(supplierSharePct(7460000, 15002000), 50);
      expect(supplierSharePct(0, 0), 0);
      expect(supplierSharePct(100, -1), 0);
    });

    test('signed_money_no_space', () {
      expect(signedMoneyNoSpace(4569500), '+4.569.500đ');
      expect(signedMoneyNoSpace(-368000), '−368.000đ');
      expect(signedMoneyNoSpace(0), '0đ');
    });

    test('profit_is_negative', () {
      expect(profitIsNegative(-1), isTrue);
      expect(profitIsNegative(0), isFalse);
      expect(profitIsNegative(1), isFalse);
    });
  });
}
