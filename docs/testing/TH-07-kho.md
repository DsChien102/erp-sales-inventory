# TH-07 — Kho & giá vốn

Đặc tả: [TH-07](../requirements/TH-07-kho.md) (Phần B: giá vốn, ưu đãi NCC) và `specs/themes/theme-07`. Phạm vi rút gọn: [PLAN mục Theme 7](../PLAN.md).

**Trạng thái:** 🌐 web ✅ xong 2026-12-25 (người dùng xác nhận): 33 ca đạt, 3 ca bỏ qua (P08, G05, G07), không còn ca lỗi. Chưa thử tay việc che giá vốn với nhân viên (P08, G07) và khối Giá vốn dự kiến ở P05 bước 1–2 · 📱 iPhone chưa chạy.

## Cách làm

1. Chạy trên **web**, tài khoản **Chủ** (trừ ca ghi NV), đúng thứ tự từ trên xuống: **CB-1 → R → S → K → P → G → B → S04**. Ca sau dùng số của ca trước.
2. Làm đúng các **Bước**, so với **Phải thấy**. Số in đậm là số cần nhìn kỹ.
3. Báo Claude: `R02 ok` hoặc `P03 lỗi: thấy …` (kèm ảnh). Claude đọc Dev theo mục **Claude kiểm DB** rồi ghi KQ.
4. Phiếu nhận, kiểm kê, chiết khấu đã ghi thì **không sửa, không xoá được**. Bấm nhầm số thì báo ngay, đừng tự bù.
5. Không nhập, bán, kiểm kê **ngoài kịch bản** với năm sản phẩm của file này và Vòng cổ. Sản phẩm khác vẫn bán, nhập được, nhưng tổng giá trị kho ở G04 sẽ lệch theo; và **không giao dịch gì** từ G04 tới lúc công bố ở G06.
6. Làm xong tới **G06 trước hết ngày 31/12/2026**. Sang tháng 1, "Cập nhật giữa kỳ" bị chặn vì kỳ 12/2026 chưa chốt; khi đó báo Claude viết lại phần G.

TH-06 đã chạy xong. Số ở G04 tính theo tồn Dev ngày 2026-12-23, kiểm lại ngày 2026-12-24 vẫn đúng. Nếu chạy nốt TH-08 mà có bán hàng thì báo Claude tính lại G04.

Trang **Kho** trên web có 6 tab: Tồn kho · Nhận hàng · Kiểm kê · Giá trị kho · Báo cáo · Chính sách tồn.

KQ: `☐` chưa chạy · `✅` đạt · `❌` lỗi · `⏭` bỏ qua.

**Sản phẩm và NCC dùng trong file này**

| Tên | Đơn vị | Dùng ở | Có từ |
|---|---|---|---|
| Nobivac | lọ, **theo lô, bắt buộc HSD** | R04, G, S04 | CB-1 |
| Bát ăn | cái | R02, K01, K02 | CB-1 |
| Thuốc A | hộp | P02, P07 | CB-1 |
| Sữa tắm C | hộp | P03 | CB-1 |
| Thức ăn B | hộp | P04 – P06 | CB-1 |
| Vòng cổ | cái | R02, S02, K03, G03 | đã có, tồn 59 |
| NCC A / B / C | | mỗi NCC một chương trình ưu đãi | A đã có, B và C ở CB-1 |

**Tồn và giá trị phải có sau từng ca** (ca không có trong bảng thì không đổi)

| Sau ca | Sản phẩm | Tồn | Giá trị sổ | Bình quân |
|---|---|---:|---:|---:|
| Trước khi bắt đầu | Vòng cổ | 59 | 590.000 | 10.000 |
| R02 | Vòng cổ | 119 | 1.208.000 | 10.151 |
| R02 | Bát ăn | 40 | 412.000 | 10.300 |
| R04 | Nobivac | 100 | 1.000.000 | 10.000 |
| K02 | Bát ăn | 38 | 391.400 | 10.300 |
| K03 | Vòng cổ | 120 | 1.218.151 | 10.151 |
| P02 | Thuốc A | 300 | 28.500.000 | 95.000 |
| P03 | Sữa tắm C | 31 | 1.500.000 | 48.387 |
| P04 | Thức ăn B | 4 | 400.000 | 100.000 |
| P05 | Thức ăn B | 10 | 1.000.000 | 100.000 |
| P07 | Thuốc A | 310 | 29.600.000 | 95.484 |
| P06 | Thức ăn B | 3 | 285.000 | 95.000 |
| CB-2 | Nobivac | 79 | 889.580 | 11.261 |
| G06, sau công bố | Nobivac | 79 | 869.000 | 11.000 |
| G06, sau bán 1 lọ | Nobivac | 78 | 858.000 | 11.000 |
| S04 | Nobivac | 28 | 308.000 | 11.000 |

> Lượt iPhone chạy sau, Claude tính lại số. Ca G01 và lần công bố đầu ở G06 **chỉ làm được một lần**, vì công bố xong phương pháp bị khoá.

## Chuẩn bị

### CB-1 — Chạy file dữ liệu

**KQ:** ✅ 24/12/2026

**Bước**

1. Mở SQL Editor của project **Dev** (`pzlsjedtsntkarkivhve`).
2. Dán toàn bộ `supabase/snippets/seed_th07_dev.sql`. Đổi `commit;` ở dòng cuối thành `rollback;` rồi chạy thử.
3. Bảng kết quả đúng như dưới thì đổi lại `commit;` và chạy thật.
4. Báo Claude `CB-1 xong`.

**Phải thấy:** đúng **8 dòng**: 5 sản phẩm (`san_sang_ban` = true, tồn 0; riêng Nobivac `theo_doi` = lot, `bat_buoc_hsd` = true) và NCC A, NCC B, NCC C vai trò supplier.

**Claude kiểm DB:** Đủ sản phẩm, giá bán, NCC; tồn Vòng cổ vẫn 59; chưa có chương trình, phiên kiểm kê hay lần tính nào.

## R. Nhận hàng

### TH07-R01 — Xem phiếu nhận thường

**KQ:** ✅ 24/12/2026

Phiếu này do dữ liệu chuẩn bị của TH-05 tạo (`PN-261221-01`), ở đây chỉ xem lại. Thao tác lập phiếu nằm ở R02.

**Bước**

1. Kho → **Nhận hàng** → bấm phiếu `PN-261221-01`.
2. Đóng hộp → tab **Tồn kho** → tìm `tay giun`.

**Phải thấy**

- Danh sách có cột Số phiếu, Ngày nhận, NCC, Dòng/Lô, Người nhận, Tổng giá gốc.
- Phiếu: NCC A, 4 dòng: Thuốc tẩy giun 60 hộp × 8.000; Hàng công nợ 120 × 400.000; Vòng cổ 60 × 10.000; Dây dắt 40 × 10.000. Tổng **49.480.000**.
- Thuốc tẩy giun còn **590 viên** (nhập 600 viên, TH-05 bán ròng 10).
- Ô tìm ra thêm "Thuốc Tẩy Giun (cũ – chai)" tồn 0: sản phẩm cũ của TH-05, trên Dev đang ở trạng thái đang kinh doanh. Để nguyên, không dùng trong TH-07.

**Claude kiểm DB:** Không có gì mới được ghi.  
_Tham chiếu: BJ-02, GV-4 `RECEIPT`_

### TH07-R02 — Phiếu có chi phí và chiết khấu

**KQ:** ✅ 24/12/2026 (`PN-261224-01`)

**Bước**

1. Kho → Nhận hàng → **Lập phiếu nhận**.
2. Chọn **NCC A** → **Tiếp tục: Hàng thực nhận**.
3. Thêm **Vòng cổ**: SL nhận `60`, đơn giá `10000` → **Lưu dòng**.
4. Thêm **Bát ăn**: SL nhận `40`, đơn giá `10000` → **Lưu dòng**.
5. **Tiếp tục: Rà soát** → Chi phí thu mua `50000`, Chiết khấu thương mại `20000`. Đọc bảng phân bổ.
6. **Ghi nhận**.

**Phải thấy** (bước 5)

| | Giá mua | Chi phí | Chiết khấu | Giá gốc | Đơn giá gốc |
|---|---:|---:|---:|---:|---:|
| Vòng cổ | 600.000 | 30.000 | 12.000 | **618.000** | 10.300 |
| Bát ăn | 400.000 | 20.000 | 8.000 | **412.000** | 10.300 |
| Tổng | 1.000.000 | 50.000 | 20.000 | **1.030.000** | |

- Bước 6: báo "Đã ghi nhận phiếu PN-… · tồn kho đã tăng", mở hộp phiếu vừa ghi có **In phiếu**, **Xem tồn kho**, **Nhận tiếp**.
- Vòng cổ tồn **119**, Bát ăn **40**.

**Claude kiểm DB:** Phân bổ đúng bảng; Vòng cổ 1.208.000, Bát ăn 412.000.  
_Tham chiếu: GV-4.1_

