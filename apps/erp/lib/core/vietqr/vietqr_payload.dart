/// Dựng chuỗi VietQR (chuẩn EMVCo của NAPAS) ngay trong app, không gọi dịch vụ ngoài.
abstract final class VietQrPayload {
  static const int maxContentLength = 25;

  /// [amountMinor] = số đồng; ≤ 0 thì tạo mã tĩnh, khách tự nhập tiền.
  static String build({
    required String bankBin,
    required String accountNumber,
    int amountMinor = 0,
    String content = '',
  }) {
    final hasAmount = amountMinor > 0;
    final note = sanitizeContent(content);
    final beneficiary = _tlv('00', bankBin) + _tlv('01', accountNumber);
    final account =
        _tlv('00', 'A000000727') + _tlv('01', beneficiary) + _tlv('02', 'QRIBFTTA');
    final body = StringBuffer()
      ..write(_tlv('00', '01'))
      ..write(_tlv('01', hasAmount ? '12' : '11'))
      ..write(_tlv('38', account))
      ..write(_tlv('53', '704'));
    if (hasAmount) body.write(_tlv('54', '$amountMinor'));
    body.write(_tlv('58', 'VN'));
    if (note.isNotEmpty) body.write(_tlv('62', _tlv('08', note)));
    body.write('6304');
    final crc = crc16(body.toString()).toRadixString(16).toUpperCase().padLeft(4, '0');
    return '$body$crc';
  }

  /// Bỏ dấu tiếng Việt và ký tự lạ (ngân hàng chỉ nhận ASCII), tối đa 25 ký tự.
  static String sanitizeContent(String raw) {
    final ascii = stripVietnamese(raw)
        .replaceAll(RegExp('[^A-Za-z0-9 ]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return ascii.length <= maxContentLength
        ? ascii
        : ascii.substring(0, maxContentLength).trim();
  }

  /// CRC-16/CCITT-FALSE.
  static int crc16(String input) {
    var crc = 0xFFFF;
    for (final unit in input.codeUnits) {
      crc ^= unit << 8;
      for (var i = 0; i < 8; i++) {
        crc = (crc & 0x8000) != 0 ? ((crc << 1) ^ 0x1021) & 0xFFFF : (crc << 1) & 0xFFFF;
      }
    }
    return crc;
  }

  static String _tlv(String id, String value) =>
      '$id${value.length.toString().padLeft(2, '0')}$value';
}

String stripVietnamese(String input) {
  const groups = {
    'a': 'àáảãạăằắẳẵặâầấẩẫậ',
    'e': 'èéẻẽẹêềếểễệ',
    'i': 'ìíỉĩị',
    'o': 'òóỏõọôồốổỗộơờớởỡợ',
    'u': 'ùúủũụưừứửữự',
    'y': 'ỳýỷỹỵ',
    'd': 'đ',
  };
  final map = <String, String>{
    for (final e in groups.entries)
      for (final ch in e.value.split('')) ...{
        ch: e.key,
        ch.toUpperCase(): e.key.toUpperCase(),
      },
  };
  // Dấu tổ hợp (bộ gõ macOS có thể sinh NFD) bỏ thẳng.
  return input
      .split('')
      .map((ch) => map[ch] ?? ch)
      .join()
      .replaceAll(RegExp('[\u0300-\u036f]'), '');
}
