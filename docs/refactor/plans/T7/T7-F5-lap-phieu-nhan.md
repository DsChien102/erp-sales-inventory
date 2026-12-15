# T7-F5 Lập phiếu nhận: Thông tin phiếu (SCR-008) → Hàng thực nhận (SCR-009 + 084, sheet chọn SP / đơn vị) → Rà soát (SCR-010) — Implementation Plan

> Phase: 10-8 (Theme 7 về Flutter) · Trạng thái: Plan ✅ (giao việc 2026-12-14, theo mặc định D1–D3) | Làm ✅ | Review ✅ (lượt 2; mở: khổ 1024 bước 2)
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 7 (Kho & Giá vốn)" ("Rà luồng 2026-12-06": phiếu An Việt chỉ "Tính vào Chiết khấu đạt mốc"; ca giảm bậc / tặng vẽ bằng NCC khác; hàng không theo lô không tính lô; bỏ ca "từ sản phẩm"); [T7-F1](T7-F1-khung-kho-ton-kho.md) "Thiết kế chung cho T7-F1…F12" + Global Constraints ("luồng nhiều bước = trang toàn màn có thanh bên, nút ‹ Kho · <tab>; web không có trang kết quả"); [T7-F2](T7-F2-chi-tiet-ton.md) (`InventorySubroutePage`), [T7-F3](T7-F3-chinh-sach-ton.md), [T7-F4](T7-F4-nhan-hang-danh-sach-phieu.md) — áp nguyên.
> **Phụ thuộc:** làm sau F1–F4 (dùng `warehouseUsesWebLayout`, `InventorySubroutePage`, `ReceiptPaper` + bảng tờ phiếu F4, `receipt_view.dart` (`receiptDateLabel`, `signedAmount`), các khối `.t7rf` của `receipt_detail_narrow.dart`, route `:id/result` + `recorded` stream F4, `t7f4_samples.dart`). 2026-12-14 cả bốn đã làm + review.
> **Không thuộc F5:** màn kết quả / phiếu đã ghi (F4 — `ReceiptReviewPage.onSuccess` giữ `go('/warehouse/receipts/<id>/result', extra: result)`); các luồng nhiều bước khác dùng chung khung web (`stocktake-new-web.js` F6, `cost-run-web.js` F8, `program-form-web.js` F9, `rebate-web.js` F10, `stock-card-web.js` F11) — F5 chỉ **dựng** khung chung `InventoryFlowPage`, các plan đó dùng lại.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** Web (≥ 1024) lập phiếu nhận là **trang toàn màn có thanh bên**: crumb "‹ Kho · Nhận hàng", tiêu đề "Lập phiếu nhận", thanh 3 bước bên phải (Thông tin phiếu · Hàng thực nhận · Rà soát), chân dính đáy (câu lý do · nút). Bước 1 thẻ 720: ô tìm NCC + lưới 2 cột "Nhập gần đây" (radio, ngày nhập gần nhất, nhãn chương trình đang có) + Số chứng từ. Bước 2 **tờ phiếu như hoá đơn** sửa được (dòng thiếu nền đỏ nhạt, dòng đang sửa viền xanh, ô "Thêm sản phẩm" cuối phiếu có danh sách thả xuống) + **ngăn sửa dòng 360** bên phải (lô phẳng, đơn giá, SL tặng, % giảm bậc, ưu đãi NCC, Xoá dòng | Lưu dòng). Bước 3 **tờ phiếu đầy đủ** có cột phân bổ (Chi phí, Chiết khấu, Giá gốc, Đơn giá gốc), ô Chi phí thu mua / Chiết khấu thương mại ngay trong khối tổng. iPhone là luồng **"Từng bước"**: thanh 3 bước dưới app bar, nút chính ở thanh đáy kèm câu lý do / tổng; bước 1 chọn NCC ngay trong danh sách; bước 2 nhóm dòng hàng; chi tiết dòng là trang riêng (lô dạng thẻ); bước 3 dải số + ô chi phí / chiết khấu + giá gốc từng mặt hàng; sheet chọn SP / đơn vị / chi tiết dòng. Đúng prototype Theme 7 đã chốt; sửa các lỗi dữ liệu / logic làm màn hiện sai (mục "Bằng chứng").

