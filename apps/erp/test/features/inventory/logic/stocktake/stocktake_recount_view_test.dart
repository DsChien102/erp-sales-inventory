import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_recount_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f7_samples.dart';

void main() {
  test('needs_reason_follows_recount', () {
    final session = t7f7RecountSession();
    final lineD = session.lines.firstWhere((l) => l.lineId == kT7F7LineD);
    // lineD: book=41, first=39, variance=-2
    expect(stocktakeNeedsReason(lineD, ''), isTrue);
    expect(stocktakeNeedsReason(lineD, '41'), isFalse);
    expect(stocktakeNeedsReason(lineD, '42'), isFalse);
    expect(stocktakeNeedsReason(lineD, '39'), isTrue);

    // Đếm đầu thừa (+1), nhập thấp hơn sổ (< 41) → true; ô trống → false
    const surplusLine = StocktakeLine(
      lineId: 's1',
      productId: 'p1',
      productName: 'Amox 500',
      productCode: 'SP-000066',
      isExpired: false,
      uom: 'hộp',
      isUnexpected: false,
      needsRecount: true,
      bookQty: 41,
      firstQty: 42,
      variance: 1,
    );
    expect(stocktakeNeedsReason(surplusLine, ''), isFalse);
    expect(stocktakeNeedsReason(surplusLine, '42'), isFalse);
    expect(stocktakeNeedsReason(surplusLine, '40'), isTrue);
  });

  test('keep_label', () {
    final session = t7f7RecountSession();
    final lineD = session.lines.firstWhere((l) => l.lineId == kT7F7LineD);
    expect(stocktakeKeepLabel(lineD, web: true), 'Vẫn 39');
    expect(stocktakeKeepLabel(lineD, web: false), 'Vẫn 39 hộp');
  });

  test('qty_uom', () {
    expect(stocktakeQtyUom(41, 'hộp'), '41 hộp');
    expect(stocktakeQtyUom(1.5, 'chai'), '1,5 chai');
  });

  test('recount_submit_error_text', () {
    expect(
      stocktakeRecountSubmitError(network: true, message: 'err'),
      'Không ghi nhận được. Vui lòng thử lại.',
    );
    expect(
      stocktakeRecountSubmitError(network: false, message: 'Lỗi máy chủ'),
      'Lỗi máy chủ',
    );
  });
}
