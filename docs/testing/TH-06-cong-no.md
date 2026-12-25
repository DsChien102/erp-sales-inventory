# TH-06 — Công nợ phải thu

Đặc tả: [TH-06](../requirements/TH-06-cong-no.md).

## Cách làm

1. Chạy trên **web**, tài khoản **Chủ**, đúng thứ tự từ trên xuống (ca sau dùng số của ca trước). Xong lượt web mới chạy lại trên iPhone; khi đó Claude tính lại số.
2. Làm đúng các **Bước**, so với phần **Phải thấy**. Số in đậm là số cần nhìn kỹ.
3. Báo Claude: `01 ok` hoặc `04 lỗi: thấy …` (kèm ảnh). Claude đọc Dev theo mục **Claude kiểm DB** rồi ghi KQ.
4. Lần thu tiền **không sửa, không xoá được**. Bấm nhầm số thì báo ngay, đừng tự bù.
5. Làm **CB-2, 01, 02 trong cùng một ngày**, vì số ngày quá hạn tăng theo ngày. Qua ngày khác thì báo Claude tính lại.

Màn công nợ ghi tiền dạng `18.000.000 ₫`, màn bán hàng ghi `18.000.000đ`. Khác ký hiệu không phải lỗi.

Trên web, trang Công nợ có hai cột: trái là danh sách khách, phải là công nợ của khách đang chọn.

KQ: `☐` chưa chạy · `✅` đạt · `❌` lỗi · `⏭` bỏ qua.

**Đơn dùng trong file này**

| Mã đơn | Khách | Hàng | Tổng | Trả lúc bán | Còn nợ |
|---|---|---|---:|---:|---:|
| `DH202612220001` | Khách công nợ | Hàng công nợ × 8 | 4.000.000 | 0 | 4.000.000 |
| `DH202612220002` | Khách công nợ | Hàng công nợ × 20 | 10.000.000 | 2.000.000 | 8.000.000 |
| `DH202612220004` | Khách công nợ | Hàng công nợ × 12 | 6.000.000 | 0 | 6.000.000 |
| `DH202612210004` | Anh Tuấn | Hàng công nợ × 2 | 1.000.000 | 400.000 | 600.000 |
| `DH202612210005` | Anh Tuấn | Vòng cổ × 2, đã đổi/trả | 82.000 | 65.000 | 17.000 |
| `DH202612210002` | Khách lẻ | đã đổi sang Dây dắt × 36 | 468.000 | 468.000 | 0 |

> `DH202612220003` là đơn tạo nhầm, đã huỷ, không dùng.

**Số nợ phải có sau từng ca** (ca không có trong bảng thì không đổi; số ban đầu đã đọc lại trên Dev ngày 22/12/2026)

| Sau ca | `DH202612220001` | `DH202612220002` | `DH202612220004` | Khách công nợ | Anh Tuấn | Tồn Hàng công nợ |
|---|---:|---:|---:|---:|---:|---:|
| Trước khi bắt đầu | – | – | – | – | 617.000 | 118 |
| CB-1 | 4.000.000 | 8.000.000 | 6.000.000 | 18.000.000 | 617.000 | 78 |
| 03 | 0 | 2.000.000 | 6.000.000 | 8.000.000 | 617.000 | 78 |
| 04 | 0 | 1.500.000 | 6.000.000 | 7.500.000 | 617.000 | 79 |
| 05 | 0 | 1.500.000 | 5.000.000 | 6.500.000 | 617.000 | 81 |
| 06 | 0 | 1.500.000 | 5.000.000 | 6.500.000 | 617.000 | 82 |
| 07 | 0 | 0 | 0 | 0 | 617.000 | 82 |
| 09 | 0 | 0 | 0 | 0 | 317.000 | 82 |
| 10 | 0 | 0 | 0 | 0 | 300.000 | 82 |
| 11 | 0 | 0 | 0 | 0 | 200.000 | 82 |

## Chuẩn bị

### CB-1 — Tạo khách và ba đơn nợ

**KQ:** ✅ 22/12/2026 (web). `DH202612220003` là đơn tạo nhầm (gõ 12 vào ô giảm giá), đã huỷ, không dùng.

**Bước**

