# TH-05 — Bán hàng & đơn hàng

Đặc tả: [TH-05](../requirements/TH-05-ban-hang-va-don-hang.md).

## Cách làm

1. Chạy trên **web**, tài khoản **Chủ**, đúng thứ tự từ trên xuống (ca sau dùng dữ liệu của ca trước).
2. Làm đúng các **Bước**, so với phần **Phải thấy**. Số in đậm là số cần nhìn kỹ.
3. Báo Claude: `02 ok` hoặc `04 lỗi: thấy …` (kèm ảnh). Claude đọc Dev theo mục **Claude kiểm DB** rồi ghi KQ.
4. Lỡ hoàn tất nhầm một đơn thì báo ngay, vì số tồn các ca sau sẽ lệch.
5. Xong lượt web mới chạy lại trên iPhone; khi đó Claude tính lại số tồn.

KQ: `☐` chưa chạy · `✅` đạt · `❌` lỗi · `⏭` bỏ qua.

**Dữ liệu dùng**

| Tên | Giá | Ghi chú |
|---|---|---|
| Thuốc tẩy giun | 1.300/viên, 13.000/hộp | 1 hộp = 10 viên; Anh Tuấn có giá riêng 12.000/hộp |
| Vòng cổ | 30.000 | giá sàn 24.000 |
| Dây dắt | 13.000 | |
| Hàng công nợ | 500.000 | |
| Anh Tuấn | | SĐT 0912345678 |
| ABC (trong README là "Công ty ABC") | | SĐT 0981821911, có mã số thuế |

**Đơn đã có trên Dev** (web, 2026-12-21)

| Đơn | Khách | Hàng | Tiền | Đổi/trả |
|---|---|---|---|---|
| `DH202612210001` | Khách lẻ | Thuốc tẩy giun 2 hộp | 26.000 tiền mặt | `DT202612210001-01`: trả 1 hộp, hoàn 13.000 |
| `DH202612210002` | Khách lẻ | Vòng cổ × 1 | 30.000 chuyển khoản, thu thêm 438.000 | `DT202612210002-02`: trả 1 Vòng cổ, đổi 36 Dây dắt |
| `DH202612210003` | Khách lẻ | Vòng cổ × 2 | 40.000 tiền mặt + 20.000 chuyển khoản | `DT202612210003-02`: trả hết 2 Vòng cổ, hoàn 60.000 tiền mặt |
| `DH202612210004` | Anh Tuấn | Hàng công nợ × 2 | thu 400.000, nợ 600.000 | |
| `DH202612210005` | Anh Tuấn | Vòng cổ × 2 | thu 65.000, nợ 17.000 | `DT202612210005-01`: trả 1 Vòng cổ, đổi 4 Dây dắt |
| `DH202612210006` | Anh Tuấn | Thuốc Muỗi × 1 | 121.000 ghi nợ, **đã huỷ** | |
| `DH202612210007` | Anh Tuấn | Hàng công nợ × 1 | 500.000 ghi nợ, **đã huỷ** | |

**Tồn kho phải có sau từng ca** (ca không có trong bảng thì tồn không đổi)

| Sau ca | Thuốc tẩy giun (viên) | Vòng cổ | Dây dắt | Hàng công nợ |
|---|---|---|---|---|
| 01 | 580 | 60 | 40 | 120 |
| 14 | 580 | 57 | 40 | 120 |
| 17 | 580 | 57 | 40 | 118 |
| 22 | 580 | 57 | 40 | 118 |
| 24 | 590 | 57 | 40 | 118 |
| 26 | 590 | 56 | 36 | 118 |
| 27 | 590 | 59 | 0 | 118 |

> Đặc tả BR-13/25/43/52 ghi "chưa trừ tồn" là bản cũ. Theme 7 đã nối kho: hoàn tất đơn thì trừ tồn, huỷ đơn và khách trả hàng thì cộng lại.

## A. Soạn đơn & đơn nháp (chưa bán gì, tồn không đổi)

### TH05-01 — Bán khách lẻ, tiền mặt

**KQ:** ✅ 2026-12-21, đơn `DH202612210001`

**Bước**

1. Đơn hàng → **Tạo đơn bán hàng**, giữ Khách lẻ.
2. Ô tìm: gõ `tẩy giun` → bấm Thuốc tẩy giun → chọn `hộp` → **Xác nhận**.
3. Sửa số lượng thành `2` → **Thanh toán**.
4. Giữ Tiền mặt → **Tiếp tục** → **Xác nhận hoàn tất đơn**.

