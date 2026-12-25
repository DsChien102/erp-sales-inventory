# TH-02 — Sản phẩm & giá bán

Đặc tả: [TH-02](../requirements/TH-02-san-pham-va-gia-ban.md). Tài khoản Chủ, trừ khi ghi khác.

> **Đã đổi so với đặc tả:** tồn kho cơ bản (EP-05, SP-10, BR-20…27, blocker `missing_stock`) đã được Theme 7 thay. Tồn chỉ vào qua phiếu nhận (xem TH-07), nên file này không có ca tồn kho. **Sẵn sàng bán** = có đơn vị cơ sở + giá cơ sở + khung giá hợp lệ cho mọi đơn vị đang dùng + đủ trường bổ sung bắt buộc. Thiếu ảnh chỉ là khuyến nghị.
>
> **Thứ tự:** tạo sản phẩm trước, rồi đơn vị, rồi mới tới giá. Chạy theo đúng thứ tự mã, ca sau dùng dữ liệu của ca trước. TH02-01 và 02 giả định tổ chức **chưa** cấu hình khung giá cửa hàng; nếu đã cấu hình 30 % / 10 % thì ở TH02-02 khung `viên` có ngay 1.300 / 1.100 và SP "Sẵn sàng bán".

## A. Tạo sản phẩm

| Mã | Ca & bước | Kỳ vọng | Khổ | Tham chiếu | KQ |
|---|---|---|---|---|---|
| TH02-01 | **Tạo SP đầu tiên, tối thiểu.** Sản phẩm → Thêm → "Vòng cổ" chỉ có tên + ĐVCS `cái`, bỏ qua giá (để cách tính mặc định "Giá cửa hàng") → lưu. Tạo tiếp "Dây dắt" (`cái`) cùng cách | Lưu được, mở PCC, thẻ "Thiếu dữ liệu"; checklist readiness liệt kê "Thiếu giá cơ sở", "Thiếu khung giá bán". Khung `cái` đã có sẵn ở dạng "Đã cấu hình – chờ Giá cơ sở" | Chung | 2.3, US-03.6 | ✅ |
| TH02-02 | **Tạo SP có mã và giá cơ sở.** Sản phẩm → Thêm → tên "Thuốc tẩy giun", SKU `tg-01`, barcode `8930000000017` → ĐVCS `viên` → giá cơ sở 1.000 → khung giá để nguyên "Giá cửa hàng" → lưu (📱: bước này khoá nút đi tiếp, bấm "Lưu" ở góc trên) | Bước khung giá báo "Chưa cấu hình khung giá cửa hàng…" nhưng vẫn lưu được. Mở PCC; SKU thành `TG-01`, giá cơ sở 1.000. Thẻ "Thiếu dữ liệu", chỉ còn "Thiếu khung giá bán" (và khuyến nghị ảnh). Màn Khung giá bán: `viên` ghi "Chờ khung giá cửa hàng" (📱 "Chờ khung cửa hàng"). Khung tự có giá ở TH02-10 | Chung | BR-02, 2.4.3, US-02.1…02.8, US-06.2 FR-07 | ✅ |
| TH02-03 | **Kiểm trùng mã khi tạo.** Tạo SP mới, gõ SKU `TG-01` (rồi ` tg-01 `); gõ barcode `8930000000017` (của Thuốc tẩy giun) | Báo trùng ngay ở bước nhận diện, không cho lưu | Chung | BR-02 | ✅ |
| TH02-04 | **Tên trống.** Tạo SP chỉ gõ khoảng trắng ở tên | Không cho đi tiếp / lưu | Chung | BR-01 | ✅ |
| TH02-05 | **Ảnh.** Ở PCC SP bất kỳ → Ảnh: thêm 8 ảnh, thử thêm ảnh thứ 9; thêm tệp > 10 MB hoặc GIF; đổi ảnh mặc định; xoá 1 ảnh | Tối đa 8 ảnh; ảnh quá cỡ / sai định dạng bị từ chối; luôn đúng 1 ảnh mặc định | 📱 có action sheet "Thêm ảnh" kiểu iOS | BR-04 | ✅ |

## B. Đơn vị tính

| Mã | Ca & bước | Kỳ vọng | Khổ | Tham chiếu | KQ |
|---|---|---|---|---|---|
| TH02-06 | **Thêm quy đổi.** "Thuốc tẩy giun" → Đơn vị đo lường → thêm `Hộp` tỷ lệ 10 | Lưu thành `hộp` (chữ thường). Màn Khung giá bán có thêm dòng `hộp` chưa có khung; readiness vẫn báo "Thiếu khung giá bán" | Chung | BR-11, BR-15, 2.3 | ✅ |
| TH02-07 | **Quy đổi sai.** Thêm `viên` (trùng ĐVCS), `hộp ` (trùng, có dấu cách), tỷ lệ 0 | Bị chặn từng trường hợp | Chung | BR-11, BR-16 | ✅ |
| TH02-08 | **ĐVCS không đổi được.** Ở SP đã có ĐVCS, tìm cách đổi ĐVCS | Không có thao tác đổi / bị chặn | Chung | BR-10 | ✅ |
| TH02-09 | **Tắt, xoá đơn vị.** Thêm `vỉ` = 5 viên (chưa có khung) → xoá được. Thêm `lốc` = 20, đặt khung giá "Nhập thủ công" 26.000 / 22.000 → thử xoá → tắt → bật lại | `vỉ` xoá được. `lốc` có khung giá thì không cho xoá, gợi ý "Tắt đơn vị"; tắt xong `lốc` không còn tính vào readiness và không hiện khi bán; bật lại được | Chung | BR-13, BR-14 | ✅ |

