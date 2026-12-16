import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_result_cubit.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_result_state.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_result_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f6_samples.dart';
import '../../support/t7f7_samples.dart';

void main() {
  test('outcome_kinds', () {
    expect(
      stocktakeOutcome(t7f7AdjustedSession()),
      StocktakeOutcome.adjusted,
    );
    expect(
      stocktakeOutcome(t7f7MatchedSession()),
      StocktakeOutcome.matched,
    );
    expect(
      stocktakeOutcome(t7f7CancelledSession()),
      StocktakeOutcome.cancelled,
    );
  });

  test('stock_changes_per_line', () {
    final changes = stocktakeStockChanges(t7f7AdjustedSession());
    expect(changes, hasLength(2));
    expect(changes[0].line.productName, 'Tylosin 20%');
    expect(changes[0].line.lotCode, 'TY2408');
    expect(changes[0].before, 11);
    expect(changes[0].after, 10);

    expect(changes[1].line.productName, 'Amox 500');
    expect(changes[1].line.lotCode, isNull);
    expect(changes[1].before, 41);
    expect(changes[1].after, 39);
  });

  test('counted_at_cancel', () {
    expect(stocktakeCountedAtCancel(t7f7CancelledSession()), 4);
    final submittedThenCancelled = StocktakeSession(
      id: kT7F6Session5Id,
      code: 'KK-261102-01',
      scopeKind: StocktakeScopeKind.all,
      scopeLabel: 'Toàn kho',
      counterName: 'Lê Quốc Bảo',
      reason: 'Kiểm kê định kỳ',
      status: StocktakeStatus.cancelled,
      openedAt: DateTime(2026, 11, 2, 14, 30),
      firstSubmittedAt: DateTime(2026, 11, 2, 14, 45),
      cancelledAt: DateTime(2026, 11, 2, 14, 52),
      cancelReason: 'Mở nhầm phạm vi',
      lines: t7f7CancelledSession().lines,
    );
    expect(stocktakeCountedAtCancel(submittedThenCancelled), 10);
  });

  test('toast_text_and_type', () {
    final adj = stocktakeResultToast(t7f7AdjustedSession());
    expect(
      adj.text,
      'Đã ghi nhận kiểm kê KK-261201-01 · tồn kho đã điều chỉnh',
    );
    expect(adj.type, VToastType.success);

    final mat = stocktakeResultToast(t7f7MatchedSession());
    expect(
      mat.text,
      'Đã hoàn tất kiểm kê KK-261110-01 · khớp sổ, không điều chỉnh',
    );
    expect(mat.type, VToastType.success);

    final can = stocktakeResultToast(t7f7CancelledSession());
    expect(
      can.text,
      'Đã hủy phiên KK-261102-01 · không tạo điều chỉnh',
    );
    expect(can.type, VToastType.warning);
  });

  test('dialog_subtitle', () {
    expect(
      stocktakeDialogSubtitle(t7f7AdjustedSession()),
      'Toàn kho · Kiểm kê định kỳ · ghi nhận 01/12/2026 10:15',
    );
    expect(
      stocktakeDialogSubtitle(t7f7MatchedSession()),
      'Nobivac DHPPi · Lô DH2507 · hoàn tất 10/11/2026 09:40',
    );
    expect(
      stocktakeDialogSubtitle(t7f7CancelledSession()),
      'Toàn kho · hủy 02/11/2026 14:52',
    );
  });

  test('web_facts', () {
    final now = DateTime(2026, 12, 1, 10, 30);
    expect(stocktakeWebFacts(t7f7AdjustedSession(), now: now), [
      ('Phạm vi', 'Toàn kho', false),
      ('Người đếm', 'Lê Quốc Bảo', false),
      ('Mở lúc', '01/12 08:30', true),
      ('Ghi nhận', 'Phạm Thu Hà', false),
      ('Lý do', 'Kiểm kê định kỳ', false),
      ('Ghi nhận lúc', '01/12 10:15', true),
    ]);

    expect(stocktakeWebFacts(t7f7MatchedSession(), now: now), [
      ('Phạm vi', 'Nobivac DHPPi · Lô DH2507', false),
      ('Người đếm', 'Phạm Thu Hà', false),
      ('Mở lúc', '10/11 09:12', true),
      ('Hoàn tất lúc', '10/11 09:40', true),
    ]);

    expect(stocktakeWebFacts(t7f7CancelledSession(), now: now), [
      ('Phạm vi', 'Toàn kho', false),
      ('Người đếm', 'Lê Quốc Bảo', false),
      ('Mở lúc', '02/11 14:30', true),
      ('Đã đếm', '4/10 mặt hàng', false),
      ('Lý do hủy', 'Mở nhầm phạm vi', false),
      ('Hủy lúc', '02/11 14:52', true),
    ]);
  });

  test('mobile_head_meta', () {
    final adjHead = stocktakeMobileHead(StocktakeOutcome.adjusted);
    expect(adjHead.title, 'Đã hoàn tất kiểm kê');
    expect(
      adjHead.desc,
      'Điều chỉnh chênh lệch đã được ghi vào tồn kho.',
    );

    final matHead = stocktakeMobileHead(StocktakeOutcome.matched);
    expect(matHead.title, 'Đã hoàn tất kiểm kê');
    expect(
      matHead.desc,
      'Kết quả thực tế khớp số sổ. Không cần tạo điều chỉnh.',
    );

    final canHead = stocktakeMobileHead(StocktakeOutcome.cancelled);
    expect(canHead.title, 'Đã hủy phiên');
    expect(
      canHead.desc,
      'Không tạo điều chỉnh. Lịch sử đếm được giữ.',
    );

    expect(stocktakeMobileMeta(t7f7AdjustedSession()), [
      ('Phiên', 'KK-261201-01', true),
      ('Phạm vi', 'Toàn kho', false),
      ('Người ghi nhận', 'Phạm Thu Hà', false),
      ('Ghi nhận lúc', '01/12/2026 10:15', false),
    ]);

    expect(stocktakeMobileMeta(t7f7MatchedSession()), [
      ('Phiên', 'KK-261110-01', true),
      ('Phạm vi', 'Nobivac DHPPi · Lô DH2507', false),
      ('Hoàn tất lúc', '10/11/2026 09:40', false),
    ]);

    expect(stocktakeMobileMeta(t7f7CancelledSession()), [
      ('Phiên', 'KK-261102-01', true),
      ('Phạm vi', 'Toàn kho', false),
      ('Lý do', 'Mở nhầm phạm vi', false),
      ('Thời điểm', '02/11/2026 14:52', false),
    ]);
  });

  test('adj_summary', () {
    expect(
      stocktakeMobileAdjSummary(t7f7AdjustedSession()),
      '2 dòng · Thiếu 2 · thừa 0 mặt hàng',
    );
  });

  test('money_format', () {
    expect(stocktakeWebMoney(-195500), '−195.500');
    expect(stocktakeWebMoney(-265500, unit: true), '−265.500 đ');
    expect(stocktakeWebMoney(70000), '+70.000');
    expect(stocktakeWebMoney(null), '—');
    expect(stocktakeMobileMoney(-265500), '-265.500đ');
    expect(stocktakeMobileMoney(70000), '+70.000đ');
    expect(stocktakeMobileMoney(null), '—');
  });

  test('loss_reason_label', () {
    expect(stocktakeLossReasonLabel(StocktakeLossReason.loss), 'Thất thoát');
    expect(stocktakeLossReasonLabel(StocktakeLossReason.damaged), 'Hỏng');
    expect(stocktakeLossReasonLabel(StocktakeLossReason.expired), 'Hết hạn');
    expect(stocktakeLossReasonLabel(null), '—');
  });

  test('result_error_network_flag', () async {
    final repo = T7F7StocktakeRepository()
      ..getError = const AppException(
        AppErrorCode.network,
        serverMessage: 'Mất kết nối',
      );
    final cubit = StocktakeResultCubit(
      repository: repo,
      sessionId: kT7F6Session1Id,
    );
    await cubit.load();
    expect(cubit.state.status, StocktakeResultLoadStatus.error);
    expect(cubit.state.errorIsNetwork, isTrue);

    repo.getError = const AppException(AppErrorCode.noPermission);
    await cubit.load();
    expect(cubit.state.status, StocktakeResultLoadStatus.error);
    expect(cubit.state.errorIsNetwork, isFalse);
    expect(
      cubit.state.errorMessage,
      'Bạn không có quyền thực hiện thao tác này.',
    );
    await cubit.close();
  });
}
