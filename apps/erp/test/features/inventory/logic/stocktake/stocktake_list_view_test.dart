import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_list_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f6_samples.dart';

void main() {
  final sessions = t7f6SampleSessions();

  group('stocktake_list_view', () {
    test('groups_keep_server_order', () {
      final groups = stocktakeGroups(sessions);
      expect(groups.open.map((r) => r.id).toList(), [
        kT7F6Session1Id,
        kT7F6Session2Id,
      ]);
      expect(groups.closed.map((r) => r.id).toList(), [
        kT7F6Session3Id,
        kT7F6Session4Id,
        kT7F6Session5Id,
      ]);
    });

    test('opened_label_same_year', () {
      expect(
        stocktakeOpenedLabel(DateTime(2026, 12, 1, 8, 30), now: kT7F6Now),
        '01/12 08:30',
      );
      expect(
        stocktakeOpenedLabel(DateTime(2025, 11, 15, 7, 45), now: kT7F6Now),
        '15/11/2025 07:45',
      );
    });

    test('date_block', () {
      expect(
        stocktakeDateBlock(DateTime(2026, 12, 1, 8, 30)),
        (day: '01', month: 'Th12'),
      );
      expect(
        stocktakeDateBlock(DateTime(2026, 2, 5, 9, 0)),
        (day: '05', month: 'Th2'),
      );
    });

    test('headline', () {
      expect(stocktakeListHeadline(sessions), '2 phiên đang làm · 3 đã đóng');
    });

    test('web_result', () {
      expect(stocktakeWebResult(sessions[0]), isNull);
      expect(
        stocktakeWebResult(sessions[1]),
        (text: '1 mặt hàng lệch', tone: StocktakeResultTone.warning),
      );
      expect(
        stocktakeWebResult(sessions[2]),
        (text: '2 mặt hàng lệch', tone: StocktakeResultTone.warning),
      );
      expect(
        stocktakeWebResult(sessions[3]),
        (text: 'Khớp sổ', tone: StocktakeResultTone.secondary),
      );
      expect(
        stocktakeWebResult(sessions[4]),
        (text: 'Dừng ở 4/10', tone: StocktakeResultTone.secondary),
      );
    });

    test('mobile_result', () {
      expect(
        stocktakeMobileResult(sessions[1]),
        (text: '1 mặt hàng lệch · cần đếm lại', tone: StocktakeResultTone.warning),
      );
      expect(
        stocktakeMobileResult(sessions[2]),
        (text: '2 mặt hàng lệch · đã điều chỉnh', tone: StocktakeResultTone.secondary),
      );
      expect(
        stocktakeMobileResult(sessions[3]),
        (text: 'Khớp sổ', tone: StocktakeResultTone.success),
      );
      expect(
        stocktakeMobileResult(sessions[4]),
        (text: 'Dừng ở 4/10, không điều chỉnh tồn', tone: StocktakeResultTone.muted),
      );
    });

    test('row_action', () {
      expect(
        stocktakeRowAction(StocktakeStatus.counting),
        (label: 'Tiếp tục đếm', primaryLike: true),
      );
      expect(
        stocktakeRowAction(StocktakeStatus.recount),
        (label: 'Đếm lại', primaryLike: true),
      );
      expect(
        stocktakeRowAction(StocktakeStatus.completed),
        (label: 'Xem kết quả', primaryLike: false),
      );
      expect(
        stocktakeRowAction(StocktakeStatus.cancelled),
        (label: 'Xem', primaryLike: false),
      );
    });

    test('progress_zero_lines', () {
      final zero = StocktakeListRow(
        id: 'z1',
        code: 'KK-000',
        scopeLabel: 'Toàn kho',
        counterName: 'An',
        status: StocktakeStatus.counting,
        openedAt: DateTime(2026, 12, 1, 8, 0),
        lineCount: 0,
        countedCount: 0,
        varianceCount: 0,
      );
      expect(stocktakeProgress(zero), 0);
    });
  });
}