1. Đối tác → **Thêm KH & NCC** → tạo khách **cá nhân**, vai trò khách hàng, tên `Khách công nợ`, SĐT `0900000006`.
2. `DH202612220001`: Tạo đơn bán hàng → chọn **Khách công nợ** → **Hàng công nợ** × `8` → Thanh toán → **0%** → chọn ngày hẹn bất kỳ từ hôm nay → Tiếp tục → Xác nhận hoàn tất đơn.
3. `DH202612220002`: làm như trên với số lượng `20`; ở Thanh toán để **Tiền mặt**, gõ số tiền `2000000`, chọn ngày hẹn.
4. `DH202612220004`: số lượng `12`, trả **0%**, chọn ngày hẹn.

Phải tạo đúng thứ tự trên, vì app trừ tiền vào đơn **cũ trước**. Xong báo Claude `CB-1 xong`.

**Claude kiểm DB:** Ba đơn đúng số nợ ở bảng trên, tồn 118 → **78**; điền mã đơn thật vào file và vào câu SQL của CB-2.

### CB-2 — Lùi ngày hẹn

**KQ:** ✅ 22/12/2026

App không cho chọn ngày hẹn trong quá khứ, nên phải sửa thẳng ngày hẹn trên Dev để có đơn quá hạn. Đơn `DH202612210004` của Anh Tuấn cũng được dời về hôm nay để thử nhãn "Đến hạn hôm nay". Claude đưa câu SQL đã điền mã đơn, bạn dán vào SQL Editor của project **Dev** (`pzlsjedtsntkarkivhve`) rồi chạy.

| Đơn | Ngày hẹn mới |
|---|---|
| `DH202612220001` | hôm nay − 8 |
| `DH202612220002` | hôm nay − 3 |
| `DH202612220004` | hôm nay + 12 |
| `DH202612210004` | hôm nay |

```sql
update receivable.sales_order_settlements s
set payment_due_date = (now() at time zone 'Asia/Ho_Chi_Minh')::date + d.offset_days
from sales.sales_orders o
join (values ('DH202612220001', -8), ('DH202612220002', -3), ('DH202612220004', 12),
             ('DH202612210004', 0)) as d(order_code, offset_days)
  on d.order_code = o.order_code
where s.sales_order_id = o.id and s.tenant_id = o.tenant_id
  and o.tenant_id = 'bdfd60eb-0417-4321-b49d-ac3b596b9181'
returning o.order_code, s.payment_due_date;
```

**Phải thấy:** kết quả đúng **4 dòng**.

## A. Kịch bản đầu – cuối với "Khách công nợ"

### TH06-01 — Danh sách khách còn nợ

**KQ:** ✅ 22/12/2026 (web)

**Bước**

1. Quản lý → **Công nợ phải thu** (đang mở sẵn thì tải lại trang).
2. Đọc hai số ở đầu trang và thứ tự khách.
3. Bấm khối **Quá hạn**.
4. Bấm khối đó lần nữa.

**Phải thấy** (làm cùng ngày với CB-2)

- Khối **Quá hạn**: **12.000.000đ**, 1 khách, lâu nhất **8 ngày**.
- **Tổng còn phải thu**: **18.617.000đ**, 2 khách.
- **Khách công nợ** đứng trên Anh Tuấn: 18.000.000đ, 3 đơn, nhãn đỏ **"Quá hạn 8 ngày"** có biểu tượng. Anh Tuấn: 617.000đ, "Đến hạn hôm nay".
- Bước 3: khối có viền đậm và chữ **"Xem tất cả"**; chỉ còn Khách công nợ, dòng **"Quá hạn 8 ngày · 12.000.000đ"**, chữ "Đang hiển thị 1 / 2 khách". Hai số đầu trang **không đổi**.
- Bước 4: hiện lại đủ 2 khách.
- Không có Khách lẻ trong danh sách.

> Làm sau ngày chạy CB-2: `DH202612210004` cũng thành quá hạn, nên khối Quá hạn là 12.600.000đ, 2 khách, và bấm lọc vẫn thấy cả hai khách.

**Claude kiểm DB:** Tổng nợ và tổng quá hạn tính lại từ các đơn khớp hai số đầu trang.  
_Tham chiếu: BR-10, BR-11, BR-30, US-01.2_

### TH06-02 — Công nợ của một khách

**KQ:** ✅ 22/12/2026 (web)

**Bước**

