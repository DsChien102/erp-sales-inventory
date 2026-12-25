# TH-04 — Giá riêng

Đặc tả: [TH-04](../requirements/TH-04-chinh-sach-gia.md). Tài khoản Chủ (có quyền ghi đè giá sàn), trừ khi ghi khác.

Dữ liệu: "Thuốc tẩy giun" hộp niêm yết 13.000 / sàn 11.000, viên 1.300 / 1.100 (TH02-11); "Dây dắt" `cái` 13.000 / 11.000 (TH02-14); khách Anh Tuấn, Công ty ABC; Chị Lan đã ngừng hoạt động (TH03-15); NCC A.

**Dữ liệu để lại cho TH-05:** Anh Tuấn – Thuốc tẩy giun – `hộp` 12.000 đang áp dụng (TH05-05). Không tạo giá riêng Anh Tuấn – Vòng cổ (TH05-26) hay Công ty ABC – Vòng cổ (TH05-08).

## A. Tạo giá riêng

| Mã | Ca & bước | Kỳ vọng | Khổ | Tham chiếu | KQ |
|---|---|---|---|---|---|
| TH04-01 | **Tạo giá riêng.** Thêm → Giá riêng → Thêm giá riêng → khách Anh Tuấn, SP Thuốc tẩy giun, đơn vị `hộp`, giá 12.000, từ hôm nay, đến "Không giới hạn" → Lưu | Form hiện giá hiện tại 13.000, giá sàn 11.000, so với giá hiện tại −1.000 (−7,7 %), so với sàn +1.000. Lưu xong: "Đã tạo giá riêng thành công", mở chi tiết. Về danh sách có dòng "Đang áp dụng", nguồn "Tạo thủ công" | Chung | BR-01…05, 2.3, US-02.1…02.7 | ✅ |
| TH04-02 | **Ô chọn khách / đơn vị.** Form thêm: ô Khách hàng tìm "Lan" (Chị Lan, đã ngừng), "NCC A" (NCC thuần), "Tuấn". PCC Thuốc tẩy giun → tạm tắt đơn vị `lốc` (TH02-09) → form thêm, chọn Thuốc tẩy giun, xem danh sách đơn vị → bật lại `lốc` | Chị Lan, NCC A không có; Anh Tuấn có. Không gõ gì thì chỉ gợi ý khách cập nhật trong 30 ngày. Khi `lốc` tắt, danh sách đơn vị chỉ còn `viên`, `hộp` (web: mỗi dòng "Giá hiện tại · Giá sàn", `viên` có nhãn "Đơn vị cơ bản") | 🌐 hộp chọn; 📱 sheet "Chọn sản phẩm & đơn vị" | BR-04, BR-05, TH-03 BR-43, US-02.2 | ✅ |
| TH04-02b | **Đơn vị chưa có khung giá.** PCC Thuốc tẩy giun → Đơn vị đo lường → thêm `vỉ` = 5 viên, **không** đặt khung giá → form thêm giá riêng, Anh Tuấn, chọn Thuốc tẩy giun, xem đơn vị `vỉ`. Xong xoá `vỉ` (TH02-09 cho xoá đơn vị chưa có khung). Làm tương tự với một SP mới tạo chỉ có tên + ĐVCS, chưa nhập giá (khung giá chờ) | Dòng `vỉ` và đơn vị của SP mới mờ, bấm không chọn được (web: giá hiện tại / giá sàn "—"; iPhone: "Chưa có khung giá"). `viên`, `hộp` vẫn chọn bình thường | Chung | BR-05, US-02.2 AC-04, KI-16 | ✅ |
| TH04-03 | **Giá và hiệu lực sai.** Form thêm: (1) giá 0 → Lưu. (2) Chọn "Đến ngày" = hôm nay + 2, rồi đổi "Từ ngày" = hôm nay + 5 → Lưu. (3) Dán ghi chú dài hơn 500 ký tự | (1), (2) không lưu được. Ô chọn "Đến ngày" không cho chọn ngày trước "Từ ngày". (3) Ô ghi chú dừng ở 500 ký tự (đếm 500/500) | Chung | BR-02, BR-03, BR-06, US-02.3 AC-01, US-02.4 AC-01 | ✅ |
| TH04-04 | **Dưới giá sàn.** Công ty ABC, Thuốc tẩy giun `hộp`, giá 10.000 → Lưu → xác nhận dưới sàn | Trước khi lưu: so với sàn −1.000 (tô đỏ); web có banner "Giá riêng thấp hơn giá sàn", iPhone viền đỏ khối giá. Lưu: hỏi xác nhận rồi mới lưu. Chi tiết có khối/banner "Cần kiểm tra" bằng câu tiếng Việt. Danh sách có nhãn "Dưới giá sàn"; chip "Dưới giá sàn" thấy dòng này | Chung | BR-09, BR-10, BR-22, US-02.5 | ✅ |
| TH04-05 | **Ghi đè giá trùng.** Tạo lại Anh Tuấn – Thuốc tẩy giun – `hộp`, giá 11.500, từ hôm nay → Lưu → "Tự động ghi đè giá trùng?" → Ghi đè & Lưu. Sau đó chạy SQL ① bên dưới | Hộp xác nhận hiện giá đang trùng 12.000 (gạch ngang, nhãn "Đang áp dụng") → 11.500. Lưu xong danh sách chỉ còn 11.500, giá 12.000 biến mất (giá đã xoá không xem được trên app — KI-17). SQL ①: giá 12.000 có `status = deleted` và một dòng lịch sử `deleted`, `reason_code = AUTO_REPLACED_BY_RULE`, `replacement_rule_id` = id giá 11.500 | Chung | BR-13, BR-14, US-02.6 AC-03, KI-17 | ✅ |
| TH04-06 | **Chưa hiệu lực.** Anh Tuấn – Thuốc tẩy giun – `viên`, giá 1.200, từ ngày mai | Trạng thái "Chưa hiệu lực" | Chung | 2.2 | ✅ |

