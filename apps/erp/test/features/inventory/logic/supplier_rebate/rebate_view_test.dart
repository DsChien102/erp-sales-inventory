import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_models.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_view.dart';
import 'package:flutter_test/flutter_test.dart';

RebateAllocation _alloc({
  String id = 'p1',
  String name = 'Nobivac DHPPi',
  String uom = 'hộp',
  num paidQty = 250,
  num onHandQty = 120,
  int? rebatePartVnd = 1366800,
  int? inventoryPartVnd = 656064,
  int? cogsPartVnd = 710736,
  num? avgCostBefore = 185000,
  num? avgCostAfter = 179533,
}) {
  return RebateAllocation(
    productId: id,
    name: name,
    uom: uom,
    paidQty: paidQty,
    onHandQty: onHandQty,
    rebatePartVnd: rebatePartVnd,
    inventoryPartVnd: inventoryPartVnd,
    cogsPartVnd: cogsPartVnd,
    avgCostBefore: avgCostBefore,
    avgCostAfter: avgCostAfter,
  );
}

RebatePreview _preview({List<RebateAllocation>? allocations}) {
  return RebatePreview(
    programId: 'prog-1',
    programName: 'Chiết khấu đạt mốc · An Việt 2026',
    supplierName: 'Công ty TNHH Thú y An Việt',
    targetQty: 300,
    progressQty: 312,
    rebatePercent: 3,
    uom: 'hộp',
    baseAmountVnd: 51450000,
    proposedAmountVnd: 1543500,
    amountVnd: 1543500,
    allocations: allocations ?? [_alloc()],
    inventoryPartTotal: 772914,
    cogsPartTotal: 770586,
  );
}

RecordedRebate _recorded({
  int? rebateAmountVnd = 1543500,
  List<RebateAllocation>? allocations,
}) {
  return RecordedRebate(
    rebateId: 'reb-1',
    documentNo: 'CK-AV-2611',
    documentDate: DateTime(2026, 12, 1),
    baseAmountVnd: 51450000,
    proposedAmountVnd: 1543500,
    rebateAmountVnd: rebateAmountVnd,
    inventoryPartVnd: 772914,
    cogsPartVnd: 770586,
    recordedAt: DateTime(2026, 12, 1, 9, 41),
    recordedByName: 'Minh',
    allocations: allocations ?? [_alloc()],
  );
}

void main() {
  test('diff_equal_is_bang_de_xuat', () {
    expect(rebateAmountDiffText(1543500, 1543500), 'Bằng đề xuất');
  });

  test('diff_less_has_minus_u2212', () {
    expect(rebateAmountDiffText(1400000, 1543500), '−143.500 đ');
    expect(rebateAmountDiffText(1400000, 1543500).startsWith('\u2212'), isTrue);
  });

  test('diff_more_has_plus', () {
    expect(rebateAmountDiffText(1593500, 1543500), '+50.000 đ');
  });

  test('basis_line_matches_proto', () {
    expect(
      rebateBasisLine(_preview()),
      '3% × 51.450.000 đ tiền mua · đã mua 312 / 300 hộp · Công ty TNHH Thú y An Việt',
    );
  });

  test('avg_changed_count_skips_null_and_equal', () {
    final items = [
      _alloc(id: 'a', avgCostBefore: 185000, avgCostAfter: 179533),
      _alloc(id: 'b', avgCostBefore: 95500, avgCostAfter: 92650),
      _alloc(id: 'c', avgCostBefore: 100000, avgCostAfter: 100000),
      _alloc(id: 'd', avgCostBefore: null, avgCostAfter: 90000),
      _alloc(id: 'e', avgCostBefore: 90000, avgCostAfter: null),
    ];
    expect(rebateAvgChangedCount(items), 2);
  });

  test('toast_text_two_products', () {
    final r = _recorded(
      allocations: [
        _alloc(id: 'a', avgCostBefore: 185000, avgCostAfter: 179533),
        _alloc(id: 'b', avgCostBefore: 95500, avgCostAfter: 92650),
      ],
    );
    expect(
      rebateRecordedToast(r),
      'Đã ghi nhận chiết khấu 1.543.500 đ · bình quân 2 sản phẩm đã giảm',
    );
  });

  test('toast_text_zero_products_drops_tail', () {
    final r = _recorded(
      allocations: [
        _alloc(id: 'a', avgCostBefore: 185000, avgCostAfter: 185000),
      ],
    );
    expect(
      rebateRecordedToast(r),
      'Đã ghi nhận chiết khấu 1.543.500 đ',
    );
  });

  test('result_sentence', () {
    expect(
      rebateResultSentence(
        'Công ty TNHH Thú y An Việt',
        'Chiết khấu đạt mốc · An Việt 2026',
        1543500,
      ),
      '1.543.500 đ từ Công ty TNHH Thú y An Việt cho chương trình "Chiết khấu đạt mốc · An Việt 2026".',
    );
  });

  test('confirm_count_only_inventory_part', () {
    final p = _preview(
      allocations: [
        _alloc(id: 'a', inventoryPartVnd: 656064),
        _alloc(id: 'b', inventoryPartVnd: 0),
        _alloc(id: 'c', inventoryPartVnd: null),
        _alloc(id: 'd', inventoryPartVnd: 116850),
      ],
    );
    expect(rebateConfirmProductCount(p), 2);
  });

  test('money_null_is_dash', () {
    expect(formatVnd(null), '—');
    expect(formatVnd(1543500), '1.543.500 đ');
    expect(groupPlain(null), '—');
    expect(groupPlain(185000), '185.000');
  });
}