### TH07-R03 — Thiếu NCC, chiết khấu quá lớn

**KQ:** ✅ 24/12/2026

**Bước**

1. **Lập phiếu nhận**, chưa chọn NCC, thử đi tiếp.
2. Chọn **NCC A** → thêm Bát ăn SL `1`, đơn giá `10000` → Lưu dòng → Rà soát.
3. Chi phí thu mua để `0`, Chiết khấu thương mại nhập `10001`.
4. Rời phiếu, chọn **Bỏ phiếu**.

**Phải thấy**

- Bước 1: "Chọn nhà cung cấp để tiếp tục", không sang được bước 2.
- Bước 3: "Chiết khấu không được lớn hơn tổng giá mua và chi phí", không ghi nhận được.

**Claude kiểm DB:** Không có phiếu mới; Bát ăn vẫn 40.  
_Tham chiếu: NCC-2, `SUPPLIER_REQUIRED`, `RECEIPT_DISCOUNT_TOO_LARGE`_

### TH07-R04 — Nhập hàng theo lô và hạn dùng

**KQ:** ✅ 24/12/2026 (`PN-261224-02`)

**Bước**

1. Lập phiếu nhận → **NCC A** → thêm **Nobivac**: đơn giá `10000`, SL nhận `100`, bỏ trống Mã lô và Hạn dùng → thử lưu / đi tiếp.
2. Mã lô `NB01`. Hạn dùng gõ lần lượt `2027`, rồi `06/2027`, rồi `30/06/2027`, **để lại `30/06/2027`**.
3. Lưu dòng → Rà soát → **Ghi nhận**.
4. Tồn kho → **Nobivac**.

**Phải thấy**

- Bước 1: bị chặn, báo thiếu mã lô / hạn dùng.
- Bước 2: cả ba cách gõ đều được nhận, không báo "Hạn dùng chưa đúng dạng".
- Bước 2: ô Hạn dùng chỉ nhận số và tự thêm `/`: gõ liền `30062027` ra `30/06/2027`, `062027` ra `06/2027`, `2027` giữ nguyên.
- Bước 4: khả dụng **100 lọ**; bảng "Lô và hạn dùng" có **Lô NB01**, HSD 30/06/2027, 100 lọ.

**Claude kiểm DB:** 1 lô NB01, HSD 30/06/2027 (chính xác tới ngày), tồn 100, giá trị 1.000.000.  
_Tham chiếu: `LOT_REQUIRED`, `EXPIRY_REQUIRED`, GV-5.1 #1_

### TH07-R05 — Trùng mã lô khác hạn dùng; sản phẩm không theo lô

**KQ:** ✅ 24/12/2026

**Bước**

1. Lập phiếu nhận → NCC A → thêm Nobivac: SL `1`, đơn giá `10000`, Mã lô `NB01`, Hạn dùng `31/12/2028`.
2. Thêm dòng **Vòng cổ**, xem ngăn sửa dòng.
3. **Chưa thoát**, làm tiếp R06.

**Phải thấy**

- Bước 1: báo "Lô NB01 đã có hạn dùng …", không đi tiếp được với hạn dùng khác.
- Bước 2: dòng Vòng cổ ghi "Không theo lô", không có ô Mã lô / Hạn dùng.

**Claude kiểm DB:** Không có gì mới được ghi.  
_Tham chiếu: `LOT_ATTRIBUTE_CONFLICT`_

### TH07-R06 — Bỏ phiếu đang lập

**KQ:** ✅ 24/12/2026

**Bước**

1. Ở phiếu của R05, bấm quay ra danh sách (hoặc **Huỷ**).
2. Chọn **Ở lại**. Bấm ra lần nữa → **Bỏ phiếu**.

**Phải thấy**

- Hộp "Bỏ phiếu đang lập?" — "Thông tin và các dòng hàng đã nhập sẽ mất."
- Ở lại: các dòng còn nguyên. Bỏ phiếu: về danh sách, không có phiếu mới.

**Claude kiểm DB:** Số phiếu không đổi; Nobivac vẫn 100.

### TH07-R07 — Chi tiết phiếu đã ghi

**KQ:** ✅ 24/12/2026

**Bước**

1. Nhận hàng → bấm phiếu `PN-261224-01` (phiếu của R02).
2. Bấm **In phiếu**, xem bản in rồi đóng.

**Phải thấy**

- Đủ 2 dòng, chi phí 50.000, chiết khấu 20.000, tổng giá gốc 1.030.000.
- **Không có** nút sửa hay xoá phiếu.

**Claude kiểm DB:** Không có gì mới được ghi.  
_Tham chiếu: PLAN (bỏ BJ-11)_

## S. Tồn kho & chính sách

### TH07-S01 — Danh sách, chi tiết tồn, thẻ kho

**KQ:** ✅ 24/12/2026

**Bước**

1. Kho → **Tồn kho** → tìm `vong co` → bấm Vòng cổ.
2. Bấm **Xem thẻ kho**, kỳ **Tháng này**.
3. Bấm dòng Bán hàng `DH202612210002`.

**Phải thấy**

- Bước 1: khả dụng và tồn vật lý **119**; giá trị tồn (sổ) **1.208.000**; giá vốn chính thức **"Chưa công bố"**.
- Bước 2: Đầu kỳ 0, Cuối kỳ **119**. Đúng 8 dòng: Nhận hàng +60 hai lần (`PN-261221-01`, `PN-261224-01`); của TH-05 có Bán hàng −1, −2, −2 (`DH202612210002`, `…0003`, `…0005`) và Trả hàng +1, +2, +1 (`…0005`, `…0003`, `…0002`). Cột Tồn cộng dồn đúng từng dòng.
- Bước 3: hộp "Chi tiết biến động" có số trước / sau (**60 → 59**) và chứng từ nguồn `DH202612210002`.

**Claude kiểm DB:** Thẻ kho cộng đủ các dòng ra 119.  
_Tham chiếu: BC-IO-04/07/13_

### TH07-S02 — Ngưỡng tồn

**KQ:** ✅ 24/12/2026

**Bước**

1. Kho → **Chính sách tồn** → **Ngưỡng tồn** → bấm Vòng cổ.
2. Ngưỡng cảnh báo `150`, Mức tồn mục tiêu `100`.
3. Sửa mục tiêu thành `200` → **Lưu**.
4. Tồn kho → lọc **Tồn thấp**.

**Phải thấy**

- Bước 2: "Mục tiêu phải lớn hơn hoặc bằng ngưỡng.", không lưu được.
- Bước 3: báo "Đã lưu chính sách · Lần …".
- Bước 4: có Vòng cổ, nhãn **"Tồn thấp"**, Ngưỡng / mục tiêu **150 / 200**. Số tồn vẫn 119.

**Claude kiểm DB:** Vòng cổ ngưỡng 150, mục tiêu 200.  
_Tham chiếu: Chính sách tồn_

### TH07-S03 — Cận hạn

**KQ:** ✅ 24/12/2026

**Bước**

1. Chính sách tồn → **Cận hạn** → Số ngày cận hạn mặc định → **Sửa** → `365` → **Lưu**.
2. Tồn kho → lọc **Cận hạn**.
3. Cận hạn → bấm **Nobivac** → số ngày riêng `30` → **Lưu** → xem lại Tồn kho.
4. Mở lại Nobivac → **Dùng mặc định** (lưu nếu app yêu cầu).
5. Số ngày mặc định → **Sửa** → xoá trống ô → **Lưu**.

**Phải thấy**

- Bước 2: có Nobivac, nhãn **"Có lô cận hạn"**. Ở tab Cận hạn, lô NB01 còn **188 ngày** nếu làm ngày 24/12 (mỗi ngày sau đó bớt 1).
- Bước 3: Nobivac hết nhãn cận hạn, cột số ngày ghi "30 ngày" kèm nhãn "Riêng".
- Bước 4: nhãn cận hạn hiện lại.
- Bước 5: số ngày mặc định về **"Chưa đặt"**, không còn lô nào cận hạn.

**Claude kiểm DB:** Mặc định trống như ban đầu, Nobivac không còn số ngày riêng.

## K. Kiểm kê

### TH07-K01 — Mở phiên

**KQ:** ✅ 24/12/2026 (`KK-261224-01`)

Mục đích: mở một phiên chỉ đếm Bát ăn, và chắc rằng người đếm không thấy trước số trên sổ.

**Bước**

1. Kho → **Kiểm kê** → **Tạo phiên kiểm kê**.
2. Phạm vi **Theo sản phẩm** → **Bát ăn**. Người đếm: bạn. Lý do: "Kiểm kê định kỳ".
3. **Mở phiên kiểm kê** → đọc hộp → **Mở phiên**.
4. Thử thêm một sản phẩm khác vào phiên: ở ô "Thêm hàng thực tế ngoài phạm vi", gõ `thuc an`. App phải **không cho thêm**. Xem xong thì xoá chữ vừa gõ.
5. Dừng ở đây, **không nhập số, không huỷ phiên**. K02 làm tiếp ngay trên màn này.