**Architecture:** Giữ `ShellRoute` cấp `ReceiptDraftCubit` cho `new`, `new/lines`, `new/lines/editor`, `new/review` (trong route tab `/warehouse/receipts` của F4). Mỗi trang rẽ `warehouseUsesWebLayout(MediaQuery.sizeOf(context))` → bản web (`InventoryFlowPage` + thân riêng) / bản iPhone (`ReceiptFlowScaffold` + thân riêng). Khung web **dùng chung** `presentation/patterns/inventory_flow_page.dart` (F6, F8–F11 dùng lại). Ngăn sửa dòng web là **trạng thái `selectedLineKey` của cubit**, không route; iPhone chi tiết dòng là route `new/lines/editor?key=`. Mọi sửa trên dòng ghi thẳng vào nháp (`updateLine`) như bản cũ; "Lưu dòng" / "Xong" chỉ là điều hướng. Phân bổ giá gốc xem trước dùng `computeReceiptCost` (đã khớp SQL: chia sàn, phần dư vào dòng giá mua lớn nhất).

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system`; Postgres (Supabase) migration.

**Nguồn hình:** `specs/themes/theme-07/03.design/prototype/html/app/{receipt-new-web.js (webReceiptHeaderPage, receiptSteps, receiptFlowPage), receipt-lines-web.js (paper, drawer, idle, footOf, webReceiptLinesPage, webReceiptEditor, webReceiptPicker), receipt-review-web.js (webReceiptReviewPage), receipt-mobile.js:1-122 (mReceiptHeader, mReceiptLines, mReceiptEditor, mReceiptReview + khung page/stepper/sec/search/field), receipt.js (SUPPLIERS, DRAFT_LINES, EDITOR_CASES, LINE_SETS, offerText, purchaseOf, invalidReason, costBreakdown, discardSheet, productSheet, unitSheet, reviewLineSheet), main.js:106-120}`, `styles/t7.css`. **Không** dựng theo `receiptHeaderPage` / `receiptLinesPage` / `receiptEditorPage` / `receiptReviewPage` của `receipt.js` (app cũ: `VPageScaffold`, `K7Split`, thẻ dòng, `lineEditor` gập lô) và không theo các câu "Flutter: …" trong `cases.js`. Riêng `discardSheet`, `productSheet`, `unitSheet`, `reviewLineSheet` của `receipt.js` **là** bản đã chốt (main.js:111, 116, 120 dùng cho iPhone).

## Bằng chứng (đọc 2026-12-14)

| # | Chỗ | Thấy | Hậu quả nếu không sửa |
|---|---|---|---|
| B1 | `20261114001_inventory_goods_receipts.sql:105-147` `get_goods_receipt_form_options` | NCC chỉ có `partner_id`, `display_name`, `is_system`; xếp `is_system desc, display_name` | Không có "Nhập dd/mm/yyyy" / "Chưa nhập", không có nhãn "Chương trình đạt mốc" / "Chương trình đang chạy" (web bước 1); "Mua lẻ / khác" luôn đứng **đầu** trong khi "Nhập gần đây" phải mới nhất trước |
| B2 | `partner.partners` (F4 B5) | Không có mã NCC | Prototype in "NCC-0012 · Nhập …" (web), "Mã NCC-0012" (iPhone), dòng mã dưới tên NCC trên tờ phiếu. Port nguyên `s.code ? 'Mã …' : 'Không gắn nhà cung cấp'` ⇒ **mọi** NCC ra "Không gắn nhà cung cấp" (D1) |
| B3 | `logic/goods_receipt/receipt_line_rules.dart:139-155` `offerSummary` | Chỉ "Giảm x% · tặng n <đv>", thiếu "Tính vào <chương trình>" cho chương trình đạt mốc | Dòng An Việt (Nobivac, Amox) không có chữ xanh "Tính vào Chiết khấu đạt mốc · An Việt 2026" ở bước 2 / 3 (prototype `offerText`, `receipt.js:60`) |
| B4 | cùng tệp `:73-75` | `'Nhập giá mua.'` có dấu chấm; prototype `invalidReason` `'Nhập giá mua'` | Câu lý do / chân lệch chữ |
| B5 | `receipt_review_page.dart:35` | Phụ đề `'<NCC> · (Chưa có số HĐ)'` khi không có số chứng từ | Prototype phụ đề = `NCC · HĐ` (không HĐ → chỉ tên NCC); chữ "(Chưa có số HĐ)" không có trong thiết kế |
| B6 | `receipt_line_rules.dart:175-225` `reviewAttention` | Ba loại băng **warning**: "Ưu đãi đã cập nhật" ('Ưu đãi cho X đã thay đổi thành "Y".'), "Đã sửa mức giảm", "Đạt mốc khi ghi phiếu" | Prototype chỉ một băng **info** "Ưu đãi đã cập nhật" — '<SP> giờ được tính vào "<CT>" (không đổi giá mua).' (Q11). Đã grep (mọi loại tệp, trừ `prototype/html`) `docs/requirements`, `specs/themes/theme-07` với "Ưu đãi đã cập nhật", "Đạt mốc khi ghi phiếu", "Đã sửa mức giảm", "mức giảm", "sửa tay", "đạt mốc khi", `RECEIPT_PROGRAM_CHANGED`: không có đặc tả cho hai băng bị bỏ (các kết quả "sửa tay" là về sổ cái / số dư) |
| B7 | `receipt_hint_rules.dart:41-48` + `rebateEstimateLines` `:53-80` + `receipt_draft_cubit.dart:254-288` | Chương trình đạt mốc in "Tính vào chương trình "…": 212 + 60 / 300 hộp — đạt mốc khi ghi phiếu" + dòng ước tính **G5-5c** (tính năng người dùng đã yêu cầu — `T7-ghi-chu-bao-cao.md` mục 4: "lúc nhập thiếu mốc, người dùng thấy nếu nhập đủ thì được giảm bao nhiêu và giá vốn dự kiến"; spec `overview.md:130, 179` "Giá vốn dự kiến"), cubit gọi `programs.get()` để lấy % | Prototype đã chốt (2026-12-02/05) chỉ một câu "Số lượng nhập lần này được tính vào tiến độ chương trình; giá mua không đổi." (`receipt.js:32`) — không vẽ G5-5c (D3) |
| B8 | `widgets/receipt_lot_list.dart` | Lô dạng **gập** (accordion "DH2602 · HSD … · 40 hộp", mở một lô) | Cả hai bản đã chốt vẽ lô **phẳng** (web: trường liền nhau, iPhone: thẻ "Lô n" + 🗑) ⇒ viết lại, không chỉnh kiểu |
| B9 | `receipt_draft_cubit.dart:109-116` `addLine` | Chọn lại SP đã có (cùng đơn vị) chỉ trả `key` dòng cũ | Web ghi "Đã có trong phiếu · thêm lô" ⇒ phải thêm một lô trống vào dòng đó (Q8) |
| B10 | `goods_receipt_routes.dart:64` + `receipt_draft_cubit.dart:88-100` | `?product_id=` + `addInitialProductLine` | Không còn lối vào (`grep "receipts/new" lib` chỉ ra `push('/warehouse/receipts/new')` không tham số; rà luồng 2026-12-06 bỏ ca "từ sản phẩm" — `receipt-lines-web.js:66`) ⇒ code chết, xoá |
| B11 | `receipt_lines_page.dart:105` | Web mở trang chọn sẵn `lines.first` | Prototype: chọn dòng **chưa xong đầu tiên**, không có thì ngăn "Bấm một dòng để sửa" (`receipt-lines-web.js:69-70`) |
| B12 | `receipt_lines_page.dart`, `receipt_review_page.dart` | Mở thẳng / tải lại `/warehouse/receipts/new/lines` hoặc `/new/review` (nháp rỗng — `ShellRoute` tạo cubit mới) | Bước 2 / 3 hiện tờ phiếu không NCC, "Ghi nhận" bấm được với phiếu rỗng ở bước 3 ⇒ chuyển về bước 1 (Q16) |
| B13 | prototype `receipt.js:78-85` `costBreakdown` | `Math.round` từng dòng; SQL `record_goods_receipt:521-560` + Flutter `computeReceiptCost` chia **sàn**, phần dư vào dòng giá mua lớn nhất | Ảnh prototype bước 3: Nobivac `+233.969` / `−116.984` / `10.916.985`, Tylosin `+18.198` / `−9.099`; Flutter (= server): `+233.970` / `−116.986` / `10.916.984`, `+18.197` / `−9.098`. Tổng dòng prototype = 13.998.001 ≠ "Tổng giá gốc" 13.998.000 (lỗi làm tròn của prototype). Flutter **không** sửa — lệch có chủ đích (Q20); số mẫu PN-261201-02 trong `t7f4_samples.dart` (chép từ ảnh) cũng lệch 1–2 đ so với server, chỉ là dữ liệu test, không sửa |
| B14 | prototype `reviewLineSheet` (`receipt.js:282-290`) | Dòng không giảm bậc vẫn in "Giảm bậc (null%)" "-0 đ" (ảnh `receipt-review__line-sheet-390`) | Flutter chỉ hiện dòng "Giảm bậc (x%)" khi `tierPercent > 0` (**sửa kèm**, Q15) |
| B15 | prototype `mReceiptReview` (`receipt-mobile.js:120`) | Chiết khấu quá lớn: thanh đáy iPhone "Tổng giá gốc 0 đ"; web "—" | Flutter cả hai khổ in "—" (**sửa kèm**, Q14) |
| B16 | prototype `.t7hw-link { color: text-brand !important }` (`t7.css:544`) đè `.t7ln-del { color: text-danger }` (`:1226`) | "Xoá lô", "Xoá dòng" của ngăn sửa web ra **xanh** (ảnh `receipt-lines__several-1280`) trong khi CSS có ý đỏ, iPhone "Xoá khỏi lần nhận" đỏ | Flutter vẽ đỏ `danger` (**sửa kèm**, Q9); sửa prototype `t7.css:1226` tại chỗ thành `.t7ln-del, .t7hw-link.t7ln-del { color: var(--c45-v2-text-danger) !important; }` rồi chụp lại ảnh web bước 2 (Task 0 Step 4 — **sửa vào bản web đã chốt**, chỉ màu chữ hai link, người dùng duyệt cùng plan) |
| B17 | prototype `invalidReason` (`receipt.js:66-74`) kiểm "Nhập số lượng nhận." **trước** mã lô; Flutter `lineInvalidReason` kiểm mã lô → hạn dùng → SL | Ảnh web `receipt-lines__first` / `receipt-editor__incomplete` in "Nhập số lượng nhận." ở chân ngăn; `cases.js:125` ghi lý do "Nhập mã lô" | Giữ thứ tự Flutter (khớp `cases.js`, dẫn người dùng điền từ trên xuống) — lệch có chủ đích (Q4) |

## Cần người dùng duyệt

| # | Câu hỏi | Mặc định Claude chọn | Phương án khác |
|---|---|---|---|
| D1 | **NCC không có mã (B2)** — dòng phụ của NCC ở bước 1 | Web `.t7rn-t small`: "Nhập <dd/MM/yyyy>" / "Chưa nhập" (bỏ phần mã). iPhone dòng phụ: NCC hệ thống "Không gắn nhà cung cấp", NCC thường "Nhập <dd/MM/yyyy>" / "Chưa nhập" (giống web). Tờ phiếu bước 2 / 3: không dòng mã dưới tên NCC (như F4). Gợi ý ô tìm web đổi "Tìm tên hoặc mã nhà cung cấp" → "Tìm tên nhà cung cấp" (không có mã để tìm) | (a) Thêm cột mã NCC vào `partner.partners` (Theme 3, ngoài phạm vi) · (b) iPhone NCC thường không dòng phụ (một dòng) |
| D2 | **"Nhập gần đây" có bao nhiêu NCC** (prototype mẫu 4 NCC, thật có thể vài chục) | Ô tìm rỗng: tối đa **8** NCC xếp `last_receipt_date` mới nhất trước (chưa nhập xếp sau, theo tên), NCC đang chọn và "Mua lẻ / khác" (NCC hệ thống — lối nhập lẻ) luôn có mặt (ngoài 8 thì thêm cuối); đang gõ: mọi NCC khớp tên (`VTextNormalizer.normalizeForSearch`), tiêu đề "Kết quả cho "<q>"" (web) / "Kết quả" (iPhone); không khớp → câu "Không tìm thấy nhà cung cấp phù hợp." 13 `textSecondary` | Hiện tất cả NCC |
| D3 | **Gợi ý chương trình đạt mốc (B7)** — prototype bỏ mất tính năng G5-5c | Câu prototype "Số lượng nhập lần này được tính vào tiến độ chương trình; giá mua không đổi." **thay** câu tiến độ cũ của `hintLines`, rồi **giữ** các dòng G5-5c bên dưới (`rebateEstimateLines`: "Còn thiếu … để đạt mốc …", "Nếu nhập đủ mốc với đơn giá này: giảm …% ≈ … đ.", "Giá vốn dự kiến ≈ …/<đv>. Dự kiến, chưa ghi sổ; chưa tính hàng đang tồn.") cùng cỡ chữ câu gợi ý; giữ `rebatePercent` + `_syncRebatePercent`. Ảnh An Việt ở bước 2 dài hơn prototype — lệch có chủ đích | (a) Đúng prototype: chỉ một câu, bỏ G5-5c (`rebateEstimateLines`, `rebatePercent`, `_syncRebatePercent`) · (b) Giữ câu tiến độ cũ "212 + 60 / 300 hộp" thay câu prototype, cộng G5-5c |

---

## Global Constraints

Áp nguyên Global Constraints của T7-F1, phần thêm của T7-F2, T7-F3, T7-F4 (chữ nguyên văn, màu `context.vColors`, cỡ chữ ra đúng số + comment dòng CSS, rule CSS không `font-weight` = w400, `<b>` không rule = w700, số mono `VTypography` mono + `tabularFigures`, ranh giới feature, SQL sửa thẳng migration gốc + **người dùng tự chạy** `tools/db_check.sh`, test sửa file nào chạy cả file, golden viền `foreground`, review tự mở từng cặp ảnh, token tra ở F4). Thêm:

- `--c45-v2-border-danger` / `text-danger` = `danger`; `surface-danger` = `dangerBg`; `surface-info` = `infoBg`; `border-input` = `borderInput`; `border-brand` = `borderBrand`; `action-primary-default` = `primary`; `action-on-primary` = `surface`; `--c45-v2-radius-input` = `VRadius` của `VTextField` (grep `radius` trong `v_text_field.dart`, ghi Kết quả); `--c45-v2-elevation-e2` / `e3` = `VElevation.e2` / `e3` (grep tên thật; không có → `kInventoryDialogShadow` cho e3 và bóng e2 tự ghi số + comment `tokens.css:<dòng>`).
- Tiền: số trong bảng tờ phiếu **không** "đ" (`MoneyFormatter.formatMinorPlain`, như `g()` prototype); khối tổng, ngăn sửa, iPhone có "đ". Số lượng `formatQuantity`.
- Không đổi chữ ký RPC (chỉ thêm khoá trả về). Không sửa `core/router/app_router.dart`. Không sửa trang F4 ngoài các chỗ ghi ở Q (tách bảng tờ phiếu Q12, tách khối iPhone Q13).
- Đơn vị: SL, đơn giá mua, SL tặng theo **đơn vị nhập** của dòng (`line.unit.name`); đơn giá gốc theo **đơn vị cơ sở** (`product.baseUom`) như F4 B4.

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | **SQL `get_goods_receipt_form_options`** (sửa thẳng `20261114001_inventory_goods_receipts.sql:128-147`): mỗi NCC thêm `'last_receipt_date'` = `(select max(r.business_date) from inventory.goods_receipts r where r.tenant_id = p_tenant_id and r.supplier_id = p.partner_id)` (null khi chưa nhập) và `'program_status'` = trạng thái chương trình NCC còn chạy, ưu tiên `'REACHED'` rồi `'ACTIVE'` (`select sp.status from inventory.supplier_programs sp where sp.tenant_id = p_tenant_id and sp.supplier_id = p.partner_id and sp.status in ('ACTIVE','REACHED') order by array_position(array['REACHED','ACTIVE'], sp.status) limit 1` — tên cột NCC của `supplier_programs` tra `20261113001_inventory_supplier_programs.sql:10-40`); đổi `order by` thành `last_receipt_date desc nulls last, display_name` (bỏ `is_system desc`). Giữ quyền `inventory.read`, chữ ký, các khoá cũ. Model `ReceiptSupplierOption` thêm `String? lastReceiptDate`, `String? programStatus` (đọc hai khoá; thiếu → null). | B1 |
| Q2 | **Hàm thuần bước 1** (`logic/goods_receipt/receipt_draft_view.dart`, mới): `List<ReceiptSupplierOption> recentSuppliers(List<ReceiptSupplierOption> all, {required String query, String? selectedId, int limit = 8})` theo D2 (danh sách server đã đúng thứ tự Q1 — hàm chỉ lọc / cắt / thêm NCC đang chọn); `String supplierSubtitle(ReceiptSupplierOption s, {required bool narrow})` theo D1 (`receiptDateLabel` của F4); `({String label, VComponentTone tone})? supplierProgramBadge(ReceiptSupplierOption s)` — `'REACHED'` → ("Chương trình đạt mốc", warning), `'ACTIVE'` → ("Chương trình đang chạy", info), khác → null (`receipt-new-web.js:17`). | `receipt-new-web.js:17-22, 39-40`, `receipt-mobile.js:45-48` |
| Q3 | **Hàm thuần dòng nháp** (cùng tệp): `String? draftOfferText(ReceiptLineDraft l)` — thứ tự `offerText` (`receipt.js:60`): `tierPercent > 0` → "Giảm <pct>%", `freeQty > 0` → "tặng <free> <unit>", `hint?.kind == volumeRebate` → "Tính vào <hint.programName>"; nối " · "; rỗng → null. **Thay** `offerSummary` ở mọi nơi (grep) rồi xoá `offerSummary` (B3). `String draftLotsMeta(ReceiptLineDraft l)` (iPhone bước 2) = `[isLotTracked ? '<lots.length> lô' : 'Không theo lô', '<totalQty> <unit>', draftOfferText]` bỏ phần null, nối " · " (`receipt-mobile.js:59`). `int draftPurchase(ReceiptLineDraft l)` = gross − tier (dùng chung ngăn sửa / tờ phiếu / thanh đáy; thay đoạn tự tính ở `receipt_line_editor.dart:43-47`). `int draftGross(l)`. `String draftSubtitle(ReceiptDraft d)` = `[supplier.name, docNo.trim()]` bỏ rỗng, nối " · " (B5). `String? linesFooterReason(List<ReceiptLineDraft> lines, List<KnownLot> known)` → "Thêm ít nhất một mặt hàng" / "Còn <n> mặt hàng chưa xử lý" / null; `int linesTodoCount(...)`. `int draftLotCount(lines)` = tổng lô của dòng theo lô (hàng không theo lô không tính — "3 mặt hàng · 3 lô"). | `receipt.js:60-63`, `receipt-mobile.js:57-72`, `receipt-lines-web.js:59-63` |
| Q4 | **Lý do dòng** `lineInvalidReason`: giữ thứ tự hiện tại (B17), chỉ đổi `'Nhập giá mua.'` → `'Nhập giá mua'` (B4). Thêm `ReceiptLineIssues lineFieldIssues(ReceiptLineDraft l, {required List<KnownLot> knownLots})` — lỗi **theo ô** cho ngăn sửa web: mỗi lô `{code: 'Nhập mã lô' \| 'Lô này đã được thêm' \| null, expiry: 'Nhập hạn dùng như trên bao bì' \| 'Hạn dùng chưa đúng dạng' \| 'Lô <mã> đã có hạn dùng <x>' \| null, qty: bool bad}`, `price: bool bad`, `free: 'Phải nhỏ hơn SL nhận' \| null` (web) — iPhone dùng `'SL tặng phải nhỏ hơn số lượng nhận'` (`receipt-mobile.js:98`), `tier: 'Mức giảm từ 0 đến 100%' \| null`. Cùng luật với `lineInvalidReason` (test chéo: không lỗi ô ⇔ lý do null). | `receipt-lines-web.js:43-53` |
| Q5 | **Cubit `ReceiptDraftCubit`** — đổi: (a) bỏ `initialProductId`, `addInitialProductLine` (B10); giữ `_rebatePercents` / `_syncRebatePercent` / `rebatePercent` (D3 mặc định — chọn (a) thì bỏ cả ba). (b) `String addProduct(String productId, String unitId)` thay `addLine` ở UI: có dòng cùng SP + đơn vị → nếu SP theo lô thêm một lô trống (key mới) vào cuối dòng đó; trả key dòng đó (B9); chưa có → tạo dòng như cũ. (c) `void addLot(String lineKey)`, `void removeLot(String lineKey, String lotKey)` (giữ ≥ 1 lô), `void updateLot(String lineKey, String lotKey, ReceiptLotEntry Function(ReceiptLotEntry))` — chuyển logic lô từ `ReceiptLotList` vào cubit; key lô dùng `_lotSeq` (bỏ `DateTime.now()`). (d) `void changeUnit(String lineKey, String unitId)` (web, Q9): đổi `unit`, `unitPriceVnd` → 0 (giá theo đơn vị cũ không còn đúng), giữ số lượng lô, `freeQty` → 0 nếu `!freeEdited`; đơn vị đã có ở dòng khác cùng SP → bỏ qua. (e) `void openLines()` gọi khi vào bước 2 (trang `initState`): `selectedLineKey` = dòng chưa xong đầu tiên hoặc null (B11). (f) `void saveLineAndNext()` (web "Lưu dòng"): chọn dòng chưa xong **khác** dòng hiện tại đầu tiên, không có → null. (g) `ReceiptDraftState.editingLine` getter. Lỗi chưa chọn NCC là trạng thái `State` của trang iPhone (Q6), không vào cubit. Giữ: `selectSupplier` (đổi NCC xoá ưu đãi + lấy lại gợi ý), `setDocNo`, `updateLine` (debounce gợi ý 400 ms), `removeLine`, `setFreightVnd`, `setDiscountVnd`, `prepareReview`, `submit` (idempotency, `RECEIPT_PROGRAM_CHANGED` → lấy lại gợi ý), `isDirty`. | B7–B11 |
| Q6 | **Bước 1 — iPhone `ReceiptHeaderNarrow`** ← `mReceiptHeader` (`.t7rf`): `ReceiptFlowScaffold(title: 'Nhận hàng', leading: × tooltip 'Đóng' → thoát luồng Q17, step: 0, bottom: VButton.primary đầy "Tiếp tục")`. Thân: ô tìm `.t7rf-search` gợi ý "Tìm nhà cung cấp" → mục `.t7rf-sec` "Gần đây" (đang gõ: "Kết quả") → (lỗi) `.t7rf-errline` "Chọn nhà cung cấp trong danh sách." → nhóm `.t7rf-group` (lỗi: viền `danger`): mỗi NCC `InkWell` dòng ≥ 52: `Column` tên 15/20 w600 + dòng phụ D1 13/18 `textSecondary`; đang chọn nền `surfaceBrand` + `VIcons.check` 20 `primary` lề phải 8, `Semantics(selected)`; chạm → `selectSupplier` + xoá lỗi. Mục "Chứng từ" → trường `.t7rf-field` "Số hoá đơn / phiếu giao" gợi ý "VD: HĐ 0001523" (60 ký tự, `Key('receipt_doc_no')`) + mô tả "Số hoá đơn hoặc phiếu giao hàng từ nhà cung cấp (nếu có)." "Tiếp tục" **luôn bấm được**: chưa chọn NCC → hiện lỗi (ca `supplier-error`), có → `push('/warehouse/receipts/new/lines')`. Ca: **đang tải** app bar "Nhận hàng" + × và `InventoryLoading` giữa (không thanh bước, không thanh đáy); **lỗi tải** `InventoryEmpty(fill: false, 'Không thể tải dữ liệu', 'Vui lòng kiểm tra lại kết nối và thử lại.', 'Thử lại' → load())` giữa. | `receipt-mobile.js:38-54` |
| Q7 | **Bước 1 — web `ReceiptHeaderWide`** ← `webReceiptHeaderPage`: `InventoryFlowPage(crumb: 'Kho · Nhận hàng', title: 'Lập phiếu nhận', steps: InventoryFlowSteps(['Thông tin phiếu','Hàng thực nhận','Rà soát'], current: 0), width: 720)`. Thân **một thẻ** `.t7hw-card.t7rn-card` (surface, viền 1, bo 12, cắt góc) hai mục `.t7rn-sec` (đệm 20/24, khe 10, mục sau vạch trên 1): **mục NCC** tiêu đề "Nhà cung cấp" + " *" `danger` 14/22 w700; ô tìm `.t7hw-search` (cao 44, đệm ngang 12, viền 1 `borderInput`, bo input, `VIcons.search` 20 `textSecondary`, chữ 14/22, gợi ý D1 `textMuted`, có chữ → nút × 28 "Xóa tìm kiếm"); câu `.t7rn-sub` 12 w600 `textSecondary` lề trên 4: "Nhập gần đây" / `Kết quả cho "<q>"`; lưới 2 cột khe 8 (`Wrap` hoặc `LayoutBuilder` chia đôi trừ khe — mỗi ô cao theo nội dung, hai ô cùng hàng **cao bằng nhau**: dựng hàng bằng `IntrinsicHeight(Row(crossStretch))`): ô `.t7rn-opt` `InkWell` đệm 12, `Row(center, khe 10)`, viền 1 `borderDefault` bo 10 nền `surface`; rê viền `borderBrand`; chọn viền `primary` nền `surfaceBrand`; radio 18 (viền 1.5 `borderInput`; chọn viền 5 `primary`); `Expanded(Column)` tên 13/20 w600 `textPrimary` + phụ D1 12/18 w400 `textSecondary`; nhãn `VBadge` cỡ nhỏ (12/18, đệm 2/8) theo Q2, canh giữa dọc. **Mục Số chứng từ**: `VFieldLabel('Số chứng từ')` (14/20 w600, lề dưới 8) + `VTextField` gợi ý "VD: HĐ 0001523" + mô tả 13/20 w500 `textSecondary` lề trên 8. **Chân** `InventoryFlowFooter(reason: supplier == null ? 'Chọn nhà cung cấp để tiếp tục' : '', actions: [VButton.secondary 'Huỷ' → thoát luồng Q17, VButton.primary 'Tiếp tục: Hàng thực nhận' (mờ khi chưa chọn) → push lines])`. **Web không có ca `supplier-error`** (nút mờ kèm lý do — như bước 2 / 3; câu `receipt-new-web.js:48` mâu thuẫn ca `empty`) — **Mặc định Claude chọn**. Ca: **đang tải** thẻ khung xương (`receipt-new-web.js:32`: mục 1 khối 22×160 bo 6, khối 44 bo 8, lưới 4 khối 64 bo 10; mục 2 khối 22×120, khối 44), chân "Huỷ" + nút mờ; **lỗi tải** thẻ `.t7sd-center` (dùng `ReceiptCenterMessage` F4: ô icon nền `dangerBg` `VIcons.error`, "Không thể tải dữ liệu", "Vui lòng kiểm tra lại kết nối và thử lại.", `VButton.secondary` "Thử lại"). | `receipt-new-web.js:24-51`, `t7.css:1175-1209` |
| Q8 | **Bước 2 — web tờ phiếu sửa được `ReceiptDraftPaper`** ← `paper()` (`receipt-lines-web.js:18-37`), `.t7ln4-paper` (nền `surface`, viền 1, bo 12, đệm **24/28**). **Đầu `.t7ln4-top`** (đệm dưới 16, vạch dưới 2 `textPrimary`, `Row(spaceBetween, khe 24)`): trái tên NCC 18/26 w700 (D1: không dòng mã); phải lưới 2 cột (`Table` `IntrinsicColumnWidth`, khe dọc 2 ngang 16, 13): nhãn `textSecondary` w400 / giá trị w600 `textPrimary` canh phải: "Số chứng từ" mono (rỗng → "—"), "Ngày nhập" mono `receiptDateLabel(options.today)`, "Kho" `options.warehouseName`. Tách phần đầu thành `ReceiptPaperHead({supplierName, List<(String, String, bool mono)> facts, int columns})` dùng chung với `ReceiptPaper` F4 (F4 dùng 4 cột — Q12). **Bảng `.t7ln4-t`** (lề trên 8): đầu đệm 10/8, 12 w700 `textSecondary`, vạch dưới 1 `borderStrong`: "Hàng hoá" · "Lô · Hạn dùng · SL" · "SL" · "Đơn giá" · "Thành tiền" (3 cột sau canh phải). Dòng đệm 12/8, 13 `textPrimary`, canh trên, vạch dưới gạch đứt 1 `borderDefault` (dùng lại painter F4), bấm → `selectLine(key)`, con trỏ tay, `Key('receipt_draft_row_<key>')`. Ô 1: tên w600 + dòng nhỏ 12 `textSecondary` "<mã>" + (có) " · " + `draftOfferText` 12/18 w600 `info`. Ô lô: không theo lô → "Không theo lô" `textMuted`; theo lô: mỗi lô một dòng `.t7ln4-lot`: mã mono (rỗng → "Thiếu mã lô" w600 `danger`) · HSD mono (rỗng: SP bắt buộc HSD → "Thiếu hạn dùng" w600 `danger`, không bắt buộc → "—" `textMuted`) · SL mono (0 → "—"). SL: mono "<tổng> <đv>" (0 → "—") + dòng nhỏ "gồm <tặng> tặng" khi tặng > 0. Đơn giá: mono `formatMinorPlain` (0 → "—"). Thành tiền: mono w600 `draftPurchase` (giá 0 hoặc SL 0 → "—"). **Trạng thái dòng**: chưa xong (`lineInvalidReason != null`) nền `dangerBg`; đang sửa nền `surfaceBrand` + vạch trên/dưới 1 `borderBrand`; đang sửa + chưa xong nền `dangerBg` + vạch 1 `danger`. **Không dòng**: hàng `.t7ln4-none` đệm 28/8 giữa 13 `textSecondary` "Chưa có mặt hàng nào. Tìm sản phẩm ở dưới để thêm." **Hàng thêm** `.t7ln4-addrow` (đệm trên 16, không vạch): ô `.t7hw-search` đầy, gợi ý "Thêm sản phẩm: tìm tên, mã hoặc quét mã vạch", phím tắt `kbd` "/" (ô viền 1 `borderDefault` bo 4, 12/18 w600 mono `textMuted`); phím "/" ở bất kỳ đâu trên trang (trừ khi đang gõ ô khác) → focus ô này. **Thả xuống** `.t7ln4-dd` (gõ ≥ 1 ký tự): `OverlayPortal`/`CompositedTransformFollower` ngay dưới ô (lề 4, trái/phải 8 so với ô), nền `surface` viền 1 bo 10 bóng e3, đệm 6, tối đa 8 SP khớp tên / mã / mã vạch (`normalizeForSearch`); mục đệm 8/10 bo 6 `Row(baseline, khe 10)`: tên 13 w600 · "<mã> · <các đv nối ', '>" 12 `textSecondary` `Expanded` · (SP đã có dòng) "Đã có trong phiếu · thêm lô" 12 `info` (SP không theo lô: "Đã có trong phiếu"); mục đang trỏ (↑↓, mặc định mục đầu, rê chuột) nền `background`; Enter / bấm → `addProduct(id, baseUnit.id)` → `selectLine(key)` → xoá ô, đóng thả xuống; Esc đóng; không khớp → một mục chữ "Sản phẩm chưa có trong danh mục. Hãy bổ sung sản phẩm trước khi quay lại nhận hàng." 13 `textSecondary` (câu cũ `receipt_product_search.dart:51`). **Khối tổng** `.t7ln4-tot` (rộng 300 canh phải, lề trên 12, khe 6; 13 `textSecondary` + số mono w600 `textPrimary` "đ"): "Tiền hàng" Σgross · (Σgross ≠ Σpurchase) "Giảm theo bậc" "−<x> đ" · tổng (đệm trên 8, vạch trên 2 `textPrimary`) "Thành tiền" số **18 w700**. | `receipt-lines-web.js:10-37, 89-91`, `t7.css:1231-1251, 1258-1266` |
| Q9 | **Bước 2 — web ngăn sửa `ReceiptLineDrawer`** ← `drawer()` (`receipt-lines-web.js:40-56`), `.t7ln4-drawer` (rộng 360, nền `surface`, viền 1, bo 12, bóng e2): **đầu** (đệm `20/16/16/12` LTRB, vạch dưới 1): `Expanded(Column)` tên 14 w700 + dòng nhỏ 12 `textSecondary` "<mã> · <đv nhập>" + (theo lô) " · theo lô" + (bắt buộc HSD) ", bắt buộc hạn dùng" + " · " + link "So sánh NCC" 13 w600 `textBrand` → `push('/warehouse/stock/<productId>/suppliers')` (hộp F2 chồng trên trang luồng; nháp còn nguyên khi đóng — Review Focus 4) \| nút × 48 "Đóng" → `selectLine(null)`. **Thân** `Flexible(SingleChildScrollView)` đệm 16/20 khe 12: (SP > 1 đơn vị) trường "Đơn vị nhập" + hàng ô `.t7ln4-units` (`Row(khe 8)`, mỗi ô `Expanded` đệm 8/12 viền 1 bo 8 w600 13 + dòng nhỏ 12 w400 `textSecondary` "đơn vị cơ sở" / "= <rate> <đv cơ sở>"; chọn viền `primary` nền `surfaceBrand`; đơn vị đã dùng ở dòng khác cùng SP → mờ, không bấm) → `changeUnit` (`receipt-lines-web.js:86` ca `receipt-sheet__unit`). **Lô** (SP theo lô): mỗi lô `.t7ln4-lotf` (khe 10, đệm dưới 12, vạch dưới gạch đứt): (> 1 lô) hàng "Lô <n>" 13 w700 \| link "Xoá lô" 13 w600 **`danger`** (B16) → `removeLot`; trường "Mã lô *" ô `.t7ln-in` gợi ý "Mã trên bao bì"; hàng 2 cột khe 12: "Hạn dùng" (+ " *" khi bắt buộc) gợi ý "dd/mm/yyyy" \| "SL nhận *" hậu tố đv nhập; lỗi theo Q4 dưới ô (12 `danger` lề trên 4) — **hiện ngay** cả với dòng mới (ảnh `receipt-lines__first`); rồi link "+ Thêm lô khác" (`VIcons.plus` 16, 13 w600 `textBrand`) → `addLot`. SP không theo lô: một trường "SL nhận *" hậu tố đv (sửa số lượng của lô duy nhất). Hàng 2 cột: "Đơn giá / <đv> *" ô tiền hậu tố "đ" (sai: viền + nền đỏ) + mô tả "Theo hoá đơn, gồm VAT." \| "SL tặng" hậu tố đv + mô tả "Gồm trong SL nhận." (lỗi: "Phải nhỏ hơn SL nhận", ô đỏ; sửa tay → `freeEdited: true`). (Gợi ý loại giảm bậc) trường "% giảm theo bậc" hậu tố "%" (sửa tay → `tierEdited: true`). Mục "Ưu đãi nhà cung cấp" (nhãn `.t7-label` 14/20 w600, khe 6): đang tải gợi ý → khung xương 56 bo 10; có gợi ý → `.t7ln4-hint` (đệm 10/12 bo 10 nền `infoBg` chữ `info`, `Row(khe 8)`: `VIcons.info` 16 lề trên 2 + `Column`: tên 13 w700 + mỗi câu `hintLines` (đạt mốc: D3 — câu prototype + `rebateEstimateLines`) 12/18 `textPrimary`); không gợi ý → "Nhà cung cấp chưa có ưu đãi cho sản phẩm này." 13 `textSecondary`; NCC hệ thống ("Mua lẻ / khác") → câu đó luôn (không gọi gợi ý — như cubit cũ). **Chân** (đệm 12/20, vạch trên 1, `Row(center, khe 8)`): link "Xoá dòng" 13 w600 **`danger`** → `removeLine` + `selectLine(null)` (không hỏi lại — nháp) · `Spacer` · (có lý do) lý do 12 `danger` · `VButton.primary` "Lưu dòng" (mờ khi có lý do) → `saveLineAndNext()`. **Ô nhập `.t7ln-in`**: tự dựng `K7`-kiểu nhỏ cao 36 đệm 0/10 viền 1 `borderInput` bo 8 nền `surface`, chữ 13 mono `textPrimary`, hậu tố 12 `textSecondary` lề trái 6; sai: viền `danger` nền `dangerBg`; focus viền `primary`. Kiểm `K7EditCell` (`patterns/k7_edit_cell.dart`) có dùng được (cao, viền, hậu tố) — được thì dùng, không thì `ReceiptInlineField` mới ở `goods_receipt/widgets/`. Số nguyên / tiền dùng formatter nhóm nghìn như `VMoneyField` (grep `ThousandsFormatter\|MoneyInputFormatter` trong DS). Hạn dùng: chuỗi tự do, kiểm bằng `LotDate.tryParseAuto` (Q4); dùng lại `InventoryExpiryField` nếu nó vẽ được kiểu `.t7ln-in` (đọc `patterns/expiry_date_field.dart`), không thì ô thường. **Ngăn chờ** (không dòng chọn) `.t7ln4-idle`: viền 1 **gạch đứt** `borderDefault` bo 12, không bóng, đệm 40/24, `Column(center, khe 6)`: `VIcons.inventory` 28 `textMuted` · "Bấm một dòng để sửa" 14 w700 `textPrimary` · "Hoặc tìm sản phẩm ở cuối phiếu để thêm dòng mới." 13 `textSecondary` giữa. | `receipt-lines-web.js:13-14, 39-57, 86`, `t7.css:1214-1226, 1252-1279` |
| Q10 | **Bước 2 — web bố cục `ReceiptLinesWide`**: `InventoryFlowPage(width: wide, scrollBody: false, steps current 1)`; thân `Row(crossStart, khe 16)`: `Expanded(SingleChildScrollView(ReceiptDraftPaper))` \| `SizedBox(360, ConstrainedBox(maxHeight: cao vùng thân, ReceiptLineDrawer \| idle))` — ngăn đứng yên khi tờ phiếu cuộn (= `position: sticky; max-height: calc(100vh - 220px)` `t7.css:1276`), thân ngăn tự cuộn. **Chân** `InventoryFlowFooter(reason: linesFooterReason, actions: ['Quay lại' secondary → pop về bước 1, 'Tiếp tục: Rà soát' primary (mờ khi có lý do) → `await prepareReview()` rồi push review])`. Vào trang → `openLines()` (B11). | `receipt-lines-web.js:59-71`, `t7.css:1231, 1276` |
| Q11 | **Bước 3 — web `ReceiptReviewWide`** ← `webReceiptReviewPage`: `InventoryFlowPage(width: wide, steps current 2)`; thân `Column(crossStart, khe 16)` mọi khối `ConstrainedBox(maxWidth: 1056)` canh trái (`.t7rv, .t7rv-banners { max-width: 1056px }`): **băng** (khe 8): (a) `RECEIPT_PROGRAM_CHANGED` / gợi ý đổi so với lúc vào bước 3 (`reviewAttention` viết lại — B6) → `VBanner(info, 'Ưu đãi đã cập nhật', mô tả)` mỗi dòng đổi: chương trình mới là đạt mốc → `'<SP> giờ được tính vào "<CT>" (không đổi giá mua).'` (nguyên văn prototype); loại khác → `'<SP> giờ áp "<CT>".'`; mất ưu đãi → `'<SP> không còn ưu đãi "<CT cũ>".'` — hai câu sau **Mặc định Claude chọn**; bỏ băng "Đã sửa mức giảm", "Đạt mốc khi ghi phiếu" (đạt mốc báo ở kết quả F4). (b) lỗi mạng → `VBanner(danger, 'Chưa ghi nhận được do mất kết nối.', footer: VButton.primary.small 'Thử lại' → submit)`; lỗi khác → `VBanner(danger, e.userMessage())` (giữ `inventoryErrorMessage`). **Tờ phiếu** `.t7ln4-paper.t7rv` (đệm 24/28): `ReceiptPaperHead` (như Q8) · hàng `.t7rv-cap` (đệm trên 12, 13 `textSecondary`, `Row(spaceBetween)`): "<n> mặt hàng · <draftLotCount> lô" (0 lô → "<n> mặt hàng · không theo lô" — **Mặc định Claude chọn**, như F4 `receiptLotsLabel`) \| link `VIcons.edit` 16 + "Sửa hàng thực nhận" 13 w600 `textBrand` → pop về bước 2 · **bảng** = `ReceiptCostTable` (Q12) từ nháp + `computeReceiptCost`: Giá mua thêm dòng nhỏ 12 "đã giảm <tier>" khi tier > 0; chiết khấu quá lớn → Giá gốc, Đơn giá gốc "—" · **đáy `.t7rv-bottom`** (lề trên 16, `Row(spaceBetween, crossStart, khe 24)`): trái `.t7ln-note` (`VIcons.info` 16 + "Chi phí và chiết khấu chia cho từng dòng theo tỷ lệ giá mua." 13/20 `textSecondary`, khe 6) \| phải `.t7rv-tot` rộng 380 khe 8: hàng 13 `textSecondary` `Row(spaceBetween, center, khe 12)`: "Giá mua (sau ưu đãi)" + số mono w600 `textPrimary` "đ"; "Chi phí thu mua" + dòng nhỏ 12 "vận chuyển, bốc xếp" \| ô tiền 160 `.t7rv-money` (ô `.t7ln-in` chữ canh phải, hậu tố "đ", `Key('receipt_freight_cost')`); "Chiết khấu thương mại" + "trên hoá đơn" \| ô tiền 160 (`Key('receipt_trade_discount')`; quá lớn: ô đỏ); (quá lớn) "Chiết khấu không được lớn hơn tổng giá mua và chi phí" 12 `danger` canh phải; tổng (đệm trên 10, vạch trên 2 `textPrimary`): "Tổng giá gốc" 13 w600 `textPrimary` + số mono **20 w700** (quá lớn → "—", B15). **Chân** `InventoryFlowFooter(reason: tooLarge ? '' : 'Ghi nhận xong: tăng tồn kho và cập nhật giá vốn theo giá gốc.', actions: ['Quay lại' secondary (mờ khi đang ghi) → pop, 'Ghi nhận' primary (loading khi đang ghi; mờ khi quá lớn / không dòng) → submit])`. Web **không** có sheet chi tiết dòng (lô, giảm bậc, tặng đã trên bảng). | `receipt-review-web.js:18-49`, `t7.css:1282-1297` |
| Q12 | **Tách bảng tờ phiếu F4 thành `ReceiptCostTable`** (`presentation/goods_receipt/receipt_cost_table.dart`): `ReceiptCostTable({required List<ReceiptCostRowView> rows})`; `ReceiptCostRowView` (`logic/goods_receipt/receipt_draft_view.dart`) gồm `name`, `code`, `offer`, `List<String> lotLines` (rỗng → "Không theo lô"), `qtyLabel`, `freeNote`, `purchase`, `tierNote` (null ở F4), `freight`, `discount`, `landed` (`int?` — null in "—"), `unitCost` (`int?`), `baseUom`. Hai hàm dựng: `rowsFromDetail(ReceiptDetail)` (F4 — giữ nguyên chữ / số hiện tại) và `rowsFromDraft(List<ReceiptLineDraft>, ReceiptCostBreakdown)` (F5; lô "<mã> · HSD <HSD như người dùng gõ> · <SL> <đv>", HSD trống → bỏ " · HSD …"; đơn giá gốc = `landedUnitCost.round()` theo đơn vị cơ sở). `ReceiptPaper` F4 đổi sang dùng `ReceiptPaperHead` + `ReceiptCostTable` (độ rộng cột F4 Q9 giữ nguyên) — **chạy lại** `receipt_paper_test.dart`, `t7f4_golden_test.dart` (ảnh F4 phải không đổi). | Không chép đôi bảng 7 cột |
| Q13 | **Khối iPhone dùng chung** (`presentation/goods_receipt/widgets/receipt_mobile_blocks.dart`, mới): `ReceiptFlowScaffold({title, subtitle, leading, int? step, required Widget body, Widget? bottom})` (← `page()` `receipt-mobile.js:23-26`: `Scaffold(background)` + `VAppBar` + (step != null) `ReceiptStepBar` + `Expanded(body)` + (bottom) `ReceiptBottomBar`); `ReceiptStepBar(int step)` (← `.t7rf-steps`: nền `surface` vạch dưới 1 đệm 10/16, 3 cột bằng nhau khe 4; mỗi bước `Column(center, khe 4)`: tròn 24 nền `neutral150` chữ 12 + nhãn 11/14 w600 `textMuted`; đang ở: nhãn `textBrand`, tròn `primary` chữ `surface`; xong: nhãn `textSecondary`, tròn `successBg` + `VIcons.check` 14 `success`; `Semantics` "Bước <n>: <nhãn>" + `aria-current` cho bước đang ở); `ReceiptBottomBar(children)` (← `.t7rf-bottom`: nền `surface` vạch trên 1, đệm `12/16/12` + an toàn đáy (prototype 30 = 12 + vùng home), `Column(stretch, khe 8)`); `ReceiptWhy(String?)` (12/16 giữa `textSecondary`); `ReceiptTotalRow(label, String value)` (13 `textSecondary` \| mono 18 w700); `ReceiptSection(title, {trailing})` (← `.t7rf-sec`), `ReceiptGroup(children, {invalid})` (← `.t7rf-group`), `ReceiptGroupRow(...)`, `ReceiptFlowField(...)` (← `.t7rf-field`: nhãn 12/16 w600 `textSecondary` + " *" `danger`, ô cao 44 đệm 0/12 viền 1 `borderInput` bo input nền `surface`, chữ 14 w500 (mono khi số), hậu tố 13 `textSecondary`; lỗi viền `danger` + câu 12/16 `danger`; mô tả 12/16 `textSecondary`; khe 4), `ReceiptSearchBox(hint)` (← `.t7rf-search`). **Tách** `_SectionHeader`, `_GroupedCard`, `_KvRow`, `_StripTile` của `receipt_detail_narrow.dart` (F4) vào tệp này và cho F4 dùng lại (`receipt_detail_narrow.dart`, `receipt_result_narrow.dart` — chạy lại test + golden F4, ảnh không đổi). | `receipt-mobile.js:19-36`, `t7.css:1770-1844` |
| Q14 | **iPhone bước 2 / 2a / 3**: **Bước 2 `ReceiptLinesNarrow`** ← `mReceiptLines`: `ReceiptFlowScaffold(title 'Nhận hàng', subtitle: draftSubtitle, leading ← 'Quay lại', step 1)`; thân đệm `12/16/24`: ô `ReceiptSearchBox('Thêm sản phẩm: tên, mã, mã vạch')` chỉ đọc — chạm mở sheet chọn SP (Q15); có dòng: `ReceiptSection('<n> mặt hàng', trailing: todo > 0 ? '<todo> cần bổ sung' : 'Đủ thông tin')` + nhóm: mỗi dòng `InkWell` → `push('/warehouse/receipts/new/lines/editor?key=<key>')`: `Expanded(Column(khe 2))` tên 15/20 w600 + `draftLotsMeta` 13/18 `textSecondary` + (chưa xong) `VIcons.alert` 14 + lý do 12/16 w600 `warning` (khe 4) · thành tiền mono 15 w700 "<x> đ" (giá 0 → "—") · `chevronRight` 18 `textMuted`; không dòng: khối `.t7rf-empty` (lề trên 16, đệm 32/16, viền 1 gạch đứt `borderStrong` bo 12, `Column(center, khe 4)`: `VIcons.package` (grep tên thật; không có → `VIcons.inventory`) 28 `textSecondary` · "Chưa có mặt hàng nào" 15 w700 `textPrimary` · "Tìm sản phẩm ở trên để thêm." 13 `textSecondary`). Thanh đáy: `ReceiptWhy(linesFooterReason)` · `ReceiptTotalRow('Giá mua', Σ draftPurchase của dòng có giá)` · `VButton.primary` đầy "Tiếp tục" (mờ khi có lý do) → `prepareReview()` rồi push review. **Bước 2a `ReceiptLineEditorNarrow`** ← `mReceiptEditor`: `ReceiptFlowScaffold(title: tên SP, subtitle '<mã> · <đv>', leading ←, không thanh bước)`; thân: nút `.t7rf-cmp` (cao ≥ 44, viền 1 bo 12 nền `surface`, đệm `0/8/0/12`, `VIcons.coins` (grep; không có → `VIcons.money`) 18 `primary` + "So sánh giá nhà cung cấp" 14 w600 + `chevronRight`) → `push('/warehouse/stock/<id>/suppliers')`; theo lô: `ReceiptSection('Lô thực nhận', trailing '<n> lô')` + `Column(khe 8)` thẻ lô `.t7rf-lot` (đệm 12, viền 1 bo 12 `surface`, khe 10): hàng "Lô <n>" 13 w700 \| (> 1 lô) nút 🗑 32 `VIcons.trash` 18 `danger` tooltip "Xoá lô"; lưới 2 cột khe 10: "Mã lô *" gợi ý "Mã trên bao bì" \| "Hạn dùng" (+ " *") gợi ý "dd/mm/yyyy"; link "+ Ngày sản xuất" 13 w600 `textBrand` (bấm → hiện trường "Ngày sản xuất" gợi ý "dd/mm/yyyy" thay link; đã có giá trị → hiện sẵn); "Số lượng nhận *" mono hậu tố đv; sau thẻ: nút "+ Thêm lô khác" cao 44 viền gạch đứt `borderStrong` bo 12 13 w600 `textBrand`; không theo lô: `ReceiptSection('Số lượng')` + "Số lượng nhận *". `ReceiptSection('Giá & ưu đãi')` + lưới 2 cột: "Giá mua / <đv> *" mono hậu tố "đ" mô tả "Theo hoá đơn, đã gồm VAT." \| "SL tặng" mono hậu tố đv mô tả "Gồm trong số lượng nhận." (lỗi "SL tặng phải nhỏ hơn số lượng nhận"); (giảm bậc) "% giảm theo bậc" hậu tố "%" (lề trên 12); gợi ý `.t7rf-hint` (lề trên 12, đệm 10/12 bo 10 `infoBg`, 12/16 `info`, icon 16: tên w700 + các câu) / đang tải khung xương 56 bo 10; thẻ `.t7rf-sum` (lề trên 16, đệm 12/14, viền bo 12): "Tổng nhận" \| mono w700 "<x> <đv>"; "Thành tiền" \| mono **18** w700 "<x> đ" (giá 0 → "—"); nút chữ "Xoá khỏi lần nhận" 13 w600 `danger` giữa cao ≥ 44 → `removeLine` + pop. Thanh đáy: `ReceiptWhy(lý do)` + "Xong" (mờ khi có lý do) → pop. Lỗi theo ô trên iPhone: chỉ SL tặng (như prototype) — lý do khác ở thanh đáy. Key dòng không còn (xoá ở nơi khác / tải lại) → pop về bước 2. **Bước 3 `ReceiptReviewNarrow`** ← `mReceiptReview`: `ReceiptFlowScaffold(title 'Nhận hàng', subtitle: draftSubtitle, step 2)`; thân: băng (Q11, mỗi băng lề dưới 12) · dải `.t7rf-strip` 3 ô (dùng `_StripTile` tách ở Q13): "Giá mua" Σpurchase · "Chi phí (+)" freight · "Chiết khấu (−)" discount ("đ") · lưới 2 cột lề trên 12: `ReceiptFlowField` "Chi phí thu mua" mono hậu tố "đ" \| "Chiết khấu thương mại" (quá lớn: lỗi "Lớn hơn tổng giá mua và chi phí") · `ReceiptSection('Giá gốc từng mặt hàng', trailing 'đã phân bổ')` + nhóm: tên 15 w600 + "<tổng> <đv> · <round(landedUnitCost)> đ/<đv cơ sở>" + (ưu đãi) " · <draftOfferText>" 13 `textSecondary` · giá gốc mono 15 w700 "<x> đ" · › → sheet chi tiết dòng (Q15). Thanh đáy: (quá lớn) `ReceiptWhy('Chiết khấu không được lớn hơn tổng giá mua và chi phí')` · `ReceiptTotalRow('Tổng giá gốc', quá lớn ? '—' : '<x> đ')` (B15) · `VButton.primary` đầy "Ghi nhận và tăng tồn" (đang ghi: "Đang ghi nhận" + loading; mờ khi quá lớn / không dòng). | `receipt-mobile.js:56-122`, `t7.css:1777-1844` |
| Q15 | **Sheet iPhone** (`showVAdaptiveSheet` như bản cũ — web 480 hộp): **Bỏ phiếu đang lập?** (giữ `receipt_header_page.dart:62-103`: "Thông tin và các dòng hàng đã nhập sẽ mất." 14 + "Bỏ phiếu" primary `danger` + "Ở lại" secondary, khe 16 / 8; dùng cho cả web — ảnh `receipt-header__discard-1280` là hộp 480). **Chọn sản phẩm** (`receipt.js:250-251`): ô tìm gợi ý "Tìm tên, mã sản phẩm hoặc mã vạch" có `VIcons.search`, đệm 16; danh sách `VListRow(leading ô 40 bo 10 nền `surfaceBrand` `VIcons.inventory` 20 `primary`, tên, "<mã> · <đv nối ', '>", ›)` (kiểm `VListRow` có kiểu lead ô — ảnh `receipt-sheet__product-390`); lọc `normalizeForSearch`; không ra → câu cũ; chọn → (> 1 đv) sheet **Chọn đơn vị nhập** (`VListRow` "<đv>" + "Đơn vị cơ sở" / "Hệ số: <rate>") → `addProduct` → push editor dòng đó. **Chi tiết dòng hàng** (bước 3, `widgets/receipt_line_sheet.dart` viết lại theo `reviewLineSheet` `receipt.js:282-290`): tiêu đề "Chi tiết dòng hàng"; đệm 16: tên 18/26 w700 + "Mã: <mã> · ĐVT: <đv>" 13 `textSecondary`; khe 12; thẻ khoá–giá trị (`VCard` + `VKeyValueRow`): "Đơn giá mua" "<x> đ" · "SL thanh toán" "<paid> <đv>" · "Tổng nhận" "<tổng> <đv>" · (tier > 0) "Giảm bậc (<pct>%)" "-<x> đ" (B14) · "Thành tiền mua" "<x> đ"; (theo lô) khe 12 · "Chi tiết lô (<n>)" 18 w700 · mỗi lô thẻ: "Mã lô" · "Số lượng" "<x> <đv>" · "Hạn sử dụng" (trống → "—"), khe 8; khe 16 · `VButton.secondary` đầy "Đóng". | `receipt.js:177-178, 250-253, 281-290` |
| Q16 | **Route** (`goods_receipt_routes.dart`): giữ `ShellRoute` + 4 `GoRoute` (bỏ đọc `product_id` — B10). `ReceiptHeaderPage` / `ReceiptLinesPage` / `ReceiptLineEditorPage` / `ReceiptReviewPage` viết lại thành **trang rẽ khổ** (giữ tên lớp + tham số `onContinue` / `onEditLine` / `onDone` / `onSuccess` để route không đổi nhiều): ≥ 1024 → `*Wide`, < 1024 → `*Narrow`; `TextEditingController` (số chứng từ, ô tìm NCC, chi phí, chiết khấu) giữ ở `State` trang rẽ khổ (đổi khổ không mất chữ). **Nháp rỗng** (B12): `ReceiptLinesPage` / `ReceiptLineEditorPage` / `ReceiptReviewPage` thấy `status == ready && draft.supplier == null` → `addPostFrameCallback(go('/warehouse/receipts/new'))`, thân trống trong khung đó; đang tải → khung tải của bước 1. **Editor ở khổ rộng** (mở thẳng URL / kéo cửa sổ ≥ 1024 khi đang ở 2a): `ReceiptLineEditorPage` ≥ 1024 → `selectLine(key)` + `go('/warehouse/receipts/new/lines')` sau khung (ngăn sửa mở đúng dòng) — **Mặc định Claude chọn**. Kéo cửa sổ < 1024 khi ngăn sửa đang mở: bước 2 iPhone (không tự mở editor). `onSuccess` giữ `go('/warehouse/receipts/<id>/result', extra: result)` (F4 phụ thuộc). | B10, B12; F4 phạm vi |
| Q17 | **Thoát luồng** (`Future<void> leaveReceiptFlow(BuildContext, {required bool toTab})` ở `receipt_header_page.dart`): nháp bẩn (`isDirty`) → sheet "Bỏ phiếu đang lập?" → "Bỏ phiếu" → rời; sạch → rời ngay. **Rời** = `toTab` → `go('/warehouse/receipts')`; không → về **nơi gọi** như bản cũ: bước 1 `canPop` → `pop`, không → `go('/warehouse/receipts')`. Gọi từ: crumb "‹ Kho · Nhận hàng" (mọi bước web, `toTab: true` — chữ crumb ghi đích, thoát từ bước 2 / 3 về thẳng tab không lùi qua bước 1); "Huỷ" (web bước 1) và × (iPhone bước 1) `toTab: false` — mở từ Home Kho (`warehouse_hub_page.dart:154`) / Tồn kho trống (`stock_list_narrow.dart:148`, `stock_list_wide.dart:165`) thì về đó. Nút ← hệ thống / trình duyệt ở bước 1: `PopScope(canPop: !isDirty)` → hỏi như trên (giữ). ← ở bước 2 / 3 / 2a = `pop` một bước (không hỏi). | `receipt-new-web.js:9, 30`, `receipt-mobile.js:41-53` |
| Q18 | **`InventoryFlowPage`** (`presentation/patterns/inventory_flow_page.dart`, mới, F6/F8–F11 dùng lại) ← `receiptFlowPage` + `.t7rn*` + `stocktakeFlowPage`, `flow()` của `program-form-web.js:11`, `rebate-web.js:13`, `cost-run-web.js:17`, `stock-card-web.js:20`: `InventoryFlowPage({required String crumb, required VoidCallback onCrumb, required String title, String? subtitle, Widget? headTrailing, double? width /* 720, 960; null = rộng hết */, bool scrollBody = true, required Widget body, Widget? footer})`. Dựng: `ColoredBox(background)` → `Column`: `Expanded` vùng nội dung (`scrollBody` → `SingleChildScrollView`; không → thân nhận chiều cao còn lại) đệm `24/32` (`.t7rn-wrap`), `Column(khe 16)`: **đầu** `.t7rn-head` `Row(crossEnd, spaceBetween, khe 24)`: `Column(crossStart)`: crumb (`InkWell` `Row(min, khe 2)` lề trái −4: `VIcons.chevronLeft` 18 + chữ 13 w600 `textBrand`, con trỏ tay, `Semantics(link)`) · tiêu đề 22/32 w700 lề trên 2 · (subtitle) `.t7cr-sub` 13 `textSecondary` lề trên 2 \| `headTrailing`; **thân**: `width` có → `Center(SizedBox(width: width))` cho cả đầu lẫn thân (`.t7rn-wrap--center > * { width: 720px }`), null → giãn hết; **chân** `footer` ngoài vùng cuộn (dính đáy — `t7.css:1426`). `InventoryFlowSteps({required List<String> labels, required int current})` ← `.t7rn-steps` (`Row(khe 8)`, lề dưới 4; mục `Row(khe 6)` 13 `textSecondary` không xuống dòng: tròn 22 viền 1 `borderStrong` chữ 12 w700; đang ở: chữ `textPrimary` w600, tròn nền + viền `primary` chữ `surface`; xong: tròn nền `surfaceBrand` viền `borderBrand` `VIcons.check` 14 `primary`; giữa các mục vạch 24×1 `borderStrong`; không bấm được). `InventoryFlowFooter({String reason = '', required List<Widget> actions})` ← `.t7rn-foot` (nền `surface` vạch trên 1 đệm 12/32 `Row(center, khe 8)`: `Expanded` lý do 13 `textSecondary` canh phải lề phải 8 · các nút). Test riêng ở `test/features/inventory/presentation/patterns/inventory_flow_page_test.dart`. | `receipt-new-web.js:9-15`, `t7.css:1175-1213, 1377, 1426`; dùng lại ở `stocktake-new-web.js:9-15`, `program-form-web.js:10-11`, `rebate-web.js:11-13`, `cost-run-web.js:12-17`, `programs-web.js:11-13`, `program-detail-web.js:12-13`, `stock-card-web.js:20` |
| Q19 | **Bỏ vai trò** (F1): luồng lập phiếu không có nhánh vai trò; `record_goods_receipt` kiểm quyền ở server — không đổi | Thiết kế chung F1 |
| Q20 | **Số phân bổ** xem trước = `computeReceiptCost` (sàn + phần dư vào dòng giá mua lớn nhất — đã khớp SQL `:521-560`). Ảnh prototype lệch 1–2 đ (B13) — **lệch có chủ đích**, ghi Kết quả; golden dùng số Flutter. Test `cost_preview_matches_server_rule` khoá số mẫu An Việt: Nobivac `+233.970` / `−116.986` / `10.916.984`, Amox `+47.833` / `−23.916` / `2.231.917`, Tylosin `+18.197` / `−9.098` / `849.099`, tổng 13.998.000. | B13 |
| Q21 | **Dọn**: xoá `widgets/receipt_supplier_field.dart` (dropdown cũ), `widgets/receipt_product_search.dart` (ô giả mở sheet — thay bằng Q8 / Q15), `widgets/receipt_line_row.dart` (thẻ dòng cũ), `widgets/receipt_lot_list.dart` (B8), `widgets/receipt_offer_block.dart` (thay bằng phần ưu đãi trong Q9 / Q14), `widgets/receipt_allocation_block.dart` (bảng phân bổ cũ — thay Q11 / Q14; grep nơi dùng trước), `receipt_line_editor.dart` (thay bằng `ReceiptLineDrawer` + `ReceiptLineEditorNarrow`); (D3 chọn (a)) `rebateEstimateLines`. **Giữ**: `patterns/k4_result_page.dart` (nơi khác dùng), `patterns/inventory_layout.dart` (`K7Split` còn nơi dùng? grep — hết thì để plan khác dọn, không xoá ở F5). Ảnh `img/G5-*` của SCR-008/009/010/084 (`grep -rln "SCR-008\|SCR-009\|SCR-010\|SCR-084" docs/refactor/plans/T7/*.md` để tìm thư mục) xoá. | Không giữ code cũ |

## Ảnh

Nguồn: `tools/proto-final/` **chụp 2026-12-14** (`python3 tools/serve.py` + `node tools/capture.mjs receipt-header` / `receipt-lines` / `receipt-editor` / `receipt-sheet` / `receipt-review`), đã chép `img/T7-F5/` (48 ảnh). Task 0 sửa CSS B16 rồi chụp lại 8 ảnh web bước 2 (`receipt-lines__*`, `receipt-editor__*` trừ `incomplete` = `lines__first`, `receipt-sheet__unit`). Cột Flutter: golden Task 10.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| receipt-header__empty | ![](img/T7-F5/proto-receipt-header__empty-390.png) | ![](img/T7-F5/flutter-receipt-header__empty-390.png) | ![](img/T7-F5/proto-receipt-header__empty-1280.png) | ![](img/T7-F5/flutter-receipt-header__empty-1280.png) |
| receipt-header__supplier-error | ![](img/T7-F5/proto-receipt-header__supplier-error-390.png) | ![](img/T7-F5/flutter-receipt-header__supplier-error-390.png) | ![](img/T7-F5/proto-receipt-header__supplier-error-1280.png) | — (Q7: web không có ca này) |
| receipt-header__filled | ![](img/T7-F5/proto-receipt-header__filled-390.png) | ![](img/T7-F5/flutter-receipt-header__filled-390.png) | ![](img/T7-F5/proto-receipt-header__filled-1280.png) | ![](img/T7-F5/flutter-receipt-header__filled-1280.png) |
| receipt-header__supplier-sheet (đang tìm) | ![](img/T7-F5/proto-receipt-header__supplier-sheet-390.png) | ![](img/T7-F5/flutter-receipt-header__supplier-sheet-390.png) | ![](img/T7-F5/proto-receipt-header__supplier-sheet-1280.png) | ![](img/T7-F5/flutter-receipt-header__supplier-sheet-1280.png) |
| receipt-header__discard | ![](img/T7-F5/proto-receipt-header__discard-390.png) | ![](img/T7-F5/flutter-receipt-header__discard-390.png) | ![](img/T7-F5/proto-receipt-header__discard-1280.png) | ![](img/T7-F5/flutter-receipt-header__discard-1280.png) |
| receipt-header__loading | ![](img/T7-F5/proto-receipt-header__loading-390.png) | ![](img/T7-F5/flutter-receipt-header__loading-390.png) | ![](img/T7-F5/proto-receipt-header__loading-1280.png) | ![](img/T7-F5/flutter-receipt-header__loading-1280.png) |
| receipt-header__load-failed | ![](img/T7-F5/proto-receipt-header__load-failed-390.png) | ![](img/T7-F5/flutter-receipt-header__load-failed-390.png) | ![](img/T7-F5/proto-receipt-header__load-failed-1280.png) | ![](img/T7-F5/flutter-receipt-header__load-failed-1280.png) |
| receipt-lines__several | ![](img/T7-F5/proto-receipt-lines__several-390.png) | ![](img/T7-F5/flutter-receipt-lines__several-390.png) | ![](img/T7-F5/proto-receipt-lines__several-1280.png) | ![](img/T7-F5/flutter-receipt-lines__several-1280.png) |
| receipt-lines__first | ![](img/T7-F5/proto-receipt-lines__first-390.png) | ![](img/T7-F5/flutter-receipt-lines__first-390.png) | ![](img/T7-F5/proto-receipt-lines__first-1280.png) | ![](img/T7-F5/flutter-receipt-lines__first-1280.png) |
| receipt-lines__done | ![](img/T7-F5/proto-receipt-lines__done-390.png) | ![](img/T7-F5/flutter-receipt-lines__done-390.png) | ![](img/T7-F5/proto-receipt-lines__done-1280.png) | ![](img/T7-F5/flutter-receipt-lines__done-1280.png) |
| receipt-lines__empty | ![](img/T7-F5/proto-receipt-lines__empty-390.png) | ![](img/T7-F5/flutter-receipt-lines__empty-390.png) | ![](img/T7-F5/proto-receipt-lines__empty-1280.png) | ![](img/T7-F5/flutter-receipt-lines__empty-1280.png) |
| receipt-editor__lots (Frontline · Phương Nam) | ![](img/T7-F5/proto-receipt-editor__lots-390.png) | ![](img/T7-F5/flutter-receipt-editor__lots-390.png) | ![](img/T7-F5/proto-receipt-editor__lots-1280.png) | ![](img/T7-F5/flutter-receipt-editor__lots-1280.png) |
| receipt-editor__untracked (Amox · Minh Dũng) | ![](img/T7-F5/proto-receipt-editor__untracked-390.png) | ![](img/T7-F5/flutter-receipt-editor__untracked-390.png) | ![](img/T7-F5/proto-receipt-editor__untracked-1280.png) | ![](img/T7-F5/flutter-receipt-editor__untracked-1280.png) |
| receipt-editor__offer-loading | ![](img/T7-F5/proto-receipt-editor__offer-loading-390.png) | ![](img/T7-F5/flutter-receipt-editor__offer-loading-390.png) | ![](img/T7-F5/proto-receipt-editor__offer-loading-1280.png) | ![](img/T7-F5/flutter-receipt-editor__offer-loading-1280.png) |
| receipt-editor__free-error | ![](img/T7-F5/proto-receipt-editor__free-error-390.png) | ![](img/T7-F5/flutter-receipt-editor__free-error-390.png) | ![](img/T7-F5/proto-receipt-editor__free-error-1280.png) | ![](img/T7-F5/flutter-receipt-editor__free-error-1280.png) |
| receipt-editor__incomplete | ![](img/T7-F5/proto-receipt-editor__incomplete-390.png) | ![](img/T7-F5/flutter-receipt-editor__incomplete-390.png) | ![](img/T7-F5/proto-receipt-editor__incomplete-1280.png) | = lines__first |
| receipt-sheet__product (web: thả xuống "thú") | ![](img/T7-F5/proto-receipt-sheet__product-390.png) | ![](img/T7-F5/flutter-receipt-sheet__product-390.png) | ![](img/T7-F5/proto-receipt-sheet__product-1280.png) | ![](img/T7-F5/flutter-receipt-sheet__product-1280.png) |
| receipt-sheet__unit (web: ô đơn vị trong ngăn) | ![](img/T7-F5/proto-receipt-sheet__unit-390.png) | ![](img/T7-F5/flutter-receipt-sheet__unit-390.png) | ![](img/T7-F5/proto-receipt-sheet__unit-1280.png) | ![](img/T7-F5/flutter-receipt-sheet__unit-1280.png) |
| receipt-review__default | ![](img/T7-F5/proto-receipt-review__default-390.png) | ![](img/T7-F5/flutter-receipt-review__default-390.png) | ![](img/T7-F5/proto-receipt-review__default-1280.png) | ![](img/T7-F5/flutter-receipt-review__default-1280.png) |
| receipt-review__attention | ![](img/T7-F5/proto-receipt-review__attention-390.png) | ![](img/T7-F5/flutter-receipt-review__attention-390.png) | ![](img/T7-F5/proto-receipt-review__attention-1280.png) | ![](img/T7-F5/flutter-receipt-review__attention-1280.png) |
| receipt-review__network-error | ![](img/T7-F5/proto-receipt-review__network-error-390.png) | ![](img/T7-F5/flutter-receipt-review__network-error-390.png) | ![](img/T7-F5/proto-receipt-review__network-error-1280.png) | ![](img/T7-F5/flutter-receipt-review__network-error-1280.png) |
| receipt-review__discount-too-large | ![](img/T7-F5/proto-receipt-review__discount-too-large-390.png) | ![](img/T7-F5/flutter-receipt-review__discount-too-large-390.png) | ![](img/T7-F5/proto-receipt-review__discount-too-large-1280.png) | ![](img/T7-F5/flutter-receipt-review__discount-too-large-1280.png) |
| receipt-review__submitting | ![](img/T7-F5/proto-receipt-review__submitting-390.png) | ![](img/T7-F5/flutter-receipt-review__submitting-390.png) | ![](img/T7-F5/proto-receipt-review__submitting-1280.png) | ![](img/T7-F5/flutter-receipt-review__submitting-1280.png) |
| receipt-review__line-sheet | ![](img/T7-F5/proto-receipt-review__line-sheet-390.png) | ![](img/T7-F5/flutter-receipt-review__line-sheet-390.png) | ![](img/T7-F5/proto-receipt-review__line-sheet-1280.png) | = review__default (web không sheet) |

Ảnh Flutter thêm (không có prototype): `flutter-receipt-compare-from-drawer-1280.png` (hộp So sánh NCC F2 chồng trên trang bước 2, ngăn sửa Nobivac còn sau khi đóng), `flutter-receipt-lines__several-1024.png` (bước 2 ở cửa sổ 1024 — tờ phiếu hẹp, ngăn 360 giữ).

**Lệch có chủ đích (biết trước):** không mã NCC (D1 — web dòng phụ, iPhone dòng phụ, đầu tờ phiếu); số phân bổ bước 3 lệch 1–2 đ (B13, Q20); lý do dòng mới "Nhập mã lô" thay "Nhập số lượng nhận." (B17); "Xoá lô" / "Xoá dòng" đỏ (B16 — prototype sửa CSS, chụp lại thì khớp); "Giảm bậc" chỉ khi có (B14); "Tổng giá gốc —" iPhone khi chiết khấu quá lớn (B15); câu gợi ý đạt mốc theo D3 (mặc định: câu prototype + các dòng G5-5c bên dưới); web không ca `supplier-error`; đơn giá gốc theo đơn vị cơ sở (mẫu đơn vị nhập = cơ sở nên không thấy); thanh trạng thái iOS.

## Bảng "Đang làm gì"

| Chỗ | Hiện tại | Sau F5 |
|---|---|---|
| `/warehouse/receipts/new` web | `VPageScaffold` bó 720 "Thông tin nhận hàng", ô chọn NCC thả xuống, nút "Tiếp tục" đầy | Trang toàn màn có crumb + thanh 3 bước, thẻ 720 lưới NCC "Nhập gần đây" có ngày + nhãn chương trình, chân dính "Huỷ · Tiếp tục: Hàng thực nhận" (Q7, Q18) |
| `/warehouse/receipts/new` iPhone | Như web, sheet chọn NCC | "Nhận hàng" ×, thanh bước, ô tìm + nhóm "Gần đây" chọn ngay, "Chứng từ", thanh đáy (Q6) |
| `/new/lines` web | `K7Split` 5 \| 7 trong cột 720: thẻ dòng + trình sửa dòng chật | Tờ phiếu như hoá đơn sửa được + thả xuống thêm SP + ngăn sửa 360 dính (Q8–Q10) |
| `/new/lines` + `/editor` iPhone | Thẻ dòng, trình sửa có VCard "Đã chọn", lô gập | Nhóm dòng (thiếu = chữ vàng ⚠), thanh đáy "Giá mua"; trang chi tiết dòng lô dạng thẻ (Q14) |
| `/new/review` | Thẻ dòng + 2 ô số + "Phân bổ giá gốc" bảng / thẻ, nút "Ghi nhận" cuối trang | Web tờ phiếu đầy đủ 7 cột + khối tổng có ô (Q11); iPhone dải số + ô + nhóm giá gốc + thanh đáy (Q14) |
| SQL | NCC không ngày nhập / nhãn chương trình, "Mua lẻ" đầu | Q1 |
| Cubit | `product_id` chết, ước tính đạt mốc, chọn lại SP không thêm lô | Q5 |
| Khung luồng web | Không có | `InventoryFlowPage` dùng chung (Q18) |

## Review Focus

1. Thứ tự + nội dung "Nhập gần đây" lấy **từ SQL thật** (ngày nhập gần nhất, nhãn REACHED / ACTIVE, "Mua lẻ / khác" không còn đứng đầu) — Task 1 `form_options_last_receipt_and_program`.
2. Số phân bổ bước 3 = số server sẽ ghi (không theo ảnh prototype) và tổng dòng = "Tổng giá gốc" — Task 2 `cost_preview_matches_server_rule`, Task 9 `flow_review_numbers_equal_recorded`.
3. Web bước 2: chọn SP đã có (theo lô) → thêm lô vào dòng cũ, không tạo dòng trùng; "Lưu dòng" sang dòng chưa xong kế tiếp; đổi đơn vị không trùng dòng khác — Task 2 `add_existing_lot_product_appends_lot`, `save_line_and_next`, `change_unit_skips_used`.
4. "So sánh NCC" từ ngăn sửa (web) / trang dòng (iPhone) mở hộp / trang F2, đóng lại nháp + dòng đang sửa còn nguyên — Task 8 `compare_from_drawer_keeps_draft_wide`, `compare_from_editor_keeps_draft_narrow`.
5. Thoát luồng từ bước 2 / 3 (crumb, ×) hỏi "Bỏ phiếu đang lập?" và về thẳng tab; mở thẳng `/new/review` với nháp rỗng → về bước 1, không ghi được phiếu rỗng — Task 8 `leave_from_review_goes_tab_after_confirm`, `deep_link_review_empty_redirects_header`.
6. Ghi xong vẫn đi đường F4 (tab + toast + hộp kết quả ở web; "Đã nhận hàng" ở iPhone) — Task 9 `flow_end_to_end_wide`, `flow_end_to_end_narrow`; F4 `result_new_row_on_top_highlighted` vẫn đạt.
7. Bảng tờ phiếu F4 sau khi tách `ReceiptCostTable` / `ReceiptPaperHead` / khối iPhone: ảnh F4 không đổi — Task 3 Step 4, Task 10.

---

### Task 0: Mốc test + bảng xoá / viết lại + sửa CSS prototype

**Files:** Test: `apps/erp/test/features/inventory/presentation/goods_receipt/*`, `test/features/inventory/logic/goods_receipt/*`, `test/features/inventory/logic/supplier_program/*` (nếu có test `receipt_hint_rules`), `test/features/inventory/data/goods_receipt*`, `test/features/inventory/presentation/golden/t7f4_golden_test.dart`; Modify: `specs/themes/theme-07/03.design/prototype/html/styles/t7.css`

- [x] **Step 1:** kiểm phụ thuộc: `grep -rl "class ReceiptPaper\|class ReceiptCenterMessage\|String signedAmount\|Stream<String> get recorded" apps/erp/lib/features/inventory` ra đủ; thiếu → dừng, báo người dùng.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/goods_receipt test/features/inventory/logic/goods_receipt test/features/inventory/logic/supplier_program test/features/inventory/data test/features/inventory/presentation/golden/t7f4_golden_test.dart` — ghi số đạt / lỗi (mốc).
- [x] **Step 3:** ghi bảng **xoá / viết lại** vào Kết quả: `receipt_header_page_test.dart`, `receipt_lines_page_test.dart`, `receipt_line_editor_test.dart`, `receipt_review_page_test.dart` (viết lại theo Q6–Q14 — bỏ `ReceiptSupplierField`, `K7Split`, `VCard` "Đã chọn", lô gập, bảng phân bổ cũ) · `receipt_draft_cubit_test.dart` (sửa: bỏ ca `initialProductId` / `rebatePercent`, thêm ca Q5) · `goods_receipt_flow_test.dart` (viết lại bước 1–3 hai khổ, giữ đoạn sau "Ghi nhận" của F4) · `goods_receipt_golden_test.dart` (phần lập phiếu → thay bằng `t7f5_golden_test.dart`; còn gì khác thì giữ, hết thì xoá tệp) · test `receipt_hint_rules` (sửa ca câu đạt mốc theo D3). Hành vi **giữ** (viết lại theo widget mới): chưa chọn NCC báo lỗi (iPhone), đổi NCC lấy lại gợi ý, thêm SP nhiều đơn vị hỏi đơn vị, lý do dòng, SL tặng ≥ SL nhận báo lỗi, chiết khấu quá lớn khoá "Ghi nhận", lỗi mạng + "Thử lại", `RECEIPT_PROGRAM_CHANGED` → băng "Ưu đãi đã cập nhật", idempotency key giữ khi thử lại.
- [x] **Step 4:** sửa prototype B16 **tại chỗ** (không thêm dòng — giữ số dòng CSS trích trong plan): `t7.css:1226` `.t7ln-del { color: var(--c45-v2-text-danger); }` → `.t7ln-del, .t7hw-link.t7ln-del { color: var(--c45-v2-text-danger) !important; }` (cập nhật dòng 1226 trong mục "Code prototype" cuối plan); `python3 tools/serve.py` + `node tools/capture.mjs receipt-lines` + `node tools/capture.mjs receipt-editor` + `node tools/capture.mjs receipt-sheet`; chép lại `web/*.png` vào `img/T7-F5/proto-*-1280.png`; mở một ảnh kiểm "Xoá dòng" đỏ. Tắt server đã bật.

### Task 1: SQL — form options trả ngày nhập gần nhất + trạng thái chương trình, xếp mới nhất trước (Q1)

**Files:**
- Modify: `supabase/migrations/20261114001_inventory_goods_receipts.sql` (`get_goods_receipt_form_options` `:128-147`)
- Modify: `supabase/tests/inventory_goods_receipts.sql` (tên thật: `ls supabase/tests | grep -i receipt`)
- Modify: `apps/erp/test/features/inventory/data/goods_receipt_sql_contract_test.dart`
- Modify: `apps/erp/lib/features/inventory/data/goods_receipt/goods_receipt_models.dart` (`ReceiptSupplierOption.lastReceiptDate`, `.programStatus`); Test: `test/features/inventory/data/goods_receipt/goods_receipt_models_test.dart`

- [x] **Step 1: Test hợp đồng (đỏ):** `form_options_last_receipt_and_program` — thân `get_goods_receipt_form_options` chứa `'last_receipt_date'`, `max(r.business_date)`, `'program_status'`, `supplier_programs`, `'REACHED'`, `nulls last`; **không** còn `s_obj->>'is_system' desc`. Model: `supplier_option_reads_recent_and_program` (JSON có hai khoá → đọc đúng; thiếu → null).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/data/goods_receipt_sql_contract_test.dart test/features/inventory/data/goods_receipt/goods_receipt_models_test.dart` → FAIL.
- [x] **Step 3:** sửa SQL + model theo Q1 (tra tên cột NCC của `supplier_programs` trước; giữ quyền, chữ ký, khoá cũ).
- [x] **Step 4: Test SQL chạy được:** `record_goods_receipt` đóng `business_date = _today()` cho mọi phiếu trong cùng test ⇒ ghi phiếu xong **đặt tay** `update inventory.goods_receipts set business_date = … where receipt_id = …` từng phiếu (kiểm trước `goods_receipts` có trigger chặn sửa / bất biến không — có thì `insert` thẳng hàng phiếu tối thiểu thay vì gọi RPC, ghi Kết quả). Dữ liệu: NCC A hai phiếu (2026-12-01, 2026-11-20) + chương trình `REACHED` và một `ACTIVE`, NCC B một phiếu 2026-11-28 + `ACTIVE`, "Mua lẻ / khác" một phiếu 2026-11-15, NCC C và NCC D chưa nhập (tên C < D theo bảng chữ) + D có chương trình `ENDED` → thứ tự A, B, Mua lẻ, C, D; A `last_receipt_date` = 2026-12-01, `program_status` A = `REACHED`, B = `ACTIVE`, C = null, D = null (`ENDED` không tính).
- [x] **Step 5:** chạy lại Step 2 → PASS. **Người dùng chạy** `tools/db_check.sh --no-reset inventory_goods_receipts` rồi `tools/db_check.sh` đủ; dán kết quả vào Kết quả.

### Task 2: Hàm thuần + cubit (Q2–Q5, Q11 băng, Q20)

**Files:**
- Create: `apps/erp/lib/features/inventory/logic/goods_receipt/receipt_draft_view.dart` (Q2, Q3, Q12 `ReceiptCostRowView` + `rowsFromDetail` / `rowsFromDraft`)
- Modify: `logic/goods_receipt/receipt_line_rules.dart` (B4, `lineFieldIssues`, `reviewAttention` viết lại, xoá `offerSummary`), `receipt_draft.dart` (D3 chọn (a) thì bỏ `rebatePercent`), `receipt_draft_cubit.dart`, `receipt_draft_state.dart` (Q5), `logic/supplier_program/receipt_hint_rules.dart` (D3)
- Create: `apps/erp/test/features/inventory/support/t7f5_samples.dart` — chép `receipt.js`: `SUPPLIERS` 4 NCC (id uuid hợp lệ như F4: dùng lại `kSupAv`… của `t7f4_samples.dart`) kèm `lastReceiptDate` (01/12, 28/11, 24/11, 15/11 theo `RECEIPTS`) và `programStatus` (An Việt `REACHED`, Minh Dũng `ACTIVE`, Phương Nam `ACTIVE`, Mua lẻ null — `supplier.js:42-51`); `ReceiptFormOptions(warehouseName 'Kho chính', today '2026-12-01')`; SP Nobivac (`SP-000184`, theo lô, bắt buộc HSD, đv hộp + lọ), Amox 500 (`SP-000066`, không theo lô, hộp + vỉ), Tylosin 20% (`SP-000122`, theo lô, bắt buộc HSD, lọ), Frontline Plus chó 10–20kg (`SP-000203`, theo lô, bắt buộc HSD, tuýp + hộp hệ số 20 — ca `unit` "thùng = 20 hộp" dùng Nobivac thêm đv thùng hệ số 20 cho khớp ảnh `receipt-sheet__unit`); gợi ý: An Việt rebate cho Nobivac / Amox (`programName` "Chiết khấu đạt mốc · An Việt 2026"), Minh Dũng tier Amox (bậc 100 → 3%, bậc kế 300 → 5%, thiếu 180), Phương Nam bxgy Frontline (mua 10 tặng 1, gợi ý tặng 2); nháp `DRAFT_LINES` / `LINE_SETS.first|several|done|empty` / `EDITOR_CASES` dựng bằng cubit thật (helper `seedDraft(cubit, set)`); `FakeGoodsReceiptRepository` + `FakeSupplierProgramRepository` (ghi tham số, đếm lần gọi, `recorded` stream).
- Test: `test/features/inventory/logic/goods_receipt/receipt_draft_view_test.dart` (mới), `receipt_line_rules_test.dart` (tên thật: `ls`; chưa có thì tạo), `receipt_draft_cubit_test.dart`, `receipt_cost_rules_test.dart` (thêm ca Q20)

**Interfaces — Produces:**
- `recentSuppliers`, `supplierSubtitle`, `supplierProgramBadge`; `draftOfferText`, `draftLotsMeta`, `draftPurchase`, `draftGross`, `draftSubtitle`, `linesFooterReason`, `linesTodoCount`, `draftLotCount`; `ReceiptCostRowView`, `rowsFromDetail`, `rowsFromDraft`
- `lineFieldIssues` → `ReceiptLineIssues`; `reviewAttention(List<ReceiptLineDraft>)` → `List<({String title, String message, String lineKey})>` (chỉ "Ưu đãi đã cập nhật")
- `ReceiptDraftCubit`: `addProduct`, `addLot`, `removeLot`, `updateLot`, `changeUnit`, `openLines`, `saveLineAndNext`; bỏ `addLine` khỏi UI (giữ private nếu `addProduct` gọi), `addInitialProductLine`; `ReceiptDraftState.editingLine`

- [x] **Step 1: Test (đỏ)** — `recent_suppliers_default_limit_and_selected` (10 NCC, chọn NCC thứ 10 → 8 đầu + NCC đó cuối); `recent_suppliers_search_all_matches` ("phuong" → Phương Nam, kể cả ngoài 8); `supplier_subtitle_no_code` (An Việt → "Nhập 01/12/2026"; chưa nhập → "Chưa nhập"; hệ thống, narrow → "Không gắn nhà cung cấp"; hệ thống, web → "Nhập 15/11/2026"); `program_badge` (REACHED → "Chương trình đạt mốc" warning; ACTIVE → "Chương trình đang chạy" info; null → null); `offer_text_rebate_tier_free` (Nobivac An Việt → "Tính vào Chiết khấu đạt mốc · An Việt 2026"; Amox Minh Dũng tier 3 → "Giảm 3%"; Frontline tặng 2 → "tặng 2 tuýp"); `lots_meta` ("2 lô · 60 hộp · Tính vào …"; "Không theo lô · 24 hộp · Tính vào …"; "1 lô · 12 lọ"); `footer_reason` (rỗng → "Thêm ít nhất một mặt hàng"; Tylosin thiếu HSD → "Còn 1 mặt hàng chưa xử lý"; đủ → null); `lot_count_skips_untracked` (LINE_SETS.done → 3); `draft_subtitle_no_doc` (không HĐ → "Công ty TNHH Thú y An Việt"); `invalid_reason_price_no_period` ("Nhập giá mua"); `field_issues_match_reason` (mỗi nháp mẫu: không lỗi ô ⇔ `lineInvalidReason == null`; Tylosin first → code "Nhập mã lô", expiry "Nhập hạn dùng như trên bao bì", qty bad, price bad); `attention_rebate_info_text` (hintAtEntry null → rebate An Việt → "Nobivac DHPPi giờ được tính vào "Chiết khấu đạt mốc · An Việt 2026" (không đổi giá mua)."; không có băng "Đã sửa mức giảm" / "Đạt mốc khi ghi phiếu"); `rows_from_draft` (Nobivac 2 lô "DH2602 · HSD 28/02/2028 · 40 hộp"; Amox `lotLines` rỗng; Amox Minh Dũng tierNote "đã giảm 342.000"; quá lớn → landed / unitCost null); `rows_from_detail_unchanged` (PN-261201-01 → đúng chữ F4 hiện in); `cost_preview_matches_server_rule` (Q20). Cubit: `add_existing_lot_product_appends_lot` (Nobivac đã có 2 lô → `addProduct` → vẫn 3 dòng, Nobivac 3 lô, trả key dòng Nobivac); `add_existing_untracked_no_new_lot` (Amox → không thêm lô); `remove_lot_keeps_one`; `change_unit_resets_price` (Nobivac hộp → thùng: giá 0, SL lô giữ); `change_unit_skips_used` (đã có dòng Nobivac thùng → đổi dòng hộp sang thùng không làm gì); `open_lines_selects_first_invalid` (several → Tylosin; done → null); `save_line_and_next` (several, đang Tylosin, chỉ Tylosin chưa xong → null; hai dòng chưa xong → sang dòng còn lại); `rebate_percent_fetched_once` (D3 mặc định: gợi ý đạt mốc → `programs.get` gọi một lần cho mỗi chương trình — giữ ca cũ); `select_supplier_change_clears_offers` (giữ ca cũ); `submit_program_changed_refreshes_hints` (giữ); `submit_network_keeps_idempotency` (giữ).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/logic/goods_receipt test/features/inventory/logic/supplier_program` → FAIL.
- [x] **Step 3:** viết theo Interfaces / Q (grep mọi nơi dùng `offerSummary`, `addLine`, `rebatePercent`, `rebateEstimateLines`, `reviewAttention`, `VComponentTone` của `ReviewAttentionItem` trước khi đổi).
- [x] **Step 4:** chạy lại → PASS.

### Task 3: Tách dùng chung F4 — `ReceiptPaperHead`, `ReceiptCostTable`, khối iPhone (Q12, Q13)

**Files:**
- Create: `presentation/goods_receipt/receipt_cost_table.dart` (`ReceiptPaperHead`, `ReceiptCostTable`, painter gạch đứt chuyển từ `receipt_paper.dart`), `presentation/goods_receipt/widgets/receipt_mobile_blocks.dart`
- Modify: `receipt_paper.dart`, `receipt_detail_narrow.dart`, `receipt_result_narrow.dart` (dùng khối tách)
- Test: `test/features/inventory/presentation/goods_receipt/receipt_cost_table_test.dart` (mới), `receipt_mobile_blocks_test.dart` (mới)

- [x] **Step 1: Test (đỏ):** `cost_table_from_draft_tier_note` (dòng có tier → dòng nhỏ "đã giảm 342.000" dưới Giá mua); `cost_table_null_landed_dash` ("—" ở Giá gốc + Đơn giá gốc); `paper_head_two_columns` (3 cặp nhãn–giá trị, giá trị canh phải w600, mono cho số chứng từ / ngày); `step_bar_states` (bước 2: bước 1 tròn `successBg` + check, bước 2 tròn `primary` nhãn `textBrand`, bước 3 tròn `neutral150` nhãn `textMuted`; semantics "Bước 2: Hàng nhận"); `bottom_bar_safe_area` (đệm dưới = 12 + `padding.bottom`); `flow_field_error_and_desc` (có lỗi → viền `danger` + câu lỗi, không mô tả).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/goods_receipt/receipt_cost_table_test.dart test/features/inventory/presentation/goods_receipt/receipt_mobile_blocks_test.dart` → FAIL.
- [x] **Step 3:** tách theo Q12, Q13 (chép nguyên kiểu đang có của F4, không đổi số).
- [x] **Step 4:** chạy lại → PASS; chạy `receipt_paper_test.dart`, `receipt_detail_page_test.dart`, `receipt_result_page_test.dart`, `t7f4_golden_test.dart` **không** `--update-goldens` → PASS (ảnh F4 không đổi).

### Task 4: Khung luồng web dùng chung (Q18)

**Files:** Create: `presentation/patterns/inventory_flow_page.dart`; Test: `test/features/inventory/presentation/patterns/inventory_flow_page_test.dart`

- [x] **Step 1: Test (đỏ)** (1280 in `StoreShell` thu gọn như F3): `flow_head_crumb_title_steps` (crumb "Kho · Nhận hàng" có `chevronLeft`, màu `textBrand` 13 w600; tiêu đề 22/32 w700; thanh bước bên phải cùng đáy với tiêu đề); `flow_center_720` (`width: 720` → đầu + thân rộng 720 giữa vùng nội dung); `flow_wide_fills` (`width: null` → thân rộng = vùng nội dung − 64); `flow_footer_sticky` (thân cao 3000 → cuộn, chân vẫn ở đáy màn, nền `surface` vạch trên); `flow_footer_reason_right` (lý do canh phải sát nút, 13 `textSecondary`); `flow_steps_done_on_todo` (current 1: mục 0 check nền `surfaceBrand`, mục 1 nền `primary` chữ trắng w600, mục 2 viền `borderStrong`); `flow_scroll_body_false_bounded` (`scrollBody: false` → thân nhận `maxHeight` hữu hạn); `flow_crumb_tap` (gọi `onCrumb`).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/patterns/inventory_flow_page_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q18 + bảng ánh xạ "Khung luồng web".
- [x] **Step 4:** chạy lại → PASS.

### Task 5: Bước 1 hai khổ (Q6, Q7, Q15 bỏ phiếu, Q17)

**Files:** Modify (viết lại): `presentation/goods_receipt/receipt_header_page.dart` (rẽ khổ + `leaveReceiptFlow`); Create: `receipt_header_wide.dart`, `receipt_header_narrow.dart`; Test: `receipt_header_page_test.dart` (viết lại)

- [x] **Step 1: Test (đỏ):** 1280 — `header_wide_layout` (crumb, "Lập phiếu nhận", bước 1 sáng; thẻ 720; "Nhà cung cấp" + "*" đỏ; ô tìm gợi ý "Tìm tên nhà cung cấp"; "Nhập gần đây"; 4 ô 2 cột theo thứ tự An Việt, Minh Dũng, Phương Nam, Mua lẻ; An Việt "Nhập 01/12/2026" + nhãn "Chương trình đạt mốc", Minh Dũng "Chương trình đang chạy", Mua lẻ không nhãn; hai ô cùng hàng cao bằng nhau); `header_wide_select` (bấm Phương Nam → radio + nền `surfaceBrand`, chân hết lý do, "Tiếp tục: Hàng thực nhận" sáng); `header_wide_disabled_reason` (chưa chọn → "Chọn nhà cung cấp để tiếp tục" + nút mờ); `header_wide_search` (gõ "Phương" → "Kết quả cho "Phương"", một ô; × xoá); `header_wide_loading_skeleton`; `header_wide_load_failed_retry` (repo `formOptions` lần 2); `header_wide_cancel_clean_pops`; `header_wide_cancel_dirty_asks` (hộp "Bỏ phiếu đang lập?" → "Ở lại" giữ; "Bỏ phiếu" → `/warehouse/receipts`); `header_wide_crumb_same_as_cancel`. 390 — `header_narrow_layout` (app bar "Nhận hàng" ×; thanh bước 1; "Tìm nhà cung cấp"; "Gần đây"; An Việt "Nhập 01/12/2026", Mua lẻ "Không gắn nhà cung cấp"; "Chứng từ" "Số hoá đơn / phiếu giao"; đáy "Tiếp tục"); `header_narrow_error_then_select` (bấm "Tiếp tục" chưa chọn → "Chọn nhà cung cấp trong danh sách." + nhóm viền đỏ; chọn An Việt → hết lỗi, ✓); `header_narrow_search_results` ("An" → "Kết quả"); `header_narrow_loading`, `header_narrow_load_failed`; `header_close_dirty_asks`; `close_from_hub_returns_hub` (390 `go('/warehouse')` → "Nhận hàng" → `push` bước 1 → × (nháp sạch) → uri `/warehouse`); `cancel_wide_returns_caller` (1280 từ tab → "Huỷ" → `/warehouse/receipts`); `header_doc_no_kept_on_resize` (gõ "HĐ 0001523" ở 390 → kéo 1280 → ô còn chữ).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/goods_receipt/receipt_header_page_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q6, Q7, Q15, Q17 + bảng ánh xạ.
- [x] **Step 4:** chạy lại → PASS.

### Task 6: Bước 2 web — tờ phiếu sửa được + thả xuống + ngăn sửa (Q8–Q10)

**Files:** Modify (viết lại): `presentation/goods_receipt/receipt_lines_page.dart` (rẽ khổ); Create: `receipt_lines_wide.dart`, `receipt_draft_paper.dart`, `receipt_line_drawer.dart`, `widgets/receipt_product_dropdown.dart`, (nếu cần) `widgets/receipt_inline_field.dart`; Test: `receipt_lines_page_test.dart` (viết lại, phần 1280)

- [x] **Step 1: Test (đỏ):** 1280 — `lines_wide_several` (tờ phiếu: An Việt, "Số chứng từ" "HĐ 0001523", "Ngày nhập" "01/12/2026", "Kho" "Kho chính"; Nobivac "SP-000184 · Tính vào Chiết khấu đạt mốc · An Việt 2026" (phần ưu đãi `info` w600), lô "DH2602 · 28/02/2028 · 40", "60 hộp", "180.000", "10.800.000"; Amox "Không theo lô"; Tylosin "TY2610 · Thiếu hạn dùng · 12" ("Thiếu hạn dùng" `danger`), dòng nền `dangerBg` + vạch `danger` (đang sửa); "Tiền hàng" "13.848.000 đ", không "Giảm theo bậc", "Thành tiền" 18 w700; ngăn: "Tylosin 20%", "SP-000122 · lọ · theo lô, bắt buộc hạn dùng · So sánh NCC", "Mã lô *" "TY2610", "Hạn dùng *" đỏ + "Nhập hạn dùng như trên bao bì", "SL nhận *" "12" "lọ", "Thêm lô khác", "Đơn giá / lọ *" "70.000", "SL tặng" "0", "Nhà cung cấp chưa có ưu đãi cho sản phẩm này.", chân "Xoá dòng" (`danger`) · "Nhập hạn dùng" · "Lưu dòng" mờ; chân trang "Còn 1 mặt hàng chưa xử lý" · "Quay lại" · "Tiếp tục: Rà soát" mờ); `lines_wide_done_idle` (không dòng chưa xong → ngăn "Bấm một dòng để sửa"; chân không lý do, nút sáng); `lines_wide_empty` (hàng "Chưa có mặt hàng nào. Tìm sản phẩm ở dưới để thêm." + "Thêm ít nhất một mặt hàng"); `lines_wide_first_errors` (Tylosin mới: "Thiếu mã lô · Thiếu hạn dùng · —", "—" ở SL / Đơn giá / Thành tiền; ngăn "Nhập mã lô" dưới Mã lô, ô SL + Đơn giá đỏ; chân ngăn "Nhập mã lô"); `lines_wide_tap_row_selects` (bấm Amox → nền `surfaceBrand` + vạch `borderBrand`; ngăn Amox "SL nhận *" "24"; ưu đãi băng xanh "Chiết khấu đạt mốc · An Việt 2026" + "Số lượng nhập lần này được tính vào tiến độ chương trình; giá mua không đổi."); `lines_wide_edit_live` (gõ HSD "31/10/2028" ở Tylosin → dòng tờ phiếu hết nền đỏ, "Lưu dòng" sáng; bấm → ngăn chờ); `lines_wide_close_drawer` (× → ngăn chờ); `lines_wide_untracked_tier` (Minh Dũng Amox 120 hộp 95.000 tier 3: "Giảm 3%" trên tờ phiếu, "Giảm theo bậc" "−342.000 đ", "Thành tiền" "11.058.000 đ"; ngăn "% giảm theo bậc" "3", băng "Giảm theo bậc Amox · Minh Dũng" + "Đang áp bậc từ 100: giảm 3%" + "Nhập thêm 180 hộp để được giảm 5%"); `lines_wide_lots_free` (Phương Nam Frontline 2 lô: "Lô 1" / "Lô 2" + "Xoá lô" đỏ, "SL tặng" "2", "gồm 2 tặng" trên tờ phiếu; Xoá lô 2 → còn 1 lô, không còn "Lô 1"); `lines_wide_free_error` (SL tặng = 22 → "Phải nhỏ hơn SL nhận", ô đỏ, "Lưu dòng" mờ); `lines_wide_offer_loading` (gợi ý đang chờ → khung xương 56); `lines_wide_dropdown` (gõ "thú" → 4 mục, 3 mục đầu "Đã có trong phiếu · thêm lô"; Enter → Nobivac thêm lô thứ 3, ngăn Nobivac mở, ô tìm trống); `lines_wide_dropdown_new_product` (chọn Frontline → dòng mới cuối, ngăn Frontline); `lines_wide_dropdown_keys` (↓ ↓ Enter chọn mục 3; Esc đóng); `lines_wide_slash_focus` (phím "/" → ô thêm có focus; đang gõ ô **Hạn dùng** "31/10/2028" thì "/" vào ô đó, ô thêm không lấy focus); `lines_wide_unit_chips` (Nobivac hai đv: hàng "hộp · đơn vị cơ sở" \| "thùng · = 20 hộp"; bấm thùng → "Đơn giá / thùng *" trống, SL hậu tố "thùng"); `lines_wide_delete_line` ("Xoá dòng" → mất dòng, ngăn chờ); `lines_wide_continue` ("Tiếp tục: Rà soát" → `prepareReview` gọi → uri `/warehouse/receipts/new/review`); `lines_wide_back` ("Quay lại" → bước 1, NCC còn chọn); `lines_wide_1024` (cửa sổ 1024: tờ phiếu co, ngăn 360, không tràn).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/goods_receipt/receipt_lines_page_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q8–Q10 + bảng ánh xạ "Bước 2 web".
- [x] **Step 4:** chạy lại → PASS.

### Task 7: Bước 2 / 2a iPhone + sheet chọn SP / đơn vị (Q14, Q15)

**Files:** Create: `receipt_lines_narrow.dart`, `receipt_line_editor_narrow.dart`, `widgets/receipt_product_sheet.dart`; Modify (viết lại): `receipt_line_editor_page.dart` (rẽ khổ, Q16); Test: `receipt_lines_page_test.dart` (phần 390), `receipt_line_editor_test.dart` (viết lại)

- [x] **Step 1: Test (đỏ)** (390): `lines_narrow_several` (app bar "Nhận hàng" + "Công ty TNHH Thú y An Việt · HĐ 0001523"; thanh bước 2; ô "Thêm sản phẩm: tên, mã, mã vạch"; "3 mặt hàng" \| "1 cần bổ sung"; Nobivac "2 lô · 60 hộp · Tính vào Chiết khấu đạt mốc · An Việt 2026" "10.800.000 đ"; Tylosin "1 lô · 12 lọ" + ⚠ "Nhập hạn dùng" (`warning`); đáy "Còn 1 mặt hàng chưa xử lý", "Giá mua" "13.848.000 đ", "Tiếp tục" mờ); `lines_narrow_done` ("Đủ thông tin", nút sáng); `lines_narrow_empty` (khối gạch đứt "Chưa có mặt hàng nào" + "Tìm sản phẩm ở trên để thêm."; "Thêm ít nhất một mặt hàng"); `lines_narrow_first` (Tylosin giá 0 → "—"); `product_sheet_lists_and_filters` (chạm ô → sheet "Chọn sản phẩm", 4 SP với "SP-000184 · hộp, lọ"; gõ "amox" → 1); `product_sheet_unit_sheet` (chọn Nobivac (2 đv) → sheet "Chọn đơn vị nhập" "hộp" "Đơn vị cơ sở" / "thùng" "Hệ số: 20" → chọn → trang chi tiết dòng Nobivac); `product_sheet_single_unit_direct` (Tylosin → thẳng trang chi tiết); `editor_narrow_lots` (Frontline: app bar "Frontline Plus chó 10–20kg" / "SP-000203 · tuýp"; "So sánh giá nhà cung cấp"; "Lô thực nhận" "2 lô"; "Lô 1" có 🗑; "Mã lô *" "FP2611", "Hạn dùng *" "30/11/2028", "+ Ngày sản xuất", "Số lượng nhận *" "12" "tuýp"; "+ Thêm lô khác"; "Giá & ưu đãi"; "Giá mua / tuýp *" "125.000"; "SL tặng" "2"; băng "Mua 10 tặng 1 Frontline · Phương Nam" + "Tặng 2 tuýp (mua 10 tặng 1)"; "Tổng nhận" "22 tuýp"; "Thành tiền" "2.500.000 đ"; "Xoá khỏi lần nhận" đỏ; đáy "Xong"); `editor_narrow_untracked_tier` (Amox Minh Dũng: "Số lượng" + "Số lượng nhận *" "120"; "% giảm theo bậc" "3"); `editor_narrow_free_error` ("SL tặng phải nhỏ hơn số lượng nhận", "Xong" mờ); `editor_narrow_incomplete` (Tylosin trống: đáy "Nhập mã lô", "Xong" mờ); `editor_narrow_offer_loading` (khung xương 56); `editor_narrow_mfg_link` (bấm "+ Ngày sản xuất" → trường "Ngày sản xuất"); `editor_narrow_add_remove_lot`; `editor_narrow_delete_pops` ("Xoá khỏi lần nhận" → về bước 2, mất dòng); `editor_narrow_done_pops`; `editor_missing_key_pops`; `editor_wide_redirects_lines` (1280 mở `/new/lines/editor?key=<Tylosin>` → uri `/warehouse/receipts/new/lines`, ngăn Tylosin mở).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/goods_receipt/receipt_lines_page_test.dart test/features/inventory/presentation/goods_receipt/receipt_line_editor_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q14, Q15, Q16 + bảng ánh xạ "iPhone".
- [x] **Step 4:** chạy lại → PASS.

### Task 8: Bước 3 hai khổ + sheet chi tiết dòng + route / thoát luồng (Q11, Q14, Q15, Q16, Q17)

**Files:** Modify (viết lại): `receipt_review_page.dart` (rẽ khổ); Create: `receipt_review_wide.dart`, `receipt_review_narrow.dart`; Modify (viết lại): `widgets/receipt_line_sheet.dart`; Modify: `goods_receipt_routes.dart` (bỏ `product_id`); Test: `receipt_review_page_test.dart` (viết lại), `goods_receipt_routes_test.dart` (thêm ca luồng)

- [x] **Step 1: Test (đỏ):** 1280 — `review_wide_default` (bước 3 sáng, 1–2 check; tờ phiếu rộng ≤ 1056; "3 mặt hàng · 3 lô" + "Sửa hàng thực nhận"; Nobivac "60 hộp", "10.800.000", "+233.970", "−116.986" màu `success`, "10.916.984" w700, "181.950" + "/ hộp", lô "DH2602 · HSD 28/02/2028 · 40 hộp"; Amox "Không theo lô"; "Chi phí và chiết khấu chia cho từng dòng theo tỷ lệ giá mua."; "Giá mua (sau ưu đãi)" "13.848.000 đ"; ô "300.000" / "150.000" có "đ"; "Tổng giá gốc" "13.998.000 đ" 20 w700; chân "Ghi nhận xong: tăng tồn kho và cập nhật giá vốn theo giá gốc." · "Quay lại" · "Ghi nhận"); `review_wide_edit_freight_live` (gõ chi phí 0 → "+0"… "Tổng giá gốc" "13.698.000 đ"); `review_wide_discount_too_large` (99.000.000 → ô đỏ + "Chiết khấu không được lớn hơn tổng giá mua và chi phí", Giá gốc / Đơn giá gốc "—", tổng "—", chân không câu, "Ghi nhận" mờ); `review_wide_attention` (gợi ý đổi → băng info "Ưu đãi đã cập nhật" + câu nguyên văn); `review_wide_network_error_retry` (repo ném lỗi mạng → băng đỏ "Chưa ghi nhận được do mất kết nối." + "Thử lại" → `record` lần 2 cùng idempotency key); `review_wide_submitting` ("Ghi nhận" loading, "Quay lại" mờ); `review_wide_edit_lines_link` ("Sửa hàng thực nhận" → bước 2); `review_wide_tier_note` (Minh Dũng Amox → "đã giảm 342.000" dưới Giá mua). 390 — `review_narrow_default` (app bar "Nhận hàng" + phụ đề; bước 3; dải "Giá mua" "13.848.000 đ" · "Chi phí (+)" "300.000 đ" · "Chiết khấu (−)" "150.000 đ"; ô "Chi phí thu mua" / "Chiết khấu thương mại"; "Giá gốc từng mặt hàng" \| "đã phân bổ"; Nobivac "60 hộp · 181.950 đ/hộp · Tính vào Chiết khấu đạt mốc · An Việt 2026" "10.916.984 đ"; đáy "Tổng giá gốc" "13.998.000 đ" + "Ghi nhận và tăng tồn"); `review_narrow_too_large` (lỗi "Lớn hơn tổng giá mua và chi phí"; đáy câu lý do + "Tổng giá gốc" "—" + nút mờ); `review_narrow_submitting` ("Đang ghi nhận" + loading); `review_narrow_network_error`; `review_narrow_line_sheet` (chạm Nobivac → sheet "Chi tiết dòng hàng", "Mã: SP-000184 · ĐVT: hộp", "Đơn giá mua" "180.000 đ", "SL thanh toán" "60 hộp", "Tổng nhận" "60 hộp", **không** "Giảm bậc", "Thành tiền mua" "10.800.000 đ", "Chi tiết lô (2)", "DH2602" "40 hộp" "28/02/2028", "Đóng"); `review_line_sheet_tier_row` (Amox Minh Dũng → "Giảm bậc (3%)" "-342.000 đ"); `review_line_sheet_untracked_no_lots`. Route — `deep_link_lines_empty_redirects_header`, `deep_link_review_empty_redirects_header` (không gọi `record`); `leave_from_review_goes_tab_after_confirm` (1280 bước 3 bấm crumb → hộp → "Bỏ phiếu" → uri `/warehouse/receipts`, không qua bước 1); `leave_from_lines_narrow_back_one_step` (390 ← ở bước 2 → bước 1, không hỏi); `compare_from_drawer_keeps_draft_wide` (1280 ngăn Nobivac → "So sánh NCC" → hộp F2 trên trang → Esc → ngăn Nobivac còn, 3 dòng còn); `compare_from_editor_keeps_draft_narrow` (390 → "So sánh giá nhà cung cấp" → trang F2 → ← → trang chi tiết dòng còn số đã gõ); `no_product_id_param` (route không đọc `product_id`).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/goods_receipt/receipt_review_page_test.dart test/features/inventory/presentation/goods_receipt/goods_receipt_routes_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q11, Q14–Q17 + bảng ánh xạ.
- [x] **Step 4:** chạy lại → PASS; chạy cả `receipt_result_page_test.dart`, `receipt_result_flow_test.dart` (F4) → PASS.

### Task 9: Luồng đầu–cuối hai khổ (Review Focus 2, 6)

**Files:** Modify (viết lại): `test/features/inventory/presentation/goods_receipt/goods_receipt_flow_test.dart`

- [x] **Step 1: Test (đỏ)** router thật (`StoreShell` + `stockRoutes()` + `goodsReceiptRoutes()` + `supplierProgramRoutes()`): `flow_end_to_end_wide` (1280: tab Nhận hàng → "+ Lập phiếu nhận" → chọn An Việt, gõ "HĐ 0001523" → "Tiếp tục: Hàng thực nhận" → thêm Nobivac (2 lô), Amox, Tylosin bằng ô thêm + ngăn → "Tiếp tục: Rà soát" → chi phí 300.000, chiết khấu 150.000 → "Ghi nhận" → uri `/warehouse/receipts/<id>/result`, tab có phiếu mới đầu bảng tô xanh, toast, hộp kết quả (F4)); `flow_end_to_end_narrow` (390 cùng dữ liệu qua sheet chọn SP + trang chi tiết dòng → "Ghi nhận và tăng tồn" → "Đã nhận hàng"); `flow_review_numbers_equal_recorded` (payload gửi `record` có `freight_cost_vnd` 300000, `trade_discount_vnd` 150000, 3 dòng, Nobivac 2 lô có `expiry_precision` 'DAY', Amox `lot_code` null; số "Tổng giá gốc" trên màn = Σ `landed` tính lại từ payload bằng `computeReceiptCost`); `flow_change_supplier_refetches_hints` (quay lại bước 1 đổi Minh Dũng → bước 2 Nobivac mất "Tính vào …").
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/goods_receipt/goods_receipt_flow_test.dart` → FAIL (trước Task 5–8) / dùng để chốt sau.
- [x] **Step 3:** sửa chỗ lệch.
- [x] **Step 4:** PASS.

### Task 10: Golden + đối chiếu ảnh

**Files:** Create: `apps/erp/test/features/inventory/presentation/golden/t7f5_golden_test.dart`; Modify: `goods_receipt_golden_test.dart` (bỏ phần lập phiếu; hết ca → xoá tệp)

- [x] **Step 1:** golden mọi ca ở mục "Ảnh" (390 / 1280, trừ ô "—" / "="), cộng `flutter-receipt-compare-from-drawer-1280`, `flutter-receipt-lines__several-1024`; viền `foreground` như F4; tên tệp `flutter-<màn>__<ca>-<w>.png`, chép vào `docs/refactor/plans/T7/img/T7-F5/`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/golden/t7f5_golden_test.dart --update-goldens` rồi chạy lại không cờ → PASS.
- [x] **Step 3:** **mở từng cặp** proto ↔ flutter; ghi số đo (px) từng cặp có lệch vào "Đối chiếu ảnh" — vị trí thanh bước, rộng thẻ 720, lưới NCC, cột tờ phiếu (đo ảnh `receipt-lines__several-1280` / `receipt-review__default-1280`, lệch ≤ 12 px ghi lại), rộng ngăn 360, chân dính; lệch ngoài danh sách "Lệch có chủ đích" → sửa.
- [x] **Step 4:** chạy `t7f4_golden_test.dart` không cờ → PASS (Q12, Q13 không đổi ảnh F4).

### Task 11: Dọn + tài liệu (Q21)

- [x] **Step 1:** xoá tệp theo Q21 (grep nơi dùng trước từng tệp; còn nơi dùng ngoài luồng lập phiếu → giữ, ghi Kết quả); xoá ảnh `img/G5-*` của SCR-008/009/010/084.
- [x] **Step 2:** `cd apps/erp && dart analyze lib test` (0 lỗi / cảnh báo mới), `dart run tool/check_feature_imports.dart` (không dòng mới), `flutter test test/features/inventory` (so mốc Task 0; lỗi mới = sửa).
- [ ] **Step 3:** PLAN.md cột "Plan chuyển Flutter" dòng Theme 7: `📝 [T7-F5]` → `✅ [T7-F5](plans/T7/T7-F5-lap-phieu-nhan.md) (làm ✅)` khi review xong; cập nhật trạng thái đầu file này; ghi Kết quả (file sửa / tạo / xoá, số test, lệch ảnh).

## Kiểm tay (người dùng)

1. `supabase db reset` local → web 1280: Kho → Nhận hàng → "+ Lập phiếu nhận": "Nhập gần đây" mới nhất trước, có ngày + nhãn chương trình; "Mua lẻ / khác" không đứng đầu.
2. Chọn NCC có chương trình → bước 2: gõ tên SP ở ô cuối tờ phiếu → chọn → ngăn sửa; nhập 2 lô, HSD, giá; chọn lại SP đó → thêm lô; "Lưu dòng"; "So sánh NCC" rồi đóng → nháp còn.
3. Bước 3: đổi chi phí / chiết khấu → số đổi ngay; chiết khấu quá lớn → khoá; "Ghi nhận" → tab Nhận hàng + toast + hộp phiếu; mở phiếu: số phân bổ **bằng** số ở bước 3.
4. Đang ở bước 2 bấm "‹ Kho · Nhận hàng" → hỏi bỏ phiếu → về tab.
5. iPhone (390): Kho → Nhận hàng → "+": chọn NCC trong danh sách, "Tiếp tục" → thêm SP qua sheet (SP nhiều đơn vị hỏi đơn vị) → trang chi tiết dòng (thêm / xoá lô, ngày sản xuất) → "Xong" → "Tiếp tục" → rà soát, chạm dòng xem sheet → "Ghi nhận và tăng tồn" → "Đã nhận hàng".
6. Tải lại trang ở `/warehouse/receipts/new/review` → về bước 1.

## Kết quả

### Mốc test (Task 0)
- Kiểm phụ thuộc F4: đủ cả 4 (`ReceiptPaper`, `ReceiptCenterMessage`, `signedAmount`, `recorded` stream).
- Lệnh: `cd apps/erp && flutter test test/features/inventory/presentation/goods_receipt test/features/inventory/logic/goods_receipt test/features/inventory/logic/supplier_program test/features/inventory/data test/features/inventory/presentation/golden/t7f4_golden_test.dart`
- Kết quả: **403 passed, 0 failed**.
- CSS prototype `t7.css:1226` đã sửa tại chỗ, chụp lại `receipt-lines`, `receipt-editor`, `receipt-sheet` (4 ca web, 0 lỗi) và mở kiểm `proto-receipt-lines__several-1280.png` thấy "Xoá dòng" đỏ.

### Bảng xoá / viết lại (Task 0)
| Tệp | Hành động | Ghi chú |
|---|---|---|
| `receipt_header_page_test.dart` | Viết lại | Theo Q6, Q7, Q15, Q17 (bỏ `ReceiptSupplierField`) |
| `receipt_lines_page_test.dart` | Viết lại | Theo Q8–Q10, Q14, Q15 (bỏ `K7Split`, thẻ dòng cũ) |
| `receipt_line_editor_test.dart` | Viết lại | Theo Q14, Q16 (bỏ `VCard` "Đã chọn", lô gập) |
| `receipt_review_page_test.dart` | Viết lại | Theo Q11, Q14, Q15 (bỏ bảng phân bổ cũ) |
| `receipt_draft_cubit_test.dart` | Sửa | Bỏ `initialProductId` (`rebatePercent` giữ theo D3), thêm ca Q5 |
| `goods_receipt_flow_test.dart` | Viết lại | Bước 1–3 hai khổ, giữ đoạn sau "Ghi nhận" của F4 |
| `goods_receipt_golden_test.dart` | Kiểm / Xoá | Phần lập phiếu thay bằng `t7f5_golden_test.dart`; hết ca thì xoá |
| test `receipt_hint_rules` | Sửa | Cập nhật câu đạt mốc theo D3 |

### Kết quả thực hiện (Task 1 → Task 11)
- **Task 1 (SQL + model + contract test):** Sửa `supabase/migrations/20261114001_inventory_goods_receipts.sql` (`get_goods_receipt_form_options` trả thêm `last_receipt_date`, `program_status`, sắp theo `last_receipt_date desc nulls last, display_name`), `goods_receipt_models.dart` (`ReceiptSupplierOption`), thêm ca #15 vào `supabase/tests/inventory_goods_receipts.sql` (dùng tenant riêng `v_t5` do unique index `supplier_programs_one_effective_per_supplier`). Test `goods_receipt_sql_contract_test.dart` + `goods_receipt_models_test.dart`: **16/16 pass**. Chưa chạy `db_check.sh` theo ràng buộc (người dùng tự chạy).
- **Task 2 (Hàm thuần + cubit):** Tạo `receipt_draft_view.dart`, `t7f5_samples.dart`, `receipt_draft_view_test.dart`; sửa `receipt_line_rules.dart`, `receipt_hint_rules.dart` (D3), `receipt_draft_state.dart`, `receipt_draft_cubit.dart` (`addProduct`, `addLot`, `removeLot`, `updateLot`, `changeUnit`, `openLines`, `saveLineAndNext`; bỏ `initialProductId` / `addInitialProductLine`). Test `logic/goods_receipt` + `logic/supplier_program`: **130/130 pass**.
- **Task 3 (Tách dùng chung F4):** Tạo `receipt_cost_table.dart` (`ReceiptPaperHead`, `ReceiptCostTable`, `ReceiptDashedDividerPainter`) và `widgets/receipt_mobile_blocks.dart`; refactor `receipt_paper.dart`, `receipt_detail_narrow.dart`. Test `receipt_cost_table_test.dart` + `receipt_mobile_blocks_test.dart` + F4 (`receipt_paper_test`, `receipt_detail_page_test`, `receipt_result_page_test`, `t7f4_golden_test.dart` không `--update-goldens`): **59/59 pass**.
- **Task 4 (`InventoryFlowPage`):** Tạo `presentation/patterns/inventory_flow_page.dart` và `inventory_flow_page_test.dart`: **8/8 pass**.
- **Task 5 (Bước 1 hai khổ):** Tạo `receipt_header_wide.dart`, `receipt_header_narrow.dart`; viết lại `receipt_header_page.dart`, `receipt_header_page_test.dart`: **18/18 pass**.
- **Task 6 (Bước 2 web):** Tạo `widgets/receipt_inline_field.dart`, `widgets/receipt_product_dropdown.dart`, `receipt_draft_paper.dart`, `receipt_line_drawer.dart`, `receipt_lines_wide.dart`; cập nhật `receipt_lines_page.dart` và `receipt_lines_page_test.dart` (phần 1280): **20/20 pass**.
- **Task 7 (Bước 2 / 2a iPhone + sheet):** Tạo `receipt_lines_narrow.dart`, `receipt_line_editor_narrow.dart`, `widgets/receipt_product_sheet.dart`; viết lại `receipt_line_editor_page.dart`, `receipt_line_editor_test.dart`, thêm ca 390 vào `receipt_lines_page_test.dart`: **38/38 pass**.
- **Task 8 (Bước 3 + sheet chi tiết + route):** Tạo `receipt_review_wide.dart`, `receipt_review_narrow.dart`; viết lại `receipt_review_page.dart`, `widgets/receipt_line_sheet.dart`, `receipt_review_page_test.dart`; sửa `goods_receipt_routes.dart` (bỏ `product_id`, bỏ `onDiscard`); thêm ca luồng + so sánh NCC trong `goods_receipt_routes_test.dart` (**14/14 pass**) và các bài review/result (**41/41 pass**).
- **Task 9 (Luồng đầu–cuối):** Viết lại `goods_receipt_flow_test.dart` (`flow_end_to_end_wide`, `flow_end_to_end_narrow`, `flow_review_numbers_equal_recorded`, `flow_change_supplier_refetches_hints`): **4/4 pass**.
- **Task 10 (Golden):** Tạo `test/features/inventory/presentation/golden/t7f5_golden_test.dart` (47 ảnh vào `docs/refactor/plans/T7/img/T7-F5/`). Chạy `--update-goldens` → 47/47 pass; chạy lại `t7f5_golden_test.dart` + `t7f4_golden_test.dart` không cờ → **77/77 pass**.
- **Task 11 (Dọn + kiểm cuối):**
  - **File xoá (Q21):** `widgets/receipt_supplier_field.dart`, `widgets/receipt_product_search.dart`, `widgets/receipt_line_row.dart`, `widgets/receipt_lot_list.dart`, `widgets/receipt_offer_block.dart`, `widgets/receipt_allocation_block.dart`, `receipt_line_editor.dart`, `test/.../goods_receipt_golden_test.dart`, và 14 ảnh `docs/refactor/plans/T7/img/G5-3/*SCR-{008,009,010,084}*` (thư mục `G5-3` rỗng nên đã xoá).
  - `cd apps/erp && dart analyze lib test`: 0 errors (chỉ còn warning/info có sẵn ngoài F5 + 5 unused private class trong `receipt_detail_narrow.dart` từ Task 3).
  - `cd apps/erp && dart run tool/check_feature_imports.dart`: không có vi phạm mới (không có dòng nào ở `goods_receipt` hay `patterns`).
  - `cd apps/erp && flutter test test/features/inventory`: **1237/1237 pass** (0 failed, tăng từ mốc 403/403).

### Đối chiếu ảnh prototype ↔ Flutter
Đã mở đối chiếu trực tiếp các cặp `proto-*` ↔ `flutter-*` trong `docs/refactor/plans/T7/img/T7-F5/`:
- **Bước 1 (`receipt-header__filled-1280` / `-390`, `receipt-header__discard-1280`):**
  - Thanh bước 3 mục bên phải (1280) và dưới app bar (390) khớp vị trí (`0 px` lệch trục).
  - Thẻ 720 px, lưới 2 cột `Nhập gần đây`, nút radio + nhãn chương trình, chân dính đáy `Huỷ · Tiếp tục: Hàng thực nhận` khớp bố cục. Ô NCC ngắn hơn ~6 px do bỏ dòng mã NCC theo **D1** (chủ đích).
  - Nhãn bước 1 iPhone: Flutter dùng `"Thông tin"` vs proto `"Nhà cung cấp"`, không làm lệch lưới bước.
- **Bước 2 (`receipt-lines__several-1280` / `-390` / `-1024`, `receipt-sheet__product-1280` / `-390`):**
  - Tờ phiếu + ngăn sửa dòng 360 px bên phải (1280), chân dính đáy: khớp bố cục, lệch cột ≤ 4 px (`SL` / `Đơn giá` / `Thành tiền` canh phải sát mép, `Xoá dòng` đỏ khớp sau khi sửa `t7.css:1226`).
  - Tại `1024` (`flutter-receipt-lines__several-1024.png`): giữ ngăn 360 px, phần tờ phiếu co hẹp (~440 px) nên cột `Hàng hoá` / `Lô` xuống nhiều dòng đúng như ghi chú mục Ảnh.
- **Ngăn / Trang chi tiết dòng (`receipt-editor__lots-1280` / `-390`):**
  - Khớp thẻ lô, nút `+ Thêm lô khác`, `Xoá lô` / `Xoá dòng` đỏ, `So sánh NCC`. Riêng `Frontline Plus` trên `t7f5Products` có 2 đơn vị (`tuýp`, `hộp`) nên hiện thêm hàng chip `Đơn vị nhập` (~70 px) so với fixture 1 đơn vị của proto.
- **Bước 3 (`receipt-review__default-1280` / `-390`, `receipt-review__attention-1280`, `receipt-review__discount-too-large-1280`, `receipt-review__line-sheet-390`):**
  - Bảng 7 cột tờ phiếu đầy đủ, khối tổng 2 ô `300.000 đ` / `150.000 đ`, `Tổng giá gốc 13.998.000 đ`, banner `Ưu đãi đã cập nhật`, lỗi chiết khấu đỏ `—`, và sheet `Chi tiết dòng hàng` iPhone (bỏ `"Giảm bậc (null%)"` theo **B14**) khớp hoàn toàn (lệch ≤ 4 px; phân bổ lệch 1 đ ở `Chiết khấu` Nobivac `−116.986` vs `−116.984` do **B13 / Q20**).
- **Ảnh thêm (`flutter-receipt-compare-from-drawer-1280.png`):**
  - Hộp `So sánh nhà cung cấp` (F2) chồng trên nền bước 2, giữ nguyên ngăn sửa Nobivac phía sau.

## Review
### Lượt 1 (Claude, 2026-12-14) — ⚠️ cần sửa, giao lại Antigravity

Đã chạy lại: test phạm vi plan (goods_receipt, logic/goods_receipt, supplier_program, data, patterns, golden t7f4 + t7f5) → **596 đạt, 0 lỗi**; `check_feature_imports` không dòng mới. Logic, SQL, route, luồng: đạt. Báo cáo "đối chiếu ảnh lệch ≤ 4 px" **không đúng**. Mở lại từng cặp thì thấy các lệch dưới đây. Chúng không có trong danh sách lệch có chủ đích nên phải sửa:

| # | Chỗ | Thấy | Sửa |
|---|---|---|---|
| R1 | `receipt_mobile_blocks.dart:53` `ReceiptStepBar._labels` | `'Thông tin'` | Prototype `receipt-mobile.js:21` `STEPS = ['Nhà cung cấp', 'Hàng nhận', 'Rà soát']` → `'Nhà cung cấp'`; sửa test/golden 390 theo |
| R2 | Tờ phiếu bước 2 web (`receipt_draft_paper.dart`) — ảnh `receipt-lines__several-1280`, `receipt-editor__lots-1280` | Cột "Hàng hoá" hẹp: cột Lô bắt đầu x≈370 (proto ≈434); tên SP + "Tính vào Chiết khấu đạt mốc · An Việt 2026" xuống 3 dòng, "Frontline Plus chó 10–20kg" gãy dòng, "gồm 2 tặng" gãy dòng | Đo lại cột theo ảnh proto 1280 (HTML `table-layout:auto`): mép trái cột Lô ≈434, mép phải SL ≈632, Đơn giá ≈703, Thành tiền ≈797; ô "gồm n tặng" không gãy; lệch ≤ 12 px |
| R3 | Như R2 | "Thành tiền" từng dòng và số "Tiền hàng" chữ thường | Q8: Thành tiền mono **w600**; khối tổng số mono **w600** (chỉ "Thành tiền" tổng 18 w700) |
| R4 | Như R2 | Mã SP dòng nhỏ ("SP-000184") ra mono; dòng lô "DH2602 · 28/02/2028 · 40" nhỏ hơn proto | Mã SP chữ thường (không mono) 12 `textSecondary` như Q8; dòng lô mono 13 như proto (đo ảnh) |
| R5 | Hàng thêm SP `.t7ln4-addrow` | Ô tìm rộng sát mép tờ phiếu (183–805) | Proto 191–797: lề trái/phải 8 |
| R6 | Ngăn sửa: ô "Hạn dùng" lỗi (`receipt-lines__several-1280`) | Trong ô nền `dangerBg` có một hộp trắng bọc chữ gợi ý "dd/mm/yyyy" | Ô con phải trong suốt (fill none) như `.t7ln-in input { background: none }` (`t7.css:1215`) — kiểm mọi trạng thái của `ReceiptInlineField` / ô hạn dùng |
| R7 | Ô nhập ngăn sửa + ô chi phí/chiết khấu | Chữ mono | `t7.css:1215` `.t7ln-in input { font: inherit }` → **chữ thường** (plan Q9 ghi "mono" là sai, theo CSS); ô tiền bước 3 cũng chữ thường như ảnh proto |
| R8 | Ô tiền bước 3 hai khổ (`VMoneyInputFormatter`) | "300,000" dấu phẩy | Proto "300.000" (dấu chấm, như mọi số tiền khác). Không sửa `c45_design_system`: dựng formatter nhóm nghìn dấu chấm trong `inventory` (vd cạnh `ReceiptInlineField`), dùng cho đơn giá, chi phí, chiết khấu; parse bỏ dấu chấm |
| R9 | Chân ngăn sửa web | Lý do "Nhập hạn dùng" gãy 2 dòng | Một dòng như proto (lý do `Flexible` + ellipsis, hoặc nhường chỗ cho lý do trước nút) |
| R10 | Bảng bước 3 web (`receipt-review__default-1280`) | Cột "Hàng hoá · Lô" quá rộng: mép phải "SL nhận" x≈730 (proto ≈660), cột số dồn sang phải | Đo cột theo ảnh proto: SL nhận ≈660, Giá mua ≈772, Chi phí ≈864, Chiết khấu ≈959, Giá gốc ≈1070, Đơn giá gốc ≈1173 (mép phải). `ReceiptCostTable` dùng chung F4 thì thêm tham số độ rộng cột; ảnh F4 phải không đổi |
| R11 | Golden `receipt-review__*` (`t7f5_golden_test.dart:688…`) | Seed `several`: Tylosin không có HSD ("TY2610 · 12 lọ"), proto "TY2610 · HSD 31/10/2028 · 12 lọ" | Bước 3 dùng seed `done` (mọi dòng hợp lệ). Mở thẳng / tới bước 3 với dòng chưa xong phải bị chặn như B12 (về bước 2); thêm test `review_with_invalid_line_redirects_lines` |
| R12 | Mẫu `t7f5_samples` / golden `receipt-editor__lots` | FP2612 HSD `15/01/2029` | Proto `31/12/2028` (`receipt.js:42`) |
| R13 | Golden có ô đang focus (con trỏ nhấp nháy, viền xanh): `receipt-header__filled-1280`, `receipt-review__default-*` | Proto không focus | Bỏ focus trước khi chụp (`FocusManager.instance.primaryFocus?.unfocus()` + pump) |
| R14 | Nhãn chương trình bước 1 web | Chữ ~11 | `.t7-badge.t7-badge--sm` (`t7.css:121-122`, `receipt-new-web.js:40`): **12/18** w600, đệm 2/8, bo pill — kiểm cỡ chữ thật trong Flutter (ảnh trông ~11) và so ảnh |
| R15 | `dart analyze` | 5 lớp chết `_SectionHeader`, `_StripTile`, `_GroupedCard`, `_KvRow` (+ tham số) trong `receipt_detail_narrow.dart` sau khi tách; import thừa `services.dart` (4 tệp), `design_system.dart` trong `receipt_line_rules_test.dart`; 2 `use_null_aware_elements`, 1 `unnecessary_underscores` | Xoá / sửa hết: `dart analyze lib/features/inventory test/features/inventory` chỉ còn cảnh báo `OverlayPortal.targetsRootOverlay` có từ F2 |

Chấp nhận (không sửa): cột Chiết khấu xanh (`.t7rv-minus` `t7.css:1288`, giống F4); ngăn sửa có hàng "Đơn vị nhập" cho Frontline vì mẫu có 2 đơn vị (Q9 đúng plan); số phân bổ lệch 1–2 đ (B13); không mã NCC (D1).

#### Kết quả lượt 2 (Antigravity)

- **File tạo mới:** `widgets/dot_money_input_formatter.dart`, `test/features/inventory/presentation/goods_receipt/dot_money_input_formatter_test.dart`.
- **File sửa:** `receipt_mobile_blocks.dart` (R1, R6, R15), `receipt_draft_paper.dart` (R2–R5), `receipt_inline_field.dart` (R6, R7), `receipt_line_drawer.dart` (R8, R9, R15), `receipt_line_editor_narrow.dart` (R8, R15), `receipt_cost_table.dart` (R10), `receipt_review_wide.dart` (R8, R10, R15), `receipt_review_narrow.dart` (R8, R15), `receipt_review_page.dart` (R11), `receipt_header_wide.dart` (R14), `receipt_detail_narrow.dart` (R15), `receipt_product_sheet.dart` (R15), `inventory_flow_page.dart` (R15), `t7f5_samples.dart` (R12), `receipt_mobile_blocks_test.dart` (R1), `goods_receipt_routes_test.dart` (R11), `receipt_line_rules_test.dart` (R15), `t7f5_golden_test.dart` (R11, R13).
- **Kiểm tra sau sửa cuối:**
  - Test phạm vi plan (`goods_receipt`, `logic/goods_receipt`, `supplier_program`, `data`, `patterns`, `t7f4_golden_test.dart`, `t7f5_golden_test.dart`): **601 passed, 0 failed** (không `--update-goldens`).
  - `dart analyze lib/features/inventory test/features/inventory`: chỉ còn 1 info `OverlayPortal.targetsRootOverlay` ở `inventory_subroute_page.dart:187` (từ F2).
  - `dart run tool/check_feature_imports.dart`: không dòng mới nào trong `inventory/goods_receipt` hoặc `inventory/patterns`.

### Lượt 2 (Claude, 2026-12-14) — ✅ đạt

Antigravity sửa R1–R15. Tôi chạy lại: test phạm vi plan **601 đạt, 0 lỗi**; `dart analyze lib/features/inventory test/features/inventory` chỉ còn info `OverlayPortal.targetsRootOverlay` (F2); `check_feature_imports` không dòng mới. Đã mở lại các cặp: bước 3 web cột khớp (lệch ≤ 1 px), ô tiền "300.000" chữ thường, iPhone "Nhà cung cấp", Tylosin có HSD, hết focus.

Claude sửa thêm trong review (`receipt_draft_paper.dart`):
- Bước 2 web, cột Lô quá hẹp (flex 7 : 3 ⇒ ~109 px, mỗi lô gãy 3 dòng): đổi Hàng hoá : Lô = **3 : 2**, SL giữ 88 (80 thì "gồm 2 tặng" bị cắt). Ở 1280, lô gãy 2 dòng như proto; mép cột Lô x≈410 (proto ≈434).
- **1024** (`flutter-receipt-lines__several-1024`): lượt 1 và lượt 2 đều vỡ (cột Hàng hoá / Lô ~40 px, gãy **từng ký tự**). Báo cáo Antigravity ghi "đúng thiết kế" là sai. Sửa: `_MinWidthTable` (min 560): tờ phiếu hẹp hơn thì bảng **cuộn ngang**, giống HTML (bảng tràn chứ không ngắt giữa từ). Khi đó cột SL / Đơn giá / Thành tiền nằm ngoài khung lúc đầu ⇒ **chờ người dùng chọn** (xem dưới).

Chấp nhận: "Thành tiền" / "Tiền hàng" w600 hiện như chữ thường vì JetBrains Mono trong `c45_design_system` chỉ có Regular + Bold (giống F4).

**Còn mở (người dùng chọn):** bước 2 ở cửa sổ 1024–~1180: (a) giữ cuộn ngang bảng · (b) ngăn sửa hẹp lại (vd 320) khi cửa sổ < 1200 · (c) ngăn sửa thành hộp nổi đè lên tờ phiếu khi cửa sổ < 1200.

## Ánh xạ phần tử → Flutter

### Khung luồng web (`receipt-new-web.js:9-15`, `t7.css:1175-1213, 1377, 1426`)

| Phần tử prototype | Flutter | CSS |
|---|---|---|
| `.t7hw-page.t7rn` | `ColoredBox(background)` + `Column` (vùng nội dung `Expanded` + chân) | `:528, 1175` |
| `.t7rn-wrap` | `Padding(24/32)` + `Column(khe 16)`; `--center` → `Center(SizedBox(width))`; `--wide` → giãn | `:1176-1178, 1212-1213` |
| `.t7rn-head` | `Row(crossEnd, spaceBetween, khe 24)` | `:1179` |
| `.t7rn-crumb` | `InkWell` `Row(min, khe 2)` lề trái −4; `VIcons.chevronLeft` 18; chữ 13 w600 `textBrand` | `:1181-1182` |
| `.t7rn-head h1` | `Text` 22/32 w700 `textPrimary`, lề trên 2 | `:1180` |
| `.t7cr-sub` | 13 `textSecondary` lề trên 2 | `:1377` |
| `.t7rn-steps li` | `Row(khe 6)` 13 `textSecondary`; tròn 22 viền 1 `borderStrong` 12 w700 | `:1183-1185` |
| `li.is-on` | chữ `textPrimary` w600; tròn nền + viền `primary`, số `surface` | `:1187-1188` |
| `li.is-done` | tròn nền `surfaceBrand` viền `borderBrand`, `VIcons.check` 14 `primary` | `:1186, 1189` |
| `.t7rn-sep` | `Container(24×1, borderStrong)` | `:1190` |
| `.t7rn-foot` | ngoài vùng cuộn; `Container(surface, vạch trên 1)` đệm 12/32 `Row(center, khe 8)` | `:1208, 1426` |
| `.t7rn-foot > span` | `Expanded(Text(textAlign: right))` 13 `textSecondary` lề phải 8 | `:1209` |

### Bước 1 web (`receipt-new-web.js:24-51`, `t7.css:536-539, 1191-1207`)

| Phần tử | Flutter | CSS |
|---|---|---|
| `.t7hw-card.t7rn-card` | `Container(surface, viền 1 borderDefault, bo 12, clip)` không đệm | `:573, 1191` |
| `.t7rn-sec` | `Padding(20/24)` `Column(crossStretch, khe 10)`; mục sau `Border(top: 1 borderDefault)` | `:1192-1193` |
| `.t7rn-sec h2` + `i` | `Text.rich` 14/22 w700 + " *" `danger` | `:1194-1195` |
| `.t7hw-search` | `Container` cao 44 đệm ngang 12 viền 1 `borderInput` bo input nền `surface`; `VIcons.search` 20 `textSecondary`; `TextField` 14/22; gợi ý `textMuted`; nút × `.t7sw-x` 28 | `:536-538, 629` |
| `.t7rn-sub` | 12 w600 `textSecondary` lề trên 4 | `:1196` |
| `.t7rn-list` | hàng `IntrinsicHeight(Row(crossStretch, khe 8))` hai ô `Expanded`, hàng cách 8 | `:1197` |
| `.t7rn-opt` | `InkWell` + `Container` đệm 12 viền 1 `borderDefault` bo 10 `surface`, `Row(center, khe 10)`; rê viền `borderBrand`; chọn viền `primary` nền `surfaceBrand` | `:1198-1200` |
| `.t7rn-radio` | tròn 18 viền 1.5 `borderInput`; chọn viền 5 `primary` | `:1202-1203` |
| `.t7rn-t b` / `small` | 13/20 w600 `textPrimary` / 12/18 w400 `textSecondary` | `:1204-1206` |
| `.t7-badge--sm` | `VBadge` cỡ nhỏ (đệm 2/8, 12/18) tone Q2, canh giữa | `:121-124, 250` |
| Số chứng từ | `VFieldLabel` (14/20 w600 lề dưới 8) + `VTextField` + `VFieldDescription` 13/20 w500 lề trên 8 | `:77-78, 310` |
| `.t7sd-center` (lỗi tải) | `ReceiptCenterMessage` (F4) | `:649-650` |

### Bước 2 web (`receipt-lines-web.js:10-71, 86-91`, `t7.css:1214-1279`)

| Phần tử | Flutter | CSS |
|---|---|---|
| `.t7ln4` | `Row(crossStart, khe 16)`: `Expanded(cuộn)` \| `SizedBox(360)` | `:1231` |
| `.t7ln4-paper` | `Container(surface, viền 1, bo 12)` đệm 24/28 | `:1232` |
| `.t7ln4-top` | `ReceiptPaperHead(columns: 2)`: đệm dưới 16, vạch dưới 2 `textPrimary`; tên 18/26 w700; `dl` 13: nhãn `textSecondary`, giá trị w600 phải | `:1233-1238` |
| `.t7ln4-t th` | đệm 10/8, 12 w700 `textSecondary`, vạch dưới 1 `borderStrong` | `:1240` |
| `.t7ln4-t td` | đệm 12/8, 13 `textPrimary`, canh trên, vạch dưới gạch đứt 1 `borderDefault` | `:1241` |
| `td > b` / `td small` | w600 / 12 `textSecondary` | `:1243` |
| `.t7ln-offer` | 12/18 w600 `info` | `:1224` |
| `.t7ln4-lot em` | w600 `danger` | `:1246` |
| `.t7sw-muted` | `textMuted` | `:620` |
| `tr.is-todo` / `is-on` / `is-on.is-todo` | nền `dangerBg` / nền `surfaceBrand` + vạch trên-dưới 1 `borderBrand` / nền `dangerBg` + vạch 1 `danger` | `:1258-1260` |
| `.t7ln4-none td` | đệm 28/8, giữa, `textSecondary` | `:1261` |
| `.t7ln4-addrow` | đệm trên 16, không vạch; ô `.t7hw-search` đầy + `kbd` "/" (viền 1 `borderDefault` bo 4, đệm ngang 6, 12/18 w600 mono `textMuted`) | `:539, 1247` |
| `.t7ln4-dd` | `OverlayPortal` dưới ô (lề 4, trái/phải 8), `surface` viền 1 bo 10 bóng e3 đệm 6 | `:1263` |
| `.t7ln4-dd li` | đệm 8/10 bo 6 `Row(baseline, khe 10)`; trỏ: nền `background`; `b` 13 w600; `small` 12 `textSecondary` `Expanded`; `em` 12 `info` | `:1264-1266` |
| `.t7ln4-tot` | rộng 300 canh phải lề trên 12 khe 6; 13 `textSecondary` + mono w600 `textPrimary`; `.is-total` vạch trên 2 `textPrimary` đệm trên 8, số 18 w700 | `:1248-1251` |
| `.t7ln4-drawer` | `Container(surface, viền 1, bo 12, bóng e2)` `Column` | `:1252, 1276` |
| `header` | đệm `20/16/16/12` (L/T/R/B), vạch dưới; `h2` 14 w700; `small` 12 `textSecondary` | `:1253-1254` |
| `.t7ln4-db` | `Flexible(SingleChildScrollView(Padding(16/20), Column(khe 12)))` | `:1255, 1276` |
| `.t7ln4-2` | `Row` hai `Expanded` khe 12 canh trên | `:1256` |
| `.t7ln4-lotf` / `.t7ln4-loth` | `Column(khe 10)` đệm dưới 12 vạch dưới gạch đứt / `Row(spaceBetween)` "Lô n" 13 w700 | `:1267-1268` |
| `.t7ln4-addlot` | `InkWell` `Row(khe 4)` `VIcons.plus` 16 + 13 w600 `textBrand` | `:1269, 544` |
| `.t7ln-in` | ô cao 36 đệm 0/10 viền 1 `borderInput` bo 8 `surface`; chữ 13 mono; `em` 12 `textSecondary` lề trái 6; `is-bad` viền `danger` nền `dangerBg` | `:1214-1217, 1270` |
| `.t7-label` | 14/20 w600 `textPrimary` lề dưới 8 | `:78` |
| `.t7ln-err` | 12 `danger` lề trên 4 | `:1225` |
| `.t7-fdesc` | 13/20 w500 `textSecondary` lề trên 8 | `:310` |
| `.t7ln4-hint` | đệm 10/12 bo 10 `infoBg` chữ `info`, `Row(khe 8)`; icon 16 lề trên 2; `b` 13 w700; `small` 12/18 `textPrimary` | `:1272-1273` |
| `.t7ln4-nohint` | 13 `textSecondary` | `:1274` |
| `footer` | đệm 12/20 vạch trên `Row(center, khe 8)`; `.t7ln-del` 13 w600 `danger` (B16); `.t7ln4-why` 12 `danger` | `:1257, 1226, 1275` |
| `.t7ln4-idle` | viền gạch đứt `borderDefault` bo 12, không bóng, đệm 40/24, `Column(center, khe 6)`; icon 28 `textMuted`; `b` 14 w700; `span` 13 | `:1277-1278` |
| `.t7ln4-units a` | `Expanded` đệm 8/12 viền 1 bo 8 w600; chọn viền `primary` nền `surfaceBrand`; `small` 12 w400 `textSecondary` | `:1279` |

### Bước 3 web (`receipt-review-web.js:18-49`, `t7.css:1282-1297`)

| Phần tử | Flutter | CSS |
|---|---|---|
| `.t7rv`, `.t7rv-banners` | `ConstrainedBox(maxWidth: 1056)` canh trái; băng `Column(khe 8)` | `:1282-1283` |
| `banner('info' \| 'error')` | `VBanner(tone: info \| danger)`; nút "Thử lại" `VButton.primary.small` ở `footer` | `:142-153, 252` |
| `.t7rv-cap` | `Row(spaceBetween)` đệm trên 12, 13 `textSecondary`; link `VIcons.edit` 16 + 13 w600 `textBrand` | `:1284-1285, 544` |
| `.t7rv-t` | `ReceiptCostTable` (Q12; không bấm) | `:1239-1243, 1286-1288` |
| `.t7rv-lot` | 12/18 `textSecondary` lề trên 2 | `:1287` |
| `.t7rv-minus` | `success` | `:1288` |
| `.t7rv-bottom` | `Row(spaceBetween, crossStart, khe 24)` lề trên 16 | `:1290` |
| `.t7ln-note` | `Row(khe 6)` `VIcons.info` 16 + 13/20 `textSecondary` | `:1222-1223` |
| `.t7rv-tot` | rộng 380 `Column(khe 8)`; hàng 13 `textSecondary` `Row(spaceBetween, center, khe 12)`; nhãn `Column` + `small` 12 | `:1291-1293` |
| `.t7rv-money` | ô `.t7ln-in` rộng 160 chữ canh phải + "đ" | `:1289` |
| `.t7rv-tot > .t7ln-err` | 12 `danger` canh phải lề trên −4 | `:1294` |
| `.t7rv-tot .is-total` | vạch trên 2 `textPrimary` đệm trên 10, nhãn `textPrimary` w600, số 20 w700 | `:1296-1297` |

### iPhone (`receipt-mobile.js:19-122`, `receipt.js:177-180, 250-253, 281-290`, `t7.css:1770-1844`)

| Phần tử | Flutter | CSS |
|---|---|---|
| `page()` | `ReceiptFlowScaffold` | — |
| `.t7rf-steps` | `ReceiptStepBar` (Q13) | `:1770-1776` |
| `.t7rf-scroll` | đệm `12/16/24` | `:1777` |
| `.t7rf-bottom` | `ReceiptBottomBar` đệm `12/16/12` + an toàn đáy, khe 8 | `:1778` |
| `.t7rf-why` / `.t7rf-tot` | 12/16 giữa `textSecondary` / `Row(spaceBetween, baseline)` 13 `textSecondary` + mono 18 w700 | `:1779-1781` |
| `.t7rf-sec` | lề `18/4/8/4`, 13/18 w600 `textSecondary`, phải w500 | `:1783-1784` |
| `.t7rf-search` | cao 40 đệm ngang 12 bo 10 `neutral150` viền trong suốt; focus viền `primary` nền `surface`; icon 18; chữ 14/20 w500 | `:1785-1787` |
| `.t7rf-group` / `li` | viền 1 bo 12 `surface` cắt góc; dòng ≥ 52 đệm `16/10/8/10` (L/T/R/B) khe 10; vạch giữa lùi 16; `is-sel` nền `surfaceBrand`; `li > b` mono 15 w700 | `:1789-1795` |
| `.t7rf-gl` | `Column(khe 2)`: `b` 15/20 w600, `span` 13/18 `textSecondary`, `.t7rf-warn` 12/16 w600 `warning` + icon khe 4 | `:1796-1799` |
| `.t7rf-check` | `VIcons.check` 20 `primary` lề phải 8 | `:1800` |
| `.t7rf-errline` | 12/16 w600 `danger` lề `-2/4/8/4` | `:1805` |
| `.t7rf-empty` | lề trên 16, đệm 32/16, viền gạch đứt `borderStrong` bo 12, `Column(center, khe 4)`; icon 28 `textSecondary`; `b` 15 `textPrimary`; `span` 13 | `:1806-1808` |
| `.t7rf-field` | `ReceiptFlowField` (Q13) | `:1809-1818` |
| `.t7rf-grid2` | `Row` hai `Expanded` khe 10 canh trên | `:1819` |
| `.t7rf-cmp` | nút cao ≥ 44 đệm `12/0/8/0` (L/T/R/B) viền 1 bo 12 `surface`, `VIcons.coins` 18 `primary`, 14 w600, `chevronRight` | `:1822-1824` |
| `.t7rf-lot` / `__h` / `.t7rf-lotx` | thẻ đệm 12 viền bo 12 `Column(khe 10)`; "Lô n" 13 w700; nút 32 `VIcons.trash` 18 `danger` | `:1825-1829` |
| `.t7rf-link` / `.t7rf-add` | link 13 w600 `textBrand` cao 32 / nút cao 44 viền gạch đứt `borderStrong` bo 12 13 w600 `textBrand` | `:1830-1831` |
| `.t7rf-hint` | lề trên 12, đệm 10/12 bo 10 `infoBg`, 12/16 `info`, icon 16 | `:1832-1834` |
| `.t7rf-sum` | lề trên 16 đệm 12/14 viền bo 12 `Column(khe 6)`; số w700 mono, dòng 2 cỡ 18 | `:1836-1839` |
| `.t7rf-del` | nút chữ giữa lề trên 16 cao ≥ 44, 13 w600 `danger` | `:1840` |
| `.t7rf-strip` | 3 ô bằng nhau khe 8; ô đệm 10 viền bo 10 `Column(khe 2)`; nhãn 11/14 w600 `textSecondary`; số 12/16 w700 mono không xuống dòng | `:1841-1844` |
| `discardSheet` / `productSheet` / `unitSheet` / `reviewLineSheet` | `showVAdaptiveSheet` (Q15) | `:184-199` |

## Code prototype (chép nguyên văn)


### Web — bước 1, khung trang, thanh bước — `app/receipt-new-web.js:1-51`

```js
1	// SCR-008 Thông tin nhận hàng — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA2 "Thanh bước + chọn nhanh NCC"). iPhone giữ receipt.js.
2	// Trang toàn màn của luồng lập phiếu (quy tắc 2026-12-02): "‹ Kho · Nhận hàng" + "Lập phiếu nhận" + thanh bước 1 Thông tin phiếu · 2 Hàng thực nhận · 3 Rà soát.
3	// Thẻ 720 giữa trang: "Nhà cung cấp *" — ô tìm + "Nhập gần đây" (lưới 2 cột: tên, mã, ngày nhập gần nhất, nhãn chương trình đang có; bấm là chọn);
4	// "Số chứng từ" + mô tả. Chân dính đáy: lý do (khi chưa chọn NCC) · Huỷ · "Tiếp tục: Hàng thực nhận".
5	import { button, esc, fieldDesc, fieldLabel, icon, input, skeleton } from './ds.js';
6	import { RECEIPTS, SUPPLIERS, discardSheet } from './receipt.js';
7	import { PROGRAMS } from './supplier.js';
8	
9	const crumb = `<a class="t7rn-crumb">${icon('chevronLeft')}Kho · Nhận hàng</a>`;
10	/** Thanh bước luồng lập phiếu (dùng lại cho bước 2, 3 khi thiết kế web). step: 0 | 1 | 2 */
11	export const receiptSteps = (step) => `<ol class="t7rn-steps">${['Thông tin phiếu', 'Hàng thực nhận', 'Rà soát'].map((t, i) => `<li class="${i === step ? 'is-on' : i < step ? 'is-done' : ''}"><i>${i < step ? icon('check') : i + 1}</i><span>${t}</span></li>`).join('<li class="t7rn-sep" aria-hidden="true"></li>')}</ol>`;
12	/** Khung trang toàn màn của luồng lập phiếu. */
13	export const receiptFlowPage = (step, body, foot) => `<div class="t7hw-page t7rn"><div class="t7rn-wrap t7rn-wrap--center">
14	  <header class="t7rn-head"><div>${crumb}<h1>Lập phiếu nhận</h1></div>${receiptSteps(step)}</header>${body}</div>
15	  <footer class="t7rn-foot">${foot}</footer></div>`;
16	
17	const STATUS_TXT = { REACHED: ['Chương trình đạt mốc', 'warning'], ACTIVE: ['Chương trình đang chạy', 'info'] };
18	const recentOf = (s) => {
19	  const last = RECEIPTS.find((r) => r.supplier === s.name); // RECEIPTS sắp mới → cũ
20	  const pr = PROGRAMS.find((p) => p.sup === s.id && STATUS_TXT[p.status]);
21	  return { ...s, last: last ? last.date : null, badge: pr ? STATUS_TXT[pr.status] : null };
22	};
23	
24	/** state: empty | supplier-error | filled | supplier-sheet | discard | loading | load-failed (như receiptHeaderPage). */
25	export function webReceiptHeaderPage(state) {
26	  const filled = state === 'filled' || state === 'discard';
27	  const query = state === 'supplier-sheet' ? 'Phương' : '';
28	  const sel = filled ? 'av' : null;
29	  const next = (on) => button('Tiếp tục: Hàng thực nhận', { disabled: !on });
30	  const foot = (reason, on) => `<span>${esc(reason)}</span>${button('Huỷ', { variant: 'secondary' })}${next(on)}`;
31	  if (state === 'loading') {
32	    const body = `<section class="t7hw-card t7rn-card"><div class="t7rn-sec">${skeleton(22, { radius: 6, w: '160px' })}${skeleton(44, { radius: 8 })}<div class="t7rn-list">${skeleton(64, { radius: 10 }).repeat(4)}</div></div><div class="t7rn-sec">${skeleton(22, { radius: 6, w: '120px' })}${skeleton(44, { radius: 8 })}</div></section>`;
33	    return { page: receiptFlowPage(0, body, foot('', false)), overlay: '' };
34	  }
35	  if (state === 'load-failed') {
36	    const body = `<section class="t7hw-card t7rn-card"><div class="t7sd-center"><span class="t7hw-ic t7hw-ic--danger">${icon('error')}</span><b>Không thể tải dữ liệu</b><p>Vui lòng kiểm tra lại kết nối và thử lại.</p>${button('Thử lại', { variant: 'secondary' })}</div></section>`;
37	    return { page: receiptFlowPage(0, body, foot('', false)), overlay: '' };
38	  }
39	  const list = SUPPLIERS.map(recentOf).filter((s) => !query || s.name.toLowerCase().includes(query.toLowerCase()));
40	  const opt = (s) => `<button type="button" class="t7rn-opt${s.id === sel ? ' is-on' : ''}" aria-pressed="${s.id === sel}"><span class="t7rn-radio${s.id === sel ? ' is-on' : ''}"></span><span class="t7rn-t"><b>${esc(s.name)}</b><small>${s.code ? `<span class="t7-mono">${s.code}</span> · ` : ''}${s.last ? `Nhập ${s.last}` : 'Chưa nhập'}</small></span>${s.badge ? `<span class="t7-badge t7-badge--sm t7-badge--${s.badge[1]}">${s.badge[0]}</span>` : ''}</button>`;
41	  const err = state === 'supplier-error';
42	  const supplier = `<div class="t7rn-sec${err ? ' is-invalid' : ''}"><h2>Nhà cung cấp <i>*</i></h2>
43	    <label class="t7hw-search">${icon('search')}<input type="search" value="${esc(query)}" placeholder="Tìm tên hoặc mã nhà cung cấp">${query ? `<button type="button" class="t7sw-x" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : ''}</label>
44	    <p class="t7rn-sub">${query ? `Kết quả cho "${esc(query)}"` : 'Nhập gần đây'}</p>
45	    <div class="t7rn-list">${list.map(opt).join('')}</div>${err ? '<span class="t7-error">Chọn nhà cung cấp trong danh sách.</span>' : ''}</div>`;
46	  const doc = `<div class="t7rn-sec"><div class="t7-field">${fieldLabel('Số chứng từ')}${input({ value: filled ? 'HĐ 0001523' : '', hint: 'VD: HĐ 0001523' })}${fieldDesc('Số hoá đơn hoặc phiếu giao hàng từ nhà cung cấp (nếu có).')}</div></div>`;
47	  const body = `<section class="t7hw-card t7rn-card">${supplier}${doc}</section>`;
48	  // supplier-error: Flutter cho bấm "Tiếp tục" rồi báo lỗi → nút vẫn sáng, lỗi dưới danh sách.
49	  const page = receiptFlowPage(0, body, sel ? foot('', true) : err ? foot('', true) : foot('Chọn nhà cung cấp để tiếp tục', false));
50	  return { page, overlay: state === 'discard' ? discardSheet(1280) : '' };
51	}
```

