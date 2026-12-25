import 'package:flutter/services.dart';

/// Ô hạn dùng / ngày sản xuất: chỉ nhận số, tự thêm `/` khi gõ xong ngày, tháng.
///
/// Bao bì ghi ngày theo ba kiểu, chỉ cần gõ số:
/// `30062027` → `30/06/2027`, `062027` → `06/2027`, `2027` → `2027`.
/// Phân biệt được vì tháng chỉ tới 12 còn năm bắt đầu bằng 20. Riêng `20` ở đầu
/// có thể là ngày 20 hoặc năm 20xx nên chờ số thứ ba (0, 1 là tháng).
class LotDateInputFormatter extends TextInputFormatter {
  const LotDateInputFormatter();

  static final _separators = RegExp(r'[-.\s]');
  static final _notAllowed = RegExp(r'[^0-9/]');
  static final _yearFirst = RegExp(r'^(\d{4})/(\d{1,2})/(\d{1,2})$');

  static String _clean(String s) =>
      s.replaceAll(_separators, '/').replaceAll(_notAllowed, '');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = _clean(newValue.text);
    final cursor = newValue.selection.extentOffset;

    // Sửa ở giữa: giữ nguyên chỗ người dùng đang sửa, chỉ bỏ ký tự lạ.
    if (cursor >= 0 && cursor < newValue.text.length) {
      if (text.length > 10) return oldValue;
      return _value(text, _clean(newValue.text.substring(0, cursor)).length);
    }

    if (text == oldValue.text) return oldValue;

    // Xoá lùi: không tự thêm lại `/`; xoá `/` thì xoá luôn số đứng trước.
    if (oldValue.text.startsWith(text)) {
      final kept = text.isNotEmpty && oldValue.text == '$text/'
          ? text.substring(0, text.length - 1)
          : text;
      return _value(kept, kept.length);
    }

    final grouped = _group(text);
    return _value(grouped, grouped.length);
  }

  static TextEditingValue _value(String text, int cursor) => TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: cursor),
      );

  static String _group(String input) {
    // Dán kiểu 2027-06-30.
    final iso = _yearFirst.firstMatch(input);
    final text =
        iso == null ? input : '${iso[3]}/${iso[2]}/${iso[1]}';

    final done = <String>[]; // ngày, tháng đã gõ xong
    var part = '';
    void close() {
      done.add(part.padLeft(2, '0'));
      part = '';
    }

    for (final ch in text.split('')) {
      if (ch == '/') {
        // Bỏ qua `/` gõ thừa sau khi đã tự thêm, hoặc sau năm.
        if (done.length < 2 && part.isNotEmpty && part.length <= 2) close();
        continue;
      }
      if (part.length == 4) continue;
      part += ch;
      if (done.length == 2) continue; // đang gõ năm

      final n = int.parse(part);
      if (done.isEmpty) {
        if (part.length == 1 && n > 3) {
          close(); // 6 → 06/
        } else if (part.length == 2 && n != 20) {
          close();
        } else if (part.length == 3 && (ch == '0' || ch == '1')) {
          done.add('20');
          part = ch;
        }
      } else {
        // Sau tháng có thể là năm 20xx, sau ngày (> 12) thì chỉ có thể là tháng.
        final canBeYear = int.parse(done.first) <= 12;
        if (part.length == 1 && (n > 2 || (n == 2 && !canBeYear))) {
          close();
        } else if (part.length == 2 && n >= 1 && n <= 12) {
          close();
        }
      }
    }
    return [...done, part].join('/');
  }
}