**Phải thấy**

- Bước 3: hộp "Mở phiên kiểm kê?" ghi sẽ đếm **1 mặt hàng**. Màn đếm chỉ có Bát ăn, **không thấy số theo sổ** (40) ở đâu.
- Bước 4: hiện "Không còn sản phẩm để thêm" là **đúng**, vì phiên này chỉ đếm Bát ăn. Nếu hiện Thức ăn B để chọn thì mới là lỗi.

**Claude kiểm DB:** 1 phiên `KK-261224-01` đang đếm, 1 dòng Bát ăn.

### TH07-K02 — Đếm thiếu, ghi nhận hao hụt

**KQ:** ✅ 24/12/2026 (`KK-261224-01`)

**Bước**

1. Trong phiên `KK-261224-01` (K01), chưa nhập số, xem nút **Nộp kết quả đếm**.
2. Nhập đếm được `38` → **Nộp kết quả đếm** → **Nộp kết quả**.
3. Ở màn đếm lại, nhập lại `38`, lý do **Thất thoát**.
4. **Ghi nhận điều chỉnh** → **Ghi nhận**.
5. Xem kết quả, bấm **In biên bản**. Mở thẻ kho Bát ăn.

**Phải thấy**

- Bước 1: nút mờ, không bấm được; cạnh nút ghi "Còn 1 mặt hàng chưa đếm".
- Bước 2: giờ mới hiện Theo sổ **40**, Đếm đầu 38, Chênh lệch **−2**.
- Bước 3: lý do đã chọn sẵn "Thất thoát", đổi được sang Hỏng / Hết hạn.
- Bước 4: "Đã ghi nhận kiểm kê KK-261224-01 · tồn kho đã điều chỉnh".
- Bước 5: thẻ kho có dòng **Thất thoát −2**, tồn **38**.

**Claude kiểm DB:** Biến động −2, giá trị −20.600; Bát ăn còn 391.400.  
_Tham chiếu: GV-4 `COUNT_LOSS`_

### TH07-K03 — Đếm thừa

**KQ:** ✅ 24/12/2026 (`KK-261224-02`)

Mục đích: đếm được nhiều hơn sổ thì tồn phải tăng, và không bị hỏi lý do hao hụt.

**Bước**

1. Kho → **Kiểm kê** → **Tạo phiên kiểm kê** → **Theo sản phẩm** → **Vòng cổ** → **Mở phiên kiểm kê** → **Mở phiên**. Số phiên: `KK-261224-02`.
2. Ở dòng Vòng cổ, cột Đếm được, nhập `120` → **Nộp kết quả đếm** → **Nộp kết quả**.
3. Ở màn đếm lại, nhập lại `120` → **Ghi nhận điều chỉnh** → **Ghi nhận**.
4. Mở thẻ kho Vòng cổ.

**Phải thấy**

- Bước 3: Theo sổ **119**, Đếm đầu 120, Chênh lệch **Thừa 1 cái**, không phải chọn lý do hao hụt.
- Bước 4: dòng cuối là **Kiểm kê thừa +1**, tồn **120**.

**Claude kiểm DB:** Giá trị +10.151 (theo bình quân), Vòng cổ 1.218.151.  
_Tham chiếu: `COUNT_GAIN`_

### TH07-K04 — Trùng phạm vi, huỷ phiên

**KQ:** ✅ 24/12/2026 (`KK-261224-03`, đã huỷ)

Mục đích: khi đang đếm toàn kho thì không mở được phiên thứ hai đếm trùng hàng; và huỷ phiên thì tồn không đổi.

**Phần 1 — Mở phiên toàn kho, đếm dở**

1. Kho → **Kiểm kê** → **Tạo phiên kiểm kê**. Phạm vi để nguyên **Toàn kho** → **Mở phiên kiểm kê** → **Mở phiên**. Số phiên: `KK-261224-03`.
   - Phải thấy: màn đếm có **6 mặt hàng** (Bát ăn, Hàng công nợ, Nobivac, Thuốc Muỗi, Thuốc tẩy giun, Vòng cổ).
2. Ở dòng **Bát ăn**, nhập `38`. **Chờ khoảng 1 giây** cho app lưu nháp.
   - Phải thấy: "Còn **5** mặt hàng chưa đếm", nút **Nộp kết quả đếm** vẫn mờ. Bát ăn chuyển sang thẻ **Đã đếm**, thẻ Chưa đếm còn 5 dòng.
3. Bấm **Kho · Kiểm kê** ở góc trên bên trái để quay ra danh sách. **Không huỷ phiên.**
   - Phải thấy: phiên vừa mở nằm ở nhóm **CẦN LÀM**.

**Phần 2 — Thử mở phiên thứ hai**

4. Bấm **Tạo phiên kiểm kê**.
   - Phải thấy: khung vàng **"Phạm vi đang có phiên khác"** hiện **ngay**, vì phạm vi chọn sẵn là Toàn kho.
5. Chọn **Theo sản phẩm** → **Vòng cổ**.
   - Phải thấy: khung vàng mất đi khi chưa chọn sản phẩm, rồi **hiện lại** khi chọn Vòng cổ. Nút **Mở phiên kiểm kê** mờ, cạnh nút ghi "Chọn phạm vi khác".

**Phần 3 — Huỷ phiên**

6. Trong khung vàng, bấm **Mở phiên đang kiểm**.
   - Phải thấy: quay lại phiên `KK-261224-03`, bấm thẻ **Đã đếm** thì số `38` của Bát ăn vẫn còn.
7. Bấm **Hủy phiên** ở góc dưới bên trái, để trống lý do.
   - Phải thấy: hộp "Hủy phiên kiểm kê?", nút **Hủy phiên** trong hộp **mờ**, không bấm được.
8. Nhập lý do `Thử huỷ` → **Hủy phiên**.
   - Phải thấy: màn kết quả ghi phiên đã hủy, không tạo điều chỉnh.
9. Đóng màn kết quả, về danh sách Kiểm kê.
   - Phải thấy: `KK-261224-03` nằm ở nhóm **ĐÃ KẾT THÚC**, ghi "Dừng ở 1/6".

**Claude kiểm DB:** Phiên `KK-261224-03` đã huỷ, có lý do `Thử huỷ`; không có biến động kho mới, Vòng cổ vẫn 120, Bát ăn vẫn 38.  
_Tham chiếu: `STOCKTAKE_COUNT_MISSING`_

## P. Ưu đãi nhà cung cấp

Mỗi NCC chỉ được **một** chương trình đang chạy hoặc đạt mốc, nên ba loại ưu đãi dùng ba NCC. Làm đúng thứ tự: P01 → P02 → P03 → P04 → P05 → P07 → P08 → P06.

### TH07-P01 — Biểu mẫu chương trình: các trường hợp bị chặn

**KQ:** ✅ 24/12/2026

Mục đích: thử nhập sai và thiếu, app phải chặn. Ca này **không lưu** chương trình nào.

1. Kho → **Giá trị kho** → khối **Chương trình nhà cung cấp** → **Tạo chương trình**.
2. Mở ô **Nhà cung cấp**, gõ `mua le`.
   - Phải thấy: "Không có kết quả". "Mua lẻ / khác" không phải nhà cung cấp thật nên không có ưu đãi.
3. Xoá chữ vừa gõ, chọn **NCC C**. Loại ưu đãi: **Chiết khấu đạt mốc**.
4. Ô Sản phẩm: thêm **Thức ăn B** trước, rồi thêm **Nobivac**.
   - Phải thấy: chưa báo lỗi gì, vì app chỉ kiểm khi bấm lưu.
5. Để trống tên, mốc số lượng và % chiết khấu → bấm **Lưu chương trình**.
   - Phải thấy: câu đỏ "Nhập tên chương trình" và "Các sản phẩm phải cùng đơn vị tính cơ sở (hộp)"; hai ô Mốc và Chiết khấu viền đỏ; cạnh nút lưu ghi "Sửa các mục báo đỏ".
6. Bấm **Hủy** ở góc dưới bên trái.
   - Phải thấy: về tab Giá trị kho, khối Chương trình vẫn chưa có chương trình nào.

**Claude kiểm DB:** Chưa có chương trình nào.  
_Tham chiếu: NCC-2, NCC-3_

### TH07-P02 — Giảm giá theo bậc

**KQ:** ✅ 24/12/2026 (`PN-261224-03`)

Mục đích: mua càng nhiều giảm càng sâu; app tự điền % giảm vào phiếu nhận. Thuốc A chưa có tồn trước ca này.

**Phần 1 — Tạo chương trình**

1. Kho → **Giá trị kho** → **Tạo chương trình**. Nhà cung cấp **NCC A**, loại **Giảm theo bậc**, tên `Bậc Thuốc A`, sản phẩm **Thuốc A**.
2. Khối Tham số: bậc 1 mua từ `100`, giảm `3`. Bấm **Thêm bậc**: bậc 2 mua từ `300`, giảm `5`. Ngày bắt đầu để nguyên hôm nay → **Lưu chương trình**.
   - Phải thấy: báo "Đã lưu chương trình", app mở màn chi tiết `Bậc Thuốc A`.

