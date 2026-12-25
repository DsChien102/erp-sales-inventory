# TH-03 — Đối tác (KH & NCC)

Đặc tả: [TH-03](../requirements/TH-03-doi-tac-giao-dich.md). Tài khoản Chủ, trừ khi ghi khác.

## A. Tạo & sửa hồ sơ

| Mã | Ca & bước | Kỳ vọng | Khổ | Tham chiếu | KQ |
|---|---|---|---|---|---|
| TH03-01 | **Tạo KH cá nhân.** KH & NCC → Thêm → Cá nhân → họ tên "Anh Tuấn", SĐT `0912 345 678`, vai trò Khách hàng, địa chỉ giao hàng (Tỉnh/TP, Phường/Xã, chi tiết) → lưu | Mở hồ sơ. Banner "Hồ sơ còn thiếu thông tin" (thiếu MST, địa chỉ hoá đơn), chỉ cảnh báo | Chung | BR-05, BR-08, BR-12 | ✅ |
| TH03-02 | **Tạo KH tổ chức kèm người liên hệ chính.** Thêm → Tổ chức → loại, tên "Công ty ABC", SĐT, MST 13 số gõ liền, tên + địa chỉ xuất hoá đơn, vai trò KH, bật "Thêm người liên hệ chính" (họ tên, SĐT) → lưu | MST tự thành dạng 10-3. Không có banner thiếu thông tin. Có 1 người liên hệ, đánh dấu chính. Người liên hệ đó **không** hiện ở danh sách KH & NCC | Chung | BR-06, BR-24, BR-34 | ✅ |
| TH03-03 | **Tạo NCC.** Tạo tổ chức "NCC A", vai trò Nhà cung cấp. Tạo "Đại lý XYZ" vai trò cả KH và NCC | Lọc nhanh "Nhà cung cấp" thấy cả hai; "KH & NCC" chỉ thấy Đại lý XYZ. Không thấy đối tác hệ thống "Mua lẻ / khác" (đối tác này chỉ sinh ra khi dùng TH-07, nên xem lại ý này sau TH-07) | Chung | BR-36, TH-07 NCC-2 | ✅ |
| TH03-04 | **Kiểm tra form.** Bỏ trống họ tên / SĐT / vai trò; SĐT 8 số; email sai dạng; MST 11 số | Báo lỗi tại trường, không lưu | Chung | BR-02, BR-05, BR-06 | ✅ |
| TH03-05 | **Trùng tuyệt đối.** Tạo cá nhân "Tuấn B" SĐT `0912345678` (trùng Anh Tuấn); sửa "Đại lý XYZ" nhập MST của Công ty ABC | "Trùng khớp hoàn toàn", chỉ có "Đi đến hồ sơ" / "Quay lại", không lưu được. Hồ sơ Đại lý XYZ không đổi | Chung | BR-13, BR-15, US-02.7 | ✅ |
| TH03-06 | **Chỉ trùng tên.** Tạo cá nhân "anh tuấn" với SĐT khác | Không báo trùng, lưu luôn (trùng tên chỉ tính khi cùng cả SĐT, mà cùng SĐT đã là trùng tuyệt đối) | Chung | BR-13, BR-15 | ✅ |
| TH03-07 | **Sửa giữ nguyên SĐT.** Sửa Anh Tuấn: thêm MST, địa chỉ hoá đơn, giữ SĐT → lưu | Không báo trùng với chính nó. Banner thiếu thông tin biến mất | Chung | US-02.7 AC-03, BR-12 | ✅ |

## B. Người liên hệ & chuyển thành tổ chức

