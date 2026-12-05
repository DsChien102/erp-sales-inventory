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
      ['not-ready-template', 'Đã kết nối, chưa chọn mẫu', '"MISA meInvoice · Đã kết nối"; "Chưa chọn mẫu hóa đơn mặc định"; thẻ "Cấu hình phát hành" hết mờ. "Còn 1 điều kiện…". "Xem và hoàn tất" mở HD-04.'],
      ['check-required', 'Kết nối chờ kiểm tra', 'Phụ đề "Cần kiểm tra lại" (chữ xám như mọi phụ đề, không màu cảnh báo). Mẫu đã chọn trước đó nhưng cubit không tải danh sách mẫu khi chưa connected → phụ đề "Cấu hình phát hành" **in GUID thô** "7f3c9a2e-41b8-…" và thẻ mờ.'],
      ['reconnect-required', 'Kết nối lỗi', '"Cần kết nối lại" (xám). Chính sách đang bật cả hai nhưng phụ đề "Tự động hóa" vẫn câu cố định "Phát hành hóa đơn và gửi email tự động." — đọc như đang bật tự động trong khi thực ra không phát hành được. Phụ đề mẫu in GUID.'],
      ['ready-manual', 'Sẵn sàng · thủ công', 'Khối xanh: "Sẵn sàng phát hành" + mô tả; **không** có nhãn trên / liên kết. "1C26TAA · Có mã của cơ quan thuế". "Phát hành thủ công · Gửi email thủ công".'],
      ['ready-auto', 'Sẵn sàng · tự động', '"Phát hành tự động · Gửi email tự động".'],
      ['ready-mixed', 'Sẵn sàng · phát hành tự động', 'Mẫu 2C26TBB; "Phát hành tự động · Gửi email thủ công".'],
      ['template-unknown', 'Mẫu không còn trong danh sách', 'Đã kết nối, mẫu mặc định không có trong list_provider_templates (MISA đã xoá / đổi) → phụ đề in GUID; mức sẵn sàng vẫn "Sẵn sàng phát hành".'],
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
      ['form-reconnect', 'Kết nối lại (form)', 'Từ trạng thái lỗi bấm "Kết nối lại": về form trống, nút chính "Kết nối lại". **Không thấy trạng thái lỗi cũ / tài khoản cũ**; "Hủy" thoát luôn khỏi màn (pop) chứ không quay về thẻ lỗi.'],
      ['toast-auth-failed', 'Sai tài khoản', 'Toast đỏ "Tài khoản hoặc mật khẩu không đúng. Hãy kiểm tra lại." (tiêu đề "Không kết nối được" không vẽ). Toast **đè lên thanh "Hủy / Kết nối"** (thanh nằm trong thân, SnackBar không né).'],
      ['toast-generic', 'Lỗi khác', 'Toast đỏ "Có lỗi xảy ra, vui lòng thử lại."'],
      ['connected', 'Đã kết nối', 'Thẻ 4 hàng: "Trạng thái | Đã kết nối" (xanh lá), "Nhà cung cấp", "Tài khoản | ke***@anphat.vn", "MST đơn vị phát hành". "Cập nhật gần nhất: 09:12, 07/10/2026". Thanh dưới: "Ngắt kết nối" viền đỏ đầy ngang. Không có lối kiểm tra lại / đổi tài khoản khi đang kết nối.'],
      ['connected-no-time', 'Đã kết nối · thiếu thông tin', 'Không có tài khoản che → bỏ hàng "Tài khoản"; không có mốc kiểm tra → bỏ dòng "Cập nhật gần nhất".'],
      ['toast-connected', 'Vừa kết nối', 'Toast xanh "Kết nối MISA meInvoice thành công." trên thẻ đã kết nối.'],
      ['pending', 'Chờ kết nối', '"Chờ kết nối" xanh dương + vòng xoay 14 bên phải. Banner xanh "Đang chờ kết nối" + "Hệ thống đang tự động hoàn tất kết nối…". Trang hỏi lại mỗi 2 giây. Nút duy nhất "Ngắt kết nối" (không có "Tải lại trạng thái" dù copy có sẵn).'],
      ['error', 'Lỗi kết nối', '"Lỗi kết nối" đỏ; banner đỏ "Không thể kết nối với MISA meInvoice". Thanh dưới hai nút: "Ngắt kết nối" (viền đỏ) | "Kết nối lại" (xanh).'],
      ['toast-reconnected', 'Vừa kết nối lại', 'Toast xanh "Tài khoản kết nối MISA đã được cập nhật."'],
      ['disconnecting', 'Đang ngắt kết nối', 'isSubmitting: "Ngắt kết nối" chỉ mờ đi, **không vòng xoay** (form thì có).'],
      ['loading', 'Đang tải', 'VLoading giữa thân.'],
      ['load-error', 'Lỗi tải', 'Như HD-01.'],
      ['no-permission', 'Không có quyền', 'Route này không chặn ở router; RPC trả không quyền → cùng trạng thái khoá như HD-01.'],
    ],
  },
  {
    id: 'disconnect', group: 'setup', code: 'HD-03', title: 'Xác nhận ngắt kết nối', route: '/more/einvoice/connection', states: [
      ['default', 'Từ "Đã kết nối"', '**Web (chốt Live 2026-12-03, overview-web.js):** một trang "Hóa đơn điện tử" trong khung cửa hàng, danh sách – chi tiết; hộp thoại đè lên trang. **iPhone (chốt Impeccable Live 2026-12-06, PA1 "Cảnh báo giữa" — setup.js disconnectSheet, CSS .t8ds):** sheet đáy không thanh tiêu đề: vòng đỏ nhạt icon nguồn, "Ngắt kết nối MISA?" 20 w700 giữa, mô tả giữa, "Ngắt kết nối" đỏ + "Giữ kết nối" viền xếp dọc. Flutter cũ — iPhone: showVAdaptiveSheet: iPhone sheet đáy (tay kéo, "Ngắt kết nối MISA?" + gạch); web 1280 hộp thoại 480 giữa màn có nút × (khác các sheet đáy 640 của Theme 4). Nội dung xám; "Ngắt kết nối" nền đỏ, "Giữ kết nối" viền — nút nguy hiểm đứng trên.'],
      ['from-error', 'Từ "Lỗi kết nối"', 'Nền là trạng thái lỗi kết nối (hai nút).'],
    ],
  },
  {
    id: 'issuance', group: 'setup', code: 'HD-04', title: 'Cấu hình phát hành', route: '/more/einvoice/issuance', states: [
      ['selected', 'Đã chọn mẫu', '**Web (chốt Live 2026-12-03, overview-web.js):** một trang "Hóa đơn điện tử" trong khung cửa hàng, danh sách – chi tiết; mục Cấu hình phát hành đang mở. **iPhone (chốt Impeccable Live 2026-12-06, PA2 "Ô chọn trong nhóm" — setup.js issuancePage, CSS .t8is):** ô chọn "Mẫu hóa đơn *" + dòng đồng bộ trong khối trắng; câu giới thiệu thành chú thích dưới khối; nhãn "Thông tin mẫu" + nhóm trắng Ký hiệu · Cấp mã · Loại hóa đơn. Flutter cũ — iPhone: Câu giới thiệu "…mẫu hóa đơn và **hình thức ký số** mặc định…" nhưng màn chỉ có ô chọn mẫu. Ô "Mẫu hóa đơn *" hiện "1C26TAA" + mũi tên ▾; dòng mô tả "Đồng bộ gần nhất: 09:15, 07/10/2026". Thẻ "Thông tin mẫu": Ký hiệu / Cấp mã / Loại hóa đơn. "Hủy" | "Lưu" luôn bấm được (không theo dõi đã đổi hay chưa).'],
      ['menu', 'Mở danh sách mẫu', '**Web:** không có menu xổ — mọi mẫu là dòng chọn một (PA1 chốt Live 2026-12-03) → như "Đã chọn mẫu". iPhone: Menu xổ ngay dưới ô, rộng bằng ô, viền + bóng nhẹ; 3 dòng chỉ ký hiệu (không tên loại hóa đơn); **dòng đang chọn không đánh dấu**. Mũi tên đổi xanh.'],
      ['selected-other', 'Mẫu máy tính tiền', '"1C26TVE"; Loại hóa đơn "Hóa đơn giá trị gia tăng (máy tính tiền)" dài → xuống dòng canh phải.'],
      ['empty', 'Chưa chọn mẫu', 'Ô trống hint "Chọn mẫu hóa đơn" xám; không có thẻ thông tin.'],
      ['empty-no-sync', 'Chưa đồng bộ', 'Không có mốc đồng bộ → bỏ dòng "Đồng bộ gần nhất".'],
      ['invalid', 'Thiếu mẫu', 'Bấm "Lưu" khi trống: viền đỏ + "Vui lòng chọn mẫu hóa đơn" thay dòng đồng bộ.'],
      ['submitting', 'Đang lưu', 'Cả ô chọn (kèm nhãn, dòng đồng bộ) mờ 0.4; "Hủy" tắt; "Lưu" vòng xoay.'],
      ['toast-saved', 'Đã lưu', 'Toast xanh "Mẫu hóa đơn mặc định đã được cập nhật."; **ở lại màn** (không tự quay về tổng quan). Toast đè thanh dưới.'],
      ['toast-incompatible', 'Mẫu không tương thích', 'Toast đỏ "Mẫu hóa đơn không tương thích với cấu hình ký hiện tại."'],
      ['toast-not-connected', 'Chưa kết nối', 'Toast đỏ "Cần kết nối MISA trước khi lưu mẫu hóa đơn mặc định."'],
      ['toast-error', 'Lỗi lưu', 'Toast đỏ "Có lỗi xảy ra, vui lòng thử lại."'],
      ['loading', 'Đang tải', 'VLoading giữa thân.'],
      ['load-error', 'Lỗi tải', 'Như HD-01.'],
      ['no-permission', 'Không có quyền', 'Như HD-01.'],
    ],
  },
  {
    id: 'automation', group: 'setup', code: 'HD-05', title: 'Tự động hóa', route: '/more/einvoice/automation', states: [
      ['off', 'Đang tắt cả hai', '**Web (chốt Live 2026-12-03, overview-web.js):** một trang "Hóa đơn điện tử" trong khung cửa hàng, danh sách – chi tiết; mục Tự động hóa đang mở. **iPhone (chốt Impeccable Live 2026-12-06, PA1 "Nhóm iOS" — setup.js automationPage, CSS .t8au):** nhãn "Quy tắc tự động" xám; nhóm trắng hai quy tắc: ô icon (tệp ✓ / thư) | tên 15 w600 + công tắc, mô tả xám dưới. Flutter cũ — iPhone: Thẻ "Quy tắc tự động" (spec vẽ IN HOA): hai hàng nhãn 14 w700 + công tắc; mô tả xám bên dưới; gạch giữa. Mô tả gửi email dài 4 dòng trên iPhone. "Hủy" | "Lưu".'],
      ['issue-on', 'Bật phát hành', 'Công tắc 1 xanh. Có thể bật "Tự động gửi email" khi "Tự động phát hành" tắt (không ràng buộc).'],
      ['both-on', 'Bật cả hai', 'Hai công tắc xanh.'],
      ['submitting', 'Đang lưu', 'Chỉ công tắc mờ; nhãn và mô tả giữ màu; "Lưu" vòng xoay.'],
      ['toast-saved', 'Đã lưu', 'Toast xanh "Quy tắc phát hành và gửi email đã được cập nhật."; ở lại màn.'],
      ['toast-not-ready', 'Chưa đủ điều kiện', 'Bật tự động khi thiết lập chưa xong: toast đỏ "Cần hoàn tất thiết lập…"; công tắc vẫn bật trên màn (không tự trả về).'],
      ['toast-state-changed', 'Thiết lập đã đổi', 'Toast vàng "Chính sách tự động đã được cập nhật ở nơi khác. Hãy tải lại rồi lưu lại." — màn không có nút tải lại.'],
      ['toast-error', 'Lỗi lưu', 'Toast đỏ "Có lỗi xảy ra, vui lòng thử lại."'],
      ['loading', 'Đang tải', 'VLoading giữa thân.'],
      ['load-error', 'Lỗi tải', 'Như HD-01.'],
      ['no-permission', 'Không có quyền', 'Như HD-01.'],
    ],
  },
];

export const CASES = Object.fromEntries(SCREENS.map((s) => [s.id, s.states.map(([id]) => id)]));