**Phần 2 — Mỗi NCC chỉ một chương trình đang chạy**

3. Về Kho → **Giá trị kho** → **Tạo chương trình** lần nữa, chọn lại **NCC A**.
   - Phải thấy: khung vàng "NCC này đang có chương trình "Bậc Thuốc A"." — "Kết thúc chương trình đó trước khi tạo chương trình mới."; nút **Lưu chương trình** mờ.
4. Bấm **Hủy**. **Không** kết thúc chương trình.

**Phần 3 — Nhập hàng được giảm**

5. Kho → **Nhận hàng** → lập phiếu nhận → **NCC A** → **Tiếp tục: Hàng thực nhận** → thêm **Thuốc A**: SL nhận `250`, đơn giá `100000`. Chờ khoảng 1 giây, xem khối **Ưu đãi nhà cung cấp**.
   - Phải thấy: % giảm tự điền **3**; "Nhập thêm **50** hộp để được giảm **5%**".
6. Sửa SL nhận thành `300`, chờ khoảng 1 giây.
   - Phải thấy: % giảm tự đổi thành **5**.
7. **Lưu dòng** → **Tiếp tục: Rà soát** → **Ghi nhận**.
   - Phải thấy: giá gốc **28.500.000**, đơn giá gốc **95.000** (100.000 trừ 5%).

**Claude kiểm DB:** 1 chương trình, dòng phiếu gắn chương trình, giảm 1.500.000; Thuốc A 300 / 28.500.000.  
_Tham chiếu: GV-12.3 loại 1, `PROGRAM_OVERLAP`_

### TH07-P03 — Mua X tặng Y

**KQ:** ✅ 24/12/2026 (`PN-261224-04`, `PN-261224-05`)

Mục đích: mua 10 tặng 1 thì chỉ trả tiền 10, nhưng kho nhận 11 và giá vốn chia đều cho cả 11. SL nhận là số **thực nhận, gồm cả hàng tặng**. Sữa tắm C chưa có tồn trước ca này.

**Phần 1 — Nhập khi chưa có ưu đãi**

1. Kho → **Nhận hàng** → lập phiếu nhận → **NCC B** → **Tiếp tục: Hàng thực nhận** → thêm **Sữa tắm C**: SL nhận `20`, đơn giá `50000`.
   - Phải thấy: khối Ưu đãi nhà cung cấp ghi "Nhà cung cấp chưa có ưu đãi cho sản phẩm này."
2. **Lưu dòng** → **Tiếp tục: Rà soát** → **Ghi nhận**.
   - Phải thấy: thành tiền **1.000.000**.

**Phần 2 — Tạo chương trình**

3. Kho → **Giá trị kho** → **Tạo chương trình**: **NCC B**, loại **Mua X tặng Y**, tên `Tặng sữa tắm C`, sản phẩm **Sữa tắm C**, Mua `10` tặng `1` → **Lưu chương trình**.
   - Phải thấy: báo "Đã lưu chương trình", mở màn chi tiết, ưu đãi "Mua 10 tặng 1 hộp".

**Phần 3 — Nhập hàng có tặng**

4. Lập phiếu nhận mới → **NCC B** → **Sữa tắm C**: SL nhận `10`, đơn giá `50000`, chờ khoảng 1 giây.
   - Phải thấy: ô "Trong đó hàng tặng" vẫn trống (số 0 mờ). Khối ưu đãi có "Tặng 1 hộp (mua 10 tặng 1)" và câu nhắc "SL nhận gồm cả hàng tặng. Nếu đã nhận đủ hàng tặng, nhập tổng 11 hộp."
5. Sửa SL nhận thành `11`, chờ khoảng 1 giây.
   - Phải thấy: ô "Trong đó hàng tặng" tự điền **1**; câu nhắc biến mất; dòng hàng bên trái ghi "gồm 1 tặng", thành tiền **500.000** (không phải 550.000).
6. **Lưu dòng** → **Tiếp tục: Rà soát** → **Ghi nhận**.
   - Phải thấy: thành tiền **500.000**.
7. Kho → **Tồn kho** → **Sữa tắm C**.
   - Phải thấy: tồn **31 hộp**, Giá trị tồn (sổ) **1.500.000**, Bình quân liên hoàn **48.387**.

**Claude kiểm DB:** Dòng phiếu: trả tiền 10, tặng 1; tồn 31, giá trị 1.500.000, bình quân 48.387,0968.  
_Tham chiếu: GV-12.3 loại 2_

### TH07-P04 — Chiết khấu đạt mốc: tiến độ và khoá tham số

**KQ:** ✅ 24/12/2026 (`PN-261224-06`)

Mục đích: mua đủ 10 hộp thì NCC trả lại 5% tiền mua. Lúc nhập **chưa** được giảm đồng nào, app chỉ cộng dồn tiến độ. Đã có phiếu tính vào chương trình thì không sửa được chương trình nữa. Thức ăn B chưa có tồn trước ca này.

**Phần 1 — Tạo chương trình**

1. Kho → **Giá trị kho** → **Tạo chương trình**: **NCC C**, loại **Chiết khấu đạt mốc**, tên `Muốc thức ăn B`, sản phẩm **Thức ăn B**, Mốc `10`, Chiết khấu `5` → **Lưu chương trình**.
   - Phải thấy: màn chi tiết có hai nút **Kết thúc chương trình** và **Sửa**; thẻ Tiến độ **0 / 10 hộp**, "Phiếu đã tính: Chưa có phiếu nhận."

**Phần 2 — Nhập 4 hộp, chưa đủ mốc**

2. Kho → **Nhận hàng** → lập phiếu nhận → **NCC C** → **Tiếp tục: Hàng thực nhận** → **Thức ăn B**: SL nhận `4`, đơn giá `100000`, chờ khoảng 1 giây.
   - Phải thấy: khối ưu đãi có "Còn thiếu 6 hộp để đạt mốc 10."; thành tiền **400.000**, không bị trừ.
3. **Lưu dòng** → **Tiếp tục: Rà soát** → **Ghi nhận**.
   - Phải thấy: thành tiền **400.000**.

**Phần 3 — Chương trình bị khoá sửa**

4. Kho → **Giá trị kho** → mở lại `Muốc thức ăn B`.
   - Phải thấy: Tiến độ **4 / 10 hộp**; bảng phiếu có 1 dòng 4 hộp, tiền mua **400.000**; **mất nút Sửa**, chỉ còn Kết thúc chương trình (**đừng bấm**).

**Claude kiểm DB:** Tiến độ 4, trạng thái đang chạy; Thức ăn B 4 / 400.000.  
_Tham chiếu: GV-12.3 loại 3, `PROGRAM_LOCKED`_

### TH07-P05 — Giá vốn dự kiến, rồi đạt mốc

**KQ:** ✅ 24/12/2026 (`PN-261224-07`). Bước 1–2 (khối Giá vốn dự kiến) **chưa có ảnh hay xác nhận**, chưa tính là đạt.

Mục đích: trước khi mua thêm, xem thử mua bao nhiêu thì đạt mốc và giá vốn sẽ còn bao nhiêu. Sau đó mua thật 6 hộp cho đủ 10.

**Phần 1 — Tính thử, chưa ghi gì**

1. Kho → **Giá trị kho** → mở `Muốc thức ăn B` → khối **Giá vốn dự kiến**: Mua thêm `5`, Đơn giá `100000`, chờ khoảng 1 giây.
   - Phải thấy: "Còn thiếu 1 hộp để đạt mốc".
2. Sửa Mua thêm thành `6`, chờ khoảng 1 giây.
   - Phải thấy: "Đạt mốc 10 hộp sau lần mua này"; Chiết khấu ước tính **50.000**; Bình quân hiện tại **100.000**; Bình quân dự kiến **95.000**; nhãn "Dự kiến, chưa ghi sổ".

**Phần 2 — Mua thật cho đủ mốc**

3. Kho → **Nhận hàng** → lập phiếu nhận → **NCC C** → **Thức ăn B**: SL nhận `6`, đơn giá `100000` → **Lưu dòng** → **Tiếp tục: Rà soát** → **Ghi nhận**.
   - Phải thấy: thành tiền **600.000**, không bị trừ; hộp phiếu báo "Chương trình đạt mốc" — "Muốc thức ăn B — có thể ghi nhận chiết khấu."
4. Bấm **Xem chương trình** trong hộp phiếu.
   - Phải thấy: trạng thái **Đạt mốc**, Tiến độ **10 / 10 hộp**, "Đã đạt mốc, chờ ghi nhận chiết khấu"; khối Giá vốn dự kiến không còn; nút **Ghi nhận chiết khấu** hiện ra (**đừng bấm**, để P06).
