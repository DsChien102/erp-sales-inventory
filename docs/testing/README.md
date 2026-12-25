# Kịch bản kiểm thử tay — ERP Mosaic Retail

> Lập 2026-12-19 cho bước "Người dùng test app trên Dev" ([PLAN](../PLAN.md)). Gồm luồng chính và các lỗi hay gặp. Mỗi ca dẫn về mã BR/US trong [docs/requirements](../requirements/).
> Chỗ đặc tả cũ đã bị theme sau thay, kịch bản theo theme sau, ví dụ: bán hàng trừ tồn (TH-07), đổi/trả khách được hưởng (TH-06). Phần đã bỏ không có ca.

## Các file

| File | Phạm vi | Số ca |
|---|---|---|
| [TH-01](TH-01-to-chuc-va-nguoi-dung.md) | Đăng ký, đăng nhập, lời mời, thành viên, hồ sơ tổ chức | 22 |
| [TH-02](TH-02-san-pham-va-gia-ban.md) | Sản phẩm, đơn vị, giá cơ sở, khung giá, thông tin bổ sung | 25 |
| [TH-03](TH-03-doi-tac.md) | KH & NCC, người liên hệ, chuyển thành tổ chức, xoá | 20 |
| [TH-04](TH-04-gia-rieng.md) | Giá riêng, giá sàn, ghi đè, lịch sử | 17 |
| [TH-05](TH-05-ban-hang.md) | Soạn đơn, nháp, thanh toán, VietQR, huỷ, đổi/trả, phiếu | 31 |
| [TH-06](TH-06-cong-no.md) | Công nợ, thu theo khách, cấn trừ | 14 (+ 2 bước chuẩn bị) |
| [TH-07](TH-07-kho.md) | Nhận hàng, tồn & lô, kiểm kê, giá vốn, ưu đãi NCC, báo cáo | 34 (+ 2 bước chuẩn bị) |
| [TH-08](TH-08-hoa-don-dien-tu.md) | Kết nối MISA, mẫu, điều kiện, xem trước | 11 |
| [AI](AI-tro-ly.md) | Hỏi Mosaic Retail (chỉ web) | 15 + 18 câu hỏi |

## Chuẩn bị

**Môi trường:** Dev (`pzlsjedtsntkarkivhve`), từ 2026-12-25 là database chính thức. Chỉ test trong tổ chức thử, không đụng dữ liệu của tổ chức khác.

**Tài khoản**

| Tên trong kịch bản | Là ai | Cách có |
|---|---|---|
| **Chủ** | Owner của tổ chức thử | Ca TH01-01: đăng ký bằng một email **chưa từng dùng** (mỗi người chỉ sở hữu 1 tổ chức) |
| **NV** | Nhân viên, vai trò Nhân viên bán hàng | Ca TH01-10: Chủ mời bằng email thứ hai |
| **Khách mời** | Người nhận lời mời thứ ba (để thu hồi, từ chối) | Email thứ ba |
| **Đăng ký dở** | Chỉ dùng ở TH01-04 (đăng ký bỏ dở rồi xác minh, tạo thêm một tổ chức) | Email thứ tư |

Cần mở được hộp thư của cả bốn email (mã OTP, mã lời mời).

**Khổ:** cột *Khổ* ghi `Chung` khi hai khổ làm như nhau. Ca nào khác nhau thì ghi 🌐 web (≥ 1024 px) / 📱 iPhone. Nên chạy hết một lượt trên web rồi chạy lại các ca có 📱 trên iPhone.

**Dữ liệu chung** (tạo trong lúc chạy, các file sau dùng lại tên này)

| Tên | Loại | Tạo ở |
|---|---|---|
| Thuốc tẩy giun | SP, SKU `TG-01`, barcode `8930000000017`, ĐVCS `viên`, quy đổi `hộp` = 10 viên, giá cơ sở 1.000 đ | TH02 |
| Vòng cổ, Dây dắt | SP không lô, ĐVCS `cái` | TH02 |
| Nobivac | SP có lô + bắt buộc HSD, ĐVCS `lọ`. **Chỉ dùng cho TH-07**, không bán/kiểm kê ở chỗ khác | TH07 (CB-1) |
| Hàng công nợ | SP `cái`, khung giá thủ công 500.000 đ | TH02 |
| Thuốc A, Thức ăn B, Sữa tắm C | SP `hộp`, dùng cho ưu đãi NCC | TH07 (CB-1) |
| Bát ăn | SP `cái`, dùng cho phiếu nhận và kiểm kê | TH07 (CB-1) |
| Khách công nợ | KH cá nhân, chỉ dùng cho TH-06 | TH06 |
| Khung giá cửa hàng | lãi 30 %, sàn 10 % | TH02 |
| Anh Tuấn | KH cá nhân, có SĐT | TH03 |
| Công ty ABC | KH tổ chức, có MST + địa chỉ hoá đơn | TH03 |
| NCC A | NCC tổ chức | TH03 |
| NCC B, NCC C | NCC tổ chức; mỗi NCC chỉ có một chương trình ưu đãi đang chạy nên cần ba NCC | TH07 (CB-1) |

## Thứ tự chạy

Thứ tự chạy khác thứ tự file, vì bán hàng cần tồn kho từ phiếu nhận:

1. TH-01 (đăng ký, mời NV)
2. TH-02 (tạo sản phẩm, khung giá)
3. TH-03 (khách, NCC)
4. TH-04 (giá riêng)
5. `supabase/snippets/seed_th05_dev.sql` (sản phẩm và phiếu nhận để có tồn bán hàng)
6. TH-05 (bán hàng)
7. TH-06 (công nợ)
8. TH-08 (HĐĐT, **chỉ tới xem trước**)
9. AI (lịch sử bán mô phỏng đã nạp vào "Đất" 25/12/2026 bằng `scripts/ai/seed_demo_sales.sql`, nên số của TH-05…07 lượt iPhone phải tính lại)
10. TH-07 cả file, bắt đầu từ CB-1 (`supabase/snippets/seed_th07_dev.sql`); xong ca G06 trước hết 31/12/2026

## Lưu ý cố định

- **HĐĐT:** Dev dùng tài khoản MISA thật. `MISA_MEINVOICE_PUBLISH_ENABLED=false`, nên **không bấm phát hành / gửi email** ở bất kỳ ca nào.
- **Giá vốn:** phương pháp giá vốn bị khoá sau lần công bố đầu (`COST_POLICY_LOCKED`). Kịch bản chọn **Bình quân cuối kỳ (PERIODIC)** để thấy dòng điều chỉnh. Chốt kỳ tháng chỉ chạy được khi tháng đã hết, nên dùng **Cập nhật giữa kỳ**.
- **SQL dựng dữ liệu:** vài ca cần dữ liệu không tạo được qua app (ngày hẹn trong quá khứ, lô hết hạn). Các ca đó có sẵn câu SQL. **Bạn tự chạy** trong SQL Editor của Dev, chỉ trên tổ chức thử.
- **Ngoài phạm vi:** chuyển Owner, khôi phục sản phẩm, nhập Excel giá riêng, thu tiền ở chi tiết đơn, giữ hàng/bàn giao, trả NCC, tồn đầu kỳ.

## Ghi kết quả

Cột **KQ**: `☐` chưa chạy · `✅` đạt · `❌` lỗi · `⏭` bỏ qua (ghi lý do).

Khi có lỗi, báo theo mẫu:

```text
Ca: TH05-14 · Khổ: 📱 · Tài khoản: Chủ
Bước: …
Thấy: … (ảnh chụp nếu là giao diện)
Mong đợi: … (cột Kỳ vọng)
```
