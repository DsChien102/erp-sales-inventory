// Danh sách ca dùng chung: main.js, viewer.js, tools/capture.mjs.
// Mỗi màn thuộc một nhóm (đợt): setup (đợt 1), order (đợt 2).
// Mỗi state: [mã, nhãn ngắn, điều cần nhìn]. Mỗi ca vẽ ở cả hai khổ (iPhone 390, Web 1280).
export const GROUPS = [
  { id: 'setup', title: 'Thiết lập HĐĐT (đợt 1)' },
  // Đợt 2 (HĐĐT trên đơn, HD-06…13) chuyển sang prototype Theme 5 ngày 2026-12-03: HD-06 đã có ở result*/detail*.js, HD-07…13 ở app/einvoice.js (nhóm "Hóa đơn điện tử trên đơn").
];

export const SCREENS = [
  {
    id: 'overview', group: 'setup', code: 'HD-01', title: 'Hóa đơn điện tử (tổng quan)', route: '/more/einvoice', states: [
      ['not-ready', 'Tổ chức mới', '**Web (chốt Live 2026-12-03, overview-web.js):** một trang "Hóa đơn điện tử" trong khung cửa hàng, danh sách – chi tiết; mở mục cần làm bên phải. **iPhone (chốt Impeccable Live 2026-12-06, PA1 "Nhóm iOS" — setup.js overviewPage, CSS .t8ovm):** khối vàng gọn là một nút: ô icon cảnh báo 28 | "Chưa sẵn sàng phát hành" 15 w700 + mô tả + chữ xanh "Xem và hoàn tất" | › (bỏ nhãn "Cần hoàn tất"); sẵn sàng: khối xanh dấu ✓, không chữ xanh / ›. Ba mục gộp một nhóm trắng (ô icon 32 xanh nhạt; mục đang thiếu ô vàng; mục tắt mờ 0.4). Flutter cũ — iPhone: Route ngoài khung: không thanh bên / thanh dưới. App bar "Hóa đơn điện tử" + ←. Khối vàng: "Cần hoàn tất" (13 w600 vàng, **chữ thường**, spec vẽ IN HOA), "Chưa sẵn sàng phát hành" (18 w600), "Còn 1 điều kiện cần hoàn tất…", "Xem và hoàn tất ›" canh phải. 3 thẻ: icon chìa khoá / tệp có dấu ✓ / thanh trượt trong ô xám 40. **"Cấu hình phát hành" mờ 0.4** (chưa kết nối). "Tự động hóa" vẫn bấm được dù chưa sẵn sàng. Web: cột 720 giữa nền xám.'],
      ['not-ready-template', 'Đã kết nối, chưa chọn mẫu', '**Rà luồng 2026-12-06:** phụ đề "Tự động hóa" luôn là chính sách thật (bỏ câu cố định khi chưa sẵn sàng). "MISA meInvoice · Đã kết nối"; "Chưa chọn mẫu hóa đơn mặc định"; thẻ "Cấu hình phát hành" hết mờ. "Còn 1 điều kiện…". "Xem và hoàn tất" mở HD-04.'],
      ['check-required', 'Kết nối chờ kiểm tra', '**Rà luồng 2026-12-06:** phụ đề "MISA meInvoice · Chờ kết nối" (vàng; cùng chữ với màn Kết nối, bỏ "Cần kiểm tra lại"); mẫu đã chọn nhưng chưa tra được ký hiệu → "Đã chọn mẫu · Chờ kết nối để kiểm tra" (không in GUID), mục mờ. "Tự động hóa" hiện chính sách thật "Phát hành thủ công · Gửi email thủ công". Flutter cũ: "Cần kiểm tra lại" xám, phụ đề mẫu in GUID thô.'],
      ['reconnect-required', 'Kết nối lỗi', '**Rà luồng 2026-12-06:** "MISA meInvoice · Lỗi kết nối" (đỏ); "Đã chọn mẫu · Kết nối lại để kiểm tra"; "Tự động hóa" hiện chính sách thật "Phát hành tự động · Gửi email tự động". Flutter cũ: "Cần kết nối lại" xám, câu cố định "Phát hành hóa đơn và gửi email tự động.", phụ đề mẫu in GUID.'],
      ['ready-manual', 'Sẵn sàng · thủ công', 'Khối xanh: "Sẵn sàng phát hành" + mô tả; **không** có nhãn trên / liên kết. "1C26TAA · Có mã của cơ quan thuế". "Phát hành thủ công · Gửi email thủ công".'],
      ['ready-auto', 'Sẵn sàng · tự động', '"Phát hành tự động · Gửi email tự động".'],
      ['ready-mixed', 'Sẵn sàng · phát hành tự động', 'Mẫu 2C26TBB; "Phát hành tự động · Gửi email thủ công".'],
      ['template-unknown', 'Mẫu không còn trong danh sách', 'Đã kết nối, mẫu mặc định không có trong list_provider_templates (MISA đã xoá / đổi). **Rà luồng 2026-12-06:** phụ đề "Mẫu không còn trên MISA · Chọn lại" (vàng, ô icon vàng), không in GUID; mức sẵn sàng vẫn theo server "Sẵn sàng phát hành".'],
      ['loading', 'Đang tải', 'VLoading 40 giữa thân; app bar vẫn hiện.'],
      ['error', 'Lỗi tải', 'Ô 64 nền đỏ nhạt + icon ⊗; "Không thể tải dữ liệu" (18 w700 **đen**, chỉ icon đỏ); mô tả; nút link "Thử lại" sát dưới mô tả (VEmptyContent không có khe).'],
      ['no-permission', 'Không có quyền', 'Router chặn trước khi tạo cubit (einvoice.manage_configuration): ô 64 nền vàng nhạt + khoá; "Không có quyền truy cập"; mô tả; link "Quay lại".'],
    ],
  },
  {
    id: 'connection', group: 'setup', code: 'HD-02', title: 'Kết nối MISA', route: '/more/einvoice/connection', states: [
      ['form', 'Chưa kết nối', '**Web (chốt Live 2026-12-03, overview-web.js):** một trang "Hóa đơn điện tử" trong khung cửa hàng, danh sách – chi tiết; mục Kết nối MISA đang mở. **iPhone (chốt Impeccable Live 2026-12-06, PA1 "Nhóm iOS" — setup.js, CSS .t8cn):** nhãn nhóm "Thông tin kết nối" xám; nhóm trắng Nhà cung cấp · Mã số thuế (giá trị canh phải) + chú thích dưới; hai ô nhập trong khối trắng riêng; câu mật khẩu có icon khoá; trạng thái đã kết nối cùng kiểu nhóm. Flutter cũ — iPhone: "Thông tin kết nối" 14 w700 (spec vẽ IN HOA). Thẻ: "Nhà cung cấp | MISA meInvoice", "Mã số thuế đơn vị phát hành | 0312345678" (nhãn dài, giá trị đẩy phải). Chú thích MST. Ô "Tài khoản MISA *", "Mật khẩu MISA *" có nút mắt. Chú thích mật khẩu. Thanh dưới **nằm trong thân**: "Hủy" | "Kết nối" (web: thanh rộng bằng cột 720, không hết cửa sổ như PR-04 Theme 4).'],
      ['form-filled', 'Đã nhập', 'Tài khoản "ketoan@anphat.vn", mật khẩu chấm.'],
      ['form-invalid', 'Thiếu thông tin', 'Bấm "Kết nối" khi trống: hai ô viền đỏ + "Vui lòng nhập tài khoản MISA" / "Vui lòng nhập mật khẩu MISA"; chú thích mật khẩu vẫn hiện dưới lỗi.'],
      ['form-submitting', 'Đang kết nối', 'Hai ô khoá (mờ); "Hủy" tắt; "Kết nối" vòng xoay.'],
      ['form-reconnect', 'Kết nối lại (form)', 'Từ trạng thái lỗi bấm "Kết nối lại": form trống, nút chính "Kết nối lại". **Rà luồng 2026-12-06:** nhóm thông tin thêm dòng "Tài khoản đang dùng | ke***@anphat.vn"; "Hủy" quay về thẻ lỗi kết nối (không thoát màn). Flutter cũ: không thấy tài khoản cũ, "Hủy" pop khỏi màn.'],
      ['toast-generic', 'Lỗi khác', 'Toast đỏ "Có lỗi xảy ra, vui lòng thử lại." (STATE_CHANGED / mạng — lỗi duy nhất connect_provider trả ngay). **Rà luồng 2026-12-06:** iPhone toast nổi trên thanh nút, không đè nút. Ca "Sai tài khoản" (toast ngay khi bấm) đã bỏ: connect_provider luôn trả "Chờ kết nối", MISA từ chối thì ra ở ca "Vừa lỗi kết nối".'],
      ['connected', 'Đã kết nối', 'Thẻ 4 hàng: "Trạng thái | Đã kết nối" (xanh lá), "Nhà cung cấp", "Tài khoản | ke***@anphat.vn", "MST đơn vị phát hành". "Cập nhật gần nhất: 09:12, 07/10/2026". Thanh dưới: "Ngắt kết nối" viền đỏ đầy ngang. Không có lối kiểm tra lại / đổi tài khoản khi đang kết nối.'],
      ['connected-no-time', 'Đã kết nối · thiếu thông tin', 'Không có tài khoản che → bỏ hàng "Tài khoản"; không có mốc kiểm tra → bỏ dòng "Cập nhật gần nhất".'],
      ['pending', 'Chờ kết nối', '"Chờ kết nối" xanh dương + vòng xoay 14 bên phải. Banner xanh "Đang chờ kết nối" + "Hệ thống đang tự động hoàn tất kết nối…". Trang hỏi lại mỗi 2 giây. Nút duy nhất "Ngắt kết nối" (không có "Tải lại trạng thái" dù copy có sẵn).'],
      ['toast-became-connected', 'Vừa kết nối xong', '**Rà luồng 2026-12-06:** đang chờ, lần hỏi lại thấy CONNECTED → thẻ "Đã kết nối" + toast xanh "Đã kết nối MISA meInvoice." (thay ca toast "Kết nối thành công" / "Đã kết nối lại" lúc bấm — không bao giờ xảy ra vì connect_provider luôn trả CHECK_REQUIRED). Flutter cũ: chuyển im lặng.'],
      ['error', 'Lỗi kết nối', '"Lỗi kết nối" đỏ; banner đỏ "Không thể kết nối với MISA meInvoice" — **Rà luồng 2026-12-06:** mô tả "Hãy kết nối lại bằng tài khoản MISA." (bỏ "thử lại bằng thông tin hiện có"). Thanh dưới hai nút: "Ngắt kết nối" (viền đỏ) | "Kết nối lại" (xanh). Web: "Cập nhật gần nhất" ngay dưới bảng, trên banner (như iPhone).'],
      ['toast-became-error', 'Vừa lỗi kết nối', '**Rà luồng 2026-12-06:** đang chờ, lần hỏi lại thấy RECONNECT_REQUIRED (MISA từ chối) → thẻ lỗi + toast đỏ "MISA từ chối đăng nhập. Hãy kiểm tra tài khoản, mật khẩu." Flutter cũ: chuyển im lặng.'],
      ['disconnecting', 'Đang ngắt kết nối', 'isSubmitting: "Ngắt kết nối" chỉ mờ đi, **không vòng xoay** (form thì có).'],
      ['loading', 'Đang tải', 'VLoading giữa thân.'],
      ['load-error', 'Lỗi tải', 'Như HD-01.'],
      ['no-permission', 'Không có quyền', 'Route này không chặn ở router; RPC trả không quyền → cùng trạng thái khoá như HD-01.'],
    ],
  },
  {
    id: 'disconnect', group: 'setup', code: 'HD-03', title: 'Xác nhận ngắt kết nối', route: '/more/einvoice/connection', states: [
      ['default', 'Từ "Đã kết nối"', '**Web (chốt Live 2026-12-03, overview-web.js):** một trang "Hóa đơn điện tử" trong khung cửa hàng, danh sách – chi tiết; hộp thoại đè lên trang. **iPhone (chốt Impeccable Live 2026-12-06, PA1 "Cảnh báo giữa" — setup.js disconnectSheet, CSS .t8ds):** sheet đáy không thanh tiêu đề: vòng đỏ nhạt icon nguồn, "Ngắt kết nối MISA?" 20 w700 giữa, mô tả giữa, "Ngắt kết nối" đỏ + "Giữ kết nối" viền xếp dọc. Flutter cũ — iPhone: showVAdaptiveSheet: iPhone sheet đáy (tay kéo, "Ngắt kết nối MISA?" + gạch); web 1280 hộp thoại 480 giữa màn có nút × (khác các sheet đáy 640 của Theme 4). Nội dung xám; "Ngắt kết nối" nền đỏ, "Giữ kết nối" viền — nút nguy hiểm đứng trên.'],
      ['from-error', 'Từ "Lỗi kết nối"', 'Nền là trạng thái lỗi kết nối (hai nút). **Rà luồng 2026-12-06:** nút giữ đổi thành "Hủy" (kết nối đang lỗi, không có gì để giữ).'],
      ['from-pending', 'Từ "Chờ kết nối"', '**Rà luồng 2026-12-06:** ca mới: nền là trạng thái chờ kết nối; nút giữ là "Hủy".'],
    ],
  },
  {
    id: 'issuance', group: 'setup', code: 'HD-04', title: 'Cấu hình phát hành', route: '/more/einvoice/issuance', states: [
      ['selected', 'Đã chọn mẫu', '**Web (chốt Live 2026-12-03, overview-web.js):** một trang "Hóa đơn điện tử" trong khung cửa hàng, danh sách – chi tiết; mục Cấu hình phát hành đang mở. **iPhone (chốt Impeccable Live 2026-12-06, PA2 "Ô chọn trong nhóm" — setup.js issuancePage, CSS .t8is):** ô chọn "Mẫu hóa đơn *" + dòng đồng bộ trong khối trắng; câu giới thiệu thành chú thích dưới khối; nhãn "Thông tin mẫu" + nhóm trắng Ký hiệu · Cấp mã · Loại hóa đơn. **Rà luồng 2026-12-06:** câu giới thiệu "Chọn mẫu hóa đơn mặc định khi phát hành hóa đơn điện tử. Hình thức ký số theo mẫu đã chọn." (cả hai khổ); mẫu đã lưu đang chọn → "Hủy" / "Lưu" mờ. Flutter cũ — iPhone: Câu giới thiệu "…mẫu hóa đơn và **hình thức ký số** mặc định…" nhưng màn chỉ có ô chọn mẫu. Ô "Mẫu hóa đơn *" hiện "1C26TAA" + mũi tên ▾; dòng mô tả "Đồng bộ gần nhất: 09:15, 07/10/2026". Thẻ "Thông tin mẫu": Ký hiệu / Cấp mã / Loại hóa đơn. "Hủy" | "Lưu" luôn bấm được (không theo dõi đã đổi hay chưa).'],
      ['menu', 'Mở danh sách mẫu', '**Web:** không có menu xổ — mọi mẫu là dòng chọn một (PA1 chốt Live 2026-12-03) → như "Đã chọn mẫu". iPhone: Menu xổ ngay dưới ô, rộng bằng ô, viền + bóng nhẹ. **Rà luồng 2026-12-06:** mỗi dòng ký hiệu + loại hóa đơn (dòng phụ xám), dòng đang chọn chữ xanh + ✓. Flutter cũ: chỉ ký hiệu, không đánh dấu dòng đang chọn.'],
      ['selected-other', 'Mẫu máy tính tiền', '"1C26TVE" (chưa lưu, mẫu đã lưu là 1C26TAA); Loại hóa đơn "Hóa đơn giá trị gia tăng (máy tính tiền)" dài → xuống dòng canh phải. **Rà luồng 2026-12-06:** có thay đổi → "Hủy" / "Lưu" sáng (chưa đổi thì "Lưu" mờ, web cả "Hủy" mờ); web cột trái vẫn hiện mẫu ĐÃ LƯU 1C26TAA.'],
      ['leave-confirm', 'Rời khi chưa lưu', '**Rà luồng 2026-12-06:** ca mới: đang có mẫu chọn chưa lưu mà bấm ← (iPhone) / mục khác ở cột trái (web) → hộp "Bỏ thay đổi?" — "Thay đổi vừa chọn chưa được lưu…"; "Bỏ thay đổi" (đỏ) | "Tiếp tục sửa". iPhone sheet đáy kiểu HD-03 (vòng vàng), web hộp 440. Áp dụng cả HD-05.'],
      ['empty', 'Chưa chọn mẫu', 'Ô trống hint "Chọn mẫu hóa đơn" xám; không có thẻ thông tin. Chưa lưu mẫu nào → "Lưu" vẫn bấm được (để báo lỗi bắt buộc).'],
      ['empty-no-sync', 'Chưa đồng bộ', 'Không có mốc đồng bộ → bỏ dòng "Đồng bộ gần nhất".'],
      ['no-templates', 'MISA không có mẫu', '**Rà luồng 2026-12-06:** ca mới: đã kết nối nhưng list_provider_templates rỗng → banner vàng "Chưa có mẫu hóa đơn — MISA chưa có mẫu hóa đơn nào dùng được. Hãy đăng ký mẫu trên MISA meInvoice rồi quay lại." thay ô chọn / danh sách; "Lưu" mờ.'],
      ['invalid', 'Thiếu mẫu', 'Bấm "Lưu" khi trống: viền đỏ + "Vui lòng chọn mẫu hóa đơn" thay dòng đồng bộ.'],
      ['submitting', 'Đang lưu', 'Cả ô chọn (kèm nhãn, dòng đồng bộ) mờ 0.4; "Hủy" tắt; "Lưu" vòng xoay.'],
      ['toast-saved', 'Đã lưu', 'Toast xanh "Mẫu hóa đơn mặc định đã được cập nhật." **Rà luồng 2026-12-06:** iPhone lưu xong tự quay về HD-01 (tải lại, mục hiện "1C26TVE · Có mã của cơ quan thuế") kèm toast; web ở lại trang, cột trái cập nhật, "Hủy" / "Lưu" mờ. Flutter cũ: ở lại màn, toast đè thanh dưới.'],
      ['toast-incompatible', 'Mẫu không tương thích', 'Toast đỏ "Mẫu hóa đơn không tương thích với cấu hình ký hiện tại."'],
      ['toast-not-connected', 'Chưa kết nối', 'Toast đỏ "Cần kết nối MISA trước khi lưu mẫu hóa đơn mặc định." (kết nối mất giữa lúc mở và lúc lưu). **Rà luồng 2026-12-06:** web cột trái hiện "MISA meInvoice · Lỗi kết nối", đầu trang "Chưa sẵn sàng phát hành".'],
      ['toast-error', 'Lỗi lưu', 'Toast đỏ "Có lỗi xảy ra, vui lòng thử lại."'],
      ['loading', 'Đang tải', 'VLoading giữa thân.'],
      ['load-error', 'Lỗi tải', 'Như HD-01.'],
      ['no-permission', 'Không có quyền', 'Như HD-01.'],
    ],
  },
  {
    id: 'automation', group: 'setup', code: 'HD-05', title: 'Tự động hóa', route: '/more/einvoice/automation', states: [
      ['off', 'Đang tắt cả hai', '**Web (chốt Live 2026-12-03, overview-web.js):** một trang "Hóa đơn điện tử" trong khung cửa hàng, danh sách – chi tiết; mục Tự động hóa đang mở. **iPhone (chốt Impeccable Live 2026-12-06, PA1 "Nhóm iOS" — setup.js automationPage, CSS .t8au):** nhãn "Quy tắc tự động" xám; nhóm trắng hai quy tắc: ô icon (tệp ✓ / thư) | tên 15 w600 + công tắc, mô tả xám dưới. **Rà luồng 2026-12-06:** "Hủy" / "Lưu" mờ khi chưa đổi; web hai dòng ngang hàng (bỏ thụt dòng gửi email — hai cờ độc lập, AC-01). Flutter cũ — iPhone: Thẻ "Quy tắc tự động" (spec vẽ IN HOA): hai hàng nhãn 14 w700 + công tắc; mô tả xám bên dưới; gạch giữa. Mô tả gửi email dài 4 dòng trên iPhone. "Hủy" | "Lưu".'],
      ['issue-on', 'Bật phát hành', 'Công tắc 1 xanh (chưa lưu). Hai cờ độc lập: bật được "Tự động gửi email" khi "Tự động phát hành" tắt (email gửi cả cho hóa đơn phát hành tay). Web cột trái vẫn hiện chính sách ĐÃ LƯU.'],
      ['not-ready', 'Chưa sẵn sàng', '**Rà luồng 2026-12-06:** ca mới: chưa sẵn sàng (BR-10) và cờ phát hành đang tắt → công tắc "Tự động phát hành" mờ, không bật được; ghi chú vàng "⚠ Cần kết nối MISA và chọn mẫu hóa đơn trước. Hoàn tất ›" (mở mục còn thiếu). "Tự động gửi email" vẫn đổi được.'],
      ['not-ready-on', 'Chưa sẵn sàng · đang bật', '**Rà luồng 2026-12-06:** ca mới: cờ phát hành đã bật sẵn → công tắc vẫn tắt được (FR-04: tắt luôn được), không ghi chú.'],
      ['both-on', 'Bật cả hai', 'Hai công tắc xanh.'],
      ['submitting', 'Đang lưu', 'Chỉ công tắc mờ; nhãn và mô tả giữ màu; "Lưu" vòng xoay.'],
      ['toast-saved', 'Đã lưu', 'Toast xanh "Quy tắc phát hành và gửi email đã được cập nhật." **Rà luồng 2026-12-06:** iPhone tự quay về HD-01 (mục hiện "Phát hành tự động · Gửi email tự động") kèm toast; web ở lại, "Hủy" / "Lưu" mờ. Flutter cũ: ở lại màn.'],
      ['toast-not-ready', 'Chưa đủ điều kiện', 'Thiết lập mất giữa lúc mở và lúc lưu → CONFIG_NOT_READY: toast đỏ "Cần hoàn tất thiết lập…". **Rà luồng 2026-12-06:** công tắc "Tự động phát hành" trả về tắt (AC-03) và khoá + ghi chú như ca "Chưa sẵn sàng"; web đầu trang "Chưa sẵn sàng phát hành". Flutter cũ: công tắc vẫn bật.'],
      ['toast-state-changed', 'Thiết lập đã đổi', '**Rà luồng 2026-12-06:** giữ lựa chọn trên màn; toast vàng "Chính sách tự động đã được cập nhật ở nơi khác." + nút "Tải lại" (như Theme 4 F-07). Flutter cũ: "…Hãy tải lại rồi lưu lại." nhưng màn không có nút tải lại.'],
      ['toast-error', 'Lỗi lưu', 'Toast đỏ "Có lỗi xảy ra, vui lòng thử lại."'],
      ['loading', 'Đang tải', 'VLoading giữa thân.'],
      ['load-error', 'Lỗi tải', 'Như HD-01.'],
      ['no-permission', 'Không có quyền', 'Như HD-01.'],
    ],
  },
];

export const CASES = Object.fromEntries(SCREENS.map((s) => [s.id, s.states.map(([id]) => id)]));