5. Kho → **Giá trị kho**.
   - Phải thấy: "Cần bạn xử lý" có thẻ **Ghi nhận chiết khấu đạt mốc** — "Muốc thức ăn B · 10 / 10 hộp, 5%" (**đừng bấm Ghi nhận**).

**Claude kiểm DB:** Trạng thái đạt mốc, tiền mua 1.000.000; Thức ăn B 10 / 1.000.000 (chưa trừ chiết khấu).  
_Tham chiếu: GV-12.5_

### TH07-P07 — So sánh nhà cung cấp

**KQ:** ✅ 24/12/2026 (`PN-261224-08`)

Mục đích: cùng một sản phẩm, xem nhập của NCC nào rẻ hơn. Hàng mua lẻ vẫn hiện để tham khảo, nhưng không được tính vào xếp hạng.

**Phần 1 — Nhập thêm Thuốc A từ nguồn mua lẻ**

1. Kho → **Nhận hàng** → lập phiếu nhận → NCC **Mua lẻ / khác** → **Tiếp tục: Hàng thực nhận** → **Thuốc A**: SL nhận `10`, đơn giá `110000`, chờ khoảng 1 giây.
   - Phải thấy: "Nhà cung cấp chưa có ưu đãi cho sản phẩm này."; thành tiền **1.100.000**.
2. **Lưu dòng** → **Tiếp tục: Rà soát** → **Ghi nhận**.
   - Phải thấy: tổng giá gốc **1.100.000**.

**Phần 2 — So sánh**

3. Kho → **Tồn kho** → **Thuốc A** → **So sánh nhà cung cấp**.
   - Phải thấy dòng **NCC A** (ở trên): giá gốc gần nhất và bình quân đều **95.000 đ**, đã nhập **300 hộp**, 1 lần nhập, ưu đãi `Bậc Thuốc A`. **Không có** nhãn xanh "Rẻ nhất", vì nhãn này cần từ hai NCC thật trở lên. Dưới bình quân ghi "+0,0% so với rẻ nhất".
   - Phải thấy dòng **Mua lẻ / khác** (ở dưới, nền xám): **110.000 đ**, **10 hộp**, 1 lần nhập, không có ưu đãi, không có nút Thêm ưu đãi.

**Claude kiểm DB:** Thuốc A 310 / 29.600.000.  
_Tham chiếu: GV-12.5_

### TH07-P08 — NV bị che số tiền

**KQ:** ⏭ (người dùng bỏ qua, 24/12/2026)

Mục đích: nhân viên xem được đã nhập bao nhiêu, ưu đãi gì, nhưng không thấy giá vốn và không ghi nhận được chiết khấu. Phải làm khi `Muốc thức ăn B` đang ở "Đạt mốc", tức **trước P06**.

Trên Dev, NV đang mang nhãn vai trò "Chủ cửa hàng" nhưng không phải chủ sở hữu, nên vẫn phải bị che như dưới đây. G07 cũng vậy.

1. Mở **cửa sổ ẩn danh** (để không phải đăng xuất Chủ), đăng nhập **NV** → Kho → **Tồn kho** → **Thức ăn B**.
   - Phải thấy: tồn **10 hộp**; **không có** khối Giá vốn và **không có** nút Lịch sử giá vốn.
2. Bấm **So sánh nhà cung cấp**.
   - Phải thấy: dòng NCC C, đã nhập **10 hộp**, 2 lần nhập, ưu đãi `Muốc thức ăn B`; giá gốc gần nhất và bình quân đều là **"—"**.
3. Bấm **Xem chương trình** ở dòng NCC C.
   - Phải thấy: **10 / 10 hộp**, chiết khấu 5%. Tiền mua 1.000.000 **vẫn hiện** với NV (chốt 22/12/2026: không che).
4. Bấm **Ghi nhận chiết khấu**. Đừng bấm Kết thúc chương trình.
   - Phải thấy: "Không tải được chương trình", kèm "Bạn không có quyền thực hiện thao tác này."; không có biểu mẫu để điền.
5. Đóng cửa sổ ẩn danh.

**Claude kiểm DB:** Chưa có khoản chiết khấu nào; chương trình vẫn "Đạt mốc".  
_Tham chiếu: GV-12.6_

### TH07-P06 — Ghi nhận chiết khấu đạt mốc

**KQ:** ✅ 24/12/2026 (đơn `DH202612240001`, chứng từ `Ck-01`; người dùng báo đạt, số liệu Dev khớp. Bước 3 thử 40.000 không có ảnh. Đã sửa giờ "Ghi nhận lúc" hiện chậm 7 tiếng)

Mục đích: NCC trả lại 50.000 (5% của 1.000.000). Bán trước 7 hộp để thấy app chia khoản này: phần của 3 hộp còn tồn trừ vào giá trị tồn, phần của 7 hộp đã bán trừ vào giá vốn. Ghi nhận xong **không hoàn tác được**.

**Phần 1 — Bán 7 hộp**

1. Tài khoản **Chủ**: tạo đơn bán → Khách lẻ → **Thức ăn B** × `7` → trả đủ tiền mặt → hoàn tất.
   - Phải thấy: đơn **1.050.000**.

**Phần 2 — Thử số tiền khác đề xuất**

2. Kho → **Giá trị kho** → thẻ "Ghi nhận chiết khấu đạt mốc" → **Ghi nhận**.
   - Phải thấy: Đã mua **10 / 10 hộp**, Tổng tiền mua **1.000.000**, Mức chiết khấu **5%**, Đề xuất **50.000**; ô Số tiền ghi nhận điền sẵn 50.000.
3. Số chứng từ `Ck-01`, ngày để hôm nay. Sửa số tiền thành `40000`, để trống lý do → bấm **Ghi nhận 40.000 đ**.
   - Phải thấy: "Nhập lý do khi số tiền khác đề xuất"; không hiện hộp xác nhận, không ghi gì.

**Phần 3 — Ghi nhận thật**

4. Sửa số tiền lại thành `50000`, chờ khoảng 1 giây, đọc bảng **Phân bổ (xem trước)**.
   - Phải thấy: Tồn / mua **3 / 10 hộp**; giảm giá trị tồn **15.000**; giảm giá vốn **35.000**; bình quân **100.000 → 95.000**.
5. Bấm **Ghi nhận 50.000 đ** → hộp hỏi "Ghi nhận chiết khấu 50.000 đ?" → **Ghi nhận**.
   - Phải thấy: hộp "Đã ghi nhận chiết khấu", giảm giá trị tồn 15.000, giảm giá vốn hàng đã bán 35.000.
6. Bấm **Đóng**, xem chi tiết `Muốc thức ăn B`.
   - Phải thấy: trạng thái **"Đã ghi nhận"**, không còn nút Ghi nhận chiết khấu.

**Phần 4 — NCC C lại tạo được chương trình mới**

7. Kho → **Tồn kho** → **Thức ăn B** → **So sánh nhà cung cấp** → bấm **Thêm ưu đãi** ở dòng NCC C.
   - Phải thấy: biểu mẫu Tạo chương trình điền sẵn **NCC C** và **Thức ăn B**. Bấm **Hủy**, không lưu.

**Claude kiểm DB:** 1 khoản 50.000 (15.000 tồn, 35.000 giá vốn); Thức ăn B 3 / 285.000; vẫn chỉ 3 chương trình.  
_Tham chiếu: GV-12.4, GV-12.5_

## G. Giá vốn

Trước G01: tối 24/12/2026 có lần tính bấm nhầm `GV-2612-02` đang chờ công bố. Phải **Bỏ lần tính** này trước, **không công bố**: công bố là khoá luôn phương pháp, G01 không làm được; để chờ thì G03, G04 bị chặn.

### TH07-G01 — Chọn phương pháp

**KQ:** ✅ 24/12/2026 (người dùng báo đạt; Dev: `PERIODIC`, chưa công bố, `GV-2612-02` đã bỏ)

Mục đích: đổi cách tính giá vốn sang Bình quân cuối kỳ. Bình quân **liên hoàn** tính lại sau mỗi lần nhập; bình quân **cuối kỳ** lấy một giá trung bình cho cả tháng. Chỉ đổi được khi chưa công bố giá vốn lần nào.

1. Kho → **Giá trị kho** → thẻ Công bố giá vốn kỳ 12/2026 → **Xem và công bố** → chữ đỏ **Bỏ lần tính** (góc dưới bên trái). **Không bấm Công bố giá vốn.**
   - Phải thấy: app về thẳng Giá trị kho, thẻ Công bố giá vốn không còn.
2. Ở khối Giá vốn, dòng "Chính sách: Bình quân liên hoàn" → **Đổi**.
   - Phải thấy: hộp "Chọn phương pháp giá vốn", ghi "Chỉ đổi được trước lần công bố giá vốn đầu tiên."; mỗi phương pháp có một câu giải thích.