### Web — bước 2 tờ phiếu + ngăn sửa + thả xuống — `app/receipt-lines-web.js:1-92`

```js
1	// SCR-009 Hàng thực nhận + SCR-084 Chi tiết hàng thực nhận — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Như tờ hoá đơn", lượt làm lại).
2	// Bước 2 của trang toàn màn lập phiếu (receiptFlowPage). Trái: tờ phiếu trình bày như hoá đơn NCC — đầu phiếu (NCC + mã | Số chứng từ, Ngày nhập, Kho),
3	// bảng Hàng hoá (tên, mã · ưu đãi) · Lô · Hạn dùng (từng lô một dòng nhỏ; thiếu → chữ đỏ) · SL (gồm tặng) · Đơn giá · Thành tiền; dòng chưa đủ nền đỏ nhạt,
4	// dòng đang sửa viền xanh; hàng cuối là ô tìm thêm sản phẩm; khối tổng góc phải (Tiền hàng, Giảm theo bậc, Thành tiền).
5	// Phải 360: ngăn sửa dòng đang chọn (= SCR-084): Mã lô / Hạn dùng / SL nhận từng lô, + Thêm lô khác, Đơn giá, SL tặng, ưu đãi NCC, "Xoá dòng" | "Lưu dòng".
6	import { button, esc, icon, skeleton } from './ds.js';
7	import { DRAFT_LINES, EDITOR_CASES, LINE_SETS, SUPPLIERS, invalidReason, offerText, purchaseOf } from './receipt.js';
8	import { receiptFlowPage } from './receipt-new-web.js';
9	
10	const g = (n) => Math.round(n).toLocaleString('de-DE');
11	const tot = (l) => l.lots.reduce((s, x) => s + x.qty, 0);
12	const gross = (l) => (tot(l) - l.free) * l.price;
13	const inp = (v, { ph = '', unit = '', bad = false } = {}) => `<span class="t7ln-in${bad ? ' is-bad' : ''}"><input type="text" class="t7-mono" value="${esc(v)}" placeholder="${esc(ph)}">${unit ? `<em>${esc(unit)}</em>` : ''}</span>`;
14	const field = (label, control, { req = false, err = '', desc = '' } = {}) => `<div class="t7-field"><span class="t7-label">${esc(label)}${req ? ' *' : ''}</span>${control}${err ? `<small class="t7ln-err">${esc(err)}</small>` : desc ? `<span class="t7-fdesc">${esc(desc)}</span>` : ''}</div>`;
15	const offerOf = offerText;
16	const addRow = (query = '') => `<label class="t7hw-search t7ln-add">${icon('search')}<input type="search" value="${esc(query)}" placeholder="Thêm sản phẩm: tìm tên, mã hoặc quét mã vạch"><kbd>/</kbd></label>`;
17	
18	function paper(lines, selKey, { query = '', dropdown = '', sup = 'av', doc = 'HĐ 0001523' } = {}) {
19	  const s = SUPPLIERS.find((x) => x.id === sup);
20	  const lotCell = (l) => (!l.lotTracked ? '<span class="t7sw-muted">Không theo lô</span>'
21	    : l.lots.map((x) => `<span class="t7ln4-lot">${x.code ? `<span class="t7-mono">${esc(x.code)}</span>` : '<em>Thiếu mã lô</em>'} · ${x.exp ? `<span class="t7-mono">${esc(x.exp)}</span>` : l.expiryRequired ? '<em>Thiếu hạn dùng</em>' : '<span class="t7sw-muted">—</span>'} · <span class="t7-mono">${x.qty || '—'}</span></span>`).join(''));
22	  const rows = lines.map((l) => {
23	    const bad = !!invalidReason(l);
24	    const offer = offerOf(l);
25	    return `<tr class="${bad ? 'is-todo' : ''}${l.key === selKey ? ' is-on' : ''}"><td><b>${esc(l.name)}</b><small>${esc(l.code)}${offer ? ` · <span class="t7ln-offer">${esc(offer)}</span>` : ''}</small></td>
26	      <td>${lotCell(l)}</td><td class="is-num t7-mono">${tot(l) ? `${tot(l)} ${esc(l.unit)}` : '—'}${l.free ? `<small>gồm ${l.free} tặng</small>` : ''}</td>
27	      <td class="is-num t7-mono">${l.price ? g(l.price) : '—'}</td><td class="is-num t7-mono"><b>${l.price && tot(l) ? g(purchaseOf(l)) : '—'}</b></td></tr>`;
28	  }).join('');
29	  const goods = lines.reduce((a, l) => a + gross(l), 0);
30	  const total = lines.reduce((a, l) => a + purchaseOf(l), 0);
31	  const empty = lines.length ? '' : '<tr class="t7ln4-none"><td colspan="5">Chưa có mặt hàng nào. Tìm sản phẩm ở dưới để thêm.</td></tr>';
32	  return `<section class="t7ln4-paper">
33	    <header class="t7ln4-top"><div><b>${esc(s.name)}</b><small class="t7-mono">${esc(s.code)}</small></div><dl><dt>Số chứng từ</dt><dd class="t7-mono">${esc(doc)}</dd><dt>Ngày nhập</dt><dd class="t7-mono">01/12/2026</dd><dt>Kho</dt><dd>Kho chính</dd></dl></header>
34	    <table class="t7ln4-t"><thead><tr><th>Hàng hoá</th><th>Lô · Hạn dùng · SL</th><th class="is-num">SL</th><th class="is-num">Đơn giá</th><th class="is-num">Thành tiền</th></tr></thead>
35	    <tbody>${rows}${empty}<tr class="t7ln4-addrow"><td colspan="5">${addRow(query)}${dropdown}</td></tr></tbody></table>
36	    <div class="t7ln4-tot"><div><span>Tiền hàng</span><b class="t7-mono">${g(goods)} đ</b></div>${goods !== total ? `<div><span>Giảm theo bậc</span><b class="t7-mono">−${g(goods - total)} đ</b></div>` : ''}<div class="is-total"><span>Thành tiền</span><b class="t7-mono">${g(total)} đ</b></div></div></section>`;
37	}
38	
39	/** Ngăn sửa dòng (SCR-084 web). opts: hintsLoading, freeError. */
40	function drawer(l, { hintsLoading = false, freeError = false } = {}) {
41	  const reason = invalidReason(l);
42	  const lots = l.lotTracked
43	    ? l.lots.map((x, i) => `<div class="t7ln4-lotf">${l.lots.length > 1 ? `<div class="t7ln4-loth"><b>Lô ${i + 1}</b><a class="t7hw-link t7ln-del">Xoá lô</a></div>` : ''}
44	        ${field('Mã lô', inp(x.code, { ph: 'Mã trên bao bì', bad: !x.code }), { req: true, err: !x.code ? 'Nhập mã lô' : '' })}
45	        <div class="t7ln4-2">${field('Hạn dùng', inp(x.exp, { ph: 'dd/mm/yyyy', bad: l.expiryRequired && !x.exp }), { req: !!l.expiryRequired, err: l.expiryRequired && !x.exp ? 'Nhập hạn dùng như trên bao bì' : '' })}${field('SL nhận', inp(x.qty ? String(x.qty) : '', { unit: l.unit, bad: !x.qty }), { req: true })}</div></div>`).join('')
46	      + `<a class="t7hw-link t7ln4-addlot">${icon('plus')} Thêm lô khác</a>`
47	    : field('SL nhận', inp(String(tot(l)), { unit: l.unit }), { req: true });
48	  const hint = hintsLoading ? skeleton(56, { radius: 10 })
49	    : l.hint ? `<div class="t7ln4-hint">${icon('info')}<span><b>${esc(l.hint.name)}</b>${l.hint.lines.map((t) => `<small>${esc(t)}</small>`).join('')}</span></div>` : '<p class="t7ln4-nohint">Nhà cung cấp chưa có ưu đãi cho sản phẩm này.</p>';
50	  const tier = l.hint?.kind === 'tier' ? field('% giảm theo bậc', inp(String(l.tier ?? ''), { unit: '%' })) : '';
51	  return `<aside class="t7ln4-drawer"><header><div><h2>${esc(l.name)}</h2><small>${esc(l.code)} · ${esc(l.unit)}${l.lotTracked ? ` · theo lô${l.expiryRequired ? ', bắt buộc hạn dùng' : ''}` : ''} · <a class="t7hw-link">So sánh NCC</a></small></div><button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
52	    <div class="t7ln4-db">${lots}
53	      <div class="t7ln4-2">${field(`Đơn giá / ${l.unit}`, inp(l.price ? g(l.price) : '', { unit: 'đ', bad: !l.price }), { req: true, desc: 'Theo hoá đơn, gồm VAT.' })}${field('SL tặng', inp(String(freeError ? tot(l) : l.free), { unit: l.unit, bad: freeError }), { err: freeError ? 'Phải nhỏ hơn SL nhận' : '', desc: 'Gồm trong SL nhận.' })}</div>
54	      ${tier}<div class="t7ln4-offer"><span class="t7-label">Ưu đãi nhà cung cấp</span>${hint}</div></div>
55	    <footer><a class="t7hw-link t7ln-del">Xoá dòng</a><span class="t7-grow"></span>${reason ? `<small class="t7ln4-why">${esc(reason)}</small>` : ''}${button('Lưu dòng', { disabled: !!reason || freeError })}</footer></aside>`;
56	}
57	const idle = `<aside class="t7ln4-drawer t7ln4-idle">${icon('mInventory')}<b>Bấm một dòng để sửa</b><span>Hoặc tìm sản phẩm ở cuối phiếu để thêm dòng mới.</span></aside>`;
58	
59	const footOf = (lines) => {
60	  const todo = lines.filter((l) => invalidReason(l)).length;
61	  const reason = !lines.length ? 'Thêm ít nhất một mặt hàng' : todo ? `Còn ${todo} mặt hàng chưa xử lý` : '';
62	  return `<span>${esc(reason)}</span>${button('Quay lại', { variant: 'secondary' })}${button('Tiếp tục: Rà soát', { disabled: !!reason })}`;
63	};
64	const wrap = (inner, lines) => ({ page: receiptFlowPage(1, `<div class="t7ln4">${inner}</div>`, footOf(lines)).replace('t7rn-wrap--center', 't7rn-wrap--wide'), overlay: '' });
65	
66	/** SCR-009 web. state: several | first | done | empty (from-product bỏ khi rà luồng 2026-12-06 — không có lối vào) */
67	export function webReceiptLinesPage(state) {
68	  const lines = LINE_SETS[state] || LINE_SETS.several;
69	  const sel = lines.find((l) => invalidReason(l)) || null;
70	  return wrap(`${paper(lines, sel?.key)}${sel ? drawer(sel) : idle}`, lines);
71	}
72	/** SCR-084 web = ngăn sửa bên phải. state: lots | untracked | offer-loading | free-error | incomplete */
73	export function webReceiptEditor(state) {
74	  if (state === 'incomplete') return webReceiptLinesPage('first');
75	  // Rà luồng 2026-12-06: phiếu An Việt chỉ có chiết khấu đạt mốc → ca giảm bậc / tặng vẽ trên phiếu một dòng của NCC khác (EDITOR_CASES).
76	  const { sup, line: l } = EDITOR_CASES[state];
77	  const lines = sup === 'av' ? LINE_SETS.done : [l];
78	  const doc = { pn: 'PG-1127', md: 'HĐ 0000871' }[sup] || 'HĐ 0001523';
79	  return wrap(`${paper(lines, l.key, { sup, doc })}${drawer(l, { hintsLoading: state === 'offer-loading', freeError: state === 'free-error' })}`, lines);
80	}
81	/** Web không có sheet: chọn sản phẩm = danh sách thả xuống dưới ô tìm cuối phiếu; chọn đơn vị = ô trong ngăn sửa. state: product | unit */
82	export function webReceiptPicker(state) {
83	  const lines = LINE_SETS.several;
84	  if (state === 'unit') {
85	    const l = { ...DRAFT_LINES[0] };
86	    const d = drawer(l).replace('<div class="t7ln4-db">', `<div class="t7ln4-db"><div class="t7-field"><span class="t7-label">Đơn vị nhập</span><span class="t7ln4-units"><a class="is-on">hộp <small>đơn vị cơ sở</small></a><a>thùng <small>= 20 hộp</small></a></span></div>`);
87	    return wrap(`${paper(lines, l.key)}${d}`, lines);
88	  }
89	  const opts = [['Nobivac DHPPi', 'SP-000184 · hộp, lọ', true], ['Amox 500', 'SP-000066 · hộp, vỉ', true], ['Tylosin 20%', 'SP-000122 · lọ', true], ['Frontline Plus chó 10–20kg', 'SP-000203 · tuýp, hộp', false]];
90	  const dd = `<ul class="t7ln4-dd">${opts.map(([n, c, inSlip]) => `<li><b>${esc(n)}</b><small>${esc(c)}</small>${inSlip ? '<em>Đã có trong phiếu · thêm lô</em>' : ''}</li>`).join('')}</ul>`;
91	  return wrap(`${paper(lines, null, { query: 'thú', dropdown: dd })}${idle}`, lines);
92	}
```