1. Từ danh sách, bấm **Khách công nợ**.
2. Đọc danh sách đơn còn nợ từ trên xuống.
3. Đối tác → mở hồ sơ Khách công nợ, xem khối **Công nợ**.

**Phải thấy**

- Đầu trang: còn nợ **18.000.000đ**, "3 đơn · **2 quá hạn**".
- Đơn xếp cũ trước: `DH202612220001` (4.000.000đ, Quá hạn 8 ngày) → `DH202612220002` (tổng 10.000.000đ, còn 8.000.000đ, Quá hạn 3 ngày) → `DH202612220004` (6.000.000đ, "Hẹn dd/MM").
- Lịch sử thu & cấn trừ: có **một** dòng **"Thu 2.000.000 · `DH202612220002`"** (tiền trả lúc bán `DH202612220002`). `DH202612220001` và `DH202612220004` chưa trả đồng nào nên không có dòng.
- Hồ sơ khách cũng ghi 18.000.000đ, 3 đơn, "Quá hạn 8 ngày".

**Claude kiểm DB:** Không có gì mới được ghi.  
_Tham chiếu: BR-12, BR-30_

### TH06-03 — Thu gộp 10.000.000 cho hai đơn

**KQ:** ✅ 22/12/2026 (web). Hai đơn chưa từng có phiếu bán hàng nên phiếu sinh ra là bản 1; việc thay phiếu cũ kiểm ở ca 04.

**Bước**

1. Ở công nợ của Khách công nợ, bấm **Thu tiền**.
2. Tick `DH202612220001` và `DH202612220002`. Xem số tiền tự điền.
3. Sửa số tiền thành `10000000`, giữ **Tiền mặt**.
4. Bấm **Xác nhận thu** → đọc phần "Sẽ trừ vào" → **Xác nhận**.

**Phải thấy**

- Mới mở: chưa tick đơn nào, ô số trống, nút **Xác nhận thu** mờ.
- Bước 2: tự điền **12.000.000**; `DH202612220004` ghi "Không thu".
- Bước 3: `DH202612220001` "Trừ 4.000.000 → **hết nợ**", `DH202612220002` "Trừ 6.000.000 → **còn 2.000.000**"; "Khách còn nợ sau khi thu" **8.000.000đ**.
- Bước 4: báo "Đã thu 10.000.000đ từ Khách công nợ". Còn nợ **8.000.000đ**; `DH202612220001` biến khỏi danh sách.
- Lịch sử có thêm **một** dòng ở trên cùng: "Thu 10.000.000 · Tiền mặt", "Vào: DH202612220001 4.000.000, DH202612220002 6.000.000". Dòng 2.000.000 lúc bán vẫn nằm dưới.

**Claude kiểm DB:** 1 lần thu, 2 giao dịch tiền mặt (4.000.000 và 6.000.000); `DH202612220001` nợ 0, `DH202612220002` nợ 2.000.000; ngày hẹn không đổi; hai đơn có phiếu bán hàng phiên bản mới.  
_Tham chiếu: BR-03…06, BR-09_

### TH06-04 — Trả hàng đơn đã trả đủ, cấn trừ sang đơn khác

**KQ:** ✅ 22/12/2026 (web), sau khi sửa lỗi: chi tiết đơn hiện sai Đã thanh toán / Còn phải thu khi đơn được thu nợ hoặc cấn trừ sau bán. DB đúng từ đầu.

**Bước**

1. Đơn hàng → mở `DH202612220001` → **Đổi/trả hàng**.
2. Hàng công nợ: số lượng trả `1` → **Tiếp tục**.
3. Ở Quyết toán, xem khối **Cấn trừ vào đơn khác**. **Giữ nguyên** các ô đã tick.
4. **Xác nhận đổi/trả** → đọc hộp xác nhận → xác nhận.
5. Mở chi tiết `DH202612220001` rồi `DH202612220002` → Thanh toán & công nợ → **Xem**.
6. Mở công nợ của Khách công nợ, xem lịch sử.

**Phải thấy**

