// Danh sách ca dùng chung: main.js, viewer.js, tools/capture.mjs.
// Mỗi màn thuộc một nhóm (đợt). Mỗi state: [mã, nhãn ngắn, điều cần nhìn]. Mỗi ca vẽ ở cả hai khổ (iPhone 390, Web 1280).
// Vẽ đúng Flutter hiện tại (apps/erp/lib/features/inventory, G5 đã xong); prototype cũ chỉ lấy dữ liệu mẫu.
// Soát lại 2026-12-02 (người dùng chốt): nhóm theo 6 tab của trang Kho web; màn chỉ có trên iPhone gắn `only: 'iphone'`
// (cả màn) hoặc phần tử thứ 4 `{ only: 'iphone' }` (một ca) — trang xem, ảnh chụp và test chỉ vẽ khổ iPhone cho các ca đó.
// Quy tắc màn con web (người dùng chốt 2026-12-02):
//  1. Xem / sửa nhỏ = hộp trên tab (Chi tiết tồn 900, sửa ngưỡng 560, chi tiết phiếu nhận). Luồng nhiều bước (lập phiếu nhận, tạo phiên → đếm → đếm lại,
//     chốt kỳ giá vốn, tạo / sửa chương trình, ghi nhận chiết khấu) và trang P1 = trang toàn màn có "‹ Kho · <tab>", xong quay về đúng tab.
//  2. Web không có trang kết quả: ghi xong → toast + mở chi tiết vừa tạo (phiếu nhận, phiên kiểm kê, lần tính, chương trình).
//  3. "Xem tất cả" chương trình ở tab Giá trị kho mở P1 toàn màn ("‹ Kho · Giá trị kho").
export const GROUPS = [
  { id: 'stock', title: 'Tab Tồn kho' },
  { id: 'receipt', title: 'Tab Nhận hàng' },
  { id: 'stocktake', title: 'Tab Kiểm kê' },
  { id: 'valuation', title: 'Tab Giá trị kho' },
  { id: 'report', title: 'Tab Báo cáo' },
  { id: 'policy', title: 'Tab Chính sách tồn' },
  { id: 'mobile', title: 'Lối vào Kho (chỉ iPhone)' },
];

