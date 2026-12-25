# TH-01 — Tổ chức & người dùng

Đặc tả: [TH-01](../requirements/TH-01-to-chuc-va-nguoi-dung.md). Tài khoản, khổ, cách ghi KQ: [README](README.md).

## A. Đăng ký cửa hàng & xác minh email

| Mã | Ca & bước | Kỳ vọng | Khổ | Tham chiếu | KQ |
|---|---|---|---|---|---|
| TH01-01 | **Đăng ký cửa hàng mới (đường chính).** Màn đăng nhập → "Đăng ký cửa hàng mới" → bước Tài khoản: họ, tên, email mới, mật khẩu ≥ 8 ký tự (bỏ trống SĐT) → bước Cửa hàng: tên, SĐT, tỉnh/thành, phường/xã, địa chỉ chi tiết → "Tạo cửa hàng" → nhập mã 6 số trong email | Không hỏi MST/hồ sơ pháp lý. Xác minh xong vào thẳng Trang chủ của tổ chức mới. Email liên hệ của cửa hàng tự điền bằng email tài khoản. Hồ sơ tổ chức không có ô múi giờ / tiền tệ (server tự gán Asia/Ho_Chi_Minh, VND) | Chung | BR-01…06, BR-11 | ✅ |
| TH01-02 | **Kiểm tra form đăng ký.** Bỏ trống từng trường bắt buộc ở 2 bước; mật khẩu 7 ký tự; nhập lại mật khẩu khác | Báo lỗi ngay tại trường, không gọi đăng ký. Mật khẩu xác nhận sai: "Mật khẩu xác nhận không khớp" | Chung | BR-02, BR-03, BR-65 | ✅ |
| TH01-03 | **Email đã có tài khoản.** Đăng ký lại bằng email của Chủ | "Email đã được đăng ký", kèm nút Đăng nhập / Quên mật khẩu. Không tạo tổ chức thứ hai | Chung | BR-07, BR-08 | ✅ |
| TH01-04 | **Bỏ dở ở bước nhập mã.** Đăng ký email thứ tư, tới bước nhập mã thì đóng app → mở lại, đăng nhập bằng email đó | Chuyển tới màn xác minh email. Nhập mã xong thì tổ chức vẫn được tạo với tên cửa hàng đã khai | Chung | BR-09, US-01.4 | ✅ |
| TH01-05 | **Gửi lại mã xác minh.** Ở bước nhập mã chờ hết đếm ngược 60 giây rồi bấm "Gửi lại mã"; nhập mã cũ | Có email mã mới; mã cũ bị từ chối, mã mới dùng được | Chung | BR-05 | ✅ |

## B. Đăng nhập, mật khẩu, định tuyến

| Mã | Ca & bước | Kỳ vọng | Khổ | Tham chiếu | KQ |
|---|---|---|---|---|---|
| TH01-06 | **Đăng nhập sai.** Email đúng + mật khẩu sai; email không tồn tại | "Email hoặc mật khẩu không chính xác." (cả hai trường hợp, không lộ email có tồn tại hay không) | Chung | 6.5 | ✅ |
| TH01-07 | **Quên mật khẩu.** "Quên mật khẩu" → nhập email Chủ → nhập mã 6 số → đặt mật khẩu mới → đăng nhập bằng mật khẩu mới | Đặt lại được; mật khẩu cũ không còn dùng được. Nút gửi lại mã khoá và hiện "Gửi lại mã sau 00:ss" đếm từ **60** giây | Chung | BR-66, KI-12 | ✅ |
| TH01-08 | **Mã đặt lại sai nhiều lần.** Nhập sai mã liên tiếp tới khi bị chặn | Sai 5 lần; từ lần thứ 6 báo "Bạn đã nhập sai mã quá nhiều lần." | Chung | BR-66 | ✅ |
| TH01-09 | **Đổi mật khẩu & đăng xuất.** Thêm → Tài khoản của tôi → sửa họ tên, SĐT → lưu; "Đặt lại mật khẩu" (mã 6 số gửi email → mật khẩu mới); Đăng xuất | Thông tin mới hiện ngay. Đăng nhập lại được bằng mật khẩu mới. Đăng xuất về màn đăng nhập; bấm quay lại không vào lại được app | Chung | US-08.1…08.4 | ✅ |