3. Chọn **Bình quân cuối kỳ** → **Lưu**.
   - Phải thấy: dòng chính sách ghi **Bình quân cuối kỳ**; có nút **Cập nhật giữa kỳ**, **không có** nút "Chốt kỳ 12/2026" vì tháng chưa hết. **Đừng bấm** Cập nhật giữa kỳ, để G03.

**Claude kiểm DB:** Phương pháp là cuối kỳ (`PERIODIC`), chưa có lần công bố, không còn lần tính nào chờ.  
_Tham chiếu: GV-7_

### CB-2 — Bán và nhập thêm Nobivac

**KQ:** ✅ 24/12/2026 (`DH202612240003`, `PN-261224-09`, `DH202612240004`). Có thêm một đơn Nobivac × 1 `DH202612240002` trước bước 1, nên số còn lại lệch 1 lọ so với kịch bản gốc; đã tính lại các ca sau theo số thật.

Mục đích: tạo số liệu để hai cách tính giá vốn ra kết quả khác nhau. Nhập hai lần với giá khác nhau (10.000 và 13.000), bán xen giữa. Phải làm **đúng thứ tự**.

1. Bán hàng, Khách lẻ: **Nobivac** × `30`, giá để nguyên 20.000, trả đủ tiền mặt.
   - Phải thấy: tổng **600.000**. Ghi lại số đơn.
2. Kho → Lập phiếu nhận → **NCC A** → **Nobivac**: SL `50`, đơn giá `13000`, lô `NB02`, hạn dùng `31/12/2027` → Ghi nhận.
   - Phải thấy: thành tiền **650.000** trước khi ghi nhận. Ghi lại số phiếu.
3. Bán hàng, Khách lẻ: **Nobivac** × `40`, giá để nguyên, trả đủ tiền mặt.
   - Phải thấy: tổng **800.000**. Ghi lại số đơn.
4. Tồn kho → **Nobivac**, xem khối Lô và hạn dùng.
   - Phải thấy: còn **79 lọ**; NB01 (hạn 30/06/2027) còn **29**, NB02 (hạn 31/12/2027) còn **50**. App bán lô hết hạn sớm trước.

**Claude kiểm DB:** Giá vốn ba đơn 10.000, 300.000 và 450.420, đều là giá tạm; Nobivac 79 / 889.580.  
_Tham chiếu: GV-5.1_

### TH07-G02 — Giá tạm trước khi tính

**KQ:** ✅ 24/12/2026 (người dùng báo đạt, không có ảnh; Dev khớp)

Mục đích: chỉ xem, không nhập gì. Đã chọn Bình quân cuối kỳ nhưng chưa công bố lần nào, nên chưa có giá chính thức; app tạm dùng bình quân liên hoàn để xuất kho và phải nói rõ đó là giá tạm.

**Làm xong cả 3 giao dịch của CB-2 rồi mới làm ca này.** Nếu Nobivac còn 100 lọ, bình quân 10.000 thì CB-2 chưa xong.

1. Kho → **Tồn kho** → bấm dòng **Nobivac**.
   - Phải thấy: hộp chi tiết tồn Nobivac, Tồn vật lý **79 lọ**.
2. Kéo xuống thẻ **GIÁ VỐN** (góc dưới bên trái hộp, dưới bảng Lô và hạn dùng).
   - Phải thấy đủ 4 dòng:

     | Dòng | Giá trị |
     |---|---|
     | Giá vốn chính thức | **Chưa công bố** |
     | Bình quân liên hoàn | **11.261 đ/lọ** |
     | Giá trị tồn (sổ) | **889.580 đ** |
     | Phương pháp | Bình quân cuối kỳ. Xuất kho đang dùng giá tạm (bình quân liên hoàn). |
3. Bấm **Lịch sử giá vốn** (chữ xanh, góc dưới bên trái hộp).
   - Phải thấy: hộp "Lịch sử giá vốn" **trống**, ghi "Chưa có giá vốn chính thức" và "Sản phẩm đang dùng giá tạm theo bình quân liên hoàn cho tới lần công bố đầu tiên."
4. Bấm **X** đóng hộp Lịch sử, rồi đóng hộp chi tiết tồn.

**Vì sao là 11.261:** nhập 100 × 10.000 = 1.000.000; bán 1 rồi bán 30 trừ 310.000, còn 69 / 690.000; nhập 50 × 13.000 = 650.000, thành 119 / 1.340.000 = **11.260,5/lọ**; bán 40 trừ 450.420, còn **79 / 889.580**.

**Claude kiểm DB:** Không có gì mới được ghi.  
_Tham chiếu: GV-5.1_

### TH07-G03 — Bị chặn khi còn phiên kiểm kê

**KQ:** ✅ 24/12/2026 (phiên `KK-261224-04` đã hủy, lần tính bị chặn `GV-2612-03`). Lỗi phát hiện, người dùng quyết định **không sửa**: hủy phiên xong, mở lại lần tính vẫn báo "Còn 1 việc chặn"; thiết kế SCR-074 yêu cầu đổi sang "Đã xử lý hết việc chặn".

Mục đích: còn phiên kiểm kê đang mở thì số tồn chưa chắc đúng, nên app không cho công bố giá vốn. Ca này mở một phiên để thử bị chặn, rồi hủy phiên.

1. Kho → **Kiểm kê** → **Tạo phiên kiểm kê** → **Theo sản phẩm** → **Vòng cổ** → **Mở phiên kiểm kê** → **Mở phiên**.
   - Phải thấy: màn đếm có Vòng cổ. **Không đếm, không nộp.** Ghi lại số phiên.
2. Kho → **Giá trị kho** → **Cập nhật giữa kỳ**.
   - Phải thấy: trang "Tính giá vốn kỳ 12/2026", Phạm vi **Toàn bộ sản phẩm**, phương pháp **Bình quân cuối kỳ**.
3. Bấm **Tính giá vốn**.
   - Phải thấy: "Chưa công bố được — xử lý 1 việc rồi tính lại", việc cần xử lý là "Có phiên kiểm kê chưa ghi nhận". Góc dưới bên phải là **Tính lại**, **không có** nút Công bố giá vốn.
4. Bấm **Mở kiểm kê** ngay cạnh dòng đó → mở phiên Vòng cổ vừa tạo → chữ đỏ **Hủy phiên** (góc dưới bên trái) → lý do `Thử chặn giá vốn` → **Hủy phiên**.
   - Phải thấy: phiên ghi **"Đã hủy phiên"**, không tạo điều chỉnh.

**Claude kiểm DB:** 1 lần tính bị chặn vì `STOCKTAKE_OPEN`; phiên đã huỷ; Vòng cổ vẫn 120.  
_Tham chiếu: GV-6.3_

### TH07-G04 — Tính giữa kỳ và rà soát

**KQ:** ✅ 25/12/2026 (`GV-2612-04`, tính lúc 23:38 ngày 24/12). Đã sửa app: ghim cột tên ở Chi tiết tính; hộp Đối chiếu trừ chiết khấu NCC ở cột Cuối kỳ (Thức ăn B hết lệch 5.000) và trừ cùng chiều với bảng trên

Mục đích: tính giá vốn cuối kỳ thật và rà số trước khi công bố. Mới là bản xem trước, chưa ghi gì vào sổ. Từ ca này tới hết bước công bố của G06, **không bán hàng, không nhập hàng**.

1. Mở **hai tab** trình duyệt, cả hai: Kho → Giá trị kho → **Cập nhật giữa kỳ**, dừng ở trang "Tính giá vốn kỳ 12/2026". **Tab 2 để nguyên** cho G05, không bấm, không tải lại.
2. Tab 1: bấm **Tính giá vốn**.
   - Phải thấy: nhãn **"Sẵn sàng công bố"** và dải 4 số:

     | Ô | Giá trị |
     |---|---:|
     | Giá trị tồn cuối | **76.635.401 đ** |
     | Giá vốn xuất | **17.599.150 đ** |
     | Ghi khi công bố · giá vốn xuất | **+20.730** |
     | Ghi khi công bố · giá trị tồn | **−20.730** |
3. Ở **Tóm tắt**, xem **Có điều chỉnh**, rồi bấm **Tất cả**.
   - Phải thấy: Có điều chỉnh **2** (Nobivac và Vòng cổ), Tất cả **10**; dòng cuối "8 sản phẩm còn lại giữ giá vốn, không tạo điều chỉnh".
4. Bấm **Chi tiết tính**, xem hai dòng Nobivac và Vòng cổ, rồi dòng cuối bảng.
   - Phải thấy "Kiểm cân bằng: **Khớp**" và:

     | | Tồn đầu | Nhập | Xuất bán | Tồn cuối | Liên hoàn | Cuối kỳ | Điều chỉnh |
     |---|---:|---:|---:|---:|---:|---:|---:|
     | Nobivac | 0 | 150 / 1.650.000 | 71 / **781.000** | 79 / **869.000** | 11.261 | **11.000** | **−20.580** |
     | Vòng cổ | 0 | 121 / 1.228.151 | 1 / 10.150 | 120 / 1.218.001 | 10.151 | 10.150 | −150 |
   - Xuất bán là số **sau** điều chỉnh. Nobivac lúc bán ghi 760.420, tính lại theo cuối kỳ là 781.000, nên giá trị tồn giảm 20.580.