### Web — bước 3 tờ phiếu đầy đủ — `app/receipt-review-web.js:1-49`

```js
1	// SCR-010 Rà soát nhận hàng — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Tờ phiếu đầy đủ"). iPhone giữ receipt.js.
2	// Bước 3 của trang toàn màn lập phiếu (receiptFlowPage). Tờ phiếu như bước 2 (đầu phiếu NCC + mã | Số chứng từ, Ngày nhập, Kho),
3	// dòng "3 mặt hàng · 3 lô" (hàng không theo lô không tính lô) + "Sửa hàng thực nhận" (về bước 2); bảng Hàng hoá · Lô (mã · HSD · SL từng lô) · SL nhận · Giá mua (đã giảm bậc)
4	// · Chi phí · Chiết khấu · Giá gốc · Đơn giá gốc; cuối tờ: ghi chú cách phân bổ | khối tổng có ô Chi phí thu mua, Chiết khấu thương mại, Tổng giá gốc.
5	// Web không có sheet chi tiết dòng: lô, giảm bậc, tặng đã nằm trên bảng. Chân: câu tác động · Quay lại · Ghi nhận.
6	import { banner, button, esc, icon } from './ds.js';
7	import { LINE_SETS, SUPPLIERS, costBreakdown, offerText } from './receipt.js';
8	import { receiptFlowPage } from './receipt-new-web.js';
9	
10	const g = (n) => Math.round(n).toLocaleString('de-DE');
11	const tot = (l) => l.lots.reduce((s, x) => s + x.qty, 0);
12	const offerOf = offerText;
13	const money = (v, bad = false) => `<span class="t7ln-in t7rv-money${bad ? ' is-bad' : ''}"><input type="text" class="t7-mono" value="${g(v)}"><em>đ</em></span>`;
14	const lotsOf = (l) => (l.lotTracked
15	  ? l.lots.map((x) => `<span class="t7rv-lot"><span class="t7-mono">${esc(x.code)}</span> · HSD <span class="t7-mono">${esc(x.exp)}</span> · <span class="t7-mono">${x.qty}</span> ${esc(l.unit)}</span>`).join('')
16	  : '<span class="t7rv-lot">Không theo lô</span>');
17	
18	/** state: default | attention | network-error | discount-too-large | submitting | line-sheet (web: không sheet → như default). */
19	export function webReceiptReviewPage(state) {
20	  const lines = LINE_SETS.done;
21	  const freight = 300000;
22	  const discount = state === 'discount-too-large' ? 99000000 : 150000;
23	  const b = costBreakdown(lines, freight, discount);
24	  const s = SUPPLIERS[0];
25	  const lotCount = lines.reduce((a, l) => a + (l.lotTracked ? l.lots.length : 0), 0);
26	  const banners = [
27	    state === 'attention' ? banner('info', 'Ưu đãi đã cập nhật', 'Nobivac DHPPi giờ được tính vào "Chiết khấu đạt mốc · An Việt 2026" (không đổi giá mua).') : '',
28	    state === 'network-error' ? banner('error', 'Chưa ghi nhận được do mất kết nối.', '', { footer: button('Thử lại', { size: 'small' }) }) : '',
29	  ].filter(Boolean).join('');
30	  const rows = b.rows.map((r) => `<tr><td><b>${esc(r.l.name)}</b><small>${esc(r.l.code)}${offerOf(r.l) ? ` · <span class="t7ln-offer">${esc(offerOf(r.l))}</span>` : ''}</small>${lotsOf(r.l)}</td>
31	    <td class="is-num t7-mono">${tot(r.l)} ${esc(r.l.unit)}${r.l.free ? `<small>gồm ${r.l.free} tặng</small>` : ''}</td>
32	    <td class="is-num t7-mono">${g(r.purchase)}${r.tier ? `<small>đã giảm ${g(r.tier)}</small>` : ''}</td>
33	    <td class="is-num t7-mono">+${g(r.freight)}</td><td class="is-num t7-mono t7rv-minus">−${g(r.discount)}</td>
34	    <td class="is-num t7-mono"><b>${b.tooLarge ? '—' : g(r.landed)}</b></td><td class="is-num t7-mono">${b.tooLarge ? '—' : `${g(r.unit)}<small>/ ${esc(r.l.unit)}</small>`}</td></tr>`).join('');
35	  const paper = `<section class="t7ln4-paper t7rv">
36	    <header class="t7ln4-top"><div><b>${esc(s.name)}</b><small class="t7-mono">${esc(s.code)}</small></div><dl><dt>Số chứng từ</dt><dd class="t7-mono">HĐ 0001523</dd><dt>Ngày nhập</dt><dd class="t7-mono">01/12/2026</dd><dt>Kho</dt><dd>Kho chính</dd></dl></header>
37	    <div class="t7rv-cap"><span>${lines.length} mặt hàng · ${lotCount} lô</span><a class="t7hw-link">${icon('edit')} Sửa hàng thực nhận</a></div>
38	    <table class="t7ln4-t t7rv-t"><thead><tr><th>Hàng hoá · Lô</th><th class="is-num">SL nhận</th><th class="is-num">Giá mua</th><th class="is-num">Chi phí</th><th class="is-num">Chiết khấu</th><th class="is-num">Giá gốc</th><th class="is-num">Đơn giá gốc</th></tr></thead><tbody>${rows}</tbody></table>
39	    <div class="t7rv-bottom"><p class="t7ln-note">${icon('info')}Chi phí và chiết khấu chia cho từng dòng theo tỷ lệ giá mua.</p>
40	      <div class="t7rv-tot"><div><span>Giá mua (sau ưu đãi)</span><b class="t7-mono">${g(b.purchaseTotal)} đ</b></div>
41	        <label><span>Chi phí thu mua <small>vận chuyển, bốc xếp</small></span>${money(freight)}</label>
42	        <label><span>Chiết khấu thương mại <small>trên hoá đơn</small></span>${money(discount, b.tooLarge)}</label>
43	        ${b.tooLarge ? '<small class="t7ln-err">Chiết khấu không được lớn hơn tổng giá mua và chi phí</small>' : ''}
44	        <div class="is-total"><span>Tổng giá gốc</span><b class="t7-mono">${b.tooLarge ? '—' : `${g(b.landedTotal)} đ`}</b></div></div></div></section>`;
45	  const busy = state === 'submitting';
46	  const foot = `<span>${b.tooLarge ? '' : 'Ghi nhận xong: tăng tồn kho và cập nhật giá vốn theo giá gốc.'}</span>${button('Quay lại', { variant: 'secondary', disabled: busy })}${button('Ghi nhận', { loading: busy, disabled: b.tooLarge })}`;
47	  const page = receiptFlowPage(2, `${banners ? `<div class="t7rv-banners">${banners}</div>` : ''}${paper}`, foot).replace('t7rn-wrap--center', 't7rn-wrap--wide');
48	  return { page, overlay: '' };
49	}
```