## C. Lời mời nhân viên

| Mã | Ca & bước | Kỳ vọng | Khổ | Tham chiếu | KQ |
|---|---|---|---|---|---|
| TH01-10 | **Mời NV (email chưa có tài khoản).** Chủ: Thêm → Người dùng & vai trò → Người dùng → "Mời thành viên" → email NV, vai trò Nhân viên bán hàng → gửi. NV: mở email, ở màn đăng nhập bấm "Kích hoạt tài khoản" (dòng "Bạn đã nhận được lời mời?") → nhập mã 8 ký tự (gõ chữ thường) → Tiếp tục → sheet hiện Tổ chức / Vai trò / Email → "Xác nhận" → form Kích hoạt tài khoản: họ, tên, mật khẩu → "Kích hoạt tài khoản" → đăng nhập | Danh sách lời mời có dòng "Đang chờ", hạn "Hết hạn sau 7 ngày" (hoặc 6), trạng thái email riêng (Đã gửi email…). Mã không phân biệt hoa thường (ô tự đổi sang chữ hoa). Kích hoạt xong về màn đăng nhập, email điền sẵn, thông báo "Đã tham gia tổ chức "…" thành công. Đăng nhập để vào Mosaic Retail." Đăng nhập vào app với vai trò Nhân viên bán hàng. Màn chỉ ghi "mã lời mời", không còn "mã kích hoạt" | Chung | BR-40, BR-45, BR-49, US-03.1…03.3, KI-13 | ✅ |
| TH01-11 | **Mã lời mời sai.** Nhập 7 ký tự rồi bấm Tiếp tục; nhập 8 ký tự bịa | "Mã lời mời phải gồm 8 ký tự chữ hoặc số"; "Mã lời mời không hợp lệ. Kiểm tra và nhập lại." | Chung | US-03.1 FR-02, FR-03 | ✅ |
| TH01-12 | **Gửi lại lời mời.** Chủ mời Khách mời → mở chi tiết lời mời → "Gửi lại" → Khách mời dùng mã ở email đầu, rồi mã ở email mới. Tới sheet xác nhận thì **đóng sheet** (chạm ra ngoài), không bấm Xác nhận / Từ chối, để lời mời còn chờ cho TH01-13 | Mã cũ: "Mã lời mời không hợp lệ. Kiểm tra và nhập lại."; mã mới mở được sheet xác nhận | Chung | BR-41 | ✅ |
| TH01-13 | **Thu hồi lời mời.** Chủ mở lời mời đang chờ → Thu hồi, để trống lý do → nhập lý do → xác nhận. Khách mời nhập mã | Trống lý do: "Vui lòng nhập lý do thu hồi." Thu hồi xong trạng thái "Đã thu hồi". Khách mời: "Lời mời đã bị thu hồi và không thể tiếp nhận." Lý do hiện trong Lịch sử quản trị | Chung | BR-41, BR-48 | ✅ |
| TH01-14 | **Từ chối & mã đã dùng.** Mời lại Khách mời → nhập mã → "Từ chối". Nhập lại đúng mã đó; NV nhập lại mã đã chấp nhận ở TH01-10 | "Đã từ chối lời mời". Mã đã từ chối / đã chấp nhận không dùng lại được ("Lời mời đã được sử dụng…") | Chung | US-03.3, AC-03 | ✅ |
| TH01-15 | **Sai email.** Chạy **sau bước "Chủ loại NV" của TH01-19**, trước khi mời lại NV. Chủ mời email Đăng ký dở (đã có tài khoản từ TH01-04). NV đang ở màn "chưa thuộc tổ chức nào" → "Nhập mã lời mời" → nhập mã đó → Xác nhận. Xong thì Chủ thu hồi lời mời này | Toast "Không hoàn tất — Email không khớp với lời mời." NV không vào tổ chức | Chung | BR-42 | ✅ |

## D. Thành viên, vai trò, quyền

