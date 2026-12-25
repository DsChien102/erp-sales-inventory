/// Ngân hàng nhận được chuyển khoản qua VietQR. Đối chiếu mã BIN với danh sách công khai
/// của vietqr.io ngày 2026-12-21; app không gọi dịch vụ đó lúc chạy.
final class VietQrBank {
  const VietQrBank(this.bin, this.shortName, this.name);

  final String bin;
  final String shortName;
  final String name;

  static VietQrBank? byBin(String? bin) {
    for (final bank in vietQrBanks) {
      if (bank.bin == bin) return bank;
    }
    return null;
  }
}

/// Ngân hàng phổ biến đứng trước, còn lại theo bảng chữ cái.
const List<VietQrBank> vietQrBanks = [
  VietQrBank('970436', 'Vietcombank', 'Ngân hàng TMCP Ngoại Thương Việt Nam'),
  VietQrBank('970415', 'VietinBank', 'Ngân hàng TMCP Công thương Việt Nam'),
  VietQrBank('970418', 'BIDV', 'Ngân hàng TMCP Đầu tư và Phát triển Việt Nam'),
  VietQrBank('970405', 'Agribank', 'Ngân hàng Nông nghiệp và Phát triển Nông thôn Việt Nam'),
  VietQrBank('970407', 'Techcombank', 'Ngân hàng TMCP Kỹ thương Việt Nam'),
  VietQrBank('970422', 'MBBank', 'Ngân hàng TMCP Quân đội'),
  VietQrBank('970416', 'ACB', 'Ngân hàng TMCP Á Châu'),
  VietQrBank('970432', 'VPBank', 'Ngân hàng TMCP Việt Nam Thịnh Vượng'),
  VietQrBank('970423', 'TPBank', 'Ngân hàng TMCP Tiên Phong'),
  VietQrBank('970403', 'Sacombank', 'Ngân hàng TMCP Sài Gòn Thương Tín'),
  VietQrBank('970437', 'HDBank', 'Ngân hàng TMCP Phát triển Thành phố Hồ Chí Minh'),
  VietQrBank('970441', 'VIB', 'Ngân hàng TMCP Quốc tế Việt Nam'),
  VietQrBank('970425', 'ABBANK', 'Ngân hàng TMCP An Bình'),
  VietQrBank('970409', 'BacABank', 'Ngân hàng TMCP Bắc Á'),
  VietQrBank('970438', 'BaoVietBank', 'Ngân hàng TMCP Bảo Việt'),
  VietQrBank('970454', 'BVBank', 'Ngân hàng TMCP Bản Việt'),
  VietQrBank('546034', 'CAKE', 'Ngân hàng số CAKE by VPBank'),
  VietQrBank('422589', 'CIMB', 'Ngân hàng TNHH MTV CIMB Việt Nam'),
  VietQrBank('970446', 'COOPBANK', 'Ngân hàng Hợp tác xã Việt Nam'),
  VietQrBank('970431', 'Eximbank', 'Ngân hàng TMCP Xuất Nhập khẩu Việt Nam'),
  VietQrBank('970434', 'IndovinaBank', 'Ngân hàng TNHH Indovina'),
  VietQrBank('668888', 'KBank', 'Ngân hàng Đại chúng TNHH Kasikornbank'),
  VietQrBank('970452', 'KienLongBank', 'Ngân hàng TMCP Kiên Long'),
  VietQrBank('970463', 'Kookmin (HCM)', 'Ngân hàng Kookmin - Chi nhánh Thành phố Hồ Chí Minh'),
  VietQrBank('970462', 'Kookmin (Hà Nội)', 'Ngân hàng Kookmin - Chi nhánh Hà Nội'),
  VietQrBank('970449', 'LPBank', 'Ngân hàng TMCP Lộc Phát Việt Nam'),
  VietQrBank('970414', 'MBV', 'Ngân hàng TNHH MTV Việt Nam Hiện Đại'),
  VietQrBank('970426', 'MSB', 'Ngân hàng TMCP Hàng Hải'),
  VietQrBank('970428', 'NamABank', 'Ngân hàng TMCP Nam Á'),
  VietQrBank('970419', 'NCB', 'Ngân hàng TMCP Quốc Dân'),
  VietQrBank('970448', 'OCB', 'Ngân hàng TMCP Phương Đông'),
  VietQrBank('970430', 'PGBank', 'Ngân hàng TMCP Thịnh vượng và Phát triển'),
  VietQrBank('970412', 'PVcomBank', 'Ngân hàng TMCP Đại Chúng Việt Nam'),
  VietQrBank('971133', 'PVcomBank Pay', 'Ngân hàng số PVcomBank'),
  VietQrBank('970400', 'SaigonBank', 'Ngân hàng TMCP Sài Gòn Công Thương'),
  VietQrBank('970429', 'SCB', 'Ngân hàng TMCP Sài Gòn'),
  VietQrBank('970440', 'SeABank', 'Ngân hàng TMCP Đông Nam Á'),
  VietQrBank('970443', 'SHB', 'Ngân hàng TMCP Sài Gòn - Hà Nội'),
  VietQrBank('970424', 'ShinhanBank', 'Ngân hàng TNHH MTV Shinhan Việt Nam'),
  VietQrBank('963388', 'Timo', 'Ngân hàng số Timo by BVBank'),
  VietQrBank('546035', 'Ubank', 'Ngân hàng số Ubank by VPBank'),
  VietQrBank('970444', 'VCBNeo', 'Ngân hàng TNHH MTV Ngoại thương Công nghệ số'),
  VietQrBank('970427', 'VietABank', 'Ngân hàng TMCP Việt Á'),
  VietQrBank('970433', 'VietBank', 'Ngân hàng TMCP Việt Nam Thương Tín'),
  VietQrBank('970457', 'Woori', 'Ngân hàng TNHH MTV Woori Việt Nam'),
];