- Bước 3: khách được hưởng **500.000đ**. `DH202612220002` "Trừ **500.000**", `DH202612220004` "Trừ **0**" (mờ), cả hai đang tick. Hoàn cho khách 0 và **không** hiện Phương thức hoàn.
- Bước 4: hộp xác nhận ghi cấn trừ 500.000đ vào `DH202612220002`.
- Bước 5: `DH202612220001` có giao dịch cấn trừ sang `DH202612220002`; `DH202612220002` có cấn trừ từ `DH202612220001` và còn nợ **1.500.000đ**.
- Bước 5, khối bên phải của chi tiết đơn: `DH202612220001` (Sau đổi/trả) Đã thanh toán **3.500.000đ**, Còn phải thu **0đ**; `DH202612220002` Đã thanh toán **8.500.000đ**, Còn phải thu **1.500.000đ**.
- Bước 6: dòng trên cùng "Cấn trừ 500.000 · từ trả hàng `DH202612220001` (phiếu DT…) sang `DH202612220002`".

**Claude kiểm DB:** 1 dòng cấn trừ `DH202612220001` → `DH202612220002` 500.000, không có tiền mặt ra; `DH202612220002` có phiếu bán hàng bản 2, bản 1 thành `superseded`; Khách công nợ còn 7.500.000; tồn 78 → **79**.  
_Tham chiếu: BR-20…25_

### TH06-05 — Trả hàng đơn còn nợ

**KQ:** ✅ 22/12/2026 (web)

**Bước**

1. Mở `DH202612220004` → **Đổi/trả hàng** → số lượng trả `2` → **Tiếp tục**.
2. Đọc phần quyết toán → **Xác nhận đổi/trả** → xác nhận.

**Phải thấy**

- Giảm nợ đơn này **1.000.000đ**. Không cấn trừ đồng nào sang đơn khác, không hoàn tiền.
- `DH202612220004` còn nợ **5.000.000đ**.

**Claude kiểm DB:** Không có giao dịch tiền hay cấn trừ mới; Khách công nợ còn 6.500.000; tồn 79 → **81**.  
_Tham chiếu: BR-21_

### TH06-06 — Bỏ chọn cấn trừ thì hoàn tiền

**KQ:** ✅ 22/12/2026 (web), sau khi sửa lỗi: đổi/trả lần hai trên cùng đơn báo "Đơn hàng đã thay đổi" ở màn Quyết toán, do app gửi version của phiếu thay cho version của đơn; đã sửa app.

**Bước**

1. Mở `DH202612220001` → **Đổi/trả hàng** → số lượng trả `1` → **Tiếp tục**.
2. Bỏ tick `DH202612220002`, xem số.
3. Bỏ tick luôn `DH202612220004`, xem số.
4. Phương thức hoàn: **Tiền mặt** → **Xác nhận đổi/trả** → xác nhận.

**Phải thấy**

- Bước 2: 500.000 dồn sang `DH202612220004`, hoàn cho khách vẫn 0.
- Bước 3: **Hoàn cho khách 500.000đ**, hiện Phương thức hoàn.
- Sau bước 4: `DH202612220002` vẫn nợ 1.500.000đ, `DH202612220004` vẫn nợ 5.000.000đ; lịch sử của khách có dòng "Hoàn 500.000 · `DH202612220001`".

**Claude kiểm DB:** `DH202612220001` có một khoản hoàn tiền mặt 500.000, không có cấn trừ mới; Khách công nợ vẫn 6.500.000; tồn 81 → **82**.  
_Tham chiếu: BR-23, BR-26_

### TH06-07 — Trả hết bằng ô "Tất cả đơn · trả hết"

**KQ:** ✅ 22/12/2026 (web)

**Bước**

1. Công nợ phải thu → **Khách công nợ** → **Thu tiền**.
2. Tick ô **"Tất cả đơn · trả hết"**.
3. Chọn **Chuyển khoản**, Mã giao dịch `FT006` → **Xác nhận thu** → **Xác nhận**.
4. Xem lại trang công nợ của khách và danh sách bên trái, rồi mở hồ sơ Khách công nợ.

**Phải thấy**

- Bước 2: tự điền **6.500.000**, cả `DH202612220002` và `DH202612220004` đều "hết nợ".
- Bước 4: trang công nợ của khách ghi "Không còn nợ", **không còn nút Thu tiền**, lịch sử có "Thu 6.500.000 · Chuyển khoản FT006".
- Khách công nợ **biến khỏi danh sách**; tổng còn phải thu **617.000đ**, 1 khách. Hồ sơ khách ghi **"Không còn nợ"**.