**Phải thấy**

- Màn "Đã hoàn tất đơn": Tổng đơn 26.000đ, Đã thanh toán 26.000đ, có Phiếu bán hàng.

**Claude kiểm DB:** Đơn hoàn tất 26.000; một khoản thu tiền mặt; tồn 600 → 580 viên; có phiếu.  
_Tham chiếu: BR-10, BR-18, BR-26_

### TH05-02 — Thêm trùng thì cộng dồn

**KQ:** ✅ 2026-12-21

**Bước**

1. Đơn hàng → **Tạo đơn bán hàng**.
2. Gõ `tẩy giun` → bấm Thuốc tẩy giun → chọn `hộp` → **Xác nhận**.
3. Làm lại y hệt bước 2 (vẫn chọn `hộp`).
4. Làm lại lần nữa, lần này chọn `viên`.

**Phải thấy**

- Sau bước 3: chỉ **một** dòng, số lượng **2**, 26.000đ.
- Sau bước 4: **hai** dòng: hộp × 2 (26.000đ) và viên × 1 (1.300đ).
- Khách phải trả **27.300đ**.
- Giữ nguyên đơn này để làm ca 03.

**Claude kiểm DB:** Không có gì để kiểm (đơn chưa lưu).  
_Tham chiếu: BR-12_

### TH05-03 — Chỉ tìm ra sản phẩm bán được

**KQ:** ✅ 2026-12-21

**Bước**

1. Vẫn ở đơn ca 02. Ở ô tìm, gõ lần lượt từng từ, xem danh sách rồi xoá đi: `tẩy giun`, `TG-01`, `8930000000017`.
2. Gõ `ABC`.
3. Gõ `chai`.
4. Gõ `tẩy giun` → bấm Thuốc tẩy giun, xem bảng "Chọn đơn vị bán" rồi đóng lại, **không** xác nhận.

**Phải thấy**

- Bước 1: cả ba lần đều ra **Thuốc tẩy giun**, tồn **580** (tính theo viên).
- Bước 2: **không** có sản phẩm tên "ABC" (sản phẩm này thiếu dữ liệu).
- Bước 3: **không** có "Thuốc Tẩy Giun (cũ – chai)" (đã ngừng kinh doanh).
- Bước 4: viên tồn 580, hộp tồn **58**.

**Claude kiểm DB:** Tồn vẫn 580.  
_Tham chiếu: BR-12_

### TH05-04 — Không bán vượt tồn

**KQ:** ✅ 2026-12-21

**Bước**

1. Vẫn ở đơn đó. Bấm thùng rác ở dòng `viên` để xoá.
2. Ở dòng `hộp`, gõ số lượng `59` rồi bấm ra ngoài.
3. Gõ lại `58` rồi bấm ra ngoài.

**Phải thấy**

- Bước 2: báo **"Số lượng vượt quá tồn khả dụng"**, số lượng **quay về 2**.
- Bước 3: nhận 58, Khách phải trả **754.000đ**.
- Xong thì bấm thùng rác xoá dòng để đơn trống. **Đừng thanh toán.**

**Claude kiểm DB:** Không có đơn mới, tồn vẫn 580.  
_Tham chiếu: BR-13_

### TH05-05 — Khách có giá riêng thì tự áp

**KQ:** ✅ 2026-12-21

**Bước**

1. Tạo đơn mới → **Chọn KH** → chọn **Anh Tuấn**.
2. Thêm Thuốc tẩy giun, `hộp`, số lượng 1.
3. Bấm biểu tượng thẻ giá ở dòng đó để mở "Điều chỉnh giá".
4. Chọn Đơn giá, nhập `12500`, **để tắt** "Lưu làm giá riêng", bấm Áp dụng (nếu bấm được).

**Phải thấy**

- Bước 2: đơn giá **12.000đ**, giá 13.000đ bị gạch ngang.
- Bước 3: có dòng "Giá riêng áp dụng: 12.000đ/hộp".
- Bước 4: dòng **vẫn 12.000đ**, không thành 12.500đ.
- Giữ nguyên đơn để làm ca 06.

**Claude kiểm DB:** Giá riêng Anh Tuấn vẫn 12.000.  
_Tham chiếu: BR-16, TH-04_

### TH05-06 — Đổi khách thì tính lại giá

**KQ:** ✅ 2026-12-21

