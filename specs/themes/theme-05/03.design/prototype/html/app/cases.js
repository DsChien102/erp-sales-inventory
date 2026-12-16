// Danh sách ca dùng chung: main.js, viewer.js, tools/capture.mjs.
// Mỗi màn thuộc một nhóm (đợt): compose (đợt 1); checkout, orders, returns làm ở đợt 2–4.
// Mỗi state: [mã, nhãn ngắn, điều cần nhìn]. Mỗi ca vẽ ở cả hai khổ (iPhone 390, Web 1280).
export const GROUPS = [
  { id: 'compose', title: 'Lập đơn (đợt 1)' },
  { id: 'checkout', title: 'Thanh toán & kết quả (đợt 2)' },
  { id: 'orders', title: 'Tra cứu đơn (đợt 3)' },
  { id: 'returns', title: 'Đổi / trả (đợt 4)' },
  // HĐĐT trên đơn: chuyển từ prototype Theme 8 (HD-07…13) ngày 2026-12-03 để thiết kế cùng màn Chi tiết đơn (SG-09). Nền = SG-09 đơn o1.
  { id: 'einvoice', title: 'Hóa đơn điện tử trên đơn (từ Theme 8)', }, // web HĐĐT (HD-07…13) chốt Impeccable Live 2026-12-03 — einvoice-web.js; iPhone y Flutter
];

