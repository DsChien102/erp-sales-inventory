import 'package:erp/core/vietqr/vietqr_banks.dart';
import 'package:erp/core/vietqr/vietqr_payload.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CRC-16/CCITT-FALSE theo vector chuẩn', () {
    expect(VietQrPayload.crc16('123456789'), 0x29B1);
  });

  // Hai mẫu công khai trong README của thư viện vietnam-qr-pay (không do code này sinh ra).
  test('mã tĩnh khớp mẫu công khai', () {
    expect(
      VietQrPayload.build(bankBin: '970416', accountNumber: '257678859'),
      '00020101021138530010A0000007270123000697041601092576788590208QRIBFTTA'
      '53037045802VN6304AE9F',
    );
  });

  test('mã động khớp mẫu công khai', () {
    expect(
      VietQrPayload.build(
        bankBin: '970415',
        accountNumber: '0011001932418',
        amountMinor: 120000,
        content: 'ung ho lu lut',
      ),
      '00020101021238570010A00000072701270006970415011300110019324180208QRIBFTTA'
      '530370454061200005802VN62170813ung ho lu lut6304C15C',
    );
  });

  test('mã có số tiền và nội dung', () {
    final payload = VietQrPayload.build(
      bankBin: '970436',
      accountNumber: '0071001234567',
      amountMinor: 26000,
      content: 'Thanh toán 0912345678',
    );
    expect(payload, startsWith('000201010212'));
    expect(payload, contains('5303704540526000' '5802VN'));
    expect(payload, contains('62250821Thanh toan 0912345678'));
    final body = payload.substring(0, payload.length - 4);
    expect(
      payload.substring(payload.length - 4),
      VietQrPayload.crc16(body).toRadixString(16).toUpperCase().padLeft(4, '0'),
    );
  });

  test('nội dung bỏ dấu, ký tự lạ và cắt 25 ký tự', () {
    expect(VietQrPayload.sanitizeContent('Đơn hàng: ĐH-01'), 'Don hang DH01');
    expect(VietQrPayload.sanitizeContent('a' * 40).length, 25);
    expect(VietQrPayload.sanitizeContent('e\u0301'), 'e');
  });

  test('danh sách ngân hàng: BIN 6 số, không trùng', () {
    expect(vietQrBanks.every((b) => RegExp(r'^\d{6}$').hasMatch(b.bin)), isTrue);
    expect(vietQrBanks.map((b) => b.bin).toSet().length, vietQrBanks.length);
    expect(VietQrBank.byBin('970436')?.shortName, 'Vietcombank');
    expect(VietQrBank.byBin('000000'), isNull);
  });
}