**Claude kiểm DB:** 1 lần thu 6.500.000 chuyển khoản, **mã FT006 được lưu**; `DH202612220002` +1.500.000, `DH202612220004` +5.000.000; cả ba đơn nợ 0.  
_Tham chiếu: BR-04, BR-05_

## B. Thu tiền: lỗi và trường hợp biên với Anh Tuấn

### TH06-08 — Số thu sai

**KQ:** ✅ 22/12/2026 (web)

**Bước**

1. Công nợ phải thu → **Anh Tuấn** → **Thu tiền**.
2. Tick `DH202612210005` (còn 17.000đ) → sửa số thành `0`.
3. Sửa số thành `17001`.
4. Bỏ tick đơn đó.
5. Tick lại, rồi bấm nút đóng (✕) → chọn **Ở lại**; bấm đóng lần nữa → **Bỏ**.

**Phải thấy**

- Bước 2: nút **Xác nhận thu** mờ.
- Bước 3: báo **"Số tiền vượt quá tổng còn nợ của các đơn đã chọn."**, nút mờ.
- Bước 4: ô số trống, có câu **"Chọn ít nhất một đơn để thu."**, nút mờ.
- Bước 5: hỏi **"Bỏ khoản thu đang nhập?"**.
- Phương thức chỉ có Tiền mặt và Chuyển khoản, **không** có "Kết hợp" hay "Cấn trừ".

**Claude kiểm DB:** Không có lần thu mới; Anh Tuấn vẫn nợ 617.000.  
_Tham chiếu: BR-03, BR-04_

### TH06-09 — Thu ít hơn tổng các đơn đã tick

**KQ:** ✅ 22/12/2026 (web)

**Bước**

1. **Thu tiền** của Anh Tuấn → tick `DH202612210005` **trước**, rồi tick `DH202612210004`.
2. Sửa số thành `300000` → **Xác nhận thu** → **Xác nhận**.

**Phải thấy**

- Bước 1: tự điền **617.000**.
- Bước 2: tiền vào đơn **cũ hơn** dù tick sau: `DH202612210004` "Trừ 300.000 → còn 300.000"; `DH202612210005` **"Chưa nhận"**, vẫn 17.000đ.

**Claude kiểm DB:** 1 lần thu, 1 giao dịch 300.000 ở `DH202612210004`; Anh Tuấn còn 317.000; ngày hẹn hai đơn không đổi.  
_Tham chiếu: BR-05, BR-09_

### TH06-10 — Nợ đổi khi đang mở màn thu

**KQ:** ✅ 22/12/2026 (web), theo xác nhận của người dùng; DB Dev lúc 14:09 chưa có dữ liệu của ca này.

Dùng hai tab trình duyệt (có iPhone thì tab 2 làm trên iPhone).

**Bước**

1. **Tab 1:** Anh Tuấn → **Thu tiền** → tick **"Tất cả đơn · trả hết"** (317.000). **Để nguyên đó.**
2. **Tab 2:** Anh Tuấn → **Thu tiền** → chỉ tick `DH202612210005` (17.000) → Tiền mặt → thu xong.
3. Quay lại **tab 1**, không tải lại trang → **Xác nhận thu** → **Xác nhận**.
4. Bấm **Tải lại** trong hộp báo, xem số nợ rồi thoát, không thu.

**Phải thấy**

- Bước 3: hộp **"Công nợ của khách vừa thay đổi. Hãy tải lại rồi thử lại."**, không báo đã thu.
- Bước 4: còn nợ **300.000đ**, 1 đơn.

**Claude kiểm DB:** Chỉ có **một** lần thu mới 17.000 (của tab 2); Anh Tuấn còn 300.000.  
_Tham chiếu: BR-06_

### TH06-11 — Khách ngừng hoạt động vẫn thu được

**KQ:** ✅ 22/12/2026 (web), theo xác nhận của người dùng; DB Dev lúc 14:09 chưa có dữ liệu của ca này.

**Bước**

1. Mở hồ sơ **Anh Tuấn** → **Thao tác** → **Ngừng hoạt động** → xác nhận.
2. Công nợ phải thu → **Anh Tuấn** → **Thu tiền** → tick `DH202612210004` → sửa số `100000` → **Xác nhận thu** → **Xác nhận**.
3. Mở lại hồ sơ Anh Tuấn → **Thao tác** → **Kích hoạt lại** → xác nhận. Tải lại trang công nợ.