**SQL ①** (bạn tự chạy trong SQL Editor của Dev, chỉ đọc):

```sql
-- Tìm tenant_id của tổ chức thử: select id, display_name from iam.tenants order by created_at desc limit 5;
select r.rule_price_minor, r.status, a.activity_type,
       a.new_value ->> 'reason_code' as reason_code,
       a.new_value ->> 'replacement_rule_id' as replacement_rule_id,
       a.created_at
from pricing.customer_price_rules r
join pricing.customer_price_rule_activities a on a.customer_price_rule_id = r.id
where r.tenant_id = '<tenant_id tổ chức thử>'
  and r.customer_display_name_snapshot = 'Anh Tuấn'
  and r.unit_name_snapshot = 'hộp'
order by a.created_at;
```

## B. Chi tiết, sửa, tắt, bật lại

| Mã | Ca & bước | Kỳ vọng | Khổ | Tham chiếu | KQ |
|---|---|---|---|---|---|
| TH04-07 | **Chi tiết.** Mở giá 11.500 của Anh Tuấn (`hộp`) | Trạng thái, nguồn, khách + SĐT, SP, đơn vị. Giá niêm yết 13.000, giá sàn 11.000 (giá **hiện tại** của SP), chênh lệch −1.500 (−11,5 %) | 🌐 hộp trên bảng; 📱 màn riêng | US-03.1, 2.3 | ✅ |
| TH04-08 | **Sửa giá.** Chi tiết giá 11.500 → Sửa giá riêng → đổi giá thành 11.800 → Lưu → nhập lý do "Theo hợp đồng Q3" → Lưu thay đổi | Form sửa: khách, SP, đơn vị chỉ đọc, có "Cập nhật gần nhất — Cập nhật bởi: `<tên>`". Nút Lưu mờ khi chưa sửa. Hộp/sheet "Lưu thay đổi?" hiện trước → sau. "Đã cập nhật giá riêng"; danh sách hiện 11.800. Ghi chú không đổi; lý do nằm ở dòng lịch sử "Cập nhật" | Chung | BR-06, BR-16, US-02.8 | ✅ |
| TH04-09 | **Tắt rồi bật lại.** Giá 11.800 → Tắt giá riêng (nhập lý do) → Bật lại giá riêng | Tắt: "Đã tắt giá riêng", trạng thái "Đã tắt", chi tiết có "Thông tin tắt" (người tắt bằng tên, thời gian, lý do). Bật lại: sheet "Bật lại giá riêng?" có hiệu lực và lưu ý tự động ghi đè (xoá) giá trùng → "Bật lại giá riêng thành công", về "Đang áp dụng" | Chung | BR-17, BR-18, US-03.2, US-03.3 | ✅ |
| TH04-10 | **Ghi đè cả giá đã tắt.** Tắt giá 11.800 → tạo giá mới Anh Tuấn – Thuốc tẩy giun – `hộp` 12.000 từ hôm nay → đồng ý ghi đè → danh sách lọc trạng thái "Đã tắt" | Vẫn hỏi ghi đè (giá trùng hiện nhãn "Đã tắt"). Sau đó giá 11.800 không còn trong "Đã tắt" (bị xoá mềm, không bật lại được). Còn giá 12.000 "Đang áp dụng" — giữ cho TH-05 | Chung | BR-13, BR-14, US-02.6 AC-02 | ✅ |
| TH04-11 | **Bật lại khi đã hết hiệu lực.** Tạo Công ty ABC – Thuốc tẩy giun – `viên`, giá 1.250, từ hôm nay đến hôm nay → tắt (lý do "Thử hết hạn"). Chạy SQL ② để lùi hiệu lực về quá khứ (form không cho chọn ngày đã qua) → mở lại chi tiết → Bật lại giá riêng. Bấm "Sửa giá riêng", đổi "Đến ngày" thành "Không giới hạn" → lưu → bật lại | Lần bật đầu: "Không thể bật lại — Giá riêng đã hết hiệu lực, không thể bật lại." kèm nút "Sửa giá riêng". Sửa được khi đang tắt (vẫn "Đã tắt"). Sau khi sửa, bật lại thành công | Chung | BR-16, BR-18, US-03.3 FR-04, AC-01 | ✅ |
| TH04-12 | **Không có nút Xoá.** Xem chi tiết, chân hộp / mục "Nâng cao" | Không có thao tác xoá giá riêng | Chung | BR-19 | ✅ |

