import 'package:erp/features/assistant/data.dart';
import 'package:erp/features/assistant/logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ten = TableColumn(key: 'ten', name: 'Sản phẩm', kind: ColumnKind.chu);
  const ton = TableColumn(key: 'ton', name: 'Tồn', kind: ColumnKind.so);
  const dvt = TableColumn(key: 'dvt', name: 'ĐVT', kind: ColumnKind.chu);
  const doanhThu = TableColumn(key: 'dt', name: 'Doanh thu', kind: ColumnKind.tien);
  const tyLe = TableColumn(key: 'tl', name: 'Tỷ lệ', kind: ColumnKind.phanTram);
  const ngay = TableColumn(key: 'ngay', name: 'Ngày', kind: ColumnKind.ngay);

  test('assistantTone', () {
    expect(assistantTone(AssistantStatus.ok), AssistantTone.plain);
    expect(assistantTone(AssistantStatus.troChuyen), AssistantTone.plain);
    expect(assistantTone(AssistantStatus.loi), AssistantTone.danger);
    for (final s in [
      AssistantStatus.ngoaiPhamVi,
      AssistantStatus.chuaHoTro,
      AssistantStatus.tuChoi,
      AssistantStatus.khongQuyen,
      AssistantStatus.hetLuot,
      AssistantStatus.ban,
    ]) {
      expect(assistantTone(s), AssistantTone.warning, reason: s.name);
    }
  });

  test('isNumericKind', () {
    expect(isNumericKind(ColumnKind.tien), isTrue);
    expect(isNumericKind(ColumnKind.so), isTrue);
    expect(isNumericKind(ColumnKind.phanTram), isTrue);
    expect(isNumericKind(ColumnKind.chu), isFalse);
    expect(isNumericKind(ColumnKind.ngay), isFalse);
  });

  test('isDrawable', () {
    expect(isDrawable(const TableBlock(title: 'T', columns: [ten], rows: [TableRow(cells: {'ten': 'A'})])), isTrue);
    expect(isDrawable(const TableBlock(title: 'T', columns: [ten], rows: [])), isFalse);
    expect(isDrawable(const TableBlock(title: 'T', columns: [], rows: [TableRow(cells: {})])), isFalse);
  });

  test('listColumns: cột số cuối nổi phải, kể cả khi không đứng cuối', () {
    final r = listColumns([ten, ton, dvt]); // chữ, số, chữ (bảng Tồn kho)
    expect(r.end, ton);
    expect(r.middle, [dvt]);
    expect(listColumns([ten, dvt]).end, isNull);
    expect(listColumns([ten, dvt]).middle, [dvt]);
    expect(listColumns([ten, ngay, doanhThu, tyLe]).end, tyLe);
    expect(listColumns([ten, ngay, doanhThu, tyLe]).middle, [ngay, doanhThu]);
    expect(listColumns([ten]).end, isNull);
    expect(listColumns([ten]).middle, isEmpty);
    expect(listColumns([]).end, isNull);
    expect(listColumns([]).middle, isEmpty);
  });

  test('isRankTable', () {
    expect(isRankTable([ten, doanhThu]), isTrue);
    expect(isRankTable([ten, dvt]), isFalse);
    expect(isRankTable([ten, ton, dvt]), isFalse);
    expect(isRankTable([ten, dvt, ton]), isTrue);
    expect(isRankTable([ten, ngay, ton]), isFalse);
    expect(isRankTable([]), isFalse);
    expect(isRankTable([ten]), isFalse);
  });

  test('canRetryMessage', () {
    bool f(AssistantStatus s) => canRetryMessage(AssistantMessage(AssistantReply(status: s, text: '')));
    expect([for (final s in AssistantStatus.values) if (f(s)) s], [AssistantStatus.loi, AssistantStatus.ban]);
    expect(canRetryMessage(const ErrorMessage(offline: true)), isTrue);
    expect(canRetryMessage(const ErrorMessage(offline: false)), isTrue);
    expect(canRetryMessage(const UserMessage('a')), isFalse);
  });
}