**Phải thấy**

- Bước 2: tên khách có nhãn **"Ngừng hoạt động"** ở cả danh sách và trang công nợ; vẫn thu được. Còn nợ **200.000đ**.
- Bước 3: nhãn mất.

**Claude kiểm DB:** 1 lần thu 100.000; Anh Tuấn còn 200.000 và đang hoạt động.  
_Tham chiếu: BR-09_

### TH06-12 — Không sửa, không xoá được lần thu

**KQ:** ✅ 22/12/2026 (web), theo xác nhận của người dùng; lúc 14:09 DB Dev mới có một trong ba lần thu nợ (300.000).

**Bước**

1. Ở công nợ của Anh Tuấn, xem **Lịch sử thu & cấn trừ**.
2. Thử bấm vào từng dòng, tìm nút sửa / xoá / huỷ.

**Phải thấy**

- Đủ **sáu** dòng, **mới nhất ở trên**: ba lần thu nợ 100.000, 17.000, 300.000; khoản 5.000 thu khi đổi/trả đơn `DH202612210005`; rồi hai khoản trả khi mua: 60.000 (`DH202612210005`) và 400.000 (`DH202612210004`). Dòng nào cũng có phương thức, thời gian và người thu.
- Bấm vào dòng không mở gì.
- Không có nút sửa, xoá hay huỷ ở bất cứ đâu.

> Khoản **5.000đ** khách trả thêm khi đổi hàng ở TH05-26 trước đây bị thiếu; đã bổ sung 22/12/2026 (migration `20261222001`).

**Claude kiểm DB:** Ba lần thu còn nguyên.  
_Tham chiếu: BR-07_

## C. Lối vào, tìm kiếm, khách lẻ

### TH06-13 — Lối vào và tìm kiếm

**KQ:** ✅ 22/12/2026 (web), theo xác nhận của người dùng; ca này không ghi DB.

**Bước**

1. Hồ sơ **Anh Tuấn** → bấm khối **Công nợ** → quay lại bằng nút Back của trình duyệt (iPhone: ←).
2. Đơn hàng → mở `DH202612210004` → **Xem công nợ của khách** (iPhone: **Công nợ ›**) → quay lại như trên.
3. Quản lý (iPhone: Thêm) → **Công nợ phải thu** → tìm lần lượt `tuan`, `0912345678`, `zzz`.
4. Bấm **Xoá tìm kiếm**.

**Phải thấy**

- Bước 1, 2: mở đúng công nợ của Anh Tuấn; quay lại đúng màn vừa rời.
- Bước 3: `tuan` và số điện thoại ra Anh Tuấn; `zzz` báo **"Không tìm thấy khách phù hợp."**. Hai số đầu trang **không đổi** khi tìm.
- Bước 4: hiện lại Anh Tuấn.

> Gõ số liền nhau. Gõ có dấu cách (`0912 345 678`) thì không ra, giống tìm đối tác ở TH03-18.

**Claude kiểm DB:** Không có gì mới được ghi.  
_Tham chiếu: US-04.1, BR-10, BR-11_

### TH06-14 — Khách lẻ không có công nợ, không cấn trừ

**KQ:** ✅ 22/12/2026 (web), theo xác nhận của người dùng; DB Dev lúc 14:09 chưa có dữ liệu của ca này.

**Bước**

1. Mở `DH202612210002` (Khách lẻ) → **Đổi/trả hàng**.
2. Dây dắt (hàng đã đổi lần trước): số lượng trả `1` → **Tiếp tục**.
3. Phương thức hoàn: **Tiền mặt** → **Xác nhận đổi/trả** → xác nhận.
4. Mở Công nợ phải thu.

**Phải thấy**

- Bước 2: **không** có khối "Cấn trừ vào đơn khác", chỉ có Hoàn cho khách **13.000đ**.
- Chi tiết `DH202612210002` không có dòng "Xem công nợ của khách".
- Bước 4: không có Khách lẻ.

**Claude kiểm DB:** Một khoản hoàn tiền mặt 13.000, không có cấn trừ; tồn Dây dắt 0 → **1**.  
_Tham chiếu: BR-01, BR-20_
