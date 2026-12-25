# TH-08 — Hoá đơn điện tử

Đặc tả: [TH-08](../requirements/TH-08-hoa-don-dien-tu.md). Vận hành: [RUNBOOK-einvoice](../operations/RUNBOOK-einvoice.md). Tài khoản Chủ.

**Trạng thái:** 🌐 web ✅ xong 2026-12-23 (người dùng xác nhận) · 📱 iPhone còn TH08-01, 07, 10, 11, 12.

> ⚠️ **Chỉ tới bước xem trước.** Dev dùng tài khoản MISA **thật** (MISA đã bỏ môi trường thử). Phải giữ `MISA_MEINVOICE_PUBLISH_ENABLED=false` và `MISA_MEINVOICE_EMAIL_DELIVERY_ENABLED=false`. Không bật hai cờ này để test.
>
> **Hai tổ chức:**
> - **Tổ chức thử** (MST giả từ TH01-21): dùng cho các ca "chưa sẵn sàng" (phần A).
> - **Tổ chức Dev đã kết nối MISA** (MST khớp tài khoản MISA): dùng cho kết nối, mẫu và xem trước (phần B, C). Cần các đơn hoàn tất: một đơn khách lẻ, một đơn khách tổ chức đủ MST + địa chỉ, một đơn khách tổ chức thiếu MST, một đơn đã huỷ, một đơn đã trả toàn bộ. Bán hàng trừ tồn, nên nhận hàng trước nếu tổ chức chưa có tồn. **Kiểm "Tự động phát hành" đang tắt trước khi bán** (tổng quan, mục Tự động hóa hiện "Phát hành thủ công · …").

## A. Thiết lập, tổ chức thử (chưa sẵn sàng)

| Mã | Ca & bước | Kỳ vọng | Khổ | Tham chiếu | KQ |
|---|---|---|---|---|---|
| TH08-01 | **Tổng quan khi chưa sẵn sàng.** 📱 Thêm → Thiết lập → Thiết lập hóa đơn điện tử; 🌐 menu Quản lý → Thiết lập → Thiết lập hóa đơn điện tử | Khối "Chưa sẵn sàng phát hành", "Còn N điều kiện cần hoàn tất…", nút "Xem và hoàn tất". Mục Kết nối MISA: chưa kết nối; Cấu hình phát hành: "Chưa chọn mẫu hóa đơn mặc định" | 🌐 một trang danh sách – chi tiết; 📱 nhóm kiểu iOS | BR-10, HD-01 | 🌐 ✅ · 📱 ☐ |
| TH08-02 | **Form kết nối.** Kết nối MISA: xem MST đơn vị phát hành; bỏ trống tài khoản / mật khẩu → Kết nối | MST chỉ đọc, lấy từ hồ sơ pháp lý. "Vui lòng nhập tài khoản MISA" / "Vui lòng nhập mật khẩu MISA", không gửi đi. **Không nhập tài khoản thật ở tổ chức thử** | Chung | BR-02, US-01.1 AC-02 | ✅ |
| TH08-03 | **Dòng HĐĐT trên đơn khi chưa kết nối.** Mở chi tiết một đơn hoàn tất → bấm dòng "Hóa đơn điện tử" | "Chưa phát hành". Trong sheet, mục phát hành **và** xem trước đều mờ, phụ đề "Chưa kết nối MISA meInvoice"; "Gửi hóa đơn" mờ, nhãn "Chưa gửi" | 🌐 HD-07 web | US-02.1 FR-05 | ✅ |

## B. Thiết lập, tổ chức Dev đã kết nối

| Mã | Ca & bước | Kỳ vọng | Khổ | Tham chiếu | KQ |
|---|---|---|---|---|---|
| TH08-05 | **Trạng thái đã kết nối.** Thiết lập hóa đơn điện tử → Kết nối MISA | "Đã kết nối", tài khoản đã che (`ab***@x.vn`), MST, "Cập nhật gần nhất: hh:mm, dd/mm/yyyy". **Không bấm Ngắt kết nối / Kết nối lại.** Không có chỗ nào hiện mật khẩu, AppID, token | Chung | BR-02, BR-04 | ✅ |
| TH08-06 | **Mẫu hoá đơn mặc định (chỉ xem).** Cấu hình phát hành → mở danh sách mẫu → giữ mẫu đang dùng, **không lưu mẫu khác** | Chỉ chọn được mẫu MISA trả về; không có ô nhập tay mẫu số / ký hiệu / hình thức ký. Tổng quan hiện "<ký hiệu> · Có mã của cơ quan thuế" và "Sẵn sàng phát hành" | Chung | BR-06…08, BR-10 | ✅ |
| TH08-07 | **Tự động hoá.** Ở **tổ chức thử** (chưa kết nối): Tự động hóa → thử bật "Tự động phát hành"; bật/tắt "Tự động gửi email" → Lưu; mở cùng màn trên máy thứ hai (mở trước khi máy một lưu) → đổi → Lưu. Ở tổ chức thật chỉ mở màn xem, **không đổi cờ** | "Tự động phát hành" bị khoá khi chưa sẵn sàng, ghi chú "Cần kết nối MISA và chọn mẫu hóa đơn trước. Hoàn tất ›". "Tự động gửi email" lưu được, toast "Đã lưu chính sách tự động"; tổng quan đổi phụ đề "Phát hành thủ công · Gửi email tự động/thủ công". Máy lưu sau: toast "Thiết lập đã thay đổi" + "Tải lại". Tắt "Tự động gửi email" khi xong | 🌐 + 📱 | BR-09 | 🌐 ✅ · 📱 ☐ |