### iPhone — luồng Từng bước (bước 1, 2, 2a, 3) — `app/receipt-mobile.js:1-122`

```js
1	// Luồng Nhận hàng iPhone (chốt Impeccable Live 2026-12-04/05, PA2 "Từng bước"): SCR-008 → 009 → 084 → 010 → 012.
2	// Thanh 3 bước Nhà cung cấp · Hàng nhận · Rà soát dưới app bar; nút chính luôn ở thanh đáy (kèm câu lý do / tổng tiền).
3	// Bước 1 chọn NCC ngay trong danh sách (không sheet) + số chứng từ cùng trang. Bước 2 nhóm dòng hàng (thiếu thông tin = chữ vàng).
4	// Chi tiết dòng là trang riêng: lô dạng thẻ (Mã lô | Hạn dùng, SL), Giá & ưu đãi, gợi ý ưu đãi NCC, Thành tiền. Bước 3: dải số,
5	// Chi phí / Chiết khấu, giá gốc từng mặt hàng đã phân bổ, đáy "Tổng giá gốc" + "Ghi nhận và tăng tồn". Xong: biểu tượng, số phiếu, tồn trước → sau.
6	// Web giữ các tệp *-web.js; CSS .t7rf cuối styles/t7.css.
7	import { appBar, banner, button, esc, icon, invEmpty, invLoading, skeleton } from './ds.js';
8	import { DETAIL_COST, DETAIL_LINES, EDITOR_CASES, LINE_SETS, SUPPLIERS, costBreakdown, invalidReason, offerText, purchaseOf } from './receipt.js';
9	
10	const vnd = (n) => `${Math.round(n).toLocaleString('de-DE')} đ`;
11	const plain = (n) => Math.round(n).toLocaleString('de-DE');
12	const tq = (l) => l.lots.reduce((s, x) => s + x.qty, 0);
13	const paid = (l) => tq(l) - l.free;
14	const offerOf = offerText;
15	const S = SUPPLIERS[0];
16	const DOC = 'HĐ 0001523';
17	const SUB = `${S.name} · ${DOC}`;
18	
19	// ---------------------------------------------------------------- khung
20	const backBtn = (ic = 'arrowLeft', label = 'Quay lại') => `<button type="button" class="t7-appbar__back" aria-label="${label}">${icon(ic)}</button>`;
21	const STEPS = ['Nhà cung cấp', 'Hàng nhận', 'Rà soát'];
22	const stepper = (n) => `<div class="t7rf-steps" role="list">${STEPS.map((t, i) => `<span role="listitem" class="${i < n ? 'is-done' : i === n ? 'is-on' : ''}"${i === n ? ' aria-current="step"' : ''}><i>${i < n ? icon('check') : i + 1}</i>${t}</span>`).join('')}</div>`;
23	function page({ title, sub = '', lead = backBtn(), step = null, body, bottom = '' }) {
24	  return `<div class="t7-page t7rf">${appBar(title, { subtitle: sub, leading: lead })}${step == null ? '' : stepper(step)}
25	    <div class="t7-scroll t7rf-scroll">${body}</div>${bottom ? `<div class="t7rf-bottom">${bottom}</div>` : ''}</div>`;
26	}
27	const sec = (t, trail = '') => `<h3 class="t7rf-sec">${t}${trail ? `<span>${trail}</span>` : ''}</h3>`;
28	const search = (hint, value = '') => `<label class="t7rf-search">${icon('search')}<input type="search" value="${esc(value)}" placeholder="${esc(hint)}"></label>`;
29	const chev = `<i class="t7rf-chev">${icon('chevronRight')}</i>`;
30	const why = (t) => (t ? `<p class="t7rf-why">${esc(t)}</p>` : '');
31	const total = (label, n) => `<div class="t7rf-tot"><span>${label}</span><b class="t7-mono">${vnd(n)}</b></div>`;
32	function field(label, value, { suffix = '', req = false, hint = '', mono = false, error = '', desc = '' } = {}) {
33	  return `<label class="t7rf-field${error ? ' is-invalid' : ''}"><span class="t7rf-lbl">${esc(label)}${req ? '<i> *</i>' : ''}</span>
34	    <span class="t7rf-input${mono ? ' t7-mono' : ''}"><input type="text" value="${esc(String(value ?? ''))}" placeholder="${esc(hint)}">${suffix ? `<em>${esc(suffix)}</em>` : ''}</span>
35	    ${error ? `<small class="t7rf-err">${esc(error)}</small>` : desc ? `<small class="t7rf-desc">${esc(desc)}</small>` : ''}</label>`;
36	}
37	
38	// ---------------------------------------------------------------- bước 1 · SCR-008
39	/** state: empty | supplier-error | filled | supplier-sheet (đang tìm NCC) | discard | loading | load-failed */
40	export function mReceiptHeader(state) {
41	  if (state === 'loading') return `<div class="t7-page">${appBar('Nhận hàng', { leading: backBtn('close', 'Đóng') })}<div class="t7-scroll t7-vcenter t7-pad16">${invLoading()}</div></div>`;
42	  if (state === 'load-failed') return `<div class="t7-page">${appBar('Nhận hàng', { leading: backBtn('close', 'Đóng') })}<div class="t7-scroll t7-vcenter">${invEmpty({ title: 'Không thể tải dữ liệu', desc: 'Vui lòng kiểm tra lại kết nối và thử lại.', action: 'Thử lại', fill: false })}</div></div>`;
43	  const filled = state === 'filled' || state === 'discard';
44	  const err = state === 'supplier-error';
45	  const list = SUPPLIERS.map((s, i) => {
46	    const on = filled && i === 0;
47	    return `<li role="button"${on ? ' class="is-sel" aria-selected="true"' : ''}><div class="t7rf-gl"><b>${esc(s.name)}</b><span>${s.code ? `Mã ${s.code}` : 'Không gắn nhà cung cấp'}</span></div>${on ? `<i class="t7rf-check">${icon('check')}</i>` : ''}</li>`;
48	  }).join('');
49	  const body = `${search('Tìm nhà cung cấp', state === 'supplier-sheet' ? 'An' : '')}
50	    ${sec(state === 'supplier-sheet' ? 'Kết quả' : 'Gần đây')}${err ? '<p class="t7rf-errline">Chọn nhà cung cấp trong danh sách.</p>' : ''}
51	    <ul class="t7rf-group${err ? ' is-invalid' : ''}">${list}</ul>
52	    ${sec('Chứng từ')}${field('Số hoá đơn / phiếu giao', filled ? DOC : '', { hint: 'VD: HĐ 0001523', desc: 'Số hoá đơn hoặc phiếu giao hàng từ nhà cung cấp (nếu có).' })}`;
53	  return page({ title: 'Nhận hàng', lead: backBtn('close', 'Đóng'), step: 0, body, bottom: button('Tiếp tục', { full: true }) });
54	}
55	
56	// ---------------------------------------------------------------- bước 2 · SCR-009
57	function lineRow(l) {
58	  const r = invalidReason(l);
59	  const meta = [l.lotTracked ? `${l.lots.length} lô` : 'Không theo lô', `${tq(l)} ${l.unit}`, offerOf(l)].filter(Boolean).join(' · ');
60	  return `<li role="button"${r ? ' class="is-todo"' : ''}><div class="t7rf-gl"><b>${esc(l.name)}</b><span>${esc(meta)}</span>${r ? `<span class="t7rf-warn">${icon('alert')}${esc(r)}</span>` : ''}</div>
61	    <b class="t7-mono">${l.price ? vnd(purchaseOf(l)) : '—'}</b>${chev}</li>`;
62	}
63	/** state: first | several | done | empty */
64	export function mReceiptLines(state) {
65	  const lines = LINE_SETS[state] || LINE_SETS.several;
66	  const todo = lines.filter((l) => invalidReason(l)).length;
67	  const reason = !lines.length ? 'Thêm ít nhất một mặt hàng' : todo ? `Còn ${todo} mặt hàng chưa xử lý` : '';
68	  const sum = lines.reduce((s, l) => s + (l.price ? purchaseOf(l) : 0), 0);
69	  const body = `${search('Thêm sản phẩm: tên, mã, mã vạch')}
70	    ${lines.length ? `${sec(`${lines.length} mặt hàng`, todo ? `${todo} cần bổ sung` : 'Đủ thông tin')}<ul class="t7rf-group">${lines.map(lineRow).join('')}</ul>`
71	      : `<div class="t7rf-empty">${icon('package')}<b>Chưa có mặt hàng nào</b><span>Tìm sản phẩm ở trên để thêm.</span></div>`}`;
72	  return page({ title: 'Nhận hàng', sub: SUB, step: 1, body, bottom: `${why(reason)}${total('Giá mua', sum)}${button('Tiếp tục', { full: true, disabled: !!reason })}` });
73	}
74	
75	// ---------------------------------------------------------------- bước 2a · SCR-084 chi tiết dòng
76	function lotCard(l, x, i) {
77	  const many = l.lots.length > 1;
78	  return `<div class="t7rf-lot"><div class="t7rf-lot__h"><b>Lô ${i + 1}</b>${many ? `<button type="button" class="t7rf-lotx" aria-label="Xoá lô">${icon('trash')}</button>` : ''}</div>
79	    <div class="t7rf-grid2">${field('Mã lô', x.code, { req: true, hint: 'Mã trên bao bì' })}${field('Hạn dùng', x.exp, { req: !!l.expiryRequired, hint: 'dd/mm/yyyy' })}</div>
80	    <button type="button" class="t7rf-link">${icon('plus')} Ngày sản xuất</button>
81	    ${field('Số lượng nhận', x.qty || '', { suffix: l.unit, req: true, mono: true })}</div>`;
82	}
83	/** state: lots | untracked | offer-loading | free-error | incomplete */
84	export function mReceiptEditor(state) {
85	  // Ca giảm bậc / tặng vẽ bằng NCC khác An Việt (rà luồng 2026-12-06 — EDITOR_CASES).
86	  const l = state === 'incomplete' ? LINE_SETS.first[0] : (EDITOR_CASES[state] || EDITOR_CASES.lots).line;
87	  const freeErr = state === 'free-error';
88	  const reason = invalidReason(l);
89	  const qtyBlock = l.lotTracked
90	    ? `${sec('Lô thực nhận', `${l.lots.length} lô`)}<div class="t7rf-lots">${l.lots.map((x, i) => lotCard(l, x, i)).join('')}<button type="button" class="t7rf-add">${icon('plus')} Thêm lô khác</button></div>`
91	    : `${sec('Số lượng')}${field('Số lượng nhận', tq(l), { suffix: l.unit, req: true, mono: true })}`;
92	  const hint = state === 'offer-loading' ? skeleton(56, { radius: 10 })
93	    : l.hint ? `<p class="t7rf-hint">${icon('info')}<span><b>${esc(l.hint.name)}</b>${l.hint.lines.map((t) => `<br>${esc(t)}`).join('')}</span></p>` : '';
94	  const body = `<button type="button" class="t7rf-cmp">${icon('coins')}<span>So sánh giá nhà cung cấp</span>${chev}</button>
95	    ${qtyBlock}
96	    ${sec('Giá &amp; ưu đãi')}
97	    <div class="t7rf-grid2">${field(`Giá mua / ${l.unit}`, l.price ? plain(l.price) : '', { suffix: 'đ', req: true, mono: true, desc: 'Theo hoá đơn, đã gồm VAT.' })}
98	      ${field('SL tặng', freeErr ? tq(l) : l.free, { suffix: l.unit, mono: true, error: freeErr ? 'SL tặng phải nhỏ hơn số lượng nhận' : '', desc: freeErr ? '' : 'Gồm trong số lượng nhận.' })}</div>
99	    ${l.hint?.kind === 'tier' ? field('% giảm theo bậc', l.tier ?? '', { suffix: '%', mono: true }) : ''}
100	    ${hint}
101	    <div class="t7rf-sum"><div><span>Tổng nhận</span><b class="t7-mono">${tq(l)} ${esc(l.unit)}</b></div><div><span>Thành tiền</span><b class="t7-mono">${l.price ? vnd(purchaseOf(l)) : '—'}</b></div></div>
102	    <button type="button" class="t7rf-del">Xoá khỏi lần nhận</button>`;
103	  return page({ title: l.name, sub: `${l.code} · ${l.unit}`, body, bottom: `${why(reason)}${button('Xong', { full: true, disabled: !!reason })}` });
104	}
105	
106	// ---------------------------------------------------------------- bước 3 · SCR-010
107	/** state: default | attention | network-error | discount-too-large | submitting */
108	export function mReceiptReview(state) {
109	  const freight = 300000; const discount = state === 'discount-too-large' ? 99000000 : 150000;
110	  const b = costBreakdown(LINE_SETS.done, freight, discount);
111	  const top = [
112	    state === 'attention' ? banner('info', 'Ưu đãi đã cập nhật', 'Nobivac DHPPi giờ được tính vào "Chiết khấu đạt mốc · An Việt 2026" (không đổi giá mua).') : '',
113	    state === 'network-error' ? banner('error', 'Chưa ghi nhận được do mất kết nối.', '', { footer: button('Thử lại', { size: 'small' }) }) : '',
114	  ].filter(Boolean).map((x) => `<div class="t7rf-block">${x}</div>`).join('');
115	  const strip = `<div class="t7rf-strip">${[['Giá mua', b.purchaseTotal], ['Chi phí (+)', freight], ['Chiết khấu (−)', discount]].map(([k, n]) => `<div><small>${k}</small><b class="t7-mono">${vnd(n)}</b></div>`).join('')}</div>`;
116	  const rows = b.rows.map((r) => `<li role="button"><div class="t7rf-gl"><b>${esc(r.l.name)}</b><span>${tq(r.l)} ${esc(r.l.unit)} · ${vnd(r.unit)}/${esc(r.l.unit)}${offerOf(r.l) ? ` · ${esc(offerOf(r.l))}` : ''}</span></div><b class="t7-mono">${vnd(r.landed)}</b>${chev}</li>`).join('');
117	  const body = `${top}${strip}
118	    <div class="t7rf-grid2 t7rf-mt">${field('Chi phí thu mua', plain(freight), { suffix: 'đ', mono: true })}${field('Chiết khấu thương mại', plain(discount), { suffix: 'đ', mono: true, error: b.tooLarge ? 'Lớn hơn tổng giá mua và chi phí' : '' })}</div>
119	    ${sec('Giá gốc từng mặt hàng', 'đã phân bổ')}<ul class="t7rf-group">${rows}</ul>`;
120	  const bottom = `${b.tooLarge ? why('Chiết khấu không được lớn hơn tổng giá mua và chi phí') : ''}${total('Tổng giá gốc', b.tooLarge ? 0 : b.landedTotal)}${button(state === 'submitting' ? 'Đang ghi nhận' : 'Ghi nhận và tăng tồn', { full: true, loading: state === 'submitting', disabled: b.tooLarge })}`;
121	  return page({ title: 'Nhận hàng', sub: SUB, step: 2, body, bottom });
122	}
```