5. Bấm **Đối chiếu Bình quân liên hoàn**, xem rồi **Đóng**.
   - Phải thấy: "Chỉ để đối chiếu; không dùng để công bố."; theo liên hoàn, giá trị tồn cuối **76.656.131**, giá vốn xuất **17.578.420**.
6. Dừng ở đây. **Chưa bấm Công bố giá vốn.**

**Claude kiểm DB:** Các dòng của lần tính đúng bảng; chưa ghi điều chỉnh nào vào sổ.  
_Tham chiếu: GV-5.1_

### TH07-G05 — Đang có lần tính chờ; bỏ lần tính

**KQ:** ⏭ Người dùng bỏ qua 25/12/2026

Mục đích: mỗi lúc chỉ được có một kết quả chờ công bố. Đang có một kết quả chờ mà tính thêm thì app phải chặn; muốn tính lại thì bỏ kết quả cũ trước.

1. Chỉ cần một tab: trên thanh địa chỉ, thay phần sau dấu `#` bằng `/warehouse/costing/new?kind=MID_PERIOD` → Enter → trang **"Tính giá vốn kỳ 12/2026"** chưa có số nào → bấm **Tính giá vốn**.
   - Phải thấy: "Chưa công bố được — xử lý 1 việc rồi tính lại", việc cần xử lý là "Đã có lần tính chờ công bố".
2. Bấm **Mở lần tính** cạnh dòng đó.
   - Phải thấy: đúng lần tính ở G04, giá trị tồn cuối **76.635.401**, nhãn "Sẵn sàng công bố".
3. Bấm chữ đỏ **Bỏ lần tính** (góc dưới bên trái).
   - Phải thấy: app về thẳng Giá trị kho, có lại nút **Cập nhật giữa kỳ**.
4. Bấm **Cập nhật giữa kỳ** → **Tính giá vốn**.
   - Phải thấy: ra lại **đúng 4 số** như G04.
5. Về **Giá trị kho**.
   - Phải thấy: thẻ "Công bố giá vốn kỳ 12/2026" có nút **Xem và công bố**; nút Cập nhật giữa kỳ **ẩn đi**.

**Claude kiểm DB:** Đúng một lần tính sẵn sàng công bố; các lần trước đã bị thay.  
_Tham chiếu: `RUN_PENDING_REVIEW`_

### TH07-G06 — Công bố

**KQ:** ✅ 25/12/2026 — `GV-2612-04` công bố lúc 01:03; đơn thử `DH202612250001` giá vốn 11.000 theo giá chính thức, Nobivac còn 78 lọ (NB01 28, NB02 50) / 858.000. Thẻ GIÁ VỐN hiện 11.000đ/lọ, hết câu giá tạm (ảnh lúc làm S04); bước 4 và 6 không có ảnh

Mục đích: biến kết quả tính ở G04 thành giá vốn chính thức, và kiểm đơn bán sau đó dùng đúng giá mới. Công bố xong thì **không hoàn tác** và **không đổi phương pháp** được nữa. Trước bước 3 không bán, không nhập gì.

1. Kho → **Giá trị kho** → **Xem và công bố**.
   - Phải thấy: vẫn đúng 4 số ở G04 (tồn cuối **76.635.401**, giá vốn xuất **17.599.150**, **+20.730**, **−20.730**), nhãn "Sẵn sàng công bố". Khác một số thì dừng, không công bố.
2. Bấm **Công bố giá vốn**.
   - Phải thấy: hộp "Công bố giá vốn kỳ 12/2026?", ghi "không sửa chứng từ lịch sử", giá vốn xuất **+20.730**, giá trị tồn **−20.730**.
3. Bấm **Công bố giá vốn** trong hộp.
   - Phải thấy: "Đã công bố giá vốn 12/2026", hai số +20.730 và −20.730, có **Xem báo cáo lãi gộp** và **Xem báo cáo tồn**.
4. Bấm **Đóng** → xem khối Giá vốn ở Giá trị kho.
   - Phải thấy: chính sách vẫn là Bình quân cuối kỳ, nút **Đổi biến mất**.
5. **Tồn kho** → **Nobivac**, xem thẻ GIÁ VỐN.
   - Phải thấy: Giá vốn chính thức **11.000 đ/lọ** (trước đây "Chưa công bố"), Giá trị tồn **869.000 đ**, dòng phương pháp không còn câu "giá tạm".
6. Bấm **Lịch sử giá vốn**.
   - Phải thấy: một dòng "Cập nhật giữa kỳ 12/2026", giá **11.000**, nhãn **"Đang dùng"**, ghi "Lần đầu công bố".
7. **Bán hàng**, Khách lẻ: **Nobivac** × `1`, giữ nguyên giá, trả đủ tiền mặt.
   - Phải thấy: tổng **20.000**; Tồn kho → Nobivac còn **78 lọ**, giá trị tồn **858.000 đ** (giảm đúng 11.000).

**Claude kiểm DB:** Lần tính đã công bố; bút toán điều chỉnh −20.580 (Nobivac) và −150 (Vòng cổ); đơn cuối giá vốn 11.000, không phải giá tạm.  
_Tham chiếu: GV-6.4, `COST_POLICY_LOCKED`_

### TH07-G07 — NV không xem được giá vốn

**KQ:** ⏭ Người dùng bỏ qua 25/12/2026

**Bước** (đăng nhập **NV**)

1. Kho → **Giá trị kho**.
2. **Báo cáo** → Lãi gộp, rồi Nhập hàng theo NCC, rồi Nhập – xuất – tồn.
3. Tồn kho → Nobivac.

**Phải thấy**

- Bước 1: "Bạn chưa có quyền xem giá vốn" — "Liên hệ chủ cửa hàng nếu cần.", không có số liệu nào.
- Bước 2: Lãi gộp và Nhập hàng theo NCC không tải được số. Nhập – xuất – tồn xem được số lượng, **không có** cột giá trị.
- Bước 3: thấy tồn và lô, không thấy giá vốn hay giá trị tồn.

**Claude kiểm DB:** Tài khoản NV không phải chủ cửa hàng.  
_Tham chiếu: GV-4 (che tiền)_

## B. Báo cáo

Tài khoản **Chủ**, kỳ **Tháng này** (12/2026).

### TH07-B01 — Lãi gộp theo sản phẩm

**KQ:** ✅ 25/12/2026 — lãi gộp 5.098.850, sau hao hụt 5.088.401, đủ 7 dòng; hộp Nobivac 792.000 / 648.000, Thức ăn B 665.000 / 385.000; khớp Dev

Mục đích: báo cáo lãi phải gộp đủ cả ba thứ đã làm trước đó: giá vốn lúc bán, phần điều chỉnh khi công bố (G06) và chiết khấu NCC (P06). Chỉ xem, không nhập gì.

1. Kho → tab **Báo cáo** → **Lãi gộp** → **Theo sản phẩm**, kỳ **Tháng này**.
   - Phải thấy ở khối trên cùng: Lãi sau hao hụt **5.088.401**, trên doanh thu thuần **22.674.000**, tỷ lệ lãi gộp **22,5%**; Giá vốn **17.575.150**, Hao hụt / huỷ **10.449**, Lãi gộp **5.098.850**.
   - Hao hụt 10.449 = thiếu 20.600 ở K02 trừ thừa 10.151 ở K03. Chân bảng ghi "không chia theo sản phẩm".
2. Nhìn bảng, xếp theo lãi giảm dần.
   - Phải thấy:

| Sản phẩm | Doanh thu thuần | Giá vốn sau điều chỉnh | Lãi gộp | Tỷ lệ |
|---|---:|---:|---:|---:|
| Hàng công nợ | 19.500.000 | 15.600.000 | 3.900.000 | 20,0% |
| **Nobivac** | 1.440.000 | 792.000 | **648.000** | 45,0% |
| **Thức ăn B** | 1.050.000 | 665.000 | **385.000** | 36,7% |
| Dây dắt | 520.000 | 400.000 | 120.000 | 23,1% |
| Thuốc Muỗi | 121.000 | 100.000 | 21.000 | 17,4% |
| Vòng cổ | 30.000 | 10.150 | 19.850 | 66,2% |
| Thuốc tẩy giun | 13.000 | 8.000 | 5.000 | 38,5% |

3. Bấm dòng **Nobivac**.
   - Phải thấy: giá vốn lúc bán **771.420**, điều chỉnh **+20.580**, chiết khấu NCC **0**, giá vốn sau điều chỉnh **792.000** (= 72 lọ × 11.000), lãi gộp **648.000**.
4. Đóng, bấm dòng **Thức ăn B**.
   - Phải thấy: giá vốn lúc bán **700.000**, điều chỉnh **0**, chiết khấu NCC **35.000** (trừ đi), giá vốn sau điều chỉnh **665.000**, lãi gộp **385.000**.