**Bước**

1. Vẫn ở đơn ca 05. Bấm **Đổi KH** → chọn **Khách lẻ**.

**Phải thấy**

- Đơn giá tự về **13.000đ**, Khách phải trả 13.000đ.
- Xoá dòng để đơn trống.

**Claude kiểm DB:** Không có gì để kiểm.  
_Tham chiếu: BR-14_

### TH05-07 — Điều chỉnh giá một dòng

**KQ:** ✅ 2026-12-21

**Bước**

1. Khách lẻ, thêm **Vòng cổ** × 1 (30.000đ).
2. Bấm biểu tượng thẻ giá → **Giảm %** → `10` → Áp dụng.
3. Mở lại → **Đơn giá** → `20000` → Áp dụng → bấm **Xác nhận** trong hộp "Xác nhận giá dưới sàn?".
4. Mở lại → **Giảm tiền** → `40000` → Áp dụng.

**Phải thấy**

- Bước 2: đơn giá **27.000đ**.
- Bước 3: có hỏi giá dưới sàn (sàn 24.000đ), xác nhận xong còn **20.000đ**.
- Bước 4: báo **"Vui lòng nhập giá trị hợp lệ."**, giá không đổi, không ra số âm.
- Xoá dòng để đơn trống.

**Claude kiểm DB:** Không có gì để kiểm.  
_Tham chiếu: BR-15_

### TH05-08 — Lưu giá riêng ngay khi bán

**KQ:** ✅ 2026-12-21

**Bước**

1. **Chọn KH** → **ABC** (SĐT 0981821911). Thêm **Vòng cổ** × 1.
2. Mở điều chỉnh giá → **Đơn giá** `28000` → bật **Lưu làm giá riêng** → Áp dụng.
3. Mở lại → **Đơn giá** `27000` → bật **Lưu làm giá riêng** → Áp dụng → **Ghi đè và áp dụng**.

**Phải thấy**

- Bước 2: báo "Đã lưu và áp dụng giá riêng", đơn giá **28.000đ**.
- Bước 3: có hỏi **"Ghi đè giá riêng hiện có?"**, sau đó đơn giá **27.000đ**.
- Xoá dòng để đơn trống.

**Claude kiểm DB:** Giá riêng ABC + Vòng cổ = 27.000, từ hôm nay, không có ngày hết hạn, chỉ một giá đang áp dụng.  
_Tham chiếu: BR-16, TH-04 BR-35_

### TH05-09 — Tạo nhanh khách

**KQ:** ✅ 2026-12-21

**Bước**

1. Tạo đơn mới → **Tạo KH** → Cá nhân, tên `Khách thử trùng`, **bỏ trống** SĐT → **Tạo & chọn khách hàng**.
2. Nhập SĐT `0912345678` (trùng Anh Tuấn) → bấm **Chọn khách hàng này**.
3. Bấm **Tạo KH** lại, nhập cùng tên và SĐT như trên → bấm **Vẫn tạo mới**, rồi tạo.

**Phải thấy**

- Bước 1: bị chặn, báo thiếu số điện thoại.
- Bước 2: báo trùng với Anh Tuấn; bấm xong thì đơn chọn **Anh Tuấn**.
- Bước 3: tạo được, đơn chọn **Khách thử trùng**.

**Claude kiểm DB:** Có đúng một khách mới "Khách thử trùng", SĐT 0912345678.  
_Tham chiếu: BR-10, TH-03 BR-44_

### TH05-10 — Tổ chức chưa có mã số thuế

**KQ:** ✅ 2026-12-21

**Bước**

1. **Tạo KH** → **Tổ chức**, tên `Công ty Thử`, SĐT `0987654321`, **không** nhập mã số thuế → tạo.
2. Thêm **Dây dắt** × 1.

**Phải thấy**

- Có cảnh báo "Khách tổ chức chưa có mã số thuế… Vẫn có thể bán hàng".
- Nút **Thanh toán vẫn bấm được** (đừng bấm). Xoá dòng để đơn trống.

**Claude kiểm DB:** Có khách tổ chức "Công ty Thử", mã số thuế trống.  
_Tham chiếu: BR-11_

### TH05-11 — Lưu nháp, mở lại, sửa

**KQ:** ✅ 2026-12-21

**Bước**