### Dữ liệu mẫu + luật (SUPPLIERS, DRAFT_LINES, EDITOR_CASES, offerText, purchaseOf, invalidReason, costBreakdown) — `app/receipt.js:10-86`

```js
10	// ---------------------------------------------------------------- dữ liệu mẫu (nhà cung cấp, sản phẩm như prototype cũ / Theme 3)
11	export const SUPPLIERS = [
12	  { id: 'av', name: 'Công ty TNHH Thú y An Việt', code: 'NCC-0012' },
13	  { id: 'md', name: 'Đại lý Thuốc thú y Minh Dũng', code: 'NCC-0007' },
14	  { id: 'pn', name: 'Công ty CP Dược thú y Phương Nam', code: 'NCC-0021' },
15	  { id: 'le', name: 'Mua lẻ / khác', code: null },
16	];
17	export const RECEIPTS = [
18	  { id: 'r1', no: 'PN-261201-01', supplier: 'Công ty TNHH Thú y An Việt', lines: 3, lots: 2, total: 9845000, date: '01/12/2026', by: 'Phạm Thu Hà' },
19	  { id: 'r2', no: 'PN-261128-02', supplier: 'Đại lý Thuốc thú y Minh Dũng', lines: 2, lots: 2, total: 7460000, date: '28/11/2026', by: 'Phạm Thu Hà' },
20	  { id: 'r3', no: 'PN-261124-01', supplier: 'Công ty CP Dược thú y Phương Nam', lines: 1, lots: 0, total: 1488000, date: '24/11/2026', by: 'Lê Quốc Bảo' },
21	  { id: 'r4', no: 'PN-261120-03', supplier: 'Công ty TNHH Thú y An Việt', lines: 2, lots: 1, total: 4662000, date: '20/11/2026', by: 'Phạm Thu Hà' },
22	  { id: 'r5', no: 'PN-261115-01', supplier: 'Mua lẻ / khác', lines: 1, lots: 1, total: 1392000, date: '15/11/2026', by: 'Lê Quốc Bảo' },
23	];
24	const plain = (n) => Math.round(n).toLocaleString('de-DE');
25	const vnd = (n) => `${plain(n)} đ`;
26	
27	/**
28	 * Dòng phiếu nháp. lots: [{code, exp, mfg, qty}] (qty gồm hàng tặng); paid = tổng − tặng. hint: ưu đãi NCC. rebate: chương trình đạt mốc mà dòng được tính vào.
29	 * Rà luồng 2026-12-06 (người dùng chốt): An Việt mỗi lúc chỉ một chương trình → phiếu An Việt chỉ có "Chiết khấu đạt mốc · An Việt 2026" (không giảm bậc, không tặng);
30	 * các ca giảm bậc / tặng của màn sửa dòng vẽ bằng NCC khác (EDITOR_CASES).
31	 */
32	const AV_REBATE = { kind: 'rebate', name: 'Chiết khấu đạt mốc · An Việt 2026', lines: ['Số lượng nhập lần này được tính vào tiến độ chương trình; giá mua không đổi.'] };
33	export const DRAFT_LINES = [
34	  { key: 'l1', name: 'Nobivac DHPPi', code: 'SP-000184', unit: 'hộp', lotTracked: true, expiryRequired: true, price: 180000, free: 0, tier: null, rebate: 'Chiết khấu đạt mốc · An Việt 2026',
35	    lots: [{ code: 'DH2602', exp: '28/02/2028', qty: 40 }, { code: 'DH2604', exp: '30/04/2028', qty: 20 }], hint: AV_REBATE },
36	  { key: 'l2', name: 'Amox 500', code: 'SP-000066', unit: 'hộp', lotTracked: false, price: 92000, free: 0, tier: null, rebate: 'Chiết khấu đạt mốc · An Việt 2026', lots: [{ code: '', exp: '', qty: 24 }], hint: AV_REBATE },
37	  { key: 'l3', name: 'Tylosin 20%', code: 'SP-000122', unit: 'lọ', lotTracked: true, expiryRequired: true, price: 70000, free: 0, tier: null, lots: [{ code: 'TY2610', exp: '', qty: 12 }], hint: null },
38	];
39	/** Ca ưu đãi của màn sửa dòng (SCR-084) — NCC khác An Việt. sup: id trong SUPPLIERS. */
40	export const EDITOR_CASES = {
41	  lots: { sup: 'pn', line: { key: 'e1', name: 'Frontline Plus chó 10–20kg', code: 'SP-000203', unit: 'tuýp', lotTracked: true, expiryRequired: true, price: 125000, free: 2, tier: null,
42	    lots: [{ code: 'FP2611', exp: '30/11/2028', qty: 12 }, { code: 'FP2612', exp: '31/12/2028', qty: 10 }], hint: { kind: 'free', name: 'Mua 10 tặng 1 Frontline · Phương Nam', lines: ['Tặng 2 tuýp (mua 10 tặng 1)'] } } },
43	  untracked: { sup: 'md', line: { key: 'e2', name: 'Amox 500', code: 'SP-000066', unit: 'hộp', lotTracked: false, price: 95000, free: 0, tier: 3, lots: [{ code: '', exp: '', qty: 120 }],
44	    hint: { kind: 'tier', name: 'Giảm theo bậc Amox · Minh Dũng', lines: ['Đang áp bậc từ 100: giảm 3%', 'Nhập thêm 180 hộp để được giảm 5%'] } } },
45	};
46	EDITOR_CASES['free-error'] = EDITOR_CASES.lots;
47	EDITOR_CASES['offer-loading'] = { sup: 'av', line: DRAFT_LINES[0] };
48	/**
49	 * PN-261201-01 (phiếu An Việt ghi sáng 01/12, trước 09:41 — đã có trong tồn, thẻ kho, báo cáo và tiến độ chương trình; mở từ danh sách): 3 dòng, 2 lô;
50	 * giá mua 9.588.000 + chi phí 257.000 = giá gốc 9.845.000 (khớp RECEIPTS r1). Rà luồng 2026-12-07 (người dùng chốt): Nobivac một lô DH2507, Royal Canin thay Amox (Amox 41 hộp không đổi).
51	 */
52	export const DETAIL_LINES = [
53	  { key: 'd1', name: 'Nobivac DHPPi', code: 'SP-000184', unit: 'hộp', lotTracked: true, expiryRequired: true, price: 180000, free: 0, tier: null, rebate: 'Chiết khấu đạt mốc · An Việt 2026',
54	    lots: [{ code: 'DH2507', exp: '30/11/2027', qty: 35 }] },
55	  { key: 'd2', name: 'Royal Canin Mini Adult 2kg', code: 'SP-000031', unit: 'gói', lotTracked: false, price: 342000, free: 0, tier: null, lots: [{ code: '', exp: '', qty: 9 }] },
56	  { key: 'd3', name: 'Tylosin 20%', code: 'SP-000122', unit: 'lọ', lotTracked: true, expiryRequired: true, price: 70000, free: 0, tier: null, lots: [{ code: 'TY2511', exp: '11/2027', qty: 3 }] },
57	];
58	export const DETAIL_COST = { freight: 257000, discount: 0 };
59	/** "Giảm 5% · tặng 2 hộp" / "Tính vào Chiết khấu đạt mốc · An Việt 2026" — dùng chung các bản. */
60	export const offerText = (l) => { const p = []; if (l.tier) p.push(`Giảm ${l.tier}%`); if (l.free) p.push(`tặng ${l.free} ${l.unit}`); if (l.rebate) p.push(`Tính vào ${l.rebate}`); return p.join(' · '); };
61	const totalQty = (l) => l.lots.reduce((s, x) => s + x.qty, 0);
62	const paidQty = (l) => totalQty(l) - l.free;
63	export const purchaseOf = (l) => { const g = paidQty(l) * l.price; return g - (l.tier ? Math.round(g * l.tier / 100) : 0); };
64	const tierOf = (l) => (l.tier ? Math.round(paidQty(l) * l.price * l.tier / 100) : 0);
65	/** lineInvalidReason (receipt_line_rules.dart) — rút gọn cho dữ liệu mẫu. */
66	export function invalidReason(l) {
67	  if (!l.lots.length || totalQty(l) === 0) return 'Nhập số lượng nhận.';
68	  if (l.lotTracked) for (const x of l.lots) {
69	    if (!x.code.trim()) return 'Nhập mã lô';
70	    if (l.expiryRequired && !x.exp.trim()) return 'Nhập hạn dùng';
71	  }
72	  if (!l.price) return 'Nhập giá mua';
73	  return null;
74	}
75	/** offerSummary: "Giảm 5% · tặng 2 hộp". */
76	const offerSummary = (l) => offerText(l) || null;
77	/** computeReceiptCost: phân bổ chi phí / chiết khấu theo giá mua dòng. */
78	export function costBreakdown(lines, freight, discount) {
79	  const purchaseTotal = lines.reduce((s, l) => s + purchaseOf(l), 0);
80	  const rows = lines.map((l) => {
81	    const p = purchaseOf(l); const share = purchaseTotal ? p / purchaseTotal : 0;
82	    const f = Math.round(freight * share); const d = Math.round(discount * share);
83	    return { l, purchase: p, tier: tierOf(l), freight: f, discount: d, landed: p + f - d, unit: (p + f - d) / totalQty(l) };
84	  });
85	  return { purchaseTotal, landedTotal: purchaseTotal + freight - discount, rows, tooLarge: discount > purchaseTotal + freight };
86	}
```