| Mã | Ca & bước | Kỳ vọng | Khổ | Tham chiếu | KQ |
|---|---|---|---|---|---|
| TH01-16 | **Đổi vai trò.** Chủ → chi tiết NV → Đổi vai trò → chọn "Chủ cửa hàng" → Tiếp tục → Xác nhận thay đổi | Sheet xác nhận ghi "Vai trò … → …" và "Vai trò là nhãn công việc; quyền nghiệp vụ của thành viên không thay đổi.", **không** có danh sách quyền thêm/gỡ. NV vẫn không phải Owner: vẫn không vào được Người dùng / Hồ sơ tổ chức. Đổi lại về Nhân viên bán hàng | Chung | BR-36, BR-55, US-06.5 | ✅ |
| TH01-17 | **Tạm ngừng rồi kích hoạt lại.** NV đang mở app. Chủ tạm ngừng NV → NV mở một màn có tải dữ liệu (vd Sản phẩm) / mở lại app. Chủ kích hoạt lại → NV bấm "Kiểm tra lại" | Sau tạm ngừng, thao tác kế tiếp của NV bị chặn và app đưa về màn "Bạn đã bị tạm ngừng truy cập" có tên tổ chức, nút "Kiểm tra lại" / "Đăng xuất" (app kiểm lại tối đa 30 giây một lần, nên nếu chưa chuyển thì thử lại sau 30 giây). Kích hoạt lại thì NV dùng lại được với vai trò cũ | Chung | BR-34, BR-54, US-06.6 | ✅ |
| TH01-18 | **Không thao tác được lên Owner.** Chủ mở chi tiết chính mình | Không có "Tạm ngừng" / "Loại khỏi tổ chức" | Chung | BR-31 | ✅ |
| TH01-19 | **Loại rồi mời lại.** Chủ loại NV → NV mở app (chạy TH01-15 ở đây). Chủ mời lại NV → NV ở màn "chưa thuộc tổ chức nào" bấm "Nhập mã lời mời" → mã mới → Xác nhận → đăng nhập lại | NV vào màn "chưa thuộc tổ chức nào". Mời lại chấp nhận được, **không lỗi**; danh sách thành viên chỉ có 1 dòng của NV, trạng thái Hoạt động. (Phần "đơn NV tạo trước đó vẫn còn" chỉ kiểm được nếu chạy lại ca này sau TH-05) | Chung | BR-33, BR-44, KI-02 | ✅ |
| TH01-20 | **NV không vào được phần quản trị.** Đăng nhập NV → Thêm | Không thấy mục "Người dùng & vai trò" (chứa Hồ sơ tổ chức, Người dùng, Vai trò, Lịch sử quản trị); gõ thẳng URL `/more/users-and-roles` trên web thì không hiện mục nào, mở thẳng `/more/users` không tải được dữ liệu (server từ chối). Vẫn dùng được Sản phẩm, KH & NCC, Bán hàng… | Chung | BR-51, BR-52, 6.4 | ✅ |

## E. Hồ sơ tổ chức & lịch sử quản trị

| Mã | Ca & bước | Kỳ vọng | Khổ | Tham chiếu | KQ |
|---|---|---|---|---|---|
| TH01-21 | **Hồ sơ pháp lý.** Chủ → Thêm → Người dùng & vai trò → Hồ sơ tổ chức: xem khối "Hồ sơ pháp lý" khi chưa có → nhập loại chủ thể, MST sai dạng (9 số; 11 số) → gõ liền `0123456789001` → lưu. Sửa thông tin tổ chức (tên hiển thị, SĐT) | Chưa có hồ sơ: lời nhắc nằm trong khối, không có banner đầu màn, Trang chủ không nhắc. MST sai bị chặn; gõ liền 13 số thì ô tự thêm gạch thành `0123456789-001`, lưu xong vẫn giữ dấu gạch. Sửa thông tin lưu được | Chung | BR-14, BR-20…23, US-05.1…05.3 | ✅ |
| TH01-22 | **Lịch sử quản trị.** Chủ → Thêm → Người dùng & vai trò → Lịch sử quản trị → mở các dòng của TH01-10…19 | Có dòng mời, gửi lại, thu hồi (kèm lý do), đổi vai trò (trước/sau), tạm ngừng, kích hoạt, loại. Người thực hiện hiện bằng tên, không phải mã. Không có chữ kỹ thuật ("Membership", "Phiên bản dữ liệu") | Chung | US-07.2, KI-14 | ✅ |