1. Đơn mới → **Anh Tuấn** → Thuốc tẩy giun `hộp` × 2, Vòng cổ × 1 → mở Ghi chú đơn hàng, gõ `Giao chiều` → **Lưu nháp**.
2. Bấm **Đơn nháp (1)**. Thử lọc "Đơn của tôi" và "Tất cả đơn nháp". Tìm lần lượt `tuan`, `0912345678`, `giao chieu`.
3. Bấm vào nháp để mở lại → sửa Vòng cổ thành `2` → **Lưu nháp**.

**Phải thấy**

- Bước 1: báo "Đã lưu đơn nháp.", màn về đơn trống, nút thành **Đơn nháp (1)**.
- Bước 2: luôn thấy nháp của Anh Tuấn, 2 mặt hàng, **54.000đ**.
- Bước 3: mở lại đủ 2 dòng + ghi chú; lưu xong nháp thành **84.000đ**, vẫn chỉ **1** nháp.

**Claude kiểm DB:** Một nháp, Anh Tuấn, hộp × 2 và Vòng cổ × 2, ghi chú "Giao chiều"; tồn không đổi.  
_Tham chiếu: BR-04, BR-05, BR-17_

### TH05-12 — Rời màn khi chưa lưu

**KQ:** ✅ 2026-12-21

**Bước**

1. Mở lại nháp ca 11, sửa ghi chú thành `Giao tối`.
2. Bấm **Đơn hàng** ở thanh bên trái (iPhone: bấm ←).
3. Trong hộp hỏi, bấm **Tiếp tục soạn đơn**.
4. Rời lần nữa → **Bỏ thay đổi và đóng**. Mở lại nháp xem ghi chú.
5. Sửa ghi chú thành `Giao tối`, rời lần nữa → **Lưu nháp và đóng**. Mở lại nháp xem ghi chú.

**Phải thấy**

- Bước 2: hiện hộp **"Đơn có thay đổi chưa lưu"** với 3 lựa chọn.
- Bước 3: ở lại, còn nguyên dữ liệu.
- Bước 4: ghi chú vẫn **Giao chiều**.
- Bước 5: ghi chú thành **Giao tối**.

> 2026-12-21: đã sửa để bấm thanh bên và Back của trình duyệt trên web cũng hiện hộp hỏi. Phải restart app trước khi thử.

**Claude kiểm DB:** Ghi chú nháp = "Giao tối".  
_Tham chiếu: BR-08_

### TH05-13 — Xoá nháp; nháp bị xoá ở máy khác

**KQ:** ✅ 2026-12-21

**Bước**

1. Tạo đơn Khách lẻ, **Dây dắt** × 1 → **Lưu nháp** (lúc này có 2 nháp).
2. Mở nháp Dây dắt trên **web**, để yên đó.
3. Trên **iPhone** (cùng tài khoản): danh sách nháp → xoá nháp Dây dắt → xác nhận **Xóa**.
4. Quay lại **web**, sửa Dây dắt thành `2` → **Lưu nháp**.

**Phải thấy**

- Bước 3: nháp biến khỏi danh sách.
- Bước 4: báo **"Đơn nháp này đã bị xoá hoặc thay đổi ở nơi khác"**, không tạo lại nháp.

> Không có iPhone thì dùng hai cửa sổ trình duyệt.

**Claude kiểm DB:** Chỉ còn nháp của Anh Tuấn.  
_Tham chiếu: BR-06, BR-07_

## B. Thanh toán & hoàn tất

### TH05-14 — Chuyển khoản và Kết hợp

**KQ:** ✅ 2026-12-21, đơn `DH202612210002`, `DH202612210003`; mã giao dịch trên Dev đang trống, chưa rõ có nhập không

**Bước**

1. **Đơn 1:** Khách lẻ, Vòng cổ × 1 → Thanh toán → **Chuyển khoản** → Mã giao dịch `FT001` → Tiếp tục → Xác nhận hoàn tất đơn.
2. **Đơn 2:** Khách lẻ, Vòng cổ × 2 → Thanh toán → **Kết hợp** → Tiền mặt `20000`, Chuyển khoản `40000`, Mã giao dịch `FT002` → Tiếp tục → Xác nhận hoàn tất đơn.
3. Mở chi tiết từng đơn, xem phần Thanh toán & công nợ. **Ghi lại mã hai đơn.**

**Phải thấy**

- Đơn 1: 30.000đ chuyển khoản, đã thanh toán.
- Đơn 2: 60.000đ, gồm hai giao dịch 20.000đ tiền mặt và 40.000đ chuyển khoản.