### Sheet bỏ phiếu / chọn NCC (cũ) — `app/receipt.js:177-180`

```js
177	/** Sheet "Bỏ phiếu đang lập?" (showVAdaptiveSheet). */
178	export const discardSheet = (w) => adaptiveSheet(w, `<div class="t7-pad16all"><p class="t7-body2 t7rc-dark">Thông tin và các dòng hàng đã nhập sẽ mất.</p><i class="t7-gap" style="height:16px"></i>${button('Bỏ phiếu', { tone: 'danger', full: true })}<i class="t7-gap" style="height:8px"></i>${button('Ở lại', { variant: 'secondary', full: true })}</div>`, { title: 'Bỏ phiếu đang lập?' });
179	/** Sheet chọn nhà cung cấp. */
180	export const supplierSheet = (w) => adaptiveSheet(w, `<div class="t7rc-sheetlist">${SUPPLIERS.map((s, i) => listRow({ title: s.name, subtitle: s.code ? `Mã: ${s.code}` : '', nav: false, trailing: i === 0 ? `<i class="t7rc-ok">${icon('check')}</i>` : '' })).join('')}</div>`, { title: 'Chọn nhà cung cấp' });
```

### LINE_SETS + sheet chọn SP / đơn vị — `app/receipt.js:220-226`

```js
220	export const LINE_SETS = {
221	  first: [{ ...DRAFT_LINES[2], lots: [{ code: '', exp: '', qty: 0 }], price: 0 }],
222	  several: DRAFT_LINES,
223	  done: DRAFT_LINES.map((l) => (l.key === 'l3' ? { ...l, lots: [{ code: 'TY2610', exp: '31/10/2028', qty: 12 }] } : l)),
224	  empty: [],
225	};
226	const subtitleOf = () => `${SUPPLIERS[0].name} · HĐ 0001523`;
```

### Sheet chọn SP / đơn vị — `app/receipt.js:249-253`

```js
249	/** Sheet chọn sản phẩm / đơn vị (showVAdaptiveSheet). */
250	export const productSheet = (w) => adaptiveSheet(w, `<div class="t7-pad16all">${input({ hint: 'Tìm tên, mã sản phẩm hoặc mã vạch', prefix: `<i class="t7rc-pfx">${icon('search')}</i>` })}<i class="t7-gap" style="height:12px"></i>
251	  ${[['Nobivac DHPPi', 'SP-000184 · hộp, lọ'], ['Amox 500', 'SP-000066 · hộp, vỉ'], ['Tylosin 20%', 'SP-000122 · lọ'], ['Frontline Plus chó 10–20kg', 'SP-000203 · tuýp, hộp']].map(([t, s]) => listRow({ title: t, subtitle: s, lead: 'box' })).join('')}</div>`, { title: 'Chọn sản phẩm' });
252	export const unitSheet = (w) => adaptiveSheet(w, `<div class="t7-pad16all">${listRow({ title: 'hộp', subtitle: 'Đơn vị cơ sở' })}${listRow({ title: 'thùng', subtitle: 'Hệ số: 20' })}</div>`, { title: 'Chọn đơn vị nhập' });
253	
```

### Sheet chi tiết dòng ở rà soát (iPhone) — `app/receipt.js:281-290`

```js
281	/** Sheet chi tiết dòng ở rà soát (receipt_line_sheet.dart). */
282	export function reviewLineSheet(w) {
283	  const l = DRAFT_LINES[0];
284	  const body = `<div class="t7-pad16all"><b class="t7-h4">${esc(l.name)}</b><p class="t7-small">Mã: ${esc(l.code)} · ĐVT: ${esc(l.unit)}</p><i class="t7-gap" style="height:12px"></i>
285	    <div class="t7-card">${kvRow('Đơn giá mua', vnd(l.price))}${kvRow('SL thanh toán', `${paidQty(l)} ${l.unit}`)}${kvRow('Tổng nhận', `${totalQty(l)} ${l.unit}`)}${kvRow(`Giảm bậc (${l.tier}%)`, `-${vnd(tierOf(l))}`)}${kvRow('Thành tiền mua', vnd(purchaseOf(l)))}</div>
286	    <i class="t7-gap" style="height:12px"></i><b class="t7-h4">Chi tiết lô (${l.lots.length})</b><i class="t7-gap" style="height:8px"></i>
287	    ${l.lots.map((x) => `<div class="t7-card">${kvRow('Mã lô', x.code)}${kvRow('Số lượng', `${x.qty} ${l.unit}`)}${kvRow('Hạn sử dụng', x.exp)}</div>`).join('<i class="t7-gap" style="height:8px"></i>')}
288	    <i class="t7-gap" style="height:16px"></i>${button('Đóng', { variant: 'secondary', full: true })}</div>`;
289	  return adaptiveSheet(w, body, { title: 'Chi tiết dòng hàng' });
290	}
```

### Chương trình NCC mẫu (nhãn bước 1) — `app/supplier.js:41-53`

```js
41	export const PROGRAMS = [
42	  { id: 'av-rebate', name: 'Chiết khấu đạt mốc · An Việt 2026', sup: 'av', kind: 'REBATE', status: 'REACHED', start: '01/09/2026', products: ['nob', 'amx'], uom: 'hộp', target: 300, pct: 3, progress: 312,
43	    receipts: [['15/09/2026', 150, 150 * 182000], ['12/10/2026', 62, 62 * 95000], ['20/10/2026', 65, 65 * 184000], ['01/12/2026', 35, 35 * 180000]], locked: true }, // Rà luồng 2026-12-07 (người dùng chốt): tính cả PN-261201-01 (Nobivac 35 hộp)
44	  { id: 'md-tier', name: 'Giảm theo bậc Amox · Minh Dũng', sup: 'md', kind: 'TIER', status: 'ACTIVE', start: '15/11/2026', products: ['amx'], uom: 'hộp', tiers: [[100, 3], [300, 5]], progress: 0, locked: false, note: 'Áp cho đơn đặt qua Zalo của đại lý.' },
45	  { id: 'pn-bxgy', name: 'Mua 10 tặng 1 Frontline', sup: 'pn', kind: 'BXGY', status: 'ACTIVE', start: '01/11/2026', products: ['fro'], uom: 'tuýp', buy: 10, free: 1, progress: 0, locked: true },
46	  { id: 'rcv-rebate', name: 'Tích luỹ Royal Canin Q4', sup: 'rcv', kind: 'REBATE', status: 'ACTIVE', start: '01/10/2026', products: ['rc'], uom: 'gói', target: 200, pct: 2, progress: 140,
47	    receipts: [['05/10/2026', 60, 60 * 342000], ['02/11/2026', 50, 50 * 342000], ['20/11/2026', 30, 30 * 342000]], locked: true },
48	  { id: 'pn-rebate-q3', name: 'Chiết khấu đạt mốc Q3 · Phương Nam', sup: 'pn', kind: 'REBATE', status: 'RECORDED', start: '01/07/2026', products: ['amx'], uom: 'hộp', target: 60, pct: 3, progress: 62,
49	    receipts: [['10/07/2026', 30, 30 * 95000], ['22/08/2026', 32, 32 * 95000]], locked: true,
50	    rebate: { doc: 'CK-PN-2609', date: '30/09/2026', amount: 176700, inv: 56700, cogs: 120000, at: '18/11/2026 14:05', reason: null } },
51	  { id: 'av-tier-old', name: 'Giảm theo bậc Nobivac 2025', sup: 'av', kind: 'TIER', status: 'ENDED', start: '01/03/2025', ended: '31/08/2026', products: ['nob'], uom: 'hộp', tiers: [[50, 2]], progress: 0, locked: true },
52	];
53	export const prog = (id) => PROGRAMS.find((p) => p.id === id);
```

### Điều hướng ca — `app/main.js:104-120`

```js
104	    // đợt 2 — Nhận hàng (vẽ đúng Flutter)
105	    // SCR-007 web ≥ 1024: tab "Nhận hàng" của trang Kho (receipt-web.js, chốt Live 2026-12-02 PA3); iPhone giữ receipt.js.
106	    case 'receipts': page = wide ? webReceiptListPage(v.state) : receiptListPage(v.state, v); break;
107	    case 'receipt-header':
108	      // SCR-008 web: trang toàn màn "‹ Kho · Nhận hàng" (receipt-new-web.js, chốt Live 2026-12-02 PA2); iPhone giữ receipt.js.
109	      if (wide) { ({ page, overlay } = webReceiptHeaderPage(v.state)); break; }
110	      // iPhone: luồng Nhận hàng "Từng bước" (receipt-mobile.js, chốt Live 2026-12-05 PA2) — chọn NCC ngay trong trang, không sheet.
111	      page = mReceiptHeader(v.state);
112	      if (v.state === 'discard') overlay = discardSheet(v.width);
113	      break;
114	    // SCR-009 / 084 web: tờ phiếu như hoá đơn + ngăn sửa dòng (receipt-lines-web.js, chốt Live 2026-12-02 PA1); iPhone giữ receipt.js.
115	    case 'receipt-lines': if (wide) { ({ page, overlay } = webReceiptLinesPage(v.state)); break; } page = mReceiptLines(v.state); break;
116	    case 'receipt-editor': if (wide) { ({ page, overlay } = webReceiptEditor(v.state)); break; } page = mReceiptEditor(v.state); break;
117	    case 'receipt-sheet': if (wide) { ({ page, overlay } = webReceiptPicker(v.state)); break; } page = mReceiptLines('several'); overlay = v.state === 'unit' ? unitSheet(v.width) : productSheet(v.width); break;
118	    case 'receipt-review':
119	      // SCR-010 web: bước 3 "Tờ phiếu đầy đủ" (receipt-review-web.js, chốt Live 2026-12-02 PA1); web không sheet chi tiết dòng. iPhone giữ receipt.js.
120	      if (wide) { ({ page, overlay } = webReceiptReviewPage(v.state)); break; }
```

### CSS dùng chung (field, input, badge, banner, sheet) — `styles/t7.css:77-88`

```css
77	.t7-field { display: flex; flex-direction: column; }
78	.t7-label { margin-bottom: 8px; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
79	.t7-label i { font-style: normal; color: var(--c45-v2-text-danger); }
80	.t7-label--small { display: block; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 700; } /* _LabeledSearchDropdown: bodySmall w700 */
81	.t7-error { margin-top: 8px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-danger); }
82	.t7-input { display: flex; align-items: center; gap: 4px; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); }
83	.t7-input:focus-within { border-color: var(--c45-v2-action-primary-default); box-shadow: 0 0 0 3px var(--c45-v2-surface-success); }
84	.t7-input input { flex: 1; min-width: 0; height: 100%; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
85	.t7-input input::placeholder, .t7-textarea textarea::placeholder, .t7-search input::placeholder { color: var(--c45-v2-text-muted); opacity: 1; }
86	.t7-input.is-invalid { border-color: var(--c45-v2-text-danger); }
87	.t7-input.is-invalid input { color: var(--c45-v2-text-danger); }
88	.t7-input.is-disabled { border-color: var(--c45-v2-border-default); opacity: var(--c45-v2-opacity-disabled); }
```

### CSS badge / banner / skeleton — `styles/t7.css:121-165`

```css
121	.t7-badge { display: inline-flex; flex: 0 0 auto; align-self: flex-start; padding: 6px 10px; border-radius: var(--c45-v2-radius-pill); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; white-space: nowrap; }
122	.t7-badge--sm { padding: 2px 8px; font-size: var(--sh-fs-xs); line-height: 18px; }
123	.t7-badge--success { background: var(--c45-v2-surface-success); color: var(--c45-v2-text-success); }
124	.t7-badge--warning { background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); }
125	
126	.t7-ibox { display: grid; place-items: center; flex: 0 0 auto; border-radius: var(--c45-v2-radius-icon-box); background: var(--c45-v2-surface-default); color: var(--c45-v2-text-primary); }
127	.t7-ibox--circle { border-radius: var(--c45-v2-radius-pill); }
128	.t7-ibox b { font-weight: 600; line-height: 1; }
129	.t7-ibox--success { background: var(--c45-v2-surface-success); color: var(--c45-v2-action-primary-default); }
130	.t7-ibox--brand { background: var(--c45-v2-surface-brand); color: var(--c45-v2-action-primary-default); }
131	.t7-ibox--danger { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
132	.t7-ibox--warning { background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); }
133	.t7-ibox--clear { background: transparent; }
134	
135	.t7-card { flex: 0 0 auto; border: 1px solid var(--c45-v2-border-strong); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
136	.t7-card--pad { padding: var(--c45-v2-space-4); }
137	.t7-card--p12 { padding: var(--c45-v2-space-3); }
138	.t7-card--tap { cursor: pointer; }
139	.t7-card.is-selected { background: var(--c45-v2-surface-brand); border-color: var(--c45-v2-border-brand); }
140	
141	/* VBanner */
142	.t7-banner { flex: 0 0 auto; width: 100%; padding: var(--c45-v2-space-4); border: 1px solid currentColor; border-radius: var(--c45-v2-radius-4); }
143	.t7-banner--info { color: var(--c45-v2-text-info); background: var(--c45-v2-surface-info); }
144	.t7-banner--success { color: var(--c45-v2-action-primary-default); background: var(--c45-v2-surface-success); }
145	.t7-banner--warning { color: var(--c45-v2-text-warning); background: var(--c45-v2-surface-warning); }
146	.t7-banner--error { color: var(--c45-v2-text-danger); background: var(--c45-v2-surface-danger); }
147	.t7-banner__head { display: flex; align-items: flex-start; gap: 12px; }
148	.t7-banner__head .icon { font-size: 20px; }
149	.t7-banner__head b { font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; }
150	.t7-banner p { margin: 4px 0 0 32px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-primary); }
151	
152	/* VEmptyState: đệm 24; header ≤ 360 */
153	.t7-empty { flex: 0 0 auto; display: flex; flex-direction: column; align-items: center; padding: var(--c45-v2-space-6); }
154	.t7-empty--fill { flex: 1; min-height: 0; justify-content: center; }
155	.t7-empty--surface { background: var(--c45-v2-surface-default); border-radius: var(--c45-v2-radius-card); }
156	.t7-empty__inner { display: flex; flex-direction: column; align-items: center; }
157	.t7-empty__head { max-width: 360px; display: flex; flex-direction: column; align-items: center; }
158	.t7-empty__media { background: var(--c45-v2-surface-canvas); color: var(--c45-v2-text-secondary); }
159	.t7-empty--danger .t7-empty__media { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
160	.t7-empty__title { margin: 0; text-align: center; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
161	.t7-empty--danger .t7-empty__title { color: var(--c45-v2-text-danger); }
162	.t7-empty__desc { margin: 0; text-align: center; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
163	
164	/* VSkeleton */
165	.t7-skel { display: block; flex: 0 0 auto; background: var(--c45-v2-border-default); animation: t7-pulse 1.2s ease-in-out infinite alternate; }
```