export const SCREENS = [
  {
    id: 'drafts', group: 'compose', code: 'SG-01', title: 'Đơn nháp', route: '/sales/drafts', states: [
      ['loaded', 'Đơn của tôi', 'Route ngoài khung (ShellRoute riêng của Sales): không thanh bên / thanh dưới. App bar "Đơn nháp" + nút ← 48. Ô tìm "Tìm theo khách hàng, SĐT, ghi chú", tab gạch chân "Đơn của tôi" | "Tất cả đơn nháp" (tab trong lề 16). Thẻ viền **borderDefault** (nhạt hơn thẻ khác viền borderStrong): tên khách H4, SĐT bodySmall; ghi chú bodySmall chữ đen 1 dòng; "3 mặt hàng · 437.000đ" w600 | mốc giờ w400 ("10:24" / "Hôm qua" / "18/11" — không năm). Khách không SĐT → "Không có số điện thoại". Badge vàng nhỏ "Cần kiểm tra" chỉ hiện ở nháp cần kiểm tra. **Không có nút xoá** trên thẻ (phải vuốt trái). FAB xanh "+" — web bị đẩy vào trong 280 theo cột 720. **iPhone (chốt Impeccable Live 2026-12-04, drafts.js `.t5dm-*`):** bỏ khung thẻ — tiêu đề lớn "Đơn nháp" + "n đơn nháp", ô tìm nền xám, thanh phân đoạn iOS thay tab gạch chân; hàng phẳng: tên | tổng tiền đậm, SĐT · N mặt hàng | mốc giờ, dòng ghi chú (chấm vàng "Cần kiểm tra" đứng đầu); vuốt trái lộ "Xóa" đỏ cao cả hàng. **Web (chốt Impeccable Live 2026-12-01, drafts-web.js):** bảng đủ ngang trong một thẻ — đầu trang ← + "Đơn nháp" 28 + "n đơn nháp", nút "Tạo đơn mới" thay FAB; tab có số; cột Khách hàng · Ghi chú · Mặt hàng · Tổng tiền · Cập nhật; nút xoá thùng rác hiện khi rê chuột vào dòng; chân "Hiển thị n / tổng đơn nháp".'],
      ['all', 'Tất cả đơn nháp', 'Tab 2: dòng SĐT thêm " · Tạo bởi: Phạm Thu Hà". Người tạo có tên dạng SĐT ("0909123456") bị ẩn → nháp Khách lẻ cuối không biết ai tạo.'],
      ['search', 'Đang tìm', '"hùng" → nút × trong ô; không có dòng số kết quả.'],
      ['loading', 'Đang tải', '8 khung thẻ (vạch 160 / 72, 90 + 72, 120, 120 / 40) viền borderDefault; ô tìm và tab vẫn hiện.'],
      ['empty', 'Chưa có nháp', 'Hộp trắng viền nhạt cao theo nội dung (không giữa màn): icon (i), "Chưa có đơn nháp", "Các đơn được lưu nháp sẽ xuất hiện tại đây.", nút chữ "Tải lại" **luôn mờ** (onRetry không được truyền). FAB vẫn là lối tạo đơn duy nhất. **iPhone (soát 2026-12-04):** bỏ nút "Tải lại" luôn mờ.'],
      ['no-result', 'Tìm không ra', '"Không tìm thấy đơn nháp" + "Không có đơn nháp phù hợp với \'xyz\'." (ngoặc đơn thẳng) + "Xóa tìm kiếm" xanh.'],
      ['error', 'Lỗi tải', 'Icon × đỏ trên nền đỏ nhạt, tiêu đề đỏ "Không thể tải đơn nháp", mô tả "Không thể tải danh sách đơn nháp" (lặp ý tiêu đề), "Thử lại" chữ đỏ. Ô tìm + tab vẫn hiện.'],
      ['blocked', 'Không có quyền', 'Khoá giữa vùng tab (không hộp viền): "Không thể mở đơn nháp" + "Anh/chị không có quyền truy cập khu vực bán hàng." (xưng "Anh/chị", các màn khác "Bạn"). FAB "+" vẫn hiện. **iPhone (soát 2026-12-04):** tông cảnh báo (ổ khoá + tiêu đề vàng) như các ca không có quyền khác.'],
      ['swipe', 'Vuốt để xoá', 'Thẻ đầu trượt trái 100: khe 8 + nút đỏ "Xóa" cao bằng thẻ. Đây là lối xoá duy nhất; web không có cử chỉ vuốt bằng chuột rõ ràng.'],
      ['more', 'Đang tải thêm', 'Cuộn tới cuối: vòng xoay Material 36 dưới thẻ cuối (iOS là vòng Cupertino).'],
      ['more-error', 'Lỗi tải thêm', 'TextButton icon ↻ 16 + "Không thể tải thêm đơn nháp · Thử lại" chữ 13 xanh, không phải VButton.'],
      ['toast-deleted', 'Vừa xoá', 'Toast nổi trên nút "+" (SnackBar đặt trên FAB). Toast xanh "Đơn nháp của Trần Thị Mai đã được xóa." (tiêu đề "Đã xóa đơn nháp" không hiện). **Rà luồng 2026-12-06 (người dùng chốt):** danh sách bỏ hẳn đơn của Trần Thị Mai, tab đếm giảm 1 (web) / còn 3 đơn (iPhone).'],
      ['toast-delete-failed', 'Xoá lỗi', 'Toast đỏ "Đơn nháp đã thay đổi. Vui lòng tải lại danh sách." — danh sách tự tải lại.'],
    ],
  },
  {
    id: 'draft-sheet', group: 'compose', code: 'SG-01', title: 'Xóa đơn nháp?', route: '/sales/drafts', states: [
      ['discard', 'Xác nhận xoá', 'showVBottomSheet không tiêu đề (web: sheet đáy 640). "Xóa đơn nháp?" H3 đỏ; câu xám; "Xóa" **nút viền đỏ** cao 52 (không nền đỏ) ở trên, "Quay lại" viền xám dưới — việc nguy hiểm đứng đầu, hai nút cùng kiểu. **Web (chốt Impeccable Live 2026-12-01, drafts-web.js):** hộp 480 giữa màn trên bảng — tiêu đề đen, câu "Đơn nháp này sẽ bị xóa và không thể khôi phục.", khung tóm tắt (khách | tổng tiền, SĐT | mặt hàng · mốc giờ), chân phải "Quay lại" | "Xóa" nền đỏ.'],
    ],
  },
  {
    id: 'compose', group: 'compose', code: 'SG-02', title: 'Soạn đơn', route: '/sales/compose', states: [
      ['new', 'Đơn mới', 'App bar "Tạo đơn hàng" (kể cả khi mở lại nháp), leading là ô 40 ‹ (không phải nút ← 48), bên phải "Đơn nháp (3)" chữ xanh. Hàng khách: "Khách lẻ" / "Không bắt buộc thông tin" + "Chọn KH" | "Tạo KH". Ô tìm + nút quét (ô 44 viền nhạt bo 12). Vùng giữa: hộp viền "Chưa có sản phẩm trong đơn" kéo hết chỗ. Thẻ "Ghi chú đơn hàng" / "Chưa có ghi chú" ghim dưới. Thanh dưới: "Khách phải trả 0đ", "Lưu nháp" (viền xanh) | "Thanh toán" cùng mờ. Web: cột 720. **Web (chốt Impeccable Live 2026-12-01, compose-web.js):** hai cột — trái: ô tìm (bỏ nút quét camera, máy quét USB gõ vào ô), bảng dòng hàng (Sản phẩm · Đơn giá · Số lượng · Thành tiền · Chiết khấu / Xóa hiện sẵn; giá niêm yết gạch ngang thay dải "%"); phải 380: khách hàng, ghi chú, tóm tắt gộp "Khách phải trả" + "Thanh toán" lớn / "Lưu nháp"; "Đơn nháp (N)" là nút viền ở đầu trang. **iPhone (chốt Impeccable Live 2026-12-04, compose.js `.t5cm-*`):** nối tiếp SG-01 — hàng ‹ + "Đơn nháp (N)", tiêu đề lớn; dải trắng: hàng khách (ô tròn icon người, "Chọn KH" | "Tạo KH"), ô tìm nền xám + nút quét nền xanh nhạt; giữa trống chỉ icon + lời nhắc (không hộp viền), có hàng là dòng phẳng + khối tóm tắt phẳng; hàng "Ghi chú đơn hàng" › ghim dưới; thanh đáy tổng 22 đậm + "Lưu nháp" | "Thanh toán" rộng hơn, cao 48. **Rà luồng 2026-12-06 (người dùng chốt):** câu rỗng "Tìm theo tên, SKU hoặc quét barcode bằng máy quét." (bỏ ca toast quét mã).'],
      ['count-loading', 'Đang đếm nháp', 'Nút "Đơn nháp (N)" thành khung xám 100 × 36.'],
      ['filled', 'Có hàng', 'Khách "Nguyễn Văn Hùng" / SĐT + "Đổi KH" | "Tạo KH". Một thẻ chứa 3 dòng, gạch giữa: ảnh 40 xám, tên w600 1 dòng, dưới là "125.000đ/Hộp" và ô số lượng − [2] + (ô chạm 34, ô số 30 × 20) cùng hàng. Dòng pate có **dải chéo xanh "%" ở góc** (giá 16.000 < niêm yết 18.000) nhưng không ghi giá niêm yết hay số giảm. "Chỉ còn 2 Chai" vàng 11 px. Thẻ "Tóm tắt thanh toán": nhãn "Tổng tiền hàng (3 sản phẩm)" bằng **chữ mono** (3 = số dòng, không phải 9 món), "Giảm giá -12.000đ" đỏ, "Thành tiền" nền xanh nhạt. Thanh dưới lặp số "Khách phải trả 441.000đ" = Thành tiền.'],
      ['walk-in', 'Khách lẻ có hàng', 'Một dòng, "Chọn KH" (khách lẻ) thay "Đổi KH". Nút chính sáng.'],
      ['stock', 'Cảnh báo tồn', '"Hết hàng" và "Chỉ còn 1 Chai" chữ đỏ, "Chỉ còn 2 Chai" vàng; dòng có cảnh báo cao hơn (76 vs 70). Hết hàng vẫn để số lượng 1 và không chặn ở màn này. **Rà luồng 2026-12-06 (người dùng chốt):** dòng thứ ba là Frontline Plus · Tuýp "Chỉ còn 2" (trước: lặp Dầu tắm hai lần).'],
      ['many', 'Nhiều dòng', '6 dòng: danh sách + thẻ tóm tắt cuộn trong vùng giữa; thẻ ghi chú và thanh dưới đứng yên → iPhone còn ~3 dòng nhìn thấy.'],
      ['org-refreshing', 'Đổi khách · làm mới giá', 'Khách tổ chức không MST: banner vàng "Khách tổ chức chưa có mã số thuế" + câu vàng bodySmall "Đã đổi khách — đang làm mới giá" (không phải banner). Thanh dưới: số tiền thành khung 96 × 18, "Thanh toán" vòng xoay, "Lưu nháp" mờ. Khách không SĐT → "Chưa có số điện thoại". **iPhone (chốt Live 2026-12-04):** banner thay bằng một câu gọn dưới hàng khách — icon ⚠ + "Chưa có mã số thuế" vàng đậm · "Vẫn bán được, chưa thể phát hành hóa đơn điện tử." xám 12 (rút gọn chữ đặc tả).'],
      ['swipe', 'Vuốt dòng', 'Dòng 2 trượt trái 116: ô "Chiết khấu" (nền xanh nhạt, icon nhãn) | "Xóa" (nền đỏ nhạt, icon thùng rác) — **chỉ icon, không chữ**. Đây là lối vào duy nhất của SG-05 (điều chỉnh giá); chạm tên / giá mở SG-03 đổi đơn vị.'],
      ['note-filled', 'Có ghi chú', 'Thẻ ghi chú thu gọn hiện nội dung "Giao trước 16:00, gọi trước khi tới" ở dòng mô tả.'],
      ['note-open', 'Mở ghi chú', 'Chạm đầu thẻ: chevron xoay, mô tả ẩn, gạch + ô 3 dòng có bộ đếm "34/500". Thẻ bung ngay trên thanh dưới, chiếm chỗ danh sách.'],
      ['search-results', 'Gợi ý sản phẩm', 'Focus ô tìm (rỗng) là mở gợi ý mặc định: menu nổi viền borderStrong bo 12 bóng e1, **rộng cả hàng** (lấn dưới nút quét), tối đa 4 thẻ cao ~108, cuộn trong 350. Thẻ: ảnh 48, tên w700, "Amoxinject · Hộp", "125.000đ" … "Hộp" · **"42"** (tồn chỉ là con số, không nhãn); đơn vị cơ sở lặp 2 lần. Sản phẩm nhiều đơn vị chỉ hiện giá đơn vị cơ sở.'],
      ['search-loading', 'Đang tìm', 'Lần tìm đầu: chỉ vòng 18 trong ô thay nút ×, chưa mở menu.'],
      ['search-empty', 'Không có sản phẩm', 'Menu: kính lúp, "Không tìm thấy sản phẩm", "Thử tên, SKU hoặc barcode khác." (đệm dọc 40). **iPhone (soát 2026-12-04):** danh sách bên dưới mờ khi menu tìm mở.'],
      ['search-error', 'Lỗi tìm', 'Menu: icon cảnh báo đỏ, "Không thể tìm sản phẩm", mô tả là **chuỗi thô của exception** ("SalesExternalOperationException: …"), "↻ Thử lại" chữ xanh (không theo tone đỏ). **iPhone (soát 2026-12-04):** mô tả thân thiện "Không tải được danh sách sản phẩm. Vui lòng thử lại." (bỏ chuỗi exception).'],
      ['loading', 'Đang mở nháp', 'Nút ← 48 thường (không phải ô 40 như lúc soạn), vòng Material giữa màn, không thanh dưới. **iPhone (soát 2026-12-04):** giữ hàng ‹ + tiêu đề lớn "Tạo đơn hàng" như mọi ca.'],
      ['toast-saved', 'Đã lưu nháp', 'Toast xanh "Đã lưu đơn nháp." nổi trên thanh dưới; màn chuyển ngay sang **đơn mới trống** (lưu nháp không ở lại đơn vừa lưu).'],
      ['toast-stock', 'Vượt tồn', 'Toast vàng "Số lượng vượt quá tồn khả dụng" — không nói tồn còn bao nhiêu.'],
      ['toast-blocked', 'Chưa thể thanh toán', 'Toast vàng chỉ hiện lý do "Sản phẩm đã ngừng bán. Vui lòng quay lại đơn." (tiêu đề "Chưa thể thanh toán" không hiện); không chỉ dòng nào.'],
      ['toast-price', 'Đã áp giá', 'Sau SG-05 có "Lưu làm giá riêng": toast "Đã lưu và áp dụng giá riêng".'],
      ['toast-draft-gone', 'Nháp không còn', 'Lưu nháp khi nháp đã bị xoá nơi khác: toast vàng "Đơn nháp này đã bị xoá hoặc thay đổi ở nơi khác. Đã chuyển sang đơn mới." và màn thành đơn trống — hàng đang soạn mất.'],
    ],
  },
  {
    id: 'compose-sheet', group: 'compose', code: 'SG-02', title: 'Sheet của soạn đơn', route: '/sales/compose', states: [
      ['leave', 'Rời màn khi chưa lưu', 'Bấm ‹ khi có hàng chưa lưu: "Đơn có thay đổi chưa lưu" H4 + 3 thẻ (icon 22, tiêu đề w600, phụ, ›): "Tiếp tục soạn đơn", "Lưu nháp và đóng", "Bỏ thay đổi và đóng" (thẻ nền đỏ nhạt chữ đỏ). Không có nút đóng / huỷ riêng. Web: sheet đáy 640. **iPhone (chốt Impeccable Live 2026-12-04, `.t5lv-*`):** tiêu đề 18 đậm; một nhóm kẻ mảnh "Lưu nháp và đóng" (xanh, đứng đầu) | "Tiếp tục soạn đơn", nhóm riêng bên dưới "Bỏ thay đổi và đóng" đỏ; ô icon 32, không ›. **Web (chốt Impeccable Live 2026-12-01, compose-web.js webLeaveDialog):** hộp 460 giữa màn có nút ×; "Lưu nháp và đóng" đứng đầu (icon nền xanh nhạt), "Tiếp tục soạn đơn", vạch kẻ, "Bỏ thay đổi và đóng" chữ đỏ.'],
      ['qty-keypad', 'Nhập số lượng', 'Chạm ô số: bàn phím số tự vẽ (không phải VBottomSheet): tay kéo **48 × 4 màu nhạt** (sheet khác 36 × 4), "Nhập số lượng" H3 w600, "Đơn vị: Lon", ô số chữ 28 giữa, lưới 3 × 4 phím 52 (phím trái dưới trống), "Hủy" | "Lưu" cao 52. Không ghi tồn tối đa. **Web (bỏ qua Live 2026-12-01):** không có bàn phím số — ô số lượng trong bảng là ô nhập gõ thẳng (Enter / rời ô để lưu); ca này trên web vẽ ô số dòng pate đang gõ.'],
    ],
  },
  {
    id: 'unit', group: 'compose', code: 'SG-03', title: 'Chọn đơn vị bán', route: '/sales/compose', states: [
      ['default', 'Mặc định', 'Sheet cao cố định **1/3 màn** (iPhone 281, web 267) dù có 3 đơn vị → chỉ thấy ~1,5 thẻ, phải cuộn. "Chọn đơn vị bán" H4; **không ghi tên sản phẩm**. Thẻ chọn nền xanh nhạt viền xanh, ô icon 36 nền xanh đậm hơn; "18.000đ · Tồn 120" (tồn theo đơn vị đó). Radio bên phải. "Hủy" | "Xác nhận" (2 bước, chạm thẻ chưa chọn ngay). **Web (chốt Impeccable Live 2026-12-01, compose-web.js webUnitDialog):** hộp 440 giữa màn, cao theo nội dung; tiêu đề + tên sản phẩm + ×; dòng radio · tên + "Tồn N" · giá bên phải; chân "Hủy" | "Xác nhận".'],
      ['other', 'Chọn đơn vị khác', '"Lốc 6 lon" được chọn: thẻ đầu về trắng viền borderStrong.'],
    ],
  },
  {
    id: 'customer', group: 'compose', code: 'SG-04', title: 'Chọn khách hàng', route: '/sales/compose', states: [
      ['loaded', 'Danh sách', 'Sheet cao 72% màn. "Chọn khách hàng" H4; ô tìm "Tìm tên, SĐT hoặc mã KH"; thẻ "Khách lẻ / Không phát sinh công nợ" đang chọn (nền xanh nhạt) **đứng riêng, không cuộn**. "6 khách hàng". Thẻ: icon người 22 không nền, tên w700, "SĐT · Khách hàng · MST …" (vai trò "Khách hàng" lặp ở gần mọi thẻ; NCC thuần không SĐT → "—"). Khách ngừng hoạt động: cả thẻ mờ chữ xám "· Không hoạt động". Chạm thẻ là chọn + đóng ngay (radio chỉ để nhìn). "Tạo nhanh khách hàng" viền ở đáy. **Web (chốt Impeccable Live 2026-12-01, sheets-web.js webCustomerDialog):** hộp 560 giữa màn + ×; Khách lẻ đầu danh sách (✓), vạch, số đếm, khách 1 dòng phụ; chân "Bấm một khách để chọn" | "Tạo nhanh khách hàng". **iPhone (chốt Impeccable Live 2026-12-04, sheets.js `.t5cp-*`):** tiêu đề 18 đậm + nút chữ xanh "+ Tạo nhanh" bên phải (thay nút đáy); ô tìm nền xám; "Khách lẻ" nhóm riêng bo 12; "n khách hàng"; nhóm hàng phẳng có ô tròn chữ cái đầu (VH, AP…), đang chọn nền xanh nhạt + ✓ (thay radio), ngừng hoạt động mờ.'],
      ['selected', 'Đơn đang có khách', 'Đơn đang là "Nguyễn Văn Hùng": thẻ đó xanh, "Khách lẻ" về trắng.'],
      ['search', 'Đang tìm', '"an" → "2 kết quả · “an”" (ngoặc kép cong).'],
      ['loading', 'Đang tải', 'Vạch 120 × 20 + 5 khối 72.'],
      ['empty', 'Chưa có khách', 'Icon nhóm người, "Chưa có khách hàng", "Tiếp tục với Khách lẻ hoặc tạo nhanh." (nút tạo chỉ ở đáy).'],
      ['no-result', 'Không tìm thấy', '"Không tìm thấy khách hàng" + "Không có kết quả cho “xyz”."'],
      ['error', 'Lỗi', 'Icon cảnh báo đỏ, "Không thể tải khách hàng" (khi tìm: "Không thể tìm kiếm") + "Kiểm tra kết nối và thử lại." — **không có nút Thử lại**. **Rà luồng 2026-12-06 (người dùng chốt):** thêm nút "Thử lại" dưới câu lỗi (cả 2 khổ).'],
    ],
  },
  {
    id: 'quick-create', group: 'compose', code: 'SG-04', title: 'Tạo nhanh khách hàng', route: '/sales/compose', states: [
      ['empty', 'Mới mở', 'Sheet riêng (showModalBottomSheet + VBottomSheet), không đóng bằng chạm ngoài. Hàng tiêu đề tự vẽ H3 w700 + ×; câu dẫn chữ đen bodySmall; gạch trong lề 16. "Loại khách hàng *" (radio Cá nhân / Tổ chức), "Tên khách hàng *", "Số điện thoại *", "Mã số thuế" + "Không bắt buộc", "Địa chỉ" 3 dòng + "Không bắt buộc". Khe giữa ô 8 (form khác 16). Nút "Tạo & chọn khách hàng" luôn sáng. Web: sheet đáy 640. **Web (chốt Impeccable Live 2026-12-01, sheets-web.js webQuickCreateDialog):** hộp 600 giữa màn; loại khách là nút gạt có icon; SĐT | MST cùng hàng; chân "Hủy" | "Tạo & chọn khách hàng"; "Bỏ thay đổi?" / trùng SĐT là hộp nhỏ 420 chồng lên. **iPhone (chốt Impeccable Live 2026-12-04, sheets.js `.t5qm-*`):** chỉ hiện phần bắt buộc — thanh phân đoạn "Cá nhân | Tổ chức" thay radio, Tên + SĐT, hàng gập viền đứt "+ Mã số thuế, địa chỉ · Không bắt buộc" (ca Tổ chức có dữ liệu → mở sẵn); câu dẫn xám; nút 48 trên đường kẻ đáy.'],
      ['org', 'Tổ chức', 'Chọn "Tổ chức": gợi ý tên đổi "Ví dụ: Công ty Minh Phát"; các ô giữ nguyên — không có "Loại tổ chức" (TH-03 BR-05 bắt buộc), MST vẫn không bắt buộc. **Rà luồng 2026-12-06 (người dùng chốt):** form giữ nguyên — server tự gán loại hình tổ chức mặc định khi tạo nhanh (TH-05 BR-10).'],
      ['invalid', 'Thiếu thông tin', 'Bấm tạo khi trống: viền + chữ đỏ, "Vui lòng nhập tên khách hàng", "Vui lòng nhập số điện thoại".'],
      ['submitting', 'Đang tạo', 'Nút có vòng xoay, mờ.'],
      ['error', 'Lỗi tạo', 'Banner đỏ "Không thể tạo khách hàng" + "Không thể kết nối để tạo khách hàng. Vui lòng thử lại." chèn ngay trên nút (ngoài vùng cuộn).'],
      ['discard', 'Bỏ thay đổi?', 'Đóng khi đã nhập: sheet thứ hai tay kéo **đỏ**, "Bỏ thay đổi chưa lưu?" H4 đỏ; "Bỏ thay đổi" viền đỏ trên, "Tiếp tục nhập" dưới.'],
      ['duplicate', 'Trùng SĐT', '"Có thể khách hàng đã tồn tại" + banner vàng "Trùng số điện thoại" / "0912345678 trùng với Nguyễn Văn Hùng."; "Chọn khách hàng này" (xanh) | "Vẫn tạo mới" (viền). Không có khe dưới nút cuối. **Rà luồng 2026-12-06 (người dùng chốt):** ô SĐT là 0912345678 — đúng số đang trùng với Nguyễn Văn Hùng; SĐT bắt buộc (TH-05 BR-10 sửa theo TH-03 BR-05); loại tổ chức mặc định do server gán.'],
    ],
  },
  {
    id: 'price', group: 'compose', code: 'SG-05', title: 'Điều chỉnh giá', route: '/sales/compose', states: [
      ['default', 'Đơn giá', 'Mở từ ô "Chiết khấu" khi vuốt dòng. "Điều chỉnh giá" H3 w700; thẻ sản phẩm: "Giá riêng áp dụng: 16.000đ/Lon" (**luôn ghi "giá riêng"** kể cả khi chỉ là giá niêm yết) + "Giá niêm yết: 18.000đ/Lon"; **không hiện giá sàn** (TH-05 FR-02 có). "Cách điều chỉnh" + segmented 44 "Đơn giá | Giảm tiền | Giảm %". Ô "16,000" **dấu phẩy** (thẻ trên dấu chấm) + "đ", chạm mở bàn phím số. "Áp dụng cho 1 Lon". Ô tích "Lưu làm giá riêng" + câu mô tả. Không xem trước giá sau giảm. **Web (chốt Impeccable Live 2026-12-01, sheets-web.js webPriceDialog):** hộp 520 giữa màn; tên SP · đv ở đầu; 2 ô tham chiếu giá áp dụng | niêm yết; ô nhập gõ thẳng (không bàn phím số — ca keypad trên web là ô đang gõ); khung xanh "Giá sau điều chỉnh" (mới); chân "Hủy" | "Áp dụng"; xác nhận dưới sàn / ghi đè là hộp nhỏ chồng lên. **iPhone (chốt Impeccable Live 2026-12-04, sheets.js `.t5pa-*`):** hàng sản phẩm gọn (chỉ "Giá niêm yết"), thanh phân đoạn iOS, ô nhập lớn viền xanh số 34 **dấu chấm**, dải xem trước "Giá áp dụng 16.000đ/Lon · −2.000đ so với niêm yết" (thêm mới — trước không xem trước); dưới sàn → dải vàng + "Dưới giá sàn · Giá sàn hiện tại…" thay banner; "Lưu làm giá riêng" thành công tắc; nút 48. **Rà luồng 2026-12-06 (người dùng chốt):** thêm "Giá riêng áp dụng 16.000đ/Lon" + "Giá sàn hiện tại 15.000đ/Lon" (iPhone dưới tên SP; web thành 3 ô tham chiếu); dòng đang dùng giá riêng có câu nhắc "Dòng đang dùng giá riêng — bật Lưu làm giá riêng để đổi giá"; số trong ô nhập dùng dấu chấm "16.000".'],
      ['amount', 'Giảm tiền', '"3,000" đ → giá 15.000 (trừ trên giá niêm yết 18.000, không trên giá đang áp 16.000) — sheet không cho biết.'],
      ['percent', 'Giảm %', '"10" % → 16.200đ; hậu tố "%".'],
      ['below', 'Dưới giá sàn', 'Banner vàng "Dưới giá sàn" + "Giá sàn hiện tại: 15.000đ/Lon" chỉ hiện sau khi nhập dưới sàn; ô tích dính sát banner (không khe).'],
      ['save-private', 'Lưu làm giá riêng', 'Ô tích xanh đã chọn.'],
      ['walk-in', 'Khách lẻ', 'Ô tích mờ + thêm dòng "Chọn khách hàng để lưu giá riêng." dưới câu mô tả (hai câu xám liền nhau). **Rà luồng 2026-12-06 (người dùng chốt):** nền là đơn Khách lẻ (pate giá niêm yết, không có dòng giá riêng); không có câu nhắc giá riêng.'],
      ['keypad', 'Bàn phím tiền', '"Nhập số tiền", "Đơn vị: VND", "16,000" + "đ" xám, phím trái dưới "000".'],
      ['keypad-percent', 'Bàn phím %', '"Nhập phần trăm", "Đơn vị: %", phím trái dưới "." (cho số lẻ, nhưng giá trị bị làm tròn về số nguyên).'],
      ['confirm-below', 'Xác nhận dưới sàn', 'Sheet thứ hai (tone warning nhưng tay kéo vẫn xám): "Xác nhận giá dưới sàn?" + "Giá này cần quyền ghi đè và sẽ được lưu kèm cảnh báo." + "Xác nhận áp dụng" (xanh) | "Quay lại".'],
      ['confirm-overwrite', 'Ghi đè giá riêng', '"Ghi đè giá riêng hiện có?" + "Giá riêng đang áp dụng sẽ được cập nhật ngay." + "Ghi đè và áp dụng".'],
    ],
  },
  {
    id: 'checkout', group: 'checkout', code: 'SG-06', title: 'Thanh toán', route: '/sales/checkout', states: [
      ['cash', 'Tiền mặt', 'Route cấp gốc, ngoài khung. App bar "Thanh toán" + ←. Thân chỉ có **thẻ khách** (icon người 20, tên, SĐT) — **không có danh sách hàng, không có tổng đơn trong thân**; tổng chỉ ở thanh dưới. "Phương thức" + segmented "Tiền mặt | Chuyển khoản | Kết hợp". Thẻ nhập: "Số tiền mặt", ô "441.000" + "đ" (dấu chấm; ô giá SG-05 dấu phẩy), "Có thể nhập số tiền khác.", segmented "0% | 50% | 100%", "Tiền thừa 0đ" (luôn hiện). Thẻ "Công nợ phát sinh 0đ" **nền xanh** + "Không phát sinh công nợ.". Thanh dưới: "Khách phải trả" (chữ đen; SG-02 chữ xám) + "Tiếp tục". Web: cột 720. **Web (chốt Impeccable Live 2026-12-01, checkout-web.js):** hai cột như Soạn đơn web — trái: khách, phương thức (nút gạt có icon), ô tiền gõ thẳng + %, mã giao dịch, tiền thừa, công nợ (+ ngày hẹn); phải 380 "Đơn hàng": dòng hàng thu gọn (mới), tổng, "Khách phải trả" + "Tiếp tục". "Hoàn tất đơn?" là hộp nhỏ; không bàn phím số. **iPhone (chốt Impeccable Live 2026-12-04, checkout.js `.t5co-*`):** hàng khách (ô tròn chữ cái đầu); 3 ô phương thức có icon (đồng xu / QR / ví) thay segmented; ô tiền 48 dấu chấm; hàng % thanh phân đoạn (Khách lẻ: 0% / 50% mờ); khung phiếu thu "Khách phải trả / Khách trả ┄ Tiền thừa / Công nợ phát sinh" (nợ > 0 chữ vàng + ngày hẹn trong khung); thanh đáy chỉ "Tiếp tục" 48. **Rà luồng 2026-12-06 (người dùng chốt):** bỏ hẳn dòng / ô "Tiền thừa" ở cả 2 khổ (không cho trả thừa); bàn phím số hiện "441.000" dấu chấm.'],
      ['walk-in', 'Khách lẻ', 'Thẻ khách "Khách lẻ / Không bắt buộc thông tin". "Tự động bằng tổng đơn." (ô vẫn trông như ô nhập). Hàng % thành 3 nút: "0%", "50%" viền mờ, "100%" **nền xanh** — kiểu khác hẳn segmented của khách có hồ sơ.'],
      ['bank', 'Chuyển khoản', '"Số tiền chuyển khoản" + hàng % + "Mã giao dịch" (gợi ý "Nhập mã giao dịch") + "Không bắt buộc.". Không có số tài khoản / QR để khách chuyển. **Web (chốt Impeccable Live 2026-12-01):** có tiền CK > 0 → khung QR bên phải các ô (QR + số tiền, ngân hàng, số TK, chủ TK, nội dung, nút sao chép). Tính năng MỚI ngoài TH-05 (cần tài khoản nhận tiền + VietQR); QR và số TK là mẫu. **iPhone (chốt Impeccable Live 2026-12-04, `.t5coq-*`):** tiền CK > 0 (Chuyển khoản / Kết hợp) → khung xanh nhạt trên ô Mã giao dịch: QR 104 | "Khách quét mã để chuyển khoản" + số tiền CK + "Vietcombank · MOSAIC RETAIL DEMO"; Số tài khoản / Nội dung có sao chép; nút "Phóng to mã cho khách quét" (màn phóng to chưa vẽ). MỚI ngoài đặc tả.'],
      ['bank-code', 'CK có mã', 'Mã giao dịch "FT26326123456".'],
      ['mixed', 'Kết hợp (đơn < 2 triệu)', 'Đổi từ Tiền mặt sang Kết hợp: giữ số cũ → "Tiền mặt 441.000", "Chuyển khoản 0"; không có hàng %; "Mã giao dịch" ngay dưới ô chuyển khoản (không khe 8 như CK). **iPhone (2026-12-04):** khung QR luôn hiện ở Kết hợp — CK = 0 → khung viền đứt, QR mờ, "Mã QR chuyển khoản" + "Nhập số tiền chuyển khoản để tạo mã cho khách quét."; CK > 0 (ca Kết hợp ≥ 2 triệu) → QR đủ với số tiền CK.'],
      ['mixed-big', 'Kết hợp (đơn ≥ 2 triệu)', 'Vào Kết hợp khi hai ô đang 0: tiền mặt tự điền **2.000.000** (mốc cứng), chuyển khoản phần còn lại 2.850.000.'],
      ['walk-in-bank', 'Khách lẻ · CK', '"Tự động bằng tổng đơn." dưới ô chuyển khoản; mã giao dịch vẫn nhập được.'],
      ['debt', 'Bán nợ · chưa có ngày', 'Chọn 50% → 220.500: "Công nợ phát sinh 220.500đ" **vẫn nền xanh, chữ xanh** (không cảnh báo); ô ngày "Ngày hẹn thanh toán *" / "Chọn ngày hẹn" + "Bắt buộc khi phát sinh công nợ."; "Tiếp tục" mờ mà không nói vì sao.'],
      ['debt-dated', 'Bán nợ · có ngày', 'Ngày "30/11/2026" → "Tiếp tục" sáng.'],
      ['debt-zero', 'Nợ toàn bộ', '0% → ô "0", công nợ = tổng đơn.'],
      ['over', 'Nhập vượt tổng', '**Rà luồng 2026-12-06 (người dùng chốt): không cho thanh toán thừa tiền** — bỏ ca "Có tiền thừa" và dòng "Tiền thừa". Nhập 500.000 cho đơn 441.000 → ô tiền viền đỏ, dưới ô "Số tiền thanh toán không được vượt quá tổng cần trả." (BR-19), "Tiếp tục" mờ.'],
      ['prechecking', 'Đang kiểm tra', 'Mỗi lần đổi tiền / ngày: "Tiếp tục" thành vòng xoay, mờ.'],
      ['precheck-error', 'Lỗi kiểm tra', 'Rà luồng 2026-12-06 (đặc tả D-04): banner đỏ "Không kiểm tra được thanh toán" + "Kiểm tra kết nối rồi thử lại." + nút "Thử lại" đầu thân; "Tiếp tục" mờ.'],
      ['finalizing', 'Đang hoàn tất', 'Rà luồng 2026-12-06 (D-06): đã bấm "Hoàn tất đơn" — khoá toàn màn (thân mờ, không bấm được, ← tắt), nút "Đang hoàn tất..." xoay.'],
      ['recovering', 'Đang tra kết quả', 'Rà luồng 2026-12-06 (D-07, BR-27): mất kết nối khi hoàn tất → giữa màn vòng xoay "Đang kiểm tra kết quả…" + "Mất kết nối khi hoàn tất đơn. Hệ thống đang tra lại kết quả — không thanh toán lại."; ← tắt, không nút.'],
      ['unknown', 'Chưa xác định', 'Rà luồng 2026-12-06 (D-08): hết lượt tra → cảnh báo vàng "Chưa xác định được kết quả" + "Chưa biết đơn đã hoàn tất hay chưa. Kiểm tra lại trước khi thu tiền lần nữa." + "Kiểm tra lại" (không có nút thanh toán lại).'],
      ['blocked-finalize', 'Bị chặn khi hoàn tất', 'Rà luồng 2026-12-06 (D-09): server chặn lúc hoàn tất → đỏ "Đơn bị chặn khi hoàn tất" + lý do (sản phẩm ngừng bán) + "Đơn chưa được tạo và chưa thu tiền." + "Quay lại đơn".'],
      ['toast-blocked', 'Bị chặn', 'Toast đỏ chỉ hiện lý do "Sản phẩm đã ngừng bán. Vui lòng quay lại đơn." (tiêu đề "Chưa đủ điều kiện thanh toán" không hiện). Nhiều lý do thì nối bằng xuống dòng.'],
      ['toast-failure', 'Hoàn tất lỗi', 'Toast đỏ "Không thể hoàn tất đơn." — chạm vào toast mới kiểm lại (không có nút), tiêu đề "Chưa hoàn tất được đơn" không hiện.'],
      ['toast-conflict', 'Xung đột', 'Toast đỏ "Vui lòng tải lại đơn." — chạm toast quay về soạn đơn.'],
      ['invalid', 'Mở thẳng liên kết', 'Câu dài canh trái sát app bar (không icon, không khe trên) + "Quay lại tạo đơn" xanh đầy ngang. Không có thanh dưới. **iPhone (soát 2026-12-04):** VEmptyState giữa màn: icon liên kết, "Không mở được thanh toán", nút "Quay lại tạo đơn".'],
    ],
  },
  {
    id: 'checkout-sheet', group: 'checkout', code: 'SG-06', title: 'Hoàn tất đơn? / bàn phím', route: '/sales/checkout', states: [
      ['finalize', 'Hoàn tất đơn?', 'Bấm "Tiếp tục": sheet không tiêu đề, "Hoàn tất đơn?" H4 + câu dài bodySmall; **không nhắc lại số tiền, phương thức hay công nợ** cần kiểm. "Hoàn tất đơn" xanh | "Quay lại". Nút chính trên màn ghi "Tiếp tục" nhưng thật ra là bước xác nhận cuối. **iPhone (chốt Impeccable Live 2026-12-04, `finalizeSheetMobile` `.t5fn-*`):** tiêu đề 20 w700, giữ nguyên câu, hai nút 48 cạnh nhau "Quay lại" | "Hoàn tất đơn" (1 : 1.6); vẫn không nhắc lại số tiền.'],
      ['finalize-debt', 'Hoàn tất · bán nợ', 'Đơn có công nợ 220.500 và hẹn 30/11: sheet y hệt ca trên.'],
      ['keypad', 'Bàn phím tiền mặt', '"Nhập số tiền mặt", "Đơn vị: VND", "441,000" (dấu phẩy, ô ngoài dấu chấm) + "đ", phím "000".'],
    ],
  },
  {
    id: 'result', group: 'checkout', code: 'SG-07', title: 'Kết quả bán hàng', route: '/sales/result/o1', states: [
      ['paid', 'Đã thanh toán đủ', 'Route cấp gốc, ngoài khung; app bar "Kết quả bán hàng" **không có ←**. Thẻ đầu: ✓ xanh 22, "Đã hoàn tất đơn", "Đơn DH-000130", "22/11/2026 · 10:32 · Tiền mặt", "Xem chi tiết đơn" chữ xanh. Thẻ khách ô người 40. "Tóm tắt thanh toán": "Tổng đơn" nền xanh; "Đã thanh toán" nền trắng (tone neutral, trông như dòng thường) — **không có danh sách hàng**. "Chứng từ & hóa đơn": "Phiếu bán hàng" + dòng HĐĐT "Chưa phát hành" (các trạng thái / sheet HĐĐT: prototype Theme 8 đợt 2). Thanh dưới "Về trang chủ" (viền xanh) | "Tạo đơn mới". **Web (chốt Impeccable Live 2026-12-01, result-web.js):** một phiếu 600 giữa trang — đầu xanh nhạt ✓ + số đơn; khách + "Xem chi tiết đơn"; dòng hàng (mới) + tổng; "Chứng từ & hóa đơn" với 3 nút Xem phiếu / In phiếu / Chia sẻ phiếu hiện sẵn (không còn sheet); chân "Về trang chủ" | "Tạo đơn mới". Banner lỗi phiếu sửa "Đơn văn" → "Đơn hàng". **iPhone (chốt Impeccable Live 2026-12-04, result.js `.t5rs-*`):** dải xanh ✓ "Đã hoàn tất đơn" + "DH-000130 · 22/11/2026 · 10:32" + nút "Chi tiết"; khung phiếu (khách ô tròn chữ cái ┄ Tổng đơn, từng phương thức > 0, Đã thanh toán, [Tiền thừa], [Còn phải thu vàng], [Hẹn thanh toán]); "Chứng từ & hóa đơn" + "Xem phiếu"; 2 ô "In phiếu" | "Gửi phiếu" bấm thẳng (không qua sheet); hàng HĐĐT; đáy 48 tỉ lệ 1 : 1.6. Sửa luôn: đồng bộ → "Đang đồng bộ" thay UUID; lỗi chính tả "Đơn văn" → "Đơn hàng". **Rà luồng 2026-12-06 (người dùng chốt):** bỏ dòng "Tiền thừa" (không cho trả thừa).'],
      ['debt', 'Bán nợ', '"Còn phải thu 220.500đ" chữ vàng nền trong; "Hẹn thanh toán 30/11/2026" (đệm khác các hàng trên). Dòng meta vẫn ghi "Tiền mặt" — không thấy là bán nợ.'],
      ['unpaid', 'Nợ toàn bộ', 'Meta "… · Chưa thanh toán"; "Đã thanh toán 0đ", "Còn phải thu 441.000đ".'],
      ['mixed', 'Kết hợp', 'Meta "Tiền mặt + chuyển khoản"; tóm tắt chỉ có tổng đã trả, không tách mặt / CK.'],
      ['walk-in', 'Khách lẻ', 'Thẻ khách "Khách lẻ" / "Không có số điện thoại" — thẻ không mang thông tin.'],
      ['syncing', 'Đang đồng bộ', 'Chưa có đơn: "Đơn 5b1f0c2e-8a4d-…" (**hiện UUID** thay số đơn), meta "Đang đồng bộ · Tiền mặt".'],
      ['partial', 'Đồng bộ một phần', 'Banner vàng chỉ có tiêu đề dài "Một số dữ liệu liên quan đang chờ đồng bộ. Đơn hàng vẫn đã hoàn tất." giữa thẻ khách và tóm tắt.'],
      ['receipt-generating', 'Đang tạo phiếu', 'Dòng phiếu: "Đang tạo phiếu bán hàng", không bấm được nhưng trông như bấm được (không mờ, vẫn ›).'],
      ['receipt-error', 'Lỗi tạo phiếu', 'Banner vàng **"Đơn văn đã hoàn tất…"** (lỗi chính tả "văn" → "hàng"); dòng phiếu đổi "Tạo lại phiếu bán hàng" / "Không thể tạo phiếu, hãy thử lại".'],
      ['hd-fallback', 'HĐĐT chưa tải được', 'Thiếu số đơn / phiên bản: thẻ dự phòng "Hóa đơn điện tử" / "Quản lý hóa đơn" + badge vàng "Chưa tải được" (kiểu SalesEntryRow: icon cách 12, tiêu đề w600 — khác dòng HĐĐT thật cách 16, w700).'],
      ['hd-buyer', 'HĐĐT chưa đủ thông tin', 'Khách tổ chức thiếu MST: dòng HĐĐT phụ đề vàng "Chưa đủ thông tin".'],
      ['loading', 'Đang tải', 'Vòng 40 + "Đang tải kết quả bán hàng..." giữa màn; thanh dưới vẫn có "Về trang chủ" | "Tạo đơn mới".'],
      ['failure', 'Lỗi tải', 'Khối đỏ (icon ×), "Không tải được chi tiết kết quả", "Đơn đã được tạo. Thử tải lại và không thanh toán lại.", "Thử tải lại" chữ xanh; thanh dưới nút thứ hai cũng thành **"Thử tải lại" nền đỏ** — 2 nút cùng việc.'],
      ['toast-pdf-error', 'In / chia sẻ lỗi', 'Toast đỏ hiện **chuỗi lỗi thô** ("Exception: …"); tiêu đề "Thao tác PDF thất bại" không hiện. **iPhone (soát 2026-12-04):** toast "Không tạo được phiếu bán hàng. Vui lòng thử lại." (bỏ "Exception:").'],
    ],
  },
  {
    id: 'result-sheet', group: 'checkout', code: 'SG-07', title: 'Sheet Phiếu bán hàng', route: '/sales/result/o1', states: [
      ['actions', 'Xem / in / chia sẻ', 'Sheet **có tiêu đề + gạch** "Phiếu bán hàng" (khác các sheet đợt 1 tự vẽ tiêu đề). 3 thẻ: "Xem phiếu", "In phiếu", "Chia sẻ phiếu" (icon 22, ›). Web: sheet đáy 640. **iPhone (chốt Impeccable Live 2026-12-04, `receiptActionSheet` `.t5ra-*`):** tiêu đề 20 + "PBH-000130 · Đơn DH-000130"; khối nhóm 3 hàng (icon nền xanh nhạt, câu phụ, ›); không nút Đóng (vuốt / chạm nền để đóng). Dùng chung cho sheet "Phiếu đổi/trả" ("DT-000014 · 26/11/2026 · 14:02") và SG-09 "Phiếu bán hàng".'],
    ],
  },
  {
    id: 'receipt', group: 'checkout', code: 'SG-16', title: 'Xem trước phiếu bán hàng', route: '/sales/orders/o1/preview', states: [
      ['paid', 'Đã thanh toán', 'App bar "Phiếu bán hàng" + 2 icon in / chia sẻ (không chữ). PdfPreview: trang A5 có bóng trên nền xám. iPhone: trang 350 → chữ 10,5 pt còn ~8,8 px. Logo "V45" cố định (không phải tên / logo cửa hàng). Tên cửa hàng IN HOA. Dòng pate: giá gốc gạch + giá sau giảm. "Còn phải thu 0đ" và "Công nợ phát sinh từ đơn 0đ" — **cùng một số in hai lần**. Cuối "Cám ơn quý khách!" (chính tả "Cảm ơn"). **Web (chốt Impeccable Live 2026-12-01, result-web.js webReceiptDialog):** không có trang xem trước riêng (chỉ điện thoại); "Xem phiếu" mở hộp 900 trên trang Kết quả — trái phiếu A5, phải số phiếu / đơn / ngày / khách + "In phiếu" / "Chia sẻ phiếu". **iPhone (chốt Impeccable Live 2026-12-04, `.t5rp-*`):** app bar ← "Phiếu bán hàng" + dòng phụ "PBH-000130 · Đơn DH-000130", bỏ 2 icon trơn; trang A5 có bóng trên nền xám; thanh đáy 48 "Chia sẻ" | "In phiếu" (xanh, 1 : 1.6); đang tạo PDF → 2 nút mờ.'],
      ['debt', 'Bán nợ', '"Tiền mặt 220.500đ", "Còn phải thu 220.500đ", "Hạn thu 30/11/2026", "Công nợ phát sinh từ đơn 220.500đ". Không có "Công nợ cũ" / tổng nợ của khách.'],
      ['walk-in', 'Khách lẻ', 'Không dòng khách, không khối công nợ.'],
      ['loading', 'Đang tạo PDF', 'Vòng 40 + "Đang tạo bản xem trước PDF..." bodySmall.'],
      ['invalid', 'Thiếu dữ liệu', 'Chỉ câu "Thiếu dữ liệu phiếu bán hàng hợp lệ để xem trước." giữa màn, không nút quay về (ngoài ←). **iPhone (soát 2026-12-04):** VEmptyState giữa màn: "Không xem trước được phiếu" + "Quay lại".'],
    ],
  },
  // ---------------------------------------------------------------- đợt 3: tra cứu đơn
  {
    id: 'orders', group: 'orders', code: 'SG-08', title: 'Đơn hàng', route: '/orders', states: [
      ['loaded', 'Có dữ liệu', 'Route TRONG StoreShell: web có thanh bên (mục "Đơn hàng" sáng), iPhone có thanh dưới. App bar "Đơn hàng" + phụ đề "128 đơn hàng" (caption 12), không ←. Ô tìm "Tìm đơn hàng, khách hàng, SĐT" + nút lọc 44 (icon tune, **viền borderDefault** nhạt hơn ô tìm borderInput). Chip nhanh "Tất cả" (chọn: tone success) / "Còn phải thu" / "Chưa phát hành HĐĐT" — **không kèm số đếm**. Thẻ: tên H4 w600, "SĐT · Mosaic Retail Demo", tổng mono w600, badge "Hoàn tất" / "Đã hủy"; hàng cuối "DH-000130" | "10:32" — **chỉ giờ, không ngày**; không nhãn thanh toán / HĐĐT. Khách lẻ ghi "Khách Lẻ" (L hoa). Web: chỗ đặt 1040 → cột 720, nhưng gutter nút nổi tính theo cửa sổ 1280 → **FAB "+" lọt vào trong cột**, đè lên thẻ. **Web (chốt Impeccable Live 2026-12-01, orders-web.js):** bảng đủ ngang như Đơn nháp web — đầu trang "Đơn hàng" + số + "Tạo đơn bán hàng"; chip nhanh thành tab có số; ô tìm + "Bộ lọc" (bảng nổi kiểu TH-04); cột Số đơn (+ giờ) · Khách hàng · Tổng tiền · Thanh toán (mới) · Trạng thái — không có cột Thời gian; chân "Hiển thị n / tổng". Sửa "Thu lai" → "Thử lại". **iPhone (chốt Impeccable Live 2026-12-04, orders.js `.t5ol-*`):** tiêu đề lớn "Đơn hàng" + "128 đơn hàng" bên phải; ô tìm xám + nút lọc xám 40; chip (chọn → nền đen); hàng phẳng 2 dòng: tên | tổng đậm, "DH-… · giờ" | nhãn "Chưa thu" / "Còn phải thu" vàng, "Đã hủy" đỏ (tổng gạch) — MỚI; bỏ badge Hoàn tất + tên cửa hàng. Sửa luôn: lỗi ẩn số đơn; "Thu lai" → "Thử lại"; chỉ lọc → "Xóa bộ lọc"; trống bỏ nút trùng FAB. **Rà luồng 2026-12-06 (người dùng chốt):** dòng đơn có ngày: hôm nay chỉ giờ ("DH-000130 · 10:32"), ngày khác "HH:mm dd/MM" ("DH-000128 · 17:40 21/11").'],
      ['outstanding', 'Chip "Còn phải thu"', 'Chip "Còn phải thu" xanh; nút lọc nền xanh nhạt + badge "1" — **chip nhanh được đếm là 1 bộ lọc** dù sheet lọc không có mục này (Đặt lại cũng không gỡ được). Thẻ vẫn không cho biết đơn nào còn nợ bao nhiêu.'],
      ['filtered', 'Đang lọc', 'Áp "Hôm nay" + "Hoàn tất" → badge "2"; không có dòng tóm tắt bộ lọc đang áp, phải mở sheet mới biết.'],
      ['search', 'Đang tìm', '"mai" → nút × trong ô; phụ đề đổi "2 đơn hàng"; không có dòng số kết quả riêng.'],
      ['loading', 'Đang tải', 'Phụ đề "Đang tải…"; 4 khung thẻ (viền borderDefault): vạch đầu bị Expanded kéo gần hết bề ngang (khác hình thẻ thật). Ô tìm, chip vẫn hiện.'],
      ['empty', 'Chưa có đơn', 'Hộp viền nhạt cao theo nội dung: (i) "Chưa có đơn hàng", "Đơn hàng hoàn tất sẽ xuất hiện tại đây.", "Tạo đơn bán hàng" chữ xanh — trùng việc với FAB "+" ngay dưới.'],
      ['no-result', 'Không kết quả (tìm)', 'Kính lúp, "Không tìm thấy đơn hàng", "Không có đơn phù hợp với “xyz” / trong phạm vi hiện tại." (ngoặc kép cong, xuống dòng cứng), "Xóa tìm kiếm".'],
      ['no-result-filter', 'Không kết quả (lọc)', 'Chỉ lọc, không tìm: câu "Không có đơn phù hợp trong phạm vi hiện tại." nhưng nút **vẫn ghi "Xóa tìm kiếm"** (thật ra xoá bộ lọc). Web sửa 2026-12-13: nút \'Xóa bộ lọc\' khi chỉ lọc (T5-F5 Q11).'],
      ['error', 'Lỗi tải', 'Hộp viền nhạt tone danger: icon ⓧ đỏ, "Không thể tải danh sách" đỏ, "Không thể tải danh sách đơn hàng." (lặp ý), "Thử lại" chữ đỏ. Phụ đề "0 đơn hàng" dù chưa biết số đơn.'],
      ['blocked', 'Không có quyền', 'Không phụ đề, không ô tìm, không FAB. Tone warning: ⚠ vàng, "Không có quyền xem đơn hàng" vàng, câu xưng "Tài khoản của bạn", "Quay lại" chữ vàng → về Trang chủ. **iPhone (soát 2026-12-04):** icon ổ khoá (đồng bộ các ca không có quyền).'],
      ['load-more', 'Đang tải thêm', 'Cuộn cuối: VLoading 40 giữa, đệm dọc 8.'],
      ['load-more-error', 'Lỗi tải thêm', 'Thẻ đệm 12: "Không thể tải thêm đơn hàng. Vui lòng thử lại." đỏ + nút nhỏ xanh **"Thu lai"** (thiếu dấu). **iPhone (soát 2026-12-04):** câu lỗi + "Thử lại" căn giữa hai dòng, chừa chỗ nút +.'],
    ],
  },
  {
    id: 'orders-filter', group: 'orders', code: 'SG-08', title: 'Sheet bộ lọc', route: '/orders', states: [
      ['default', 'Mặc định', 'showVBottomSheet mở ở navigator lồng của khung → sheet chỉ phủ vùng nội dung: iPhone nằm TRÊN thanh dưới, web 640 canh giữa vùng 1040 (thanh bên không bị phủ). **Không tiêu đề**, chỉ tay kéo. 5 nhóm (tiêu đề bold): Thời gian, Trạng thái đơn, Thanh toán, Sau bán, Hóa đơn điện tử; chip chọn **tone primary** (chip nhanh ngoài màn tone success). "Đặt lại" (viền) | "Áp dụng" — **sát mép dưới, không đệm đáy**. **iPhone (chốt Impeccable Live 2026-12-04, `filterSheet` `.t5fq-*`, bản gọn):** đầu "Bộ lọc" 17 | "Đặt lại" chữ xanh (chỉ xoá lựa chọn); nhãn nhóm 12 xám; chip 30 chọn → nền đen; đáy nút xanh 44 "Xem <N> đơn hàng" (đếm trước — MỚI).'],
      ['selected', 'Đã chọn', '"Hôm nay", "Hoàn tất", "Còn phải thu", "Có đổi/trả", "Chưa phát hành" chọn. "Thanh toán: Còn phải thu" trùng chip nhanh cùng tên ngoài màn. "Đặt lại" đóng sheet ngay (không chỉ bỏ chọn).'],
    ],
  },
  {
    id: 'detail', group: 'orders', code: 'SG-09', title: 'Chi tiết đơn hàng', route: '/sales/orders/o1', states: [
      ['paid', 'Đã thanh toán', 'Route cấp gốc, ngoài khung (web 1 cột 720, không danh sách–chi tiết). App bar "Chi tiết đơn hàng" + ←. Thẻ đầu: "#DH-000130" H3 mono **w400**, "22/11/2026 10:32" (không "·" như SG-07), badge "Hoàn tất"; tên bold, SĐT; "Tổng đơn" nền xanh. Thẻ "Thanh toán & công nợ": "Đã thanh toán 441.000đ" và "Còn phải thu 0đ" **đều chữ vàng w600** dù đã trả đủ. "Xem công nợ của khách ›" (viền nhạt) hiện vì đơn có khách — **kể cả khi đơn không còn nợ** (TH-05 FR-02: chỉ khi còn nợ). Thanh dưới "Thao tác ⌃" xanh 52. **Web (chốt Impeccable Live 2026-12-01, detail-web.js):** hộp 900 trên bảng Đơn hàng web (trong thanh bên) — trái bảng sản phẩm + chứng từ, phải khách + thanh toán; chân "Đổi/trả hàng" | "Hủy đơn" hiện sẵn (bỏ sheet Thao tác); hủy đơn / xem phiếu là hộp chồng lên. **iPhone (chốt Impeccable Live 2026-12-04, detail.js `.t5dt-*`, bản gọn):** dòng "DH-000130" 20 + nhãn Hoàn tất/Đã hủy + ngày; khung phiếu: khách (ô tròn chữ cái + nút "Công nợ ›" thay dòng "Xem công nợ của khách") ┄ Tổng đơn / Đã thanh toán / Còn phải thu (> 0 vàng) + link "Chi tiết thanh toán & công nợ ›"; "Sản phẩm · N mặt hàng" hàng phẳng (bỏ ô icon đơn vị); "Chứng từ & hóa đơn" một khối (phiếu đổi/trả icon phiếu, không trùng Lịch sử); tab đổi/trả = thanh phân đoạn; đáy "Thao tác" 44.'],
      ['paid-end', 'Cuộn cuối', '"Sản phẩm": thẻ nhóm, hàng cao 64 — icon theo đơn vị: Hộp → hộp, **Lon → nhãn (khớp chuỗi "lo")**, Chai → nhãn; pate "6 Lon × ~~18.000đ~~ 16.000đ". "Chứng từ & hóa đơn": Phiếu bán hàng, HĐĐT "Chưa phát hành" (các trạng thái: prototype Theme 8 đợt 2), "Lịch sử — Thanh toán, chứng từ và nghiệp vụ sau bán" (TH-05 ghi "Xem thanh toán và các hoạt động của đơn").'],
      ['unpaid', 'Bán nợ toàn bộ', '"Đã thanh toán 0đ" / "Còn phải thu 441.000đ" — cùng màu vàng như đơn đã trả đủ, không phân biệt.'],
      ['walk-in', 'Khách lẻ', '"Khách lẻ" / "Không có số điện thoại"; không có dòng "Xem công nợ của khách".'],
      ['returned-after', 'Có đổi/trả · Sau đổi/trả', 'Có phiếu đổi/trả → VTabs "Đơn gốc" | "Sau đổi/trả" ghim trên đầu (ngoài vùng cuộn), **mặc định chọn "Sau đổi/trả"**. Tổng 346.000đ, 2 dòng còn giữ; "Đã thanh toán 346.000đ". **Rà luồng 2026-12-06 (người dùng chốt):** dòng "Phiếu đổi/trả" ghi "2 phiếu · Mới nhất 26/11" (khớp SG-09d: DT-000014 + DT-000012); tab Sau đổi/trả: Amoxicillin 1 + Pate 6 + Frontline 1 = 369.000đ, đã thu 369.000đ.'],
      ['returned-original', 'Có đổi/trả · Đơn gốc', 'Tab "Đơn gốc": 3 dòng, tổng 441.000đ, "Đã thanh toán 441.000đ".'],
      ['returned-end', 'Có đổi/trả · cuối', 'Thêm "Phiếu đổi/trả — 1 phiếu · Mới nhất 24/11/2026 09:15" — **cùng icon history với "Lịch sử"** ngay dưới.'],
      ['cancelled', 'Đã hủy', 'Badge "Đã hủy" đỏ; thẻ "Lý do hủy" (lý do w600, "Phạm Thu Hà · 21/11/2026 15:40"); thẻ thanh toán **mờ 0.4** (vẫn ›); không có thanh "Thao tác". **Rà luồng 2026-12-06 (người dùng chốt):** đơn huỷ DH-000126 khớp dòng danh sách: Đại lý Minh Tâm, 6.840.000đ (24 Amoxicillin + 24 Dầu tắm + 104 Pate); "Còn phải thu 0đ" cả 2 khổ.'],
      ['cancelled-end', 'Đã hủy · cuối', 'Khối chứng từ chỉ còn "Lịch sử" (ẩn phiếu bán hàng và HĐĐT).'],
      ['cancelled-no-reason', 'Hủy không ghi lý do', 'Huỷ mà để trống ô lý do → **thẻ "Lý do hủy" biến mất hẳn** (mất luôn người huỷ và thời điểm huỷ).'],
      ['cancel-reason-pending', 'Lý do hủy đang đồng bộ', '"Lý do hủy" / "Đang cập nhật kết quả hủy đơn..." xám.'],
      ['sections-loading', 'Khối đang tải', 'Thanh toán: vòng Material 20 + "Đang tải thanh toán & công nợ…" (khe 12); Lịch sử: "Đang tải lịch sử…" (khe 16, viền nhạt) — hai thẻ khác khe, khác viền. "Thao tác" mờ.'],
      ['sections-error', 'Khối lỗi', 'Thanh toán: "Không tải được thanh toán & công nợ." + "Thử lại" (khe 4); Lịch sử: "Không tải được lịch sử." + "Thử lại" (khe 8).'],
      ['payment-pending', 'Thanh toán đang đồng bộ', '"Thanh toán đang đồng bộ. Thử lại sau." + "Thử lại".'],
      ['payment-blocked', 'Không quyền xem thanh toán', '"Bạn không có quyền xem thanh toán của đơn này." (không nút).'],
      ['loading', 'Đang tải', 'CircularProgressIndicator 36 giữa màn; không thanh dưới.'],
      ['blocked', 'Không có quyền', 'VEmptyState warning: ⚠ vàng, "Không có quyền xem đơn hàng", "Quay lại" **nền vàng** (nút primary nhận tone warning). **iPhone (soát 2026-12-04):** icon ổ khoá.'],
      ['not-found', 'Không tìm thấy', '(i) xám, "Không tìm thấy đơn hàng", "Đơn hàng không tồn tại hoặc đã bị xóa.", "Quay lại" xanh.'],
      ['pending', 'Đang cập nhật', 'Icon (i) nhưng tone warning: "Đơn hàng đang cập nhật" vàng, "Thử lại" nền vàng.'],
      ['error', 'Lỗi tải', 'Tone danger nhưng icon ⚠ (không phải ⓧ như SG-08): "Không thể tải chi tiết đơn hàng" đỏ, "Kiểm tra kết nối và thử lại.", "Thử lại" nền đỏ.'],
      ['toast-actions', 'Thao tác chưa tải', 'Bấm "Thao tác" khi thao tác lỗi: toast vàng "Vui lòng thử lại sau." (tiêu đề "Không thể tải thao tác" không hiện).'],
      ['toast-precheck', 'Không thể tiếp tục', 'Đổi/trả bị chặn: toast vàng "Đơn đang có phiếu đổi/trả chưa hoàn tất.".'],
      ['toast-receipt', 'Lỗi phiếu', 'Toast đỏ "Dịch vụ phiếu tạm thời không khả dụng. Vui lòng thử lại.".'],
    ],
  },
  {
    id: 'detail-sheet', group: 'orders', code: 'SG-09', title: 'Sheet Thao tác / Phiếu', route: '/sales/orders/o1', states: [
      ['actions', 'Thao tác (đã thu tiền)', 'Sheet có tiêu đề "Thao tác" + gạch; web sheet đáy 640. "Đổi/trả hàng" (icon history 22, khe 8). "Hủy đơn" **tắt**: nền xám, chữ xám, phụ đề đổi thành lý do "Đơn đã có thanh toán, vui lòng đổi/trả" (không mờ, không icon khoá). Không có "Thu tiền" (đúng BR-30).'],
      ['actions-unpaid', 'Thao tác (chưa thu)', 'Đơn bán nợ toàn bộ: "Hủy đơn" bật — nền đỏ nhạt, viền đỏ 30%, chữ + icon + › đỏ.'],
      ['receipt', 'Phiếu bán hàng', 'Chạm "Phiếu bán hàng": cùng sheet với SG-07 ("Xem phiếu" / "In phiếu" / "Chia sẻ phiếu").'],
    ],
  },
  {
    id: 'payment-debt', group: 'orders', code: 'SG-09b', title: 'Thanh toán & công nợ', route: '/sales/orders/o1', states: [
      ['paid', 'Đã trả đủ', 'Màn con (đẩy bằng Navigator, URL không đổi). "#DH-000130 · Nguyễn Văn Hùng" **chữ mono** xám. Thẻ "Tình trạng hiện tại" (viền nhạt): "Trạng thái" | "Đã thanh toán" (**giá trị chữ in font mono**), "Tổng đơn" nền xanh, "Đã thanh toán (TM)" nền trắng, "Còn phải thu 0đ" vàng. "Giao dịch": "Thu tiền · Tiền mặt 441.000đ" — **không có thời gian, người thu**. **Web (chốt Impeccable Live 2026-12-01, subpages-web.js webPaymentDialog):** hộp 600 chồng lên hộp chi tiết (← về chi tiết); tình trạng thành lưới ô số 3 cột; giao dịch / đơn gốc / phiếu đổi-trả dạng bảng. **iPhone (chốt Impeccable Live 2026-12-04, subpages.js `.t5py-*`, bản gọn):** "DH-000130 · Nguyễn Văn Hùng" (bỏ # + mono) | nhãn trạng thái; thẻ "Còn phải thu" số 26 (> 0 vàng) + thanh tiến độ đã thu + "Đã thu … · Tổng đơn …" + [Hẹn thanh toán]; khối Tiền mặt / Chuyển khoản (luôn cả hai) / [Đã cấn trừ]; [Từ đơn hàng gốc], [Từ phiếu đổi/trả]; "Giao dịch · N" hàng icon (+ xanh thu / − xám hoàn; cấn trừ ›).'],
      ['debt', 'Chưa thu', '"Trạng thái: Chưa thu"; không có TM / CK → dòng "Đã thanh toán 0đ" **nền xanh như "Tổng đơn"** (tone primary); "Hẹn thanh toán 05/12/2026" (mono). Không có thẻ "Giao dịch".'],
      ['partial', 'Trả một phần', '"Trạng thái: **Còn phải thu**" (nhãn trạng thái trùng tên dòng số tiền bên dưới; TH-05 ghi "Thanh toán một phần"); TM 1.000.000 + CK 500.000. **Rà luồng 2026-12-06 (người dùng chốt):** web: hộp chi tiết phía sau là đúng DH-000128 An Phát (2.350.000đ, còn 850.000đ).'],
      ['returned', 'Có đổi/trả', 'Thêm "Từ đơn hàng gốc" (hàng sát tiêu đề, không khe) và "Từ phiếu đổi/trả #DT-000012" (khe 16 sau tiêu đề): chỉ có "Khách trả thêm 0đ" — **không thấy số tiền đã hoàn** 95.000đ; phải đọc ở "Giao dịch" ("Hoàn tiền · Tiền mặt"). Ba thẻ ba kiểu khe. **Rà luồng 2026-12-06 (người dùng chốt):** nhãn "Đã thanh toán"; mỗi phiếu ghi đúng chiều tiền: "DT-000014 · Khách trả thêm +23.000đ", "DT-000012 · Hoàn cho khách −95.000đ"; tổng sau đổi/trả 369.000đ.'],
      ['offset', 'Có cấn trừ', '"Đã cấn trừ 120.000đ"; giao dịch "Cấn trừ · từ DH-000118" + › (chạm sang đơn đối ứng) — dòng duy nhất bấm được, trông như dòng khác. **Rà luồng 2026-12-06 (người dùng chốt):** web: hộp chi tiết phía sau là DH-000129 đã cấn 120.000đ, còn 321.000đ.'],
    ],
  },
  {
    id: 'history', group: 'orders', code: 'SG-09c', title: 'Lịch sử', route: '/sales/orders/o1', states: [
      ['default', 'Đơn thường', '"DH-000130 · Nguyễn Văn Hùng" chữ thường, **không "#", không mono** (SG-09b có). Tiêu đề "Lịch sử" lặp lại ngay dưới app bar "Lịch sử". Mốc xếp **cũ → mới** theo RPC (TH-05: mới nhất trước): "Hoàn tất đơn hàng", "Ghi nhận thanh toán 441.000đ" (số tiền dính vào tiêu đề, không ghi tiền mặt / CK). Mọi mốc cùng icon history tròn xanh. Không có mốc tạo / in / chia sẻ phiếu (RPC không ghi). **Web (chốt Impeccable Live 2026-12-01, subpages-web.js webHistoryDialog):** hộp 600 chồng lên chi tiết; dòng thời gian dọc có icon theo loại, **mới nhất trước**; gộp mốc hủy trùng, ẩn mã thô chưa dịch. **iPhone (chốt Impeccable Live 2026-12-04, subpages.js `.t5hy-*`, bản gọn):** bỏ tiêu đề lặp; "**DH-000130** · Nguyễn Văn Hùng"; dòng thời gian **mới nhất trước**, chấm icon theo loại (✓ hoàn tất, đồng xu thanh toán, tiền hoàn, huỷ đỏ), số tiền tách bên phải; gộp mốc trùng + ẩn mã thô như web; "Mới nhất ở trên."'],
      ['returned', 'Có đổi/trả', 'Thêm "Hoàn tất đổi/trả" (không kèm số phiếu) và "Ghi nhận hoàn tiền 95.000đ" ở cuối danh sách.'],
      ['cancelled', 'Đã hủy', '"Hủy đơn hàng" **hiện hai lần** (RPC ghi hai sự kiện sales_order_cancellation_confirmed + sales_order_cancelled) và một mốc **mã thô "sales_reporting_cancellation_recorded.v1"** (bảng dịch chỉ có tên cũ SALES_ORDER_REPORTING_…). Lý do huỷ không có trong mốc.'],
    ],
  },
  {
    id: 'returns-list', group: 'orders', code: 'SG-09d', title: 'Phiếu đổi/trả của đơn', route: '/sales/orders/o1', states: [
      ['list', '2 phiếu', 'App bar "Phiếu đổi/trả" + phụ đề "Đơn DH-000130 · Nguyễn Văn Hùng". "Các lần đổi/trả (2)"; mỗi hàng: icon history 20, "DT-000014 · **Đổi/trả**" (loại luôn "Đổi/trả", không tách đổi / trả), "26/11/2026 14:02 · Hoàn tất", "Khách trả thêm 23.000đ" / "Hoàn lại 95.000đ" (textMuted, không màu theo chiều tiền). **Web (chốt Impeccable Live 2026-12-01, subpages-web.js webReturnListDialog):** hộp 600 chồng lên chi tiết; bảng Số phiếu · Thời gian · Trạng thái · Chênh lệch (xanh trả thêm / vàng hoàn lại); phiếu thiếu mã mờ, không bấm. **iPhone (chốt Impeccable Live 2026-12-04, subpages.js `.t5rq-*`, bản gọn):** "**DH-000130** · Nguyễn Văn Hùng" (bỏ phụ đề app bar); 2 ô "Số lần đổi/trả 2" | "Chênh lệch cộng dồn −72.000đ" (MỚI); hàng "DT-000014" | "+23.000đ" xanh / "−95.000đ" vàng, dòng 2 ngày giờ | "Khách trả thêm / Hoàn lại khách"; bỏ "· Đổi/trả"; phiếu thiếu mã mờ, không ›.'],
      ['single', '1 phiếu', 'Một phiếu: vẫn phải qua màn danh sách này rồi mới tới SG-15.'],
      ['no-identity', 'Phiếu thiếu mã', 'Phiếu không có mã → hàng không bấm được, chỉ mất › (không mờ, không nói vì sao).'],
    ],
  },
  {
    id: 'cancel', group: 'orders', code: 'SG-10', title: 'Hủy đơn', route: '/sales/orders/o2', states: [
      ['default', 'Hủy đơn hàng?', 'Sheet không tiêu đề: "Hủy đơn hàng?" H3 đỏ; "Đơn DH-000129 sẽ chuyển sang Đã hủy và không thể mở lại."; "Lý do hủy" + ô "Nhập lý do nếu cần" + "Không bắt buộc" — **không có chip lý do** (TH-05 SG-10 có "Khách yêu cầu huỷ" / "Tạo trùng đơn" / "Lý do khác"); thẻ xám "Điều chỉnh dự kiến": "Tồn kho — **Hoàn lại 9 mặt hàng**" (đếm số lượng 2 + 6 + 1, đơn có 3 mặt hàng), "Công nợ — Giảm 441.000đ" (lấy tổng đơn). "Quay lại" **trên** "Hủy đơn hàng" (viền đỏ), cả hai large 52. **Web (chốt Impeccable Live 2026-12-01, detail-web.js webCancelDialog):** hộp 480 chồng lên chi tiết; tiêu đề đen + ×; điều chỉnh dự kiến thành 2 ô có icon; chân phải "Quay lại" | "Hủy đơn hàng" nền đỏ. **iPhone (chốt Impeccable Live 2026-12-04, `cancelSheet` `.t5hz-*`, bản gọn):** icon huỷ vòng đỏ nhạt giữa; "Hủy đơn DH-000129?" 17 đỏ giữa + câu; 2 ô "Tồn kho +9 mặt hàng" | "Công nợ −441.000đ"; ô lý do "· Không bắt buộc"; "Quay lại" | "Hủy đơn hàng" **nền đỏ đặc** (44, 1 : 1.6). **Rà luồng 2026-12-06 (người dùng chốt), cả 2 khổ:** Tồn kho ghi "Hoàn lại 9 đơn vị · 3 mặt hàng" (iPhone "+9 đơn vị · 3 mặt hàng"); lý do là 3 chip "Khách yêu cầu hủy" / "Tạo trùng đơn" / "Lý do khác" — ô chữ chỉ hiện khi chọn "Lý do khác".'],
      ['typed', 'Đã nhập lý do', 'Chọn chip "Lý do khác" → hiện ô chữ "Khách đặt nhầm, sẽ lên đơn mới" — chữ này thành "Lý do hủy" trên SG-09; không chọn lý do thì SG-09 không có thẻ lý do.'],
      ['submitting', 'Đang hủy', '"Đang hủy..." và "Quay lại" cùng mờ (không vòng xoay).'],
      ['toast-failed', 'Bị chặn', 'Rà luồng 2026-12-06 (người dùng chốt): lỗi "Đơn đã có phiếu đổi/trả nên không thể hủy." là **banner vàng trong hộp/sheet** ngay trên hàng nút (trước: toast nằm dưới lớp phủ, không thấy). Cả 2 khổ.'],
    ],
  },
  // ---------------------------------------------------------------- đợt 4: đổi / trả
  {
    id: 'return-create', group: 'returns', code: 'SG-12', title: 'Lập phiếu đổi/trả', route: '/sales/orders/o1/returns/new', states: [
      ['loading', 'Đang tải', 'CircularProgressIndicator 36 giữa màn (TH-05: skeleton); chưa có thanh dưới.'],
      ['empty', 'Chưa chọn', 'Route cấp gốc, ngoài khung; web 1 cột 720. App bar "Đổi/trả hàng" + ←. "DH-000130 · Nguyễn Văn Hùng" và "Chọn hàng trả và số lượng." (bodySmall xám, hai dòng rời). "Hàng trả": thẻ viền nhạt, mỗi dòng ô icon **Material** inventory_2 (lẫn với icon Lucide nơi khác), tên bold, "125.000đ/Hộp" — **không ghi còn trả được bao nhiêu** (TH-05: "còn trả 2"); ô ± 34. "Chọn hàng đổi" mờ. "Tóm tắt dự kiến" 0đ / 0đ / chênh lệch 0đ nền xám. "Tiếp tục" mờ. **Web (chốt Impeccable Live 2026-12-01, returns-web.js):** hai cột như Soạn đơn web — trái bảng Hàng trả (thêm cột "Đã mua" = tối đa, + mờ khi chạm), Hàng đổi có ô tìm + menu kết quả (thay sheet), bảng đổi có nút xoá; phải "Tóm tắt dự kiến" + chênh lệch in to + "Tiếp tục". **iPhone (chốt Impeccable Live 2026-12-04, `createPage` `.t5rk-*`, bản gọn):** "**DH-000130** · Nguyễn Văn Hùng"; "Hàng trả · chọn số lượng trả" hàng tên / "giá/ĐVT · Mua N" + bước ± tròn (+ mờ ở tối đa, dòng đang trả nền xanh nhạt); "Hàng đổi · không bắt buộc" + "+ Chọn hàng đổi"; thanh đáy "Trả … · Đổi …" | "Chênh lệch" ±số màu (+ vàng / − xanh) + "Tiếp tục" 44; giá đổi đã cập nhật → banner thông tin, không tô lỗi. **Rà luồng 2026-12-06 (người dùng chốt):** mỗi dòng ghi "Mua <n> · Còn trả <n>"; + chặn ở số còn trả.'],
      ['return-only', 'Chỉ trả', 'Dầu tắm 1 Chai → chênh lệch "-95.000đ" chữ xanh nền xanh 10% (âm ghi "-" + "đ", TH-05 ghi "−" + "₫"). "Chọn hàng đổi" và "Tiếp tục" sáng. Pate trả theo giá sau giảm 16.000đ/Lon.'],
      ['max', 'Chạm mức tối đa', 'Dầu tắm 1 / 1, Pate 6 / 6: nút "+" vẫn trông bật nhưng bấm không có tác dụng; không có số tối đa nào hiện ra. Chạm ô số cũng không mở bàn phím (khác SG-02).'],
      ['exchange', 'Có hàng đổi', 'Trả 1 Hộp Amoxicillin, đổi 1 Tuýp Frontline 148.000đ (ô icon Material local_pharmacy) → chênh lệch "23.000đ" chữ vàng nền vàng 10% — **không có dấu +** dù TH-05 ghi "+30.000 ₫".'],
      ['saving', 'Đang lưu', '"Đang lưu..." mờ; ô ± chữ xám; "Chọn hàng đổi" mờ; không vòng xoay.'],
      ['stale-price', 'Giá đã đổi', 'Banner **đỏ** (lỗi) "Giá món đổi đã thay đổi. Đã cập nhật giá mới, vui lòng kiểm tra lại." + "Thử lại" bên phải — câu là thông báo đã xử lý xong nhưng tô như lỗi; "Thử lại" tải lại phiên.'],
      ['after-returns', 'Đã đổi/trả trước đó', 'Rà luồng 2026-12-06 (người dùng chốt): lần đổi/trả thứ ba của DH-000130 (sau DT-000012, DT-000014): Amoxicillin "Mua 2 · Còn trả 1", Pate "Mua 6 · Còn trả 6" (đang trả 2), Dầu tắm "Mua 1 · Đã trả hết" — dòng mờ, ± tắt. Web: cột "Đã mua" có dòng phụ "Còn trả n" / "Đã trả hết".'],
      ['blocked', 'Bị chặn', '⚠ đỏ + "Không thể đổi/trả đơn DH-000130" H4 bold canh trái sát trên; "Đơn đang có phiếu đổi/trả chưa hoàn tất."; "Tải lại" viền đầy ngang. Không thanh dưới, không VEmptyState. **iPhone (soát 2026-12-04):** VEmptyState giữa màn: ổ khoá vàng + "Tải lại" viền.'],
      ['error', 'Lỗi tải', 'Cùng khuôn: "Không thể tải phiên đổi/trả" + "Không thể kết nối đến máy chủ…" + "Tải lại" (⚠ đỏ cho cả lỗi mạng). **iPhone (soát 2026-12-04):** VEmptyState giữa màn: ⚠ đỏ + "Thử lại" viền.'],
    ],
  },
  {
    id: 'return-create-sheet', group: 'returns', code: 'SG-12', title: 'Sheet chọn hàng đổi / bỏ thay đổi', route: '/sales/orders/o1/returns/new', states: [
      ['picker', 'Chọn hàng đổi', 'Sheet có tiêu đề "Chọn hàng đổi" + gạch, **cao cố định 480**. "Chạm sản phẩm để thêm vào phiếu."; ô tìm "Tìm tên, SKU hoặc barcode"; khung viền nhạt chứa thẻ: ô ảnh Material 48 (không ảnh thật), tên bold, dòng phụ **lặp lại tên** "<tên> · <đơn vị>", rồi giá | **đơn vị lần nữa** | tồn. Tồn ≤ 5 "Còn 3" vàng đậm; > 5 là số trần "15". Sản phẩm nhiều đơn vị thành nhiều thẻ trùng tên. **iPhone (chốt Impeccable Live 2026-12-04, `pickerSheet` `.t5pq-*`, bản gọn):** giữ cao 480; đầu "Chọn hàng đổi" 17 + ✕; ô tìm xám 40; hàng tên / "ĐVT · Tồn N" (≤ 5 "Còn N" vàng) + giá đậm + nút + tròn; bỏ ô ảnh trống, bỏ dòng lặp tên; lỗi dùng câu dễ hiểu thay chuỗi lỗi thô.'],
      ['picker-loading', 'Đang tải', '3 thẻ khung (48 + vạch 140 / 180 / 80 · 40 · 30).'],
      ['picker-empty', 'Không có', 'Icon Material search_off, "Không tìm thấy sản phẩm", "Thử tìm kiếm với từ khóa khác".'],
      ['picker-error', 'Lỗi', 'Icon Material error_outline xám (không tone đỏ), "Không thể tải sản phẩm" + **chuỗi lỗi thô** (`error.toString()`), "Thử lại" xanh.'],
      ['discard', 'Bỏ thay đổi?', 'Bấm ← khi đã chọn hàng: sheet không tiêu đề "Bỏ thay đổi?" H3 đỏ, "Hàng trả và hàng đổi vừa chọn chưa được lưu.", "Tiếp tục đổi/trả" (viền) trên "Bỏ thay đổi" (viền đỏ). Đã từng bấm "Tiếp tục" thì quay về từ SG-13 bấm ← cũng hỏi lại dù không sửa gì; chọn "Bỏ thay đổi" gọi RPC huỷ phiếu nháp trên server.'],
    ],
  },
  {
    id: 'return-settle', group: 'returns', code: 'SG-13', title: 'Quyết toán đổi/trả', route: '/sales/orders/o1/returns/r2/settle', states: [
      ['collect', 'Phải thu thêm', 'App bar "Quyết toán đổi/trả" + ←. "DH-000130 · Nguyễn Văn Hùng" bodySmall. Thẻ: khối xanh "Phải thu thêm 23.000đ"; "Khách thanh toán ngay" ô "23.000" + "đ" (bàn phím hệ thống, SG-06 dùng bàn phím số); "Phương thức thu" segmented "Tiền mặt | Chuyển khoản"; "Công nợ phát sinh 0đ". "Tóm tắt đổi/trả" thu gọn "Chênh lệch +23.000đ" + ⌄. Thanh dưới lặp "Phải thu thêm 23.000đ" + "Xác nhận đổi/trả". **Web (chốt Impeccable Live 2026-12-01, returns-web.js webSettlePage):** hai cột như Thanh toán web — trái: khung vàng "Phải thu thêm", ô thu ngay, phương thức, công nợ (+ ngày hẹn) / khối "Khách được hưởng"; phải: "Tóm tắt đổi/trả" luôn mở + tổng + "Xác nhận đổi/trả"; xác nhận là hộp nhỏ. **iPhone (chốt Impeccable Live 2026-12-04 lần 2, `settlePage` `.t5sq-*` — "kết quả đi đầu"):** "**DH-000130** · Nguyễn Văn Hùng"; khối kết quả giữa: icon tiền tròn vàng nhạt + "Phải thu thêm" + "23.000đ" 32 vàng (không chênh lệch: ✓ xanh + "Chênh lệch 0đ" + câu); dưới: Giá trị hàng đổi 148.000đ / Giá trị hàng trả −125.000đ; thẻ "Thu tiền": nút gạt Tiền mặt | Chuyển khoản (CK: khung QR như SG-06), ô "Khách thanh toán ngay" 48, "Công nợ phát sinh" (> 0 vàng) + ô ngày hẹn *; thanh đáy chỉ nút "Xác nhận đổi/trả" 48. Nhánh hưởng (`entitledMobile`): khối giữa icon ví + "Khách được hưởng" số xanh, 2 dòng hàng đổi/trả, thẻ "Hoàn tiền"/"Phân bổ" (dòng từng phần + "Phương thức hoàn" Tiền mặt | Chuyển khoản), "Cấn trừ vào đơn khác" thẻ các đơn; web vẫn entitledBody. Nhánh hưởng giữ nội dung trong khung mới.'],
      ['collect-bank', 'Thu bằng chuyển khoản', 'Chọn "Chuyển khoản" ở "Phương thức thu". iPhone (Flutter): chỉ đổi lựa chọn, không có QR. **Web (thêm 2026-12-01):** khung QR bên phải các ô thu tiền (cùng khung Thanh toán web — số tiền = thu ngay, ngân hàng / số TK / nội dung mẫu; tính năng mới ngoài TH-05).'],
      ['collect-partial', 'Trả một phần', 'Nhập 10.000 → "Công nợ phát sinh 13.000đ"; hiện "Ngày hẹn thanh toán *" (nhãn bold + "*" tự vẽ) và ô ngày **tự dựng cao 48, viền borderDefault** (ô khác 44, viền borderInput) "Chọn ngày hẹn"; "Xác nhận đổi/trả" mờ mà không nói vì sao. Thanh dưới vẫn ghi "Phải thu thêm 23.000đ" (không theo số vừa nhập).'],
      ['collect-dated', 'Có ngày hẹn', '"30/11/2026" → nút sáng. Mở "Tóm tắt đổi/trả": Giá trị hàng trả / đổi / Chênh lệch "+23.000đ".'],
      ['walk-in', 'Khách lẻ', '"DH-000127 · Khách lẻ": ô tiền mờ + "Thu đủ, không phát sinh công nợ." (khe 4).'],
      ['zero', 'Không chênh lệch', 'Khối xanh "Không phát sinh chênh lệch 0đ" + "Không cần thu thêm, hoàn tiền hoặc ghi nhận công nợ."; thanh dưới "Không chênh lệch 0đ".'],
      ['refund', 'Khách được hưởng', 'Chênh lệch âm luôn ra bố cục TH-06 (thẻ "Cần hoàn tiền" cũ trong code không còn tới được): dòng phụ **labelDefault w600** (nhánh thu là bodySmall), "Khách được hưởng" + "**95.000 ₫**" 28 xanh (có dấu cách + "₫", nhánh thu "23.000đ"), meta "Chênh lệch −95.000 ₫ · Hàng trả 95.000 · Hàng đổi 0". Khối chia: thanh xám, "Hoàn cho khách 95.000 ₫", "Phương thức hoàn" segmented "Tiền mặt | **CK**" (nhánh thu ghi "Chuyển khoản"). Thanh dưới **chỉ có nút**.'],
      ['refund-debt', 'Giảm nợ đơn', 'Đơn DH-000129 chưa thu: thanh xanh dương "Giảm nợ đơn này 95.000 ₫" + "Trừ vào nợ của chính đơn này"; "Hoàn cho khách 0 ₫" vẫn hiện; không có phương thức.'],
      ['refund-offset', 'Cấn trừ', '"CẤN TRỪ VÀO ĐƠN KHÁC" (caption bold giãn chữ) + câu dẫn; hai dòng tick: "DH-000118 · còn nợ 60.000 ₫" ⚠ "Quá hạn 5 ngày" đỏ, "Trừ 60.000"; "DH-000122 · còn nợ 120.000 ₫" "Hẹn 30/11" xám, "Trừ 0" (xám). Thanh: xanh 60.000 + xám 35.000; "Hoàn cho khách 35.000 ₫". **iPhone (soát 2026-12-04):** tiền dạng "60.000đ" (không dấu cách). **Rà luồng 2026-12-06 (người dùng chốt):** mặc định theo TH-06 tick mọi đơn còn nợ: DH-000118 60.000 + DH-000122 35.000 = cấn hết 95.000, hoàn 0, không có "Phương thức hoàn".'],
      ['refund-offset-deselect', 'Cấn trừ · bỏ chọn một đơn', 'Rà luồng 2026-12-06 (người dùng chốt): bỏ tick DH-000122 → "Trừ 0" xám; cấn 60.000 vào DH-000118, "Hoàn cho khách 35.000đ" + "Phương thức hoàn" Tiền mặt | Chuyển khoản hiện lại.'],
      ['confirm-price', 'Giá đổi khi xác nhận', 'Banner vàng "Giá món đổi đã thay đổi. Vui lòng **quay lại** màn đổi/trả để cập nhật giá." nhưng nút bên phải là "**Tải lại**" (tải lại tại chỗ, không quay lại). **Rà luồng 2026-12-06 (người dùng chốt):** nút trên banner đổi thành "Quay lại đổi/trả" (khớp câu); "Xác nhận đổi/trả" mờ tới khi cập nhật giá. Cả 2 khổ.'],
      ['confirming', 'Đang xử lý', '"Đang xử lý..." mờ; ← cũng mờ; không vòng xoay.'],
      ['loading', 'Đang tải', 'CircularProgressIndicator 36; không thanh dưới (TH-05: skeleton).'],
      ['blocked', 'Bị chặn', '"Không thể quyết toán" H4 bold + lý do; không icon, không nút — chỉ còn ←. **iPhone (soát 2026-12-04):** VEmptyState giữa màn: ổ khoá vàng + tiêu đề + mô tả.'],
      ['error', 'Lỗi tải', '"Không tải được quyết toán" + "Không quyết toán được phiếu đổi/trả. Vui lòng thử lại." + "Thử lại" viền. Không icon (SG-12 có ⚠). **iPhone (soát 2026-12-04):** VEmptyState giữa màn: ⚠ đỏ + tiêu đề + mô tả + "Thử lại" viền.'],
    ],
  },
  {
    id: 'return-settle-sheet', group: 'returns', code: 'SG-13', title: 'Xác nhận / công nợ thay đổi', route: '/sales/orders/o1/returns/r2/settle', states: [
      ['confirm', 'Xác nhận (thu thêm)', 'Sheet không tiêu đề: "Xác nhận đổi/trả?" H3 bold; "Thu thêm 23.000đ từ khách." — câu dựng từ **kế hoạch server**, nên khi khách chỉ trả 10.000 (ca nền "Có ngày hẹn") sheet vẫn ghi thu 23.000 và không nhắc công nợ 13.000 / ngày hẹn. "Xác nhận đổi/trả" xanh **trên** "Quay lại" (SG-10 và sheet "Bỏ thay đổi?" đặt nút huỷ dưới). **Web (chốt Impeccable Live 2026-12-01, returns-web.js webSettleConfirmDialog):** hộp 460 + ×; câu giữ nguyên; 3 ô tóm tắt (Thu ngay · Phương thức thu · Công nợ phát sinh / Khách được hưởng · Cấn trừ · Hoàn cho khách); chân phải "Quay lại" | "Xác nhận đổi/trả". **Rà luồng 2026-12-06 (người dùng chốt):** câu theo số thu ngay + công nợ: "Thu thêm 10.000đ từ khách và ghi nhận công nợ 13.000đ." + dòng tóm tắt "Thu ngay 10.000đ (Tiền mặt) · Ghi nợ 13.000đ, hẹn 30/11/2026" (web: ô "Ghi nợ 13.000đ, hẹn 30/11/2026").'],
      ['confirm-offset', 'Xác nhận (cấn trừ)', 'Nhánh khách được hưởng: gạch đầu dòng "Cấn trừ 60.000 ₫ vào đơn DH-000118", "Hoàn 35.000 ₫ cho khách". **iPhone (soát 2026-12-04):** tiền dạng "60.000đ" (không dấu cách). **Rà luồng 2026-12-06 (người dùng chốt):** theo mặc định mới: "Cấn trừ 60.000đ vào đơn DH-000118", "Cấn trừ 35.000đ vào đơn DH-000122" (không còn dòng hoàn).'],
      ['receivable-changed', 'Công nợ thay đổi', 'Dialog M3 giữa màn (không đóng bằng chạm ngoài): câu "Công nợ của khách vừa thay đổi. Hãy tải lại quyết toán." làm tiêu đề H3, một nút "Tải lại" canh phải. Web vẫn dialog (rộng ≤ 480) trong khi mọi sheet khác là sheet đáy.'],
    ],
  },
  {
    id: 'return-result', group: 'returns', code: 'SG-14', title: 'Kết quả đổi/trả', route: '/sales/orders/o1/returns/r2/result', states: [
      ['collect', 'Hoàn tất · thu thêm', 'App bar "Kết quả đổi/trả" **có ←** (SG-07 thì không). Thẻ giữa: ✓ xanh 40, "Đã hoàn tất đổi/trả" H4, "Phiếu #DT-000014", "26/11/2026 · 14:02", link "Xem phiếu đổi/trả". Thẻ khách. "Tóm tắt đổi/trả": "Chênh lệch 23.000đ" **nền xanh chữ xanh** (không dấu, cùng màu khi hoàn). "Quyết toán phiếu": icon ví vàng, "Thu thêm từ khách: 23.000đ" và "**Không phát sinh công nợ**" đều chữ vàng. Thanh nút nằm trong thân (không phải bottomBar): "Về trang chủ" | "Xem chi tiết đơn". **Web (chốt Impeccable Live 2026-12-01, returnview-web.js):** phiếu 600 giữa trang như Kết quả bán hàng web — đầu xanh ✓ + số phiếu + "Xem phiếu đổi/trả"; khách; dòng hàng nhãn Trả/Đổi (mới) + tóm tắt; "Quyết toán phiếu"; chân "Về trang chủ" | "Xem chi tiết đơn" (+ "Xem công nợ của khách" khi cấn trừ). **iPhone (chốt Impeccable Live 2026-12-04, `resultPage` returnview.js, dùng `.t5rs-*` — "giống Kết quả bán hàng"):** dải xanh ✓ "Đã hoàn tất đổi/trả" + "DT-000014 · 26/11/2026 · 14:02" (đang xử lý: dải vàng); khung biên lai khách + hàng trả / đổi + "Chênh lệch" đậm + Thu thêm / Hoàn / Cấn trừ + "Công nợ: Không phát sinh" (chữ mới); cấn trừ: hàng "Xem công nợ của khách" ›; "Phiếu đổi/trả" + "Xem phiếu", hai ô In / Gửi phiếu; thanh đáy "Về trang chủ" | "Xem chi tiết đơn" 48. **Rà luồng 2026-12-06 (người dùng chốt):** bỏ ← như SG-07 (cả 2 khổ) — chỉ "Về trang chủ" / "Xem chi tiết đơn"; đang tải vẫn có hai nút này.'],
      ['refund', 'Hoàn tất · hoàn tiền', '"Chênh lệch -95.000đ" vẫn nền xanh chữ xanh; "Hoàn cho khách: 95.000đ" vàng.'],
      ['offset', 'Hoàn tất · cấn trừ', '"Cấn trừ vào DH-000118: 60.000đ" (đen) + "Hoàn cho khách: 35.000đ" (vàng); thêm nút "Xem công nợ của khách" đầy ngang trên hàng nút — thanh dưới 3 nút large. **Rà luồng 2026-12-06 (người dùng chốt):** DT-000015 khớp SG-13 mặc định: cấn 60.000 vào DH-000118 + 35.000 vào DH-000122, không hoàn; phiếu in ghi "Khách được hưởng 95.000đ".'],
      ['processing', 'Đang xử lý', 'Icon history vàng 40, "Đang xử lý đổi/trả"; phần còn lại vẽ như đã xong (vẫn "Thu thêm từ khách: 23.000đ"). **Rà luồng 2026-12-06 (người dùng chốt):** "Xem phiếu", "In phiếu", "Gửi phiếu" mờ (web: "Xem phiếu đổi/trả" mờ) khi phiếu đang xử lý.'],
      ['loading', 'Đang tải', 'CircularProgressIndicator 36; không có nút nào (kể cả về trang chủ).'],
      ['failure', 'Lỗi tải', '"Không tải được kết quả đổi/trả" H4 + "Không tải được chi tiết phiếu." + "Thử lại" viền; hàng nút dưới vẫn có. Không icon.'],
      ['not-found', 'Không tìm thấy', '"Không tìm thấy phiếu đổi/trả" + "Phiếu không tồn tại."'],
      ['pending', 'Đang đồng bộ', '"Đang đồng bộ dữ liệu" + "Phiếu đang được cập nhật." + "Thử lại".'],
    ],
  },
  {
    id: 'return-detail', group: 'returns', code: 'SG-15', title: 'Chi tiết phiếu đổi/trả', route: '/sales/orders/o1/returns/r2/detail', states: [
      ['collect', 'Khách trả thêm', 'Thẻ đầu: "DT-000014" H4 bold (**không "#"**, SG-14 có) | badge "Hoàn tất"; "26/11/2026 14:02" (không "·", SG-14 có); tên, SĐT; khối xanh "Khách trả thêm 23.000đ". Thẻ "Đơn hàng nguồn DH-000130" + "**Đã trả một phần**" — chữ cố định trong code, mọi phiếu đều ghi vậy. "Hàng trả" / "Hàng đổi": mỗi dòng một thẻ rời (icon hộp / cửa hàng), thành tiền bold không mono. "Tóm tắt đổi/trả": "Chênh lệch 23.000đ". Thanh "Thao tác ⌃". **Web (chốt Impeccable Live 2026-12-01, returnview-web.js webReturnDetailDialog):** hộp 640 chồng lên chi tiết đơn (← về); khách | khung Khách trả thêm (vàng) / Hoàn trả khách (xanh); thẻ đơn nguồn bấm được; bảng hàng nhãn Trả/Đổi; chân "Chia sẻ phiếu" · "In phiếu" · "Xem trước phiếu" (bỏ sheet). **iPhone (chốt Impeccable Live 2026-12-04, `returnDetailPage` `.t5rv-*` — \"số tiền đi đầu\"):** khối giữa nhãn trạng thái + \"Khách trả thêm\" 32 vàng / \"Hoàn trả khách\" xanh + số phiếu · giờ + hai ô Trả | Đổi; \"Hàng · N mặt hàng\" một nhóm, nhãn Trả / Đổi trước tên; nhóm khách › + đơn nguồn ›; thanh đáy \"Xem phiếu\" | \"Chia sẻ phiếu\" 48 thay sheet Thao tác.'],
      ['refund', 'Hoàn trả khách', '"Hoàn trả khách 95.000đ"; tóm tắt "Chênh lệch **95.000đ**" (lấy trị tuyệt đối — thu và hoàn trông y hệt, cùng nền xanh).'],
      ['loading', 'Đang tải', 'CircularProgressIndicator 36; không thanh dưới.'],
      ['error', 'Lỗi tải', 'Chỉ một câu "Không tải được chi tiết phiếu." canh trái + "Thử lại" xanh **đầy ngang** — không icon, không tiêu đề.'],
      ['toast-pdf', 'In / chia sẻ lỗi', 'Flutter: toast đỏ hiện **chuỗi lỗi thô** ("Exception: Unable to load asset…"); tiêu đề "Xuất PDF thất bại" không hiện. **iPhone (2026-12-04):** câu dễ hiểu "Không tạo được file PDF. Vui lòng thử lại.", toast trên thanh đáy hai nút.'],
    ],
  },
  {
    id: 'return-detail-sheet', group: 'returns', code: 'SG-15', title: 'Sheet Phiếu đổi/trả', route: '/sales/orders/o1/returns/r2/detail', states: [
      ['actions', 'Xem / in / chia sẻ', 'Bấm "Thao tác": sheet có tiêu đề "Phiếu đổi/trả" — "Xem trước phiếu", "In phiếu" ("In phiếu đổi/trả cho khách"), "Chia sẻ phiếu". Nút tên "Thao tác" nhưng chỉ có thao tác in ấn.'],
    ],
  },
  {
    id: 'return-slip', group: 'returns', code: 'SG-16', title: 'Xem trước phiếu đổi/trả', route: '/sales/orders/o1/returns/r2/preview', states: [
      ['collect', 'Thu thêm', 'App bar "Phiếu đổi/trả" + **một icon ⋮** — chạm là sinh PDF rồi **chia sẻ**, không có in (TH-05: In + Chia sẻ). Trang A5: "V45", "MOSAIC RETAIL DEMO", "PHIẾU ĐỔI/TRẢ", "DT-000014  ·  Đơn DH-000130", Ngày xác nhận / Khách / SĐT, "Hàng trả", "Hàng đổi", rồi "**Phải thu thêm 23.000đ**" (đậm, xanh), "Đã thu", "Công nợ phát sinh". Cuối "Cảm ơn quý khách!" (phiếu bán ghi "Cám ơn") — **không có dòng "phiếu nội bộ, không phải HĐĐT"** (phiếu bán có). **Web (chốt Impeccable Live 2026-12-01, returnview-web.js webSlipDialog):** không có trang xem trước riêng; hộp 900 chồng lên Chi tiết phiếu đổi/trả — trái phiếu A5, phải số phiếu / đơn / ngày / khách + "In phiếu" (mới) / "Chia sẻ phiếu". **Rà luồng 2026-12-06 (người dùng chốt):** iPhone theo SG-16 phiếu bán: đầu ← "Phiếu đổi/trả" / "DT-000014 · Đơn DH-000130", bỏ ⋮; thanh đáy "Chia sẻ" | "In phiếu".'],
      ['refund', 'Hoàn tiền', '"Cần hoàn tiền 95.000đ" + "Đã hoàn 95.000đ"; không có hàng đổi.'],
      ['offset', 'Hoàn + cấn trừ', '"Cần hoàn tiền 35.000đ", "Cấn trừ sang đơn khác 60.000đ" (không ghi đơn nào), "Đã hoàn 35.000đ".'],
      ['loading', 'Đang tải phiếu', 'Trang bọc: CircularProgressIndicator 36 (không chữ).'],
      ['pdf-loading', 'Đang tạo PDF', 'PdfPreview: VLoading 40 + "Đang tạo bản xem trước PDF..." — hai kiểu chờ liền nhau cho một lần mở.'],
      ['error', 'Thiếu dữ liệu', '"Không tải được phiếu đổi/trả để xem trước." giữa màn + "Thử lại" xanh (SG-16 phiếu bán thì không có nút).'],
    ],
  },
  {
    id: 'hd-pre-issue', group: 'einvoice', code: 'HD-07', title: 'Sheet trước phát hành', route: '/sales/orders/o1', states: [
      ['default', 'Sẵn sàng phát hành', 'showVAdaptiveSheet "Hóa đơn điện tử": iPhone sheet đáy, web hộp thoại 480 có ×. Ba thẻ thao tác (đệm 16 / 8 ngoài, 16 trong): "Phát hành hóa đơn điện tử" (Gửi phát hành qua MISA), "Kiểm tra & xem trước", "Gửi hóa đơn" + badge nhỏ "Chưa gửi" **luôn mờ** (chưa phát hành thì không gửi được nhưng vẫn hiện). **Web (chốt Impeccable Live 2026-12-03, einvoice-web.js):** hộp 540 "Ba bước" — đầu: tiêu đề + "#số đơn · tổng tiền · khách" + badge trạng thái phát hành; 3 bước có thứ tự, nút trên dòng: 1 Kiểm tra & xem trước ("Xem trước"), 2 Phát hành (nút chính, chấm xanh), 3 Gửi hóa đơn (chấm khoá, "mở sau khi phát hành"). Bước tắt luôn có dòng nói lý do; banner lỗi nằm trên các bước; thiếu thông tin = banner vàng một dòng + link \"Cập nhật khách hàng\" (khách lẻ không có link). **iPhone (chốt Impeccable Live 2026-12-04, `preIssueSheetMobile` einvoice.js, `.t5ra-*` — \"danh sách nhóm\" như sheet Phiếu bán hàng):** sheet không tiêu đề chung; \"Hóa đơn điện tử\" 20 + \"Đơn DH-000130 · Chưa phát hành\" (chữ mới); [banner lỗi gọn: icon + câu lỗi, bỏ tiêu đề (dòng phụ đã ghi \"Phát hành không thành công\") / người mua một dòng: icon + \"Chưa đủ thông tin để phát hành\" + nút viên \"Cập nhật\" (khách lẻ không nút), bỏ câu mô tả]; nhóm 3 hàng icon, hàng tắt icon xám; MISA chưa kết nối: phụ đề vàng \"Chưa kết nối MISA meInvoice\" (như web); Gửi hóa đơn mờ + nhãn \"Chưa gửi\".'],
      ['preview-loading', 'Đang tạo xem trước', 'Thẻ xem trước mờ + vòng xoay 20 thay ›; "Phát hành" cũng mờ. **iPhone (soát 2026-12-04):** vòng xoay 20 cuối dòng, không giãn đè chữ.'],
      ['buyer-not-ready', 'Người mua thiếu thông tin', 'Banner vàng "Chưa đủ thông tin để phát hành" + link xanh đậm "Cập nhật thông tin khách hàng" (mở sửa khách, sheet đóng). "Phát hành" mờ, phụ đề "Cần bổ sung đủ thông tin". Không nói thiếu trường nào. **Rà luồng 2026-12-06 (người dùng chốt), cả 2 khổ:** "Kiểm tra & xem trước" cũng mờ, phụ đề "Cần bổ sung thông tin khách trước khi xem trước" (vàng).'],
      ['buyer-no-partner', 'Thiếu thông tin · khách lẻ', 'Không có mã khách → không có link sửa; banner vàng nhưng không có lối xử lý. **Rà luồng 2026-12-06 (người dùng chốt):** theo câu 7, "Kiểm tra & xem trước" cũng mờ với phụ đề "Cần bổ sung thông tin khách trước khi xem trước" — khách lẻ không có nút sửa; Flutter cần chốt câu riêng cho khách lẻ khi làm plan.'],
      ['not-connected', 'MISA chưa kết nối', 'Blocker PROVIDER_NOT_CONNECTED: "Phát hành" mờ, phụ đề vẫn "Gửi phát hành qua MISA" — **không có dòng nào giải thích** vì sao tắt, không có lối mở thiết lập. Xem trước vẫn bấm được. **Rà luồng 2026-12-06 (người dùng chốt), cả 2 khổ:** "Phát hành" phụ đề "Chưa kết nối MISA meInvoice"; "Kiểm tra & xem trước" mờ, cùng phụ đề.'],
      ['preview-unsupported', 'Không hỗ trợ xem trước', 'Thẻ "Kiểm tra & xem trước" mờ, không giải thích.'],
      ['failed-provider', 'Lỗi · MISA từ chối', 'Mở lại sau lỗi: banner đỏ "Phát hành hóa đơn điện tử không thành công" + thông điệp nguyên văn của MISA. Thẻ vẫn ghi "Phát hành hóa đơn điện tử" (không đổi thành "Phát hành lại").'],
      ['failed-integrity', 'Lỗi · dữ liệu không khớp', '"Dữ liệu đơn hàng hoặc cấu hình không khớp. Vui lòng kiểm tra lại."'],
      ['failed-generic', 'Lỗi · không rõ', '"Đã xảy ra lỗi khi phát hành hóa đơn điện tử. Vui lòng kiểm tra và thử lại."'],
    ],
  },
  {
    id: 'hd-confirm', group: 'einvoice', code: 'HD-08', title: 'Xác nhận phát hành', route: '/sales/orders/o1', states: [
      ['default', 'Có mã CQT', '"Phát hành hóa đơn điện tử?"; "Đơn hàng #DH-000129 · Tổng tiền 5.199.232đ"; "Mẫu C26TAA · Ký hiệu 1C26TAA · Có mã CQT" — **"Mẫu" in serial** (C26TAA, gần trùng ký hiệu) chứ không phải số mẫu. Nút chính "Phát hành hóa đơn điện tử" trên, "Hủy" dưới. Không nhắc người mua / email nhận. **Web (chốt Impeccable Live 2026-12-03, einvoice-web.js):** hộp 520 — tiêu đề + "Hóa đơn sẽ được gửi sang MISA để phát hành."; lưới 4 ô Đơn hàng · Tổng tiền · Mẫu · Ký hiệu · Hình thức; chân phải "Hủy" | "Phát hành hóa đơn điện tử". **iPhone (chốt Impeccable Live 2026-12-04, `confirmSheetMobile` `.t5ic-*` — \"lưới 2×2\" như hộp web):** tiêu đề 20 + \"Hóa đơn sẽ được gửi sang MISA để phát hành.\" + 4 ô + nút chính 48 trên \"Hủy\" 48.'],
      ['mtt', 'Máy tính tiền', '"… · Máy tính tiền".'],
    ],
  },
  {
    id: 'hd-post-issue', group: 'einvoice', code: 'HD-09', title: 'Sheet sau phát hành', route: '/sales/orders/o1', states: [
      ['not-sent', 'Chưa gửi', 'Sheet "Hóa đơn điện tử" (cùng tiêu đề với HD-07): "Xem hóa đơn điện tử", "Tài liệu XML & PDF", "Gửi hóa đơn" + badge xám "Chưa gửi" (cỡ thường; HD-07 dùng cỡ nhỏ). Không có số hóa đơn / ngày phát hành / mã tra cứu trong sheet. **Web (chốt Impeccable Live 2026-12-03, einvoice-web.js):** hộp 600 tiếp nối \"Ba bước\" của HD-07 — đầu badge \"Đã phát hành\"; bước ✓ \"Đã phát hành\" + \"Số … · Ký hiệu … · ngày\" (số liệu mẫu) + \"Xem hóa đơn\" + nút icon Lưu PDF / Lưu XML; bước 2 \"Gửi hóa đơn\" = badge trạng thái gửi cạnh tiêu đề + nút nhỏ cao 32 bên phải (\"Gửi lại\" khi đã gửi / lỗi / không xác định; chờ tự động → badge \"Đang chờ gửi tự động\", nút tắt có lý do).'],
      ['sent', 'Đã gửi', 'Badge xanh "Đã gửi"; bấm "Gửi hóa đơn" mở HD-12 (gửi lại).'],
      ['sending', 'Đang gửi', 'Badge "Đang gửi"; thẻ gửi mờ.'],
      ['failed', 'Gửi lỗi', 'Badge đỏ "Gửi lỗi"; phụ đề vẫn "Gửi qua email".'],
      ['unknown', 'Không xác định', 'Badge vàng "Không xác định kết quả" dài đẩy chữ hẹp lại; phụ đề "Lần gửi gần nhất cần được kiểm tra trong lịch sử gửi." — lịch sử chỉ mở được từ HD-12. **iPhone (soát 2026-12-04):** nhãn ngắn "Chưa rõ", mô tả "Kiểm tra lần gửi gần nhất trong lịch sử".'],
      ['pending', 'Đang chờ gửi tự động', 'Rà luồng 2026-12-06 (người dùng chốt): iPhone theo web — badge "Đang chờ gửi" (xanh; bản ngắn của web "Đang chờ gửi tự động"), phụ đề "Hệ thống đang tự gửi hóa đơn cho khách", hàng gửi không chạm được (trước: badge "Đã gửi" mà thẻ mờ, không giải thích).'],
      ['official-loading', 'Đang mở bản chính thức', 'Thẻ "Xem hóa đơn điện tử" vòng xoay; hai thẻ còn lại mờ.'],
    ],
  },
  {
    id: 'hd-documents', group: 'einvoice', code: 'HD-10', title: 'Tài liệu hóa đơn điện tử', route: '/sales/orders/o1', states: [
      ['idle', 'Chọn tài liệu', 'Sheet "Tài liệu hóa đơn điện tử": "Lưu bản PDF" (icon tệp trống), "Lưu tệp XML" (icon tệp có dòng). Không có tên tệp / dung lượng. **Web (chốt 2026-12-03):** không có hộp riêng — PDF / XML là nút icon trên hộp HD-09; ca đang lưu = vòng xoay trên nút đó, nút khác tắt.'],
      ['loading-pdf', 'Đang lưu PDF', 'Thẻ PDF vòng xoay + mờ; thẻ XML **không mờ** nhưng không bấm được.'],
      ['loading-xml', 'Đang lưu XML', 'Ngược lại.'],
    ],
  },
  {
    id: 'hd-send', group: 'einvoice', code: 'HD-11', title: 'Gửi hóa đơn điện tử', route: '/sales/orders/o1', states: [
      ['suggested', 'Email từ hồ sơ khách', 'Sheet "Gửi hóa đơn điện tử": ô "Email người nhận *" đã điền; mô tả "Email chỉ áp dụng cho lần gửi này."; dòng nguồn "Hồ sơ khách hàng" (xám, trông như mô tả thứ hai). "Gửi hóa đơn" | "Hủy" xếp dọc. Một ô email, không thêm CC. **Web (chốt Impeccable Live 2026-12-03, einvoice-web.js):** hộp 520 \"Form chuẩn\" — đầu \"Hóa đơn <số> · #đơn · khách\"; nhóm radio \"Gửi đến\": ◉ email gợi ý của khách (\"Email của khách · <nguồn>\") | ○ \"Gửi đến email khác\" → mở ô nhập + \"Chỉ áp dụng cho lần gửi này.\"; không có email gợi ý → chỉ ô nhập; chân phải \"Hủy\" | \"Gửi hóa đơn\". Khoá → hiện câu \"Yêu cầu gửi trước đang được xử lý. Vui lòng chờ kết quả.\"; lỗi gửi → banner đỏ trong hộp thay SnackBar. **iPhone (chốt Impeccable Live 2026-12-04, `sendSheetMobile` `.t5sd-*` — \"chọn người nhận\" như hộp web):** tiêu đề 20 + \"Hóa đơn 00000057 · #DH-000130\"; \"Gửi đến\" radio email khách | email khác; không gợi ý → ô \"Email người nhận *\"; khoá → câu vàng; lỗi gửi = banner đỏ gọn trong sheet (không SnackBar); chân \"Hủy\" | \"Gửi hóa đơn\" 48.'],
      ['last-used', 'Email dùng gần nhất', 'Nguồn "Email đã dùng gần nhất cho khách hàng này".'],
      ['empty', 'Chưa có email', 'Ô trống hint "Nhập email", không dòng nguồn; "Gửi hóa đơn" mờ.'],
      ['invalid', 'Email sai', 'Viền đỏ + "Email không đúng định dạng." thay mô tả; nút mờ.'],
      ['submitting', 'Đang gửi', 'Ô khoá; "Gửi hóa đơn" vòng xoay; "Hủy" tắt.'],
      ['locked', 'Đang có lệnh gửi khác', 'operationLocked: ô khoá, nút mờ — **không hiện câu "Yêu cầu gửi trước đang được xử lý…"** dù copy có sẵn.'],
      ['snack-error', 'Lỗi gửi', 'Lỗi gửi hiện bằng **SnackBar Material mặc định** (không phải VToast) gắn vào Scaffold của màn đơn → nằm dưới lớp phủ và dưới sheet: iPhone bị sheet che hẳn, web chỉ thấy dải tối mờ ở đáy.'],
    ],
  },
  {
    id: 'hd-resend', group: 'einvoice', code: 'HD-12', title: 'Gửi lại hóa đơn điện tử', route: '/sales/orders/o1', states: [
      ['default', 'Gửi lại', 'Sheet "Gửi lại hóa đơn điện tử": email điền sẵn theo **lần gửi cuối** (nvhung.shop@…, lần đó không xác định kết quả), nguồn "Lần gửi gần nhất của hóa đơn này"; dưới là "Đã gửi gần nhất đến ketoan@… · 22/11/2026, 14:36" (lần **thành công** cuối) → hai email khác nhau cạnh nhau. Link "Xem lịch sử gửi" giữa. Nút chính vẫn là "Gửi hóa đơn" (không phải "Gửi lại"). **Web (chốt Impeccable Live 2026-12-03, einvoice-web.js):** hộp 600 cùng khung HD-11 — radio \"Gửi đến\" (◉ email hồ sơ khách — luôn mặc định, không lấy email lần gửi gần nhất | ○ email khác) + bảng \"Các lần gửi\" trong hộp (badge · email · thời gian, mới nhất trên), bỏ link lịch sử và dòng \"Đã gửi gần nhất…\"; nút chính \"Gửi lại\". **iPhone (chốt Impeccable Live 2026-12-04, `resendSheetMobile` `.t5sd-*`):** cùng khung HD-11; radio mặc định LUÔN email hồ sơ khách (như web, lệch Flutter); hàng \"Gửi thành công gần nhất · Đã gửi · email · giờ\" + \"Lịch sử ›\" (chưa thành công: \"Chưa có lần gửi thành công\" + lần gần nhất); chân \"Hủy\" | \"Gửi lại\" 48.'],
      ['no-success', 'Chưa lần nào thành công', 'Không có dòng "Đã gửi gần nhất…", chỉ còn link lịch sử.'],
      ['invalid', 'Email sai', 'Lỗi định dạng; nút mờ.'],
      ['submitting', 'Đang gửi', 'Link lịch sử mờ; nút vòng xoay.'],
    ],
  },
  {
    id: 'hd-history', group: 'einvoice', code: 'HD-13', title: 'Lịch sử gửi hóa đơn', route: '/sales/orders/o1/einvoice-history', states: [
      ['loaded', 'Có lịch sử', '**Web (chốt 2026-12-03): không có trang riêng — lịch sử là bảng \"Các lần gửi\" trong hộp \"Gửi lại\" (HD-12); ca web vẽ hộp đó, chỉ iPhone còn trang này.** Trang đẩy bằng MaterialPageRoute từ sheet (không phải route GoRouter): "Lịch sử gửi hóa đơn" + ←. "Các lần gửi"; thẻ 3 hàng, mới nhất trên: "Không xác định kết quả · nvhung.shop@…" + badge cùng chữ (**trạng thái lặp hai lần** mỗi hàng); "23/11/2026 · 09:10 · Người dùng". Không có lý do lỗi. **iPhone (chốt Impeccable Live 2026-12-04, `einvoiceHistoryPage` dùng `.t5hy-*` — \"dòng thời gian\" như SG-09c):** \"Hóa đơn 00000057 · #DH-000130\"; mỗi lần gửi một mốc: chấm ✓ xanh / ✕ đỏ / ! vàng, nhãn trạng thái, email, \"ngày · giờ · người\"; \"Mới nhất ở trên.\".'],
      ['empty', 'Chưa có', 'VEmptyState có viền giữa màn: icon hộp thư + "Chưa có lịch sử gửi hóa đơn." (có dấu chấm trong tiêu đề). **iPhone (soát 2026-12-04):** cùng khung dòng thời gian: dòng "Hóa đơn 00000057 · #DH-000130" + "Chưa gửi hóa đơn lần nào" / "Các lần gửi hóa đơn qua email sẽ hiện ở đây.".'],
      ['error', 'Lỗi tải', 'Tiêu đề và mô tả **cùng một câu** "Không thể tải lịch sử gửi hóa đơn."; nút "Thử lại" kiểu tertiary. **iPhone (soát 2026-12-04):** cùng khung dòng thời gian; "Không tải được lịch sử gửi" / "Kiểm tra kết nối rồi thử lại." (không lặp câu) + "Thử lại".'],
      ['loading', 'Đang tải', 'VLoading giữa.'],
    ],
  },
];

/** { màn: [mã ca, …] } cho tools/capture.mjs và test. */
export const CASES = Object.fromEntries(SCREENS.map((s) => [s.id, s.states.map(([id]) => id)]));