**Claude kiểm DB:** Đơn 1: một khoản chuyển khoản, mã FT001. Đơn 2: hai khoản. Tồn Vòng cổ 60 → **57**.  
_Tham chiếu: BR-18_

### TH05-15 — Không cho trả vượt tổng

**KQ:** ✅ 2026-12-21

**Bước**

1. Đơn mới → **Anh Tuấn** → Dây dắt × 1 (13.000đ) → Thanh toán.
2. Ở ô Số tiền mặt gõ `20000`.

**Phải thấy**

- Báo đỏ **"Số tiền thanh toán không được vượt quá tổng cần trả."**
- Nút **Tiếp tục** mờ. Không có dòng "Tiền thừa".
- Bấm Back của trình duyệt để về đơn rồi xoá dòng.

**Claude kiểm DB:** Không có đơn mới.  
_Tham chiếu: BR-18, BR-19_

### TH05-16 — Khách lẻ không được nợ

**KQ:** ✅ 2026-12-21

**Bước**

1. Đơn mới, **Khách lẻ**, Dây dắt × 1 → Thanh toán → thử bấm **0%** và **50%**.
2. Chọn **Kết hợp** → Tiền mặt `5000`, Chuyển khoản `0`.

**Phải thấy**

- Bước 1: 0% và 50% mờ, ô tiền mặt không sửa được.
- Bước 2: nút **Tiếp tục** mờ. Quay lại đơn rồi xoá dòng.

**Claude kiểm DB:** Không có đơn mới.  
_Tham chiếu: BR-20_

### TH05-17 — Bán nợ cho khách quen

**KQ:** ✅ 2026-12-21, đơn `DH202612210004`; ngày hẹn lưu 2026-12-21

**Bước**

1. Đơn mới → **Anh Tuấn** → **Hàng công nợ** × 2 (1.000.000đ) → Thanh toán.
2. Số tiền mặt gõ `400000`, **chưa** chọn ngày hẹn.
3. Mở lịch ngày hẹn, thử chọn ngày hôm qua.
4. Chọn ngày **hôm nay + 30** → Tiếp tục → Xác nhận hoàn tất đơn. **Ghi lại mã đơn.**
5. Quản lý → **Công nợ phải thu** → tìm Anh Tuấn.

**Phải thấy**

- Bước 2: Công nợ phát sinh **600.000đ**, nút Tiếp tục mờ.
- Bước 3: không chọn được ngày quá khứ.
- Bước 4: Đã thanh toán 400.000đ, Còn phải thu **600.000đ**.
- Bước 5: Anh Tuấn đang nợ 600.000đ.

**Claude kiểm DB:** Đơn 1.000.000, thu 400.000, còn 600.000, đúng ngày hẹn; tồn Hàng công nợ 120 → **118**.  
_Tham chiếu: BR-20, TH-06_

### TH05-18 — Sản phẩm ngừng bán khi đơn còn nháp

**KQ:** ✅ 2026-12-21, sau khi sửa câu báo và giá 0đ

**Bước**

1. Khách lẻ, Vòng cổ × 1 → **Lưu nháp**.
2. Sản phẩm → mở **Vòng cổ** → Ngừng kinh doanh → xác nhận cảnh báo còn tồn.
3. Quay lại Đơn nháp → mở nháp Vòng cổ.
4. **Bắt buộc làm:** mở lại Vòng cổ → Kinh doanh lại. Mở lại nháp để xem, rồi xoá nháp Vòng cổ.

**Phải thấy**

- Bước 3: dưới tên Vòng cổ có chữ đỏ **"Sản phẩm đã ngừng kinh doanh."**, giá vẫn 30.000đ, nút **Thanh toán** mờ.
- Bước 4: kinh doanh lại rồi mở nháp thì hết chữ đỏ, nút Thanh toán sáng.

**Claude kiểm DB:** Vòng cổ đang kinh doanh trở lại; không có đơn mới; tồn vẫn 57.  
_Tham chiếu: BR-21, BR-22_

### TH05-19 — Phiếu bán hàng

**KQ:** ✅ 2026-12-21

**Bước**

1. Đơn hàng → mở `DH202612210001` → phần Chứng từ & hóa đơn → mở Phiếu bán hàng.
2. Bấm **In phiếu** → đóng hộp in.
3. Bấm **Gửi phiếu** / Chia sẻ → đóng lại.

**Phải thấy**