**Claude kiểm DB:** Tính lại tổng từ đơn bán và sổ giá trị, khớp màn hình.  
_Tham chiếu: GV-7_

### TH07-B02 — Lãi gộp theo đơn

**KQ:** ✅ 25/12/2026 — đủ 15 đơn, tổng 5.449.580 trên doanh thu 24.287.000 (22,4%), khớp Dev

**Bước**

1. Bấm **Theo đơn**, tìm bốn đơn Nobivac và đơn Thức ăn B.

**Phải thấy**

| Đơn | Doanh thu | Giá vốn lúc bán | Lãi gộp |
|---|---:|---:|---:|
| Nobivac × 1 (`DH202612240002`) | 20.000 | 10.000 | 10.000 |
| Nobivac × 30 (`DH202612240003`) | 600.000 | 300.000 | 300.000 |
| Nobivac × 40 (`DH202612240004`) | 800.000 | 450.420 | 349.580 |
| Nobivac × 1 (`DH202612250001`, G06) | 20.000 | 11.000 | 9.000 |
| Thức ăn B × 7 (`DH202612240001`) | 1.050.000 | 700.000 | 350.000 |

- Ba đơn bán trước công bố có nhãn **"Giá tạm"**, đơn 1 lọ ở G06 thì không.
- Có câu "Điều chỉnh giá vốn không chia xuống từng đơn."

**Claude kiểm DB:** Khớp giá vốn lưu trên từng dòng đơn.  
_Tham chiếu: GV-7_

### TH07-B03 — Nhập hàng theo NCC

**KQ:** ✅ 25/12/2026 — đã mở cả bốn NCC, cộng từng sản phẩm khớp tổng 94.260.000; Sữa tắm C mua 30, tặng 1

Mục đích: tiền mua theo từng nhà cung cấp phải khớp các phiếu nhận, và hàng tặng phải tách riêng khỏi hàng mua. Chỉ xem.

1. Báo cáo → **Nhập hàng theo NCC**, kỳ **Tháng này**.
   - Phải thấy: Tổng giá gốc **94.260.000** = tiền mua 94.230.000 + chi phí 50.000 − chiết khấu thương mại 20.000, và:

| NCC | Số phiếu | Chi phí − chiết khấu | Giá gốc | Chiết khấu đạt mốc |
|---|---:|---:|---:|---:|
| NCC A | 5 | +30.000 | **80.660.000** | — |
| Mua lẻ / khác | 2 | 0 | 11.100.000 | — |
| NCC B | 2 | 0 | 1.500.000 | — |
| NCC C | 2 | 0 | 1.000.000 | **50.000** |

2. Bấm **NCC B**.
   - Phải thấy: Sữa tắm C, SL mua **30**, SL tặng **1**, tiền mua và giá gốc **1.500.000**, đơn giá gốc **48.387,1 đ/hộp** (1.500.000 chia 31 hộp).

**Claude kiểm DB:** Khớp tổng các phiếu nhận trong tháng.  
_Tham chiếu: G5-7_

### TH07-B04 — Nhập – xuất – tồn

**KQ:** ✅ 25/12/2026 — cả 10 dòng khớp, tổng 76.624.401; thẻ kho Nobivac đủ 6 dòng, cuối kỳ 78 / 858.000, nhãn lô NB01 28, NB02 50. Chưa có ảnh bấm lọc từng lô

Mục đích: tồn trong báo cáo phải bằng đúng tổng từng lần nhập, bán ghi trong thẻ kho, kể cả khi xem riêng từng lô. Chỉ xem.

1. Kho → tab **Báo cáo** → **Nhập – xuất – tồn**, kỳ **Tháng này**.
   - Phải thấy: Tổng giá trị cuối kỳ **76.624.401**, và:

| | Đầu kỳ | Nhập | Xuất | Cuối kỳ | Giá trị cuối kỳ |
|---|---:|---:|---:|---:|---:|
| Nobivac | 0 | 150 | 72 | **78** | 858.000 |
| Thức ăn B | 0 | 10 | 7 | **3** | 285.000 |
| Sữa tắm C | 0 | 31 | 0 | **31** | 1.500.000 |
| Bát ăn | 0 | 40 | 2 | **38** | 391.400 |
| Thuốc A | 0 | 310 | 0 | **310** | 29.600.000 |

2. Cuộn bảng tới dòng cuối.
   - Phải thấy: chỉ các dòng cuộn; tiêu đề cột và chân bảng đứng yên; dòng cuối là Vòng cổ **120** / 1.218.001.
3. Bấm dòng **Nobivac**.
   - Phải thấy: "Thẻ kho · Nobivac", nhập **+150**, xuất **−72**, cuối kỳ **78**, giá trị **858.000**, và 6 dòng:

| Ngày | Việc | Nhập | Xuất | Tồn sau đó |
|---|---|---:|---:|---:|
| 24/12 | Nhận hàng, lô NB01 | 100 | | 100 |
| 24/12 | Bán | | 1 | 99 |
| 24/12 | Bán | | 30 | 69 |
| 24/12 | Nhận hàng, lô NB02 | 50 | | 119 |
| 24/12 | Bán | | 40 | 79 |
| 25/12 | Bán | | 1 | **78** |

4. Bấm **Lô NB01 · 28**, rồi **Lô NB02 · 50**.
   - Phải thấy: NB01 nhập 100, xuất 72, cuối kỳ **28**; NB02 nhập 50, xuất 0, cuối kỳ **50**. Mọi lần bán đều lấy từ NB01 vì lô này hết hạn trước.

**Claude kiểm DB:** Mỗi dòng khớp thẻ kho.

## Chạy cuối cùng

### TH07-S04 — Lô hết hạn

**KQ:** ✅ 25/12/2026 — `KK-261225-01`, hủy 50 lọ NB02 lý do Hết hạn, −550.000; Nobivac còn 28 lọ / 308.000, tổng kho 76.074.401. Bước 3 và 7–8 không có ảnh

Mục đích: hàng hết hạn vẫn nằm trong kho nhưng không được bán, và phải huỷ được đúng lô đó bằng kiểm kê.

App không cho sửa hạn dùng của lô đã nhập, nên phải đổi thẳng trên Dev. Chạy câu này trong SQL Editor của **Dev**, phải ra đúng **1 dòng**:

```sql
update inventory.lots l
set expiry_date = (now() at time zone 'Asia/Ho_Chi_Minh')::date - 1, expiry_precision = 'DAY'
from catalog.products p
where p.id = l.product_id and p.tenant_id = l.tenant_id
  and l.lot_code = 'NB02' and p.name = 'Nobivac'
  and l.tenant_id = 'bdfd60eb-0417-4321-b49d-ac3b596b9181'
returning l.lot_code, l.expiry_date;
```

1. Kho → **Tồn kho** → lọc **Hết hạn**.
   - Phải thấy: chỉ Nobivac, nhãn **"Có lô hết hạn"**.
2. Bấm **Nobivac**.
   - Phải thấy: khung đỏ "Có lô hết hạn. 50 lọ không đủ điều kiện bán."; tồn vật lý **78 lọ**, khả dụng **28 lọ**; giá trị tồn vẫn **858.000**.
3. **Bán hàng**, Khách lẻ: thêm **Nobivac**, sửa số lượng thành `30`.
   - Phải thấy: "Vượt tồn kho. Chỉ còn 28 lọ." Xem xong bỏ đơn, **không thanh toán**.
4. Về chi tiết tồn Nobivac → **Điều chỉnh lô hết hạn**.
   - Phải thấy: trang Tạo phiên kiểm kê, phạm vi đã chọn sẵn "Nobivac · Lô NB02", ghi "Hết hạn … · mở từ Chi tiết tồn".
5. Người đếm: bạn; lý do **Hàng hết hạn / hư hỏng** → **Mở phiên kiểm kê** → **Mở phiên**.
   - Phải thấy: màn đếm chỉ có một dòng Nobivac lô NB02, nhãn "Hết hạn".
6. Nhập đếm được `0` → **Nộp kết quả đếm** → **Nộp kết quả**.
   - Phải thấy: Theo sổ **50 lọ**, Đếm đầu 0 lọ, Chênh lệch **"Thiếu 50 lọ"**, lý do đã chọn sẵn **Hết hạn**.
7. Nhập đếm lại `0` (hoặc bấm **Vẫn 0**) → **Ghi nhận điều chỉnh** → **Ghi nhận**.
   - Phải thấy: "Đã ghi nhận kiểm kê KK-…".
8. **Tồn kho** → **Nobivac**.
   - Phải thấy: tồn và khả dụng đều **28 lọ**, giá trị **308.000**, hết khung đỏ; thẻ kho có dòng **Hết hạn −50**.

**Claude kiểm DB:** Biến động huỷ hàng −50, giá trị −550.000; Nobivac 28 / 308.000.  
_Tham chiếu: `EXPIRED`, GV-4 `WRITE_OFF`_