export const SCREENS = [
  {
    id: 'hub', group: 'mobile', only: 'iphone', code: 'SCR-090', title: 'Kho', route: '/warehouse', states: [
      ['loaded', 'Chủ cửa hàng', 'Trong nhánh "Thêm" → iPhone có thanh dưới (tab Thêm sáng), web có thanh bên ("Quản lý" sáng). VPageScaffold "Kho": iPhone có nút ← (arrowLeft), web không. Thân cột 720. Ô tìm "Tìm sản phẩm, SKU hoặc quét mã" (web bó 720 — bằng cột nên không thấy khác). 3 nút nhanh Nhận hàng · Kiểm kê · Tra cứu tồn (ô icon nền xanh lam nhạt #EDF6FF). "Cần chú ý" 5 thẻ: Tồn kho cần chú ý (vòng cam, đếm sản phẩm) · Kiểm kê đang dở · Chương trình đạt mốc · Kỳ 11/2026 chưa chốt giá vốn (không có số) · Lần tính giá vốn chờ công bố. "Quản lý kho" 6 thẻ icon trần. **Web (gộp 2026-12-02 — hub-web.js):** MỘT trang Kho có tab, KHÔNG có tab Tổng quan — mở Kho là vào thẳng tab Tồn kho (bảng SCR-001). Đầu trang "Kho" 28 + "Kho chính · 8 sản phẩm · Dữ liệu đến …" + nút "+ Nhận hàng"; thanh tab Tồn kho (4) | Nhận hàng | Kiểm kê (1) | Giá trị kho (3) | Báo cáo | Chính sách tồn — số vàng = việc chờ. Việc chờ hiện thành dải nhắc có nút ở đầu tab tương ứng (Kiểm kê: "Tiếp tục"; Giá trị kho: "Ghi nhận", "Chốt kỳ", "Xem").'],
      ['not-activated', 'Kho chưa có hàng', 'Kho chưa có biến động: banner info "Kho chưa có hàng" + nút "Lập phiếu nhận"; không có "Cần chú ý". iPhone: banner nằm giữa ô tìm và nút nhanh. Web: tab Tồn kho hiện thẻ "Chưa có dữ liệu tồn kho" + "Lập phiếu nhận"; tab không có số.'],
      ['staff', 'Nhân viên', 'Không phải chủ: "Cần chú ý" chỉ còn Tồn kho + Kiểm kê; "Quản lý kho" (web: thanh tab, không số Giá trị kho) bỏ "Giá trị kho" và mục chỉ chủ (Lãi gộp, Nhập hàng theo NCC).'],
      ['loading', 'Đang tải', 'iPhone: khung xương ô tìm 44, thẻ 96, hai dòng 64. Web: đầu trang + thanh tab hiện ngay, bảng Tồn kho là khung xương.'],
      ['error', 'Lỗi tải', 'InventoryEmpty giữa màn: "Chưa tải được Kho" + e.userMessage() (mất mạng: "Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.") + "Thử lại". Web: thẻ lỗi trong tab Tồn kho, các tab khác vẫn dùng được.'],
    ],
  },
  {
    id: 'area', group: 'mobile', only: 'iphone', code: 'SCR-091…096', title: 'Khu vực kho', route: '/warehouse/area/inventory', states: [
      ['inventory', 'Tồn kho', 'Trang khu vực: VPageScaffold tiêu đề = tên khu, nút ← cả hai khổ; danh sách VListRow (không thẻ) ô icon 36 nền xanh nhạt. Một mục "Tồn kho & khả dụng". Còn thanh dưới / thanh bên. **Web (gộp 2026-12-02 — hub-web.js webAreaPage):** là tab của trang Kho. Khu 1 chức năng → tab mang tên chức năng, hiện thẳng nội dung: Tồn kho = bảng SCR-001; Nhận hàng / Kiểm kê / Chính sách tồn = thẻ chờ (bản web vẽ ở đợt sau). Khu nhiều chức năng (Giá trị kho, Báo cáo của chủ) → bảng Chức năng · Mô tả · Tình trạng + ›. Nhân viên: không có tab Giá trị kho; Báo cáo chỉ 1 mục nên mở thẳng.'],
      ['movement', 'Nhập, xuất & hoàn trả', 'Một mục "Nhận hàng".'],
      ['control', 'Kiểm kê & xử lý', 'Một mục "Kiểm kê kho".'],
      ['valuation', 'Giá trị kho', 'Chỉ chủ cửa hàng: "Chương trình nhà cung cấp", "Giá vốn". **Web (chốt Impeccable Live 2026-12-02 lần 2, PA1 "Việc cần làm lên đầu", valuation-web.js):** tab hiện thẳng: dải "Cần bạn xử lý 2" (lưới 2 thẻ việc: Công bố giá vốn kỳ 11/2026 → Xem và công bố · Ghi nhận chiết khấu đạt mốc → Ghi nhận); dưới hai thẻ xếp chồng: "Giá vốn" (chính sách + nút phụ Chốt kỳ 11/2026; bảng Lần tính · Chênh lệch giá trị kho · Tình trạng, gồm cả 3 lần đã công bố) | "Chương trình nhà cung cấp" (+ Tạo chương trình; bảng Chương trình (NCC · loại) · Ưu đãi / tiến độ · Trạng thái; Xem tất cả).'],
      ['history', 'Báo cáo & lịch sử', 'Chủ: 3 mục (Báo cáo tồn & thẻ kho, Lãi gộp, Nhập hàng theo NCC).'],
      ['history-staff', 'Báo cáo (nhân viên)', 'Nhân viên: chỉ "Báo cáo tồn & thẻ kho".'],
      ['setup', 'Thiết lập kho', 'Một mục "Chính sách tồn & cận hạn".'],
    ],
  },
  {
    id: 'stock', group: 'stock', code: 'SCR-001', title: 'Tồn kho & khả dụng', route: '/warehouse/stock', states: [
      ['loaded', 'Danh sách', 'Ngoài nhánh tab → iPhone KHÔNG có thanh dưới; web vẫn có thanh bên. App bar "Tồn kho" + ← (arrowLeft). Dòng ngữ cảnh "Kho chính · Dữ liệu đến 09:41, 01/12/2026". Ô tìm, chip Tất cả 8 · Hết hàng 1 · Tồn thấp 2 · Cận hạn 1 · Hết hạn 1. "Tất cả" sắp theo mức gấp. iPhone: thẻ VStockRow (tên, mã; số khả dụng mono 16 w700 + badge chấm). Web (bó 1160): luôn chọn sẵn dòng đầu → hai cột 7 | 5: bảng (Sản phẩm · Khả dụng · Tồn vật lý · Chỉ báo) | cột chi tiết một cột của dòng chọn (thẻ Khả dụng, Giá vốn, Lô và hạn dùng dạng bảng, Nguồn và thời điểm cập nhật). **Web (chốt Impeccable Live 2026-12-02, stock-web.js):** là tab "Tồn kho" của trang Kho (đầu trang "Kho" + thanh tab, không trang riêng, không cột chi tiết phải). Thẻ bảng: tab lọc có số (thay chip) · ô tìm có "/" · bảng Sản phẩm (mã · theo lô) · Khả dụng (số đậm + đvt, 0 đỏ) · Tồn vật lý · Ngưỡng / mục tiêu ("Chưa đặt") · Lô gần hạn nhất (HSD đỏ / vàng) · Chỉ báo · ›; chân "Hiển thị n / 8 sản phẩm". Bấm dòng mở Chi tiết tồn.'],
      ['filter-low', 'Lọc tồn thấp', 'Chip "Tồn thấp" sáng; badge theo chỉ báo đang lọc.'],
      ['search', 'Đang tìm', '"amox" → một dòng; nút × trong ô.'],
      ['no-result', 'Không có kết quả', '"Không có kết quả phù hợp" + "Xóa tìm kiếm và bộ lọc" dưới ô tìm và chip.'],
      ['staff', 'Nhân viên', 'Web: thanh tab không có Giá trị kho (chuyển từ ca Nhân viên của Kho web). iPhone như Danh sách.'],
      ['stale', 'Dữ liệu cũ', 'Banner vàng "Dữ liệu có thể đã cũ" + nút "Làm mới" trên ô tìm.'],
      ['empty', 'Kho trống', 'Chỉ dòng ngữ cảnh + "Chưa có dữ liệu tồn kho" (không ô tìm, không chip, không nút). Web: thẻ "Chưa có dữ liệu tồn kho" + "Lập phiếu nhận".'],
      ['loading', 'Đang tải', 'Khung xương ô tìm + 4 dòng.'],
      ['error', 'Lỗi tải', '"Không thể tải dữ liệu tồn kho" + "Thử lại".'],
      ['denied', 'Không có quyền', 'Ổ khoá, "Bạn chưa có quyền xem tồn kho", nút "Về Kho".'],
    ],
  },
  {
    id: 'stock-detail', group: 'stock', code: 'SCR-003', title: 'Chi tiết tồn', route: '/warehouse/stock/nob', states: [
      ['lots', 'Theo lô, cận hạn', 'App bar tên SP + "SP-000184 · hộp". Thẻ Khả dụng (mono 22 w700), Tồn vật lý; dòng "Ngưỡng 30 · Mục tiêu 80 hộp" + "Sửa ngưỡng" chữ xanh. Thẻ Giá vốn: chính thức "Chưa công bố" (giá tạm), bình quân liên hoàn, giá trị tồn (sổ), "Lịch sử giá vốn" (sheet phiên bản giá vốn: ca cost-versions), phương pháp + câu giá tạm. "Lô và hạn dùng" (2 lô, sắp theo HSD; lô cận hạn có badge vàng). "So sánh nhà cung cấp", "Nguồn và thời điểm cập nhật". Web: hai cột 5 | 7 khe 24. **Web (chốt Impeccable Live 2026-12-02, stock-detail-web.js):** hộp 900 giữa màn trên bảng tab Tồn kho (kiểu chi tiết đơn T5): đầu hộp tên SP 22 + "mã · đvt · theo lô" + ×; 3 ô số Khả dụng (nhãn chỉ báo) · Tồn vật lý (dòng đỏ phần hết hạn) · Ngưỡng / mục tiêu (+ "Sửa ngưỡng" / "Đặt ngưỡng"); dải đỏ "Có lô hết hạn" + "Điều chỉnh lô hết hạn"; bảng lô Lô · HSD (đỏ / vàng) · Tồn · Tình trạng ("Cận hạn · còn 29 ngày") · nút "Điều chỉnh" ở lô hết hạn; hai thẻ Giá vốn | Nguồn cập nhật; chân: "Lịch sử giá vốn" trái, "So sánh nhà cung cấp" · "Xem thẻ kho" phải. Nhân viên: không thẻ Giá vốn, không "Lịch sử giá vốn", không "Sửa ngưỡng".'],
      ['expired', 'Có lô hết hạn', 'Tylosin: badge "Tồn thấp" cạnh số; dòng "Không đủ điều kiện bán: Hết hạn 11 lọ"; banner đỏ "Có lô hết hạn" + nút "Điều chỉnh lô hết hạn"; lô TY2408 badge "Hết hạn" chấm rỗng.'],
      ['no-threshold', 'Chưa có ngưỡng', 'Oxytetracycline: không dòng ngưỡng; câu "Chưa cấu hình ngưỡng tồn…" + nút "Đặt ngưỡng tồn". Không theo lô → không có khối lô.'],
      ['out', 'Hết hàng', 'Enrofloxacin: "0 chai" + badge đỏ "Hết hàng" chấm rỗng.'],
      ['normal', 'Bình thường', 'Royal Canin: không badge, không lô.'],
      ['staff', 'Nhân viên', 'Không phải chủ: không thẻ Giá vốn, không "Sửa ngưỡng".'],
      ['stale', 'Dữ liệu cũ', 'Banner vàng "Dữ liệu đến 09:41 · 01/12/2026. Hãy làm mới…" + "Làm mới".'],
      ['loading', 'Đang tải', 'Khung xương thẻ + 3 dòng.'],
      ['error', 'Lỗi tải', '"Không thể tải chi tiết tồn kho" + "Thử lại".'],
      ['denied', 'Không có quyền', 'Tiêu đề "Chi tiết tồn kho", không phụ đề.'],
    ],
  },
  {
    id: 'stock-sheet', group: 'stock', only: 'iphone', code: 'SCR-003', title: 'Sheet chi tiết tồn', route: '/warehouse/stock/nob', states: [
      ['lot-near', 'Lô cận hạn', 'Web (2026-12-02): không có sheet lô — vẽ hộp Chi tiết tồn (lô cận hạn hiện "Cận hạn · còn 29 ngày" ngay trong bảng). iPhone: showVAdaptiveSheet: iPhone sheet đáy có tiêu đề "Lô DH2509"; web hộp 480 giữa màn có nút Đóng. Câu "Nobivac DHPPi · HSD 30/12/2026", nhóm khoá–giá trị (Tồn vật lý, Đủ điều kiện bán), banner vàng "Cận hạn" "Còn 29 ngày · vẫn đủ điều kiện bán…".'],
      ['lot-expired', 'Lô hết hạn', 'Web: hộp Chi tiết tồn Tylosin (nút "Điều chỉnh" ở dòng lô). iPhone: Lô TY2408: Đủ điều kiện bán 0 lọ, banner đỏ "Hết hạn", nút "Điều chỉnh lô hết hạn".'],
      ['provenance', 'Nguồn cập nhật', 'Web: thẻ "Nguồn cập nhật" trong hộp Chi tiết tồn + nút "Xem thẻ kho" ở chân. iPhone: "Nguồn và thời điểm cập nhật": Dữ liệu đến · Nhận hàng gần nhất "28/11/2026 · +70 hộp" (mono) + nút "Xem thẻ kho và lịch sử" có icon.'],
    ],
  },
  {
    id: 'policy', group: 'policy', code: 'SCR-062 / 063', title: 'Chính sách tồn & cận hạn', route: '/warehouse/stock-policy', states: [
      ['thresholds', 'Ngưỡng tồn', 'App bar "Chính sách tồn & cận hạn" + ←. Thân bó 1024. VSegmentedControl Ngưỡng tồn | Cận hạn. Chip Tất cả 8 · Chưa có ngưỡng 1. Web: bảng sửa tại ô (Sản phẩm · ĐVT · Khả dụng · Ngưỡng cảnh báo · Mức tồn mục tiêu · Chỉ báo), ô K7EditCell cao 40; thanh đáy "Huỷ thay đổi" | "Lưu thay đổi (0)" cùng mờ. iPhone: thẻ "Ngưỡng 30 · Mục tiêu 80 hộp" + badge, bấm mở sheet; không thanh đáy. Câu nhỏ "Thay đổi chính sách không làm đổi số tồn." **Web (chốt Impeccable Live 2026-12-02, policy-web.js):** là tab "Chính sách tồn" của trang Kho (đầu trang + thanh tab Kho). Một thẻ: tab con Ngưỡng tồn | Cận hạn; chip Tất cả / Chưa có ngưỡng + ghi chú ⓘ bên phải. **Ngưỡng tồn (chốt Live lần 2, 2026-12-02, PA2 "Hộp có thước"):** bảng CHỈ ĐỌC Sản phẩm · Khả dụng · Ngưỡng cảnh báo · Mức tồn mục tiêu ("Chưa đặt" chữ mờ) · Chỉ báo · ›; bấm dòng mở hộp 560 sửa một sản phẩm, Lưu là lưu ngay (bỏ sửa tại ô, thanh lưu và hộp "Lưu n thay đổi?"). Tab Cận hạn (đổi 2026-12-02, cùng kiểu Ngưỡng tồn): dòng "Số ngày cận hạn mặc định" chỉ đọc (30 ngày ›) + bảng sản phẩm có số ngày riêng chỉ đọc (›), bấm mở hộp 560 có thước thời gian; "+ Thêm sản phẩm"; không thanh lưu. Nhân viên: dải info, số chỉ đọc, không nút.'],
      ['thresholds-dirty', 'Đang sửa một dòng (web)', '**Web (chốt Live 2026-12-02):** hộp 560 sửa Amox 500 đang mở — đầu hộp tên + mã + ×; "41 hộp khả dụng" (28 w700) + chỉ báo hiện tại; thước 0…92 hộp: vùng dưới ngưỡng vàng nhạt, vạch Ngưỡng 20 (vàng), vạch Mục tiêu 60 (xanh), chấm Khả dụng 41; hai ô Ngưỡng cảnh báo 20 | Mức tồn mục tiêu 60; "Chỉ báo sau khi lưu: Tồn thấp → Bình thường"; Huỷ | Lưu. Dòng Amox tô xanh sau hộp. Flutter: Web: chấm xanh 8 trước tên dòng đã sửa (Amox, Oxytetracycline); chỉ báo tính theo nháp; "Lưu thay đổi (2)" sáng. iPhone như Ngưỡng tồn (iPhone sửa bằng sheet, lưu ngay).'],
      ['thresholds-error', 'Lỗi mục tiêu (web)', '**Web (chốt Live 2026-12-02):** trong hộp sửa Amox: 20 / 10 → ô mục tiêu đỏ + lỗi, ẩn vạch mục tiêu và dòng chỉ báo sau khi lưu, "Lưu" mờ. Flutter: Web: Amox mục tiêu 10 < ngưỡng 20 → ô viền đỏ + "Mục tiêu phải lớn hơn hoặc bằng ngưỡng."; "Lưu thay đổi (1)" mờ.'],
      ['unset', 'Chưa có ngưỡng', 'Chip "Chưa có ngưỡng" sáng → một dòng Oxytetracycline.'],
      ['unset-empty', 'Hết chưa có ngưỡng', '"Không còn sản phẩm nào chưa có ngưỡng" + "Xem tất cả".'],
      ['expiry', 'Cận hạn', '**Web (chốt Impeccable Live 2026-12-03 PA2 "Một bảng mọi sản phẩm theo lô"):** hàng công cụ Ngưỡng tồn | Cận hạn · lọc Tất cả 4 · Số ngày riêng 1 · Có lô cận hạn / hết hạn 2 · ô tìm "Tên, mã sản phẩm hoặc mã lô"; dòng "Số ngày cận hạn mặc định 30 ngày" + Sửa; bảng Sản phẩm theo lô · Số ngày cận hạn (30 ngày · mặc định / 60 ngày + Riêng) · Lô gần hạn nhất + HSD · Còn · Trạng thái (+n lô); bấm dòng mở hộp số ngày riêng; không còn nút Thêm sản phẩm. Flutter — Tab Cận hạn: "Mặc định cho mọi sản phẩm" (15 w600), ô "Số ngày cận hạn" 30 ngày (web rộng 200), câu "Tính từ ngày hiện tại đến hạn dùng."; "Sản phẩm có chính sách riêng": Nobivac 60 ngày + "Dùng mặc định" (web bảng, iPhone thẻ); "Thêm sản phẩm" (web trái, iPhone full). Thanh đáy "Lưu thay đổi" mờ ở CẢ HAI khổ.'],
      ['expiry-dirty', 'Cận hạn đã sửa', '**Web:** hộp "Số ngày cận hạn mặc định" — thước Hôm nay → 180 ngày (vùng 45 ngày vàng nhạt, chấm lô WK2603, "2 lô xa hơn"), ô 45 ngày, "Lô cận hạn sau khi lưu: Không có lô nào trong khoảng này.", Huỷ | Lưu. Flutter: Số ngày 45 → "Lưu thay đổi" sáng.'],
      ['expiry-error', 'Số ngày sai', '**Web:** trong hộp mặc định, ô đỏ + lỗi, Lưu mờ. Flutter: 0 → ô đỏ "Số ngày cận hạn phải lớn hơn 0."; nút lưu mờ.'],
      ['expiry-unset', 'Bỏ trống số ngày', '**Web:** hộp mặc định ô trống, "Chưa đặt: không đánh dấu lô cận hạn.", vẫn Lưu được. Flutter: Ô trống → câu "Chưa đặt: không đánh dấu lô cận hạn."; vẫn lưu được.'],
      ['expiry-product', 'Sửa số ngày riêng (web)', '**Web (2026-12-02):** bấm dòng Nobivac → hộp 560: tên + "SP-000184 · Số ngày cận hạn riêng"; thước có lô DH2509 (còn 29 ngày, trong vùng 60 ngày) và DH2507; ô 60 ngày + "Mặc định: 30 ngày"; "Lô cận hạn sau khi lưu: DH2509 · HSD 30/12/2026 · còn 29 ngày"; chân "Dùng mặc định" trái, Huỷ | Lưu. iPhone vẽ tab Cận hạn.'],
      ['expiry-empty', 'Chưa có chính sách riêng', '"Chưa có sản phẩm nào có chính sách riêng." chữ nhỏ.'],
      ['staff', 'Nhân viên (chỉ xem)', 'Banner info "Chỉ chủ cửa hàng thay đổi được chính sách." + "Bạn có thể xem các mức hiện tại."; ô sửa nền xám tắt; iPhone thẻ không có ›; không thanh đáy.'],
      ['conflict', 'Xung đột phiên bản', 'Banner vàng "Chính sách vừa được cập nhật" + "Tải lại".'],
      ['save-error', 'Lưu lỗi', 'Banner đỏ "Chưa lưu được chính sách" + nút "Thử lại" trong banner.'],
      ['toast-saved', 'Đã lưu', 'Toast xanh "Đã lưu chính sách · Lần 8".'],
      ['loading', 'Đang tải', 'Khung xương.'],
      ['denied', 'Không có quyền', '"Bạn chưa có quyền xem hoặc thay đổi chính sách tồn" + "Về Kho".'],
      ['error', 'Lỗi tải', '"Không thể tải chính sách" + "Thử lại".'],
    ],
  },
  {
    id: 'policy-sheet', group: 'policy', code: 'SCR-062 / 063', title: 'Sheet chính sách', route: '/warehouse/stock-policy', states: [
      ['edit', 'Sửa ngưỡng một SP', '**Web (chốt Live 2026-12-02):** hộp 560 có thước (như ca Đã sửa của Chính sách tồn). iPhone (bấm thẻ Amox): sheet tiêu đề tên SP, "Khả dụng 41 hộp", hai ô Ngưỡng cảnh báo / Mức tồn mục tiêu (44), "Sau khi lưu: Không có cảnh báo", nút "Huỷ" | "Lưu" canh phải. Web không mở sheet này (sửa tại ô) — vẽ cùng nội dung ở hộp 480 để đối chiếu.', { only: 'iphone' }],
      ['add-product', 'Thêm sản phẩm', '**Web: không có** (Live 2026-12-03 PA2 — bảng Cận hạn liệt kê mọi sản phẩm theo lô, bấm dòng đặt số ngày riêng). Bản web cũ 2026-12-02: hộp 520 "Thêm sản phẩm có số ngày riêng": ô tìm, danh sách chọn nhiều (ô tick; tên · mã · lô gần hạn nhất + HSD), ô "Số ngày cận hạn" áp chung (mặc định 30), chân "Đã chọn n" + Huỷ | "Thêm n sản phẩm". iPhone: Tab Cận hạn → "Thêm sản phẩm": danh sách SP theo lô chưa có chính sách riêng (VListRow tên + mã, ›), nút "Đóng" canh phải.', { only: 'iphone' }],
      ['leave', 'Bỏ thay đổi?', 'Rời trang khi còn sửa: VConfirmDialog "Bỏ thay đổi chưa lưu?" — "Ở lại" | "Bỏ thay đổi" nền đỏ.'],
    ],
  },
  {
    id: 'threshold-single', group: 'policy', only: 'iphone', code: 'SCR-062 · một SP', title: 'Ngưỡng một sản phẩm', route: '/warehouse/stock-policy/product/oxy', states: [
      ['default', 'Chưa có ngưỡng', '**Web (người dùng chốt 2026-12-02):** không có trang riêng và không sửa trong hộp chi tiết — ngưỡng chỉ sửa ở tab Chính sách tồn. "Sửa ngưỡng" / "Đặt ngưỡng" trong hộp Chi tiết tồn mở tab đó với hộp sửa ngưỡng (560, có thước) của đúng sản phẩm (chốt Live 2026-12-02). Ca web: Chưa có ngưỡng (hai ô trống, thước chỉ có chấm khả dụng, Lưu mờ) / Đã nhập / Lỗi / Nhân viên (tab chỉ xem, không hộp) / Đang tải / Không có quyền / Không tìm thấy (toast đỏ "Không tìm thấy sản phẩm" trên tab). iPhone: Mở từ "Đặt ngưỡng tồn" ở chi tiết tồn. VAppBar tên SP + phụ đề "Ngưỡng tồn", nút ← mặc định (chevron). Thân bó 560. Hai ô trống → "Lưu" mờ.'],
      ['filled', 'Đã nhập', '5 / 20 → "Sau khi lưu: Không có cảnh báo"; "Lưu" sáng (thanh đáy bó 560).'],
      ['error', 'Mục tiêu nhỏ hơn ngưỡng', 'Amox 50 / 30 → lỗi đỏ dưới ô mục tiêu; "Lưu" mờ.'],
      ['staff', 'Nhân viên', 'Banner info chỉ xem, ô tắt, không thanh đáy.'],
      ['loading', 'Đang tải', 'Tiêu đề "Đang tải...".'],
      ['denied', 'Không có quyền', 'Tiêu đề "Ngưỡng tồn".'],
      ['not-found', 'Không tìm thấy', 'Tiêu đề "Không tìm thấy", câu "Sản phẩm không tồn tại." giữa màn.'],
    ],
  },
  // ================================================================ đợt 2 · Nhận hàng (vẽ đúng Flutter, web chưa thiết kế lại)
  {
    id: 'receipts', group: 'receipt', code: 'SCR-007', title: 'Phiếu nhận hàng', route: '/warehouse/receipts', states: [
      ['loaded', 'Danh sách', '**Web (chốt Impeccable Live 2026-12-02, PA3, receipt-web.js):** là tab "Nhận hàng" của trang Kho — bấm tab hiện thẳng danh sách. Đầu trang Kho bỏ nút "+ Nhận hàng". Thẻ: cột trái 240 "Nhà cung cấp" (Tất cả NCC 5 + từng NCC kèm số phiếu, bấm để lọc, thay dropdown); phải: ô tìm + nút chính duy nhất "+ Lập phiếu nhận"; bảng Số phiếu (tên NCC nhỏ dưới) · Ngày nhận · Dòng / Lô · Người nhận · Tổng giá gốc · ›; chân "Hiển thị n / 5 phiếu nhận". Flutter: VPageScaffold "Phiếu nhận hàng" + ← (arrow_back); app bar có nút nhỏ "Nhận hàng" VÀ nút nổi mở rộng "+ Nhận hàng" (trùng). Hàng ô tìm "Tìm theo số phiếu, chứng từ, NCC..." + DropdownButton "Tất cả NCC" (Material, không viền). iPhone: thẻ VCard "PN-… · NCC", "3 dòng (4 lô)", tổng giá gốc chữ xanh, "ngày · người nhận". Màn ≥ 900: Table 6 cột Số phiếu · Nhà cung cấp · Dòng / Lô · Tổng giá gốc (xanh, phải) · Ngày nhận · Người nhận; đầu cột labelDefault xám (không viết hoa). Thân web cột 1200 (kín 1120).'],
      ['supplier', 'Lọc theo NCC', 'Mở từ hồ sơ NCC (Theme 3 "Lịch sử nhập hàng") hoặc chọn dropdown: phụ đề app bar "Nhà cung cấp: …", dropdown hiện tên NCC.'],
      ['search', 'Đang tìm', 'Lọc theo số phiếu / chứng từ / NCC.'],
      ['no-result', 'Không có kết quả', 'Chữ giữa "Không tìm thấy phiếu nhận phù hợp." (không icon, không nút).'],
      ['empty', 'Chưa có phiếu', '"Chưa có phiếu nhận hàng nào." — không có dropdown NCC (chưa có NCC nào trong phiếu).'],
      ['loading', 'Đang tải', 'CircularProgressIndicator Material giữa (không khung xương như Kho).'],
      ['error', 'Lỗi tải', '"Không tải được danh sách phiếu nhận." + nút nhỏ "Thử lại".'],
    ],
  },
  {
    id: 'receipt-header', group: 'receipt', code: 'SCR-008', title: 'Thông tin nhận hàng', route: '/warehouse/receipts/new', states: [
      ['empty', 'Mới', '**Web (chốt Impeccable Live 2026-12-02, PA2 — receipt-new-web.js):** trang toàn màn "‹ Kho · Nhận hàng" + "Lập phiếu nhận" + thanh bước 1 Thông tin phiếu · 2 Hàng thực nhận · 3 Rà soát; thẻ 720 giữa trang: "Nhà cung cấp *" ô tìm + "Nhập gần đây" lưới 2 cột (tên, mã, ngày nhập gần nhất, nhãn chương trình đạt mốc / đang chạy; bấm là chọn — thay sheet chọn NCC, ca Chọn nhà cung cấp = gõ tìm "Phương"); "Số chứng từ"; chân dính đáy lý do · Huỷ · "Tiếp tục: Hàng thực nhận". **Web (quy tắc 2026-12-02):** trang toàn màn "‹ Kho · Nhận hàng", xong quay về tab Nhận hàng. VPageScaffold "Thông tin nhận hàng" + ←. "Nhà cung cấp *" ô chọn (bấm mở sheet), "Số chứng từ" + mô tả "Số hoá đơn hoặc phiếu giao hàng từ nhà cung cấp (nếu có).", nút "Tiếp tục" full. Web cột 720.'],
      ['supplier-error', 'Chưa chọn NCC', 'Bấm Tiếp tục khi chưa chọn: ô đỏ + "Chọn nhà cung cấp trong danh sách."'],
      ['filled', 'Đã nhập', '"Công ty TNHH Thú y An Việt (NCC-0012)", "HĐ 0001523".'],
      ['supplier-sheet', 'Chọn nhà cung cấp', 'showVAdaptiveSheet "Chọn nhà cung cấp": VListRow tên + "Mã: …", dấu ✓ xanh ở NCC đang chọn; "Mua lẻ / khác" không mã. Web hộp 480.'],
      ['discard', 'Bỏ phiếu đang lập?', 'Bấm ← khi đã nhập: sheet "Bỏ phiếu đang lập?" — "Thông tin và các dòng hàng đã nhập sẽ mất.", "Bỏ phiếu" nền đỏ trên, "Ở lại" viền dưới.'],
      ['loading', 'Đang tải', 'Scaffold không app bar, khung xương giữa.'],
      ['load-failed', 'Lỗi tải', 'Không app bar: "Không thể tải dữ liệu" + "Vui lòng kiểm tra lại kết nối và thử lại." + "Thử lại".'],
    ],
  },
  {
    id: 'receipt-lines', group: 'receipt', code: 'SCR-009', title: 'Hàng thực nhận', route: '/warehouse/receipts/new/lines', states: [
      ['several', '3 mặt hàng', '**Web (chốt Impeccable Live 2026-12-02, PA1 "Như tờ hoá đơn" — receipt-lines-web.js):** bước 2 trang toàn màn; trái tờ phiếu như hoá đơn NCC (đầu phiếu NCC + mã | Số chứng từ, Ngày nhập, Kho; bảng Hàng hoá · Lô · Hạn dùng · SL · SL (gồm tặng) · Đơn giá · Thành tiền, dòng thiếu nền đỏ nhạt, dòng đang sửa viền; hàng cuối ô tìm thêm sản phẩm; khối tổng Tiền hàng / Giảm theo bậc / Thành tiền); phải 360 ngăn sửa dòng đang chọn (= SCR-084); chân lý do · Quay lại · "Tiếp tục: Rà soát". VPageScaffold "Hàng thực nhận" + phụ đề "NCC · HĐ". Ô "Tìm tên, mã sản phẩm hoặc mã vạch" (bấm mở sheet). Thẻ dòng: tên, "mã · đvt" | "60 hộp" + thành tiền mono; dòng ưu đãi "Giảm 5%" / "tặng 2 hộp"; dòng chưa xong viền đậm + lý do chữ xanh ("Nhập hạn dùng"). Chân: "Còn 1 mặt hàng chưa xử lý" + "Tiếp tục" mờ. **Web:** cột 720 chia 5 | 7 — trái danh sách (dòng chọn nền xanh viền 2), phải thẻ "Chi tiết hàng thực nhận" = trình sửa dòng (rất chật).'],
      ['from-product', 'Mở từ Chi tiết tồn', 'Từ Chi tiết tồn → "Nhận hàng" (Flutter: /warehouse/receipts/new?product_id=): sau bước NCC, danh sách có sẵn một dòng Nobivac DHPPi (đơn vị cơ sở) chưa nhập lô / giá. Hộp Chi tiết tồn web hiện chưa có nút này — thêm khi thiết kế lại.'],
      ['first', 'Dòng đầu chưa nhập', 'Vừa chọn SP đầu tiên (Tylosin): lý do "Nhập mã lô".'],
      ['done', 'Đủ thông tin', '"Tiếp tục" sáng, không câu lý do.'],
      ['empty', 'Chưa có dòng', '"Chưa có mặt hàng nào. Tìm sản phẩm ở trên để thêm." + "Thêm ít nhất một mặt hàng".'],
    ],
  },
  {
    id: 'receipt-editor', group: 'receipt', code: 'SCR-084', title: 'Chi tiết hàng thực nhận', route: '/warehouse/receipts/new/lines/editor', states: [
      ['lots', 'Theo lô + ưu đãi bậc', '**Web:** là ngăn sửa bên phải của tờ phiếu (receipt-lines-web.js webReceiptEditor): lô (Mã lô, Hạn dùng, SL nhận) + Thêm lô khác, Đơn giá, SL tặng, % giảm theo bậc, ưu đãi NCC, Xoá dòng | Lưu dòng. iPhone: trang riêng "Chi tiết hàng thực nhận". Thẻ SP (icon hộp Material, tên, mã · đvt, link "So sánh nhà cung cấp", chip "Đã chọn"). "Các lô thực nhận": từng lô là khối thu gọn "DH2602 · HSD 28/02/2028 · 40 hộp" — lô đang mở có Mã lô *, Hạn dùng * (dd/mm/yyyy + gợi ý), "Thêm ngày sản xuất", Số lượng nhận *, "Xóa lô" đỏ; "Thêm lô khác". "Giá mua / hộp *" + "Theo hoá đơn, đã gồm VAT.". "Ưu đãi nhà cung cấp": banner info tên chương trình + dòng gợi ý; "% giảm theo bậc"; "SL tặng". Thẻ Tổng nhận / Thành tiền. "Xóa khỏi lần nhận" đỏ, "Xong". **Web:** không có trang — là cột phải của SCR-009.'],
      ['untracked', 'Không theo lô + tặng', 'Amox: một ô "Số lượng nhận *"; banner "Mua 10 tặng 1"; không ô % giảm.'],
      ['offer-loading', 'Đang tải ưu đãi', 'Khung xương 48 thay banner.'],
      ['free-error', 'SL tặng sai', '"SL tặng phải nhỏ hơn số lượng nhận" đỏ.'],
      ['incomplete', 'Chưa xong', 'Lô trống "Lô 1 · Chưa hoàn tất"; chân "Nhập mã lô" + "Xong" mờ.'],
    ],
  },
  {
    id: 'receipt-sheet', group: 'receipt', code: 'SCR-009', title: 'Sheet chọn sản phẩm', route: '/warehouse/receipts/new/lines', states: [
      ['product', 'Chọn sản phẩm', '**Web:** không sheet — chọn sản phẩm là danh sách thả xuống dưới ô tìm cuối phiếu (sản phẩm đã có ghi "thêm lô"); chọn đơn vị là ô chọn trong ngăn sửa. showVAdaptiveSheet "Chọn sản phẩm": ô tìm + VListRow icon hộp, tên, "mã · các đvt".'],
      ['unit', 'Chọn đơn vị nhập', 'SP nhiều đơn vị: "Chọn đơn vị nhập" — "hộp · Đơn vị cơ sở", "thùng · Hệ số: 20".'],
    ],
  },
  {
    id: 'receipt-review', group: 'receipt', code: 'SCR-010', title: 'Rà soát nhận hàng', route: '/warehouse/receipts/new/review', states: [
      ['default', 'Rà soát', '**Web (chốt Impeccable Live 2026-12-02, PA1 "Tờ phiếu đầy đủ" — receipt-review-web.js):** bước 3 trang toàn màn lập phiếu; tờ phiếu như bước 2 (đầu phiếu NCC | Số chứng từ, Ngày nhập, Kho), "3 mặt hàng · 4 lô" + "Sửa hàng thực nhận"; bảng Hàng hoá · Lô (mã · HSD · SL) · SL nhận · Giá mua (đã giảm bậc) · Chi phí · Chiết khấu · Giá gốc · Đơn giá gốc; cuối tờ ghi chú phân bổ | khối tổng có ô Chi phí thu mua, Chiết khấu thương mại, Tổng giá gốc; chân câu tác động · Quay lại · Ghi nhận. Web không sheet chi tiết dòng (ca Chi tiết dòng vẽ như Rà soát). VPageScaffold "Rà soát nhận hàng" + phụ đề. "Hàng thực nhận (3)": thẻ tên, "60 hộp · 2 lô", ưu đãi chữ xanh, › (bấm mở sheet chi tiết). "Chi phí & Chiết khấu": 2 ô tiền cạnh nhau. "Phân bổ giá gốc": dải 4 số Giá mua · Chi phí (+) · Chiết khấu (-) · Giá gốc (=); ≥ 900: bảng 7 cột Mặt hàng · Giá mua · Giảm bậc · Chi phí · Chiết khấu · Giá gốc · Đơn giá gốc; iPhone: thẻ khoá–giá trị từng dòng. Nút lớn "Ghi nhận" (không full trên web). Thân web 1200.'],
      ['attention', 'Ưu đãi đã đổi', 'Banner info "Ưu đãi đã cập nhật" đầu trang.'],
      ['network-error', 'Mất kết nối', 'Banner đỏ "Chưa ghi nhận được do mất kết nối." + nút "Thử lại".'],
      ['discount-too-large', 'Chiết khấu quá lớn', 'Chữ đỏ dưới dải số; "Ghi nhận" mờ.'],
      ['submitting', 'Đang ghi nhận', 'Nút có vòng xoay.'],
      ['line-sheet', 'Chi tiết dòng', 'Sheet: tên, "Mã · ĐVT", thẻ Đơn giá mua / SL thanh toán / Tổng nhận / Giảm bậc / Thành tiền mua, "Chi tiết lô (2)" từng thẻ lô, "Đóng".'],
    ],
  },
  {
    id: 'receipt-result', group: 'receipt', code: 'SCR-012', title: 'Kết quả nhận hàng', route: '/warehouse/receipts/r1/result', states: [
      ['success', 'Thành công', '**Web (chốt Impeccable Live 2026-12-02, PA1 "Tờ phiếu như hoá đơn" — receipt-view-web.js):** không có trang này — về tab Nhận hàng, phiếu vừa ghi đầu bảng nền xanh nhạt, toast "Đã ghi nhận phiếu … · tồn kho đã tăng" giữa phía trên, mở sẵn hộp 960 tờ phiếu chỉ đọc (đầu phiếu Số phiếu · Số chứng từ · Ngày nhập · Kho · Người nhận; bảng phân bổ như Rà soát; khối tổng); chân In phiếu | Xem tồn kho · Nhận tiếp. Đạt mốc: dải vàng + "Xem chương trình". K4ResultPage: ô icon xanh 56, "Ghi nhận hàng thành công" H2, câu xám; nhóm khoá–giá trị (Số phiếu mono, NCC, Số chứng từ, Người nhận, Ngày nhập, Số dòng hàng, Tổng giá gốc đậm, rồi mỗi SP "trước → sau đvt"); link "Xem phiếu PN-…"; "Xem tồn kho" | "Nhận tiếp". Web cột 720, nút canh phải.'],
      ['reached', 'Đạt mốc chương trình', 'Thêm dòng đậm "Chương trình đạt mốc". 🆕 Flutter chưa có lối sang chương trình: bản web (toast + chi tiết phiếu) phải có nút "Xem chương trình" → Chi tiết chương trình (đạt mốc → Ghi nhận chiết khấu).'],
    ],
  },
  {
    id: 'receipt-detail', group: 'receipt', code: 'SCR-011 · đã ghi', title: 'Phiếu nhận đã ghi', route: '/warehouse/receipts/r1', states: [
      ['loaded', 'Phiếu', '**Web (chốt Live 2026-12-02 PA1 — receipt-view-web.js webReceiptDetail):** cùng hộp 960 tờ phiếu như Kết quả, không toast, chân In phiếu | Đóng; tải / không thấy / lỗi giữa hộp. Hộp trên tab Nhận hàng; mở từ bảng phiếu, toast sau khi ghi, Chi tiết biến động (Nhận hàng), hộp Chi tiết tồn (Nhận hàng gần nhất), hồ sơ NCC Theme 3. "Phiếu nhận PN-…" + phụ đề "NCC · HĐ: … · ngày". Thẻ đầu phiếu (Số phiếu, NCC, Số chứng từ NCC, Kho nhập, Ngày nhập, Người nhận); dải 4 số; "Danh sách hàng nhận (3)": mỗi dòng một thẻ khoá–giá trị dài (SL mua, tặng, đơn giá, giảm bậc, thành tiền, chi phí / chiết khấu phân bổ, giá gốc đã lưu đậm, đơn giá gốc) + "Các lô (n):" mã · SL · giá gốc lô xanh. Thân web 1200.'],
      ['loading', 'Đang tải', 'Vòng xoay giữa, tiêu đề "Phiếu nhận hàng".'],
      ['not-found', 'Không tìm thấy', '"Không tìm thấy phiếu nhận hàng."'],
      ['error', 'Lỗi tải', '"Đã có lỗi xảy ra khi tải phiếu nhận."'],
    ],
  },
  // ================================================================ đợt 3 · Kiểm kê (vẽ đúng Flutter, web chưa thiết kế lại)
  {
    id: 'stocktakes', group: 'stocktake', code: 'SCR-042', title: 'Kiểm kê kho', route: '/warehouse/stocktakes', states: [
      ['loaded', 'Danh sách phiên', '**Web (chốt Impeccable Live 2026-12-02 lần 2, PA3 "Bảng chia nhóm có nút làm ngay", stocktake-web.js):** tab "Kiểm kê" của trang Kho, hiện thẳng danh sách. Hàng công cụ: ô tìm (mã phiên, phạm vi, người đếm) | "+ Tạo phiên kiểm kê"; bỏ nhóm nút lọc. Bảng chia nhóm "Cần làm" (Đang đếm, Đếm lại) / "Đã kết thúc"; cột Phiên · Phạm vi · Người đếm · Tiến độ / Kết quả (3/10 + thanh; "n mặt hàng lệch" vàng / Khớp sổ / "Dừng ở 4/10") · Mở lúc · Tình trạng · nút làm ngay (Tiếp tục đếm / Đếm lại / Xem kết quả / Xem). Chân "Phiên đã kết thúc giữ 12 tháng gần nhất". Web không có chip lọc: ca Lọc đang đếm vẽ ô tìm "Bảo", ca Lọc không ra vẽ tìm "KK-2610". Flutter: VPageScaffold "Kiểm kê kho" + ← (arrow_back); web kín cột 1120. Ô "Tìm phiên kiểm kê", chip Tất cả 5 · Đang đếm 1 · Đếm lại 1 · Đã xong 3. iPhone: VListRow mã phiên + "phạm vi · người đếm · Đã đếm 3/10 / 1 mặt hàng lệch / Khớp sổ / Đã hủy" + badge (Đang đếm xanh lam, Đếm lại vàng, Đã xong xanh, Đã hủy xám). Web: K7Table Phiên (mono) · Phạm vi · Người đếm · Đã đếm ("3/10" hoặc "1 lệch") · Mở lúc · Tình trạng. Thanh đáy "Tạo phiên kiểm kê" (iPhone full, web canh phải).'],
      ['filter-counting', 'Lọc đang đếm', 'Chip "Đang đếm" sáng → 1 phiên.'],
      ['filter-empty', 'Lọc không ra', '"Không tìm thấy phiên kiểm kê" + "Thử từ khóa hoặc bộ lọc khác." + "Xem tất cả".'],
      ['empty', 'Chưa có phiên', '"Chưa có phiên kiểm kê" + "Tạo phiên để đếm toàn kho hoặc một nhóm hàng." (không ô tìm / chip); thanh đáy vẫn có nút tạo.'],
      ['loading', 'Đang tải', 'Khung xương; không thanh đáy.'],
      ['error', 'Lỗi tải', '"Không tải được danh sách kiểm kê" + "Thử lại"; không thanh đáy.'],
    ],
  },
  {
    id: 'stocktake-create', group: 'stocktake', code: 'SCR-043', title: 'Tạo phiên kiểm kê', route: '/warehouse/stocktakes/new', states: [
      ['all', 'Toàn kho', '**Web (chốt Impeccable Live 2026-12-02, PA1 "Thẻ 720 + thanh bước" — stocktake-new-web.js):** trang toàn màn "‹ Kho · Kiểm kê" + "Tạo phiên kiểm kê" + thanh bước Tạo phiên · Đếm mù · Đếm lại · Ghi nhận; thẻ 720: Phạm vi 3 ô chọn (Toàn kho · Theo sản phẩm · Theo lô; chọn SP / lô = ô tìm thả xuống, không sheet; đã chọn = dòng có "Đổi"), Người đếm ô chọn từng thành viên, Lý do + gợi ý bấm nhanh (Kiểm kê định kỳ · Nghi lệch tồn · Hàng hết hạn / hư hỏng), câu ⓘ đếm mù; chân "Sẽ đếm n mặt hàng" / lý do chặn · Huỷ · Mở phiên kiểm kê (→ hộp xác nhận 480); trùng phạm vi = dải vàng trên thẻ + nút mờ; mở lỗi = chữ vàng ở chân. Xong quay về tab Kiểm kê. VPageScaffold "Tạo phiên kiểm kê" + ←. "Phạm vi" VChoiceList: Toàn kho (10 mặt hàng) · Sản phẩm · Lô; "Người đếm" VSelect; "Lý do kiểm kê" mặc định "Kiểm kê định kỳ"; banner info "Khi mở phiên" "10 mặt hàng sẽ được đếm. Hàng vẫn bán, nhận bình thường; …". Web: K7Split 5 | 7 — phải "Tóm tắt" (Phạm vi, Người đếm) + "Mặt hàng trong phạm vi" gạch đầu dòng (8 dòng đầu + "và n mặt hàng khác"). Thanh đáy "Mở phiên kiểm kê" (web canh phải kèm lý do chặn).'],
      ['product', 'Theo sản phẩm', 'Chọn "Sản phẩm": nút khung "Nobivac DHPPi · Đổi"; "2 mặt hàng".'],
      ['lot-unpicked', 'Lô chưa chọn', 'Chọn "Lô" chưa chọn lô: nút "Chọn phạm vi cụ thể"; không banner; thanh đáy "Chọn phạm vi cụ thể" + nút mờ.'],
      ['from-expired', 'Mở từ lô hết hạn', 'Từ Chi tiết tồn → "Điều chỉnh lô hết hạn" (Flutter: /warehouse/stocktakes/new?lotId=): phạm vi Lô chọn sẵn "Tylosin 20% · Lô TY2408", 1 mặt hàng; lý do giữ mặc định "Kiểm kê định kỳ" (Flutter không tự điền). Nhiều lô hết hạn → ?productId= (ca Theo sản phẩm).'],
      ['reason-empty', 'Thiếu lý do', 'Ô lý do trống đỏ "Nhập lý do kiểm kê"; nút mờ.'],
      ['conflict', 'Phạm vi đang có phiên', 'Banner vàng "Phạm vi đang có phiên khác" + "Mở phiên đang kiểm".'],
      ['submit-error', 'Mở phiên lỗi', 'Thanh đáy có banner vàng "Không mở được phiên".'],
      ['scope-sheet', 'Chọn phạm vi', 'Sheet "Chọn phạm vi": ô "Tìm kiếm" + VListRow tên SP + "mã · n mặt hàng".'],
      ['confirm', 'Mở phiên kiểm kê?', 'Sheet xác nhận: "Phiên sẽ đếm 10 mặt hàng. Hàng vẫn bán, nhận bình thường trong lúc kiểm." + "Quay lại" | "Mở phiên".'],
      ['loading', 'Đang tải', 'Khung xương.'],
      ['error', 'Lỗi tải', '"Không tải được dữ liệu kiểm kê".'],
    ],
  },
  {
    id: 'stocktake-count', group: 'stocktake', code: 'SCR-044', title: 'Đếm mù', route: '/warehouse/stocktakes/s1/count', states: [
      ['partial', 'Đang đếm 3/10', '**Web (chốt Impeccable Live 2026-12-02, PA1 "Bảng đếm liền" — stocktake-count-web.js):** bước 2 trang toàn màn "‹ Kho · Kiểm kê" ("Đếm mù · KK-…", thanh bước); một thẻ: tiến độ 3/10 + thanh | câu ⓘ đếm mù; nhóm nút viên Chưa đếm · Đã đếm · Tất cả + ô tìm / quét | "Enter sang dòng tiếp"; bảng # · Sản phẩm · Lô · Tình trạng lô · Đếm được (dòng đang gõ nền xanh); hàng cuối ô "Thêm hàng thực tế" thả xuống (không sheet); chân "Hủy phiên" đỏ trái · lý do chặn · Nộp kết quả đếm. Không hiện số sổ. Hết hiệu lực / người khác nộp / lỗi tải = thẻ giữa trang. Xong quay về tab Kiểm kê. VPageScaffold "Đếm mù" + phụ đề "KK-… · Toàn kho · người đếm". Câu "Số lượng theo sổ chỉ xuất hiện sau khi nộp lần đếm đầu.", thanh tiến độ + "Đã đếm 3/10 mặt hàng", ô "Tìm hoặc quét sản phẩm trong phạm vi", chip Chưa đếm 7 · Đã đếm 3 · Tất cả 10. iPhone: thẻ tên + "mã · Lô X · Bán được" + ô số 132 bên phải. Web: bảng tối đa 820 canh trái Sản phẩm · Lô · Tình trạng · Đếm được (ô 140). "Thêm hàng thực tế" (viền), "Hủy phiên" đỏ. Thanh đáy "Còn 7 mặt hàng chưa đếm" + "Nộp kết quả đếm" mờ.'],
      ['all-counted', 'Đếm xong', 'Chip "Chưa đếm 0" → "Đã đếm hết các mặt hàng."; nút nộp sáng.'],
      ['filter-done', 'Xem đã đếm', 'Chip "Đã đếm" — 3 dòng có số.'],
      ['no-result', 'Không tìm thấy', '"Không tìm thấy sản phẩm" + "Thử mã, tên hoặc bộ lọc khác."'],
      ['unexpected', 'Có hàng thực tế', 'Dòng "Bravecto…" badge xanh lam "Hàng thực tế".'],
      ['unexpected-sheet', 'Thêm hàng thực tế', 'Sheet "Thêm hàng thực tế": ô "Tìm hoặc quét sản phẩm" + danh sách tên · "mã · đvt".'],
      ['confirm', 'Nộp lần đếm đầu?', 'Sheet: "Sau khi nộp, số sổ và chênh lệch mới được hiển thị. Không sửa được lần đếm này." + "Quay lại" | "Nộp kết quả".'],
      ['cancel', 'Hủy phiên?', 'Sheet "Hủy phiên kiểm kê?": câu + ô "Lý do *" (gợi ý "Bắt buộc để lưu lịch sử quyết định.") + "Quay lại" | "Hủy phiên" đỏ (mờ khi chưa nhập).'],
      ['submit-error', 'Nộp lỗi', 'Banner vàng trong thanh đáy.'],
      ['lock-lost', 'Phiên hết hiệu lực', 'Không nút ←, không thanh đáy: banner vàng "Phiên không còn hiệu lực" + "Về kiểm kê".'],
      ['conflict', 'Người khác vừa nộp', '"Người khác vừa nộp phiên này" + "Tải lại".'],
      ['loading', 'Đang tải', 'Khung xương.'],
      ['error', 'Lỗi tải', '"Không tải được phiên kiểm kê".'],
    ],
  },
  {
    id: 'stocktake-recount', group: 'stocktake', code: 'SCR-045', title: 'Chênh lệch và đếm lại', route: '/warehouse/stocktakes/s1/recount', states: [
      ['default', 'Đếm lại', '**Web (chốt Impeccable Live 2026-12-02, PA1 "Nối tiếp bảng Đếm mù" — stocktake-recount-web.js):** bước 3 trang toàn màn kiểm kê ("Đếm lại · KK-…"); một thẻ: "2 mặt hàng lệch · 8 khớp sổ" | câu ⓘ; nhóm nút viên Cần đếm lại · Khớp · Tất cả (thay sheet Mặt hàng khớp); bảng Sản phẩm · Lô · Theo sổ · Đếm đầu · Chênh lệch · Đếm lại (ô + "Vẫn n") · Lý do (chip); chân "Hủy phiên" đỏ trái · lý do chặn · Ghi nhận điều chỉnh. Xong quay về tab Kiểm kê. VPageScaffold "Chênh lệch và đếm lại" + "KK-… · Đếm lại lần 1". Câu "Kết quả vòng trước được giữ nguyên trong lịch sử.", dải 2 số Mặt hàng lệch · Khớp. iPhone: thẻ "Tên · Lô" + "Theo sổ · Đếm đầu" + badge vàng "Thiếu 2 hộp"; ô đếm lại + "Vẫn 39 hộp"; "Lý do" VSegmentedControl Thất thoát · Hỏng · Hết hạn (dòng thiếu). Web: bảng Sản phẩm · Lô · Theo sổ · Đếm đầu · Chênh lệch · Lý do · Đếm lại. "Xem 8 mặt hàng khớp", "Hủy phiên". Thanh đáy "Còn 2 mặt hàng chưa đếm lại" + "Ghi nhận điều chỉnh".'],
      ['filled', 'Đã đếm lại', 'Nút ghi nhận sáng.'],
      ['matched-sheet', 'Mặt hàng khớp', 'Sheet "Mặt hàng khớp": VListRow + badge xanh "Khớp", "Đóng".'],
      ['confirm', 'Ghi nhận điều chỉnh?', 'Sheet: "Kết quả đếm lại được lưu, không sửa được. Dòng còn lệch được điều chỉnh vào tồn kho theo số đếm." + "Quay lại" | "Ghi nhận".'],
      ['submit-error', 'Ghi nhận lỗi', 'Banner vàng trong thanh đáy.'],
      ['lock-lost', 'Phiên hết hiệu lực', '"Phiên đã bị hủy hoặc đã mở khóa. Số đã đếm vẫn được lưu."'],
    ],
  },
  {
    id: 'stocktake-result', group: 'stocktake', code: 'SCR-047', title: 'Kết quả kiểm kê', route: '/warehouse/stocktakes/s1/result', states: [
      ['adjusted', 'Đã điều chỉnh', '**Web (chốt Impeccable Live 2026-12-02, PA1 "Biên bản kiểm kê" — stocktake-result-web.js):** không có trang này — về tab Kiểm kê (phiên sang nhóm Đã kết thúc), toast giữa phía trên, hộp 960 biên bản: đầu biên bản Phạm vi · Người đếm · Mở lúc · Ghi nhận · Lý do · Ghi nhận lúc; bảng Điều chỉnh vào tồn kho (Sổ · Đếm đầu · Đếm lại · Chênh lệch · Lý do · Giá trị); "8 mặt hàng khớp sổ" | tổng Giá trị điều chỉnh; chân In biên bản | Xem tồn kho · Đóng. Khớp sổ / Đã hủy: khung báo thay bảng. K4ResultPage xanh "Đã hoàn tất kiểm kê" / "Điều chỉnh chênh lệch đã được ghi vào tồn kho."; Phiên, Phạm vi, Đã điều chỉnh, Thiếu / thừa, Giá trị điều chỉnh, Người ghi nhận, Ghi nhận lúc + "Tồn kho đã đổi" từng dòng; "Về kiểm kê" | "Xem tồn kho".'],
      ['matched', 'Khớp sổ', '"Kết quả thực tế khớp số sổ. Không cần tạo điều chỉnh."'],
      ['cancelled', 'Đã hủy', 'Icon vàng "Đã hủy phiên"; Phiên, Phạm vi, Lý do, Thời điểm; chỉ "Về kiểm kê".'],
    ],
  },
  // ================================================================ đợt 4 · Giá vốn & Báo cáo (vẽ đúng Flutter, web chưa thiết kế lại — sau này nằm trong tab "Giá trị kho" / "Báo cáo" của trang Kho)
  {
    id: 'cost-overview', group: 'valuation', code: 'SCR-072', title: 'Giá vốn', route: '/warehouse/costing', states: [
      ['todo', 'Cần làm', '**Web (chốt Impeccable Live 2026-12-02 — valuation-web.js):** không trang Giá vốn riêng; mọi ca vẽ trong tab Giá trị kho: dải "Cần bạn xử lý" (Công bố giá vốn / Chốt kỳ … đang bị chặn / … cần tính lại / Ghi nhận chiết khấu) + thẻ "Giá vốn" (bảng gồm cả lần đã công bố, không chip lọc; "Cập nhật giữa kỳ" khi không có lần tính chờ; "Đổi" chính sách khi chưa công bố lần đầu) + thẻ Chương trình NCC. Ca Cần xử lý: PA1 "Việc chặn lên dải" — thẻ lớn liệt kê việc chặn kèm nút. VPageScaffold "Giá vốn" + phụ đề "Chính sách: Bình quân liên hoàn", ← "Quay về Kho"; web kín cột 1120. Đã công bố lần đầu → không nút "Đổi". Chip Cần làm 1 · Đã công bố 3. iPhone: K6TaskRow (VListRow) "Chốt kỳ 11/2026" + "8 sản phẩm · đã tính, chờ công bố" + badge xanh "Sẵn sàng công bố". Web: K7Table Lần tính · Kỳ (mono) · Phạm vi "Toàn bộ sản phẩm" · Chênh lệch sẽ ghi (−30.000 đ) · Tình trạng. Có lần tính chờ → thanh đáy chỉ "Chốt kỳ 11/2026".'],
      ['attention', 'Cần xử lý / tính lại', 'Hai việc: "Chốt kỳ 11/2026" badge vàng "Cần xử lý" ("2 việc cần xử lý", chênh lệch —) + "Cập nhật giá vốn 12/2026" "Cần tính lại" ("3 sản phẩm · dữ liệu đã đổi"). Không lần tính chờ → thanh đáy "Cập nhật giữa kỳ" | "Chốt kỳ 11/2026".'],
      ['done', 'Lọc Đã công bố', 'Chỉ iPhone: chip "Đã công bố" sáng — 3 dòng badge xanh, phụ đề "Công bố dd/mm/yyyy". Là bộ lọc danh sách, khác SCR-077 (kết quả ngay sau khi bấm Công bố). Web không có chip: bảng tab Giá trị kho đã gồm cả lần đã công bố (soát 2026-12-02: bỏ khung web trùng ca Cần làm).', { only: 'iphone' }],
      ['todo-empty', 'Hết việc', 'Chip "Cần làm 0": "Không còn việc cần làm" + "Chọn mục khác để xem thêm." + "Xem tất cả"; thanh đáy hai nút.'],
      ['first', 'Chưa có lần tính', '"Không có công việc giá vốn" + "Chưa có phạm vi cần cập nhật hoặc chốt kỳ." (không chip). Chưa khoá phương pháp → app bar có nút chữ "Đổi".'],
      ['method-sheet', 'Chọn phương pháp', 'Sheet "Chọn phương pháp giá vốn": VChoiceList Bình quân liên hoàn (chọn) / Bình quân cuối kỳ + câu giải thích viết hoa đầu; "Chỉ đổi được trước lần công bố giá vốn đầu tiên."; Quay lại | Lưu (mờ khi chưa đổi).'],
      ['loading', 'Đang tải', 'Ba khung xương dòng; không phụ đề, không thanh đáy.'],
      ['denied', 'Không có quyền', '"Bạn chưa có quyền xem giá vốn" + "Chỉ chủ cửa hàng xem và công bố giá vốn." + "Về Kho".'],
      ['error', 'Lỗi tải', '"Không tải được dữ liệu giá vốn" + "Thử lại".'],
    ],
  },
  {
    id: 'cost-run', group: 'valuation', code: 'SCR-074', title: 'Chốt kỳ / cập nhật giá vốn', route: '/warehouse/costing/runs/c1', states: [
      ['ready', 'Sẵn sàng công bố', '**Web (chốt Impeccable Live 2026-12-02, PA1 "Dải 4 số + bảng sản phẩm" — cost-run-web.js):** trang toàn màn "‹ Kho · Giá trị kho", xong quay về tab Giá trị kho. Đầu: tiêu đề + dòng "8 sản phẩm · Thời điểm chốt … · Bình quân liên hoàn" | badge tình trạng (bỏ cột Tóm tắt, khối Phương pháp). Dải 4 số: Giá trị tồn cuối · Giá vốn xuất | Ghi khi công bố · giá vốn xuất / giá trị tồn; thẻ bảng lọc Có điều chỉnh · Tất cả | nút chữ Xem chi tiết tính · Đối chiếu Bình quân cuối kỳ; bảng Giá vốn cũ · mới · Tồn cuối · Chênh lệch. Chân "Bỏ lần tính" đỏ · câu nhắc · Công bố giá vốn. Các ca khác: thẻ trong cùng khung (bị chặn = thẻ việc chặn + nút; dữ liệu đổi / đã thay = khung giữa). iPhone (Flutter): Tiêu đề "Chốt kỳ 11/2026" + "8 sản phẩm · Thời điểm chốt 30/11/2026 · 23:59", ← "Quay về Giá vốn". Hai thẻ số Giá trị tồn cuối · Giá vốn xuất (mono 18 w600); VSection "Thay đổi sẽ ghi khi công bố" (2 dòng ±); "Theo sản phẩm": iPhone 3 dòng có chênh lệch ("cũ → mới", số ± bên phải) + "Xem 8 sản phẩm", web bảng đủ 8 dòng (Giá vốn cũ · mới · Chênh lệch / badge "Không đổi"); "Xem chi tiết tính"; "Phương pháp" + "Xem đối chiếu theo Bình quân cuối kỳ". Web K7Split 7 | 5: cột phải "Tóm tắt" (Kỳ, Phạm vi, Thời điểm chốt, Phương pháp). Thanh đáy "Bỏ lần tính" (chữ đỏ) + "Công bố giá vốn".'],
      ['draft', 'Lần tính mới', '**Web (chốt Live 2026-12-02 PA1 "Thẻ khởi động giữa trang"):** thẻ 560 giữa trang: biểu tượng, "Tính giá vốn kỳ 11/2026" + câu; 3 ô Kỳ · Phạm vi · Thời điểm chốt; dòng ⓘ phương pháp; nút "Tính giá vốn" trong thẻ, không thanh chân. iPhone: Chưa có run: không phụ đề; VKeyValueGroup Kỳ 11/2026 · Phạm vi; khối "Phương pháp" (Flutter gắn cứng Bình quân liên hoàn). Thanh đáy "Tính giá vốn".'],
      ['calculating', 'Đang tính', 'Khung xương + "Có thể rời màn hình. Kết quả được lưu trong cùng lần tính."; không thanh đáy.'],
      ['blocked', 'Bị chặn', '**Web (chốt Live 2026-12-02 PA3 "Giữ khung ca Sẵn sàng"):** dải cảnh báo vàng trên cùng (tiêu đề + 2 việc chặn trên một hàng: "Có phiên kiểm kê chưa ghi nhận · Mở kiểm kê", "Sổ … không khớp · Liên hệ hỗ trợ"); dải 4 số và thẻ bảng mờ "—" / "Chưa có kết quả"; chân Bỏ lần tính · Còn 2 việc chặn · Tính lại. Đã gỡ chặn: dải xanh nhạt. iPhone: Banner vàng "Chưa công bố được" "Xử lý 2 việc dưới đây rồi tính lại." + hộp việc chặn: "Có phiên kiểm kê chưa ghi nhận" + "Mở kiểm kê" (web nút bên phải, iPhone dưới chữ); "Sổ số lượng và sổ giá trị không khớp (1 sản phẩm)" + "Liên hệ hỗ trợ; không tự sửa." (không nút). Thanh đáy "Bỏ lần tính" + "Tính lại".'],
      ['blocked-cleared', 'Đã gỡ chặn', 'Banner info "Đã xử lý hết việc chặn" "Tính lại để có kết quả mới."'],
      ['stale', 'Dữ liệu đã đổi', 'Banner vàng "Dữ liệu đầu vào đã thay đổi" + "Tạo lần tính kế tiếp"; khối Phương pháp; không thanh đáy.'],
      ['superseded', 'Đã được thay', 'Banner vàng "Lần tính đã được thay" + "Về giá vốn".'],
      ['publish-sheet', 'Công bố giá vốn?', '**Web (chốt Live 2026-12-02 PA2):** hộp 560 "Công bố giá vốn kỳ 11/2026?": câu; 2 ô số Giá vốn xuất · Giá trị tồn; "3 sản phẩm đổi giá vốn · 5 giữ nguyên" + danh sách (cũ → mới, chênh lệch); chân Quay lại | Công bố giá vốn. iPhone: Sheet: câu + Kỳ ghi nhận, Phạm vi, Phương pháp, 2 dòng điều chỉnh; Quay lại | Công bố giá vốn.'],
      ['compare-sheet', 'Đối chiếu', '**Web (chốt Live 2026-12-02 PA2):** hộp 720: câu ⓘ; bảng tổng (Giá trị tồn cuối · Giá vốn xuất × Liên hoàn "Đang dùng" · Cuối kỳ · Chênh lệch); "Đơn giá theo sản phẩm" 8 dòng; Đóng. iPhone: Sheet "Đối chiếu theo Bình quân cuối kỳ": "Chỉ để đối chiếu; không dùng để công bố." + Giá trị tồn cuối, Giá vốn xuất; "Đóng".'],
      ['products-sheet', 'Theo sản phẩm', 'Chỉ iPhone: sheet "Theo sản phẩm" 8 dòng + "Đóng". Web không có sheet này — bảng trang Chốt kỳ đã có lọc "Tất cả 8" (soát 2026-12-02: bỏ khung web lặp trang Sẵn sàng).', { only: 'iphone' }],
      ['detail-sheet', 'Chi tiết tính', '**Web (chốt Live 2026-12-02 PA2):** không hộp — thẻ bảng trang Chốt kỳ có nhóm nút viên Tóm tắt · Chi tiết tính; chọn Chi tiết tính thì bảng 10 cột (nhóm tiêu đề Đầu vào · Đầu ra · Đơn giá; số lượng + tiền xám dưới; dòng Tổng đậm) thay bảng sản phẩm, "Kiểm cân bằng: Khớp" + công thức ở chân thẻ. iPhone: mỗi sản phẩm một VKeyValueGroup có tiêu đề (9 dòng). Badge xanh "Kiểm cân bằng: Khớp" + công thức; "Đóng". Số lượng lẻ Flutter in dấu chấm (toStringAsFixed).'],
      ['publish-error', 'Công bố lỗi', 'VToast đỏ "Không thể kết nối đến máy chủ…" trên trang Sẵn sàng.'],
      ['denied', 'Không có quyền', '"Bạn chưa có quyền tính và công bố giá vốn".'],
      ['error', 'Lỗi tải', '"Không tải được lần tính giá vốn" + "Thử lại".'],
    ],
  },
  {
    id: 'cost-result', group: 'valuation', code: 'SCR-077', title: 'Kết quả công bố giá vốn', route: '/warehouse/costing/runs/c1/result', states: [
      ['published', 'Đã công bố', '**Web (chốt Impeccable Live 2026-12-02 PA1 — cost-result-web.js):** không có trang này — về tab Giá trị kho (dòng Chốt kỳ 11/2026 · Đã công bố lên đầu bảng Giá vốn), toast giữa phía trên, hộp 560: ✓ tiêu đề + câu; 2 ô số điều chỉnh; Kỳ ghi nhận · Phương pháp · Sản phẩm có giá vốn mới · Công bố lúc; chân Xem báo cáo lãi gộp | Xem báo cáo tồn · Đóng. Ca khác: nội dung trong hộp. iPhone: K4ResultPage xanh "Đã công bố giá vốn 11/2026" / "Phần chênh lệch đã được ghi…"; Kỳ ghi nhận, Phương pháp, Sản phẩm có giá vốn mới, 2 dòng điều chỉnh, Công bố lúc. Ba nút: web canh phải Về giá vốn · Xem báo cáo lãi gộp · Xem báo cáo tồn (chính); iPhone xếp dọc, nút chính trên. Web hộp 720.'],
      ['not-published', 'Chưa công bố', 'Icon vàng "Chưa công bố giá vốn" / "Không có điều chỉnh hoặc phiên bản giá vốn mới."; chỉ Kỳ ghi nhận; nút "Về giá vốn".'],
      ['loading', 'Đang tải', 'Khung xương.'],
      ['denied', 'Không có quyền', '"Bạn chưa có quyền xem kết quả công bố giá vốn".'],
      ['error', 'Lỗi tải', '"Không tải được kết quả công bố giá vốn".'],
    ],
  },
  {
    id: 'cost-versions', group: 'stock', code: 'SCR-003 · sheet', title: 'Lịch sử giá vốn', route: '/warehouse/stock/rc', states: [
      ['list', 'Có phiên bản', '**Web (chốt Impeccable Live 2026-12-02, PA1 "Bảng so sánh" — stock-detail-web.js webCostVersionsDialog):** hộp 640 đè lên hộp Chi tiết tồn; đầu tên SP · mã · "giá vốn chính thức theo gói"; bảng Ngày công bố · Lần tính (Chốt kỳ / Cập nhật giữa kỳ + kỳ, mã nhỏ) · Giá vốn / gói (dòng đang dùng nền xanh nhạt + "Đang dùng") · Thay đổi (+3.500 đ · +1,0%; lần cũ nhất "Lần đầu công bố") · ›; bấm dòng mở lần tính (🆕); câu ⓘ phương pháp; chân "Đóng" phải. Flutter: Sheet "Lịch sử giá vốn" mở từ nút ở thẻ Giá vốn (chỉ chủ): VListRow "342.000 đ/gói" + "Bình quân liên hoàn · Công bố 03/11/2026 · GV-2610-C" (3 dòng, gạch giữa) + "Đóng". iPhone đè trang chi tiết; web đè hộp chi tiết 900.'],
      ['empty', 'Chưa có', 'Nobivac (đang dùng giá tạm): câu "Chưa có giá vốn chính thức".'],
      ['loading', 'Đang tải', 'Ba khung xương dòng.'],
      ['error', 'Lỗi tải', '"Không tải được lịch sử giá vốn" + "Thử lại".'],
    ],
  },
  {
    id: 'stock-report', group: 'report', code: 'SCR-055', title: 'Báo cáo nhập – xuất – tồn', route: '/warehouse/reports/stock', states: [
      ['this-month', 'Tháng này', '**Web lần 2 (Live 2026-12-02 PA1 "Thẻ bảng có nhóm cột"):** dải số Kỳ · Sản phẩm có biến động · Tổng giá trị cuối kỳ (trừ nhân viên) · Số liệu đến thay dòng ngày; tiêu đề 2 tầng Số lượng | Giá trị; Nhập "+" xanh, Xuất "−" đỏ; Cuối kỳ kèm chênh so với đầu kỳ; dòng không biến động mờ (thêm cho web). **Web (chốt Impeccable Live 2026-12-02, PA1, report-web.js):** là tab "Báo cáo" của trang Kho — bấm tab hiện thẳng NXT tháng này. Hàng công cụ: nhóm nút viên Nhập – xuất – tồn | Lãi gộp | Nhập hàng theo NCC (nhân viên không có) + nút kỳ "Tháng 12/2026 ▾" + ô "Tìm sản phẩm"; dòng khoảng ngày · Số liệu đến; bảng Sản phẩm · Đầu kỳ · Nhập · Xuất · Cuối kỳ · Khả dụng · Giá trị cuối kỳ · › (mở thẻ kho); chân câu "Không cộng…" | Tổng giá trị cuối kỳ. Flutter: VPageScaffold "Báo cáo nhập – xuất – tồn" + ← "Quay về Kho"; web kín cột. Nút kỳ "📅 Tháng 12/2026 ▾" + "01/12 – 01/12/2026 · Số liệu đến 01/12/2026 · 09:41". Ô "Tìm sản phẩm". iPhone: VListRow tên + "Đầu 120 · Nhập 0 · Xuất 0", phải "120 hộp" mono w600 + ›. Web: bảng Sản phẩm (mã · ĐVT) · Đầu kỳ · Nhập · Xuất · Cuối kỳ (đậm) · Khả dụng (kỳ chứa hôm nay) · Giá trị cuối kỳ. "Tổng giá trị cuối kỳ 39.856.100đ" + "Không cộng các số lượng khác đơn vị thành một tổng giả."'],
      ['last-month', 'Tháng trước', '"Tháng 11/2026", "01/11 – 30/11/2026"; không cột Khả dụng. Đây là nơi "Xem báo cáo tồn" của SCR-077 mở tới.'],
      ['staff', 'Nhân viên', 'financialMasked: không cột Giá trị cuối kỳ, không dòng tổng.'],
      ['search-empty', 'Tìm không ra', 'Ô tìm giữ "Bravecto" + "Không có biến động trong kỳ" + "Xem tất cả".'],
      ['empty', 'Không biến động', 'Không ô tìm (K6TaskList total = 0): "Không có biến động trong kỳ" + "Xem tháng trước".'],
      ['period-sheet', 'Chọn kỳ', '**Web (chốt Live 2026-12-02 PA1):** thả xuống 320 dưới nút kỳ — Tháng này ✓ / Tháng trước kèm khoảng ngày (chọn là áp), Tùy chọn ›; Tùy chọn mở 2 ô ngày + Quay lại · Áp dụng trong thả xuống. iPhone: Sheet "Chọn kỳ": chip Tháng này (sáng) · Tháng trước · Tùy chọn; chỉ "Quay lại". Thân sheet không đệm 16 (khác các sheet khác) — Flutter đang vậy.'],
      ['period-custom', 'Tùy chọn', 'Chip "Tùy chọn": hai VDatePicker Từ ngày | Đến ngày; Quay lại | Áp dụng.'],
      ['period-error', 'Ngày sai', 'Từ 20/11 > Đến 10/11: ô Đến ngày đỏ + "Ngày bắt đầu phải trước ngày kết thúc".'],
      ['loading', 'Đang tải', 'Nút kỳ + dòng ngày (chưa có "Số liệu đến") + khung xương.'],
      ['error', 'Lỗi tải', '"Không tải được báo cáo nhập – xuất – tồn." + "Thử lại".'],
      ['denied', 'Không có quyền', '"Bạn chưa có quyền xem báo cáo tồn" (không thanh kỳ).'],
    ],
  },
  {
    id: 'stock-card', group: 'report', code: 'SCR-055 · thẻ kho', title: 'Thẻ kho', route: '/warehouse/reports/stock/nob?from=2026-11-01&to=2026-11-30', states: [
      ['lots', 'Theo lô', '**Web (chốt Impeccable Live 2026-12-02 PA1 — stock-card-web.js):** mở từ dòng bảng NXT (tab Báo cáo) và nút "Xem thẻ kho" của hộp Chi tiết tồn; trang toàn màn "‹ Kho · Báo cáo", "Thẻ kho · Nobivac DHPPi" + mã · đvt · khoảng ngày · Số liệu đến | nút kỳ; một thẻ: nhóm nút lô, dải 5 số (Nhập xanh, Xuất đỏ, Giá trị cuối kỳ), sổ Ngày · Chứng từ · Diễn giải (người làm) · Lô · Nhập · Xuất · Tồn, dòng đầu / cuối kỳ nền xám. Màu, giá trị trong dải, người làm thêm cho web. Bản cũ: "Thẻ kho" + "Nobivac DHPPi · SP-000184 · hộp", ←. Kỳ Tháng 11/2026. Chip Tất cả lô 120 · Lô DH2509 50 · Lô DH2507 70; dải 4 số Đầu kỳ 80 · Nhập 71 · Xuất 31 · Cuối kỳ 120 (bo 4); "Giá trị cuối kỳ 22.200.000đ". Web: bảng Ngày nghiệp vụ · Chứng từ · Diễn giải · Lô · Nhập · Xuất · Tồn, dòng đầu "Tồn đầu kỳ" / cuối "Tồn cuối kỳ" chữ đậm. iPhone: ô xám "Tồn đầu kỳ 80 hộp", dòng "Bán hàng DH-261103-0012" + "03/11/2026 · Lô DH2509 · Lê Quốc Bảo", phải "−6" / "Tồn 74".'],
      ['lot-filter', 'Lọc một lô', 'Chip "Lô DH2507": chỉ dòng nhận hàng +70; Đầu kỳ 0 → Cuối kỳ 70.'],
      ['no-lot', 'Không theo lô', 'Amox 500: câu "Sản phẩm không quản lý theo lô." thay chip; bảng không cột Lô.'],
      ['staff', 'Nhân viên', 'Không dòng "Giá trị cuối kỳ".'],
      ['empty', 'Không biến động', 'Đầu và chỉ số giữ, dưới là "Không có biến động trong kỳ" + "Xem tháng trước".'],
      ['loading', 'Đang tải', 'Không phụ đề; khung xương.'],
      ['error', 'Lỗi tải', '"Không tải được thẻ kho." + "Thử lại".'],
      ['denied', 'Không có quyền', '"Bạn chưa có quyền xem thẻ kho".'],
    ],
  },
  {
    id: 'movement', group: 'report', code: 'SCR-056', title: 'Chi tiết biến động', route: '/warehouse/movements/m1', states: [
      ['sale', 'Bán hàng', '**Web (chốt Impeccable Live 2026-12-02 PA1 — movement-web.js):** bấm dòng sổ Thẻ kho → hộp 640 trên trang Thẻ kho (dòng sáng): đầu Diễn giải + chứng từ + sản phẩm · lô | ×; khối Trước 63 → Sau 50 (−13 hộp đỏ giữa); Nguồn 3 mốc ngang; Ngày nghiệp vụ · Ngày ghi nhận · Người thực hiện · Tác động giá trị; Đóng | Mở phiếu gốc. Khối Trước → Sau, mốc ngang thêm cho web. iPhone: Tiêu đề "Bán hàng DH-261125-0047" + "Nobivac DHPPi · Lô DH2509". VKeyValueGroup "Số lượng" (Trước 63 hộp · Biến động −13 hộp · Sau 50 hộp · Lô), "Thời gian và người thực hiện", "Giá trị" (Tác động −2.392.000 đ). "Nguồn": thẻ 3 mốc (icon xám): chứng từ / "Giao dịch nguồn được hoàn tất" · "Đã ghi nhận kho" · "Tồn giảm 13 hộp". Web bó 960, K7Split 7 | 5 (Nguồn bên phải). Thanh đáy "Mở phiếu gốc".'],
      ['count', 'Kiểm kê (hết hạn)', 'COUNT_LOSS lý do EXPIRED: tiêu đề "Hết hạn KK-261201-02" + "Tylosin 20% · Lô TY2408"; −11 lọ, tồn lô 11 → 0; "Mở phiếu gốc" mở kết quả phiên kiểm kê. Thẻ kho chỉ có biến động số lượng (nhận, bán, huỷ / trả, kiểm kê, xuất huỷ); chiết khấu NCC và giá vốn không tạo dòng.'],
      ['receipt', 'Nhận hàng', '"Nhận hàng PN-261128-02" · Lô DH2507 · "+70 hộp" · "Tồn tăng 70 hộp" · Tác động +13.160.000 đ.'],
      ['staff', 'Nhân viên / không lô', 'Amox 500 (không theo lô): không dòng Lô; không nhóm "Giá trị".'],
      ['loading', 'Đang tải', 'Tiêu đề "Chi tiết biến động"; khung xương; không thanh đáy.'],
      ['error', 'Lỗi tải', '"Không tải được chi tiết biến động." + "Thử lại".'],
      ['denied', 'Không có quyền', '"Bạn chưa có quyền xem chi tiết biến động".'],
    ],
  },
  // ================================================================ đợt 5 · Nhà cung cấp & lãi gộp (vẽ đúng Flutter, web chưa thiết kế lại)
  {
    id: 'programs', group: 'valuation', code: 'P1', title: 'Chương trình NCC', route: '/warehouse/supplier-programs', states: [
      ['active', 'Đang chạy', '"Xem tất cả" ở thẻ Chương trình của tab Giá trị kho mở trang này. **Web (chốt Impeccable Live 2026-12-02, PA1 "Một thẻ bảng" — programs-web.js):** trang toàn màn "‹ Kho · Giá trị kho", tiêu đề "Chương trình nhà cung cấp" + dòng phụ | "+ Tạo chương trình". Một thẻ: ô tìm · NCC ▾ · Sản phẩm ▾ (thả xuống, không sheet); nhóm nút viên Tất cả · Đang chạy · Đạt mốc · Đã ghi nhận · Kết thúc (mặc định Tất cả); bảng Chương trình (NCC) · Loại · Ưu đãi / tiến độ · Thời gian · Trạng thái · nút làm ngay (Đạt mốc → Ghi nhận; còn lại Xem). Cột Thời gian và nút làm ngay thêm cho web. iPhone: VPageScaffold "Chương trình NCC" + ← "Quay về Kho"; web kín cột, nút "+ Tạo chương trình" trên app bar; iPhone thanh đáy "Tạo chương trình". Ô "Tìm tên chương trình" (web cùng hàng với 2 chip), chip "NCC: Tất cả ▾" · "Sản phẩm: Tất cả ▾", chip trạng thái Đang chạy 3 · Đạt mốc 1 · Đã ghi nhận 1 · Kết thúc 1. iPhone: VListRow tên + "NCC · loại" + dòng dưới (tóm tắt hoặc thanh tiến độ 6 + "140 / 200 gói") + badge xanh lam. Web: bảng Tên · Nhà cung cấp · Loại · Ưu đãi · Trạng thái.'],
      ['reached', 'Đạt mốc', 'Chip "Đạt mốc": "Chiết khấu đạt mốc · An Việt 2026" badge vàng, tiến độ 312 / 300 hộp (thanh đầy).'],
      ['supplier-filter', 'Lọc theo NCC', 'Chip "NCC: Công ty CP Dược thú y Phương Nam ▾" sáng; đếm theo NCC: Đang chạy 1 · Đã ghi nhận 1.'],
      ['filter-empty', 'Lọc không ra', 'NCC Vemedim: "Không có chương trình phù hợp" + "Thử bộ lọc khác." + "Xóa bộ lọc".'],
      ['empty', 'Chưa có', '"Chưa có chương trình nhà cung cấp" + "Tạo chương trình" (không ô tìm / chip).'],
      ['supplier-sheet', 'Chọn NCC', 'Sheet "Nhà cung cấp": ô "Tìm kiếm", "Tất cả" + 5 NCC dạng chọn (dòng đang chọn nền xanh nhạt + ✓).'],
      ['product-sheet', 'Chọn sản phẩm', 'Sheet "Sản phẩm": tên + "mã · đvt"; "Tất cả" đang chọn.'],
      ['loading', 'Đang tải', 'Khung xương; không nút tạo.'],
      ['error', 'Lỗi tải', '"Không tải được danh sách" + "Thử lại".'],
    ],
  },
  {
    id: 'program-form', group: 'valuation', code: 'P2', title: 'Tạo / sửa chương trình', route: '/warehouse/supplier-programs/new', states: [
      ['new', 'Tạo mới', '**Web (chốt Impeccable Live 2026-12-02, PA1 "Thẻ 720 chia khối" — program-form-web.js):** trang toàn màn "‹ Kho · Giá trị kho", 4 khối đánh số: 1 NCC + Loại ưu đãi (3 ô ngang có ví dụ) · 2 Tên + Sản phẩm (ô tìm thả xuống, dòng chọn có ×) · 3 Tham số (bảng bậc Bậc · Mua từ · Giảm) · 4 Ngày bắt đầu + Ghi chú; thanh đáy dính Hủy | lý do · Lưu chương trình. Sửa: khối 1 chỉ đọc; Đã khoá: banner + tóm tắt chỉ đọc + thẻ Kết thúc; Kết thúc? là hộp 480. Ví dụ ô loại, thả xuống, bảng bậc, dòng lý do thêm cho web. iPhone: "Tạo chương trình" + ← (không nhãn); thân bó 720. Nhà cung cấp * (VSelect), Loại ưu đãi * (VChoiceList 3 loại, mặc định Giảm giá theo bậc), Tên *, Sản phẩm * ("+ Chọn sản phẩm"), VSection "Tham số": "Từ [ ] giảm [ %]" + "+ Thêm bậc", Ngày bắt đầu 01/12/2026, Ghi chú. Thanh đáy Huỷ | Lưu.'],
      ['from-compare', 'Mở từ So sánh NCC', 'Từ So sánh NCC → "+ Thêm ưu đãi" ở dòng Vemedim (Flutter: /warehouse/supplier-programs/new?supplierId=&productId=): NCC Vemedim và sản phẩm Nobivac DHPPi chọn sẵn; loại mặc định Giảm theo bậc, tên trống.'],
      ['tier', 'Giảm theo bậc', 'Minh Dũng, Amox 500 (dòng + ×), bậc 100 hộp → 3%, 300 hộp → 5% (mỗi bậc có ×).'],
      ['bxgy', 'Mua X tặng Y', '"Mua [12] tặng [1 hộp]" — một sản phẩm.'],
      ['rebate', 'Chiết khấu đạt mốc', '"Mốc [500 hộp] Chiết khấu [2,5 %]" + "Số lượng vượt mốc vẫn tính vào căn cứ chiết khấu."'],
      ['errors', 'Thiếu / sai', 'Bấm Lưu khi trống: lỗi đỏ dưới NCC, Tên, Sản phẩm; bậc 2 (100 < 300) "Số lượng bậc sau phải lớn hơn bậc trước".'],
      ['overlap', 'NCC đang có chương trình', 'Chọn An Việt: banner vàng "NCC này đang có chương trình "Chiết khấu đạt mốc · An Việt 2026"." + "Xem chương trình"; "Lưu" mờ.'],
      ['mixed-uom', 'Khác đơn vị', 'Loại 3 chọn Nobivac (hộp) + Frontline (tuýp): "Các sản phẩm phải cùng đơn vị tính cơ sở (hộp)"; ô mốc không hậu tố đơn vị.'],
      ['product-sheet', 'Chọn sản phẩm', 'Sheet "Chọn sản phẩm": ô "Tìm sản phẩm", dòng chọn + ô tick, "Xong".'],
      ['edit', 'Sửa', '"Sửa chương trình": NCC và Loại ưu đãi thành VKeyValueGroup chỉ đọc; còn lại sửa được.'],
      ['locked', 'Đã khoá', 'Có phiếu nhận gắn: banner info "Chương trình đã có phiếu nhận gắn nên không sửa được tham số." + "Kết thúc chương trình" (khung đỏ); không thanh đáy.'],
      ['end-sheet', 'Kết thúc?', 'Sheet "Kết thúc chương trình "…"?" + "Phiếu nhận sau sẽ không áp ưu đãi này nữa. Không mở lại được." + Huỷ | Kết thúc (đỏ).'],
      ['loading', 'Đang tải', 'Khung xương.'],
      ['error', 'Lỗi tải', '"Không tải được chương trình".'],
    ],
  },
  {
    id: 'program-detail', group: 'valuation', code: 'P3', title: 'Chi tiết chương trình', route: '/warehouse/supplier-programs/rcv-rebate', states: [
      ['active-rebate', 'Đạt mốc · đang chạy', '**Web (chốt Impeccable Live 2026-12-02, PA1 "Hai cột" — program-detail-web.js):** trang toàn màn "‹ Kho · Chương trình nhà cung cấp"; tên + badge, dòng phụ NCC · Loại · từ ngày | nút ở đầu trang (Kết thúc chương trình đỏ viền; Sửa / Ghi nhận chiết khấu). Trái: Tiến độ (số lớn, thanh, bảng phiếu nhập có dòng tổng Căn cứ chiết khấu) · Giá vốn dự kiến (Mua thêm | Đơn giá cạnh nhau) / Chiết khấu đã ghi nhận / Bậc giảm giá (bảng) / Ưu đãi. Phải 360: Thông tin · Sản phẩm áp dụng. Kết thúc? = hộp 520. Nút đầu trang + bảng phiếu thêm cho web. iPhone: Tiêu đề = tên chương trình; thân bó 720. Đầu: tên H4 + badge. "Thông tin" (Nhà cung cấp có ›, Loại, Bắt đầu, Ưu đãi), "Sản phẩm áp dụng (1)" (VListRow ›), "Tiến độ" (thanh 8 + "140 / 200 gói"; Căn cứ chiết khấu + từng phiếu ngày · sl · tiền). "Giá vốn dự kiến" + badge "Dự kiến, chưa ghi sổ": Mua thêm 60 gói, Đơn giá 342.000 đ/gói ("Gồm VAT"), ✓ xanh "Đạt mốc 200 gói sau lần mua này", Chiết khấu ước tính · Bình quân hiện tại · dự kiến. Có phiếu → không "Sửa": thanh đáy chỉ "Kết thúc chương trình".'],
      ['projected-short', 'Dự kiến chưa đạt', 'Mua thêm 40: "Còn thiếu 20 gói để đạt mốc"; không dòng chiết khấu ước tính.'],
      ['reached', 'Đạt mốc', 'An Việt 312 / 300 hộp: banner vàng "Đã đạt mốc, chờ ghi nhận chiết khấu"; không khối dự kiến. Thanh đáy "Kết thúc chương trình" | "Ghi nhận chiết khấu" (iPhone xếp dọc, nút chính trên).'],
      ['tier', 'Giảm theo bậc', '"Bậc giảm giá": Từ 100 hộp 3% · Từ 300 hộp 5%; Ghi chú; chưa có phiếu → thanh đáy "Kết thúc chương trình" | "Sửa".'],
      ['bxgy', 'Mua X tặng Y', 'Đã có phiếu: chỉ "Kết thúc chương trình".'],
      ['recorded', 'Đã ghi nhận', 'Khối "Chiết khấu đã ghi nhận" (Chứng từ, Số tiền, Giảm giá trị tồn, Giảm giá vốn hàng đã bán, Ghi nhận lúc); không thanh đáy.'],
      ['ended', 'Kết thúc', 'Thêm dòng "Kết thúc 31/08/2026"; không thanh đáy.'],
      ['end-sheet', 'Kết thúc?', 'Sheet xác nhận trên chi tiết "Giảm theo bậc Amox".'],
      ['end-error', 'Kết thúc lỗi', 'Banner đỏ đầu trang "Không kết thúc được chương trình. Thử lại."'],
      ['loading', 'Đang tải', 'Tiêu đề "Chi tiết chương trình"; khung xương.'],
      ['not-found', 'Không tìm thấy', '"Không tìm thấy chương trình" + "Về danh sách".'],
      ['error', 'Lỗi tải', '"Không tải được chương trình" + "Thử lại".'],
    ],
  },
  {
    id: 'rebate', group: 'valuation', code: 'P4', title: 'Ghi nhận chiết khấu', route: '/warehouse/supplier-programs/av-rebate/rebate', states: [
      ['default', 'Đề xuất', '**Web (chốt Impeccable Live 2026-12-02, PA2 "Một cột 960 có dải số" — rebate-web.js):** trang toàn màn "‹ Kho · Chương trình nhà cung cấp" + dòng phụ chương trình · NCC; dải 4 số Đã mua · Tổng tiền mua · Mức · Đề xuất (xanh); thẻ Chứng từ một hàng 3 ô (Số chứng từ | Ngày | Số tiền + "✓ Bằng đề xuất" / "Khác đề xuất …"), khác thì thêm Lý do *; bảng Phân bổ có dòng Tổng; ghi chú; đáy Hủy · "Ghi nhận <số tiền>"; Xác nhận = hộp 520; lỗi ghi = banner trên thanh đáy; không quyền / chưa đạt / đã ghi nhận = khung giữa. Dòng bằng đề xuất, số trên nút, dòng Tổng thêm cho web. iPhone: Thân bó 720. "Căn cứ": NCC, Đã mua 312 / 300 hộp, Tổng tiền mua, Mức 3%, Đề xuất. Số chứng từ * (gợi ý "VD: CK-2026-11"), Ngày chứng từ *, Số tiền ghi nhận * (đ). "Phân bổ (xem trước)": web bảng Sản phẩm · Tồn / mua · Chiết khấu · Giảm giá trị tồn · Giảm giá vốn · Bình quân (cũ → mới); iPhone thẻ mỗi sản phẩm. Dòng "Tổng  tồn … · giá vốn …" canh phải; banner info cuối. Thanh đáy Huỷ | Ghi nhận.'],
      ['amount-changed', 'Khác đề xuất', 'Số tiền 1.400.000 ≠ đề xuất → hiện ô "Lý do khác đề xuất *".'],
      ['errors', 'Thiếu chứng từ', '"Nhập số chứng từ" đỏ.'],
      ['confirm-sheet', 'Xác nhận', 'Sheet "Ghi nhận chiết khấu 1.547.700 đ?" + "Giá trị tồn và bình quân của 2 sản phẩm sẽ giảm. Không hoàn tác được." + Huỷ | Ghi nhận.'],
      ['submit-error', 'Ghi nhận lỗi', 'Banner đỏ "Không ghi nhận được chiết khấu. Thử lại." trong thanh đáy, trên hai nút.'],
      ['not-owner', 'Không phải chủ', 'Banner info "Chỉ chủ cửa hàng ghi nhận được chiết khấu." + "Về chương trình"; không thanh đáy.'],
      ['not-reached', 'Chưa đạt mốc', '"Chương trình chưa đạt mốc hoặc đã ghi nhận."'],
      ['stale', 'Đã ghi nhận nơi khác', 'Banner vàng "Chương trình đã được ghi nhận chiết khấu" + "Xem chương trình".'],
      ['loading', 'Đang tải', 'Khung xương.'],
      ['error', 'Lỗi tải', '"Không tải được chương trình".'],
    ],
  },
  {
    id: 'rebate-result', group: 'valuation', code: 'P4 · kết quả', title: 'Kết quả ghi nhận chiết khấu', route: '/warehouse/supplier-programs/av-rebate/rebate/result', states: [
      ['done', 'Đã ghi nhận', '**Web (chốt Impeccable Live 2026-12-02 PA1 — rebate-result-web.js):** không có trang này — về Chi tiết chương trình (Đã ghi nhận) + toast + hộp 600: ✓ tiêu đề + câu; 2 ô số; bảng Tồn kho đã đổi (cũ · mới · Giảm — cột Giảm thêm cho web); Chứng từ; Về Kho | Đóng. Tải / lỗi trong hộp. iPhone: K4ResultPage "Kết quả": icon xanh "Đã ghi nhận chiết khấu" / "1.547.700 đ từ … cho chương trình "…"."; Giảm giá trị tồn, Giảm giá vốn hàng đã bán, Chứng từ, "Tồn kho đã đổi" bình quân cũ → mới từng sản phẩm. Về Kho | Xem chương trình.'],
      ['stock-changed', 'Tồn đã đổi', 'Thêm câu nhỏ giữa "Tồn đã đổi từ lúc xem trước, số đã tính lại theo tồn hiện tại."'],
      ['loading', 'Đang tải', '"Kết quả" không nút ←; khung xương.'],
      ['error', 'Lỗi tải', '"Không tải được kết quả chiết khấu".'],
    ],
  },
  {
    id: 'supplier-compare', group: 'stock', code: 'P5', title: 'So sánh nhà cung cấp', route: '/warehouse/stock/nob/suppliers', states: [
      ['default', 'So sánh', '**Web (chốt Impeccable Live 2026-12-02, PA1 — stock-detail-web.js webSupplierCompare):** không trang riêng — hộp Chi tiết tồn 900 đổi nội dung: "‹ Chi tiết tồn" + "So sánh nhà cung cấp" + "Nobivac DHPPi · SP-000184 · giá theo hộp"; thẻ bảng Nhà cung cấp (+ Rẻ nhất) · Giá gốc gần nhất (+ ngày) · Bình quân giá gốc (+ "+0,9% so với rẻ nhất" / "Thấp nhất") · Đã nhập (40 + 2 hộp · 1 lần nhập · có tặng) · Ưu đãi; dòng Mua lẻ nền xám; câu ⓘ cách tính rẻ nhất; chân Đóng. Flutter: "So sánh nhà cung cấp" + "Nobivac DHPPi"; luôn fullWidth (cả iPhone). Web đệm 24, bảng cột cố định 145 · 145 · 125 · 85 · 125 · 295: Nhà cung cấp (Vemedim + badge "Rẻ nhất"), Giá gốc gần nhất "184.000 đ/hộp (20/10)", Bình quân giá gốc, Số lần nhập, SL mua / tặng, Ưu đãi (An Việt: dòng chương trình + tiến độ + badge; Minh Dũng: "Đang có chương trình khác: …" + "Xem chương trình"; Vemedim: "Ưu đãi: Không có" + "+ Thêm ưu đãi"; Mua lẻ: —). iPhone: mỗi NCC một thẻ.'],
      ['empty', 'Chưa nhập', '"Chưa nhập sản phẩm này từ nhà cung cấp nào."'],
      ['loading', 'Đang tải', 'InventoryLoading mặc định (heading + 2 thẻ) giữa màn.'],
      ['error', 'Lỗi tải', '"Không tải được so sánh" + "Thử lại".'],
    ],
  },
  {
    id: 'gross-profit', group: 'report', code: 'SCR-055 · lãi gộp', title: 'Lãi gộp', route: '/warehouse/reports/gross-profit?from=2026-11-01&to=2026-11-30', states: [
      ['product', 'Theo sản phẩm', '**Web (chốt Impeccable Live 2026-12-02 PA2 "Từ doanh thu đến lãi" — profit-web.js):** trong tab Báo cáo (nút Lãi gộp sáng, không trang riêng); số lớn Lãi sau hao hụt + câu doanh thu thuần · tỷ lệ | Theo sản phẩm / Theo đơn; thanh chia đoạn Giá vốn · Hao hụt · Lãi sau hao hụt + chú thích; bảng 5 cột (Sản phẩm · Doanh thu thuần · Giá vốn sau ĐC · Lãi gộp · Tỷ lệ ›), bấm dòng mở hộp 520 đủ 9 dòng; Chọn kỳ = thả xuống. Đưa vào tab, tỷ lệ tổng, thanh chia đoạn thêm cho web. Bản cũ: nút "Lãi gộp" trong nhóm chọn báo cáo của tab Báo cáo. "Lãi gộp" + ← "Quay về Kho"; web kín cột. Nút kỳ "Tháng 11/2026 ▾" (web: VSegmentedControl 320 cùng hàng; iPhone: dưới dòng ngày). Thẻ tổng: Doanh thu thuần, Giá vốn, **Lãi gộp**, Hao hụt / huỷ, **Lãi sau hao hụt**. Web bảng Sản phẩm · Doanh thu thuần · Giá vốn lúc bán · Điều chỉnh · Chiết khấu NCC (Amox −120.000 đ) · Giá vốn sau điều chỉnh · Lãi gộp (đậm) · Tỷ lệ. iPhone VListRow hai dòng "DT … · GV …" / "Lãi … · 30,1%".'],
      ['order', 'Theo đơn', 'Thẻ tổng 3 dòng; bảng Đơn (mono, đơn Nobivac có badge vàng "Giá tạm") · Ngày · Doanh thu · Giá vốn lúc bán · Lãi gộp · Tỷ lệ; "Điều chỉnh giá vốn không chia xuống từng đơn."'],
      ['product-sheet', 'Chi tiết sản phẩm', '**Web (Live 2026-12-03 PA1 "Phép tính có dấu"):** hộp 520, nhóm Doanh thu (Doanh thu − Giảm trừ = Doanh thu thuần) và Giá vốn (Giá vốn lúc bán + Điều chỉnh − Chiết khấu NCC = Giá vốn sau điều chỉnh), dải xanh Lãi gộp + Tỷ lệ; "Đóng". iPhone: sheet tên SP: 9 dòng số (Lãi gộp đậm) + "Đóng". Thân sheet không đệm — Flutter đang vậy.'],
      ['period-sheet', 'Chọn kỳ', '**Web (chốt Live 2026-12-02 PA1):** thả xuống 320 dưới nút kỳ — Tháng này ✓ / Tháng trước kèm khoảng ngày (chọn là áp), Tùy chọn ›; Tùy chọn mở 2 ô ngày + Quay lại · Áp dụng trong thả xuống. iPhone: Sheet "Chọn kỳ" dùng chung (report.js).'],
      ['empty', 'Không có đơn', '"Chưa có đơn bán trong kỳ" + "Đổi khoảng ngày để xem dữ liệu khác."'],
      ['loading', 'Đang tải', 'Khung xương 3 dòng.'],
      ['error', 'Lỗi tải', '"Không tải được báo cáo lãi gộp."'],
      ['denied', 'Không có quyền', '"Bạn chưa có quyền xem lãi gộp" / "Chỉ chủ cửa hàng xem báo cáo lãi gộp."'],
    ],
  },
  {
    id: 'supplier-purchase', group: 'report', code: 'SCR-055 · nhập NCC', title: 'Nhập hàng theo NCC', route: '/warehouse/reports/supplier-purchases?from=2026-11-01&to=2026-11-30', states: [
      ['list', 'Theo NCC', '**Web (chốt Impeccable Live 2026-12-03 PA2 "Mở tại chỗ" — supplier-purchase-web.js):** trong tab Báo cáo (nút Nhập hàng theo NCC sáng, không trang riêng); số lớn Tổng giá gốc + Tiền mua · +Chi phí thu mua · −Chiết khấu thương mại; bảng NCC (tên + n phiếu · n sản phẩm) · thanh Tỷ trọng giá gốc · Chi phí − chiết khấu · Giá gốc · Chiết khấu đạt mốc (xanh); bấm dòng mở bảng sản phẩm ngay dưới. Bản cũ — **Web:** nút "Nhập hàng theo NCC" trong nhóm chọn báo cáo của tab Báo cáo. "Nhập hàng theo NCC"; kỳ Tháng 11/2026; "Tổng giá gốc …". Web bảng Nhà cung cấp · Số phiếu · Tiền mua · Chi phí thu mua · Chiết khấu thương mại · Giá gốc (đậm) · Chiết khấu đạt mốc (Phương Nam 176.700đ). iPhone VListRow "Giá gốc …" + "n phiếu".'],
      ['supplier-sheet', 'Chi tiết NCC', '**Web (Live 2026-12-03 PA2):** không sheet — dòng Minh Dũng mở, bảng Sản phẩm · SL mua · SL tặng · Tiền mua · Giá gốc · Đơn giá gốc ngay dưới dòng. Sheet tên NCC: web bảng Sản phẩm · SL mua · SL tặng · Tiền mua · Giá gốc · Đơn giá gốc ("189.383,71 đ/hộp"); iPhone VListRow + dòng "Đơn giá gốc …". "Đóng". Thân sheet không đệm.'],
      ['empty', 'Chưa nhập', '"Chưa nhập hàng trong kỳ".'],
      ['loading', 'Đang tải', 'Khung xương.'],
      ['error', 'Lỗi tải', '"Không tải được báo cáo nhập hàng theo NCC."'],
      ['denied', 'Không có quyền', '"Bạn chưa có quyền xem báo cáo nhập hàng".'],
    ],
  },
];

// Sắp theo thứ tự nhóm: cột trái, nút ‹ › và ảnh chụp đi cùng một thứ tự.
SCREENS.sort((a, b) => GROUPS.findIndex((g) => g.id === a.group) - GROUPS.findIndex((g) => g.id === b.group));

/** Ca chỉ có trên iPhone (web đã gộp vào tab Kho). */
export const iphoneOnly = (screenId, stateId) => {
  const s = SCREENS.find((x) => x.id === screenId);
  if (!s) return false;
  if (s.only === 'iphone') return true;
  const st = s.states.find(([id]) => id === stateId);
  return !!(st && st[3] && st[3].only === 'iphone');
};

export const CASES = Object.fromEntries(SCREENS.map((s) => [s.id, s.states.map(([id]) => id)]));