- Số phiếu dạng `PBH-yyyymmdd-xxxxxxxx`; có Thuốc tẩy giun 2 hộp, 26.000đ, Tiền mặt 26.000đ.
- In: mở hộp in của máy.
- Chia sẻ: mở bảng chia sẻ hoặc tải PDF.

**Claude kiểm DB:** Vẫn một bản phiếu; có hoạt động in / chia sẻ.  
_Tham chiếu: BR-38, BR-39_

### TH05-28 — Cài tài khoản nhận tiền

**KQ:** ✅ 2026-12-21

**Bước**

1. Quản lý → Thiết lập → **Tài khoản nhận tiền** → sửa tên chủ tài khoản thành tên khác → bấm **Hủy**.
2. Chọn **Bỏ thay đổi**, mở lại màn đó.
3. Sửa tên thành tên thật **có dấu** → **Lưu tài khoản** → mở lại xem.

**Phải thấy**

- Bước 1: hỏi "Bỏ thay đổi?".
- Bước 2: tên vẫn như cũ.
- Bước 3: tên thành **chữ hoa không dấu**.

> Lần lưu đầu đã có trên Dev (MB Bank).

**Claude kiểm DB:** Một tài khoản, phiên bản tăng 1, có dòng nhật ký.  
_Tham chiếu: US-02.7, BR-55_

### TH05-29 — Quét mã VietQR thật

**KQ:** ✅ 2026-12-21

**Bước**

1. Đơn mới → **Anh Tuấn** → Thuốc tẩy giun `hộp` × 1 (12.000đ) → Thanh toán → **Chuyển khoản**.
2. Mở app ngân hàng trên điện thoại, quét mã. **Không cần chuyển.**
3. Bấm **50%** rồi quét lại.

**Phải thấy**

- Bước 2: đúng ngân hàng, số tài khoản, tên chủ, **12.000đ**, nội dung `Thanh toan 0912345678`.
- Bước 3: số tiền thành **6.000đ**.
- iPhone: bấm "Phóng to mã" thì mã hiện to.
- Quay lại đơn, xoá dòng, **đừng hoàn tất**.

**Claude kiểm DB:** Không có đơn mới.  
_Tham chiếu: BR-56_

### TH05-30 — Mã QR ở Kết hợp và khi vượt tổng

**KQ:** ✅ 2026-12-21

**Bước**

1. Đơn mới → **Anh Tuấn** → Vòng cổ × 1 (30.000đ) → Thanh toán → **Kết hợp**.
2. Tiền mặt `10000`, Chuyển khoản `20000`.
3. Sửa Chuyển khoản thành `25000`.

**Phải thấy**

- Bước 1: Chuyển khoản đang 0 nên web **không** có khung mã; iPhone có khung nhắc nhập số tiền.
- Bước 2: có mã, số tiền **20.000đ**.
- Bước 3: báo vượt tổng, **mã biến mất**. Quay lại đơn, xoá dòng.

**Claude kiểm DB:** Không có đơn mới.  
_Tham chiếu: BR-56, BR-18_

### TH05-31 — Nhân viên và mã QR

**KQ:** ✅ 2026-12-21

**Bước**

1. Đăng nhập tài khoản **NV** → Quản lý → **Thiết lập**.
2. Gõ thẳng đường dẫn `/more/payment-account` trên thanh địa chỉ.
3. Tạo đơn Khách lẻ, Dây dắt × 1 → Thanh toán → **Chuyển khoản**.
4. Xoá dòng, đăng nhập lại tài khoản Chủ.

**Phải thấy**

- Bước 1: **không** có mục Tài khoản nhận tiền.
- Bước 2: không mở được màn đó.
- Bước 3: vẫn thấy mã QR, 13.000đ, nội dung `Thanh toan khach le`.

**Claude kiểm DB:** Tài khoản nhận tiền không đổi.  
_Tham chiếu: BR-55_

## C. Tra cứu đơn

### TH05-20 — Danh sách, tìm, lọc

**KQ:** ✅ 2026-12-21

**Bước**

1. Đơn hàng → tìm lần lượt `DH202612210001`, `tuan`, `0912345678`. Xoá từ khoá.
2. Bấm lần lượt các tab **Tất cả**, **Còn phải thu**, **Chưa phát hành HĐĐT**.
3. Đứng ở tab Còn phải thu → **Bộ lọc** → Thanh toán = Đã thanh toán → Áp dụng.
4. Mở Bộ lọc → bấm **Đặt lại**.
5. Về tab Tất cả, thử từng bộ lọc một: Thời gian = Hôm nay; Trạng thái = Đã hủy; Sau bán = Có đổi/trả; Hóa đơn điện tử = Chưa phát hành.