## C. Giá cơ sở & khung giá

| Mã | Ca & bước | Kỳ vọng | Khổ | Tham chiếu | KQ |
|---|---|---|---|---|---|
| TH02-10 | **Khung giá cửa hàng.** Thêm → Thiết lập → Sản phẩm → **Giá sàn & Giá niêm yết** → lãi 10 %, sàn 30 % → lưu; sửa thành lãi 30 %, sàn 10 % → lưu → "Áp dụng". Mở lại khung giá của "Thuốc tẩy giun" và "Vòng cổ" | Sàn > lãi bị chặn. Lưu được 30/10, có dòng ở "Lịch sử thay đổi" của khung giá cửa hàng. Khung `viên` đang chờ tự tính thành **1.300 / 1.100**. "Vòng cổ" chưa có giá cơ sở nên vẫn chờ | Chung | BR-35, BR-37, US-06.4, US-06.5 | ✅ |
| TH02-11 | **Khung giá theo cửa hàng (ví dụ 2.4.1).** "Thuốc tẩy giun" → Khung giá bán → `hộp` → "Theo khung giá cửa hàng" → lưu | Hộp: niêm yết **13.000**, sàn **11.000**. Hết blocker → "Sẵn sàng bán" | Chung | 2.4.1, US-06.3 | ✅ |
| TH02-12 | **Khung giá thủ công.** Tạo "Hàng công nợ" (`cái`, giá cơ sở 400.000) → khung `cái` "Nhập thủ công": niêm yết 500.000, sàn 600.000 → sửa sàn 450.000 | Sàn > niêm yết bị chặn. Lưu 500.000 / 450.000 | Chung | BR-32 | ✅ |
| TH02-13 | **Tự động riêng.** "Vòng cổ": giá cơ sở 20.000 → khung `cái` "Tự động riêng" lãi 50 %, sàn 20 % | Niêm yết 30.000, sàn 24.000 | Chung | 2.4.2 | ✅ |
| TH02-14 | **Khung giá chờ.** "Dây dắt" (chưa có giá cơ sở) → Khung giá bán → `cái` (đã chờ sẵn từ TH02-01; mở và lưu lại "Theo khung giá cửa hàng"). Sau đó nhập giá cơ sở 10.000 | Trước: "Đã cấu hình – chờ Giá cơ sở", readiness còn "Thiếu khung giá bán". Sau: khung tự tính 13.000 / 11.000, SP "Sẵn sàng bán" | Chung | BR-39, 2.4.3 | ✅ |
| TH02-15 | **Đổi giá cơ sở → tính lại.** "Thuốc tẩy giun" giá cơ sở 1.000 → 2.000. Xem khung giá; xem khung của "Hàng công nợ" khi đổi giá cơ sở của nó | Khung viên/hộp (theo cửa hàng) đổi thành 2.600/2.200 và 26.000/22.000; lịch sử ghi "Tự động do Giá cơ sở thay đổi". Khung thủ công giữ nguyên. **Đặt lại giá cơ sở 1.000** sau ca này | Chung | BR-38, 2.4.2 | ✅ |
| TH02-16 | **Đổi khung giá cửa hàng → tính lại.** Đổi lãi 30 % → 40 % → xác nhận "Áp dụng quy tắc lên sản phẩm đã có giá?". Sau đó đặt lại 30 %, **cũng chọn áp dụng** | Mọi khung "Theo khung giá cửa hàng" tính lại (hộp niêm yết 14.000, sàn giữ 11.000); khung thủ công / tự động riêng giữ nguyên. Đặt lại xong hộp về 13.000 | Chung | BR-37 | ✅ |
| TH02-17 | **Ghi đè khung đã có giá.** "Hàng công nợ": đổi khung thủ công sang "Theo khung giá cửa hàng" → huỷ ở hộp xác nhận | Hỏi xác nhận ghi đè; huỷ thì giữ 500.000 / 450.000 | Chung | BR-33 | ✅ |

## D. Thông tin bổ sung

