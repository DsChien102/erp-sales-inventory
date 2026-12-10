// Danh sách ca dùng chung: main.js, viewer.js, tools/capture.mjs.
// Mỗi màn thuộc một nhóm (đợt): list (đợt 1), pcc (đợt 2), sub (đợt 3), settings (đợt 4).
// Mỗi state: [mã, nhãn ngắn, điều cần nhìn]. Mỗi ca vẽ ở cả hai khổ (iPhone 390, Web 1280).
export const GROUPS = [
  { id: 'list', title: 'Danh sách & tạo (đợt 1)' },
  { id: 'pcc', title: 'PCC (đợt 2)' },
  { id: 'sub', title: 'Màn con của sản phẩm (đợt 3)' },
  { id: 'settings', title: 'Cài đặt sản phẩm (đợt 4)' },
];

export const SCREENS = [
  {
    id: 'list', group: 'list', code: 'SP-01', title: 'Danh sách sản phẩm', route: '/products/items', states: [
      ['loaded', 'Có dữ liệu', 'App bar "Sản phẩm" + "48 sản phẩm" + nút ⋮ (bấm không làm gì). Ô tìm đủ ngang (nút lọc đã bỏ). 6 chip: "Tất cả (48)", "Sẵn sàng bán (31)", "Thiếu dữ liệu (17)", "Ngừng KD (3)" có số; "Còn hàng", "Hết hàng" không số (chip "Đã xóa" đã bỏ 2026-11-30; bỏ hẳn khôi phục 2026-12-06). Không có hàng đầu danh sách (số kết quả / sắp xếp). Thẻ: ảnh 60 (hoặc ô xám có icon ảnh), tên, tên thương mại, ô trường bổ sung chữ 11, rồi giá | ĐVT chữ thường | tồn là **số trơn không đơn vị** ("24"), hết hàng → "Hết" chữ vàng. "Cát vệ sinh cho mèo" đang ngừng kinh doanh nhưng thẻ không có dấu gì; thẻ cũng không cho biết sản phẩm sẵn sàng bán hay thiếu dữ liệu. Giá thiếu là "_" (ĐVT thiếu là "–"). Web (thiết kế lại, chốt 2026-11-30): một thẻ bảng đủ bề ngang — tab Trạng thái có số, hàng tìm · Tồn kho (Tất cả / Còn hàng / Hết hàng) — không có nút Lọc thông tin bổ sung, dòng ngừng KD có nhãn "Ngừng KD" cạnh tên như iPhone (thêm 2026-12-06), bảng Sản phẩm | Thông tin bổ sung | Giá bán | ĐVT | Tồn kho, chân thẻ "Hiển thị n / 48 sản phẩm"; nút "Tạo sản phẩm" ở tiêu đề thay nút +. Flutter hiện tại là 2 cột (danh sách 360 + "Chọn một sản phẩm để xem chi tiết."). iPhone (thiết kế lại, chốt Live 2026-12-03, list.js): thanh tiêu đề "Sản phẩm" + số (bỏ ⋮, không nút quét mã); ô tìm + nút "Tồn kho" (gom Còn hàng / Hết hàng, đang lọc → nhãn bộ lọc nền brand); 4 chip Trạng thái số riêng; "Hiển thị n / 48 sản phẩm"; danh sách phẳng ảnh 40, dòng phụ "tên thương mại · trường bổ sung", phải giá + chấm tồn "24 hộp" / "Hết hàng"; nhãn "Ngừng KD"; giá thiếu "Chưa có giá".'],
      ['loading', 'Đang tải', '8 thẻ khung (ảnh 60 + 3 vạch + hàng 3 ô) nền surfaceAlt trên thẻ trắng (nhạt, khó thấy). App bar "0 sản phẩm"; chip chưa có số.'],
      ['search', 'Đang tìm', 'Từ khoá "amox": nút × trong ô; chip và số trên app bar không đổi (vẫn tổng toàn bộ). Không có dòng "n kết quả".'],
      ['chip-ready', 'Chip "Sẵn sàng bán"', 'Chip xanh; danh sách lọc ở máy chủ.'],
      ['chip-inactive', 'Chip "Ngừng KD"', 'Một sản phẩm ngừng kinh doanh; thẻ vẫn trông như đang bán.'],
      ['chip-in-stock', 'Chip "Còn hàng"', 'Lọc **cục bộ** trên các dòng đã tải (20 dòng đầu), không gọi máy chủ: sản phẩm còn hàng ở trang sau không hiện. Cột tồn là số trơn ("24"), không có đơn vị.'],
      ['chip-out-of-stock', 'Chip "Hết hàng"', 'Như "Còn hàng": lọc cục bộ, gồm cả sản phẩm ngừng kinh doanh; cột tồn ghi "Hết" chữ vàng.'],
      ['end', 'Cuối danh sách', '"Đã ở cuối danh sách" bodySmall xám, đệm dọc 16. Đã tải hết nên "Còn hàng (29)" / "Hết hàng (19)" có số.'],
      ['more', 'Đang tải thêm', 'Cuộn tới cuối: thêm thẻ khung dưới thẻ cuối (Flutter thêm 20 = pageSize).'],
      ['empty', 'Chưa có sản phẩm', 'Hộp rỗng canh giữa: icon hộp, "Chưa có sản phẩm nào được tạo", nút chính "+ Tạo sản phẩm" cách 32. Nút + nổi vẫn hiện (hai lối cùng việc).'],
      ['empty-filter', 'Chip không ra kết quả', '"Không có sản phẩm "Thiếu dữ liệu"" (ngoặc kép lồng ngoặc kép), không mô tả, không nút.'],
      ['no-result', 'Không kết quả', 'Tìm "xyz": "Không tìm thấy sản phẩm" + "Hãy thử tìm kiếm với từ khóa khác hoặc tạo sản phẩm mới." — không có nút "Xóa từ khóa" hay "Tạo sản phẩm".'],
      ['error', 'Lỗi tải', 'Sửa 2026-12-06 (TH-02 L-07): chữ đỏ "Lỗi: Đã xảy ra lỗi. Vui lòng thử lại." + nút "Thử lại" bên dưới. Lỗi không có quyền thì không có nút.'],
      ['error-permission', 'Không có quyền xem', 'Không có màn "không có quyền" riêng: vẫn ô tìm, chip, nút + và dòng đỏ "Lỗi: Bạn không có quyền thực hiện thao tác này."; app bar "0 sản phẩm".'],
      ['stock-sheet', 'Sheet Tồn kho (iPhone)', 'T2-F1 (chốt 2026-12-07): bấm nút "Tồn kho" trên iPhone mở sheet đáy "Lọc theo tồn kho": 3 dòng 52 "Tất cả" / "Còn hàng  n" / "Hết hàng  n" (số từ máy chủ, KI-12), dòng đang chọn có ✓ xanh; chạm là áp và đóng. Web không có ca này (lọc tồn là nút phân đoạn trên bảng).'],
    ],
  },
  {
    id: 'create', group: 'list', code: 'SP-03', title: 'Tạo nhanh sản phẩm', route: '/products/items/new', states: [
      ['new', 'Mới mở', 'iPhone (thiết kế lại, chốt Live 2026-12-03, createPage; T2-F5 2026-12-08 người dùng chốt: bỏ "Bỏ qua" và màn "Các mục"): mỗi bước một màn — app bar ← (thoát) · tiêu đề · nút chữ "Lưu"; dải tiến độ N đoạn + "Bước i/N · Tiếp theo: …"; thân chỉ một bước (tiêu đề 22 + mô tả + ô; bước 1 có hộp mẹo "Chỉ cần tên nội bộ là lưu được…"); chân "‹ Quay lại" (về bước trước; bước 1 không có) | "Tiếp" (bước cuối "Lưu sản phẩm"); toast nằm trên chân. Web (thiết kế lại, chốt 2026-11-30; T2-F5 2026-12-08: từ 840 thay 1024; người dùng chốt: mỗi lần một mục): cột mục lục 264 bên trái (số / ✓ / !, tên mục, trạng thái; mục đang chọn tô xanh nhạt, chữ đậm xanh) + bên phải **chỉ thẻ của mục đang chọn** (không form dài để cuộn; ấn mục ở cột trái để đổi; không Bỏ qua / Tiếp), chân dính Huỷ | Lưu sản phẩm canh phải; toast nằm trên chân. iPhone: toàn màn ngoài khung. Nút ← là arrowBack có thân (màn khác trong khung dùng ‹). 7 thẻ bước, bước 1 mở. Nhãn ô VFieldLabel 14 đậm. SKU | Barcode chia đôi; nút quét mã trong ô Barcode **bấm không làm gì**. Hai ô gạt "Quản lý theo lô" | "Bắt buộc hạn dùng" chia đôi, chữ xuống 2 dòng trên iPhone; ô hạn dùng mờ. "Bỏ qua" (chữ xám) | "Tiếp". Chân dính "Huỷ" | "Lưu sản phẩm" (mờ tới khi nhập gì đó).'],
      ['filled', 'Bước 1 · đã nhập', 'Đủ ô + bật lô → ô "Bắt buộc hạn dùng" sáng. "Lưu sản phẩm" bật.'],
      ['name-error', 'Bước 1 · thiếu tên', 'Chỉ nhập tên thương mại rồi Lưu: lỗi dưới "Tên nội bộ" + toast đỏ "Vui lòng nhập tên nội bộ sản phẩm." **đè lên chân "Huỷ | Lưu sản phẩm"**. Bấm "Tiếp" khi chưa có tên thì không báo gì.'],
      ['duplicate', 'Trùng SKU', 'Lỗi đỏ dưới SKU; nút chữ "↗ Mở sản phẩm "…"" (TextButton, chữ 13 xanh) dưới hàng SKU / Barcode.'],
      ['images-empty', 'Bước 2 · chưa có ảnh', 'iPhone (chốt Live 2026-12-03): bỏ dòng "Chưa có ảnh" (trùng ý câu hướng dẫn), chỉ còn lưới 3 cột ô "+ Thêm" và một câu xám. Lưới 3 cột: chỉ ô "+ Thêm" (viền nhạt). Dưới là **hai dòng xám liền nhau**: "Chạm vào ảnh để đặt làm ảnh mặc định. Tối đa 8 ảnh." và "Chưa có ảnh" (chữ 12).'],
      ['images', 'Bước 2 · có ảnh', 'Ảnh bìa viền xanh 2 + nhãn "Mặc định"; một ảnh đang tải (phủ trắng + vòng); một ảnh lỗi (viền đỏ, "Lỗi tải"). Nút × tròn 24 trên mọi ảnh (vùng chạm 24). "Xem gallery" chữ xanh đậm. Câu "Một số ảnh tải lên thất bại — …".'],
      ['images-max', 'Bước 2 · đủ 8 ảnh', 'Không còn ô Thêm; "Đã đạt tối đa 8 ảnh." chữ vàng đậm + câu xám.'],
      ['unit', 'Bước 3 · Đơn vị cơ sở', 'Mô tả nhỏ; nhãn kiểu khác (13 đậm xám, lùi 4) và ô nhập kiểu Material (nền xám canvas, viền nhạt, cao ~40) khác ô VInput 44 ở bước 1. Khe dưới ô là 8 + 16.'],
      ['unit-dropdown', 'Bước 3 · gợi ý đơn vị', 'iPhone (chốt Live 2026-12-03, áp cả ca "Bước 3"): một câu mô tả dưới tiêu đề bước ("Đơn vị gốc để tính tồn/giá. Có thể bổ sung sau."), bỏ nhãn "Đơn vị cơ sở" lặp; ô VInput 44 (viền xanh khi đang gõ); gợi ý là danh sách gọn ngay dưới ô (bo 8, bóng, dòng 44: icon nhãn + tên). Gõ "h": danh sách nổi (bóng 8, bo 8) dưới ô: icon nhãn giá + tên đơn vị (hộp, hũ, chai). Không có dòng "Tạo đơn vị mới"; đơn vị lưu chữ thường. Web (sửa 2026-12-06): khi còn đang gõ, bước 4–5 vẫn "Cần đơn vị cơ sở" — chữ gõ dở không chảy sang bước giá.'],
      ['cost-no-unit', 'Bước 4 · chưa có ĐVT', 'Hộp vàng tự vẽ "Cần thiết lập đơn vị cơ sở ở bước trước rồi mới nhập được giá cơ sở." (chạm → về bước 3, không có dấu hiệu bấm được). "Bỏ qua" | "Tiếp" vẫn hiện.'],
      ['cost', 'Bước 4 · Giá cơ sở', 'T2-F5 (2026-12-08, TH-02 🔧 KI-14): câu mô tả "Giá cơ sở dùng để tính giá bán gợi ý.". Nhãn "Giá cơ sở (hộp)" kiểu nhỏ + ô tiền VInput 44 hậu tố "đ" (bước này lại dùng VInput, bước 3 thì không).'],
      ['price-store', 'Bước 5 · Giá cửa hàng', 'iPhone (chốt Live 2026-12-03, áp mọi ca bước 5): một câu mô tả dưới tiêu đề bước; cách tính là thanh phân đoạn 3 ô; giá gợi ý trong một thẻ hai dòng (tên + "+28%" xanh, phụ xám | số tiền 17 đậm) — phần trăm tối đa 2 số lẻ, sửa lỗi in "+28.000000000000004%". Web (T2-F5 2026-12-08, sửa kèm): nhãn thẻ gợi ý cũng gọn "(+28%)" / "(+14%)". Thủ công giữ hai ô tiền + lưu ý. 3 nút chọn cách tính (36 cao, chữ 13). "Quy tắc: Khung giá mặc định"; 2 thẻ gợi ý: tiêu đề **"(+28.000000000000004%)" / "(+14.000000000000002%)"** (tỉ lệ 0,28 / 0,14 × 100 in thẳng số thực; tỉ lệ tròn như 0,3 thì ra "(+30.0%)"), giá H3 xanh.'],
      ['price-store-loading', 'Bước 5 · đang tải quy tắc', 'Vòng xoay Material giữa.'],
      ['price-store-missing', 'Bước 5 · chưa có khung giá', 'Hộp vàng "Chưa cấu hình khung giá cửa hàng. Vui lòng thiết lập trong Cài đặt sản phẩm." — không có lối sang Cài đặt. iPhone: "Tiếp" mờ tới khi chọn cách khác (T2-F5 2026-12-08, TH-02 US-02.6 FR-04); "Quay lại" và "Lưu" trên thanh trên vẫn bấm được (lưu "Giá cửa hàng" khi chưa có khung thì không tạo khung giá — KI-22).'],
      ['price-custom-empty', 'Bước 5 · Tự động riêng · trống', '"Lãi cơ sở" | "Giá sàn" (ô %), dòng mờ "Nhập tỷ lệ % để xem gợi ý giá."'],
      ['price-custom', 'Bước 5 · Tự động riêng', 'Web: "(+35%)" / "(+12,5%)" (T2-F5 sửa kèm; trước "(+35.0%)" / "(+12.5%)").'],
      ['price-manual', 'Bước 5 · Thủ công', '"Giá niêm yết" | "Giá bán sàn" (ô tiền) + dòng cảnh báo vàng có icon (bo 12, đệm 8 — hộp vàng các bước khác bo 8 đệm 12).'],
      ['price-manual-error', 'Bước 5 · Thủ công · lỗi', 'Lỗi dưới giá sàn "Giá sàn phải ≤ giá niêm yết" + toast "Giá sàn không được lớn hơn giá niêm yết." (hai câu khác nhau cho một lỗi).'],
      ['price-no-unit', 'Bước 5 · chưa có ĐVT', 'Hộp vàng "… mới nhập được khung giá bán."'],
      ['custom-fields', 'Bước 6 · Thông tin bổ sung', 'iPhone (chốt Live 2026-12-03, áp cả ca lỗi): một khối kiểu Cài đặt iOS — mỗi trường một dòng, tên trái (" *" đỏ khi bắt buộc), giá trị phải (chọn / ngày: chữ + ›; số: ô canh phải; có/không: công tắc); lỗi → tên đỏ + câu lỗi nhỏ dưới tên. Tiêu đề "6. Thông tin dược", phụ "2/4 trường đã điền". Chọn một (VSelect "— Chọn —"), số, ô gạt "Kê đơn" (dấu * nếu bắt buộc là chữ thường, không đỏ), ngày ("Chọn ngày"). Mỗi ô cách 24.'],
      ['custom-fields-error', 'Bước 6 · thiếu trường bắt buộc', '"Trường này là bắt buộc" dưới ô + toast "Vui lòng điền đầy đủ các trường bắt buộc."'],
      ['note', 'Bước 7 · Ghi chú', 'Bước cuối: iPhone chân "Quay lại" | "Lưu sản phẩm"; ô ghi chú 4 dòng + bộ đếm "31/500" góc dưới phải + câu nhỏ dưới.'],
      ['no-groups', 'Không có nhóm bổ sung', 'Chỉ 6 bước, "6. Ghi chú".'],
      ['submitting', 'Đang lưu', 'Ở bước cuối (Ghi chú): "Lưu sản phẩm" có vòng xoay; iPhone nút chữ "Lưu" trên thanh cũng vòng; web "Huỷ" mờ.'],
      ['save-error', 'Lỗi lưu', 'Ở bước cuối (Ghi chú): toast đỏ "Lỗi hệ thống khi tạo sản phẩm." nằm trên chân.'],
    ],
  },
  {
    id: 'image-add', group: 'list', code: 'SP-03', title: 'Thêm ảnh sản phẩm', route: '/products/items/new', states: [
      ['default', 'Chọn nguồn ảnh', 'Web (thiết kế lại, chốt 2026-11-30): hộp thoại có vùng kéo thả nét đứt "Kéo thả ảnh vào đây" + nút "Chọn ảnh từ máy" (gộp thư viện và tệp) + "Tối đa 8 ảnh cho mỗi sản phẩm."; "Chụp ảnh bằng camera" là link phụ; "Hủy" canh phải ở chân. iPhone (chốt Live 2026-12-03): action sheet gốc iOS — khối mờ bo 14, tiêu đề nhỏ xám "Thêm ảnh sản phẩm", 3 dòng chữ xanh "Chụp ảnh" / "Chọn từ thư viện" / "Chọn tệp", khối "Hủy" riêng chữ đậm. (Bản Flutter cũ: Sheet iPhone có tiêu đề + gạch; 3 ô (nền canvas, viền nhạt, icon trong hộp màu nhạt): "Chụp ảnh" (xanh lá), "Chọn từ thư viện", "Chọn tệp"; "Hủy" (chữ "ủ" — chân màn tạo ghi "Huỷ"). Ô không có mũi tên ›. iPhone: sheet phủ cả màn (route ngoài khung). Web: hộp thoại có tiêu đề + Đóng — và vẫn có "Hủy".'],
    ],
  },
  {
    id: 'pcc', group: 'pcc', code: 'SP-04', title: 'Product Control Center', route: '/products/items/sp1', states: [
      ['ready', 'Sẵn sàng bán', 'iPhone (thiết kế lại, chốt Live 2026-12-03, áp mọi ca PCC iPhone): thẻ đầu (ảnh · tên · giá niêm yết · tồn), [banner Cần bổ sung], nhóm dòng "Thông tin" / "Giá & tồn kho" / Lịch sử — tên trái, giá trị phải (thiếu → đỏ), ›, chạm dòng để sửa; Ngừng KD / Xoá chỉ trong "Nâng cao" gập (viền nét đứt), không hiện sẵn. Web (thiết kế lại, chốt 2026-11-30): bảng danh sách mới thu hẹp còn Sản phẩm · Giá bán · Tồn kho (dòng chọn tô xanh nhạt) | ngăn chi tiết 560: đầu ngăn ảnh 56 + tên + nhãn trạng thái + "Giá niêm yết · Tồn (hộp)" + nút Đóng; nhóm "Thông tin sản phẩm" (Hồ sơ, Ảnh, Đơn vị, nhóm bổ sung, Ghi chú), nhóm "Giá & tồn kho" (Giá cơ sở, Khung giá, Tồn kho), Lịch sử, Nâng cao. iPhone: PCC thay danh sách trong khung (thanh dưới vẫn hiện), nút ← arrowBack. App bar: tên (H3) + nhãn nhỏ "Sẵn sàng bán". Thẻ tóm tắt: ảnh 64, tên chữ thường (không đậm), "Giá niêm yết: 125.000 đ", "Tồn (hộp): 24". 10 thẻ mục cùng một khuôn (hộp icon xanh nhạt 40 + tiêu đề + phụ + nút chữ "Sửa"); thẻ nhóm thông tin bổ sung dùng emoji 💊. Phụ "Khung giá" dài 2 dòng: "Niêm yết · Sàn · Đơn vị · tên khung giá". Cuối là khối đỏ "Nâng cao" (đóng).'],
      ['ready-no-image', 'Sẵn sàng bán · chưa có ảnh', 'Nhãn "Sẵn sàng bán" nhưng ngay dưới là banner vàng "Cần bổ sung (1)" (blocker ảnh không chặn bán nhưng vẫn đếm). Ảnh trống → ô xám icon ảnh. Khung giá riêng → "· Giá riêng".'],
      ['incomplete', 'Thiếu dữ liệu', 'Nhãn đỏ "Thiếu dữ liệu"; banner "Cần bổ sung (4)"; "Thiếu Giá cơ sở định giá", "Thiếu khung giá bán"; thẻ nhóm 💊 nền đỏ nhạt + "Thiếu thông tin bắt buộc" (chữ xám, không đỏ). "Chưa có mã vạch". Thẻ tóm tắt "Giá niêm yết: --", "Tồn (lọ): 0 (Hết hàng)".'],
      ['no-unit', 'Chưa có đơn vị cơ sở', '"Cần bổ sung (4)"; "Thiếu đơn vị cơ sở"; Tồn kho "0" (không đơn vị); tóm tắt "Tồn (cơ sở): 0 (Hết hàng)". Lịch sử "Chưa có lịch sử".'],
      ['inactive', 'Ngừng kinh doanh', 'Sửa 2026-12-06 (TH-02 P-04): nhãn xám "Ngừng KD" cạnh tên; dòng phụ "Nâng cao" ghi "Kinh doanh lại · Xoá sản phẩm". (Flutter hiện tại vẫn ghi "Sẵn sàng bán" — plan Flutter sửa theo.)'],
      ['loading', 'Đang tải', 'Sửa 2026-12-06 (TH-02 P-01): tiêu đề lấy từ dòng danh sách, **không có nhãn trạng thái** khi chưa tải xong; thân là khung xương các khối thẻ (thay vòng quay). (Flutter hiện tại hiện nhãn đỏ "Thiếu dữ liệu" khi tải.)'],
      ['loading-deeplink', 'Đang tải (mở bằng link)', 'Không có dữ liệu từ danh sách: tiêu đề trống, không nhãn, thân là khung xương (sửa 2026-12-06).'],
      ['error', 'Lỗi tải', 'Sửa 2026-12-06 (TH-02 P-07): chữ xám giữa màn "Sản phẩm không tồn tại hoặc đã bị xoá." + nút "Thử lại"; không có nhãn trạng thái.'],
      ['danger-open', 'Nâng cao · mở', 'Web (chốt 2026-11-30): "Nâng cao" là dòng chân 48 không khung, kẻ mảnh trên; mở ra các dòng 44 chữ đỏ. iPhone: Cuộn tới cuối: "Ngừng kinh doanh" (icon cấm) và "Xoá sản phẩm" (thùng rác), chữ đỏ, gạch ngăn đỏ nhạt lùi 16.'],
      ['danger-open-inactive', 'Nâng cao · ngừng KD', '"Kinh doanh lại" + "Xoá sản phẩm"; dòng phụ của đầu khối ghi "Kinh doanh lại · Xoá sản phẩm" (sửa 2026-12-06).'],
      ['toast-status', 'Toast đổi trạng thái', '"Đã cập nhật trạng thái kinh doanh của sản phẩm." — câu chung cho cả ngừng và kinh doanh lại. iPhone: trên thanh dưới; web: trong cột phải.'],
      ['toast-created', 'Vừa tạo xong', 'Từ màn tạo quay về: toast "Sản phẩm đã được khởi tạo!" (dấu chấm than; nơi khác dấu chấm).'],
    ],
  },
  {
    id: 'pcc-sheet', group: 'pcc', code: 'SP-04', title: 'Vòng đời / xoá / khôi phục', route: '/products/items/sp1', states: [
      ['deactivate', 'Ngừng kinh doanh?', 'iPhone (chốt Live 2026-12-03, áp mọi sheet vòng đời): thẻ sản phẩm nhỏ (ảnh · tên · SKU · tồn) đầu sheet; hai nút xếp dọc đủ ngang — nút chính trên (đỏ khi phá huỷ), "Huỷ" dưới. Web (thiết kế lại, chốt 2026-11-30, áp cho mọi ca vòng đời / xoá / khôi phục): hộp thoại 520 — hộp icon 40 (đỏ; Khôi phục xanh) + tiêu đề + câu, nút Đóng ✕; thẻ sản phẩm đang thao tác (ảnh 36, tên, SKU); hộp cảnh báo / lý do / lỗi bên dưới; nút canh phải "Huỷ" | nút chính; đang kiểm tra / đang xoá: vòng tải thay câu, không có nút. iPhone giữ sheet. Sheet có tiêu đề "Ngừng kinh doanh sản phẩm này?" + gạch; câu xám; "Huỷ" | "Ngừng kinh doanh" (đỏ). Đệm 20 (sheet khác đệm 16). iPhone: sheet trong vùng tab; web: hộp thoại 480 phủ cả thanh bên, có nút Đóng.'],
      ['deactivate-warning', 'Ngừng KD · cần xác nhận', 'Máy chủ trả cảnh báo → mở lại sheet với hộp vàng "Cần xác nhận" + "• Sản phẩm vẫn còn tồn kho hiện hành."'],
      ['reactivate', 'Kinh doanh lại?', '"Kinh doanh lại sản phẩm này?"; nút "Kinh doanh lại" **đỏ** (isDestructive: true).'],
      ['delete-checking', 'Xoá · đang kiểm tra', 'Web (chốt 2026-11-30): vòng tải + "Đang kiểm tra điều kiện..." bên phải thẻ sản phẩm, chân chỉ có "Huỷ"; "Đang xóa..." cùng khuôn nhưng không có nút. iPhone: Sheet "Xoá sản phẩm này?" chỉ có vòng Material 36 + "Đang kiểm tra điều kiện..." dồn trái.'],
      ['delete', 'Xoá sản phẩm?', 'Câu xám + "Huỷ" | "Xoá sản phẩm" (đỏ). Tiêu đề "Xoá" (oa) — toast sau khi xoá ghi "xóa" (óa).'],
      ['delete-warning', 'Xoá · lưu ý', 'Hộp vàng "Lưu ý" + "• Sản phẩm vẫn còn tồn kho hiện hành." — vẫn xoá được.'],
      ['delete-blocked', 'Không xoá được', '"Sản phẩm "…" không thể xóa vì:" + lý do đỏ có icon + "Đóng" đầy ngang. Hiện máy chủ chỉ trả lý do cảnh báo nên gần như không gặp.'],
      ['deleting', 'Đang xoá', '"Đang xóa..." + vòng.'],
      ['toast-deleted', 'Đã xoá', 'iPhone: quay về danh sách + toast "Sản phẩm đã được xóa thành công."; web: cột phải về "Chọn một sản phẩm…" + toast trong cột phải.'],
    ],
  },
  {
    id: 'checklist', group: 'pcc', code: 'SP-21', title: 'Checklist readiness', route: '/products/items/sp3/checklist', states: [
      ['blockers', 'Có mục cần bổ sung', 'iPhone (chốt Live 2026-12-03): "Cần bổ sung (n)" chữ vàng + một khối danh sách đánh số (số trong vòng vàng nhạt · câu thiếu · việc cần làm chữ xanh có ›). Web (chốt 2026-11-30): hộp thoại 560 trên khu Sản phẩm (bảng + ngăn chi tiết vẫn ở sau), đầu "Sẵn sàng vận hành" + "<tên> · Cần bổ sung (n)" + Đóng; mỗi mục hộp icon vàng + câu + nút viền có ›. iPhone: Toàn màn ngoài khung, tiêu đề "Sẵn sàng vận hành" (PCC gọi "Thiếu dữ liệu" / "Cần bổ sung": ba tên cho một việc), nút ‹ (PCC dùng ←). Chỉ liệt kê mục thiếu, không có mục đã xong; mỗi ô bo 8 (thẻ PCC bo 12), icon vàng, nút chữ bên phải. Web: cột 720.'],
      ['no-unit-toast', 'Chưa có ĐVT · bấm "Thiết lập giá"', 'Toast vàng "Vui lòng thiết lập đơn vị cơ sở trước." thay vì dẫn sang màn đơn vị.'],
      ['empty', 'Không còn mục', '"Sản phẩm đã sẵn sàng vận hành." giữa màn (từ PCC không vào được khi không có blocker).'],
    ],
  },
  {
    id: 'history', group: 'pcc', code: 'SP-22', title: 'Lịch sử thay đổi', route: '/products/items/sp1/change-history', states: [
      ['loaded', 'Có dữ liệu', 'iPhone (chốt Live 2026-12-03): dòng thời gian theo ngày — tiêu đề ngày, mỗi ngày một khối; dòng: giờ · chấm xanh · tóm tắt đậm + chi tiết + "bởi <mã>". Web (chốt 2026-11-30): hộp thoại bảng 880 trên khu Sản phẩm — Thời gian · Thay đổi · Chi tiết · Người làm; khung giá liệt kê từng hàng + "Nguyên nhân". iPhone: Ngoài khung; tiêu đề + tên sản phẩm; nút ← arrowBack. Thẻ khung giá: 3 hàng nhãn 92 | giá trị canh phải "A → B" + "Nguyên nhân: …". Thẻ khác: giá trị "A — B" (gạch dài, khung giá dùng mũi tên); đổi trạng thái hiện mã thô **"inactive — active"**; trường ẩn "*** — ***". Người làm **"bởi 3f9a2c1b"** (8 ký tự mã). Ngày "2026-11-20 15:42". Không có ngày nhóm, không icon theo loại.'],
      ['more', 'Đang tải thêm', 'Vòng Material cuối danh sách.'],
      ['loading', 'Đang tải', 'Vòng Material giữa màn.'],
      ['empty', 'Chưa có lịch sử', 'Icon đồng hồ 48 xám nhạt + "Chưa có lịch sử thay đổi nào" (không VEmptyState).'],
      ['error', 'Lỗi', 'Icon lỗi 48 đỏ + câu + "Thử lại" viền (danh sách sản phẩm lỗi thì không có nút).'],
    ],
  },
  {
    id: 'profile', group: 'sub', code: 'SP-05', title: 'Hồ sơ sản phẩm', route: '/products/items/sp1/profile-maintenance', states: [
      ['default', 'Mới mở', 'Web (chốt 2026-11-30): hộp thoại 560 trên khu Sản phẩm — "Hồ sơ sản phẩm" + tên sản phẩm + Đóng; ô nhập, đường kẻ, 2 ô gạt; "Huỷ | Lưu thay đổi" canh phải. iPhone: Ngoài khung, nút ← arrowBack, **không có tên sản phẩm** trên app bar (màn con khác có). 4 ô khe 16 (màn tạo khe 12). Hai ô gạt mỗi ô một hàng (màn tạo: chung một hàng). Chân "Huỷ | Lưu thay đổi" (mờ). Web: **hai gạch trên chân** — gạch hết bề ngang của VPageScaffold.bottomBar và gạch của ProductFormBottomBar trong cột 720.'],
      ['lot-on', 'Bật quản lý theo lô', 'Ô "Bắt buộc hạn dùng" sáng; "Lưu thay đổi" bật.'],
      ['locked', 'Đã có biến động kho', 'Hai ô gạt mờ + "Đã có biến động kho, không đổi được." chữ vàng.'],
      ['sku-error', 'Trùng SKU', 'Lỗi dưới ô SKU **và** toast đỏ cùng câu.'],
      ['name-error', 'Thiếu tên', 'Lỗi dưới tên.'],
      ['saving', 'Đang lưu', '"Lưu thay đổi" có vòng; "Huỷ" vẫn bấm được.'],
    ],
  },
  {
    id: 'images', group: 'sub', code: 'SP-06', title: 'Ảnh sản phẩm', route: '/products/items/sp1/images-maintenance', states: [
      ['default', 'Có ảnh', 'Web (chốt 2026-11-30): hộp thoại 560 trên khu Sản phẩm — vùng kéo thả "Kéo thả ảnh vào đây" + "Chọn ảnh từ máy" ở trên, lưới 4 cột (rê chuột hiện ✕), gợi ý + "Xem trước ảnh"; đủ 8 ảnh → vùng kéo thả mờ. iPhone: Như bước ảnh của màn tạo nhưng chữ là "Xem trước ảnh" (màn tạo "Xem gallery"); không có tên sản phẩm trên app bar. Web: ô ảnh ~212 px.'],
      ['empty', 'Chưa có ảnh', 'Chỉ ô "+ Thêm" + câu gợi ý (không có "Chưa có ảnh" như màn tạo).'],
      ['uploading', 'Đang tải lên', 'Ô "Thêm" thành vòng Material 36; ảnh đang tải không có lớp phủ "Đang tải" như màn tạo.'],
      ['max', 'Đủ 8 ảnh', '"Đã đạt tối đa 8 ảnh." chữ vàng đậm.'],
      ['delete-dialog', 'Xoá ảnh?', 'Dialog Material (cả iPhone — xác nhận khác của Theme 2 là sheet): vòng đỏ + thùng rác 32, "Xóa ảnh sản phẩm?" giữa, câu giữa, "Hủy" | "Xóa ảnh" đỏ.'],
      ['gallery', 'Gallery', 'Toàn màn nền gần đen, AppBar Material "Gallery ảnh" + "1/3"; ảnh giữa; đáy: pill "Mặc định", "Vuốt để xem ảnh khác" (web không vuốt được, không có nút trước / sau), nút "Đóng" viền trắng.'],
    ],
  },
  {
    id: 'note', group: 'sub', code: 'SP-07', title: 'Ghi chú', route: '/products/items/sp1/note', states: [
      ['default', 'Có ghi chú', 'Web (chốt 2026-11-30): hộp thoại 560 trên khu Sản phẩm — "Ghi chú" + tên sản phẩm + Đóng; câu giới thiệu, ô 6 dòng có bộ đếm; "Huỷ | Lưu thay đổi" canh phải. iPhone: Scaffold thường + VAppBar: nút ‹ (màn con khác ←); **web không giới hạn cột** — ô ghi chú và chân kéo hết 1280. Ô 6 dòng + bộ đếm. "Lưu thay đổi" mờ tới khi sửa.'],
      ['empty', 'Trống', 'Gợi ý "Ví dụ: Hàng nhập từ NCC A…".'],
      ['dirty', 'Đã sửa', '"Lưu thay đổi" bật.'],
    ],
  },
  {
    id: 'custom-fields', group: 'sub', code: 'SP-08', title: 'Nhập nhóm thông tin bổ sung', route: '/products/items/sp1/custom-fields/edit', states: [
      ['default', 'Có giá trị', 'Web (chốt 2026-11-30): hộp thoại 560 trên khu Sản phẩm — tên nhóm + tên sản phẩm + Đóng; trường xếp dọc; "Huỷ | Lưu thay đổi" canh phải (mọi trường tắt → không chân). iPhone: Tiêu đề = tên nhóm, phụ = tên sản phẩm. Một khung trắng bo 12 chứa các ô, **không đệm đáy** (khoảng trống dưới là đệm 24 của ô cuối). Chọn một, số, ô gạt "Kê đơn", ngày.'],
      ['dirty', 'Đã sửa', '"Lưu thay đổi" bật. (Flutter cũ: bấm ← khi đã sửa thì không hỏi — T2-F3 thêm hỏi, xem ca leave.)'],
      ['error', 'Thiếu bắt buộc', '"Trường này là bắt buộc" + toast.'],
      ['loading', 'Đang tải', 'Tiêu đề tạm "Trường thông tin", nút ‹ (khi tải xong thành ←).'],
      ['inactive', 'Mọi trường đã tắt', 'Ô mờ; không có chân lưu.'],
      ['leave', 'Rời khi đã sửa', 'T2-F3 (2026-12-07, CHECKLIST SP-08 "hỏi khi rời"): bấm ← / × / Huỷ / nền mờ khi đã sửa → "Thoát mà không lưu?" — "Thay đổi chưa lưu sẽ bị mất.", "Ở lại" | "Thoát" đỏ (UnsavedChangesConfirmSheet của Cài đặt). iPhone: sheet; web: hộp thoại chồng lên hộp nhập.'],
    ],
  },
  {
    id: 'units', group: 'sub', code: 'SP-09', title: 'Đơn vị đo lường', route: '/products/items/sp1/measurement-units', states: [
      ['default', 'Có đơn vị', 'iPhone (chốt Live 2026-12-03): "Đơn vị cơ sở" thẻ xanh nhạt; "Đơn vị quy đổi (n)" một khối dòng: tên (tắt → "Đã tắt", mờ) · "= n hộp" · ⋮; dòng cuối "+ Thêm đơn vị quy đổi". Web (chốt 2026-12-01): hộp thoại 600 trên khu Sản phẩm — ĐVT cơ sở là chip xanh; quy đổi là danh sách gọn, mỗi dòng có ⋮ mở menu "Tắt đơn vị / Bật đơn vị" + "Xoá" (thay "giữ để mở"); sheet xác nhận chồng lên trên. iPhone: Hai thẻ có nhãn CHỮ HOA xám ("ĐƠN VỊ CƠ SỞ", "ĐƠN VỊ QUY ĐỔI (3)"). ĐVT cơ sở "hộp" chữ thường đậm. Mỗi đơn vị quy đổi: tên đậm, **tên lặp lại** ở dòng dưới, "20 x hộp"; chữ "giữ để mở" — chỉ nhấn giữ mới ra nút (web: không có cách bấm). Đơn vị tắt: nền xám + thẻ "Đã tắt". Nút "+ Thêm đơn vị quy đổi" viền xanh tự vẽ.'],
      ['no-base', 'Chưa có ĐVT cơ sở', '"Chưa thiết lập (không bắt buộc)." (PCC thì báo đỏ "Thiếu đơn vị cơ sở" và chặn sẵn sàng bán) + nút viền "+ Thiết lập đơn vị cơ sở".'],
      ['edit-base', 'Nhập ĐVT cơ sở', 'Ô + "Sẽ lưu ở dạng chữ thường: hộp" + "Huỷ" (chữ xám) | "Lưu". "Lưu thay đổi" ở chân cũng bật — hai nút lưu cho một việc.'],
      ['no-conv', 'Chưa có quy đổi', '"Chưa có đơn vị quy đổi." + nút thêm.'],
      ['adding', 'Thêm quy đổi', '"Tên đơn vị" | "Tỉ lệ (x hộp)" (nhãn bodySmall xám, khác VFieldLabel) + câu chữ thường + "Huỷ" | "Thêm".'],
      ['expanded', 'Mở thao tác', 'iPhone (chốt Live 2026-12-03): ⋮ mở menu nhỏ "Tắt đơn vị" | "Xoá" đỏ (bỏ "giữ để mở" và 3 nút trong thẻ). Cũ: "Tắt đơn vị" (viền) | "Xoá" (đỏ) | "Đóng" (chữ xám) — 3 nút nhỏ trong thẻ.'],
      ['expanded-off', 'Mở thao tác · đơn vị tắt', 'iPhone: menu "Bật đơn vị" | "Xoá". Cũ: "Bật đơn vị" | "Xoá" | "Đóng".'],
      ['toast-added', 'Đã thêm', 'Toast "Đã cập nhật đơn vị quy đổi"; "Lưu thay đổi" bật nhưng chỉ đóng màn (đã lưu rồi).'],
      ['toast-error', 'Lỗi nhập', 'Toast đỏ "Không thể dùng đơn vị cơ sở làm đơn vị quy đổi" — lỗi nhập hiện bằng toast, không dưới ô.'],
      ['error', 'Lỗi tải', 'T2-F4 (2026-12-07): tải danh sách đơn vị lỗi → câu + "Thử lại", không chân (Flutter cũ nuốt lỗi, hiện "Chưa có đơn vị quy đổi.").'],
    ],
  },
  {
    id: 'units-sheet', group: 'sub', code: 'SP-09', title: 'Đơn vị · xác nhận', route: '/products/items/sp1/measurement-units', states: [
      ['deactivate', 'Tắt đơn vị?', '"Tắt đơn vị này?" — "Tắt" đỏ.'],
      ['reactivate', 'Bật lại?', '"Bật lại đơn vị?" — nút "Bật" **đỏ**.'],
      ['delete', 'Xoá đơn vị?', '"Xoá đơn vị quy đổi?" — câu dài 3 ý; "Xoá" đỏ; câu viết "xóa", tiêu đề "Xoá".'],
      ['delete-blocked', 'Không xoá được', '"Không thể xóa đơn vị" — "Đóng" | "Tắt đơn vị" **xanh** (cùng việc tắt mà sheet "Tắt đơn vị này?" tô đỏ).'],
    ],
  },
  {
    id: 'base-price', group: 'sub', code: 'SP-11', title: 'Giá cơ sở', route: '/products/items/sp1/manual-base-price', states: [
      ['default', 'Có giá', 'iPhone (chốt Live 2026-12-03): một khối 3 dòng "Giá hiện tại" (xám, chỉ đọc) · "Giá mới" (ô viền xanh, đuôi "đ / hộp") · "Thay đổi" (+/− đ và %, "Chưa đổi" khi bằng) + câu ghi chú. Web (chốt 2026-12-01): hộp thoại 600 trên khu Sản phẩm, so sánh 2 cột "Giá cơ sở hiện tại" (chỉ đọc, nền xám) → "Giá cơ sở mới (đ / 1 hộp)" + câu ghi chú; "Huỷ | Lưu thay đổi" canh phải. iPhone: Thẻ: ô "Giá cơ sở hiện tại | 80.000 đ" (viền xám nhạt), nhãn nhỏ "Giá cơ sở mới (đ / 1 hộp)", ô tiền gợi ý "Ví dụ: 45,000" (dấu phẩy; ô hiện "80.000" dấu chấm), hậu tố "đ / hộp", câu nhỏ. Chân nằm trong thân (một gạch; màn con khác hai gạch).'],
      ['dirty', 'Đã sửa', '"Lưu thay đổi" bật.'],
      ['empty', 'Chưa có giá', '"Giá cơ sở hiện tại | —".'],
      ['no-unit', 'Chưa có ĐVT', 'Khung viền đứt "Cần thiết lập **đơn vị cơ sở** …" — không có nút sang màn đơn vị; chân "Lưu thay đổi" luôn mờ.'],
      ['saving', 'Đang lưu', 'Vòng trên nút.'],
    ],
  },
  {
    id: 'price-bands', group: 'sub', code: 'SP-12', title: 'Khung giá bán', route: '/products/items/sp1/price-bands', states: [
      ['default', 'Có đơn vị', 'iPhone (chốt Live 2026-12-03): nhóm theo đơn vị — tiêu đề tên (+ "· đơn vị cơ sở"), khối 3 dòng giá (thiếu → "Chưa có" vàng) + "Sửa khung giá ›" / "Thiết lập khung giá ›" xanh; đơn vị tắt: nhãn "Không hoạt động" + khối xám. Web (chốt 2026-12-01): hộp thoại bảng 760 trên khu Sản phẩm, chỉ xem — Đơn vị · Giá cơ sở · Giá niêm yết · Giá sàn + nút "Sửa" / "Thiết lập"; đơn vị tắt nền xám + "Không hoạt động"; không có chân lưu. iPhone: "ĐƠN VỊ & KHUNG GIÁ BÁN" (caption CHỮ HOA). Mỗi đơn vị một ô bo 8: tên + chữ "Sửa" / "Thiết lập" màu xanh (không phải nút, không vùng chạm 44); "Đơn vị cơ sở"; 3 hàng giá. Đơn vị tắt: "Đơn vị ngừng hoạt động" + nhãn "Không hoạt động" (đơn vị cùng trạng thái mà màn đơn vị gọi "Đã tắt").'],
      ['loading', 'Đang tải', 'Vòng Material.'],
      ['no-unit', 'Chưa có ĐVT', 'Khung viền đứt + chân "Huỷ | Lưu thay đổi" (màn chỉ xem mà có nút lưu, luôn mờ).'],
      ['error', 'Lỗi', 'T2-F4 (2026-12-07): câu + "Thử lại" (trước: một dòng chữ đen giữa màn).'],
      ['pending', 'Chờ giá cơ sở', 'T2-F4 (2026-12-07, TH-02 US-06.2): khung đã cấu hình khi chưa có giá cơ sở — iPhone "Chờ giá cơ sở" vàng + "Sửa khung giá"; web dòng phụ "Đã cấu hình – chờ Giá cơ sở" + "Sửa". Flutter cũ ghi "Thiết lập" như chưa có khung.'],
    ],
  },
  {
    id: 'edit-band', group: 'sub', code: 'SP-13', title: 'Sửa khung giá một đơn vị', route: '/products/items/sp1/price-bands/edit', states: [
      ['store', 'Theo khung giá cửa hàng', 'iPhone (chốt Live 2026-12-03, cùng kiểu bước giá khi tạo SP): dòng "Giá cơ sở / 1 hộp"; nút phân đoạn "Giá cửa hàng | Tự động riêng | Thủ công" + mô tả; "Giá áp dụng" niêm yết / sàn kèm "+n% so với giá cơ sở". Tự động riêng: 2 ô % + "Giá dự kiến"; Thủ công: dòng nhãn | ô tiền; ghi chú cuối. Web (chốt 2026-12-01): hộp thoại 680 trên khu Sản phẩm, dòng phụ "Amoxicillin 500mg · hộp"; ô giá cơ sở; "Cách tính" là nút phân đoạn 3 lựa chọn + mô tả; khối chi tiết; hộp "Ghi đè" chồng lên trên. iPhone: Cùng tiêu đề "Khung giá bán" với SP-12, không ghi đang sửa đơn vị nào (chỉ "1 hộp" nhỏ trong ô giá cơ sở). VChoiceList "Cách tính" 3 lựa chọn có mô tả. Ô chi tiết: "Giá niêm yết 28%" / "Giá sàn 14%", gạch, rồi **lặp lại nhãn** "Giá niêm yết 102.400 đ" / "Giá sàn 91.200 đ". Chữ trong ô dùng Text() không màu.'],
      ['custom', 'Tự động riêng', 'Ô % rộng cố định 120 + "= 108.000 đ"; "(dự kiến)"; hộp ghi chú bo 4 (hộp khác bo 8 / 12).'],
      ['manual', 'Nhập thủ công', 'Nhãn trái (2 phần) | ô tiền canh phải (3 phần); hộp ghi chú.'],
      ['floor-error', 'Sàn > niêm yết', 'T2-F4 (2026-12-07, TH-02 US-06.3 AC-01): "Giá sàn không được lớn hơn giá niêm yết." dưới ô sàn, "Lưu thay đổi" mờ (Flutter cũ chỉ mờ nút, không nói lý do).'],
      ['store-unavailable', 'Không áp được khung cửa hàng', 'T2-F4 (2026-12-07): chưa có giá cơ sở / cửa hàng chưa cấu hình khung → câu lý do, "Lưu thay đổi" mờ (Flutter cũ không nói lý do).'],
      ['overwrite', 'Ghi đè?', 'Sheet **không tiêu đề**: "Ghi đè khung giá hiện tại?" tự vẽ trong nội dung, ô xám giá hiện tại, "Hủy" | "Ghi đè" (xanh). Web: hộp thoại không tiêu đề + nút Đóng góc.'],
    ],
  },
  {
    id: 'settings', group: 'settings', code: 'SP-14', title: 'Cài đặt sản phẩm', route: '/more/product-settings', states: [
      ['default', 'Mặc định', 'T2-F6 (2026-12-08): web từ 840 (trước 1024); 840–1023 không thanh bên → nút ← trước "Sản phẩm" về Thiết lập (/more/settings), cột trái 248, bảng co cột. iPhone (chốt Live 2026-12-03): tiêu đề "Cài đặt sản phẩm"; một khối 2 dòng — icon 36 nền xanh nhạt · tên + mô tả ngắn · ›. Web (chốt 2026-12-01): trong khung (thanh bên, "Quản lý" sáng), hai cột — trái 300: "Sản phẩm" + 2 mục (mục chọn nền xanh nhạt); phải: mở luôn "Giá sàn & Giá niêm yết" (SP-18) / "Nhóm & trường thông tin" (SP-15), không nút ‹. iPhone: Mở từ menu Thêm; route gốc ngoài khung (web mất thanh bên). Tiêu đề **"Sản phẩm"** — trùng tiêu đề danh sách sản phẩm. 2 thẻ: hộp icon 44 nền trắng (thẻ PCC: nền xanh nhạt 40), tiêu đề H4, mô tả, ›. Thứ tự: giá trước, nhóm trường sau.'],
    ],
  },
  {
    id: 'cf-groups', group: 'settings', code: 'SP-15', title: 'Nhóm & trường thông tin', route: '/more/product-settings/custom-fields', states: [
      ['loaded', 'Có nhóm', 'iPhone (chốt Live 2026-12-03): hai phần "Đang dùng (n)" / "Tạm tắt (n)", mỗi phần một khối dòng — ⠿ · tên + "n trường · m bắt buộc" · ›; hướng dẫn kéo là câu nhỏ (bỏ banner vàng); nhóm tắt nền xám. Web (chốt 2026-12-01): cột phải của trang thiết lập — tiêu đề + nút viền "+ Thêm nhóm"; câu hướng dẫn kéo thả thành chữ xám; bảng tay kéo · Nhóm · Trường · Trạng thái · ›. iPhone: Nút + xanh trên app bar (danh sách sản phẩm dùng nút + nổi). Banner vàng tự vẽ (một câu hướng dẫn mà tô vàng như cảnh báo) có icon tay kéo trong câu. Thẻ: tay kéo, tên, VBadge "Đang dùng" / "Tạm tắt" (cỡ thường — PCC dùng cỡ nhỏ), "4 trường • 1 bắt buộc" (chấm "•"; PCC dùng "·").'],
      ['empty', 'Chưa có nhóm', 'Icon hộp thư 64 + "Chưa có nhóm thông tin nào" + "Tạo mẫu mặc định" (không VEmptyState, không nói mẫu gồm gì).'],
      ['loading', 'Đang tải', 'Vòng Material.'],
    ],
  },
  {
    id: 'cf-group', group: 'settings', code: 'SP-16', title: 'Chi tiết nhóm', route: '/more/product-settings/custom-fields/g1', states: [
      ['loaded', 'Có trường', 'T2-F6 (2026-12-08): cột Kiểu web dùng tên tiếng Việt như iPhone; trang < 1000 ẩn cột Thuộc tính; "Hàm lượng" (Số) không có Tìm kiếm (BR-48). iPhone (chốt Live 2026-12-03): thẻ tóm tắt (emoji · tên · "4 trường · 1 bắt buộc" · nhãn); "Trường thông tin (n)" | "+ Thêm trường"; một khối dòng ⠿ · tên (* đỏ) · "Kiểu · thuộc tính" tiếng Việt · ›; trường tắt nền xám + "Tạm tắt". Rỗng: chỉ một lối thêm. Web (chốt 2026-12-01): cột phải của trang thiết lập — "‹ Nhóm & trường thông tin"; emoji + tên + pill + "4 trường • 1 bắt buộc" + nút viền "Sửa nhóm" | "+ Thêm trường"; bảng Tên trường · Kiểu · Thuộc tính (chip) · Tạm tắt · ›. iPhone: Nút ⋮ trên app bar mở **màn sửa nhóm** (không phải menu). Nhãn tự vẽ "Đang dùng" (khác VBadge ở SP-15). "TRƯỜNG THÔNG TIN" | "+ Thêm trường" chữ 13 không vùng chạm 44. Dòng phụ trường lẫn Anh – Việt: "**Single select** • Bắt buộc • Tìm kiếm • Lọc • Hiển thị", "**Text** • …" (ô chọn kiểu dữ liệu ở SP-17 ghi "Tùy chọn", "Văn bản"). Trường tắt xuống cuối + nhãn "Tạm tắt".'],
      ['empty', 'Chưa có trường', 'Khung trắng bo 12: hộp xanh + "Chưa có trường nào" + "+ Thêm trường thông tin" — cùng lúc với "+ Thêm trường" ở hàng trên (hai lối).'],
      ['inactive', 'Nhóm tạm tắt', 'Nhãn "Tạm tắt" xám.'],
    ],
  },
  {
    id: 'upsert-group', group: 'settings', code: 'SP-16', title: 'Tạo / sửa nhóm', route: '/more/product-settings/custom-fields/upsert-group', states: [
      ['create', 'Tạo nhóm', 'iPhone (chốt Live 2026-12-03): "Xem trước" thẻ nhóm (emoji · tên · số trường), "Icon" lưới emoji 6 cột trong một khối (chọn: viền xanh 2), rồi Tên nhóm * (T2-F6 2026-12-08: bỏ Mô tả — RPC không lưu); sửa thêm "Trạng thái hoạt động". Web (chốt 2026-12-01): hộp thoại 600 trên trang thiết lập — ô icon cạnh ô "Tên nhóm *", câu gợi ý, lưới emoji 10 cột trong khung 2 hàng có cuộn, mô tả; sửa thêm "Trạng thái hoạt động"; sheet Tạm tắt / Thoát chồng lên trên. iPhone: Nút ← arrowBack (SP-14/15 dùng ‹). "Icon" + ô 56 + câu; lưới **8 cột** 30 emoji (gồm 🐄 🐖 🏭 …) — web cột 720 nên ô ~80 px. Nhãn "Tên nhóm *": dấu * là chữ trong nhãn, **cùng màu đen** (màn khác * đỏ). "Mô tả (tuỳ chọn)" (chữ "tuỳ"; nơi khác "tùy"). Chân hai gạch (web).'],
      ['edit', 'Sửa nhóm', 'Thêm hàng "Trạng thái hoạt động" + Switch Material (tắt: nền borderStrong nhạt hơn VSwitch).'],
      ['deactivate', 'Tạm tắt nhóm?', 'Sheet **không tiêu đề sheet**, tiêu đề tự vẽ trong nội dung; web: hộp thoại không tiêu đề + nút Đóng góc. "Huỷ" | "Tạm tắt" đỏ.'],
      ['leave', 'Thoát mà không lưu?', 'Sheet **có** tiêu đề "Thoát mà không lưu?" + gạch — "Ở lại" | "Thoát" đỏ (Theme 3 dùng "Rời khỏi màn hình?" / "Ở lại chỉnh sửa" | "Rời khỏi").'],
    ],
  },
  {
    id: 'upsert-field', group: 'settings', code: 'SP-17', title: 'Tạo / sửa trường', route: '/more/product-settings/custom-fields/g1/upsert-field', states: [
      ['create', 'Tạo trường', 'T2-F6 (2026-12-08): câu phụ thuộc tính web tiếng Việt như iPhone; "Cho phép tìm kiếm" chỉ với Văn bản / Tuỳ chọn (BR-48); ô chọn kiểu dùng tên như iPhone. iPhone (chốt Live 2026-12-03): câu "Trong nhóm 💊 Thông tin dược" thay ô Nhóm khoá; "Kiểu dữ liệu" 5 ô có ký hiệu (chọn viền xanh; đã có dữ liệu: ô mờ + 🔒 câu vàng); "Thuộc tính" khối công tắc có câu giải thích tiếng Việt (bỏ chữ "readiness"); sửa thêm "Trạng thái". Web (chốt 2026-12-01): hộp thoại 600 xếp dọc trên chi tiết nhóm, dòng phụ "Thông tin dược"; "THUỘC TÍNH" là nhóm chip bật / tắt (bật: nền xanh nhạt + ✓), câu phụ của mục đang bật hiện dưới; hộp "Bật bắt buộc" / "Tạm tắt trường?" chồng lên trên. iPhone: Tên, Mô tả, "Kiểu dữ liệu" = "Văn bản", "Nhóm" (ô tắt, mờ — chỉ để xem). "THUỘC TÍNH" (chữ hoa) + khung 3 hàng Switch Material: Bắt buộc, Cho phép tìm kiếm, Hiển thị trên danh sách sản phẩm.'],
      ['select', 'Kiểu "Tùy chọn"', 'Phần "Tùy chọn" | "+ Thêm" (TextButton.icon màu mặc định); mỗi dòng: tay kéo 16 + ô + thùng rác đỏ. Bật "Bắt buộc" → "Tham gia tính **readiness** của sản phẩm" (tiếng Anh). Thêm hàng "Cho phép lọc".'],
      ['edit', 'Cấu hình trường', 'Tiêu đề "Cấu hình trường" (tạo: "Tạo trường thông tin"). Câu vàng "Thay đổi kiểu dữ liệu có thể ảnh hưởng …"; "Hiển thị trên danh sách" bật → "Danh sách sản phẩm chỉ hiển thị giới hạn **field**." (tiếng Anh). Phần "TRẠNG THÁI" + "Đang dùng".'],
      ['locked', 'Đã có dữ liệu', '"Không đổi được kiểu dữ liệu do đã có dữ liệu." nhưng ô chọn kiểu vẫn trông như bấm được.'],
      ['required-confirm', 'Bật bắt buộc', 'T2-F6 (2026-12-08): câu mới "Sản phẩm chưa điền trường này sẽ chuyển sang \"Thiếu dữ liệu\". Dữ liệu hiện có không bị xoá." Dialog VConfirmDialog (cả iPhone): tiêu đề trái, câu có "blocker readiness" (tiếng Anh), hai nút cỡ nội dung canh phải "Hủy" | "Xác nhận".'],
      ['deactivate', 'Tạm tắt trường?', 'Sheet không tiêu đề sheet, tiêu đề tự vẽ; "Tạm tắt" đỏ.'],
    ],
  },
  {
    id: 'store-rule', group: 'settings', code: 'SP-18', title: 'Khung giá cửa hàng', route: '/more/product-settings/store-price-rule', states: [
      ['default', 'Đã cấu hình', 'iPhone (chốt Live 2026-12-03): câu "Áp dụng cho mọi đơn vị chọn…"; một khối hai tỷ lệ chữ lớn (niêm yết xanh, sàn đen) + dải ví dụ Giá cơ sở 100.000 đ → 128.000 đ / 114.000 đ; nút chính "Sửa khung giá" đầy ngang; Lưu ý thành câu xám; dòng "Lịch sử thay đổi" ghi lần sửa gần nhất. Web (chốt 2026-12-01): cột phải của trang thiết lập — câu giới thiệu dưới tiêu đề + nút viền "Sửa"; 2 ô số lớn cạnh nhau (giá sàn không tô đỏ); dải ví dụ Giá cơ sở 80.000 đ → 102.400 đ / 91.200 đ; Lưu ý thành chữ xám; "Lịch sử thay đổi ›". iPhone: Tiêu đề "Giá sàn & Giá niêm yết" (thẻ giới thiệu ghi "Khung giá cửa hàng"). 4 khung bo 12 khác kiểu nhau. Giá niêm yết: icon lên xanh "+28.0%"; **Giá sàn: icon xuống + chữ đỏ "14.0%"** dù giá sàn vẫn cao hơn giá cơ sở 14% (tô như giảm). "✎ Sửa" chữ xanh. Khung "Lưu ý" vàng có gạch đầu dòng chấm tròn.'],
      ['empty', 'Chưa cấu hình', '"Chưa cấu hình khung giá cửa hàng. Nhấn Sửa để thiết lập…" + hai hàng "—".'],
      ['error', 'Lỗi tải', 'Banner đỏ tự vẽ + TextButton "Thử lại" (màu mặc định) ở đầu, phần dưới vẫn hiện như chưa cấu hình; thêm toast đỏ.'],
      ['loading', 'Đang tải', 'Vòng Material.'],
    ],
  },
  {
    id: 'store-rule-edit', group: 'settings', code: 'SP-19', title: 'Sửa khung giá cửa hàng', route: '/more/product-settings/store-price-rule/edit', states: [
      ['default', 'Mới mở', 'iPhone (chốt Live 2026-12-03): câu thông tin chữ xám ("Tính theo %…" một lần); một khối 2 dòng — tên + "Tỷ lệ lãi / sàn" · cụm − [28.0 %] + (nút 44); lỗi: ô viền đỏ + câu đỏ dưới dòng sàn; "Xem trước với ví dụ": ô Giá cơ sở + giá dự kiến (niêm yết chữ xanh, sàn chữ đen). Web (chốt 2026-12-01): hộp thoại 600 trên SP-18 — câu thông tin chữ xám; 2 ô % một dòng cạnh nhau, ▲ ▼ trong ô, câu "Tính theo %…" một lần; xem trước giá dự kiến chữ đen; hộp "Áp dụng quy tắc…" chồng lên trên. iPhone: Tiêu đề "Chỉnh sửa khung giá" (SP-13 ghi "Khung giá bán"). Ô % là **ô nhiều dòng** (VTextFormField, cao 2 dòng) chữ H4; cạnh đó 2 nút ▲ ▼ 36 (dưới 44). Câu "Tính theo % trên Giá cơ sở" **hiện hai lần** (helper trong ô + dòng dưới). "XEM TRƯỚC VỚI VÍ DỤ": giá cơ sở 100.000 đ, giá sàn dự kiến chữ đỏ. "Lưu thay đổi" mờ tới khi sửa.'],
      ['error', 'Sàn > niêm yết', 'Lỗi đỏ dưới ô sàn (câu có dấu chấm; lỗi khác cùng ô thì không); helper trong ô ẩn nhưng dòng dưới vẫn hiện.'],
      ['confirm', 'Áp dụng?', 'Sheet không tiêu đề sheet: "Áp dụng quy tắc lên sản phẩm đã có giá?" + câu + "Hủy" | "Áp dụng" (xanh, dù đổi giá hàng loạt).'],
    ],
  },
  {
    id: 'store-rule-history', group: 'settings', code: 'SP-20', title: 'Lịch sử khung giá cửa hàng', route: '/more/product-settings/store-price-rule/history', states: [
      ['loaded', 'Có dữ liệu', 'T2-F6 (2026-12-08): người làm hiện tên (RPC đổi 8 ký tự UUID → tên thành viên). iPhone (chốt Live 2026-12-03): nhóm theo tháng ("Tháng 11/2026"), mỗi nhóm một khối dòng — ngày dd/MM + giờ · "Niêm yết 25.0% → 28.0%" / "Sàn 12.0% → 14.0%" / "Bởi: …" · nhãn "Hiện tại"; banner vàng thành câu xám ở cuối. Web (chốt 2026-12-01): hộp thoại bảng 760 trên SP-18 — câu thông tin chữ xám; Thời gian (+ "Hiện tại") · Giá niêm yết · Giá sàn (tỷ lệ đậm + "trước → sau") · Người làm. iPhone: Tiêu đề "Lịch sử thay đổi" (trùng SP-22). Banner vàng một câu. Thẻ: ngày ISO bold | "Hiện tại"; **"Bởi: 3f9a2c1b"** (SP-22 ghi "bởi …" thường); hai hàng tỉ lệ + "(+25.0% → +28.0%)" nhỏ canh phải. Lần đầu không có dòng trước → sau.'],
      ['empty', 'Chưa có', 'Icon đồng hồ + "Chưa có lịch sử thay đổi" (SP-22: "… thay đổi nào").'],
      ['error', 'Lỗi', 'Một dòng chữ xám, không nút thử lại (SP-22 có).'],
      ['loading', 'Đang tải', 'Vòng Material.'],
    ],
  },
];

export const CASES = Object.fromEntries(SCREENS.map((s) => [s.id, s.states.map(([id]) => id)]));