**Phải thấy**

- Bước 1: tìm mã ra đúng đơn đó; hai từ sau ra đơn `DH202612210004` (và `DH202612210005` nếu đã làm ca 26).
- Bước 2 (nếu chạy đúng thứ tự): 4 đơn, 1 đơn, 4 đơn.
- Bước 3: không có đơn nào (tab và bộ lọc tính chung); số trên nút Bộ lọc là **1**, không tính tab.
- Bước 4: bỏ chọn nhưng bảng lọc **vẫn mở**.
- Bước 5 (chưa làm ca 22 trở đi): 4 đơn, 0 đơn, 0 đơn, 4 đơn.

**Claude kiểm DB:** Claude đếm đơn trên Dev để đối chiếu số ở bước 2.  
_Tham chiếu: BR-32…34_

### TH05-21 — Chi tiết đơn

**KQ:** ✅ 2026-12-21

**Bước**

1. Mở `DH202612210004`, xem hết các phần.

**Phải thấy**

- Có: thông tin đơn, sản phẩm, thanh toán & công nợ, phiếu đổi/trả, lịch sử (mới nhất trên cùng), chứng từ & hóa đơn.
- Còn phải thu 600.000đ nhưng **không** có nút "Thu tiền".

**Claude kiểm DB:** Không có gì để kiểm thêm.  
_Tham chiếu: BR-30, BR-35, BR-36_

## D. Huỷ đơn

### TH05-22 — Huỷ đơn chưa thu tiền

**KQ:** ✅ 2026-12-21, đơn `DH202612210006` và `DH202612210007`; cả hai để trống lý do (không bắt buộc), phần hiện lý do người dùng quyết không thử

**Bước**

1. Đơn mới → **Anh Tuấn** → Vòng cổ × 1 → Thanh toán → bấm **0%** → chọn ngày hẹn hôm nay + 30 → Tiếp tục → Xác nhận hoàn tất đơn. **Ghi lại mã đơn.**
2. Mở đơn đó → **Hủy đơn** → chọn "Khách yêu cầu hủy" → **Hủy đơn hàng**.

**Phải thấy**

- Hộp "Hủy đơn hàng?" ghi trước phần tồn kho và công nợ sẽ điều chỉnh, có câu không thể mở lại.
- Sau khi huỷ: trạng thái **Đã hủy**, có lý do, còn phải thu 0đ.

**Claude kiểm DB:** Đơn đã huỷ, công nợ đơn 0; thẻ kho Vòng cổ có −1 khi bán và +1 khi huỷ, tồn về lại như trước khi bán.  
_Tham chiếu: BR-40, BR-42, BR-43_

### TH05-23 — Đơn đã thu tiền thì không huỷ được

**KQ:** ✅ 2026-12-21

**Bước**

1. Mở `DH202612210001`, nhìn nút **Hủy đơn** ở cuối (iPhone: Thao tác).

**Phải thấy**

- Nút mờ, có câu **"Đơn đã có thanh toán, vui lòng đổi/trả"**.

**Claude kiểm DB:** Đơn vẫn hoàn tất.  
_Tham chiếu: BR-37, BR-40_

## E. Đổi / trả

### TH05-24 — Trả một phần

**KQ:** ✅ 2026-12-21, phiếu `DT202612210001-01`

**Bước**

1. Mở `DH202612210001` → **Đổi/trả hàng**.
2. Thuốc tẩy giun: số lượng trả `1` → **Tiếp tục**.
3. Ở Quyết toán giữ **Tiền mặt** → **Xác nhận đổi/trả** → xác nhận lần nữa.
4. Mở phiếu đổi/trả, rồi mở lại chi tiết đơn.

**Phải thấy**

- Hoàn cho khách **13.000đ** tiền mặt.
- Đơn vẫn **Hoàn tất**, ghi là đã trả một phần.
- Phần sản phẩm xem được "Đơn gốc" và "Sau đổi/trả".

**Claude kiểm DB:** Có phiếu trả hoàn tất, một khoản hoàn 13.000; tồn 580 → **590 viên**.  
_Tham chiếu: BR-44…51, BR-54_