| Mã | Ca & bước | Kỳ vọng | Khổ | Tham chiếu | KQ |
|---|---|---|---|---|---|
| TH03-08 | **Thêm người liên hệ.** Công ty ABC → Người liên hệ → Tạo mới (họ tên, SĐT, vai trò "Kế toán", đặt làm chính) | Hỏi "Đổi người liên hệ chính?"; xác nhận → người mới là chính, người cũ mất cờ chính | Chung | BR-17, BR-19 | ✅ |
| TH03-09 | **Chọn từ cá nhân có sẵn.** Tạo trước cá nhân "Chị Lan" (vai trò KH, SĐT mới). Công ty ABC → Thêm người liên hệ → Chọn từ cá nhân có sẵn → chọn Chị Lan và thêm 1 cá nhân khác → lưu. Sau đó đặt Chị Lan làm chính | Danh sách chỉ có cá nhân đang hoạt động, chưa liên kết với Công ty ABC; chọn nhiều cùng lúc được. Chị Lan thành người liên hệ chính (dùng ở TH03-13, TH03-15) | Chung | BR-17 | ✅ |
| TH03-10 | **Gỡ khỏi tổ chức.** Gỡ người liên hệ tạo ở TH03-02 (lúc này không còn là chính) | Biến khỏi danh sách liên hệ; hồ sơ cá nhân vẫn còn (người này không có vai trò nên không hiện ở danh sách; kiểm ở TH03-11) | Chung | BR-20 | ✅ |
| TH03-11 | **Mở hồ sơ người chỉ làm liên hệ.** Hồ sơ tổ chức không có nút mở người liên hệ, nên đi qua kiểm trùng: Thêm → Cá nhân → nhập SĐT của người vừa gỡ ở TH03-10 → lưu → "Trùng khớp hoàn toàn" → Đi đến hồ sơ | Màn "Không phải hồ sơ đối tác — Người liên hệ chỉ quản lý trong hồ sơ tổ chức…" | Chung | BR-42 | ✅ |
| TH03-12 | **Chuyển cá nhân thành tổ chức.** Tạo cá nhân "Chị Hoa" (KH, có MST) → Chuyển thành tổ chức → loại, tên "Hoa Pet Shop", SĐT → xem trước → xác nhận | Hồ sơ giữ nguyên vai trò, trạng thái, lịch sử; thành tổ chức. Có 1 người liên hệ chính là bản sao "Chị Hoa" (không vai trò). Thông tin hoá đơn/địa chỉ giao hàng của tổ chức để trống | Chung | BR-25, BR-26, EP-05 | ✅ |
| TH03-13 | **Chặn chuyển đổi và xoá người liên hệ chính.** Mở Chị Lan (liên hệ chính của Công ty ABC từ TH03-09) → Chuyển thành tổ chức. Rồi Chị Lan → Xoá hồ sơ | Chuyển: "Không thể chuyển thành tổ chức" + nút "Xem tổ chức". Xoá: "Không thể xóa hồ sơ — Hồ sơ này đang là người liên hệ chính của “Công ty ABC”. Hãy đổi hoặc gỡ người liên hệ chính trước…" + "Xem tổ chức" | Chung | BR-27, BR-31a | ✅ |

## C. Trạng thái, xoá, danh sách, lịch sử

| Mã | Ca & bước | Kỳ vọng | Khổ | Tham chiếu | KQ |
|---|---|---|---|---|---|
| TH03-14 | **Ngừng & kích hoạt lại.** "Đại lý XYZ" → Ngừng hoạt động (có lý do) → mở màn bán hàng / giá riêng tìm Đại lý XYZ → Kích hoạt lại | Hồ sơ có banner "KH & NCC này sẽ không được chọn cho giao dịch mới."; danh sách ghim xuống cuối. Không chọn được khi bán / tạo giá riêng. Kích hoạt lại thì chọn được | Chung | BR-29, BR-33, BR-43 | ✅ |
| TH03-15 | **Ngừng người liên hệ chính.** Chạy sau TH03-13. Ngừng hoạt động Chị Lan | Cảnh báo trước khi xác nhận; sau đó cá nhân mất cờ chính ở mọi tổ chức, vẫn hiện trong liên hệ kèm nhãn ngừng hoạt động | Chung | BR-22, BR-23 | ✅ |
| TH03-16 | **Xoá được.** Tạo "Khách xoá" (SĐT mới) → Xoá hồ sơ (lý do tuỳ chọn) → tạo hồ sơ mới cùng SĐT | "Đã xóa hồ sơ KH & NCC.", biến khỏi danh sách. SĐT dùng lại được | Chung | BR-30, BR-32, US-06.3 AC-03 | ✅ |
| TH03-17 | **Xoá bị chặn vì có đơn.** Sau TH-05: xoá Anh Tuấn (đã có đơn). (Ca chặn do là người liên hệ chính đã gộp vào TH03-13) | "Không thể xóa hồ sơ", gợi ý "Ngừng hoạt động" | Chung | BR-31 | ✅ |
| TH03-18 | **Tìm kiếm.** Tìm "tuan" (không dấu), `345678` / `0912345678` (SĐT lưu dạng liền số, gõ có khoảng trắng như "345 678" sẽ không ra), một phần email (có `@`), MST, tên người liên hệ của Công ty ABC | Ra đúng hồ sơ. Có `@` chỉ tìm theo email. Tìm tên người liên hệ ra Công ty ABC | Chung | BR-35 | ✅ |
| TH03-19 | **Lọc & sắp xếp.** Bộ lọc: loại hồ sơ, vai trò, trạng thái, cập nhật 7/30 ngày; sắp xếp 4 kiểu; cuộn quá 20 dòng (nếu đủ dữ liệu) | Kết quả đúng; không có bộ lọc "Đã xoá"; tải thêm trang | 🌐 bảng + tab; 📱 chip + sheet | BR-36, BR-37 | ✅ |
| TH03-20 | **Lịch sử thao tác.** Mở Lịch sử của: Anh Tuấn (tạo, sửa), Công ty ABC (thêm/gỡ liên hệ, sửa liên hệ ghi là "sửa"), Hoa Pet Shop (chuyển đổi), Đại lý XYZ (ngừng, kích hoạt) | Mỗi hồ sơ có đúng các dòng trên; dòng sửa hiện thay đổi từng trường bằng tên tiếng Việt; dòng ngừng hiện lý do đã nhập | Chung | BR-38, BR-40 | ✅ |
