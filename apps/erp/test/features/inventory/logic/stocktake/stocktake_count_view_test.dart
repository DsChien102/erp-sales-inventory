import 'package:erp/features/inventory/logic/stocktake/stocktake_count_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f7_samples.dart';

void main() {
  test('count_title', () {
    expect(stocktakeCountTitle(null), 'Đếm mù');
    expect(stocktakeCountTitle(t7f7CountingSession()), 'Đếm mù · KK-261201-01');
  });

  test('mobile_subtitle', () {
    expect(
      stocktakeCountMobileSubtitle(t7f7CountingSession()),
      'KK-261201-01 · Toàn kho',
    );
  });

  test('index_label', () {
    final extra = t7f7BravectoLine();
    final session = t7f7CountingSession(extraLines: [extra]);
    final lineC = session.lines.firstWhere((l) => l.lineId == kT7F7LineC);
    expect(stocktakeLineIndexLabel(session, lineC), '3');
    expect(stocktakeLineIndexLabel(session, extra), '+');
  });

  test('lot_state', () {
    final extra = t7f7BravectoLine();
    final session = t7f7CountingSession(extraLines: [extra]);
    final lineB = session.lines.firstWhere((l) => l.lineId == kT7F7LineB);
    final lineC = session.lines.firstWhere((l) => l.lineId == kT7F7LineC);
    expect(stocktakeLotState(lineB), StocktakeLotState.expired);
    expect(stocktakeLotState(extra), StocktakeLotState.unexpected);
    expect(stocktakeLotState(lineC), StocktakeLotState.sellable);
  });

  test('next_focus_skips_filled', () {
    final visibleIds = [
      kT7F7LineC,
      kT7F7LineD,
      kT7F7LineE,
      kT7F7LineF,
    ];
    final inputs = {
      kT7F7LineC: '3',
      kT7F7LineD: '39',
      kT7F7LineE: '',
      kT7F7LineF: '',
    };
    expect(stocktakeNextFocus(visibleIds, inputs, kT7F7LineC), kT7F7LineE);
    expect(stocktakeNextFocus(visibleIds, inputs, kT7F7LineF), isNull);
    expect(
      stocktakeNextFocus(visibleIds, {...inputs, kT7F7LineE: '50', kT7F7LineF: '70'}, kT7F7LineC),
      isNull,
    );
  });

  test('submit_error_text', () {
    expect(
      stocktakeCountSubmitError(network: true, message: 'err'),
      'Không nộp được kết quả. Vui lòng thử lại.',
    );
    expect(
      stocktakeCountSubmitError(network: false, message: 'Phiên đã khóa'),
      'Phiên đã khóa',
    );
  });
}