## C. Điều kiện & xem trước trên đơn

| Mã | Ca & bước | Kỳ vọng | Khổ | Tham chiếu | KQ |
|---|---|---|---|---|---|
| TH08-08 | **Xem trước đơn khách lẻ.** Chi tiết đơn khách lẻ → dòng HĐĐT → "Kiểm tra & xem trước" | Sheet giữ mở, mục xem trước hiện vòng xoay, mục phát hành mờ. Trình duyệt mở bản xem trước MISA, người mua "Bán cho người tiêu dùng". Dòng HĐĐT vẫn "Chưa phát hành" | 🌐 HD-07 web | US-02.1 AC-01, 2.4 | ✅ |
| TH08-09 | **Xem trước khách tổ chức đủ thông tin.** Đơn Công ty ABC (MST + địa chỉ ở hồ sơ, đơn có thể trống) | Bản xem trước có tên, MST, địa chỉ lấy từ hồ sơ khách cho trường đơn còn trống; số tiền khớp đơn, thuế KCT | Chung | US-02.1 AC-03, BR-18 | ✅ |
| TH08-10 | **Khách tổ chức thiếu MST.** Đơn của khách tổ chức không MST **ở tổ chức Dev** (khách TH05-10 nằm ở tổ chức nào thì dùng ở đó; nếu là tổ chức thử thì tạo khách + đơn mới ở Dev) → dòng HĐĐT → "Cập nhật" | Phụ đề dòng "Chưa đủ thông tin". Sheet: banner một dòng "Chưa đủ thông tin để phát hành"; phát hành mờ ("Cần bổ sung đủ thông tin"), xem trước mờ ("Cần bổ sung thông tin khách trước khi xem trước"). "Cập nhật" (📱) / "Cập nhật khách hàng" (🌐) mở màn sửa đối tác. Thêm MST + địa chỉ → quay lại → xem trước được | Chung | BR-16, US-02.1 FR-04 | 🌐 ✅ · 📱 ☐ |
| TH08-11 | **Đơn không phát hành được.** Mở đơn đã huỷ. Mở đơn đã trả toàn bộ → dòng HĐĐT → chỉ bấm "Kiểm tra & xem trước", **không bấm Phát hành** | Đơn huỷ: không có dòng "Hóa đơn điện tử" (khối chứng từ chỉ còn trả hàng / lịch sử). Đơn trả hết: dòng vẫn hiện, sheet không chặn sẵn; bấm xem trước bị máy chủ từ chối, toast "Đơn hàng đã trả hết hàng, không cần xuất hóa đơn.", không mở trình duyệt | Chung | BR-12, BR-13 | 🌐 ✅ · 📱 ☐ |
| TH08-12 | **Đóng sheet khi đang xem trước; hết lượt chờ.** Bấm xem trước rồi đóng sheet ngay. Nếu MISA chậm, chờ hết lượt | Đóng không lỗi, trạng thái đơn không đổi. Hết lượt: toast "Xem trước hóa đơn chưa sẵn sàng. Vui lòng thử lại sau ít giây." | Chung | US-02.1 FR-07, FR-08 | 🌐 ✅ (chưa gặp ca hết lượt chờ) · 📱 ☐ |

**Không có ca phát hành / gửi email.** `supabase secrets list` chỉ cho biết cờ có tồn tại, không cho thấy giá trị, nên không kiểm chắc được cờ đang tắt từ app. Bấm "Phát hành" khi cờ lỡ bật sẽ phát hành hoá đơn thật lên cơ quan thuế. Các luồng phát hành, đối soát, gửi email đã có test tự động (TH-08 mục 9.3).