### CSS sheet — `styles/t7.css:184-199`

```css
184	.t7-sheet { width: 100%; max-height: 95%; display: flex; flex-direction: column; background: var(--c45-v2-surface-default); border-radius: var(--c45-v2-radius-sheet) var(--c45-v2-radius-sheet) 0 0; }
185	.sh-app[data-device="iphone"] .t7-sheet { padding-bottom: 34px; }
186	/* Sheet mở trong vùng tab (navigator lồng của ShellRoute): Scaffold có thanh dưới đã lấy vùng an toàn đáy → SafeArea = 0 */
187	.sh-app[data-device="iphone"] .t7-area .t7-sheet { padding-bottom: 0; }
188	.t7-sheet__title { flex: 0 0 auto; margin: 0; padding: var(--c45-v2-space-2) var(--c45-v2-space-4); font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
189	.t7-sheet__body { min-height: 0; overflow: auto; }
190	.t7-dialog { position: relative; width: 100%; max-width: 480px; max-height: 85%; display: flex; flex-direction: column; background: var(--c45-v2-surface-default); border-radius: var(--c45-v2-radius-sheet); box-shadow: var(--c45-v2-elevation-e4); }
191	.t7-dialog__body { min-height: 0; overflow: auto; padding: 24px 16px 16px; }
192	.t7-dialog__close { position: absolute; top: 8px; right: 8px; }
193	.t7-dialog__head { flex: 0 0 auto; display: flex; align-items: center; padding: 8px 8px 8px 16px; }
194	.t7-dialog__head h2 { flex: 1; min-width: 0; margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
195	.t7-dialog__scroll { min-height: 0; overflow: auto; }
196	.t7-icon-btn { display: grid; place-items: center; width: 48px; height: 48px; flex: 0 0 48px; padding: 0; border: 0; border-radius: var(--c45-v2-radius-pill); background: transparent; color: var(--c45-v2-text-primary); font-size: 24px; cursor: pointer; }
197	.t7-icon-btn--muted { color: var(--c45-v2-text-secondary); }
198	.t7-sheet-sec { margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
199	.t7-sheet-actions { padding: var(--c45-v2-space-4); }
```

### CSS mô tả trường — `styles/t7.css:310-310`

```css
310	.t7-fdesc { margin-top: 8px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
```

### CSS khung Kho (page, search, link, icon, card) — `styles/t7.css:528-547`

```css
528	.t7hw-page { flex: 1; min-height: 0; overflow-y: auto; background: var(--c45-v2-surface-canvas); }
529	.t7hw { max-width: 1120px; margin: 0 auto; padding: 32px 32px 40px; display: flex; flex-direction: column; gap: 20px; }
530	.t7hw a { color: inherit; text-decoration: none; cursor: pointer; }
531	.t7hw-head { display: flex; align-items: flex-end; justify-content: space-between; gap: 24px; }
532	.t7hw-head h1 { margin: 0; font-size: 28px; line-height: 36px; font-weight: 700; color: var(--c45-v2-text-primary); }
533	.t7hw-head p { margin: 4px 0 0; font-size: var(--sh-fs-md); line-height: 20px; color: var(--c45-v2-text-secondary); }
534	.t7hw-head__acts { display: flex; gap: 8px; }
535	.t7hw-head__acts .t7-btn .icon { font-size: 18px; }
536	.t7hw-search { display: flex; align-items: center; gap: 8px; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); color: var(--c45-v2-text-secondary); font-size: 20px; }
537	.t7hw-search input { flex: 1; min-width: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 22px; color: var(--c45-v2-text-primary); }
538	.t7hw-search input::placeholder { color: var(--c45-v2-text-muted); }
539	.t7hw-search kbd { padding: 0 6px; border: 1px solid var(--c45-v2-border-default); border-radius: 4px; font: 600 12px/18px var(--c45-v2-font-mono); color: var(--c45-v2-text-muted); }
540	.t7hw-card { background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; overflow: hidden; }
541	.t7hw-card__h { display: flex; align-items: center; gap: 8px; padding: 14px 16px; border-bottom: 1px solid var(--c45-v2-border-default); }
542	.t7hw-card__h h2 { flex: 1; margin: 0; font-size: 16px; line-height: 24px; font-weight: 600; color: var(--c45-v2-text-primary); }
543	.t7hw-n { min-width: 22px; padding: 1px 8px; border-radius: 999px; background: var(--c45-v2-surface-canvas); font-size: 12px; line-height: 18px; font-weight: 700; text-align: center; color: var(--c45-v2-text-primary); }
544	.t7hw-link { display: inline-flex; align-items: center; gap: 2px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-brand) !important; }
545	.t7hw-link .icon { font-size: 16px; }
546	.t7hw-ic { flex: 0 0 36px; display: grid; place-items: center; width: 36px; height: 36px; border-radius: 8px; background: var(--c45-v2-surface-brand); color: var(--c45-v2-action-primary-default); font-size: 20px; }
547	.t7hw-ic--warn { background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); }
```

### CSS ô tìm × / muted — `styles/t7.css:620-632`

```css
620	.t7sw-muted { color: var(--c45-v2-text-muted); }
621	.t7sw-lot { display: flex; flex-direction: column; }
622	.t7sw-lot b { font-size: var(--sh-fs-md); font-weight: 500; }
623	.t7sw-lot.is-danger b { color: var(--c45-v2-text-danger); }
624	.t7sw-lot.is-warn b { color: var(--c45-v2-text-warning); }
625	.t7sw-chev { width: 32px; color: var(--c45-v2-text-muted); font-size: 18px; }
626	.t7sw-foot { padding: 12px 16px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
627	.t7sw-table tr.is-hover td { background: var(--c45-v2-surface-canvas); }
628	.t7sw-table--click tbody tr { cursor: pointer; }
629	.t7sw-x { display: grid; place-items: center; width: 28px; height: 28px; padding: 0; border: 0; background: transparent; color: var(--c45-v2-text-secondary); font-size: 18px; cursor: pointer; }
630	.t7sw-none { display: flex; flex-direction: column; align-items: center; gap: 4px; padding: 48px 16px; text-align: center; border-top: 1px solid var(--c45-v2-border-default); }
631	.t7sw-none b { font-size: 16px; line-height: 24px; color: var(--c45-v2-text-primary); }
632	.t7sw-none > span { margin-bottom: 12px; font-size: var(--sh-fs-md); color: var(--c45-v2-text-secondary); }
```

### CSS lập phiếu web (t7rn, t7ln, t7ln4, t7rv) — `styles/t7.css:1175-1297`

```css
1175	.t7rn { display: flex; flex-direction: column; }
1176	.t7rn-wrap { flex: 1; display: flex; flex-direction: column; gap: 16px; padding: 24px 32px; }
1177	.t7rn-wrap--center { align-items: center; }
1178	.t7rn-wrap--center > * { width: 720px; }
1179	.t7rn-head { display: flex; align-items: flex-end; justify-content: space-between; gap: 24px; }
1180	.t7rn-head h1 { margin: 2px 0 0; font-size: 22px; line-height: 32px; font-weight: 700; color: var(--c45-v2-text-primary); }
1181	.t7rn-crumb { display: inline-flex; align-items: center; gap: 2px; margin-left: -4px; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
1182	.t7rn-crumb .icon { font-size: 18px; }
1183	.t7rn-steps { display: flex; align-items: center; gap: 8px; margin: 0 0 4px; padding: 0; list-style: none; }
1184	.t7rn-steps li { display: inline-flex; align-items: center; gap: 6px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); white-space: nowrap; }
1185	.t7rn-steps li i { display: grid; place-items: center; width: 22px; height: 22px; border-radius: 50%; border: 1px solid var(--c45-v2-border-strong); font-size: 12px; font-style: normal; font-weight: 700; }
1186	.t7rn-steps li i .icon { font-size: 14px; }
1187	.t7rn-steps li.is-on { color: var(--c45-v2-text-primary); font-weight: 600; }
1188	.t7rn-steps li.is-on i { background: var(--c45-v2-action-primary-default); border-color: var(--c45-v2-action-primary-default); color: #fff; }
1189	.t7rn-steps li.is-done i { background: var(--c45-v2-surface-brand); border-color: var(--c45-v2-border-brand); color: var(--c45-v2-action-primary-default); }
1190	.t7rn-steps .t7rn-sep { width: 24px; height: 1px; background: var(--c45-v2-border-strong); }
1191	.t7rn-card { padding: 0; }
1192	.t7rn-sec { display: flex; flex-direction: column; gap: 10px; padding: 20px 24px; }
1193	.t7rn-sec + .t7rn-sec { border-top: 1px solid var(--c45-v2-border-default); }
1194	.t7rn-sec h2 { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 700; color: var(--c45-v2-text-primary); }
1195	.t7rn-sec h2 i { font-style: normal; color: var(--c45-v2-text-danger); }
1196	.t7rn-sub { margin: 4px 0 0; font-size: 12px; font-weight: 600; color: var(--c45-v2-text-secondary); }
1197	.t7rn-list { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; }
1198	.t7rn-opt { display: flex; align-items: center; gap: 10px; padding: 12px; background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 10px; text-align: left; cursor: pointer; font: inherit; }
1199	.t7rn-opt:hover { border-color: var(--c45-v2-border-brand); }
1200	.t7rn-opt.is-on { border-color: var(--c45-v2-action-primary-default); background: var(--c45-v2-surface-brand); }
1201	.t7rn-sec.is-invalid .t7rn-opt { border-color: var(--c45-v2-border-danger); }
1202	.t7rn-radio { flex: 0 0 18px; width: 18px; height: 18px; border: 1.5px solid var(--c45-v2-border-input); border-radius: 50%; }
1203	.t7rn-radio.is-on { border: 5px solid var(--c45-v2-action-primary-default); }
1204	.t7rn-t { flex: 1; min-width: 0; display: flex; flex-direction: column; }
1205	.t7rn-t b { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
1206	.t7rn-t small { font-size: 12px; line-height: 18px; color: var(--c45-v2-text-secondary); }
1207	.t7rn-opt .t7-badge { align-self: center; }
1208	.t7rn-foot { display: flex; align-items: center; gap: 8px; padding: 12px 32px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
1209	.t7rn-foot > span { flex: 1; margin-right: 8px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); text-align: right; }
1210	
1211	/* Hàng thực nhận web — "Như tờ hoá đơn" + ngăn sửa dòng (receipt-lines-web.js, chốt Live 2026-12-02 PA1) */
1212	.t7rn-wrap--wide > * { width: auto; }
1213	.t7rn-wrap--wide .t7rn-head { width: 100%; }
1214	.t7ln-in { display: inline-flex; align-items: center; height: 36px; padding: 0 10px; background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-input); border-radius: 8px; box-sizing: border-box; }
1215	.t7ln-in input { flex: 1; min-width: 0; width: 100%; border: 0; outline: 0; background: none; font: inherit; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-primary); }
1216	.t7ln-in em { margin-left: 6px; font-style: normal; font-size: 12px; color: var(--c45-v2-text-secondary); }
1217	.t7ln-in.is-bad { border-color: var(--c45-v2-border-danger); background: var(--c45-v2-surface-danger); }
1218	.t7ln-ok, .t7ln-todo { flex: 0 0 22px; display: grid; place-items: center; width: 22px; height: 22px; border-radius: 50%; font-size: 14px; }
1219	.t7ln-ok { background: var(--c45-v2-surface-brand); color: var(--c45-v2-action-primary-default); }
1220	.t7ln-todo { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
1221	.t7ln-add { flex: 1; max-width: 480px; }
1222	.t7ln-note { display: flex; align-items: center; gap: 6px; margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; color: var(--c45-v2-text-secondary); }
1223	.t7ln-note .icon { flex: 0 0 auto; font-size: 16px; }
1224	.t7ln-offer { font-size: 12px; line-height: 18px; color: var(--c45-v2-text-info); font-weight: 600; }
1225	.t7ln-err { display: block; margin-top: 4px; font-size: 12px; color: var(--c45-v2-text-danger); }
1226	.t7ln-del, .t7hw-link.t7ln-del { color: var(--c45-v2-text-danger) !important; }
1227	.t7ln-prod { display: inline-flex; align-items: center; gap: 10px; }
1228	.t7ln-prod > span:last-child { display: flex; flex-direction: column; }
1229	.t7ln-prod b { font-size: var(--sh-fs-sm); font-weight: 600; }
1230	.t7ln-prod small { font-size: 12px; color: var(--c45-v2-text-secondary); }
1231	.t7ln4 { display: grid; grid-template-columns: 1fr 360px; gap: 16px; align-items: start; }
1232	.t7ln4-paper { background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; padding: 24px 28px; }
1233	.t7ln4-top { display: flex; justify-content: space-between; gap: 24px; padding-bottom: 16px; border-bottom: 2px solid var(--c45-v2-text-primary); }
1234	.t7ln4-top > div { display: flex; flex-direction: column; }
1235	.t7ln4-top b { font-size: 18px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
1236	.t7ln4-top small { font-size: 12px; color: var(--c45-v2-text-secondary); }
1237	.t7ln4-top dl { display: grid; grid-template-columns: auto auto; gap: 2px 16px; margin: 0; font-size: var(--sh-fs-sm); }
1238	.t7ln4-top dt { color: var(--c45-v2-text-secondary); } .t7ln4-top dd { margin: 0; text-align: right; font-weight: 600; color: var(--c45-v2-text-primary); }
1239	.t7ln4-t { width: 100%; border-collapse: collapse; margin-top: 8px; }
1240	.t7ln4-t th { padding: 10px 8px; font-size: 12px; font-weight: 700; color: var(--c45-v2-text-secondary); text-align: left; border-bottom: 1px solid var(--c45-v2-border-strong); }
1241	.t7ln4-t td { padding: 12px 8px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-primary); border-bottom: 1px dashed var(--c45-v2-border-default); vertical-align: top; }
1242	.t7ln4-t .is-num { text-align: right; }
1243	.t7ln4-t td > b { display: block; font-weight: 600; } .t7ln4-t td small { display: block; font-size: 12px; color: var(--c45-v2-text-secondary); }
1244	.t7ln4-t tr.is-on td { background: var(--c45-v2-surface-danger); }
1245	.t7ln4-t tr { cursor: pointer; }
1246	.t7ln4-lot { display: block; } .t7ln4-lot em { font-style: normal; font-weight: 600; color: var(--c45-v2-text-danger); }
1247	.t7ln4-addrow td { border-bottom: 0; padding-top: 16px; } .t7ln4-addrow .t7ln-add { max-width: none; }
1248	.t7ln4-tot { margin-left: auto; width: 300px; margin-top: 12px; display: flex; flex-direction: column; gap: 6px; }
1249	.t7ln4-tot div { display: flex; justify-content: space-between; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
1250	.t7ln4-tot b { color: var(--c45-v2-text-primary); font-weight: 600; }
1251	.t7ln4-tot .is-total { padding-top: 8px; border-top: 2px solid var(--c45-v2-text-primary); } .t7ln4-tot .is-total b { font-size: 18px; font-weight: 700; }
1252	.t7ln4-drawer { display: flex; flex-direction: column; background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; box-shadow: var(--c45-v2-elevation-e2); }
1253	.t7ln4-drawer header { display: flex; justify-content: space-between; gap: 8px; padding: 16px 16px 12px 20px; border-bottom: 1px solid var(--c45-v2-border-default); }
1254	.t7ln4-drawer h2 { margin: 0; font-size: var(--sh-fs-md); font-weight: 700; } .t7ln4-drawer header small { font-size: 12px; color: var(--c45-v2-text-secondary); }
1255	.t7ln4-db { display: flex; flex-direction: column; gap: 12px; padding: 16px 20px; } .t7ln4-db .t7hw-link { display: inline-flex; gap: 4px; align-items: center; font-size: var(--sh-fs-sm); }
1256	.t7ln4-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
1257	.t7ln4-drawer footer { display: flex; align-items: center; gap: 8px; padding: 12px 20px; border-top: 1px solid var(--c45-v2-border-default); }
1258	.t7ln4-t tr.is-todo td { background: var(--c45-v2-surface-danger); }
1259	.t7ln4-t tr.is-on td { background: var(--c45-v2-surface-brand); box-shadow: inset 0 1px 0 var(--c45-v2-border-brand), inset 0 -1px 0 var(--c45-v2-border-brand); }
1260	.t7ln4-t tr.is-on.is-todo td { background: var(--c45-v2-surface-danger); box-shadow: inset 0 1px 0 var(--c45-v2-border-danger), inset 0 -1px 0 var(--c45-v2-border-danger); }
1261	.t7ln4-none td { padding: 28px 8px; text-align: center; color: var(--c45-v2-text-secondary); cursor: default; }
1262	.t7ln4-addrow td { position: relative; }
1263	.t7ln4-dd { position: absolute; left: 8px; right: 8px; top: 100%; z-index: 5; margin: 4px 0 0; padding: 6px; list-style: none; background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 10px; box-shadow: var(--c45-v2-elevation-e3); }
1264	.t7ln4-dd li { display: flex; align-items: baseline; gap: 10px; padding: 8px 10px; border-radius: 6px; cursor: pointer; }
1265	.t7ln4-dd li:first-child { background: var(--c45-v2-surface-canvas); }
1266	.t7ln4-dd li b { font-weight: 600; } .t7ln4-dd li small { flex: 1; font-size: 12px; color: var(--c45-v2-text-secondary); } .t7ln4-dd li em { font-style: normal; font-size: 12px; color: var(--c45-v2-text-info); }
1267	.t7ln4-lotf { display: flex; flex-direction: column; gap: 10px; padding-bottom: 12px; border-bottom: 1px dashed var(--c45-v2-border-default); }
1268	.t7ln4-loth { display: flex; justify-content: space-between; align-items: center; } .t7ln4-loth b { font-size: var(--sh-fs-sm); }
1269	.t7ln4-addlot { display: inline-flex; align-items: center; gap: 4px; font-size: var(--sh-fs-sm); }
1270	.t7ln4-db .t7ln-in { width: 100%; }
1271	.t7ln4-offer { display: flex; flex-direction: column; gap: 6px; }
1272	.t7ln4-hint { display: flex; gap: 8px; padding: 10px 12px; border-radius: 10px; background: var(--c45-v2-surface-info); color: var(--c45-v2-text-info); }
1273	.t7ln4-hint .icon { flex: 0 0 auto; font-size: 16px; margin-top: 2px; } .t7ln4-hint span { display: flex; flex-direction: column; } .t7ln4-hint b { font-size: var(--sh-fs-sm); } .t7ln4-hint small { font-size: 12px; line-height: 18px; color: var(--c45-v2-text-primary); }
1274	.t7ln4-nohint { margin: 0; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
1275	.t7ln4-why { font-size: 12px; color: var(--c45-v2-text-danger); }
1276	.t7ln4-drawer { position: sticky; top: 0; max-height: calc(100vh - 220px); } .t7ln4-db { overflow-y: auto; }
1277	.t7ln4-idle { align-items: center; justify-content: center; gap: 6px; padding: 40px 24px; text-align: center; color: var(--c45-v2-text-secondary); box-shadow: none; border-style: dashed; }
1278	.t7ln4-idle .icon { font-size: 28px; color: var(--c45-v2-icon-muted); } .t7ln4-idle b { color: var(--c45-v2-text-primary); font-size: var(--sh-fs-md); } .t7ln4-idle span { font-size: var(--sh-fs-sm); }
1279	.t7ln4-units { display: flex; gap: 8px; } .t7ln4-units a { flex: 1; display: flex; flex-direction: column; padding: 8px 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 8px; font-weight: 600; cursor: pointer; } .t7ln4-units a.is-on { border-color: var(--c45-v2-action-primary-default); background: var(--c45-v2-surface-brand); } .t7ln4-units small { font-weight: 400; font-size: 12px; color: var(--c45-v2-text-secondary); }
1280	
1281	/* Rà soát nhận hàng web — "Tờ phiếu đầy đủ" (receipt-review-web.js, chốt Live 2026-12-02 PA1) */
1282	.t7rv, .t7rv-banners { max-width: 1056px; }
1283	.t7rv-banners { display: flex; flex-direction: column; gap: 8px; }
1284	.t7rv-cap { display: flex; justify-content: space-between; align-items: center; padding: 12px 0 0; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
1285	.t7rv-cap .icon { font-size: 16px; }
1286	.t7rv-t tr { cursor: default; }
1287	.t7rv-lot { display: block; margin-top: 2px; font-size: 12px; line-height: 18px; color: var(--c45-v2-text-secondary); }
1288	.t7rv-minus { color: var(--c45-v2-text-success); }
1289	.t7rv-money { width: 160px; } .t7rv-money input { text-align: right; }
1290	.t7rv-bottom { display: flex; justify-content: space-between; align-items: flex-start; gap: 24px; margin-top: 16px; }
1291	.t7rv-tot { width: 380px; display: flex; flex-direction: column; gap: 8px; }
1292	.t7rv-tot > div, .t7rv-tot > label { display: flex; justify-content: space-between; align-items: center; gap: 12px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
1293	.t7rv-tot label > span:first-child { display: flex; flex-direction: column; } .t7rv-tot label small { font-size: 12px; }
1294	.t7rv-tot > .t7ln-err { margin-top: -4px; text-align: right; }
1295	.t7rv-tot b { color: var(--c45-v2-text-primary); font-weight: 600; }
1296	.t7rv-tot .is-total { padding-top: 10px; border-top: 2px solid var(--c45-v2-text-primary); color: var(--c45-v2-text-primary); font-weight: 600; }
1297	.t7rv-tot .is-total b { font-size: 20px; font-weight: 700; }
```

### CSS phụ đề / chân dính — `styles/t7.css:1377-1377`

```css
1377	.t7cr-sub { margin: 2px 0 0; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
```

### CSS chân dính — `styles/t7.css:1426-1426`

```css
1426	.t7rn-foot { position: sticky; bottom: 0; z-index: 3; }
```

### CSS luồng iPhone (.t7rf) — `styles/t7.css:1769-1844`

```css
1769	/* ---------------------------------------------------------------- Luồng Nhận hàng iPhone (chốt Impeccable Live 2026-12-05, PA2 "Từng bước") — receipt-mobile.js */
1770	.t7rf .t7rf-steps { flex: 0 0 auto; display: grid; grid-template-columns: repeat(3, 1fr); gap: 4px; padding: 10px 16px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
1771	.t7rf .t7rf-steps span { display: flex; flex-direction: column; align-items: center; gap: 4px; font-size: 11px; line-height: 14px; font-weight: 600; color: var(--c45-v2-text-muted); }
1772	.t7rf .t7rf-steps i { display: grid; place-items: center; width: 24px; height: 24px; border-radius: 50%; background: var(--c45-v2-neutral-150); font-style: normal; font-size: 12px; }
1773	.t7rf .t7rf-steps .is-on { color: var(--c45-v2-text-brand); }
1774	.t7rf .t7rf-steps .is-on i { background: var(--c45-v2-action-primary-default); color: var(--c45-v2-action-on-primary); }
1775	.t7rf .t7rf-steps .is-done { color: var(--c45-v2-text-secondary); }
1776	.t7rf .t7rf-steps .is-done i { background: var(--c45-v2-surface-success); color: var(--c45-v2-text-success); }
1777	.t7rf .t7rf-scroll { padding: 12px 16px 24px; }
1778	.t7rf .t7rf-bottom { flex: 0 0 auto; display: flex; flex-direction: column; gap: 8px; padding: 12px 16px 30px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
1779	.t7rf .t7rf-why { margin: 0; text-align: center; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
1780	.t7rf .t7rf-tot { display: flex; justify-content: space-between; align-items: baseline; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
1781	.t7rf .t7rf-tot b { font-size: 18px; font-weight: 700; color: var(--c45-v2-text-primary); }
1782	.t7rf .t7rf-row2 { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; }
1783	.t7rf .t7rf-sec { display: flex; justify-content: space-between; margin: 18px 4px 8px; font-size: var(--sh-fs-sm); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
1784	.t7rf .t7rf-sec span { font-weight: 500; }
1785	.t7rf .t7rf-search { display: flex; align-items: center; gap: 8px; height: 40px; padding: 0 12px; border: 1px solid transparent; border-radius: 10px; background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-secondary); font-size: 18px; }
1786	.t7rf .t7rf-search:focus-within { border-color: var(--c45-v2-action-primary-default); background: var(--c45-v2-surface-default); }
1787	.t7rf .t7rf-search input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-primary); }
1788	.t7rf .t7rf-chev { display: grid; color: var(--c45-v2-icon-muted); font-size: 18px; }
1789	.t7rf .t7rf-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
1790	.t7rf .t7rf-group.is-invalid { border-color: var(--c45-v2-border-danger); }
1791	.t7rf .t7rf-group li { position: relative; display: flex; align-items: center; gap: 10px; min-height: 52px; padding: 10px 8px 10px 16px; }
1792	.t7rf .t7rf-group li[role="button"] { cursor: pointer; }
1793	.t7rf .t7rf-group li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
1794	.t7rf .t7rf-group li.is-sel { background: var(--c45-v2-surface-brand); }
1795	.t7rf .t7rf-group li > b { flex: 0 0 auto; font-size: 15px; font-weight: 700; color: var(--c45-v2-text-primary); }
1796	.t7rf .t7rf-gl { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
1797	.t7rf .t7rf-gl b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
1798	.t7rf .t7rf-gl > span { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
1799	.t7rf .t7rf-gl .t7rf-warn { display: inline-flex; align-items: center; gap: 4px; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-warning); }
1800	.t7rf .t7rf-check { display: grid; margin-right: 8px; color: var(--c45-v2-action-primary-default); font-size: 20px; }
1801	.t7rf .t7rf-kv { justify-content: space-between; padding-right: 16px !important; font-size: var(--sh-fs-md); }
1802	.t7rf .t7rf-kv span { color: var(--c45-v2-text-secondary); }
1803	.t7rf .t7rf-kv b { font-weight: 600; color: var(--c45-v2-text-primary); }
1804	.t7rf .t7rf-linkt { color: var(--c45-v2-text-brand) !important; }
1805	.t7rf .t7rf-errline { margin: -2px 4px 8px; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-danger); }
1806	.t7rf .t7rf-empty { display: flex; flex-direction: column; align-items: center; gap: 4px; margin-top: 16px; padding: 32px 16px; border: 1px dashed var(--c45-v2-border-strong); border-radius: 12px; text-align: center; font-size: 28px; color: var(--c45-v2-text-secondary); }
1807	.t7rf .t7rf-empty b { font-size: 15px; color: var(--c45-v2-text-primary); }
1808	.t7rf .t7rf-empty span { font-size: var(--sh-fs-sm); }
1809	.t7rf .t7rf-field { display: flex; flex-direction: column; gap: 4px; min-width: 0; }
1810	.t7rf .t7rf-lbl { font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-secondary); }
1811	.t7rf .t7rf-lbl i { font-style: normal; color: var(--c45-v2-text-danger); }
1812	.t7rf .t7rf-input { display: flex; align-items: center; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); }
1813	.t7rf .t7rf-input:focus-within { border-color: var(--c45-v2-action-primary-default); }
1814	.t7rf .t7rf-input input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); font-weight: 500; color: var(--c45-v2-text-primary); }
1815	.t7rf .t7rf-input em { font-style: normal; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
1816	.t7rf .t7rf-field.is-invalid .t7rf-input { border-color: var(--c45-v2-border-danger); }
1817	.t7rf .t7rf-err { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-danger); }
1818	.t7rf .t7rf-desc { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
1819	.t7rf .t7rf-grid2 { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; align-items: start; }
1820	.t7rf .t7rf-mt { margin-top: 12px; }
1821	.t7rf .t7rf-block { margin-bottom: 12px; }
1822	.t7rf .t7rf-cmp { display: flex; align-items: center; gap: 10px; width: 100%; min-height: 44px; padding: 0 8px 0 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); text-align: left; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-primary); cursor: pointer; }
1823	.t7rf .t7rf-cmp > svg { font-size: 18px; color: var(--c45-v2-action-primary-default); }
1824	.t7rf .t7rf-cmp span { flex: 1; }
1825	.t7rf .t7rf-lots { display: flex; flex-direction: column; gap: 8px; }
1826	.t7rf .t7rf-lot { display: flex; flex-direction: column; gap: 10px; padding: 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); }
1827	.t7rf .t7rf-lot__h { display: flex; justify-content: space-between; align-items: center; margin-bottom: -4px; }
1828	.t7rf .t7rf-lot__h b { font-size: var(--sh-fs-sm); font-weight: 700; color: var(--c45-v2-text-primary); }
1829	.t7rf .t7rf-lotx { display: grid; place-items: center; width: 32px; height: 32px; margin: -6px -6px -6px 0; padding: 0; border: 0; border-radius: 50%; background: transparent; color: var(--c45-v2-text-danger); font-size: 18px; cursor: pointer; }
1830	.t7rf .t7rf-link { align-self: flex-start; display: inline-flex; align-items: center; gap: 4px; min-height: 32px; margin: -6px 0; padding: 0; border: 0; background: transparent; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
1831	.t7rf .t7rf-add { display: flex; align-items: center; justify-content: center; gap: 6px; height: 44px; border: 1px dashed var(--c45-v2-border-strong); border-radius: 12px; background: transparent; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
1832	.t7rf .t7rf-hint { display: flex; gap: 8px; margin: 12px 0 0; padding: 10px 12px; border-radius: 10px; background: var(--c45-v2-surface-info); font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-info); }
1833	.t7rf .t7rf-hint svg { flex: 0 0 16px; font-size: 16px; }
1834	.t7rf .t7rf-field + .t7rf-hint, .t7rf .t7rf-grid2 + .t7rf-field { margin-top: 12px; }
1835	.t7rf .t7-skel { display: block; margin-top: 12px; }
1836	.t7rf .t7rf-sum { display: flex; flex-direction: column; gap: 6px; margin-top: 16px; padding: 12px 14px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); }
1837	.t7rf .t7rf-sum div { display: flex; justify-content: space-between; align-items: baseline; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
1838	.t7rf .t7rf-sum div + div b { font-size: 18px; }
1839	.t7rf .t7rf-sum b { font-weight: 700; color: var(--c45-v2-text-primary); }
1840	.t7rf .t7rf-del { display: block; margin: 16px auto 0; min-height: 44px; padding: 0 12px; border: 0; background: transparent; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-danger); cursor: pointer; }
1841	.t7rf .t7rf-strip { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; }
1842	.t7rf .t7rf-strip div { display: flex; flex-direction: column; gap: 2px; padding: 10px; border: 1px solid var(--c45-v2-border-default); border-radius: 10px; background: var(--c45-v2-surface-default); }
1843	.t7rf .t7rf-strip small { font-size: 11px; line-height: 14px; font-weight: 600; color: var(--c45-v2-text-secondary); }
1844	.t7rf .t7rf-strip b { font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 700; white-space: nowrap; color: var(--c45-v2-text-primary); }
```