| Mã | Ca & bước | Kỳ vọng | Khổ | Tham chiếu | KQ |
|---|---|---|---|---|---|
| TH02-18 | **Tạo nhóm & trường.** Thiết lập → Sản phẩm → **Nhóm & trường thông tin** → "Tạo mẫu mặc định" (nút chỉ hiện khi chưa có nhóm nào) → thêm nhóm "Thuốc thú y" với trường "Hoạt chất" (Văn bản, bắt buộc, cho tìm kiếm) và "Dạng bào chế" (Tuỳ chọn: Viên, Lọ; cho lọc). Thêm trường trùng tên trong nhóm; Tuỳ chọn không có lựa chọn | Mẫu tạo 2 nhóm "Thông tin thuốc" (Thành phần, Chỉ định), "Quy cách & bảo quản" (Bảo quản), không trường nào bắt buộc; nút mẫu biến mất. Trùng tên / Tuỳ chọn rỗng bị chặn. Văn bản không có cờ "Cho phép lọc" | Chung | BR-40, BR-45, BR-46, BR-48 | ✅ |
| TH02-19 | **Ảnh hưởng readiness.** Mở PCC "Thuốc tẩy giun" → nhập "Hoạt chất" = Albendazole, "Dạng bào chế" = Viên. Xem danh sách SP | Trước khi nhập: có thẻ nhóm "Thuốc thú y", SP "Thiếu dữ liệu". Nhập xong lại "Sẵn sàng bán". Nhóm áp cho **mọi SP**: Vòng cổ, Dây dắt, Hàng công nợ… cũng thành "Thiếu dữ liệu" cho tới TH02-20 | Chung | BR-43, BR-44 | ✅ |
| TH02-20 | **Bắt buộc khi tạo; tạm tắt; đổi kiểu.** Tạo SP mới tới bước nhóm "Thuốc thú y", bỏ trống "Hoạt chất" → lưu (rồi huỷ tạo). Đổi kiểu "Hoạt chất" sang Số. Tạm tắt trường "Hoạt chất" → bật lại → **bỏ cờ Bắt buộc** | Khi tạo: "Trường này là bắt buộc", không lưu được. Đổi kiểu trường đã có giá trị bị chặn. Tạm tắt: không hiện khi tạo/sửa, không tính readiness, giá trị cũ vẫn giữ (bật lại thấy). Bỏ bắt buộc xong mọi SP hết blocker này (cần cho TH-05) | Chung | BR-42, BR-44, BR-47 | ✅ |

## E. Danh sách, vòng đời, lịch sử

| Mã | Ca & bước | Kỳ vọng | Khổ | Tham chiếu | KQ |
|---|---|---|---|---|---|
| TH02-21 | **Tìm & lọc.** Tìm "thuoc tay" (không dấu), "tg-0" (tiền tố SKU), "albendazole" (trường cho tìm kiếm), barcode `8930000000017`. Lọc trạng thái, lọc "Dạng bào chế" = Viên | Các từ khoá đều ra đúng SP. SP đang KD xếp trước. Lọc "Viên" ra "Thuốc tẩy giun" | 🌐 bảng + bộ lọc bên; 📱 chip + sheet lọc | BR-07, BR-08, US-01.1…01.4 | ✅ |
| TH02-22 | **Ngừng & kinh doanh lại.** "Vòng cổ" → Nâng cao → Ngừng kinh doanh → mở màn bán hàng tìm "Vòng cổ" → Kinh doanh lại | Thao tác nguy hiểm nằm trong "Nâng cao" / menu, không hiện sẵn. Ngừng KD: nhãn "Ngừng KD", không tìm thấy khi bán. Kinh doanh lại bán được lại. (Khi SP còn tồn > 0 phải xác nhận cảnh báo, thử lại sau TH-07) | Chung | BR-50, BR-54 | ✅ |
| TH02-23 | **Xoá SP & dùng lại mã.** Tạo "SP nháp" SKU `XOA-01` → Xoá → tạo SP khác SKU `XOA-01` | SP đã xoá biến khỏi danh sách, không có chip "Đã xoá", không có khôi phục. SKU dùng lại được | Chung | BR-02, BR-51 | ✅ |
| TH02-24 | **Quản lý theo lô.** Tạo "Nobivac" (`lọ`, bật "Quản lý theo lô" và "Bắt buộc hạn dùng", giá cơ sở 15.000, khung theo cửa hàng). Tạo "Thuốc A", "Thức ăn B", "Sữa tắm C" (`hộp`, không lô, giá cơ sở 120.000, khung theo cửa hàng). Sau khi Nobivac đã nhập kho (TH-07), mở Sửa hồ sơ | Bốn SP "Sẵn sàng bán". Khi SP đã có biến động kho, công tắc "Quản lý theo lô" bị khoá | Chung | TH-07 điểm chạm | ✅ |
| TH02-25 | **Lịch sử thay đổi.** PCC "Thuốc tẩy giun" → Lịch sử thay đổi | Có các dòng hồ sơ, đơn vị, giá cơ sở, khung giá (kể cả tự động), trường bổ sung, mỗi dòng có trước/sau, người, thời điểm | Chung | BR-53, US-08.5 | ✅ |