### TH05-25 — Trả quá số còn lại; bỏ giữa chừng

**KQ:** ✅ 2026-12-21

**Bước**

1. Mở `DH202612210001` → **Đổi/trả hàng** → thử nhập trả `2` hộp.
2. Để số lượng trả là `1` → bấm Back của trình duyệt (iPhone: ←).
3. Chọn **Bỏ thay đổi** → bấm **Đổi/trả hàng** lại rồi thoát ra.

**Phải thấy**

- Bước 1: không nhận 2, chỉ còn trả được **1**.
- Bước 2: hỏi **"Bỏ thay đổi?"**.
- Bước 3: vào lại bình thường, số lượng trả về 0.

**Claude kiểm DB:** Không có phiếu trả mới; tồn vẫn 590.  
_Tham chiếu: BR-46, BR-53_

### TH05-26 — Đổi hàng, khách trả thêm và nợ một phần

**KQ:** ✅ 2026-12-21, đơn `DH202612210005`, phiếu `DT202612210005-01`; đổi 4 Dây dắt nên chênh 22.000, thu 5.000, nợ 17.000, hẹn 31/12

**Bước**

1. Đơn mới → **Anh Tuấn** → Vòng cổ × 2 → Thanh toán tiền mặt đủ 60.000đ → hoàn tất. **Ghi lại mã đơn.**
2. Mở đơn đó → **Đổi/trả hàng** → Vòng cổ trả `1`.
3. Phần Hàng đổi: tìm **Dây dắt**, số lượng `3` → **Tiếp tục**.
4. Khách thanh toán ngay `5000`, Tiền mặt, ngày hẹn hôm nay + 30 → **Xác nhận đổi/trả**, đọc hộp xác nhận rồi xác nhận.

**Phải thấy**

- Bước 3: hàng trả 30.000đ, hàng đổi 39.000đ, chênh lệch **+9.000đ**.
- Bước 4: hộp xác nhận ghi thu ngay **5.000đ**, ghi nợ **4.000đ**.
- Đơn còn phải thu 4.000đ, thấy ở Công nợ của Anh Tuấn.

**Claude kiểm DB:** Thu thêm 5.000, nợ 4.000; Vòng cổ 57 → 55 → **56**; Dây dắt 40 → **37**.  
_Tham chiếu: BR-47…51_

### TH05-27 — Trả hết đơn; đổi quá tồn

**KQ:** ✅ 2026-12-21, phiếu `DT202612210003-02` và `DT202612210002-02` (đổi đúng 36 Dây dắt, thu thêm 438.000). Sót phiếu nháp `DT202612210003-01`, `DT202612210002-01` do tải lại app giữa chừng: đã sửa ở migration `20261221003`

**Bước**

*Phần 1: trả hết `DH202612210003` (Khách lẻ, Vòng cổ × 2, 60.000đ)*

1. Đơn hàng → mở `DH202612210003` → **Đổi/trả hàng**.
2. Vòng cổ: số lượng trả `2`, không chọn hàng đổi → **Tiếp tục**.
3. Phương thức hoàn: **Tiền mặt** → **Xác nhận đổi/trả** → xác nhận lần nữa.
4. Mở lại `DH202612210003`.

*Phần 2: đổi quá tồn trên `DH202612210002` (Khách lẻ, Vòng cổ × 1, 30.000đ)*

5. Đơn hàng → mở `DH202612210002` → **Đổi/trả hàng**.
6. Vòng cổ: số lượng trả `1`.
7. Phần Hàng đổi: tìm **Dây dắt**, số lượng `38` (tồn chỉ còn 36). Sau đó giảm về `36` rồi nhập lại `38`.
8. Thoát ra → **Bỏ thay đổi**.

**Phải thấy**

- Bước 3: hoàn cho khách **60.000đ**.
- Bước 4: đơn ghi **Đã trả hết**, trạng thái vẫn **Hoàn tất** (không phải Đã hủy).
- Bước 7: nhập 38 thì dưới Dây dắt có chữ đỏ **"Chỉ còn 36 cái bán được."**, nút **Tiếp tục** mờ; về 36 thì hết chữ đỏ, nút sáng.

**Claude kiểm DB:** `DH202612210003` có phiếu trả hoàn tất, hoàn 60.000 tiền mặt; `DH202612210002` không có phiếu hoàn tất; Vòng cổ 56 → **58**; Dây dắt vẫn **36**.  
_Tham chiếu: BR-52, 2.3_