**SQL ②** (bạn tự chạy, sau khi đã tắt giá ở TH04-11):

```sql
update pricing.customer_price_rules
set effective_from = current_date - 2, effective_to = current_date - 1
where tenant_id = '<tenant_id tổ chức thử>'
  and customer_display_name_snapshot = 'Công ty ABC'
  and product_name_snapshot = 'Thuốc tẩy giun'
  and unit_name_snapshot = 'viên'
  and status = 'disabled';
```

## C. Danh sách & lịch sử

Lúc này có 4 giá riêng: Anh Tuấn `hộp` 12.000 và `viên` 1.200 (chưa hiệu lực), Công ty ABC `hộp` 10.000 (dưới sàn) và `viên` 1.250.

| Mã | Ca & bước | Kỳ vọng | Khổ | Tham chiếu | KQ |
|---|---|---|---|---|---|
| TH04-13 | **Tìm, lọc, sắp xếp.** Tìm "tuan", "thuoc tay", SKU `TG-01`, SĐT của Anh Tuấn; lọc từng trạng thái, "Dưới giá sàn", cập nhật Mọi lúc / 7 / 30 ngày; sắp xếp giá cao/thấp, tên khách A-Z/Z-A, cảnh báo trước | Tiêu đề "4 giá riêng". "Đang áp dụng": 3 dòng; "Chưa hiệu lực": Anh Tuấn `viên`; "Đã tắt", "Hết hiệu lực": trống; "Dưới giá sàn": Công ty ABC `hộp`. Bộ lọc nguồn chỉ có "Tạo thủ công" (không có "Nhập Excel"). Không có chữ "Nhớ giá" ở đâu cả | 🌐 bảng; 📱 chip + sheet | BR-21…24, BR-34 | ✅ |
| TH04-14 | **Lịch sử.** Chi tiết Công ty ABC `viên` (TH04-11) → Lịch sử → lọc theo loại, thời gian → mở một dòng | Đủ 4 loại: tạo, tắt (có lý do "Thử hết hạn"), cập nhật, bật lại. Người thực hiện hiện bằng tên. Chi tiết dòng hiện trước/sau | Chung | BR-36, BR-38, BR-39, EP-05 | ✅ |
| TH04-15 | **Giá sàn đổi sau khi lưu.** Đổi khung giá cửa hàng sàn 10 % → 0 % (TH-02, chọn **áp dụng** lên SP đã có giá) → xem lại giá 10.000 của Công ty ABC. Xong đặt lại sàn 10 %, cũng chọn áp dụng | Sàn hộp còn 10.000: giá 10.000 hết nhãn "Dưới giá sàn" ở danh sách, chip "Dưới giá sàn" không còn dòng này, chi tiết so với sàn = 0. Đặt lại 10 % thì nhãn quay lại | Chung | BR-22, 2.3 | ✅ |
| TH04-16 | **NV tạo giá dưới sàn.** Đăng nhập NV → tạo Công ty ABC – Dây dắt – `cái` giá 10.000 → xác nhận dưới sàn. Xong tắt giá này | Theo phân quyền hiện tại NV có mọi quyền pricing: làm giống Chủ (thấy giá sàn 11.000, lưu được sau khi xác nhận). Nếu NV thấy "Ẩn theo quyền" hoặc bị chặn "Giá nhập thấp hơn giá sàn quy định." thì ghi lại | Chung | BR-09, BR-11, 7.2 | ✅ |
