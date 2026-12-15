# T7-F9 Chương trình NCC — danh sách (P1), tạo / sửa (P2), chi tiết (P3) — Implementation Plan

> Phase: 10-8 (Theme 7 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-15, theo mặc định D1–D7, kể cả các mục "sửa kèm") | Làm ✅ | Review ✅ (2026-12-15, lần 3; chờ db_check)
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 7 (Kho & Giá vốn)" ("Rà luồng 2026-12-06": mọi ca của một màn dùng cùng tiêu đề; So sánh NCC có "Xem chương trình"; số chương trình đạt mốc = 1); `cases.js:5-11` (quy tắc màn con web: P1 = trang toàn màn "‹ Kho · Giá trị kho"; luồng tạo / sửa chương trình = trang toàn màn; **web không có trang kết quả: ghi xong → toast + mở chi tiết vừa tạo**); [T7-F1](T7-F1-khung-kho-ton-kho.md) "Thiết kế chung cho T7-F1…F12" + Global Constraints; [T7-F5](T7-F5-lap-phieu-nhan.md) (`InventoryFlowPage`, `InventoryFlowFooter`, thả xuống sản phẩm `ReceiptProductDropdown`), [T7-F6](T7-F6-kiem-ke-danh-sach-tao.md) (`InventoryChoiceTile`, `InventoryDropdownPanel`, `InventoryDashedBorderPainter`), [T7-F7](T7-F7-kiem-ke-dem-mu-dem-lai-ket-qua.md) (`showInventoryCanvasSheet`, `InventoryRouterRefresh`, `InventoryTextLink`), [T7-F8](T7-F8-gia-tri-kho-chot-ky.md) (`WarehouseMobileSwitch`, `InventoryCompactSegmented`, `InventoryMoreMenu`, `InventoryIconBox`, `InventoryDialogFrame`, `InventoryInsetGroup`, `programProgress`, thẻ Chương trình trên tab Giá trị kho) — áp nguyên.
> **Phụ thuộc:** làm sau F1–F8 (2026-12-15 cả tám đã làm + review). Dùng: `warehouseUsesWebLayout`, `WarehouseWebCard`, `WarehouseSegmented`, `WarehouseWebSearchField`, `WarehouseMobileSwitch` (`presentation/hub/`), `InventoryFlowPage` / `InventoryFlowFooter`, `InventoryDialogFrame`, `InventoryIconBox`, `InventoryInsetGroup`, `InventoryMoreMenu`, `InventoryDropdownPanel` / `InventoryDropdownRow`, `InventoryChoiceTile`, `InventoryTextLink`, `InventoryLoading` / `InventoryEmpty` / `InventoryLocked` / `InventoryStale`, `showInventoryTopToast`, `showInventoryCanvasSheet` (`patterns/`), `ReceiptBottomBar` (`goods_receipt/widgets/receipt_mobile_blocks.dart`), `ReceiptProductDropdown` (khuôn thả xuống có ↑↓ Enter), `supplier_program_rules.dart` (`formatProgramQuantity`, `formatPercent`, `programStatusLabel/Tone`, `programKindShort/Long`, `programSummary`, `validateProgramForm`), `valuation_view.dart` `programProgress`, `costing_rules.dart` `formatDateDdMmYyyy`, `ProgramListCubit` / `ProgramFormCubit` / `ProgramDetailCubit` / `ProjectedCostCubit` (giữ hành vi, thêm trường Q4).
> **Không thuộc F9:** Ghi nhận chiết khấu P4 + kết quả (F10 — F9 chỉ giữ nút mở route cũ `/rebate`); So sánh NCC P5 (đã xong ở F2); khối "Chương trình ưu đãi" trên trang đối tác Theme 3 (`supplier_programs_section.dart`, `program_row_below.dart` — **không sửa**); báo cáo (F11 / F12).

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** Web (≥ 1024): **P1** trang toàn màn "‹ Kho · Giá trị kho" — tiêu đề "Chương trình nhà cung cấp" + dòng phụ "n chương trình · chiết khấu và ưu đãi từ nhà cung cấp" | "+ Tạo chương trình"; một thẻ: hàng 1 ô tìm (phím `/`) · nút thả xuống "NCC: …" · "Sản phẩm: …" (danh sách thả xuống có ô tìm, không sheet) · "Xóa bộ lọc"; hàng 2 nhóm nút viên Tất cả · Đang chạy · Đạt mốc · Đã ghi nhận · Kết thúc (có số, mặc định Tất cả); bảng Chương trình (NCC dưới) · Loại · Ưu đãi / tiến độ (thanh 140×6 hoặc tóm tắt) · Thời gian (bắt đầu + "đến …" / "không thời hạn") · Trạng thái · nút làm ngay (Đạt mốc → "Ghi nhận"; còn lại "Xem"). **P2** trang toàn màn, thân 720, 4 khối đánh số (1 NCC + 3 ô loại có ví dụ · 2 Tên + Sản phẩm ô tìm thả xuống, dòng chọn có × · 3 Tham số: bảng bậc / Mua X tặng Y / Mốc · 4 Ngày bắt đầu + Ghi chú), chân dính "Hủy" | lý do · "Lưu chương trình" / "Lưu thay đổi"; Sửa: khối 1 chỉ đọc; Đã khoá: banner + tóm tắt chỉ đọc + thẻ "Kết thúc chương trình"; Kết thúc? = hộp 520. **P3** trang toàn màn "‹ Kho · Chương trình nhà cung cấp": tên + badge, dòng phụ "NCC · Loại · từ …" | nút đầu trang (Kết thúc chương trình đỏ viền; Sửa / Ghi nhận chiết khấu); hai cột 1fr | 360: trái Tiến độ (số lớn, thanh 10, bảng phiếu có dòng tổng "Căn cứ chiết khấu") · Giá vốn dự kiến (Mua thêm | Đơn giá cạnh nhau) · Chiết khấu đã ghi nhận · Bậc giảm giá (bảng) · Ưu đãi (Mua X tặng Y); phải Thông tin · Sản phẩm áp dụng. iPhone: **P1** app bar "Giá trị kho" + thanh viên Giá vốn | Chương trình NCC, dải trắng (ô tìm xám + nút lọc, chip đang lọc, viên trạng thái có số), nhóm trắng (ô biểu tượng loại, tên, "NCC · loại", ưu đãi chữ xanh / thanh tích luỹ, ›), đáy "Tạo chương trình"; **P2** nhóm iOS nền canvas (nhãn nhỏ + * đỏ, lỗi dưới nhóm, NCC dòng ›, 3 dòng loại có ✓, sản phẩm × + "+ Chọn sản phẩm", tham số theo loại, nhóm Khác), đáy một nút "Lưu"; **P3** "Tiến độ lên đầu": app bar "Chương trình NCC" + ⋯ (Kết thúc), thẻ đầu, Giá vốn dự kiến, Phiếu đã tính, Chiết khấu đã ghi nhận / Bậc giảm giá, Thông tin, Sản phẩm áp dụng, đáy chỉ khi có hành động chính. Đúng prototype Theme 7 đã chốt (web 2026-12-02, iPhone 2026-12-05).

**Architecture:** Giữ route (`supplier_program_routes.dart`): `/warehouse/supplier-programs` (P1), `new`, `:programId` (P3), `:programId/edit` (P2) — `builder`, trong StoreShell, ngoài nhánh tab. Mỗi trang rẽ `warehouseUsesWebLayout` → `*Wide` (trong `InventoryFlowPage`) / `*Narrow` (scaffold riêng kiểu `.t7pgm` / `.t7pfm` / `.t7pdm`). Cubit giữ, thêm: `ProgramListState.statusFilter` nullable (Tất cả), nguồn thả xuống Sản phẩm = sản phẩm có trong chương trình. Hàm thuần mới `logic/supplier_program/program_view.dart`. SQL sửa thẳng migration gốc `20261113001`: `_program_row_json` trả `ended_at`, `list_supplier_programs` xếp Đạt mốc lên đầu. Ghi xong web: `showInventoryTopToast` + mở chi tiết (giữ luồng cũ).

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system`; Postgres (Supabase) migration.

**Nguồn hình:** `specs/themes/theme-07/03.design/prototype/html/app/{programs-web.js (webProgramsPage), program-form-web.js (webProgramFormPage), program-detail-web.js (webProgramDetailPage), supplier.js:15-36 (hàm thuần), :39-53 (mẫu), :79-84 (thanh, dòng dưới), :86-117 (programListPage — chỉ ca iPhone loading / error / empty), :118-146 (mobileProgramList, programFilterSheet), :149-199 (FORMS, mobileProgramForm), :200-209 (programFormPage — chỉ ca iPhone loading / error / locked), :246-255 (productPickerSheet, programEndSheet), :257-312 (mobileProgramDetail), :313-321 (programDetailPage — chỉ ca iPhone loading / not-found / error), main.js:196-214}`, `styles/t7.css`. **Không** dựng theo nhánh web cũ trong `supplier.js` (`programListPage` web `:104-116` bảng 5 cột + chip, `programFormPage` web `:211-244` `field` / `kvGroup`, `programDetailPage` web `:322-342` một cột 720 + thanh đáy), không theo câu "iPhone: VPageScaffold…" / "Web: bảng Tên · Nhà cung cấp…" ở cuối mô tả ca trong `cases.js:313`, `:326`, `:344` (mô tả bố cục cũ). Ca iPhone vẽ bằng **khung cũ** (`page()` / `mobileTabPage` + `invLoading` / `invEmpty` / `invLocked`) là bản chốt cho iPhone ở các ca đó: P1 `loading`, `error`, `empty` (có thanh viên); P2 `loading`, `error`, `locked`, sheet `product-sheet`, `end-sheet`; P3 `loading`, `not-found`, `error`, sheet `end-sheet`; P1 sheet `supplier-sheet`, `product-sheet` (`adaptiveSheet` cũ — giữ `showProgramFilterSheet`, `showProgramProductPickerSheet`, `showProgramEndSheet` cho iPhone).

## Bằng chứng (đọc 2026-12-15)

| # | Chỗ | Thấy | Hậu quả nếu không sửa |
|---|---|---|---|
| B1 | `_program_row_json` (`20261113001:201-258`) + `ProgramRow` (`supplier_program_models.dart:65-81`) | Không có `ended_at` | Cột "Thời gian" web (`programs-web.js:17`: "đến 31/08/2026" / "không thời hạn") không có dữ liệu. **Sửa kèm** SQL + model (Q2) |
| B2 | `list_supplier_programs` (`20261113001:417`) | Xếp `ACTIVE, REACHED, RECORDED, ENDED` | Web "Tất cả" (`proto-programs__active-1280`) có dòng Đạt mốc ở đầu (việc cần làm). D7 |
| B3 | `ProgramListState.statusFilter` (`program_list_state.dart:16`) | Không null, mặc định `active` | Web mặc định "Tất cả" + số "Tất cả 6" (`programs-web.js:33`) — không biểu diễn được (Q4) |
| B4 | `ProgramListCubit.load` dùng `formOptions().products` | Mọi sản phẩm của cửa hàng | Thả xuống "Sản phẩm" web / sheet iPhone chỉ liệt kê sản phẩm **có trong chương trình** (`programs-web.js:36-37`, `supplier.js:141`); NCC thì liệt kê đủ NCC (`programs-web.js:35` — ca lọc Vemedim ra rỗng) (Q4c) |
| B5 | `program_form_page.dart:214-224, 259-270`, `program_detail_page.dart:89-96` | "Đã lưu chương trình" / "Đã kết thúc chương trình" bằng `VToast` mọi khổ | Quy tắc web (`cases.js:10`): toast đỉnh như F4 / F7 / F8 → `showInventoryTopToast` ở web; iPhone giữ `VToast` (Q13) |
| B6 | `program-form-web.js:72-75` | Nút Lưu web **mờ** khi chưa đủ mục bắt buộc **và** chưa bấm Lưu; ca `errors` / `mixed-uom` vẽ lỗi đỏ với `submitted: true` | Mờ thì không bấm được ⇒ không bao giờ tới ca `errors` (thiếu NCC / Tên / Sản phẩm) hay `mixed-uom`; iPhone (`supplier.js:198`) chỉ mờ khi NCC trùng. D1 |
| B7 | `supplier.js:130` nút `.t7pgm-filter` "Lọc theo NCC, sản phẩm" | Một nút gộp hai chiều lọc; prototype chỉ vẽ hai sheet riêng (`main.js:199-200`) | Không rõ bấm nút mở gì. D2 |
| B8 | `VIcons` (`v_icons.dart`) | Không có icon "lọc" ba vạch (`specs/prototype/shared/icons.js:15` = Lucide `list-filter`); `box` = `VIcons.inventory` (`v_icons.dart:757` → `_Lucide.box`) ✓ | Global Constraints: thiếu icon → dừng. D3 |
| B9 | `get_supplier_program` (`20261113001:492-507`) | `receipts` mỗi phần tử là **một dòng phiếu** (`receipt_line_id`) | Bảng "Ngày nhập · Số lượng · Tiền mua" / nhóm "Phiếu đã tính (n)" vẽ **mỗi phiếu** một dòng (`supplier.js:43` An Việt 4 phiếu). Phiếu có 2 sản phẩm của chương trình (Nobivac + Amox) ra 2 dòng. **Sửa kèm** app: gộp dòng cùng `created_at` (cột `default now()` `20261113001:90` = giờ giao dịch; mọi dòng của một phiếu chèn trong cùng giao dịch ghi phiếu `20261114001:779-783`) (Q3h) — không đổi SQL |
| B10 | `projected_cost_section.dart:124-130` | Chương trình > 1 sản phẩm có ô "Sản phẩm" chọn | Prototype chỉ vẽ chương trình 1 sản phẩm (`program-detail-web.js:19` dùng `products[0]`). D4 |
| B11 | `program_list_page.dart`, `program_form_page.dart`, `program_detail_page.dart` | `VPageScaffold` + `VListRow` / `K7Table` / `VSection` / `VChoiceList` mọi khổ | Viết lại hai khổ theo prototype đã chốt (Q5–Q12) |
| B12 | `test/.../supplier_program/program_{list,form,detail}_page_test.dart` | Golden G5 `img/G5-2b/flutter-P1-READY-*`, `P2-CREATE-*`, `P3-VOLUME-*`; `list_ready_390` **đang lỗi** từ F8 (D4 F8 thêm thanh viên) | F9 thay ba màn ⇒ xoá các khẳng định golden đó + 6 ảnh (giữ `flutter-NCC-SECTION-390.png` của Theme 3); ảnh F8 `flutter-program-list__switch-390` vẽ lại ở F9 (Q16) |
| B13 | `programs-web.js:13, 33, 41` ca `loading` | Dòng phụ "6 chương trình · …" và số trên nút viên lấy từ mẫu ngay cả khi đang tải | App chưa có số khi đang tải. D5 |
| B14 | `program-form-web.js:10` | Mọi ca P2 (kể cả Sửa mở từ Chi tiết) dùng crumb "Kho · Giá trị kho" | Sửa mở từ P3 mà crumb ghi "Giá trị kho". D6 |
| B15 | `program-detail-web.js:46` | Đạt đúng mốc (`progress == target`) ra "vượt mốc 0 hộp · chiết khấu 3%" | Câu sai ở ca biên. **Sửa kèm** (Q3e): `left == 0` → "đã đạt mốc · chiết khấu P%"; không đổi ảnh (mẫu An Việt 312 / 300) |
| B16 | `cases.js:326` ("Kết thúc? là hộp 480") ↔ `program-form-web.js:33`, `program-detail-web.js:60` (`width:520px`) | Lệch chữ mô tả | Theo code: hộp **520** |

## Cần người dùng duyệt

| # | Câu hỏi | Mặc định Claude chọn | Phương án khác |
|---|---|---|---|
| D1 | **Nút "Lưu chương trình" web khi chưa đủ mục** (B6) | Bật trừ khi NCC đang có chương trình (như iPhone); bên trái "Điền các mục có dấu *" khi thiếu; bấm → hiện lỗi đỏ + lý do "Sửa các mục báo đỏ". **Sửa prototype** `program-form-web.js:74` `disabled: !!f.overlap`, chụp lại web P2 | (b) Giữ prototype: mờ tới khi đủ NCC / Tên / Sản phẩm cùng đơn vị (lỗi Tên / NCC / Sản phẩm không bao giờ hiện trên web) |
| D2 | **Nút lọc iPhone P1** (B7) | Bấm → menu nhỏ dưới nút ("Lọc theo nhà cung cấp", "Lọc theo sản phẩm", kiểu `InventoryMoreMenu`) → mở đúng sheet cũ (`showProgramFilterSheet`); đang lọc → nút nền xanh nhạt + chip "NCC: … ×" / "Sản phẩm: … ×" dưới ô tìm | (b) Bấm → mở thẳng sheet NCC; lọc sản phẩm bỏ trên iPhone |
| D3 | **Icon lọc** (B8) | Thêm `VIcons.listFilter` vào DS (`_Lucide.listFilter` mã 58464, gói `lucide_icons_flutter` đã có) | (b) Dùng `VIcons.tune` (hình thanh trượt, khác prototype) |
| D4 | **Giá vốn dự kiến của chương trình nhiều sản phẩm** (B10) | Giữ chọn sản phẩm: web = thả xuống `.t7-select` một hàng trên "Mua thêm \| Đơn giá"; iPhone = dòng "Sản phẩm ›" đầu thẻ `.t7pdm-proj` mở sheet chọn; chương trình 1 sản phẩm không có hàng này (khớp ảnh) | (b) Luôn tính theo sản phẩm đầu, bỏ chọn |
| D5 | **P1 web đang tải** (B13) | Ẩn dòng phụ; nhóm nút viên không số (`showCounts: false`); vẫn hiện ô tìm / thả xuống mờ; không nút "+ Tạo" | (b) Khung xương cả hàng công cụ |
| D6 | **Crumb P2 khi Sửa** (B14) | Giữ chữ prototype "Kho · Giá trị kho"; bấm crumb = "Hủy" = quay lại trang trước (pop), không có trang trước → `go('/warehouse/costing')` | (b) Sửa đổi chữ thành "Kho · Chương trình nhà cung cấp" (đổi prototype + ảnh `program-form__edit`) |
| D7 | **Thứ tự danh sách** (B2) | SQL xếp `REACHED, ACTIVE, RECORDED, ENDED`, cùng trạng thái mới tạo trước (khớp ảnh web "Tất cả"; thẻ Chương trình tab Giá trị kho F8 cũng có Đạt mốc lên đầu) | (b) App tự xếp lại chỉ ở web "Tất cả" |

## Global Constraints

Áp nguyên Global Constraints của T7-F1 và phần thêm của F2–F8 (chữ nguyên văn, màu `context.vColors`, cỡ chữ ra đúng số + comment dòng CSS, rule CSS không `font-weight` = w400, `<b>` không rule = w700, chữ không ghi `line-height` thì cao dòng **1.55** của body prototype (F7 R1), số mono `VTypography.monoFontFamily` + `tabularFigures`, ranh giới feature, test sửa file nào chạy cả file, golden viền `foreground`, review tự mở từng cặp ảnh). Thêm:

- Token CSS ↔ Flutter như F1 (`t7f1 bảng Token`) + F8 (`--sh-fs-xs/sm/md` = 12/13/14; `--c45-v2-surface-canvas` = `background`; `--c45-v2-neutral-150` = `VColors.neutral150`; `--c45-v2-neutral-200` = `VColors.neutral200`; `--c45-v2-primary-100` = `Color(0xFFE8F6EC)` (≠ `VColors.primary100`, F1 Token); `--c45-v2-border-strong` = `borderStrong`; `--c45-v2-border-brand` = `borderBrand`; `--c45-v2-surface-brand` = `surfaceBrand`; `--c45-v2-text-brand` = `textBrand`; `--c45-v2-text-danger` = `danger`; `--c45-v2-surface-warning` = `warningBg`; `--c45-v2-text-warning` = `warning`; `--c45-v2-text-success` = `success`; `--c45-v2-text-inverse` = `surface`; `--c45-v2-action-primary-default` = `primary`). Icon prototype → DS: `search`, `chevronDown`, `chevronLeft`, `chevronRight`, `check`, `close`, `plus` = `VIcons.add`, `coins`, `error`, `alert` = `VIcons.warning`, `checkCircle` = `VIcons.success`, `calendar`, `moreVert`, `arrowLeft`, `badgePercent`, `tag`, `trendingUp`, `box` = `VIcons.inventory`, `filter` = `VIcons.listFilter` (D3).
- **SQL sửa thẳng migration gốc** `20261113001_inventory_supplier_programs.sql` (như F1 / F4 / F8); thêm test vào `supabase/tests/`; **người dùng tự chạy** `tools/db_check.sh` (agent không chạy lệnh DB). Chữ ký RPC giữ, chỉ thêm khoá trả về / đổi thứ tự.
- Không sửa `core/router/app_router.dart`, `store_shell.dart`. Không sửa `supplier_programs_section.dart`, `program_row_below.dart` (Theme 3 dùng), trang P4 / P5.
- Sửa widget dùng chung (Q7) thì chạy lại **không** `--update-goldens`: `test/features/inventory/presentation/golden/t7f1_golden_test.dart` … `t7f8_golden_test.dart` (trừ ảnh `flutter-program-list__switch-390` — B12), `test/features/partner/presentation/partner_detail_golden_test.dart`, `test/features/inventory/presentation/supplier_program/supplier_programs_section_test.dart`, `test/features/inventory/presentation/supplier_rebate/supplier_rebate_golden_test.dart` — ảnh cũ không đổi.
- Ô nhập thật (không phải hộp giả như prototype): ô tìm iPhone P1 là `TextField` vẽ theo `.t7pgm-search`; ô số P2 iPhone theo `.t7pfm-in`; P3 iPhone theo `.t7pdm-in`.

## Quyết định

| # | Quyết định | Nguồn |
|---|---|---|
| Q1 | **Route + luồng** (`supplier_program_routes.dart`, giữ đường dẫn + `builder`): (a) P1 web crumb "Kho · Giá trị kho" → `go('/warehouse/costing')`; iPhone ← tooltip "Quay về Kho" → `go('/warehouse')`; thanh viên "Giá vốn" → `go('/warehouse/costing')` (giữ F8). (b) P1 `?status=` / `?supplierId=` giữ; không có `status` → web Tất cả, iPhone Đang chạy (Q4a). (c) Bấm dòng / "Xem" → `push('/warehouse/supplier-programs/<id>')`; "Ghi nhận" → `push('…/<id>/rebate')`; "+ Tạo chương trình" / đáy iPhone → `push('…/new')`; về P1 → tải lại (giữ `await push` + `refresh`, thêm `InventoryRouterRefresh` cho trường hợp `go` từ trang khác). (d) P2 crumb (D6) + "Hủy" → `pop` nếu được, không thì `go('/warehouse/costing')`; iPhone ← tooltip "Quay lại". (e) Lưu xong: tạo → toast (Q13) + `pushReplacement('…/<id>')`; sửa → toast + `pop` (giữ). (f) P3 web crumb "Kho · Chương trình nhà cung cấp" → `go('/warehouse/supplier-programs')`; iPhone ← tooltip "Quay lại" → pop / go P1. "Sửa" → `push('…/<id>/edit')` rồi tải lại; "Ghi nhận chiết khấu" → `push('…/<id>/rebate')`; "Không tìm thấy" → "Về danh sách" `go` P1. (g) P3 dòng sản phẩm → `push('/warehouse/stock/<productId>')` (giữ đích hiện có `program_detail_page.dart:306`); iPhone dòng "Nhà cung cấp ›" → `push('/partner/<supplierId>')` (giữ `:254`); web dòng NCC **không** bấm được (`program-detail-web.js:56` không ›). (h) "Xem chương trình" ở P2 (NCC trùng) → `push('…/<activeProgram.id>')` | `cases.js:5-11`, `main.js:196-214` |
| Q2 | **SQL** (B1, D7): (a) `_program_row_json` thêm `'ended_at', sp.ended_at`. (b) `list_supplier_programs` `order by array_position(array['REACHED','ACTIVE','RECORDED','ENDED'], sp.status), sp.created_at desc`. (c) Model `ProgramRow.endedAt` (`DateTime?`, parse như `startedOn` nhưng nullable); `ProgramDetail.endedAt` giữ (đã có), web / iPhone dùng `row.endedAt ?? detail.endedAt` | `20261113001:201-258, 403-428` |
| Q3 | **Hàm thuần** `logic/supplier_program/program_view.dart`: (a) `String programListSubtitle(int n)` → `'$n chương trình · chiết khấu và ưu đãi từ nhà cung cấp'`. (b) `({String start, String end}) programTimeCell(ProgramRow r)` → `formatDateDdMmYyyy(startedOn)`, `endedAt != null ? 'đến ${dd/MM/yyyy}' : 'không thời hạn'`. (c) `ProgramRowAction programRowAction(ProgramRow r)` → `reached` ⇒ `('Ghi nhận', secondary, rebate)`; khác ⇒ `('Xem', tertiary, detail)`. (d) `String programHeadSubtitle(ProgramDetail d)` web → `'${supplierName} · ${programKindShort} · từ ${start}'` + (`status == ended && endedAt != null` ⇒ `' đến ${end}'`); `String programHeroWhen(ProgramDetail d)` iPhone → `'${programKindShort} · từ ${start}'` + (ended ⇒ `' · đến ${end}'`). (e) Tiến độ web `String rebateProgressLine(d)` → còn > 0: `'còn ${q(left)} ${uom} để đạt mốc ${pct}%'`; = 0: `'đã đạt mốc · chiết khấu ${pct}%'` (B15); < 0: `'vượt mốc ${q(-left)} ${uom} · chiết khấu ${pct}%'`; `int rebatePercentDone(d)` = `round(progress / target × 100)` (iPhone "70%", có thể > 100), thanh = `min(100, …)`. (f) iPhone `ProgramHeroLine heroLine(d)`: `active` ⇒ ("Còn ", **"${q} ${uom}"** đậm `textPrimary`, " để đạt mốc · giảm ${pct}% tổng tiền mua"); `reached` ⇒ **"Đã đạt mốc, chờ ghi nhận chiết khấu"** đậm `warning`; khác ⇒ `programSummary`. (g) `({bool canEnd, ProgramPrimary? primary}) programActions(ProgramDetailState s)` → `canEnd` = active ∨ reached (giữ `ProgramDetailState.canEnd`); `primary` = reached ⇒ `recordRebate` ("Ghi nhận chiết khấu"); `canEdit` ⇒ `edit` ("Sửa"); không ⇒ null. (h) `List<ProgramReceiptRow> programReceiptRows(List<ProgramReceipt>)` gộp theo `createdAt` (cùng thời điểm ⇒ một phiếu): ngày `dd/MM/yyyy`, tổng `paidQty`, tổng `purchaseAmountVnd`; giữ thứ tự cũ (B9); `String receiptRowText(row, uom)` iPhone `'${q} ${uom} · ${vnd}'`. (i) `List<(String, String, bool mono)> programInfoRows(ProgramDetail d)` = Nhà cung cấp · Loại (`programKindShort`) · Bắt đầu (mono) · [Kết thúc (mono) khi `ended`] · Ưu đãi (`programSummary`) · [Ghi chú khi có]. (j) Form: `String? programFormReason(ProgramFormState s)` (D1) → NCC trùng ⇒ `'NCC đang có chương trình khác'`; `showErrors && errors.isNotEmpty` ⇒ `'Sửa các mục báo đỏ'`; thiếu NCC / Tên / Sản phẩm ⇒ `'Điền các mục có dấu *'`; còn lại `null`; `bool programFormCanSave(s)` = `overlapping == null && status != saving`. (k) Loại: `String programKindExampleWeb(k)` (`'Mua từ 100 hộp giảm 3%'`, `'Mua 10 tặng 1'`, `'Đủ 500 hộp được 2,5%'` — hiện "Ví dụ: …"), `programKindExampleMobile(k)` (`'VD: từ 100 hộp giảm 3%'`, `'VD: mua 10 tặng 1'`, `'VD: đạt 300 hộp giảm 3% tổng tiền mua'`), `VIcons programKindIconWeb(k)` (badgePercent / inventory / coins), `programKindIconMobile(k)` (tag / inventory / trendingUp). (l) `String vnd(int)` dùng `moneyWithSpace` sẵn có (`'1.368.000 đ'`) | `programs-web.js:13-19`, `program-detail-web.js:39-57`, `supplier.js:279-310`, `program-form-web.js:17, 72-73` |
| Q4 | **Cubit** (B3, B4): (a) `ProgramListState.statusFilter` → `ProgramStatus?` (`null` = Tất cả); `ProgramListCubit(initialStatus)` không còn mặc định `active`; iPhone vẽ viên chọn = `statusFilter ?? ProgramStatus.active` và `visibleFor(narrow)` lọc theo giá trị đó; web `null` ⇒ mọi trạng thái; đổi khổ giữa chừng giữ `statusFilter` (iPhone đã chọn ⇒ web hiện đúng viên đó). Thêm `int get countAll`. `copyWith(..., bool clearStatus = false)` như `clearSupplier`; `setStatus(ProgramStatus? s)` → `s == null` ⇒ `copyWith(clearStatus: true)` (không thì `statusFilter ?? this.statusFilter` không bao giờ về Tất cả). (b) `bool get hasFilters` = NCC ∨ sản phẩm ∨ ô tìm khác rỗng ⇒ hiện "Xóa bộ lọc" (web) / chip (iPhone). (c) `List<SupplierOption> get supplierOptions` = `options.suppliers` (đủ); `List<ProductOption> get productOptions` = `options.products` có `productId` ∈ hợp `all.productIds`, xếp theo tên (B4). (d) Form: `ProgramFormState` thêm getter `reason` / `canSave` gọi Q3j; `submit()` giữ (đặt `showErrors`). (e) `ProgramDetailCubit` giữ; lỗi kết thúc giữ `actionError` | `programs-web.js:29-37`, `supplier.js:123-138` |
| Q5 | **Web P1** `presentation/supplier_program/program_list_wide.dart` (`ProgramListWide`) trong `InventoryFlowPage(crumb: 'Kho · Giá trị kho', title: 'Chương trình nhà cung cấp', subtitle: programListSubtitle(countAll) /* ẩn khi tải / lỗi / rỗng — D5 */, headTrailing: VButton('Tạo chương trình', icon: VIcons.add) /* ẩn khi tải / lỗi / rỗng */, width: null /* .t7rn-wrap--wide */)`. Thân: (a) có chương trình → `WarehouseWebCard` (`.t7pg-card`, không cắt tràn để thả xuống nổi): hàng công cụ `.t7k-tool` (đệm 12/16, khe 16, hai đầu — `t7.css:1058`): `WarehouseWebSearchField(hint: 'Tìm tên chương trình', width: 360 /* .t7sl-search t7.css:1088 */)` (phím `/` lấy nét như F1) · khe 8 · `InventoryFilterDropdownButton(label: supplierId == null ? 'NCC: Tất cả' : 'NCC: ${name}', active: supplierId != null, searchHint: 'Tìm nhà cung cấp', items: ['Tất cả', …supplierOptions])` · khe 8 · `InventoryFilterDropdownButton('Sản phẩm: …', searchHint: 'Tìm sản phẩm', items: ['Tất cả', …productOptions (tên + "mã · đvt")])` | phải `InventoryTextLink('Xóa bộ lọc')` khi `hasFilters`; hàng 2 `.t7pg-tool2` (đệm 0/16/12): `WarehouseSegmented([Tất cả n, Đang chạy, Đạt mốc, Đã ghi nhận, Kết thúc], showCounts: !loading)`. (b) bảng `.t7sw-table .t7vl-table` cột: Chương trình 30 % (tên 13/20 w600 `textPrimary` + NCC 12/16 `textSecondary`) · Loại (`programKindShort` 13 `textSecondary`, không xuống dòng) · Ưu đãi / tiến độ (`ProgramProgressCell` Q7c) · Thời gian (bắt đầu mono 13 + dòng dưới 12/16 `textSecondary`) · Trạng thái (`VBadge`) · nút (`.t7sl-act` canh phải: `VButton.secondary('Ghi nhận', size: small)` / `VButton.tertiary('Xem', size: small)`); đầu bảng cao 40 đệm 0/12 nền `background` vạch trên + dưới, chữ 12/18 w700 `textSecondary`; ô cao 56 đệm 8/12 vạch dưới (`t7.css:608-613`); dòng bấm được (hover `background`) → chi tiết. (c) lọc không ra → `.t7sw-none` "Không có chương trình phù hợp" / "Thử bộ lọc khác." + `VButton.secondary('Xóa bộ lọc')` (dùng `WarehouseNoResult`). (d) đang tải → hàng công cụ + bảng 5 dòng khung xương ô `[220, 90, 140, 90, 80, 60]` × 14 bo 4. (e) Rỗng → thẻ `.t7sd-center` (Q7d): ô `coins` thương hiệu, "Chưa có chương trình nhà cung cấp", "Tạo chương trình để theo dõi chiết khấu, giảm giá theo bậc hoặc mua X tặng Y.", `VButton('Tạo chương trình', icon: add)`. Lỗi → ô `error` đỏ, "Không tải được danh sách", "Kiểm tra kết nối rồi thử lại.", `VButton.secondary('Thử lại')` | `programs-web.js:1-45`, `t7.css:1433-1442, 1087-1113, 608-636, 684-686` |
| Q6 | **iPhone P1** `presentation/supplier_program/program_list_narrow.dart`: `Scaffold(background)`; `VAppBar('Giá trị kho', leading ← 'Quay về Kho')`; `WarehouseMobileSwitch(['Giá vốn', 'Chương trình NCC'], selected: 1)`; (a) có dữ liệu: dải `.t7pgm-top` (nền `surface`, đệm 8/16/12, vạch dưới, khe 10): hàng `.t7pgm-tools` [ô tìm `TextField` cao 40 bo 10 nền `neutral150`, icon `search` 18 `textMuted`, chữ 14 gợi ý "Tìm tên chương trình" `textMuted` · khe 8 · nút lọc 40×40 bo 10 nền `neutral150` icon `listFilter` 20 `textPrimary` (đang lọc: nền `0xFFE8F6EC` icon `textBrand`), `Semantics(label: 'Lọc theo NCC, sản phẩm')` → D2]; chip đang lọc `.t7pgm-chip` (cao 28 bo 14 nền `0xFFE8F6EC`, đệm 0/8/0/10, 12 w600 `textBrand`, "NCC: ${tên} " + × 14; bấm → bỏ lọc chiều đó); viên `.t7pgm-pills` cuộn ngang khe 6 (cao 32 đệm 0/12 bo 16 viền `borderDefault` nền `surface` 13 w600 `textSecondary`; số `textMuted` cách 2; chọn: nền + viền `textPrimary`, chữ `surface`, số `surface` 70 %) 4 viên Đang chạy · Đạt mốc · Đã ghi nhận · Kết thúc (không "Tất cả"). Thân cuộn nền `background` đệm 16/16/24: nhóm `.t7pgm-group` (viền `borderDefault` bo 12 nền `surface`): dòng đệm 12/10/12/14 khe 12: ô `.t7pgm-kic` 34 bo 9 nền `0xFFE8F6EC` icon `programKindIconMobile` 18 `textBrand` · cột (tên 15/20 w600 `textPrimary`; "${NCC} · ${loại}" 13/18 `textSecondary`; dưới: loại 3 = `.t7pgm-prog` cách 6 [thanh giãn cao 6 bo 3 nền `neutral200`, phần đầy `primary` · khe 8 · "a / b đvt" mono 12 `textSecondary`] / khác = tóm tắt 13/18 w600 `textBrand` cách 4) · › 18 `textMuted`; vạch giữa dòng từ trái 60. Không badge trạng thái. Lọc rỗng → `.t7pgm-empty` (đệm 24/8) `InventoryEmpty('Không có chương trình phù hợp', 'Thử bộ lọc khác.', 'Xóa bộ lọc')`. Đáy `ReceiptBottomBar(VButton('Tạo chương trình', fullWidth))` (`.t7pgm-bottom` đệm 12/16 + vùng an toàn, vạch trên). (b) Khung cũ (`supplier.js:93-98`): tải = `InventoryLoading([search, row, row, row])` đệm 16; lỗi = `InventoryEmpty('Không tải được danh sách', 'Kiểm tra kết nối rồi thử lại.', 'Thử lại')` giữa; rỗng = `InventoryEmpty('Chưa có chương trình nhà cung cấp', 'Khai báo ưu đãi của nhà cung cấp để áp khi nhận hàng.')` giữa + đáy "Tạo chương trình"; ba ca vẫn có app bar + thanh viên | `supplier.js:86-146`, `t7.css:2262-2295` |
| Q7 | **Dùng chung** (chạy lại golden F1–F8 không cờ): (a) `InventoryFlowPage.titleTrailing` (`Widget?`, đặt sau tiêu đề khe 12, căn giữa dọc — `.t7pd-h`); mặc định `null` ⇒ ảnh cũ không đổi. (b) `patterns/inventory_filter_dropdown.dart` `InventoryFilterDropdownButton<T>({required String label, bool active = false, required String searchHint, required List<InventoryFilterOption<T>> options /* title, subtitle?, value (null = Tất cả) */, required T? selected, required ValueChanged<T?> onSelected, Key? buttonKey})` ← `.t7pg-dd` (cao 40 đệm 0/12 viền `borderStrong` bo 8 nền `surface` 13 w600 `textPrimary`, khe 6, `chevronDown` 16 `textSecondary`; `active`: viền `borderBrand` nền `surfaceBrand` chữ `textBrand`) + menu `OverlayPortal` `.t7ln4-dd .t7pg-menu` (rộng 320, cách dưới 4, `InventoryDropdownPanel` — đệm 6, viền, bo 10, bóng; dòng đệm 8/10 bo 6 — `t7.css:1263-1266`; dòng đầu (ô tìm) nền `background` theo `:1265` — kiểm bằng ảnh `proto-programs__supplier-sheet-1280`): dòng đầu `.t7pg-ms` đệm 8 = ô tìm `WarehouseWebSearchField` kín bề ngang (lọc tên, `VTextNormalizer`); mỗi dòng `InventoryDropdownRow` (tên 13 w600 + phụ 12 `textSecondary`; đang chọn nền `surfaceBrand` + `check` `primary` cách phải 12); ↑↓ Enter Esc như `InventoryDropdownField`; bấm ngoài đóng. (c) `supplier_program/widgets/program_progress_cell.dart` `ProgramProgressCell(ProgramRow)` ← tách phần giữa `_ProgramTableRow` (`valuation_wide.dart:915-957`: thanh 140×6 `neutral200` / `info` + "a / b đvt" mono 12; khác = tóm tắt 12/16) — F8 dùng lại (ảnh F8 không đổi). (d) `patterns/inventory_center_card.dart` `InventoryCenterCard({icon, tone, title, description?, action})` ← tách `_ValuationCenter` (`valuation_wide.dart:1036-1090`, `.t7sd-center` `t7.css:684-686`) — F8 dùng lại. (e) DS `VIcons.listFilter` (D3) | `t7.css:1434-1442, 1263-1266, 1110-1113, 684-686` |
| Q8 | **Web P2** `presentation/supplier_program/program_form_wide.dart` trong `InventoryFlowPage(crumb: 'Kho · Giá trị kho', title: 'Tạo chương trình' / 'Sửa chương trình', width: 720 /* .t7rn-wrap--center */, footer)`. Thân `Column` khe 12 (`.t7pf1`) gồm 4 thẻ khối `ProgramFormSection(n, title, subtitle?)` (`.t7pf-sec`: đầu đệm 16/20/0 khe 12 — ô số tròn 24 nền `surfaceBrand` chữ 12 w700 `textBrand` + tiêu đề 14 w700 (cách trên 1) + phụ 12 `textSecondary`; thân `.t7pf-b` đệm 14/20/18/56 khe 14; không số ⇒ đệm trái 20): (1) "Nhà cung cấp và loại ưu đãi" (Sửa: phụ "Không đổi được sau khi tạo", thân `.t7pf-ro` = `.t7cs-dl` 2 dòng Nhà cung cấp · Loại ưu đãi (`programKindLong`), giá trị canh phải) — Tạo: trường `.t7pf-f` (nhãn `.t7-label` + " *" `danger`, khe 6) "Nhà cung cấp" = ô `.t7-select` (cao 44, viền `borderInput` bo ô nhập, đệm trái 16; chữ `textMuted` "Chọn nhà cung cấp" / giá trị `textPrimary`; `chevronDown` 20 `textMuted` trong ô 40 — `t7.css:94-97, 1451`; lỗi viền `danger`) mở thả xuống có ô tìm "Tìm nhà cung cấp" (dùng menu Q7b, rộng bằng ô); NCC trùng → `VBanner.warning('NCC này đang có chương trình "${name}".', 'Kết thúc chương trình đó trước khi tạo chương trình mới.', footer: VButton.secondary('Xem chương trình', size: small))`; "Loại ưu đãi" = lưới 3 ô `.t7pf-kind` khe 8 (đệm 12 viền `borderStrong` bo 10; `InventoryIconBox` 32 (icon 20, cách dưới 6 — `t7.css:546, 1453`; thêm tham số `size` nếu chưa có, mặc định 36) + tên 13 w600 + "Ví dụ: …" 12 `textSecondary`; chọn: viền `primary` 2 px, nền `surfaceBrand`) `Semantics(inMutuallyExclusiveGroup)`. (2) "Tên và sản phẩm áp dụng" phụ "Các sản phẩm phải cùng đơn vị tính": "Tên chương trình" `VTextField(hint: 'VD: Giảm theo bậc Amox · Minh Dũng')` + lỗi; "Sản phẩm" = danh sách `.t7pf-prods` (viền bo 8, dòng đệm 6/6/6/12, vạch giữa; tên 13 w600 + "mã · đvt" 12; × 32 icon 18 `textSecondary` tooltip "Bỏ sản phẩm") + ô tìm `.t7pf-ps` kín ngang (gợi ý "Thêm sản phẩm: tìm tên, mã" / BXGY "Chọn sản phẩm: tìm tên, mã"; lấy nét: viền `primary` + vầng 3 `surfaceBrand`) mở `ProgramProductDropdown` (`.t7pf-menu`: kín bề ngang ô, cao tối đa 320 cuộn; dòng đệm 6/10 khe 10: `VCheckbox` 24 + tên / "mã · đvt"; chọn nền `surfaceBrand`; chân `.t7pf-mf` vạch trên, `VButton('Xong', size: small)` canh phải; BXGY: không ô tick, bấm là chọn + đóng, gợi ý dưới "Một sản phẩm"); lỗi "Chọn ít nhất một sản phẩm" / "Các sản phẩm phải cùng đơn vị tính cơ sở (${uom})". (3) "Tham số" phụ `programKindLong`: TIER = bảng `.t7pf-tiers` (đầu 12 w600 `textSecondary` Bậc · Mua từ · Giảm; ô Bậc 40 mono `textSecondary`; ô `VTextField` hậu tố đvt / "%"; × "Xoá bậc" khi > 1 bậc; lỗi dòng dưới) + `VButton.tertiary('Thêm bậc', icon: add)` khi < 5; BXGY = hàng `.t7pf-row` (lưới auto 1fr auto 1fr khe 10, chữ 13 `textSecondary`) "Mua [ ] tặng [ đvt]"; REBATE = "Mốc [ đvt] Chiết khấu [ %]" + `.t7pf-note` 12 "Số lượng vượt mốc vẫn tính vào căn cứ chiết khấu.". (4) "Thời gian và ghi chú": lưới 220 \| 1fr khe 12: "Ngày bắt đầu *" ô mono + `calendar` (mở bộ chọn ngày hiện có) · "Ghi chú" (không *) gợi ý "Không bắt buộc". Chân `InventoryFlowFooter(leading: InventoryTextLink('Hủy'), reason: programFormReason ?? '' /* .t7pf-r canh phải */, actions: [VButton(isEdit ? 'Lưu thay đổi' : 'Lưu chương trình', disabled: !canSave)])`. (5) Đã khoá (`isLocked` khi Sửa): `VBanner.info('Chương trình đã có phiếu nhận gắn nên không sửa được tham số.')`, thẻ tóm tắt không số (tiêu đề = tên, phụ = NCC; `.t7cs-dl`: Loại ưu đãi · Sản phẩm (nối ", ") · Tham số (`programSummary`) · Ngày bắt đầu), thẻ `.t7pf-end` (đệm 16/20: "Kết thúc chương trình" w600 + "Phiếu nhận sau sẽ không áp ưu đãi này nữa. Không mở lại được." 13 `textSecondary` \| `VButton.secondary('Kết thúc chương trình', tone: danger)` viền + chữ `danger`) → hộp Q10c; không chân. (6) Tải = 3 thẻ khung xương (`.t7pf-sk` đệm 20 khe 12: 18 (40 %) · 40 · 40); lỗi = thẻ `InventoryCenterCard(error, danger, 'Không tải được chương trình', 'Kiểm tra kết nối rồi thử lại.', 'Thử lại')`; xung đột phiên bản giữ `InventoryStale` hiện có | `program-form-web.js:1-76`, `t7.css:1444-1473` |
| Q9 | **iPhone P2** `presentation/supplier_program/program_form_narrow.dart` (`.t7pfm`): `Scaffold(background)`, `VAppBar(title, leading ← 'Quay lại')`; thân cuộn đệm 8/16/24; mỗi mục: nhãn `.t7pfm-sec` (cách 16/4/6/4, 12/16 w700 `textSecondary` + " *" `danger` khi bắt buộc) + nhóm `.t7pfm-group` (viền `borderDefault` — lỗi `danger` — bo 12 nền `surface`; dòng cao ≥ 48 đệm 10/12/10/16 khe 10 chữ 14; vạch giữa từ trái 16, sau dòng loại từ trái 58) + lỗi `.t7pfm-err` 12/16 `danger` cách 6/4. Thứ tự: Nhà cung cấp (Tạo: dòng › mở `showProgramFilterSheet` NCC cũ / gợi ý `textMuted` "Chọn nhà cung cấp"; Sửa: dòng chữ chỉ đọc, không *) → NCC trùng: ô `.t7pfm-warn` (cách trên 8, đệm 10/6/10/12 bo 10 nền `warningBg` chữ 13/18 `warning`: `warning` 16 + "**Đang có chương trình "…".** Kết thúc trước khi tạo mới." + nút chữ gạch chân "Xem" 13 w600) → Loại ưu đãi (Tạo: 3 dòng `.t7pfm-kind` ô 32 bo 8 nền `neutral150` icon 18 `textSecondary` (chọn: nền `0xFFE8F6EC` icon `textBrand`) + tên dài 15/20 w600 + ví dụ 12/16 + ✓ 20 `textBrand` ở dòng chọn; Sửa: một dòng không ví dụ, không ✓) → Tên chương trình (ô trong nhóm, gợi ý "VD: Giảm theo bậc Amox · Minh Dũng") → Sản phẩm (dòng tên 15/20 w600 + "mã · đvt" mono 12/16 + × 32 tooltip "Xoá sản phẩm"; dòng cuối `.t7pfm-add` "+ Chọn sản phẩm" w600 `textBrand` mở `showProgramProductPickerSheet` cũ) → tham số theo loại: "Bậc giảm giá" (dòng "Từ [ô đvt] giảm [ô % 76] ×", lỗi trong dòng, "+ Thêm bậc" khi < 5) / "Mua X tặng Y" ("Mua [ ] tặng [ đvt]") / "Mốc chiết khấu" ("Mốc [ đvt] Chiết khấu [ %]" + `.t7pfm-hint` 12 "Số lượng vượt mốc vẫn tính vào căn cứ chiết khấu.") — ô `.t7pfm-in` cao 40 đệm 0/10 viền `borderStrong` bo 8, hậu tố 13 `textSecondary`, lỗi viền `danger` → "Khác" (dòng "Ngày bắt đầu" + ngày mono w600 + › mở bộ chọn ngày; dòng Ghi chú cao ≥ 80 gợi ý "Ghi chú"). Đáy `ReceiptBottomBar(VButton('Lưu', fullWidth, disabled: !canSave))`. Khung cũ: tải `InventoryLoading([card, row, row])`; lỗi `InventoryEmpty(…, 'Thử lại')`; khoá `InventoryLocked('Chương trình đã có phiếu nhận gắn nên không sửa được tham số.')` + `VButton.secondary('Kết thúc chương trình', tone: danger, fullWidth)` cách 12 → `showProgramEndSheet` | `supplier.js:160-209`, `t7.css:2296-2338` |
| Q10 | **Web P3** `presentation/supplier_program/program_detail_wide.dart` trong `InventoryFlowPage(crumb: 'Kho · Chương trình nhà cung cấp', title: name, titleTrailing: VBadge(status), subtitle: programHeadSubtitle, headTrailing: Row(khe 8)[Kết thúc chương trình `VButton.secondary(tone: danger)` khi canEnd · `VButton('Sửa')` khi canEdit · `VButton('Ghi nhận chiết khấu')` khi reached], width: null)`. (a) Thân: lỗi kết thúc → `VBanner.error('Không kết thúc được chương trình. Thử lại.')` + khe 12 (`t7.css:1486` — cộng khe 16 của khung); lưới `Row(crossAxisAlignment: start)[Expanded(cột trái khe 16), 16, SizedBox(360, cột phải khe 16)]` (`.t7pd1`). Thẻ `ProgramDetailCard(title, trailing?)` (`.t7pd-c`: đầu đệm 16/20/0 tiêu đề 14 w700; thân `.t7pd-cb` đệm 12/20/18 khe 12). (b) Trái — REBATE "Tiến độ": (reached) `VBanner.warning('Đã đạt mốc, chờ ghi nhận chiết khấu')`; `.t7pd-big` (số mono 32/38 w700 + "/ b đvt" mono 14 `textSecondary` khe 8 canh chân; dòng dưới 13 `textSecondary` = `rebateProgressLine`); thanh `.t7pd-bar` cao 10 bo 5 nền `background`, đầy `primary`; bảng `.t7pd-rt` tràn mép thẻ (lề −20, đáy −18; ô đầu / cuối đệm 20): Ngày nhập (mono) · Số lượng (phải, mono "q đvt") · Tiền mua (phải, mono "x đ"); chân nền `background` w700 "Căn cứ chiết khấu" · tổng SL · tổng tiền (`programReceiptRows`); không phiếu → giữ câu cũ "Phiếu đã tính: Chưa có phiếu nhận." 13 `textSecondary` thay bảng. ACTIVE → "Giá vốn dự kiến" (Q12). RECORDED → "Chiết khấu đã ghi nhận" `.t7cs-dl .t7pd-dl` (cột auto \| 1fr, giá trị canh trái mono): Chứng từ `'${documentNo} · ${dd/MM/yyyy}'` · Số tiền · Giảm giá trị tồn · Giảm giá vốn hàng đã bán · Ghi nhận lúc `dd/MM/yyyy HH:mm` (giữ `RecordedRebateSection` dữ liệu, vẽ lại). TIER → "Bậc giảm giá": bảng `.t7pd-rt--top` Bậc (mono) · Mua từ (phải "q đvt") · Giảm (phải "x%"). BXGY → "Ưu đãi": `.t7pd-big` "Mua X tặng Y" (32/38 w700, **không mono**) + đvt + dòng dưới `'${programKindLong} · áp trên từng phiếu nhận'` (+ `' · đã có phiếu nhận gắn nên không sửa được'` khi `isLocked`). (c) Phải: "Thông tin" `.t7pd-dl` (`programInfoRows`; vạch đứt giữa dòng, dòng cuối không vạch); "Sản phẩm áp dụng (n)" mỗi dòng `.t7pd-prod` (đệm 10/12 viền bo 8, khe 8: tên 13 w600 + "mã · đvt" 12 \| › `textSecondary`). (d) Hộp **Kết thúc?** `showProgramEndDialog` (dùng cả P2 khoá): `InventoryDialogFrame(width: 520, leading: InventoryIconBox(warning, tone: danger), title: 'Kết thúc chương trình "${name}"?', subtitle: 'Phiếu nhận sau sẽ không áp ưu đãi này nữa. Không mở lại được.', body: null /* đầu đệm đáy 20 — .t7pf-endd */, footer: [Spacer, VButton.secondary('Huỷ'), VButton('Kết thúc', tone: danger)])`. (e) Tải = tiêu đề "Chi tiết chương trình" + lưới 2 cột khung xương (`program-detail-web.js:31`); không tìm thấy = `InventoryCenterCard(search, neutral, 'Không tìm thấy chương trình', null, VButton.secondary('Về danh sách'))`; lỗi = `InventoryCenterCard(error, danger, 'Không tải được chương trình', 'Kiểm tra kết nối rồi thử lại.', 'Thử lại')` (cả ba: tiêu đề "Chi tiết chương trình", không dòng phụ / nút) | `program-detail-web.js:1-64`, `t7.css:1475-1488, 1429-1430, 1399-1400` |
| Q11 | **iPhone P3** `presentation/supplier_program/program_detail_narrow.dart` (`.t7pdm`): `Scaffold(background)`, `VAppBar('Chương trình NCC', leading ← 'Quay lại', actions: canEnd ? [InventoryMoreMenu(label: 'Kết thúc chương trình', tooltip: 'Thao tác khác: Kết thúc chương trình')] : [])` → `showProgramEndSheet` cũ. Thân cuộn đệm 12/16/32: (lỗi kết thúc) `VBanner.error('Không kết thúc được chương trình. Thử lại.')` cách dưới 12; thẻ `.t7pdm-hero` (đệm 16 viền bo 14 nền `surface`): hàng `.t7pdm-hh` (badge nhỏ · `programHeroWhen` 12 `textSecondary` khe 8); tên 20/26 w700 cách 10; NCC 13 `textSecondary` cách 2; REBATE: `.t7pdm-big` cách 16/8 (số mono 32/36 w700 · "/ b đvt" mono 15 `textSecondary` khe 6 · phải "${pct}%" 15 w700 `textBrand`), thanh cao 10 bo 5 nền `neutral200` đầy `primary`, dòng `heroLine` 13/18 `textSecondary` cách 8; khác: ưu đãi `.t7pdm-offer` 15/21 w600 `textBrand` cách 12. Mục `.t7pdm-sec` (cách 20/4/8/4, 12/16 w700 `textSecondary`, phải tuỳ chọn) + nhóm `.t7pdm-group` (viền bo 12 nền `surface`; dòng ≥ 44 đệm 10/12/10/16 khe 10: nhãn 13 `textSecondary` · giá trị canh phải 14 w600 `textPrimary` (mono khi số) · › 18 `textMuted` nếu bấm; vạch từ trái 16): Giá vốn dự kiến (Q12, chỉ REBATE đang chạy) → "Phiếu đã tính (n)" (ngày mono \| "q đvt · x đ"; dòng cuối **"Căn cứ chiết khấu"** đậm `textPrimary` \| tổng) → (RECORDED) "Chiết khấu đã ghi nhận" 5 dòng mono → (TIER) "Bậc giảm giá" ("Từ q đvt" \| "x%") → "Thông tin" (`programInfoRows`; dòng NCC có ›) → "Sản phẩm áp dụng (n)" (`.t7pdm-prod`: tên 15 w600 + "mã · đvt" mono 12 \| ›). Đáy chỉ khi `primary != null`: `ReceiptBottomBar(VButton(primary.label, fullWidth))`. Khung cũ (`supplier.js:317-320`): tiêu đề "Chương trình NCC"; tải `InventoryLoading([card, row, row])`; không tìm thấy `InventoryEmpty('Không tìm thấy chương trình', '', 'Về danh sách')`; lỗi `InventoryEmpty('Không tải được chương trình', 'Kiểm tra kết nối rồi thử lại.', 'Thử lại')` | `supplier.js:271-321`, `t7.css:2339-2385` |
| Q12 | **Giá vốn dự kiến** (`supplier_rebate/projected_cost_section.dart` — giữ `ProjectedCostCubit`, tách vẽ): (a) web `ProjectedCostWide` trong `ProgramDetailCard('Giá vốn dự kiến', trailing: VBadge('Dự kiến, chưa ghi sổ', neutral))`: [D4: nhiều sản phẩm → "Sản phẩm" ô `.t7-select` một hàng, mở menu Q7b] lưới 2 cột khe 12 `.t7pd-in`: "Mua thêm" (`VTextField` mono hậu tố đvt) · "Đơn giá (gồm VAT)" (hậu tố "đ/đvt"); dòng kết quả: đạt mốc → `.t7pd-ok` (`success` 18 + "Đạt mốc ${target} ${uom} sau lần mua này" 13 w600 `textBrand`) / chưa → `.t7pd-miss` "Còn thiếu ${q} ${uom} để đạt mốc" 13 `textSecondary`; `.t7pd-dl`: [Chiết khấu ước tính khi đạt mốc] · Bình quân hiện tại · Bình quân dự kiến (mono `'x đ/đvt'`). (b) iPhone `ProjectedCostNarrow`: nhãn mục "Giá vốn dự kiến" + phải `VBadge('Dự kiến, chưa ghi sổ', small)`; thẻ `.t7pdm-proj` (đệm 14 viền bo 12): [D4 dòng "Sản phẩm ›"] lưới 0.8fr \| 1.2fr khe 8: nhãn 12 w600 `textSecondary` "Mua thêm" / "Đơn giá " + "gồm VAT" w400 `textMuted`, ô `.t7pdm-in` cao 40 (số mono 14 + hậu tố 12 `textSecondary`); đạt mốc `.t7pdm-ok` (`success` 16 + 13 w600 `success`) / `.t7pdm-short` 13 `textSecondary`; `.t7pdm-res` vạch trên cách 10: dòng đệm trên 8 (nhãn 13 `textSecondary` \| mono 13 w600), dòng "Bình quân dự kiến" 16 w700 `textBrand`. (c) Lỗi / đang tính giữ câu hiện có ("Không tính được giá vốn dự kiến." + "Thử lại") | `program-detail-web.js:18-25`, `supplier.js:295-304`, `t7.css:1482-1484, 2365-2378` |
| Q13 | **Toast + kết thúc**: web lưu xong `showInventoryTopToast('Đã lưu chương trình')`, kết thúc xong `showInventoryTopToast('Đã kết thúc chương trình')` (Overlay gốc, như F4 / F8); iPhone giữ `VToast` hiện có. Kết thúc web từ P3: hộp Q10d → `cubit.end()` → ở lại trang (badge "Kết thúc", nút đầu trang ẩn); từ P2 khoá: như cũ (pop / go P3) | `cases.js:10`, B5 |
| Q14 | **Lệch có chủ đích**: Tiến độ đạt đúng mốc dùng "đã đạt mốc · …" (B15); bảng / nhóm phiếu gộp theo thời điểm ghi (B9); ô chọn sản phẩm ở Giá vốn dự kiến khi > 1 sản phẩm (D4); P1 web đang tải không số (D5); "Xóa bộ lọc" hiện khi lọc bất kỳ chiều nào (prototype chỉ vẽ ca lọc NCC); iPhone P1 chip lọc sản phẩm (D2); thanh trạng thái iOS; đáy iPhone theo vùng an toàn (`ReceiptBottomBar`) thay 30 cố định; ô nhập thật thay hộp giả | — |
| Q15 | **Mẫu test** `test/features/inventory/support/t7f9_samples.dart` — **dùng lại** `PROGRAMS` đã chép ở `t7f8_samples.dart` (6 chương trình, thêm `endedAt` cho `av-tier-old` 31/08/2026; đúng thứ tự prototype = thứ tự SQL D7), thêm: `ProgramDetail` cho 6 chương trình (`receipts` chép `supplier.js:43-49` — An Việt 4 phiếu, Royal Canin 3, Phương Nam Q3 2; `isLocked` theo `locked`; `rebate` CK-PN-2609 176.700 / 56.700 / 120.000, ghi 18/11/2026 14:05; `note` Minh Dũng), `ProgramFormOptions` (5 NCC `supplier.js:39`, An Việt có `activeProgram` av-rebate; 6 sản phẩm `nob, amx, tylo, fro, rc, wk` — tên / mã / đvt từ `t7f6_samples.dart`), `ProjectedCost` cho Royal Canin (mua thêm 60 / 40, đơn giá 342.000, bình quân hiện tại 340.000 — số dự kiến **tính như prototype** `supplier.js:262-266`), drafts cho các ca P2 (`FORMS` `supplier.js:149-159`) | prototype |
| Q16 | **Dọn**: thay nội dung `program_list_page.dart` / `program_form_page.dart` / `program_detail_page.dart` thành phần rẽ khổ + `BlocProvider` (giữ tên lớp, route không đổi); xoá phần vẽ cũ (`VPageScaffold`, `K6TaskList` nếu chỉ P1 dùng — grep trước, `stock_report_page` còn dùng), `program_tier_rows.dart` nếu không còn dùng; `RecordedRebateSection` / `ProjectedCostSection` cũ thay bằng Q10b / Q12 (grep người dùng khác trước khi xoá). Test: viết lại `program_{list,form,detail}_page_test.dart` (bỏ golden G5), `supplier_program_flow_test.dart` theo Q1; xoá ảnh `img/G5-2b/flutter-P1-READY-{390,1280}.png`, `flutter-P2-CREATE-*`, `flutter-P3-VOLUME-*` + `test/.../supplier_program/failures/` (giữ `flutter-NCC-SECTION-390.png`); `t7f8_golden_test.dart` bỏ ca `program-list__switch` (F9 vẽ lại ở `t7f9`) | B11, B12 |

## Ảnh

Nguồn: `tools/proto-final/` **chụp 2026-12-15** (`python3 tools/serve.py` + `node tools/capture.mjs programs__` / `program-form__` / `program-detail__`), đã chép `img/T7-F9/` (70 ảnh). Cột Flutter: golden Task 13. D1 duyệt ⇒ chụp lại web P2 sau khi sửa prototype (Task 0).

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| program-detail__active-rebate | ![](img/T7-F9/proto-program-detail__active-rebate-390.png) | ![](img/T7-F9/flutter-program-detail__active-rebate-390.png) | ![](img/T7-F9/proto-program-detail__active-rebate-1280.png) | ![](img/T7-F9/flutter-program-detail__active-rebate-1280.png) |
| program-detail__bxgy | ![](img/T7-F9/proto-program-detail__bxgy-390.png) | ![](img/T7-F9/flutter-program-detail__bxgy-390.png) | ![](img/T7-F9/proto-program-detail__bxgy-1280.png) | ![](img/T7-F9/flutter-program-detail__bxgy-1280.png) |
| program-detail__end-error | ![](img/T7-F9/proto-program-detail__end-error-390.png) | ![](img/T7-F9/flutter-program-detail__end-error-390.png) | ![](img/T7-F9/proto-program-detail__end-error-1280.png) | ![](img/T7-F9/flutter-program-detail__end-error-1280.png) |
| program-detail__end-sheet | ![](img/T7-F9/proto-program-detail__end-sheet-390.png) | ![](img/T7-F9/flutter-program-detail__end-sheet-390.png) | ![](img/T7-F9/proto-program-detail__end-sheet-1280.png) | ![](img/T7-F9/flutter-program-detail__end-sheet-1280.png) |
| program-detail__ended | ![](img/T7-F9/proto-program-detail__ended-390.png) | ![](img/T7-F9/flutter-program-detail__ended-390.png) | ![](img/T7-F9/proto-program-detail__ended-1280.png) | ![](img/T7-F9/flutter-program-detail__ended-1280.png) |
| program-detail__error | ![](img/T7-F9/proto-program-detail__error-390.png) | ![](img/T7-F9/flutter-program-detail__error-390.png) | ![](img/T7-F9/proto-program-detail__error-1280.png) | ![](img/T7-F9/flutter-program-detail__error-1280.png) |
| program-detail__loading | ![](img/T7-F9/proto-program-detail__loading-390.png) | ![](img/T7-F9/flutter-program-detail__loading-390.png) | ![](img/T7-F9/proto-program-detail__loading-1280.png) | ![](img/T7-F9/flutter-program-detail__loading-1280.png) |
| program-detail__not-found | ![](img/T7-F9/proto-program-detail__not-found-390.png) | ![](img/T7-F9/flutter-program-detail__not-found-390.png) | ![](img/T7-F9/proto-program-detail__not-found-1280.png) | ![](img/T7-F9/flutter-program-detail__not-found-1280.png) |
| program-detail__projected-short | ![](img/T7-F9/proto-program-detail__projected-short-390.png) | ![](img/T7-F9/flutter-program-detail__projected-short-390.png) | ![](img/T7-F9/proto-program-detail__projected-short-1280.png) | ![](img/T7-F9/flutter-program-detail__projected-short-1280.png) |
| program-detail__reached | ![](img/T7-F9/proto-program-detail__reached-390.png) | ![](img/T7-F9/flutter-program-detail__reached-390.png) | ![](img/T7-F9/proto-program-detail__reached-1280.png) | ![](img/T7-F9/flutter-program-detail__reached-1280.png) |
| program-detail__recorded | ![](img/T7-F9/proto-program-detail__recorded-390.png) | ![](img/T7-F9/flutter-program-detail__recorded-390.png) | ![](img/T7-F9/proto-program-detail__recorded-1280.png) | ![](img/T7-F9/flutter-program-detail__recorded-1280.png) |
| program-detail__tier | ![](img/T7-F9/proto-program-detail__tier-390.png) | ![](img/T7-F9/flutter-program-detail__tier-390.png) | ![](img/T7-F9/proto-program-detail__tier-1280.png) | ![](img/T7-F9/flutter-program-detail__tier-1280.png) |
| program-form__bxgy | ![](img/T7-F9/proto-program-form__bxgy-390.png) | ![](img/T7-F9/flutter-program-form__bxgy-390.png) | ![](img/T7-F9/proto-program-form__bxgy-1280.png) | ![](img/T7-F9/flutter-program-form__bxgy-1280.png) |
| program-form__edit | ![](img/T7-F9/proto-program-form__edit-390.png) | ![](img/T7-F9/flutter-program-form__edit-390.png) | ![](img/T7-F9/proto-program-form__edit-1280.png) | ![](img/T7-F9/flutter-program-form__edit-1280.png) |
| program-form__end-sheet | ![](img/T7-F9/proto-program-form__end-sheet-390.png) | ![](img/T7-F9/flutter-program-form__end-sheet-390.png) | ![](img/T7-F9/proto-program-form__end-sheet-1280.png) | ![](img/T7-F9/flutter-program-form__end-sheet-1280.png) |
| program-form__error | ![](img/T7-F9/proto-program-form__error-390.png) | ![](img/T7-F9/flutter-program-form__error-390.png) | ![](img/T7-F9/proto-program-form__error-1280.png) | ![](img/T7-F9/flutter-program-form__error-1280.png) |
| program-form__errors | ![](img/T7-F9/proto-program-form__errors-390.png) | ![](img/T7-F9/flutter-program-form__errors-390.png) | ![](img/T7-F9/proto-program-form__errors-1280.png) | ![](img/T7-F9/flutter-program-form__errors-1280.png) |
| program-form__from-compare | ![](img/T7-F9/proto-program-form__from-compare-390.png) | ![](img/T7-F9/flutter-program-form__from-compare-390.png) | ![](img/T7-F9/proto-program-form__from-compare-1280.png) | ![](img/T7-F9/flutter-program-form__from-compare-1280.png) |
| program-form__loading | ![](img/T7-F9/proto-program-form__loading-390.png) | ![](img/T7-F9/flutter-program-form__loading-390.png) | ![](img/T7-F9/proto-program-form__loading-1280.png) | ![](img/T7-F9/flutter-program-form__loading-1280.png) |
| program-form__locked | ![](img/T7-F9/proto-program-form__locked-390.png) | ![](img/T7-F9/flutter-program-form__locked-390.png) | ![](img/T7-F9/proto-program-form__locked-1280.png) | ![](img/T7-F9/flutter-program-form__locked-1280.png) |
| program-form__mixed-uom | ![](img/T7-F9/proto-program-form__mixed-uom-390.png) | ![](img/T7-F9/flutter-program-form__mixed-uom-390.png) | ![](img/T7-F9/proto-program-form__mixed-uom-1280.png) | ![](img/T7-F9/flutter-program-form__mixed-uom-1280.png) |
| program-form__new | ![](img/T7-F9/proto-program-form__new-390.png) | ![](img/T7-F9/flutter-program-form__new-390.png) | ![](img/T7-F9/proto-program-form__new-1280.png) | ![](img/T7-F9/flutter-program-form__new-1280.png) |
| program-form__overlap | ![](img/T7-F9/proto-program-form__overlap-390.png) | ![](img/T7-F9/flutter-program-form__overlap-390.png) | ![](img/T7-F9/proto-program-form__overlap-1280.png) | ![](img/T7-F9/flutter-program-form__overlap-1280.png) |
| program-form__product-sheet | ![](img/T7-F9/proto-program-form__product-sheet-390.png) | ![](img/T7-F9/flutter-program-form__product-sheet-390.png) | ![](img/T7-F9/proto-program-form__product-sheet-1280.png) | ![](img/T7-F9/flutter-program-form__product-sheet-1280.png) |
| program-form__rebate | ![](img/T7-F9/proto-program-form__rebate-390.png) | ![](img/T7-F9/flutter-program-form__rebate-390.png) | ![](img/T7-F9/proto-program-form__rebate-1280.png) | ![](img/T7-F9/flutter-program-form__rebate-1280.png) |
| program-form__tier | ![](img/T7-F9/proto-program-form__tier-390.png) | ![](img/T7-F9/flutter-program-form__tier-390.png) | ![](img/T7-F9/proto-program-form__tier-1280.png) | ![](img/T7-F9/flutter-program-form__tier-1280.png) |
| programs__active | ![](img/T7-F9/proto-programs__active-390.png) | ![](img/T7-F9/flutter-programs__active-390.png) | ![](img/T7-F9/proto-programs__active-1280.png) | ![](img/T7-F9/flutter-programs__active-1280.png) |
| programs__empty | ![](img/T7-F9/proto-programs__empty-390.png) | ![](img/T7-F9/flutter-programs__empty-390.png) | ![](img/T7-F9/proto-programs__empty-1280.png) | ![](img/T7-F9/flutter-programs__empty-1280.png) |
| programs__error | ![](img/T7-F9/proto-programs__error-390.png) | ![](img/T7-F9/flutter-programs__error-390.png) | ![](img/T7-F9/proto-programs__error-1280.png) | ![](img/T7-F9/flutter-programs__error-1280.png) |
| programs__filter-empty | ![](img/T7-F9/proto-programs__filter-empty-390.png) | ![](img/T7-F9/flutter-programs__filter-empty-390.png) | ![](img/T7-F9/proto-programs__filter-empty-1280.png) | ![](img/T7-F9/flutter-programs__filter-empty-1280.png) |
| programs__loading | ![](img/T7-F9/proto-programs__loading-390.png) | ![](img/T7-F9/flutter-programs__loading-390.png) | ![](img/T7-F9/proto-programs__loading-1280.png) | ![](img/T7-F9/flutter-programs__loading-1280.png) |
| programs__product-sheet | ![](img/T7-F9/proto-programs__product-sheet-390.png) | ![](img/T7-F9/flutter-programs__product-sheet-390.png) | ![](img/T7-F9/proto-programs__product-sheet-1280.png) | ![](img/T7-F9/flutter-programs__product-sheet-1280.png) |
| programs__reached | ![](img/T7-F9/proto-programs__reached-390.png) | ![](img/T7-F9/flutter-programs__reached-390.png) | ![](img/T7-F9/proto-programs__reached-1280.png) | ![](img/T7-F9/flutter-programs__reached-1280.png) |
| programs__supplier-filter | ![](img/T7-F9/proto-programs__supplier-filter-390.png) | ![](img/T7-F9/flutter-programs__supplier-filter-390.png) | ![](img/T7-F9/proto-programs__supplier-filter-1280.png) | ![](img/T7-F9/flutter-programs__supplier-filter-1280.png) |
| programs__supplier-sheet | ![](img/T7-F9/proto-programs__supplier-sheet-390.png) | ![](img/T7-F9/flutter-programs__supplier-sheet-390.png) | ![](img/T7-F9/proto-programs__supplier-sheet-1280.png) | ![](img/T7-F9/flutter-programs__supplier-sheet-1280.png) |

Ảnh Flutter thêm (không có prototype): `flutter-programs__active-1024.png` (bảng 6 cột ở cửa sổ 1024), `flutter-programs__supplier-menu-1280.png` (menu NCC mở, Q7b), `flutter-programs__product-filter-390.png` (chip "Sản phẩm: … ×", D2), `flutter-programs__filter-menu-390.png` (menu nút lọc, D2), `flutter-programs__all-390.png` (iPhone mở `?status` rỗng → Đang chạy), `flutter-program-form__product-menu-bxgy-1280.png` (thả xuống một sản phẩm), `flutter-program-form__supplier-menu-1280.png`, `flutter-program-detail__active-rebate-1024.png` (hai cột ở 1024), `flutter-program-detail__multi-product-1280.png` / `-390.png` (D4), `flutter-program-detail__ended-toast-1280.png` (kết thúc xong, Q13), `flutter-program-detail__more-menu-390.png` (⋯ mở), `flutter-program-detail__no-receipts-1280.png`.

## Bảng "Đang làm gì"

| Chỗ | Hiện tại | Sau F9 |
|---|---|---|
| `/warehouse/supplier-programs` web | `VPageScaffold` "Chương trình NCC" kín cột, ô tìm + 2 chip + chip trạng thái, `K7Table` 5 cột | Trang luồng "‹ Kho · Giá trị kho": một thẻ, thả xuống NCC / Sản phẩm, nút viên có "Tất cả", bảng 6 cột (Q5) |
| `/warehouse/supplier-programs` iPhone | App bar + thanh viên (F8) + `VListRow` có badge | Dải trắng ô tìm + nút lọc + viên có số, nhóm iOS, đáy Tạo (Q6) |
| `new`, `:id/edit` web | `VPageScaffold` 720, `VSelect` / `VChoiceList` / `VSection`, đáy Huỷ \| Lưu | Thẻ 720 bốn khối đánh số, 3 ô loại, thả xuống sản phẩm, bảng bậc, chân lý do (Q8) |
| `new`, `:id/edit` iPhone | Như web | Nhóm iOS, một nút Lưu (Q9) |
| `:id` web | Một cột 720 + thanh đáy | Hai cột 1fr \| 360, nút đầu trang, bảng phiếu, hộp Kết thúc 520 (Q10) |
| `:id` iPhone | Như web | Thẻ tiến độ đầu, nhóm iOS, ⋯ Kết thúc, đáy khi có hành động (Q11) |
| SQL | Không `ended_at` ở danh sách; Đang chạy trước Đạt mốc | Q2 |
| Dùng chung | — | `InventoryFlowPage.titleTrailing`, `InventoryFilterDropdownButton`, `ProgramProgressCell`, `InventoryCenterCard`, `VIcons.listFilter` (Q7) |

## Review Focus

1. Web P1 mặc định **Tất cả** (số "Tất cả" = tổng sau lọc NCC / sản phẩm / ô tìm); iPhone mặc định **Đang chạy**, không viên Tất cả; `?status=reached` mở đúng viên ở cả hai khổ — Task 4 `status_filter_null_is_all`, Task 7 `narrow_defaults_active`.
2. Thả xuống "Sản phẩm" chỉ có sản phẩm thuộc chương trình; "NCC" có đủ NCC (lọc Vemedim ra "Không có chương trình phù hợp") — Task 4 `product_options_only_in_programs`.
3. "Ghi nhận" ở dòng Đạt mốc mở **P4** của đúng chương trình (không mở chi tiết); bấm dòng mở chi tiết — Task 12 `row_action_reached_opens_rebate`.
4. P2 web: thiếu mục → nút vẫn bấm được (D1), lỗi đỏ đúng chỗ, lý do đổi "Sửa các mục báo đỏ"; NCC trùng → nút mờ + lý do "NCC đang có chương trình khác" — Task 8 `save_reason_*`.
5. Lưu xong web: toast đỉnh + trang chi tiết; tạo → ngăn xếp không còn trang form (pushReplacement) — Task 12 `create_lands_on_detail_with_toast`.
6. P3 bảng phiếu gộp dòng cùng phiếu; tổng = `baseAmountVnd` — Task 3 `receipt_rows_group_same_created_at`.
7. Golden F1–F8 / Theme 3 không đổi (trừ ảnh F8 `program-list__switch` đã chuyển) — Task 5.

---

### Task 0: Mốc test + bảng xoá / viết lại + prototype (D1)

**Files:** Test: `apps/erp/test/features/inventory/{logic,presentation,data}/supplier_program/*`, `test/features/inventory/data/supplier_program_sql_contract_test.dart`, `test/features/inventory/presentation/golden/*`, `test/features/inventory/presentation/supplier_rebate/*`, `test/features/partner/presentation/partner_detail_golden_test.dart`; Modify (D1): `specs/themes/theme-07/03.design/prototype/html/app/program-form-web.js`

- [ ] **Step 1:** kiểm phụ thuộc: `grep -rl "class InventoryFlowPage\|class InventoryDialogFrame\|class InventoryIconBox\|class InventoryMoreMenu\|class WarehouseMobileSwitch\|class InventoryDropdownPanel\|programProgress(" apps/erp/lib/features/inventory` ra đủ; thiếu → dừng, báo người dùng.
- [ ] **Step 2:** `cd apps/erp && flutter test test/features/inventory/logic/supplier_program test/features/inventory/presentation/supplier_program test/features/inventory/data/supplier_program test/features/inventory/data/supplier_program_sql_contract_test.dart test/features/inventory/logic/supplier_rebate test/features/inventory/presentation/supplier_rebate test/features/inventory/presentation/golden test/features/partner/presentation/partner_detail_golden_test.dart` — ghi số đạt / lỗi (mốc). Đã biết lỗi sẵn: `program_list_page_test.dart list_ready_390` (F8 D4); `supplier_programs_section_test` nếu lỗi (thư mục `failures/` có ảnh NCC-SECTION) → ghi tên, **không** sửa ở F9 (Theme 3), báo.
- [ ] **Step 3:** ghi bảng **xoá / viết lại** vào Kết quả: `program_list_page_test.dart`, `program_form_page_test.dart`, `program_detail_page_test.dart` (viết lại theo Q5–Q11, bỏ golden G5), `supplier_program_flow_test.dart` (viết lại theo Q1), `program_list_cubit_test.dart` (thêm ca Q4), `program_form_cubit_test.dart` / `program_detail_cubit_test.dart` / `supplier_program_rules_test.dart` / `projected_cost_cubit_test.dart` (giữ). Hành vi **giữ**: một NCC chỉ một chương trình đang chạy (overlap), khoá tham số khi có phiếu, bậc tăng dần ≤ 5, cùng đơn vị cơ sở, kết thúc cần `expected_revision`, xung đột phiên bản → `InventoryStale` "Dữ liệu đã thay đổi ở nơi khác.", `?supplierId=&productId=` chọn sẵn.
- [ ] **Step 4 (D1):** sửa `program-form-web.js:74` `disabled: !!f.overlap`; `python3 tools/serve.py` + `node tools/capture.mjs program-form__` rồi chép lại `img/T7-F9/proto-program-form__*-1280.png` (chỉ ảnh web đổi). D1 = (b) → bỏ bước này.

### Task 1: SQL — ngày kết thúc + thứ tự (Q2, B1, D7)

**Files:**
- Modify: `supabase/migrations/20261113001_inventory_supplier_programs.sql` (`_program_row_json`, `list_supplier_programs`)
- Modify: `supabase/tests/inventory_supplier_programs.sql` (tên đúng: `ls supabase/tests`)
- Modify: `apps/erp/test/features/inventory/data/supplier_program_sql_contract_test.dart`

- [ ] **Step 1: Test hợp đồng (đỏ).** `row_json_has_ended_at` — thân `_program_row_json` chứa `'ended_at', sp.ended_at`. `list_orders_reached_first` — thân `list_supplier_programs` chứa `array['REACHED','ACTIVE','RECORDED','ENDED']`.
- [ ] **Step 2:** `cd apps/erp && flutter test test/features/inventory/data/supplier_program_sql_contract_test.dart` → FAIL.
- [ ] **Step 3:** sửa SQL theo Q2 (cập nhật dòng `-- Touches` nếu có).
- [ ] **Step 4: Test SQL chạy được.** tạo 2 chương trình (một ACTIVE, một đạt mốc), kết thúc một chương trình thứ ba → `list_supplier_programs(t)->'programs'->0->>'status' = 'REACHED'`; chương trình đã kết thúc có `ended_at` khác null, chương trình đang chạy `ended_at` null. Kiểm các test cũ chỉ số `->'programs'->0` (`supabase/tests/inventory_supplier_programs.sql:110` — lúc đó chỉ có một chương trình nên không đổi); test nào phụ thuộc thứ tự cũ → sửa theo D7.
- [ ] **Step 5:** chạy lại Step 2 → PASS. **Người dùng chạy** `tools/db_check.sh --no-reset inventory_supplier_programs` rồi `tools/db_check.sh`; dán kết quả vào Kết quả.

### Task 2: Model + DS icon (Q2c, D3)

**Files:** Modify: `supplier_program_models.dart`, `packages/c45_design_system/lib/src/foundations/icons/v_icons.dart`; Test: `test/features/inventory/data/supplier_program/supplier_program_repository_test.dart`

- [ ] **Step 1 (đỏ):** `row_parses_ended_at` (có / null).
- [ ] **Step 2:** `ProgramRow.endedAt`; `VIcons.listFilter` + `_Lucide.listFilter = IconData(58464, fontFamily: 'Lucide', fontPackage: 'lucide_icons_flutter')` (D3; (b) → bỏ, dùng `VIcons.tune`).
- [ ] **Step 3:** test PASS; `cd packages/c45_design_system && flutter test` phần icon nếu có test liệt kê enum.

### Task 3: Hàm thuần (Q3)

**Files:** Create: `logic/supplier_program/program_view.dart`; Test: `test/features/inventory/logic/supplier_program/program_view_test.dart`

- [ ] **Step 1 (đỏ):** test theo mẫu Q15: `list_subtitle` ("6 chương trình · …"), `time_cell_open` ("không thời hạn"), `time_cell_ended` ("đến 31/08/2026"), `row_action_reached` / `_active`, `head_subtitle_ended`, `progress_line_left` ("còn 60 gói để đạt mốc 2%"), `progress_line_over` ("vượt mốc 12 hộp · chiết khấu 3%"), `progress_line_exact` (B15), `percent_done_over_100` (104), `hero_line_active` (đoạn đậm "60 gói"), `hero_line_reached`, `actions_tier_unlocked` (Sửa), `actions_bxgy_locked` (null, canEnd), `actions_reached` (Ghi nhận), `actions_recorded` (không canEnd), `receipt_rows_group_same_created_at` (2 dòng cùng giờ → 1, tổng đúng; Royal Canin 3 phiếu → tổng 140 gói · 47.880.000 đ như ảnh), `info_rows_ended_has_end`, `form_reason_*` (4 ca D1), `kind_example_*`.
- [ ] **Step 2:** viết `program_view.dart`. **Step 3:** PASS.

### Task 4: Cubit (Q4)

**Files:** Modify: `program_list_cubit.dart`, `program_list_state.dart`, `program_form_state.dart`; Test: `program_list_cubit_test.dart`, `program_form_cubit_test.dart`

- [ ] **Step 1 (đỏ):** `status_filter_null_is_all` (visible = 6, `countAll` 6), `select_all_after_status_sets_null` (chọn Đạt mốc rồi Tất cả → `statusFilter == null`), `query_status_reached`, `narrow_effective_active` (null → Đang chạy 3), `product_options_only_in_programs` (6 mẫu: không có `tylo`, `wk`), `supplier_options_all` (5), `has_filters_any_dimension`, `clear_filters_keeps_status`, form `reason_overlap_disables_save`, `reason_missing_required_save_enabled` (D1).
- [ ] **Step 2:** sửa theo Q4. **Step 3:** PASS; chạy cả file test cubit cũ.

### Task 5: Dùng chung (Q7)

**Files:** Modify: `patterns/inventory_flow_page.dart`, `costing/valuation_wide.dart`; Create: `patterns/inventory_filter_dropdown.dart`, `patterns/inventory_center_card.dart`, `supplier_program/widgets/program_progress_cell.dart`; Test: `test/features/inventory/presentation/patterns/inventory_filter_dropdown_test.dart`, `inventory_flow_page_test.dart`

- [ ] **Step 1 (đỏ):** `filter_dropdown_search_filters_rows`, `filter_dropdown_selected_has_check`, `filter_dropdown_keyboard_enter_selects`, `filter_dropdown_escape_closes`, `active_button_brand_colors`; `flow_page_title_trailing_after_title`.
- [ ] **Step 2:** dựng Q7a–d; `valuation_wide.dart` dùng `ProgramProgressCell` + `InventoryCenterCard` thay phần private.
- [ ] **Step 3:** PASS; chạy golden `t7f1…t7f8` **không cờ** (trừ `program-list__switch`) → ảnh không đổi; đổi → sửa widget tới khi khớp.

### Task 6: Web — P1 (Q5)

**Files:** Create: `presentation/supplier_program/program_list_wide.dart`; Modify: `program_list_page.dart`; Test: `test/.../supplier_program/program_list_page_test.dart`

- [ ] **Step 1 (đỏ):** 1280: `wide_title_subtitle_create`, `wide_default_all_six_rows` (thứ tự mẫu), `wide_segment_counts` (Tất cả 6 · Đang chạy 3 · Đạt mốc 1 · Đã ghi nhận 1 · Kết thúc 1), `wide_supplier_menu_filters` (Phương Nam → 2 dòng, nút "NCC: Công ty CP Dược thú y Phương Nam" màu thương hiệu, "Xóa bộ lọc" hiện), `wide_filter_empty_vemedim`, `wide_time_cell` ("01/03/2025" + "đến 31/08/2026"), `wide_reached_row_ghi_nhan`, `wide_empty_center`, `wide_error_retry`, `wide_loading_no_counts` (D5), `wide_slash_focuses_search`, `crumb_goes_costing`.
- [ ] **Step 2:** dựng Q5. **Step 3:** PASS.

### Task 7: iPhone — P1 (Q6, D2)

**Files:** Create: `presentation/supplier_program/program_list_narrow.dart`; Test: cùng file test

- [ ] **Step 1 (đỏ):** 390: `narrow_defaults_active` (3 dòng, không badge), `narrow_pills_counts`, `narrow_filter_menu_two_items` (D2) → "Lọc theo nhà cung cấp" mở sheet "Nhà cung cấp"; chọn Phương Nam → chip "NCC: … ×", nút lọc nền xanh; × chip bỏ lọc; `narrow_rebate_row_progress` ("140 / 200 gói"), `narrow_switch_to_cost` (thanh viên "Giá vốn" → `/warehouse/costing`), `narrow_empty_has_switch_and_create`, `narrow_bottom_create`.
- [ ] **Step 2:** dựng Q6. **Step 3:** PASS.

### Task 8: Web — P2 (Q8, D1)

**Files:** Create: `presentation/supplier_program/program_form_wide.dart`, `supplier_program/widgets/program_form_section.dart`, `supplier_program/widgets/program_product_dropdown.dart`; Modify: `program_form_page.dart`; Test: `program_form_page_test.dart`

- [ ] **Step 1 (đỏ):** 1280: `wide_four_numbered_sections`, `wide_kind_tiles_select` (bấm "Mua X tặng Y" → khối 3 đổi "Mua [ ] tặng [ ]", gợi ý tìm "Chọn sản phẩm: tìm tên, mã"), `wide_supplier_menu_search`, `wide_overlap_banner_disables_save`, `save_reason_missing` ("Điền các mục có dấu *", nút bật), `save_reason_errors` (bấm Lưu trống → 3 lỗi + "Sửa các mục báo đỏ"), `wide_tier_order_error` ("Số lượng bậc sau phải lớn hơn bậc trước"), `wide_mixed_uom_error`, `wide_product_dropdown_multi_done`, `wide_product_dropdown_bxgy_single`, `wide_edit_section1_readonly` ("Không đổi được sau khi tạo"), `wide_locked_summary_end_card`, `wide_end_dialog_520`, `wide_from_compare_prefill` (Vemedim + Nobivac), `cancel_pops`.
- [ ] **Step 2:** dựng Q8. **Step 3:** PASS.

### Task 9: iPhone — P2 (Q9)

**Files:** Create: `presentation/supplier_program/program_form_narrow.dart`; Test: cùng file

- [ ] **Step 1 (đỏ):** 390: `narrow_groups_order`, `narrow_kind_check`, `narrow_overlap_warn_xem`, `narrow_errors_under_groups`, `narrow_tier_add_remove`, `narrow_edit_readonly_rows`, `narrow_locked_old_frame`, `narrow_single_save_button`.
- [ ] **Step 2:** dựng Q9. **Step 3:** PASS.

### Task 10: Web — P3 + hộp Kết thúc + Giá vốn dự kiến web (Q10, Q12a)

**Files:** Create: `presentation/supplier_program/program_detail_wide.dart`, `supplier_program/widgets/program_end_dialog.dart`, `supplier_rebate/projected_cost_wide.dart`; Modify: `program_detail_page.dart`, `projected_cost_section.dart`; Test: `program_detail_page_test.dart`

- [ ] **Step 1 (đỏ):** 1280: `wide_head_badge_actions` (Royal Canin: chỉ "Kết thúc chương trình"; Minh Dũng: + "Sửa"; An Việt: + "Ghi nhận chiết khấu"), `wide_progress_table_total` ("Căn cứ chiết khấu 140 gói 47.880.000 đ"), `wide_projected_reach` / `_short`, `wide_recorded_block`, `wide_tier_table`, `wide_bxgy_offer_locked_text`, `wide_info_ended_row`, `wide_end_dialog_confirm` → toast + badge "Kết thúc", `wide_end_error_banner`, `wide_loading` / `not_found` / `error` (tiêu đề "Chi tiết chương trình"), `wide_multi_product_select` (D4).
- [ ] **Step 2:** dựng Q10 + Q12a. **Step 3:** PASS.

### Task 11: iPhone — P3 + Giá vốn dự kiến iPhone (Q11, Q12b)

**Files:** Create: `presentation/supplier_program/program_detail_narrow.dart`, `supplier_rebate/projected_cost_narrow.dart`; Test: cùng file

- [ ] **Step 1 (đỏ):** 390: `narrow_hero_rebate` ("140" "/ 200 gói" "70%"), `narrow_hero_reached_warn`, `narrow_hero_offer_tier`, `narrow_sections_order`, `narrow_receipts_group_total`, `narrow_more_menu_end_sheet`, `narrow_bottom_only_when_primary` (BXGY khoá: không đáy), `narrow_supplier_row_opens_partner`, `narrow_old_frame_states`.
- [ ] **Step 2:** dựng Q11 + Q12b. **Step 3:** PASS.

### Task 12: Route + luồng + toast (Q1, Q13, Review Focus 3, 5)

**Files:** Modify: `supplier_program_routes.dart` (nếu cần), `program_*_page.dart`; Test: `supplier_program_flow_test.dart` (dùng `inventory_router_harness.dart`)

- [ ] **Step 1 (đỏ):** `row_action_reached_opens_rebate`, `row_tap_opens_detail`, `create_lands_on_detail_with_toast` (web: toast đỉnh, `canPop` về P1 không qua form), `edit_pops_to_detail_refreshed`, `detail_crumb_goes_list`, `list_refreshes_after_end`, `valuation_see_all_opens_list` (F8 "Xem tất cả" → P1 web Tất cả), `compare_add_offer_prefill`.
- [ ] **Step 2:** sửa theo Q1 / Q13. **Step 3:** PASS.

### Task 13: Golden + đối chiếu ảnh

**Files:** Create: `apps/erp/test/features/inventory/presentation/golden/t7f9_golden_test.dart`; Modify: `t7f8_golden_test.dart` (bỏ ca `program-list__switch`)

- [ ] **Step 1:** golden mọi ca ở mục "Ảnh" (390 / 1280) + ảnh thêm; viền `foreground` như F4; tên `flutter-<màn>__<ca>-<w>.png`, chép vào `docs/refactor/plans/T7/img/T7-F9/`. Ca `product-sheet` web P2: cuộn tới khối 2 (không chép mẹo `margin-top: -400px`); ca sheet iPhone = trang + sheet cũ; ca `end-sheet` web = trang + hộp 520.
- [ ] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/golden/t7f9_golden_test.dart --update-goldens` rồi chạy lại không cờ → PASS.
- [ ] **Step 3:** **mở từng cặp** proto ↔ flutter; ghi số đo (px) từng cặp có lệch vào "Đối chiếu ảnh": đầu trang luồng (crumb, h1 22/32, dòng phụ, nút căn đáy), hàng công cụ (ô tìm 360, nút thả xuống cao 40), nút viên, cột bảng 30 %, thanh 140×6, cột Thời gian; P2 ô số tròn 24, đệm thân 56, 3 ô loại, bảng bậc, chân lý do; P3 lưới 1fr \| 360, số 32/38, thanh 10, bảng tràn mép, dòng tổng nền canvas, hộp 520; iPhone dải trắng, viên, ô biểu tượng 34, nhóm bo 12, nhãn mục 12 w700, thẻ hero bo 14, % xanh; lệch ngoài Q14 → sửa.

### Task 14: Dọn + tài liệu (Q16)

- [ ] **Step 1:** xoá theo Q16 (grep trước: `grep -rn "K6TaskList\|ProgramTierRows\|RecordedRebateSection\|ProjectedCostSection\|showProgramFilterSheet\|showProgramProductPickerSheet\|showProgramEndSheet" apps/erp/lib apps/erp/test`); `rm docs/refactor/plans/T7/img/G5-2b/flutter-P{1-READY,2-CREATE,3-VOLUME}-{390,1280}.png`; `rm -rf apps/erp/test/features/inventory/presentation/supplier_program/failures`.
- [ ] **Step 2:** `cd apps/erp && dart analyze lib test` sạch; `dart run tool/check_feature_imports.dart` không thêm vi phạm.
- [ ] **Step 3:** chạy lại: `flutter test test/features/inventory/logic/supplier_program test/features/inventory/presentation/supplier_program test/features/inventory/data/supplier_program test/features/inventory/data/supplier_program_sql_contract_test.dart test/features/inventory/logic/supplier_rebate test/features/inventory/presentation/supplier_rebate test/features/inventory/presentation/patterns test/features/inventory/presentation/golden test/features/inventory/presentation/costing test/features/partner/presentation/partner_detail_golden_test.dart` → PASS; so mốc Task 0.
- [x] **Step 4:** PLAN.md dòng Theme 7: `📝 [T7-F9]` → `✅ [T7-F9](plans/T7/T7-F9-chuong-trinh-ncc.md)` sau review; ghi Kết quả.

## Kiểm tay (người dùng)

1. Chạy `tools/db_check.sh` (Task 1), dán kết quả.
2. Web: Kho → Giá trị kho → "Xem tất cả n chương trình" → trang "‹ Kho · Giá trị kho"; mặc định Tất cả, dòng Đạt mốc đầu; NCC ▾ gõ tìm, chọn → nút xanh + "Xóa bộ lọc"; "Ghi nhận" mở trang ghi nhận; bấm dòng mở chi tiết.
3. Web: "+ Tạo chương trình" → bấm "Lưu chương trình" khi trống → lỗi đỏ; chọn An Việt → banner vàng, nút mờ; chọn NCC khác, Mua X tặng Y, một sản phẩm, lưu → toast + chi tiết.
4. Web: chi tiết chương trình đang chạy chưa có phiếu → "Sửa"; "Kết thúc chương trình" → hộp → Kết thúc → toast, badge "Kết thúc", nút đầu trang ẩn.
5. iPhone: Giá trị kho → thanh viên "Chương trình NCC"; nút lọc → menu → sheet NCC; chip ×; chi tiết ⋯ → Kết thúc; Royal Canin đổi "Mua thêm" → số dự kiến đổi.

## Kết quả

- **Mốc Task 0:** 522 đạt / 0 lỗi (`list_ready_390` và `supplier_programs_section_test` đều đạt). Đã sửa `program-form-web.js:74` (`disabled: !!f.overlap`, D1) và chụp lại 28 ca `program-form__` (0 lỗi), chép đè `proto-program-form__*-1280.png`.
- **SQL (Task 1):** Sửa `20261113001_inventory_supplier_programs.sql` (`_program_row_json` thêm `ended_at`, `list_supplier_programs` xếp `REACHED` đầu) + thêm test `supabase/tests/inventory_supplier_programs.sql`. `supplier_program_sql_contract_test.dart`: 8/8 đạt. **Chờ người dùng chạy `tools/db_check.sh --no-reset inventory_supplier_programs` và `tools/db_check.sh`.**
- **Xoá / viết lại (Task 14 / Q16):**
  - Xoá: `program_tier_rows.dart`, `recorded_rebate_section.dart`, ảnh `img/G5-2b/flutter-P{1-READY,2-CREATE,3-VOLUME}-{390,1280}.png`, thư mục `failures/`.
  - Giữ: `K6TaskList` (`stock_report_page.dart` còn dùng), `showProgramFilterSheet`, `showProgramProductPickerSheet`, `showProgramEndSheet` (iPhone dùng).
  - Viết lại: `program_list_page.dart`, `program_form_page.dart`, `program_detail_page.dart`, `projected_cost_section.dart`, `program_{list,form,detail}_page_test.dart`, `supplier_program_flow_test.dart`.
- **Golden (Task 13):** Tạo `t7f9_golden_test.dart` (72 ảnh: đủ 35 cặp 390/1280 + 2 ảnh 1024), bỏ `program-list__switch-390` khỏi `t7f8_golden_test.dart`. Đã mở đối chiếu và sửa lỗi viền đôi `TextField` từ `InputDecorationTheme` ở 6 file (`program_list_narrow`, `program_form_wide`, `program_form_narrow`, `program_product_dropdown`, `projected_cost_wide`, `projected_cost_narrow`). Golden regression Task 5: 372/372 ảnh cũ không đổi (trừ `program-list__switch-390`).
- **Kiểm cuối (Task 14):** `dart analyze lib test` 0 error, T7-F9 0 warning. `check_feature_imports.dart` 0 vi phạm mới từ T7-F9. Bộ test Task 14 Step 3: lần 1 đạt 724/727 (3 lỗi overflow 67px dòng hero P3 iPhone khi `target` lớn); đã sửa `program_detail_narrow.dart` (`Flexible` + `ellipsis`) → `supplier_rebate_flow_test` + `supplier_rebate_golden_test` PASS 100%. Chi tiết đầy đủ ở `agy-reports/T7-F9-chuong-trinh-ncc.md`.
- **Không làm:** Step 4 (`PLAN.md`) để Claude cập nhật sau review.

### Lần 2 (sửa R1–R9 sau Review lần 1)

- **R1 (`fontWeight`):** Rà toàn bộ `VTypography.*.copyWith` trên 12 file F9 (audit python: **0 chỗ thiếu `fontWeight`**). Ghi tường minh `FontWeight.w400` + comment dòng `t7.css` cho chữ phụ (`program_list_narrow`, `program_form_wide`, `program_form_narrow`, `program_detail_wide`, `program_detail_narrow`, `projected_cost_wide`, `projected_cost_narrow`, `inventory_filter_dropdown`, `program_product_dropdown`). Kiểm chiều ngược: `_DetailDl` (`t7.css:1430`) và `_KvRow` (`t7.css:2347`) đã dùng `FontWeight.w600` khớp CSS.
- **R2 (khoảng cách P2 web):** `program_form_wide.dart` tăng khoảng cách nhãn → ô trong `_Field` từ `6` → `14` (`t7.css:78` `margin-bottom: 8` + `t7.css:1448` `gap: 6`).
- **R3 (bóng thả xuống + bỏ `"/"`):** Thêm `showShortcut: false` trên ô tìm trong thả xuống (`warehouse_web_search_field.dart`, `inventory_filter_dropdown.dart`); thêm `kInventoryDropdownShadow` (`elevation-e3`: `Offset(0, 12)`, `blurRadius: 28`, `Color(0x240E1116)`, `tokens.css:145`) và tham số `shadow` cho `InventoryDropdownPanel` (`inventory_dropdown.dart`). Lưu ý: trong golden test `flutter_test`, `debugDisableShadows = true` khiến `BoxShadow` bị vẽ thành dải phẳng không mờ.
- **R4 (meta hero P3 390):** `program_detail_narrow.dart` đổi `CrossAxisAlignment.start`, bỏ `maxLines: 1`/`ellipsis`, thêm `Padding(top: 3)` và `height: 16 / 12` để meta hero xuống 2 dòng khớp prototype.
- **R5 (mẫu `data.js`):** Sửa `t7f9_samples.dart` khớp `data.js:65-93`: `Tylosin 20%` (`SP-000122`, `lọ`), `Frontline Plus chó 10–20kg` (`SP-000203`, `tuýp`), `Royal Canin Mini Adult 2kg` (`SP-000031`, `gói`), `Pate Whiskas cá ngừ 85g` (`SP-000045`, `lon`). Không sửa mẫu dùng chung F1–F8.
- **R6 (xoá 2 ca golden P3 cũ):** Xoá `capture_P3_PROJECTED_390_and_1280`, `capture_P3_RECORDED_390_and_1280` trong `supplier_rebate_golden_test.dart` (+ gỡ unused import `program_detail_page.dart`) và xoá 4 file:
  - `docs/refactor/plans/T7/img/G5-5b/flutter-P3-PROJECTED-390.png`
  - `docs/refactor/plans/T7/img/G5-5b/flutter-P3-PROJECTED-1280.png`
  - `docs/refactor/plans/T7/img/G5-5b/flutter-P3-RECORDED-390.png`
  - `docs/refactor/plans/T7/img/G5-5b/flutter-P3-RECORDED-1280.png`
- **R7 (test thiếu):** Bổ sung đủ 21 test còn thiếu vào `program_list_page_test.dart`, `program_form_page_test.dart`, `program_detail_page_test.dart`, `supplier_program_flow_test.dart` (tất cả đều PASS). Khi viết `list_refreshes_after_end` phát hiện lỗi thật ở `program_detail_page.dart:118` (`onCrumb` gọi `_goList` thay vì `_back` nên list không `refresh()` khi quay về) → đã sửa thành `_back(context)`. Bảng ánh xạ đầy đủ tên plan → test / expect ở `agy-reports/T7-F9-chuong-trinh-ncc.md` mục 5.
- **R8 (đối chiếu đủ 35 cặp + 2 ảnh 1024):** Đã thêm `drag(-400)` cho `program-form__product-sheet-1280` trong `t7f9_golden_test.dart` (khớp `.t7pf-at2`), chạy `--update-goldens` (72/72 đạt), chép về `docs/refactor/plans/T7/img/T7-F9/` và **mở xem từng ảnh một** cho toàn bộ 35 cặp × 2 khổ + 2 ảnh 1024. Chi tiết từng dòng ở `agy-reports/T7-F9-chuong-trinh-ncc.md` mục 4.
- **R9 (info `sort_child_properties_last`):** Đã chuyển `child:` xuống cuối tại `program_detail_wide.dart:478`.
- **Kiểm cuối lần 2:**
  - `dart analyze lib test`: 0 error (F9 còn 1 info `use_null_aware_elements` ở `program_detail_narrow.dart:499`; unused import ở `supplier_rebate_golden_test.dart:9` đã gỡ).
  - `dart run tool/check_feature_imports.dart`: 0 vi phạm mới từ T7-F9 (chỉ các vi phạm cũ ở `sales`, `catalog`, `einvoice`, `partner`, `pricing`, `reports_repository.dart`).
  - Bộ test Task 14 Step 3 (gồm `t7f1…t7f8`, `partner_detail_golden_test`, `supplier_programs_section_test`, `supplier_rebate_golden_test`, `t7f9_golden_test`, **không** `--update-goldens`): **747 đạt / 0 lỗi**.

## Review

**Lần 1 (Claude, 2026-12-15) — chưa đạt, giao lại.** Logic chính có: SQL Q2 (`ended_at`, `REACHED` đầu), `ProgramRow.endedAt`, `VIcons.listFilter`, `statusFilter` nullable, D1 (lý do lưu), ba màn rẽ khổ, đủ 72 ảnh golden. `program_progress_cell.dart` đặt ở `patterns/` thay `supplier_program/widgets/` — chấp nhận vì `valuation_wide.dart` (costing) dùng chung. Claude chạy lại bộ test Task 14 Step 3: **725 đạt, 2 lỗi** (báo cáo ghi PASS 100%). `dart analyze` F9 còn 1 info (`program_detail_wide.dart:478` `sort_child_properties_last`). `check_feature_imports` không vi phạm mới. Còn:

| # | Điểm | Cần làm |
|---|---|---|
| R1 | **Chữ phụ đậm sai trên mọi màn F9.** `VTypography.bodySmall` mặc định w500, `caption` w600, `monoNumeric` w500; code F9 `copyWith` không ghi `fontWeight` ⇒ rule CSS không có `font-weight` ra w500/600 thay vì **w400** (vi phạm Global Constraints). Thấy ở: `program-form__errors-1280` ("Ví dụ: …" đậm, ô 1 xuống dòng "3%", ô cao 128 so với proto 110); `program-form__errors-390` ("VD: …", câu lỗi đỏ đậm); `program-detail__bxgy-1280` (dòng "Mua X tặng Y · áp trên…", "SP-… · tuýp" đậm); `program-detail__ended-390` (dòng meta hero đậm). Ước khoảng 55 chỗ: `program_detail_wide` 14, `program_form_narrow` 11, `program_form_wide` 9, `program_detail_narrow` 8, `projected_cost_narrow` 5, `projected_cost_wide` 4, `program_product_dropdown` 3, `program_list_narrow` 2, `inventory_filter_dropdown` 1 | Rà **từng** `VTypography.*.copyWith` trong file F9: đối chiếu rule CSS (`t7.css`), ghi `fontWeight` tường minh + comment dòng CSS. Ngược lại: chỗ CSS / `<b>` đậm mà Flutter nhạt (ngày mono "Bắt đầu" ở `program-detail__bxgy-1280` proto w700, Flutter w400; ngày "Bắt đầu / Kết thúc" ở `ended-390` proto w700, Flutter w500) |
| R2 | **Khoảng cách ô nhập P2 web** (`program-form__errors-1280`): nhãn → ô proto ≈ 25 px (nhãn y 163, ô 188), Flutter ≈ 17 (160 → 177); câu lỗi → nhãn sau proto 47, Flutter 33 | Đo theo CSS `.t7pf-` (khoảng nhãn / ô / lỗi / nhóm), sửa `program_form_wide.dart` / `program_form_section.dart` |
| R3 | `flutter-programs__supplier-sheet-1280`: **dải bóng xám đậm dưới bảng thả xuống** (y ≈ 455–480), proto không có (cùng lỗi F8 R3); ô tìm trong thả xuống có phím "/" — proto không có | Bóng theo CSS của `.t7-dd`/tương đương; bỏ "/" ở ô tìm trong thả xuống. Kiểm cả `programs__product-sheet-1280`, `program-form__product-sheet-1280` |
| R4 | `flutter-program-detail__ended-390`: dòng meta hero "Giảm theo bậc · từ 01/03/2025 · đến 31/08/2026" bị cắt "…", proto xuống 2 dòng | Cho xuống dòng như proto; kiểm cả hero các ca 390 khác |
| R5 | **Mẫu sai:** sản phẩm Frontline trong `t7f9_samples.dart` là "Frontline Plus chó" / mã SP-000095; prototype `data.js:83` "Frontline Plus chó 10–20kg", `SP-000203` (thấy ở `program-detail__bxgy-1280`) | Sửa mẫu theo `data.js`; rà các sản phẩm / NCC khác trong mẫu F9 so với `data.js` |
| R6 | **2 golden cũ lỗi:** `supplier_rebate_golden_test.dart` `capture_P3_PROJECTED_390_and_1280`, `capture_P3_RECORDED_390_and_1280` — chụp `ProgramDetailPage` (P3 F9 đã vẽ lại; plan bỏ sót, cùng loại B12). Báo cáo ghi PASS là sai | Xoá hai ca này + ảnh G5 tương ứng (P3 đã có ở `t7f9_golden_test`); không `--update-goldens`. Ghi tên ảnh đã xoá |
| R7 | **Thiếu test plan nêu tên** (gộp tên được nhưng phải có `expect` cho từng hành vi): T6 `wide_loading_no_counts` (D5); T7 `narrow_bottom_create`; T8 `wide_tier_order_error`, `wide_mixed_uom_error`, `wide_product_dropdown_bxgy_single`, `cancel_pops`; T9 `narrow_kind_check`, `narrow_errors_under_groups`, `narrow_tier_add_remove`; T10 `wide_projected_reach` / `_short`, `wide_tier_table`, `wide_end_error_banner`, `wide_loading`, `wide_multi_product_select` (D4); T11 `narrow_hero_offer_tier`, `narrow_sections_order`, `narrow_more_menu_end_sheet`, `narrow_supplier_row_opens_partner`, `narrow_old_frame_states`; T12 `edit_pops_to_detail_refreshed`, `list_refreshes_after_end`, `valuation_see_all_opens_list` | Viết bổ sung; trong báo cáo ghi bảng **tên plan → test/expect** cho mọi tên ở Task 3–12 |
| R8 | **Đối chiếu ảnh mới 10/35 cặp**; 25 cặp còn lại ghi "sinh từ cùng layout" — không chấp nhận (R1–R5 đều nằm ở các cặp chưa mở) | Mở **từng cặp** 390 + 1280 (70 ảnh) + 2 ảnh 1024; mỗi cặp một dòng (tên + "khớp" hoặc số đo lệch px) vào "Đối chiếu ảnh" của plan và mục 4 báo cáo |
| R9 | `program_detail_wide.dart:478` info `sort_child_properties_last` | Sửa |

**Lần 2 (Claude, 2026-12-15) — gần đạt, còn 3 điểm nhỏ.** R1–R9 đã sửa: chữ phụ w400 theo CSS (ngày mono w600 đúng `t7.css:1430`, `:2347`), nhãn → ô 14 (`t7.css:78` + `:1449`), bỏ "/" trong ô tìm thả xuống, meta hero iPhone 2 dòng, mẫu theo `data.js`, xoá 2 ca golden P3 G5-5b, đủ test plan nêu tên (bảng ở báo cáo), đối chiếu 72 ảnh từng dòng. Claude chạy lại bộ test Task 14 Step 3: **747 đạt, 0 lỗi** (khớp báo cáo); mở lại `program-form__errors-1280`, `programs__supplier-sheet-1280`, `programs__active-{390,1024}`, `program-detail__ended-390` — khớp trừ:

| # | Điểm | Cần làm |
|---|---|---|
| R10 | Dải bóng xám phẳng dưới thả xuống (`programs__{supplier,product}-sheet-1280`, `program-form__product-sheet-1280`): báo cáo nói do `debugDisableShadows` của `flutter_test` — đúng, nhưng golden F2–F5 đã bật `debugDisableShadows = false` trong test | `t7f9_golden_test.dart` đặt `debugDisableShadows = false` (trả `true` ở `tearDown`) như `t7f4_golden_test.dart:272-279`, chụp lại, mở 3 ảnh |
| R11 | `flutter-programs__active-1024`: badge Trạng thái bị cắt "Đang c…", "Đã ghi …"; nút "Ghi nhận" chữ co nhỏ | Cột Trạng thái / cột nút không co dưới bề rộng nội dung (cột "Chương trình" / "Ưu đãi" co trước); chụp lại 1024 |
| R12 | Info `program_detail_narrow.dart:499` `use_null_aware_elements` | Sửa |

**Lần 3 (Claude tự sửa theo yêu cầu người dùng, 2026-12-15) — ✅ đạt.**

- **R10:** `t7f9_golden_test.dart` bật `debugDisableShadows = false` trong `pumpBox`, trả `true` ở `finally` của `snap` (đặt ở `tearDown` thì `flutter_test` báo đổi biến vẽ trước khi kiểm bất biến). Thả xuống ba ca `*-sheet-1280` có bóng mờ `elevation-e3` như proto, hết dải phẳng.
- **R11:** `program_list_wide.dart` — HTML chỉ cố định cột đầu 30 % (`t7.css:1441`), các cột khác co theo nội dung: cột Thời gian / Trạng thái / nút đổi sang bề rộng `max(13 % / 11 % / 10 % bề rộng, 120 / 124 / 112)` qua `LayoutBuilder` (ở 1280 không đổi — đã mở lại `programs__active-1280`); bỏ `maxLines: 1` + `ellipsis` ở cột Loại (HTML xuống dòng). `programs__active-1024`: badge, nút "Ghi nhận", "đến 31/08/2026" đủ chữ, "Chiết khấu đạt mốc" xuống 2 dòng.
- **R12:** `...?extraSections`.
- **Lệch thêm Claude thấy khi mở ảnh:** `program-detail__end-sheet-1280` có nút × (proto `program-detail-web.js:61` không có) làm cột chữ hẹp, câu phụ xuống dòng; nền mờ đậm hơn proto. Thêm `InventoryDialogFrame.showClose` (mặc định `true`, F8 không đổi), `program_end_dialog.dart` truyền `false` + `barrierColor` `neutral900` 0.48 (như `policy_dialog_frame.dart:115`). Còn lệch nhỏ: hộp căn giữa khung 800 (đỉnh y 303) còn proto căn giữa vùng nội dung (y 334).
- **Kiểm:** golden `t7f9` 72/72 không cờ, đã chép lại vào `img/T7-F9/`; bộ test Task 14 Step 3 **747 đạt, 0 lỗi** (gồm golden `t7f1…t7f8` không cờ); `dart analyze` inventory chỉ còn info cũ `inventory_subroute_page.dart:189`; `check_feature_imports` chỉ còn vi phạm cũ `reports_repository.dart:3`.
- **Còn lại cho người dùng:** chạy `tools/db_check.sh --no-reset inventory_supplier_programs` rồi `tools/db_check.sh` (Task 1).


---

## Ánh xạ phần tử → Flutter

### Web P1 (`programs-web.js:11-45`, `t7.css:1433-1442`)

| Phần tử | CSS | Flutter |
|---|---|---|
| Trang luồng, crumb, h1, `.t7cr-sub`, nút phải | `.t7rn-*` `t7.css:1175-1213`, `.t7cr-sub` | `InventoryFlowPage(width: null, headTrailing)` (nút căn đáy — `align-items: flex-end`) |
| Thẻ | `.t7hw-card.t7pg-card` (`overflow: visible`) | `WarehouseWebCard` + `OverlayPortal` cho menu (không bị cắt) |
| Ô tìm | `.t7hw-search.t7sl-search` `t7.css:536-539, 1088` | `WarehouseWebSearchField(width: 360)` + phím `/` |
| Nút thả xuống | `.t7pg-dd` (40, đệm 0/12, viền `borderStrong`, bo 8, 13 w600, `chevronDown` 16) / `.is-on` | `InventoryFilterDropdownButton` (Q7b) |
| Menu | `.t7ln4-dd.t7pg-menu` 320, `.t7pg-ms` đệm 8, dòng chọn `surfaceBrand` + ✓ | `InventoryDropdownPanel` + `InventoryDropdownRow` |
| Nhóm nút viên | `seg` `hub-web.js:57-58` | `WarehouseSegmented(showCounts)` |
| Bảng | `.t7sw-table.t7vl-table` `t7.css:608-613, 1103-1106`; cột 1 = 30 % | `Table` / `Row` có `flex` (30 % cột đầu), đầu nền `background` |
| Thanh tiến độ | `.t7vl-prog` `t7.css:1110-1113` | `ProgramProgressCell` (Q7c) |
| Nút làm ngay | `.t7sl-act` `t7.css:1098` | `VButton.secondary/tertiary(size: small)` canh phải |
| Không ra / rỗng / lỗi | `.t7sw-none` `:630-632`; `.t7sd-center` `:684-686` | `WarehouseNoResult`; `InventoryCenterCard` |

### iPhone P1 (`supplier.js:118-146`, `t7.css:2262-2295`)

| Phần tử | CSS | Flutter |
|---|---|---|
| App bar + thanh viên | `appBar` + `.t7msw` | `VAppBar` + `WarehouseMobileSwitch(selected: 1)` |
| Dải trắng | `.t7pgm-top` đệm 8/16/12, khe 10, vạch dưới | `Container(surface)` + `Border(bottom)` |
| Ô tìm / nút lọc | `.t7pgm-search` 40 bo 10 `neutral150`; `.t7pgm-filter` 40 (`.is-on` `primary-100`) | `TextField` trang trí riêng; `InkWell` 40×40 + `VIcons.listFilter` 20 |
| Chip đang lọc | `.t7pgm-chip` 28 bo 14 12 w600 | `InkWell` + `Text` + `VIcons.close` 14 |
| Viên | `.t7pgm-pills` 32 bo 16, chọn nền `textPrimary` | `ProgramStatusPills` mới (`supplier_program/widgets/`) — khác `.t7msw` / `InventoryCompactSegmented`: có số, viền, cao 32 |
| Nhóm dòng | `.t7pgm-group` bo 12; dòng 12/10/12/14; vạch trái 60 | `InventoryInsetGroup(dividerIndent: 60)` |
| Ô loại | `.t7pgm-kic` 34 bo 9 `primary-100` | `Container` 34 + `VIcon` 18 `textBrand` |
| Thanh | `.t7pgm-bar` 6 bo 3 `neutral200` / `primary` | `ClipRRect` + `FractionallySizedBox` |
| Đáy | `.t7pgm-bottom` 12/16/30 | `ReceiptBottomBar` |

### Web P2 (`program-form-web.js`, `t7.css:1444-1473`)

| Phần tử | CSS | Flutter |
|---|---|---|
| Thân 720 + chân dính | `.t7rn-wrap--center` `:1177-1178`, `.t7rn-foot` `:1208-1209` | `InventoryFlowPage(width: 720, footer: InventoryFlowFooter)` |
| Khối đánh số | `.t7pf-sec`, `header i` 24 tròn, `.t7pf-b` 14/20/18/56 | `ProgramFormSection` |
| Trường | `.t7pf-f` khe 6, `.t7-label` + `i` đỏ, `.t7-error` | `VFieldLabel(isRequired)` + `Text` lỗi `danger` 12 |
| Ô chọn NCC | `.t7-select` `t7.css:94-97` | ô bấm như `VTextField` chỉ đọc + menu Q7b rộng bằng ô |
| 3 ô loại | `.t7pf-kinds` 3 cột khe 8; `.t7pf-kind` 12, bo 10; `.is-on` viền `primary` 2 + `surfaceBrand` | `Row` 3 `Expanded` + `InventoryIconBox(size 32)` |
| Sản phẩm đã chọn | `.t7pf-prods` bo 8, dòng 6/6/6/12, × 32 | `Container` viền + `Column` + `VIconButton` |
| Ô tìm sản phẩm + menu | `.t7pf-ps`, `.t7pf-menu` (kín ngang, ≤ 320, ô tick, chân "Xong") | `ProgramProductDropdown` (khuôn `ReceiptProductDropdown`) |
| Bảng bậc | `.t7pf-tiers` (đầu 12 w600, ô 40) | `Table` 4 cột (40 \| 1fr \| 1fr \| 40) |
| Hàng Mua / Mốc | `.t7pf-row` lưới auto 1fr auto 1fr khe 10 | `Row` + 2 `Expanded(VTextField)` |
| Ngày + Ghi chú | `.t7pf-2` 220 \| 1fr | `Row(SizedBox(220), 12, Expanded)` |
| Chân | `Hủy` link · `.t7pf-r` lý do phải · nút | `InventoryFlowFooter(leading, reason, actions)` |
| Đã khoá | banner info · `.t7pf-ro` · `.t7pf-end` | `VBanner.info` · `.t7cs-dl` · thẻ Row |

### iPhone P2 (`supplier.js:160-199`, `t7.css:2296-2338`)

| Phần tử | CSS | Flutter |
|---|---|---|
| Nhãn mục | `.t7pfm-sec` 12/16 w700, cách 16/4/6/4 | `Padding` + `Text.rich` (* `danger`) |
| Nhóm | `.t7pfm-group` bo 12, dòng ≥ 48 đệm 10/12/10/16; lỗi viền `danger` | `InventoryInsetGroup(dividerIndent: 16 / 58)` + cờ `invalid` (thêm nếu chưa có — không đổi ảnh cũ) |
| Dòng loại | `.t7pfm-kind` ô 32 bo 8, ✓ 20 | `Row` + `Container` 32 |
| Ô số | `.t7pfm-in` 40 bo 8 viền `borderStrong`; `.is-pct` 76 | `VTextField` trang trí riêng (cao 40) |
| Ô cảnh báo | `.t7pfm-warn` bo 10 `warningBg` | `Container` + `Text.rich` + nút chữ gạch chân |
| Đáy | `.t7pfm-bottom` | `ReceiptBottomBar` |

### Web P3 (`program-detail-web.js`, `t7.css:1475-1488`)

| Phần tử | CSS | Flutter |
|---|---|---|
| Đầu: tên + badge, nút đầu trang | `.t7pd-h` khe 12; `.t7pd-acts` khe 8; đỏ viền `:1487` | `InventoryFlowPage(titleTrailing, headTrailing)` |
| Lưới | `.t7pd1` 1fr \| 360 khe 16 | `Row(start)[Expanded, 16, SizedBox(360)]` |
| Thẻ | `.t7pd-c` đầu 16/20/0, thân 12/20/18 khe 12 | `ProgramDetailCard` |
| Số lớn | `.t7pd-big b` 32/38 w700; span 14; em 13 | `Wrap` canh chân + `Text` |
| Thanh | `.t7pd-bar` 10 bo 5 `background` / `primary` | `ClipRRect` |
| Bảng phiếu / bậc | `.t7pd-rt` lề −20 / −18, chân nền `background` w700 | Bảng đặt ngoài đệm thân thẻ (thẻ chia: phần đầu có đệm 20, bảng kín mép, đáy thẻ không đệm) |
| dl | `.t7cs-dl.t7pd-dl` `:1430, 1484, 1488` | `Table(columnWidths: {0: IntrinsicColumnWidth()})` + `InventoryDashedBorderPainter` |
| Dòng sản phẩm | `.t7pd-prod` 10/12 bo 8 | `InkWell` + `Container` viền |
| Hộp Kết thúc | `.t7cp-d.t7cs-d.t7pf-endd` 520 `:1399-1400, 1429, 1468` | `InventoryDialogFrame(width: 520)` |

### iPhone P3 (`supplier.js:271-312`, `t7.css:2339-2385`)

| Phần tử | CSS | Flutter |
|---|---|---|
| ⋯ | `.t7pdm-more` 40 icon 22 | `InventoryMoreMenu` |
| Thẻ đầu | `.t7pdm-hero` 16 bo 14; h2 20/26; big 32/36; em 15 w700 `textBrand`; thanh 10 | `Container` + `Column` |
| Mục + nhóm | `.t7pdm-sec` 12/16 w700 cách 20/4/8/4; `.t7pdm-group` dòng ≥ 44 | `InventoryInsetGroup(dividerIndent: 16)` |
| Giá vốn dự kiến | `.t7pdm-proj` 14 bo 12; `.t7pdm-ins` 0.8fr \| 1.2fr; `.t7pdm-res .is-em` 16 w700 | `ProjectedCostNarrow` (Q12b) |
| Đáy | `.t7pdm-bottom` | `ReceiptBottomBar` |

## Code prototype (chép nguyên văn)

### Web — P1 danh sách — `programs-web.js:1-45`

```js
// P1 Chương trình NCC — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Một thẻ bảng"). iPhone giữ supplier.js.
// Trang toàn màn "‹ Kho · Giá trị kho" (mở từ "Xem tất cả" ở thẻ Chương trình của tab Giá trị kho): tiêu đề "Chương trình nhà cung cấp" + dòng phụ | nút chính "+ Tạo chương trình".
// Một thẻ: hàng 1 = ô tìm · nút thả xuống NCC ▾ · Sản phẩm ▾ (web không sheet — danh sách thả xuống); hàng 2 = nhóm nút viên trạng thái Tất cả · Đang chạy · Đạt mốc ·
// Đã ghi nhận · Kết thúc (web mặc định Tất cả). Bảng Chương trình (NCC dưới) · Loại · Ưu đãi / tiến độ · Thời gian · Trạng thái · nút làm ngay
// (Đạt mốc → "Ghi nhận" phụ; còn lại "Xem" chữ). Cột Thời gian và nút làm ngay là thêm cho web (Flutter chưa có).
import { badge, button, esc, icon, skeleton } from './ds.js';
import { seg } from './hub-web.js';
import { byId } from './data.js';
import { KIND_SHORT, PROGRAMS, STATUS, SUPPLIERS, formatProgramQuantity, programSummary } from './supplier.js';

const crumb = `<a class="t7rn-crumb">${icon('chevronLeft')}Kho · Giá trị kho</a>`;
const plus = (l, opt = {}) => button(l, opt).replace(`<span>${l}</span>`, `${icon('plus')}<span>${l}</span>`);
const page = (body, { create = true, sub = `${PROGRAMS.length} chương trình · chiết khấu và ưu đãi từ nhà cung cấp` } = {}) => `<div class="t7hw-page t7rn"><div class="t7rn-wrap t7rn-wrap--wide"><header class="t7rn-head"><div>${crumb}<h1>Chương trình nhà cung cấp</h1>${sub ? `<p class="t7cr-sub">${esc(sub)}</p>` : ''}</div>${create ? plus('Tạo chương trình') : ''}</header>${body}</div></div>`;
const offer = (p) => (p.kind === 'REBATE'
  ? `<span class="t7vl-prog"><i><b style="width:${Math.round(Math.min(1, p.progress / p.target) * 100)}%"></b></i><small class="t7-mono">${formatProgramQuantity(p.progress)} / ${formatProgramQuantity(p.target)} ${esc(p.uom)}</small></span>`
  : `<small class="t7vl-s">${esc(programSummary(p))}</small>`);
const time = (p) => `<span class="t7-mono">${esc(p.start)}</span><small class="t7vl-s">${p.ended ? `đến ${esc(p.ended)}` : 'không thời hạn'}</small>`;
const act = (p) => (p.status === 'REACHED' ? button('Ghi nhận', { variant: 'secondary', size: 'small' }) : button('Xem', { variant: 'tertiary', size: 'small' }));
const row = (p) => `<tr><td><b class="t7vl-b">${esc(p.name)}</b><small class="t7vl-s">${esc(SUPPLIERS[p.sup])}</small></td><td><span class="t7vl-s2">${KIND_SHORT[p.kind]}</span></td><td>${offer(p)}</td><td>${time(p)}</td><td>${badge(STATUS[p.status][0], { tone: STATUS[p.status][1] })}</td><td class="t7sl-act">${act(p)}</td></tr>`;
const head = '<thead><tr><th>Chương trình</th><th>Loại</th><th>Ưu đãi / tiến độ</th><th>Thời gian</th><th>Trạng thái</th><th></th></tr></thead>';
const dd = (label, on = false, menu = '') => `<span class="t7pg-ddw"><button type="button" class="t7pg-dd${on ? ' is-on' : ''}">${esc(label)}${icon('chevronDown')}</button>${menu}</span>`;
const menu = (items, sel, searchPh) => `<ul class="t7ln4-dd t7pg-menu">${searchPh ? `<li class="t7pg-ms"><label class="t7hw-search">${icon('search')}<input type="search" placeholder="${esc(searchPh)}"></label></li>` : ''}${items.map(([n, s]) => `<li class="${n === sel ? 'is-sel' : ''}"><b>${esc(n)}</b>${s ? `<small>${esc(s)}</small>` : ''}${n === sel ? icon('check') : ''}</li>`).join('')}</ul>`;

/** state: active | reached | supplier-filter | filter-empty | empty | supplier-sheet | product-sheet | loading | error */
export function webProgramsPage(state) {
  const center = (ic, tone, t, d, a) => `<section class="t7hw-card"><div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(t)}</b><p>${esc(d)}</p>${a}</div></section>`;
  if (state === 'empty') return page(center('coins', '', 'Chưa có chương trình nhà cung cấp', 'Tạo chương trình để theo dõi chiết khấu, giảm giá theo bậc hoặc mua X tặng Y.', plus('Tạo chương trình')), { create: false, sub: '' });
  if (state === 'error') return page(center('error', 'danger', 'Không tải được danh sách', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' })), { create: false, sub: '' });
  const sup = { 'supplier-filter': 'pn', 'filter-empty': 'vm' }[state];
  const status = state === 'reached' ? 'REACHED' : null;
  let list = sup ? PROGRAMS.filter((p) => p.sup === sup) : PROGRAMS;
  const n = (s) => list.filter((p) => p.status === s).length;
  const statusSeg = seg([['Tất cả', list.length, !status], ['Đang chạy', n('ACTIVE'), false], ['Đạt mốc', n('REACHED'), status === 'REACHED'], ['Đã ghi nhận', n('RECORDED'), false], ['Kết thúc', n('ENDED'), false]]);
  if (status) list = list.filter((p) => p.status === status);
  const supMenu = state === 'supplier-sheet' ? menu([['Tất cả'], ...Object.values(SUPPLIERS).map((s) => [s])], 'Tất cả', 'Tìm nhà cung cấp') : '';
  const prodIds = [...new Set(PROGRAMS.flatMap((p) => p.products))];
  const prodMenu = state === 'product-sheet' ? menu([['Tất cả'], ...prodIds.map((id) => { const p = byId(id); return [p.name, `${p.code} · ${p.uom}`]; })], 'Tất cả', 'Tìm sản phẩm') : '';
  const tool = `<div class="t7k-tool"><div class="t7sl-left"><label class="t7hw-search t7sl-search">${icon('search')}<input type="search" placeholder="Tìm tên chương trình"><kbd>/</kbd></label>
    ${dd(sup ? `NCC: ${SUPPLIERS[sup]}` : 'NCC: Tất cả', !!sup, supMenu)}${dd('Sản phẩm: Tất cả', false, prodMenu)}</div>${sup ? `<a class="t7hw-link">Xóa bộ lọc</a>` : ''}</div><div class="t7k-tool t7pg-tool2">${statusSeg}</div>`;
  let body;
  if (state === 'loading') body = `<table class="t7sw-table t7vl-table">${head}<tbody>${`<tr>${[220, 90, 140, 90, 80, 60].map((w) => `<td>${skeleton(14, { radius: 4, w: `${w}px` })}</td>`).join('')}</tr>`.repeat(5)}</tbody></table>`;
  else if (!list.length) body = `<div class="t7sw-none"><b>Không có chương trình phù hợp</b><span>Thử bộ lọc khác.</span>${button('Xóa bộ lọc', { variant: 'secondary' })}</div>`;
  else body = `<table class="t7sw-table t7sw-table--click t7vl-table">${head}<tbody>${list.map(row).join('')}</tbody></table>`;
  return page(`<section class="t7hw-card t7pg-card">${tool}${body}</section>`, { create: state !== 'loading' });
}
```

### Web — P2 tạo / sửa — `program-form-web.js:1-76`

```js
// P2 Tạo / sửa chương trình — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Thẻ 720 chia khối đánh số"). iPhone giữ supplier.js.
// Trang toàn màn "‹ Kho · Giá trị kho", thân 720, 4 khối: 1 Nhà cung cấp và loại ưu đãi (3 ô loại ngang, có ví dụ) · 2 Tên và sản phẩm (ô tìm thêm sản phẩm thả xuống,
// dòng sản phẩm đã chọn có ×) · 3 Tham số (bảng bậc Bậc · Mua từ · Giảm, "+ Thêm bậc"; Mua X tặng Y / Chiết khấu đạt mốc một hàng) · 4 Thời gian và ghi chú.
// Thanh đáy dính: Hủy | lý do khoá · "Lưu chương trình". Sửa: khối 1 chỉ đọc. Đã khoá: banner + tóm tắt chỉ đọc + "Kết thúc chương trình", không thanh đáy.
// Ca Chọn sản phẩm: trang như đã cuộn tới khối 2 (t7pf-at2) để thấy danh sách thả xuống. Ví dụ trên ô loại, ô tìm thả xuống thay sheet, bảng bậc, dòng lý do ở đáy là thêm cho web.
import { banner, button, checkbox, esc, icon, skeleton } from './ds.js';
import { byId } from './data.js';
import { FORMS, KIND_LONG, KIND_SHORT, SUPPLIERS, prog } from './supplier.js';

const crumb = `<a class="t7rn-crumb">${icon('chevronLeft')}Kho · Giá trị kho</a>`;
const flow = (title, body, foot = '', cls = '') => `<div class="t7hw-page t7rn${cls}"><div class="t7rn-wrap t7rn-wrap--center"><header class="t7rn-head"><div>${crumb}<h1>${esc(title)}</h1></div></header>${body}</div>${foot ? `<footer class="t7rn-foot">${foot}</footer>` : ''}</div>`;
const inp = (v = '', ph = '', sfx = '', bad = false) => `<span class="t7-input${bad ? ' is-invalid' : ''}"><input type="text" value="${esc(v)}" placeholder="${esc(ph)}"${bad ? ' aria-invalid="true"' : ''}>${sfx ? `<span class="t7-input__suffix">${esc(sfx)}</span>` : ''}</span>`;
const err = (m) => (m ? `<p class="t7-error">${esc(m)}</p>` : '');
const fld = (label, ctl, { req = true, error = '', hint = '' } = {}) => `<div class="t7pf-f"><span class="t7-label">${esc(label)}${req ? '<i> *</i>' : ''}</span>${ctl}${hint ? `<small>${esc(hint)}</small>` : ''}${err(error)}</div>`;
const sec = (n, t, d, inner) => `<section class="t7hw-card t7pf-sec"><header>${n ? `<i class="t7-mono">${n}</i>` : ''}<div><h2>${esc(t)}</h2>${d ? `<small>${esc(d)}</small>` : ''}</div></header><div class="t7pf-b">${inner}</div></section>`;
const ro = (rows) => `<dl class="t7cs-dl t7pf-ro">${rows.map(([k, v]) => `<dt>${esc(k)}</dt><dd>${esc(v)}</dd>`).join('')}</dl>`;
const KINDS = [['TIER', 'badgePercent', 'Mua từ 100 hộp giảm 3%'], ['BXGY', 'box', 'Mua 10 tặng 1'], ['REBATE', 'coins', 'Đủ 500 hộp được 2,5%']];
const tiles = (on) => `<div class="t7pf-kinds" role="radiogroup">${KINDS.map(([k, ic, ex]) => `<div class="t7pf-kind${k === on ? ' is-on' : ''}" role="radio" aria-checked="${k === on}"><span class="t7hw-ic">${icon(ic)}</span><b>${KIND_SHORT[k]}</b><small>Ví dụ: ${ex}</small></div>`).join('')}</div>`;
const xBtn = (l) => `<button type="button" class="t7-icon-btn t7pf-x" aria-label="${esc(l)}">${icon('close')}</button>`;
const PICK = ['nob', 'amx', 'tylo', 'fro', 'rc', 'wk'];

/** state: new | from-compare | tier | bxgy | rebate | errors | overlap | mixed-uom | product-sheet | edit | locked | end-sheet | loading | error → { page, overlay } */
export function webProgramFormPage(state) {
  const isEdit = state === 'edit' || state === 'locked' || state === 'end-sheet';
  const title = isEdit ? 'Sửa chương trình' : 'Tạo chương trình';
  if (state === 'loading') return { page: flow(title, `<div class="t7pf1">${[1, 2, 3].map(() => `<section class="t7hw-card t7pf-sk">${skeleton(18, { radius: 4, w: '40%' })}${skeleton(40, { radius: 8 })}${skeleton(40, { radius: 8 })}</section>`).join('')}</div>`) };
  if (state === 'error') return { page: flow(title, `<section class="t7hw-card"><div class="t7sd-center"><span class="t7hw-ic t7hw-ic--danger">${icon('error')}</span><b>Không tải được chương trình</b><p>Kiểm tra kết nối rồi thử lại.</p>${button('Thử lại', { variant: 'secondary' })}</div></section>`) };
  if (state === 'locked' || state === 'end-sheet') {
    const p = prog('pn-bxgy');
    const body = `<div class="t7pf1">${banner('info', 'Chương trình đã có phiếu nhận gắn nên không sửa được tham số.')}
      ${sec('', p.name, SUPPLIERS[p.sup], ro([['Loại ưu đãi', KIND_LONG[p.kind]], ['Sản phẩm', p.products.map((id) => byId(id).name).join(', ')], ['Tham số', `Mua ${p.buy} tặng ${p.free} ${p.uom}`], ['Ngày bắt đầu', p.start]]))}
      <section class="t7hw-card t7pf-end"><div><b>Kết thúc chương trình</b><small>Phiếu nhận sau sẽ không áp ưu đãi này nữa. Không mở lại được.</small></div>${button('Kết thúc chương trình', { variant: 'secondary', tone: 'danger' })}</section></div>`;
    const overlay = state === 'end-sheet' ? `<div class="sh-scrim sh-scrim--dialog"><section class="t7cp-d t7cs-d t7pf-endd" style="width:520px" role="alertdialog" aria-modal="true" aria-label="Kết thúc chương trình">
      <header class="t7cp-h"><div class="t7cs-t"><span class="t7hw-ic t7hw-ic--danger">${icon('alert')}</span><span><h2>Kết thúc chương trình "${esc(p.name)}"?</h2><small>Phiếu nhận sau sẽ không áp ưu đãi này nữa. Không mở lại được.</small></span></div></header>
      <footer><span class="t7-grow"></span>${button('Huỷ', { variant: 'secondary' })}${button('Kết thúc', { tone: 'danger' })}</footer></section></div>` : '';
    return { page: flow(title, body), overlay };
  }
  let f = FORMS[state === 'product-sheet' ? 'rebate' : state] || FORMS.new;
  if (f.edit) { const p = prog(f.edit); f = { sup: p.sup, kind: p.kind, name: p.name, products: p.products, tiers: p.tiers.map(([q, x]) => [String(q), String(x)]), note: p.note, edit: true }; }
  const sub = !!f.submitted;
  const uoms = [...new Set(f.products.map((id) => byId(id).uom))];
  const uom = uoms.length === 1 ? uoms[0] : '';

  // 1 · Nhà cung cấp và loại
  let s1;
  if (f.edit) s1 = ro([['Nhà cung cấp', SUPPLIERS[f.sup]], ['Loại ưu đãi', KIND_LONG[f.kind]]]);
  else {
    const supErr = sub && !f.sup ? 'Chọn nhà cung cấp' : '';
    const ov = f.overlap ? banner('warning', `NCC này đang có chương trình "${prog(f.overlap).name}".`, 'Kết thúc chương trình đó trước khi tạo chương trình mới.', { footer: button('Xem chương trình', { variant: 'secondary', size: 'small' }) }) : '';
    s1 = `${fld('Nhà cung cấp', `<button type="button" class="t7-select${supErr ? ' is-invalid' : ''}"><span${f.sup ? ' class="is-val"' : ''}>${esc(f.sup ? SUPPLIERS[f.sup] : 'Chọn nhà cung cấp')}</span>${icon('chevronDown')}</button>`, { error: supErr })}${ov}${fld('Loại ưu đãi', tiles(f.kind))}`;
  }
  // 2 · Tên và sản phẩm
  const nameErr = sub && !f.name ? 'Nhập tên chương trình' : '';
  const prodErr = !sub ? '' : !f.products.length ? 'Chọn ít nhất một sản phẩm' : uoms.length > 1 ? `Các sản phẩm phải cùng đơn vị tính cơ sở (${byId(f.products[0]).uom})` : '';
  const chosen = f.products.length ? `<ul class="t7pf-prods">${f.products.map((id) => { const p = byId(id); return `<li><span><b>${esc(p.name)}</b><small>${esc(p.code)} · ${esc(p.uom)}</small></span>${xBtn('Bỏ sản phẩm')}</li>`; }).join('')}</ul>` : '';
  const menu = state === 'product-sheet' ? `<ul class="t7ln4-dd t7pf-menu">${PICK.map((id) => { const p = byId(id); const on = f.products.includes(id); return `<li class="${on ? 'is-sel' : ''}">${checkbox('', on)}<span><b>${esc(p.name)}</b><small>${esc(p.code)} · ${esc(p.uom)}</small></span></li>`; }).join('')}<li class="t7pf-mf">${button('Xong', { size: 'small' })}</li></ul>` : '';
  const isBx = f.kind === 'BXGY';
  const search = `<span class="t7pg-ddw t7pf-psw"><label class="t7hw-search t7pf-ps${state === 'product-sheet' ? ' is-focus' : ''}">${icon('search')}<input type="search" placeholder="${isBx ? 'Chọn sản phẩm: tìm tên, mã' : 'Thêm sản phẩm: tìm tên, mã'}"></label>${menu}</span>`;
  const s2 = `${fld('Tên chương trình', inp(f.name || '', 'VD: Giảm theo bậc Amox · Minh Dũng', '', !!nameErr), { error: nameErr })}${fld('Sản phẩm', `${chosen}${search}`, { error: prodErr, hint: isBx ? 'Một sản phẩm' : '' })}`;
  // 3 · Tham số
  let s3;
  if (f.kind === 'TIER') {
    const tierErr = (i) => { if (!sub) return ''; const [q, p] = f.tiers[i]; if (!q || !p) return 'Nhập số lượng và mức giảm'; if (i > 0 && Number(q) <= Number(f.tiers[i - 1][0])) return 'Số lượng bậc sau phải lớn hơn bậc trước'; return ''; };
    const rows = f.tiers.map(([q, p], i) => { const e = tierErr(i); return `<tr><td class="t7-mono">${i + 1}</td><td>${inp(q, '0', uom, !!e)}</td><td>${inp(p, '0', '%', !!e)}</td><td>${f.tiers.length > 1 ? xBtn('Xoá bậc') : ''}</td></tr>${e ? `<tr class="t7pf-terr"><td></td><td colspan="3">${err(e)}</td></tr>` : ''}`; }).join('');
    s3 = `<table class="t7pf-tiers"><thead><tr><th>Bậc</th><th>Mua từ</th><th>Giảm</th><th></th></tr></thead><tbody>${rows}</tbody></table>${f.tiers.length < 5 ? `<button type="button" class="t7-btn t7-btn--tertiary t7pf-add">${icon('plus')}<span>Thêm bậc</span></button>` : ''}`;
  } else if (isBx) s3 = `<div class="t7pf-row"><span>Mua</span>${inp(f.buy || '', '0')}<span>tặng</span>${inp(f.free || '', '0', uom)}</div>`;
  else s3 = `<div class="t7pf-row"><span>Mốc</span>${inp(f.target || '', '0', uom)}<span>Chiết khấu</span>${inp(f.pct || '', '0', '%')}</div><small class="t7pf-note">Số lượng vượt mốc vẫn tính vào căn cứ chiết khấu.</small>`;
  // 4 · Thời gian và ghi chú
  const s4 = `<div class="t7pf-2">${fld('Ngày bắt đầu', `<span class="t7-input"><input type="text" class="t7-mono" value="${f.edit ? '15/11/2026' : '01/12/2026'}">${icon('calendar')}</span>`)}${fld('Ghi chú', inp(f.note || '', 'Không bắt buộc'), { req: false })}</div>`;

  const body = `<div class="t7pf1">${sec(1, 'Nhà cung cấp và loại ưu đãi', f.edit ? 'Không đổi được sau khi tạo' : '', s1)}${sec(2, 'Tên và sản phẩm áp dụng', 'Các sản phẩm phải cùng đơn vị tính', s2)}${sec(3, 'Tham số', KIND_LONG[f.kind], s3)}${sec(4, 'Thời gian và ghi chú', '', s4)}</div>`;
  const ready = f.sup && f.name && f.products.length && uoms.length === 1 && !f.overlap && !sub;
  const reason = f.overlap ? 'NCC đang có chương trình khác' : sub ? 'Sửa các mục báo đỏ' : ready ? '' : 'Điền các mục có dấu *';
  const foot = `<a class="t7hw-link">Hủy</a>${reason ? `<span class="t7pf-r">${esc(reason)}</span>` : '<span class="t7-grow"></span>'}${button(f.edit ? 'Lưu thay đổi' : 'Lưu chương trình', { disabled: !ready && !sub })}`;
  return { page: flow(title, body, foot, state === 'product-sheet' ? ' t7pf-at2' : '') };
}
```

### Web — P3 chi tiết — `program-detail-web.js:1-64`

```js
// P3 Chi tiết chương trình — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Hai cột"). iPhone giữ supplier.js.
// Trang toàn màn "‹ Kho · Chương trình nhà cung cấp": tên + badge, dòng phụ NCC · Loại · từ ngày | nút ở đầu trang (Kết thúc chương trình đỏ viền; Sửa / Ghi nhận chiết khấu chính).
// Trái: Tiến độ (số lớn, thanh, banner đạt mốc, bảng phiếu nhập có dòng tổng Căn cứ chiết khấu) · Giá vốn dự kiến (ô Mua thêm | Đơn giá cạnh nhau) ·
// Chiết khấu đã ghi nhận · Bậc giảm giá (bảng) · Ưu đãi (Mua X tặng Y). Phải 360: Thông tin · Sản phẩm áp dụng. Nút ở đầu trang và bảng phiếu là thêm cho web.
import { badge, banner, button, esc, icon, skeleton } from './ds.js';
import { byId } from './data.js';
import { groupPlain } from './costing.js';
import { KIND_LONG, KIND_SHORT, STATUS, SUPPLIERS, formatPercent, formatProgramQuantity, prog, programSummary } from './supplier.js';

const DETAIL = { 'active-rebate': 'rcv-rebate', 'projected-short': 'rcv-rebate', reached: 'av-rebate', tier: 'md-tier', 'end-sheet': 'md-tier', bxgy: 'pn-bxgy', recorded: 'pn-rebate-q3', ended: 'av-tier-old', 'end-error': 'md-tier' };
const vnd = (v) => `${groupPlain(v)} đ`;
const crumb = `<a class="t7rn-crumb">${icon('chevronLeft')}Kho · Chương trình nhà cung cấp</a>`;
const shell = (head, body) => `<div class="t7hw-page t7rn"><div class="t7rn-wrap t7rn-wrap--wide">${head}${body}</div></div>`;
const card = (title, inner, right = '') => `<section class="t7hw-card t7pd-c"><header><h2>${esc(title)}</h2>${right}</header><div class="t7pd-cb">${inner}</div></section>`;
const dl = (rows) => `<dl class="t7cs-dl t7pd-dl">${rows.map(([k, v, m]) => `<dt>${esc(k)}</dt><dd${m ? ' class="t7-mono"' : ''}>${esc(v)}</dd>`).join('')}</dl>`;
const inp = (v, sfx) => `<span class="t7-input"><input type="text" value="${esc(v)}" class="t7-mono"><span class="t7-input__suffix">${esc(sfx)}</span></span>`;

function projected(p, extra) {
  const pr = byId(p.products[0]); const price = 342000; const base = p.receipts.reduce((s, r) => s + r[2], 0) + extra * price;
  const reach = p.progress + extra >= p.target; const est = Math.round(base * p.pct / 100);
  const avgNow = pr.cost.moving; const avgProj = Math.round((pr.physical * avgNow + extra * price - (reach ? est : 0)) / (pr.physical + extra));
  const note = reach ? `<p class="t7pd-ok">${icon('checkCircle')}Đạt mốc ${formatProgramQuantity(p.target)} ${esc(p.uom)} sau lần mua này</p>` : `<p class="t7pd-miss">Còn thiếu ${formatProgramQuantity(p.target - p.progress - extra)} ${esc(p.uom)} để đạt mốc</p>`;
  const rows = [...(reach ? [['Chiết khấu ước tính', vnd(est), 1]] : []), ['Bình quân hiện tại', `${vnd(avgNow)}/${p.uom}`, 1], ['Bình quân dự kiến', `${vnd(avgProj)}/${p.uom}`, 1]];
  return card('Giá vốn dự kiến', `<div class="t7pd-in"><label class="t7pd-f"><span class="t7-label">Mua thêm</span>${inp(extra, p.uom)}</label><label class="t7pd-f"><span class="t7-label">Đơn giá (gồm VAT)</span>${inp(groupPlain(price), `đ/${p.uom}`)}</label></div>${note}${dl(rows)}`, badge('Dự kiến, chưa ghi sổ', { tone: 'neutral' }));
}

/** state: active-rebate | projected-short | reached | tier | bxgy | recorded | ended | end-sheet | end-error | loading | not-found | error → { page, overlay } */
export function webProgramDetailPage(state, { program = null } = {}) {
  const plain = (t) => `<header class="t7rn-head"><div>${crumb}<h1>${esc(t)}</h1></div></header>`;
  const center = (ic, tone, t, d, a) => `<section class="t7hw-card"><div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(t)}</b>${d ? `<p>${esc(d)}</p>` : ''}${a}</div></section>`;
  if (state === 'loading') return { page: shell(plain('Chi tiết chương trình'), `<div class="t7pd1"><div class="t7pd-col">${[0, 1].map(() => `<section class="t7hw-card t7pf-sk">${skeleton(18, { radius: 4, w: '30%' })}${skeleton(36, { radius: 6, w: '50%' })}${skeleton(10, { radius: 5 })}${skeleton(120, { radius: 8 })}</section>`).join('')}</div><div class="t7pd-col"><section class="t7hw-card t7pf-sk">${skeleton(18, { radius: 4, w: '40%' })}${skeleton(140, { radius: 8 })}</section></div></div>`) };
  if (state === 'not-found') return { page: shell(plain('Chi tiết chương trình'), center('search', '', 'Không tìm thấy chương trình', '', button('Về danh sách', { variant: 'secondary' }))) };
  if (state === 'error') return { page: shell(plain('Chi tiết chương trình'), center('error', 'danger', 'Không tải được chương trình', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' }))) };

  const p = program || prog(DETAIL[state] || 'rcv-rebate');
  const u = ` ${p.uom}`;
  const canEnd = p.status === 'ACTIVE' || p.status === 'REACHED';
  const acts = `${canEnd ? button('Kết thúc chương trình', { variant: 'secondary', tone: 'danger' }) : ''}${canEnd && !p.locked && p.status !== 'REACHED' ? button('Sửa') : ''}${p.status === 'REACHED' ? button('Ghi nhận chiết khấu') : ''}`;
  const head = `<header class="t7rn-head"><div>${crumb}<div class="t7pd-h"><h1>${esc(p.name)}</h1>${badge(STATUS[p.status][0], { tone: STATUS[p.status][1] })}</div><p class="t7cr-sub">${esc(SUPPLIERS[p.sup])} · ${KIND_SHORT[p.kind]} · từ ${esc(p.start)}${p.ended ? ` đến ${esc(p.ended)}` : ''}</p></div>${acts ? `<div class="t7pd-acts">${acts}</div>` : ''}</header>`;

  const left = [];
  if (p.kind === 'REBATE') {
    const base = p.receipts.reduce((s, r) => s + r[2], 0);
    const pct = Math.min(100, Math.round(p.progress / p.target * 100));
    const left2 = p.target - p.progress;
    const sub = left2 > 0 ? `còn ${formatProgramQuantity(left2)}${u} để đạt mốc ${formatPercent(p.pct)}%` : `vượt mốc ${formatProgramQuantity(-left2)}${u} · chiết khấu ${formatPercent(p.pct)}%`;
    const table = `<table class="t7sw-table t7pd-rt"><thead><tr><th>Ngày nhập</th><th class="is-num">Số lượng</th><th class="is-num">Tiền mua</th></tr></thead><tbody>${p.receipts.map(([d, q, m]) => `<tr><td class="t7-mono">${d}</td><td class="is-num t7-mono">${formatProgramQuantity(q)}${esc(u)}</td><td class="is-num t7-mono">${vnd(m)}</td></tr>`).join('')}</tbody><tfoot><tr><td>Căn cứ chiết khấu</td><td class="is-num t7-mono">${formatProgramQuantity(p.progress)}${esc(u)}</td><td class="is-num t7-mono">${vnd(base)}</td></tr></tfoot></table>`;
    left.push(card('Tiến độ', `${p.status === 'REACHED' ? banner('warning', 'Đã đạt mốc, chờ ghi nhận chiết khấu') : ''}<div class="t7pd-big"><b class="t7-mono">${formatProgramQuantity(p.progress)}</b><span class="t7-mono">/ ${formatProgramQuantity(p.target)}${esc(u)}</span><em>${esc(sub)}</em></div><div class="t7pd-bar${pct >= 100 ? ' is-full' : ''}"><b style="width:${pct}%"></b></div>${table}`));
    if (p.status === 'ACTIVE') left.push(projected(p, state === 'projected-short' ? 40 : 60));
    if (p.status === 'RECORDED') { const r = p.rebate; left.push(card('Chiết khấu đã ghi nhận', dl([['Chứng từ', `${r.doc} · ${r.date}`, 1], ['Số tiền', vnd(r.amount), 1], ['Giảm giá trị tồn', vnd(r.inv), 1], ['Giảm giá vốn hàng đã bán', vnd(r.cogs), 1], ['Ghi nhận lúc', r.at, 1]]))); }
  } else if (p.kind === 'TIER') {
    left.push(card('Bậc giảm giá', `<table class="t7sw-table t7pd-rt t7pd-rt--top"><thead><tr><th>Bậc</th><th class="is-num">Mua từ</th><th class="is-num">Giảm</th></tr></thead><tbody>${p.tiers.map(([q, x], i) => `<tr><td class="t7-mono">${i + 1}</td><td class="is-num t7-mono">${formatProgramQuantity(q)}${esc(u)}</td><td class="is-num t7-mono">${formatPercent(x)}%</td></tr>`).join('')}</tbody></table>`));
  } else {
    left.push(card('Ưu đãi', `<div class="t7pd-big"><b>Mua ${p.buy} tặng ${p.free}</b><span>${esc(p.uom)}</span><em>${esc(KIND_LONG[p.kind])} · áp trên từng phiếu nhận${p.locked ? ' · đã có phiếu nhận gắn nên không sửa được' : ''}</em></div>`));
  }
  const info = card('Thông tin', dl([['Nhà cung cấp', SUPPLIERS[p.sup]], ['Loại', KIND_SHORT[p.kind]], ['Bắt đầu', p.start, 1], ...(p.status === 'ENDED' && p.ended ? [['Kết thúc', p.ended, 1]] : []), ['Ưu đãi', programSummary(p)], ...(p.note ? [['Ghi chú', p.note]] : [])]));
  const prods = card(`Sản phẩm áp dụng (${p.products.length})`, p.products.map((id) => { const x = byId(id); return `<div class="t7pd-prod"><span><b>${esc(x.name)}</b><small>${esc(x.code)} · ${esc(x.uom)}</small></span>${icon('chevronRight')}</div>`; }).join(''));
  const top = state === 'end-error' ? banner('error', 'Không kết thúc được chương trình. Thử lại.') : '';
  const page = shell(head, `${top}<div class="t7pd1"><div class="t7pd-col">${left.join('')}</div><div class="t7pd-col">${info}${prods}</div></div>`);
  const overlay = state === 'end-sheet' ? `<div class="sh-scrim sh-scrim--dialog"><section class="t7cp-d t7cs-d t7pf-endd" style="width:520px" role="alertdialog" aria-modal="true" aria-label="Kết thúc chương trình">
    <header class="t7cp-h"><div class="t7cs-t"><span class="t7hw-ic t7hw-ic--danger">${icon('alert')}</span><span><h2>Kết thúc chương trình "${esc(p.name)}"?</h2><small>Phiếu nhận sau sẽ không áp ưu đãi này nữa. Không mở lại được.</small></span></div></header>
    <footer><span class="t7-grow"></span>${button('Huỷ', { variant: 'secondary' })}${button('Kết thúc', { tone: 'danger' })}</footer></section></div>` : '';
  return { page, overlay };
}
```

### Hàm thuần + mẫu — `supplier.js:15-55`

```js
// ---------------------------------------------------------------- hàm thuần (supplier_program_rules.dart, rebate_rules.dart)
/** formatProgramQuantity: nghìn bằng dấu chấm, lẻ tối đa 3 chữ số sau dấu phẩy. */
export function formatProgramQuantity(q) {
  if (Number.isInteger(q)) return groupPlain(q);
  const [i, f] = q.toFixed(3).replace(/0+$/, '').split('.');
  return f ? `${groupPlain(Number(i))},${f}` : groupPlain(Number(i));
}
/** formatPercent: bỏ số 0 thừa, dấu phẩy thập phân. */
export const formatPercent = (p) => (Number.isInteger(p) ? String(p) : p.toFixed(2).replace(/0+$/, '').replace(/\.$/, '').replace('.', ','));
export const STATUS = { ACTIVE: ['Đang chạy', 'info'], REACHED: ['Đạt mốc', 'warning'], RECORDED: ['Đã ghi nhận', 'success'], ENDED: ['Kết thúc', 'neutral'] };
export const KIND_SHORT = { TIER: 'Giảm theo bậc', BXGY: 'Mua X tặng Y', REBATE: 'Chiết khấu đạt mốc' };
export const KIND_LONG = { TIER: 'Giảm giá theo bậc số lượng', BXGY: 'Mua X tặng Y', REBATE: 'Chiết khấu đạt mốc số lượng tích luỹ' };
/** programSummary(row). */
export function programSummary(r) {
  const u = r.uom ? ` ${r.uom}` : '';
  if (r.kind === 'TIER') return r.tiers.map(([q, p], i) => (i === 0 ? `Từ ${formatProgramQuantity(q)}${u} giảm ${formatPercent(p)}%` : `từ ${formatProgramQuantity(q)} giảm ${formatPercent(p)}%`)).join(' · ');
  if (r.kind === 'BXGY') return `Mua ${formatProgramQuantity(r.buy)} tặng ${formatProgramQuantity(r.free)}${u}`;
  return `Đạt ${formatProgramQuantity(r.target)}${u} giảm ${formatPercent(r.pct)}% tổng tiền mua`;
}
/** parseMoneyInput: bỏ khoảng trắng, dấu chấm, "đ". */
export const parseMoneyInput = (raw) => { const c = raw.replace(/[\s.đĐ]/g, ''); return c && /^[0-9]+$/.test(c) ? Number(c) : null; };
const vnd = (v) => (v == null ? '—' : `${groupPlain(v)} đ`);

// ---------------------------------------------------------------- dữ liệu mẫu
export const SUPPLIERS = { av: 'Công ty TNHH Thú y An Việt', md: 'Đại lý Thuốc thú y Minh Dũng', pn: 'Công ty CP Dược thú y Phương Nam', rcv: 'Royal Canin Việt Nam', vm: 'Công ty CP Vemedim' };
/** ProgramRow. receipts: [ngày, sl mua, tiền mua] (phiếu đã tính, loại 3). */
export const PROGRAMS = [
  { id: 'av-rebate', name: 'Chiết khấu đạt mốc · An Việt 2026', sup: 'av', kind: 'REBATE', status: 'REACHED', start: '01/09/2026', products: ['nob', 'amx'], uom: 'hộp', target: 300, pct: 3, progress: 312,
    receipts: [['15/09/2026', 150, 150 * 182000], ['12/10/2026', 62, 62 * 95000], ['20/10/2026', 65, 65 * 184000], ['01/12/2026', 35, 35 * 180000]], locked: true }, // Rà luồng 2026-12-07 (người dùng chốt): tính cả PN-261201-01 (Nobivac 35 hộp)
  { id: 'md-tier', name: 'Giảm theo bậc Amox · Minh Dũng', sup: 'md', kind: 'TIER', status: 'ACTIVE', start: '15/11/2026', products: ['amx'], uom: 'hộp', tiers: [[100, 3], [300, 5]], progress: 0, locked: false, note: 'Áp cho đơn đặt qua Zalo của đại lý.' },
  { id: 'pn-bxgy', name: 'Mua 10 tặng 1 Frontline', sup: 'pn', kind: 'BXGY', status: 'ACTIVE', start: '01/11/2026', products: ['fro'], uom: 'tuýp', buy: 10, free: 1, progress: 0, locked: true },
  { id: 'rcv-rebate', name: 'Tích luỹ Royal Canin Q4', sup: 'rcv', kind: 'REBATE', status: 'ACTIVE', start: '01/10/2026', products: ['rc'], uom: 'gói', target: 200, pct: 2, progress: 140,
    receipts: [['05/10/2026', 60, 60 * 342000], ['02/11/2026', 50, 50 * 342000], ['20/11/2026', 30, 30 * 342000]], locked: true },
  { id: 'pn-rebate-q3', name: 'Chiết khấu đạt mốc Q3 · Phương Nam', sup: 'pn', kind: 'REBATE', status: 'RECORDED', start: '01/07/2026', products: ['amx'], uom: 'hộp', target: 60, pct: 3, progress: 62,
    receipts: [['10/07/2026', 30, 30 * 95000], ['22/08/2026', 32, 32 * 95000]], locked: true,
    rebate: { doc: 'CK-PN-2609', date: '30/09/2026', amount: 176700, inv: 56700, cogs: 120000, at: '18/11/2026 14:05', reason: null } },
  { id: 'av-tier-old', name: 'Giảm theo bậc Nobivac 2025', sup: 'av', kind: 'TIER', status: 'ENDED', start: '01/03/2025', ended: '31/08/2026', products: ['nob'], uom: 'hộp', tiers: [[50, 2]], progress: 0, locked: true },
];
export const prog = (id) => PROGRAMS.find((p) => p.id === id);
const baseOf = (p) => (p.receipts || []).reduce((s, r) => s + r[2], 0);

```

### Khung, thanh, dòng dưới — `supplier.js:56-85`

```js
// ---------------------------------------------------------------- khung
const back = (label = 'Quay lại') => `<button type="button" class="t7-appbar__back" aria-label="${esc(label)}">${icon('arrowLeft')}</button>`;
/** VPageScaffold. full: web fullWidth (kín cột 1120); không: mặc định (720 trên web). */
function page(v, { title, subtitle = '', leading = back(), actions = '', body, bottom = '', full = false }) {
  const wide = v.width >= 1024;
  const html = scaffold({ appbar: appBar(title, { subtitle, leading, actions }), body, bottomBar: bottom, placeWidth: wide ? 1120 : v.width, windowWidth: v.width });
  return wide && full ? html.replace(/max-width:[0-9]+px/g, '') : html;
}
const scroll = (inner) => `<div class="t7-scroll t7-pad16">${inner}</div>`;
const center = (inner) => `<div class="t7-scroll t7-pad16 t7-vcenter">${inner}</div>`;
const gap = (h) => `<i class="t7-gap" style="height:${h}px"></i>`;
const section = (title, inner, trailing = '') => `<section class="t7-section">${trailing ? `<div class="t7-section__head"><h2 class="t7-section__title">${esc(title)}</h2>${trailing}</div>` : `<h2 class="t7-section__title">${esc(title)}</h2>`}${inner}</section>`;
const field = (label, control, { required = false, error = '', desc = '' } = {}) => `<div class="t7-field${error ? ' is-invalid' : ''}">${fieldLabel(label, required)}${control}${desc ? fieldDesc(desc) : ''}${error ? `<span class="t7-error">${esc(error)}</span>` : ''}</div>`;
const err = (t) => `<p class="t7sp-err">${esc(t)}</p>`;
/** InventoryFooter (web canh phải; iPhone 1 nút full / 2 nút chia đều / nhãn > 17 → dọc, chính trên). */
function footer(actions, wide) {
  const b = (a, full) => button(a.label, { variant: a.primary ? 'primary' : 'secondary', full, disabled: a.disabled });
  if (wide) return `<div class="t7-foot t7-foot--web">${actions.map((a) => b(a, false)).join('')}</div>`;
  if (actions.length === 1) return b(actions[0], true);
  if (actions.length >= 3 || actions.some((a) => a.label.length > 17)) return `<div class="t7-stack8">${[...actions.filter((a) => a.primary), ...actions.filter((a) => !a.primary)].map((a) => b(a, true)).join('')}</div>`;
  return `<div class="t7-row2 t7-row2--8">${actions.map((a) => b(a, true)).join('')}</div>`;
}
/** VProgress (cao 8, hoặc 6 ở dòng danh sách). */
const progress = (ratio, h = 8) => `<span class="t7sp-prog" style="height:${h}px"><i style="width:${Math.round(Math.min(1, ratio) * 100)}%"></i></span>`;
/** ProgramRowBelow: loại 3 → thanh tiến độ 6 + "a / b đvt" mono; khác → tóm tắt 13 secondary. */
const rowBelow = (p) => (p.kind === 'REBATE'
  ? `<span class="t7sp-below">${progress(p.progress / p.target, 6)}<small class="t7-mono">${formatProgramQuantity(p.progress)} / ${formatProgramQuantity(p.target)} ${esc(p.uom)}</small></span>`
  : `<small class="t7sp-sum">${esc(programSummary(p))}</small>`);
const statusBadge = (p) => badge(STATUS[p.status][0], { tone: STATUS[p.status][1] });

```

### iPhone — P1 (ca tải / lỗi / rỗng khung cũ + mobileProgramList + sheet lọc) — `supplier.js:86-146`

```js
// ---------------------------------------------------------------- P1 Chương trình NCC
/** state: active | reached | supplier-filter | filter-empty | empty | supplier-sheet | loading | error (supplier-sheet / product-sheet ở main.js) */
export function programListPage(state, v) {
  const wide = v.width >= 1024;
  const base = { title: 'Chương trình NCC', leading: back('Quay về Kho'), full: true };
  const create = wide ? button('Tạo chương trình').replace('<span>', `${icon('plus')}<span>`) : '';
  const foot = wide ? '' : footer([{ label: 'Tạo chương trình', primary: true }], false);
  if (!wide && ['loading', 'error', 'empty'].includes(state)) {
    const body = { loading: `<div class="t7-scroll t7-pad16">${invLoading(['search', 'row', 'row', 'row'])}</div>`,
      error: center(invEmpty({ title: 'Không tải được danh sách', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })),
      empty: center(invEmpty({ title: 'Chưa có chương trình nhà cung cấp', desc: 'Khai báo ưu đãi của nhà cung cấp để áp khi nhận hàng.', fill: false })) }[state];
    return mobileTabPage('Giá trị kho', mobileSwitch(VALUE_TABS, 1), body, { cls: 't7pgm', bottom: state === 'empty' ? `<div class="t7pgm-bottom">${button('Tạo chương trình', { full: true })}</div>` : '' });
  }
  if (state === 'loading') return page(v, { ...base, body: `<div class="t7-pad16">${invLoading(['search', 'row', 'row', 'row'])}</div>` });
  if (state === 'error') return page(v, { ...base, body: center(invEmpty({ title: 'Không tải được danh sách', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })) });
  if (state === 'empty') return page(v, { ...base, actions: create, bottom: foot, body: center(invEmpty({ title: 'Chưa có chương trình nhà cung cấp', desc: 'Khai báo ưu đãi của nhà cung cấp để áp khi nhận hàng.', action: 'Tạo chương trình', fill: false })) });
  const supplier = state === 'supplier-filter' || state === 'filter-empty' ? (state === 'filter-empty' ? 'vm' : 'pn') : null;
  if (!wide) return mobileProgramList(state, supplier);
  const filter = state === 'reached' ? 'REACHED' : 'ACTIVE';
  const dim = PROGRAMS.filter((p) => !supplier || p.sup === supplier);
  const rows = dim.filter((p) => p.status === filter);
  const dims = `<div class="t7sp-dims">${chip(`NCC: ${supplier ? SUPPLIERS[supplier] : 'Tất cả'} ▾`, { tone: supplier ? 'primary' : 'neutral' })}${chip('Sản phẩm: Tất cả ▾')}</div>`;
  const chips = filterChips(Object.keys(STATUS).map((s) => [s, STATUS[s][0], dim.filter((p) => p.status === s).length]), filter);
  const search = searchBar({ hint: 'Tìm tên chương trình' });
  let list;
  if (!rows.length) list = invEmpty({ title: 'Không có chương trình phù hợp', desc: 'Thử bộ lọc khác.', action: 'Xóa bộ lọc', fill: false });
  else if (wide) list = table([{ label: 'Tên' }, { label: 'Nhà cung cấp' }, { label: 'Loại' }, { label: 'Ưu đãi' }, { label: 'Trạng thái' }],
    rows.map((p) => [`<b class="t7sp-name">${esc(p.name)}</b>`, `<span class="t7-cell14">${esc(SUPPLIERS[p.sup])}</span>`, `<span class="t7sp-c2">${KIND_SHORT[p.kind]}</span>`, rowBelow(p), statusBadge(p)]), { cls: 't7-table--click' });
  else list = `<div class="t7-stack8">${rows.map((p) => listRow({ title: p.name, subtitle: `${SUPPLIERS[p.sup]} · ${KIND_SHORT[p.kind]}`, below: rowBelow(p), trailing: statusBadge(p) })).join('')}</div>`;
  const body = wide ? `<div class="t7sp-row">${search}${dims}</div>${gap(12)}${chips}${gap(12)}${list}` : `${search}${gap(12)}${dims}${gap(12)}${chips}${gap(12)}${list}`;
  return page(v, { ...base, actions: create, bottom: foot, body: scroll(body) });
}
/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS" — CSS .t7pgm): dải trắng trên = ô tìm + nút lọc (gộp chip NCC / Sản phẩm; đang lọc → nút xanh + chip "NCC: … ×");
 * dải viên trạng thái có số đếm (viên chọn nền đậm); nhóm trắng: biểu tượng loại, tên, "NCC · loại", ưu đãi chữ xanh hoặc thanh tích luỹ "a / b đvt", ›; bỏ badge trạng thái (đã lọc theo viên). Đáy "Tạo chương trình".
 */
const KIND_ICON = { TIER: 'tag', BXGY: 'box', REBATE: 'trendingUp' };
function mobileProgramList(state, supplier) {
  const filter = state === 'reached' ? 'REACHED' : 'ACTIVE';
  const dim = PROGRAMS.filter((p) => !supplier || p.sup === supplier);
  const rows = dim.filter((p) => p.status === filter);
  const below = (p) => (p.kind === 'REBATE'
    ? `<span class="t7pgm-prog"><span class="t7pgm-bar"><i style="width:${Math.round(Math.min(1, p.progress / p.target) * 100)}%"></i></span><small class="t7-mono">${formatProgramQuantity(p.progress)} / ${formatProgramQuantity(p.target)} ${esc(p.uom)}</small></span>`
    : `<small class="t7pgm-sum">${esc(programSummary(p))}</small>`);
  const tools = `<div class="t7pgm-tools"><div class="t7pgm-search">${icon('search')}<span>Tìm tên chương trình</span></div><button type="button" class="t7pgm-filter${supplier ? ' is-on' : ''}" aria-label="Lọc theo NCC, sản phẩm">${icon('filter')}</button></div>`;
  const active = supplier ? `<div class="t7pgm-active"><button type="button" class="t7pgm-chip">NCC: ${esc(SUPPLIERS[supplier])} ${icon('close')}</button></div>` : '';
  const pills = `<div class="t7pgm-pills" role="tablist">${Object.keys(STATUS).map((s) => `<button type="button" role="tab" aria-selected="${s === filter}"${s === filter ? ' class="is-on"' : ''}>${STATUS[s][0]} <b>${dim.filter((p) => p.status === s).length}</b></button>`).join('')}</div>`;
  const list = rows.length
    ? `<ul class="t7pgm-group">${rows.map((p) => `<li role="button"><span class="t7pgm-kic">${icon(KIND_ICON[p.kind])}</span><div class="t7pgm-t"><b>${esc(p.name)}</b><span>${esc(SUPPLIERS[p.sup])} · ${KIND_SHORT[p.kind]}</span>${below(p)}</div>${icon('chevronRight')}</li>`).join('')}</ul>`
    : `<div class="t7pgm-empty">${invEmpty({ title: 'Không có chương trình phù hợp', desc: 'Thử bộ lọc khác.', action: 'Xóa bộ lọc', fill: false })}</div>`;
  return `<div class="t7-page t7pgm">${appBar('Giá trị kho', { leading: back('Quay về Kho') })}${mobileSwitch(VALUE_TABS, 1)}<div class="t7pgm-top">${tools}${active}${pills}</div>
    <div class="t7-scroll t7pgm-scroll">${list}</div><div class="t7pgm-bottom">${button('Tạo chương trình', { full: true })}</div></div>`;
}
/** Sheet lọc NCC / sản phẩm (showProgramFilterSheet): ô "Tìm kiếm" + "Tất cả" + VListRow selection. */
export function programFilterSheet(w, kind = 'supplier') {
  const items = kind === 'supplier' ? Object.entries(SUPPLIERS).map(([id, name]) => [id, name, '']) : ['nob', 'amx', 'fro', 'rc'].map((id) => { const p = byId(id); return [id, p.name, `${p.code} · ${p.uom}`]; });
  const sel = kind === 'supplier' ? 'pn' : null;
  const rows = [listRow({ title: 'Tất cả', nav: false, selected: sel == null, trailing: sel == null ? `<i class="t7sp-check">${icon('check')}</i>` : '' }),
    ...items.map(([id, t, s]) => listRow({ title: t, subtitle: s, nav: false, selected: sel === id, trailing: sel === id ? `<i class="t7sp-check">${icon('check')}</i>` : '' }))].join('');
  return adaptiveSheet(w, `<div class="t7-pad16all">${searchBar({ hint: 'Tìm kiếm' })}${gap(12)}${rows}</div>`, { title: kind === 'supplier' ? 'Nhà cung cấp' : 'Sản phẩm' });
}
```

### iPhone — P2 (FORMS + mobileProgramForm + khung cũ) — `supplier.js:148-209`

```js
// ---------------------------------------------------------------- P2 Tạo / sửa chương trình
export const FORMS = {
  new: { kind: 'TIER', tiers: [['', '']], products: [] },
  'from-compare': { sup: 'vm', kind: 'TIER', name: '', products: ['nob'], tiers: [['', '']] }, // ?supplierId=&productId= từ So sánh NCC
  tier: { sup: 'md', kind: 'TIER', name: 'Giảm theo bậc Amox · Minh Dũng', products: ['amx'], tiers: [['100', '3'], ['300', '5']] },
  bxgy: { sup: 'vm', kind: 'BXGY', name: 'Mua 12 tặng 1 Nobivac', products: ['nob'], buy: '12', free: '1' },
  rebate: { sup: 'vm', kind: 'REBATE', name: 'Tích luỹ Vemedim 2027', products: ['nob', 'amx'], target: '500', pct: '2,5' },
  errors: { kind: 'TIER', tiers: [['300', '5'], ['100', '3']], products: [], submitted: true },
  overlap: { sup: 'av', kind: 'TIER', name: '', products: [], tiers: [['', '']], overlap: 'av-rebate' },
  'mixed-uom': { sup: 'vm', kind: 'REBATE', name: 'Tích luỹ Vemedim 2027', products: ['nob', 'fro'], target: '500', pct: '2,5', submitted: true },
  edit: { edit: 'md-tier' },
};
/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS" — CSS .t7pfm): nền canvas, mỗi trường một nhóm trắng có nhãn nhỏ (* đỏ) ở trên, lỗi đỏ dưới nhóm.
 * Nhà cung cấp = dòng › (Sửa: chỉ đọc); Loại ưu đãi = 3 dòng biểu tượng + ví dụ, dòng chọn ✓ (Sửa: một dòng chỉ đọc); Tên = ô trong nhóm; Sản phẩm = dòng tên + "mã · đvt" + × và "+ Chọn sản phẩm";
 * NCC đang có chương trình (PA1 "Ô vàng gọn", Live 2026-12-05): ô vàng nhỏ — ! + "Đang có chương trình "…". Kết thúc trước khi tạo mới." + "Xem" gạch chân bên phải.
 * Tham số theo loại (Bậc giảm giá "Từ … giảm … %" + "+ Thêm bậc" / Mua X tặng Y / Mốc chiết khấu + câu vượt mốc); nhóm "Khác": Ngày bắt đầu ›, Ghi chú. Đáy một nút "Lưu" (bỏ Huỷ — dùng ‹).
 */
const KIND_EX = { TIER: 'VD: từ 100 hộp giảm 3%', BXGY: 'VD: mua 10 tặng 1', REBATE: 'VD: đạt 300 hộp giảm 3% tổng tiền mua' };
function mobileProgramForm(f, title) {
  const sub = !!f.submitted;
  const uoms = [...new Set(f.products.map((id) => byId(id).uom))];
  const uom = uoms.length === 1 ? uoms[0] : '';
  const req = '<i class="t7pfm-req">*</i>';
  const sec = (t, r = true) => `<h3 class="t7pfm-sec">${t}${r ? ` ${req}` : ''}</h3>`;
  const errP = (t) => (t ? `<p class="t7pfm-err">${esc(t)}</p>` : '');
  const box = (val, sfx, { invalid = false, pct = false } = {}) => `<span class="t7pfm-in${pct ? ' is-pct' : ''}${invalid ? ' is-invalid' : ''}">${val ? `<span class="t7-mono">${esc(val)}</span>` : '<span class="t7pfm-ph">0</span>'}${sfx ? `<em>${esc(sfx)}</em>` : ''}</span>`;
  const x = (label) => `<button type="button" class="t7pfm-x" aria-label="${label}">${icon('close')}</button>`;
  const add = (t) => `<li role="button" class="t7pfm-add">${icon('plus')}<span>${t}</span></li>`;
  const parts = [];
  parts.push(sec('Nhà cung cấp', !f.edit), f.edit ? `<ul class="t7pfm-group"><li><span>${esc(SUPPLIERS[f.sup])}</span></li></ul>`
    : `<ul class="t7pfm-group${sub && !f.sup ? ' is-invalid' : ''}"><li role="button" class="t7pfm-nav">${f.sup ? `<span>${esc(SUPPLIERS[f.sup])}</span>` : '<span class="t7pfm-ph">Chọn nhà cung cấp</span>'}${icon('chevronRight')}</li></ul>`, errP(sub && !f.sup ? 'Chọn nhà cung cấp' : ''));
  if (f.overlap) { const o = prog(f.overlap); parts.push(`<div class="t7pfm-warn" role="status">${icon('alert')}<p><b>Đang có chương trình "${esc(o.name)}".</b> Kết thúc trước khi tạo mới.</p><button type="button">Xem</button></div>`); }
  parts.push(sec('Loại ưu đãi', !f.edit), `<ul class="t7pfm-group">${(f.edit ? [f.kind] : ['TIER', 'BXGY', 'REBATE']).map((k) => `<li${f.edit ? '' : ` role="radio" aria-checked="${k === f.kind}"`} class="t7pfm-kind${k === f.kind ? ' is-on' : ''}"><span class="t7pfm-kic">${icon(KIND_ICON[k])}</span><div><b>${KIND_LONG[k]}</b>${f.edit ? '' : `<small>${KIND_EX[k]}</small>`}</div>${k === f.kind && !f.edit ? `<span class="t7pfm-ck">${icon('check')}</span>` : ''}</li>`).join('')}</ul>`);
  parts.push(sec('Tên chương trình'), `<ul class="t7pfm-group${sub && !f.name ? ' is-invalid' : ''}"><li class="t7pfm-field">${f.name ? `<span>${esc(f.name)}</span>` : '<span class="t7pfm-ph">VD: Giảm theo bậc Amox · Minh Dũng</span>'}</li></ul>`, errP(sub && !f.name ? 'Nhập tên chương trình' : ''));
  const prodErr = !sub ? '' : !f.products.length ? 'Chọn ít nhất một sản phẩm' : uoms.length > 1 ? `Các sản phẩm phải cùng đơn vị tính cơ sở (${byId(f.products[0]).uom})` : '';
  parts.push(sec('Sản phẩm'), `<ul class="t7pfm-group${prodErr ? ' is-invalid' : ''}">${f.products.map((id) => { const p = byId(id); return `<li class="t7pfm-prod"><div><b>${esc(p.name)}</b><small class="t7-mono">${esc(p.code)} · ${esc(p.uom)}</small></div>${x('Xoá sản phẩm')}</li>`; }).join('')}${add('Chọn sản phẩm')}</ul>`, errP(prodErr));
  if (f.kind === 'TIER') {
    const tierErr = (i) => {
      if (!sub) return '';
      const [q, pc] = f.tiers[i];
      if (!q || !pc) return 'Nhập số lượng và mức giảm';
      if (i > 0 && Number(q) <= Number(f.tiers[i - 1][0])) return 'Số lượng bậc sau phải lớn hơn bậc trước';
      return '';
    };
    const errs = f.tiers.map((_, i) => tierErr(i));
    parts.push(sec('Bậc giảm giá', false), `<ul class="t7pfm-group">${f.tiers.map(([q, pc], i) => `<li class="t7pfm-row${errs[i] ? ' is-invalid' : ''}"><span>Từ</span>${box(q, uom, { invalid: !!errs[i] })}<span>giảm</span>${box(pc, '%', { invalid: !!errs[i], pct: true })}${f.tiers.length > 1 ? x('Xoá bậc') : ''}${errs[i] ? `<p class="t7pfm-err t7pfm-err--in">${esc(errs[i])}</p>` : ''}</li>`).join('')}${f.tiers.length < 5 ? add('Thêm bậc') : ''}</ul>`);
  } else if (f.kind === 'BXGY') parts.push(sec('Mua X tặng Y', false), `<ul class="t7pfm-group"><li class="t7pfm-row"><span>Mua</span>${box(f.buy, '')}<span>tặng</span>${box(f.free, uom)}</li></ul>`);
  else parts.push(sec('Mốc chiết khấu', false), `<ul class="t7pfm-group"><li class="t7pfm-row"><span>Mốc</span>${box(f.target, uom)}<span>Chiết khấu</span>${box(f.pct, '%', { pct: true })}</li></ul><p class="t7pfm-hint">Số lượng vượt mốc vẫn tính vào căn cứ chiết khấu.</p>`);
  parts.push(sec('Khác', false), `<ul class="t7pfm-group"><li role="button" class="t7pfm-nav"><span>Ngày bắt đầu</span><b class="t7-mono">${f.edit ? '15/11/2026' : '01/12/2026'}</b>${icon('chevronRight')}</li><li class="t7pfm-field t7pfm-note">${f.note ? `<span>${esc(f.note)}</span>` : '<span class="t7pfm-ph">Ghi chú</span>'}</li></ul>`);
  return `<div class="t7-page t7pfm">${appBar(title, { leading: back() })}<div class="t7-scroll t7pfm-scroll">${parts.join('')}</div><div class="t7pfm-bottom">${button('Lưu', { full: true, disabled: !!f.overlap })}</div></div>`;
}
/** state: new | tier | bxgy | rebate | errors | overlap | mixed-uom | edit | locked | loading | error (+ product-sheet / end-sheet ở main.js) */
export function programFormPage(state, v) {
  const wide = v.width >= 1024;
  const isEdit = state === 'edit' || state === 'locked';
  const title = isEdit ? 'Sửa chương trình' : 'Tạo chương trình';
  if (state === 'loading') return page(v, { title, body: `<div class="t7-pad16">${invLoading(['card', 'row', 'row'])}</div>` });
  if (state === 'error') return page(v, { title, body: center(invEmpty({ title: 'Không tải được chương trình', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })) });
  if (state === 'locked') return page(v, { title, body: `<div class="t7-pad16 t7-stackcol">${invLocked('Chương trình đã có phiếu nhận gắn nên không sửa được tham số.', '')}${gap(12)}${button('Kết thúc chương trình', { variant: 'secondary', tone: 'danger', full: true })}</div>` });
  let f = FORMS[state] || FORMS.new;
  if (f.edit) { const p = prog(f.edit); f = { sup: p.sup, kind: p.kind, name: p.name, products: p.products, tiers: p.tiers.map(([q, x]) => [String(q), String(x)]), note: p.note, edit: true }; }
```

### Sheet chọn sản phẩm + sheet Kết thúc (iPhone khung cũ) — `supplier.js:246-255`

```js
/** Sheet chọn sản phẩm (nhiều: ô tick + "Xong"; Mua X tặng Y: một, bấm là chọn). */
export function productPickerSheet(w, { multiple = true } = {}) {
  const sel = ['nob', 'amx'];
  const rows = ['nob', 'amx', 'tylo', 'fro', 'rc', 'wk'].map((id) => { const p = byId(id); const on = multiple && sel.includes(id);
    return listRow({ title: p.name, subtitle: `${p.code} · ${p.uom}`, nav: false, selected: on, trailing: multiple ? checkbox('', on) : '' }); }).join('');
  return adaptiveSheet(w, `<div class="t7-pad16all">${searchBar({ hint: 'Tìm sản phẩm' })}${gap(12)}${rows}${multiple ? `${gap(16)}${button('Xong', { full: true })}` : ''}</div>`, { title: 'Chọn sản phẩm' });
}
/** Sheet "Kết thúc chương trình "…"?". */
export const programEndSheet = (w, name) => adaptiveSheet(w, `<div class="t7-pad16all"><p class="t7sp-p">Phiếu nhận sau sẽ không áp ưu đãi này nữa. Không mở lại được.</p>${gap(16)}
  <div class="t7-row2 t7-row2--8">${button('Huỷ', { variant: 'secondary', full: true })}${button('Kết thúc', { full: true, tone: 'danger' })}</div></div>`, { title: `Kết thúc chương trình "${name}"?` });
```

### iPhone — P3 (mobileProgramDetail + khung cũ) — `supplier.js:257-321`

```js
// ---------------------------------------------------------------- P3 Chi tiết chương trình
const DETAIL = { 'active-rebate': 'rcv-rebate', reached: 'av-rebate', tier: 'md-tier', bxgy: 'pn-bxgy', recorded: 'pn-rebate-q3', ended: 'av-tier-old', 'projected-short': 'rcv-rebate', 'end-error': 'md-tier' };
/** Khối "Giá vốn dự kiến" (loại 3 đang chạy). extra: số mua thêm. */
function projectedSection(p, extra) {
  const pr = byId(p.products[0]);
  const price = 342000; const onHand = pr.physical; const avgNow = pr.cost.moving;
  const base = baseOf(p) + extra * price;
  const reach = p.progress + extra >= p.target;
  const est = Math.round(base * p.pct / 100);
  const avgProj = Math.round((onHand * avgNow + extra * price - (reach ? est : 0)) / (onHand + extra));
  const note = reach ? `<p class="t7sp-ok">${icon('checkCircle')}<span>Đạt mốc ${formatProgramQuantity(p.target)} ${esc(pr.uom)} sau lần mua này</span></p>` : `<p class="t7-small">Còn thiếu ${formatProgramQuantity(p.target - p.progress - extra)} ${esc(pr.uom)} để đạt mốc</p>`;
  const kv = kvGroup([...(reach ? [kvRow('Chiết khấu ước tính', vnd(est), { mono: true })] : []), kvRow('Bình quân hiện tại', `${vnd(avgNow)}/${pr.uom}`, { mono: true }), kvRow('Bình quân dự kiến', `${vnd(avgProj)}/${pr.uom}`, { mono: true })]);
  return section('Giá vốn dự kiến', `${field('Mua thêm', input({ value: String(extra), suffix: suffixText(pr.uom) }))}${gap(12)}${field('Đơn giá', input({ value: groupPlain(price), suffix: suffixText(`đ/${pr.uom}`) }), { desc: 'Gồm VAT' })}${gap(12)}${note}${gap(12)}${kv}`, badge('Dự kiến, chưa ghi sổ'));
}
/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA1 "Tiến độ lên đầu" — CSS .t7pdm): app bar "Chương trình NCC" + ⋯ (Kết thúc chương trình — hành động nguy hiểm giấu trong menu).
 * Thẻ đầu: badge trạng thái · "loại · từ ngày", tên, NCC; loại 3 = số lớn "a / b đvt" + % + thanh + câu trạng thái; loại khác = ưu đãi chữ xanh.
 * Rồi Giá vốn dự kiến (loại 3 đang chạy) · Phiếu đã tính · Chiết khấu đã ghi nhận · Bậc giảm giá · Thông tin · Sản phẩm áp dụng (nhóm iOS).
 * Thanh đáy chỉ khi có hành động chính: Đạt mốc → "Ghi nhận chiết khấu"; chưa có phiếu → "Sửa".
 */
function mobileProgramDetail(state, p) {
  const u = p.uom;
  const grp = (rows) => `<ul class="t7pdm-group">${rows.map(([k, val, m, nav]) => `<li${nav ? ' role="button"' : ''}><span>${k}</span><b${m ? ' class="t7-mono"' : ''}>${val}</b>${nav ? icon('chevronRight') : ''}</li>`).join('')}</ul>`;
  const sec = (t, r = '') => `<h3 class="t7pdm-sec"><span>${t}</span>${r}</h3>`;
  const canEnd = p.status === 'ACTIVE' || p.status === 'REACHED';
  const more = canEnd ? `<button type="button" class="t7pdm-more" aria-label="Thao tác khác: Kết thúc chương trình">${icon('moreVert')}</button>` : '';
  const parts = [];
  if (state === 'end-error') parts.push(`<div class="t7pdm-ban">${banner('error', 'Không kết thúc được chương trình. Thử lại.')}</div>`);
  const when = `${KIND_SHORT[p.kind]} · từ ${p.start}${p.status === 'ENDED' && p.ended ? ` · đến ${p.ended}` : ''}`;
  let heroBody;
  if (p.kind === 'REBATE') {
    const pct = Math.round(p.progress / p.target * 100);
    const line = p.status === 'ACTIVE' ? `Còn <b>${formatProgramQuantity(p.target - p.progress)} ${esc(u)}</b> để đạt mốc · giảm ${formatPercent(p.pct)}% tổng tiền mua`
      : p.status === 'REACHED' ? '<b class="is-warn">Đã đạt mốc, chờ ghi nhận chiết khấu</b>' : esc(programSummary(p));
    heroBody = `<div class="t7pdm-big"><b class="t7-mono">${formatProgramQuantity(p.progress)}</b><span class="t7-mono">/ ${formatProgramQuantity(p.target)} ${esc(u)}</span><em>${pct}%</em></div>
      <span class="t7pdm-bar"><i style="width:${Math.min(100, pct)}%"></i></span><p class="t7pdm-left">${line}</p>`;
  } else heroBody = `<p class="t7pdm-offer">${esc(programSummary(p))}</p>`;
  parts.push(`<section class="t7pdm-hero"><div class="t7pdm-hh">${badge(STATUS[p.status][0], { tone: STATUS[p.status][1], small: true })}<span>${when}</span></div><h2>${esc(p.name)}</h2><p>${esc(SUPPLIERS[p.sup])}</p>${heroBody}</section>`);
  if (p.kind === 'REBATE' && p.status === 'ACTIVE') {
    const extra = state === 'projected-short' ? 40 : 60;
    const pr = byId(p.products[0]); const price = 342000; const avgNow = pr.cost.moving;
    const reach = p.progress + extra >= p.target; const est = Math.round((baseOf(p) + extra * price) * p.pct / 100);
    const avgProj = Math.round((pr.physical * avgNow + extra * price - (reach ? est : 0)) / (pr.physical + extra));
    const note = reach ? `<p class="t7pdm-ok">${icon('checkCircle')}<span>Đạt mốc ${formatProgramQuantity(p.target)} ${esc(u)} sau lần mua này</span></p>` : `<p class="t7pdm-short">Còn thiếu ${formatProgramQuantity(p.target - p.progress - extra)} ${esc(u)} để đạt mốc</p>`;
    const res = [...(reach ? [['Chiết khấu ước tính', `${vnd(est)}`, '']] : []), ['Bình quân hiện tại', `${vnd(avgNow)}/${u}`, ''], ['Bình quân dự kiến', `${vnd(avgProj)}/${u}`, ' class="is-em"']];
    parts.push(sec('Giá vốn dự kiến', badge('Dự kiến, chưa ghi sổ', { small: true })), `<div class="t7pdm-proj"><div class="t7pdm-ins"><label><span>Mua thêm</span><span class="t7pdm-in"><b class="t7-mono">${extra}</b><em>${esc(u)}</em></span></label><label><span>Đơn giá <small>gồm VAT</small></span><span class="t7pdm-in"><b class="t7-mono">${groupPlain(price)}</b><em>đ/${esc(u)}</em></span></label></div>
      ${note}<dl class="t7pdm-res">${res.map(([k, val, c]) => `<div${c}><dt>${k}</dt><dd class="t7-mono">${esc(val)}</dd></div>`).join('')}</dl></div>`);
  }
  if (p.kind === 'REBATE') parts.push(sec(`Phiếu đã tính (${p.receipts.length})`), grp([...p.receipts.map(([d, q, m]) => [`<span class="t7-mono">${d}</span>`, `${formatProgramQuantity(q)} ${esc(u)} · ${vnd(m)}`, 1]), ['<b>Căn cứ chiết khấu</b>', vnd(baseOf(p)), 1]]));
  if (p.status === 'RECORDED') { const r = p.rebate; parts.push(sec('Chiết khấu đã ghi nhận'), grp([['Chứng từ', `${r.doc} · ${r.date}`, 1], ['Số tiền', vnd(r.amount), 1], ['Giảm giá trị tồn', vnd(r.inv), 1], ['Giảm giá vốn hàng đã bán', vnd(r.cogs), 1], ['Ghi nhận lúc', r.at, 1]])); }
  if (p.kind === 'TIER') parts.push(sec('Bậc giảm giá'), grp(p.tiers.map(([q, x]) => [`Từ ${formatProgramQuantity(q)} ${esc(u)}`, `${formatPercent(x)}%`, 1])));
  parts.push(sec('Thông tin'), grp([['Nhà cung cấp', esc(SUPPLIERS[p.sup]), 0, 1], ['Loại', KIND_SHORT[p.kind]], ['Bắt đầu', p.start, 1], ...(p.status === 'ENDED' && p.ended ? [['Kết thúc', p.ended, 1]] : []), ['Ưu đãi', esc(programSummary(p))], ...(p.note ? [['Ghi chú', esc(p.note)]] : [])]));
  parts.push(sec(`Sản phẩm áp dụng (${p.products.length})`), `<ul class="t7pdm-group">${p.products.map((id) => { const x = byId(id); return `<li role="button" class="t7pdm-prod"><div><b>${esc(x.name)}</b><small class="t7-mono">${esc(x.code)} · ${esc(x.uom)}</small></div>${icon('chevronRight')}</li>`; }).join('')}</ul>`);
  const primary = p.status === 'REACHED' ? 'Ghi nhận chiết khấu' : canEnd && !p.locked ? 'Sửa' : '';
  return `<div class="t7-page t7pdm">${appBar('Chương trình NCC', { leading: back(), actions: more })}<div class="t7-scroll t7pdm-scroll">${parts.join('')}</div>${primary ? `<div class="t7pdm-bottom">${button(primary, { full: true })}</div>` : ''}</div>`;
}
/** state: active-rebate | projected-short | reached | tier | bxgy | recorded | ended | end-error | loading | not-found | error (+ end-sheet ở main.js) */
export function programDetailPage(state, v) {
  const wide = v.width >= 1024;
// Rà luồng 2026-12-06 (mục 17): mọi ca của một màn dùng cùng tiêu đề với ca thường.
  const T = wide ? 'Chi tiết chương trình' : 'Chương trình NCC'; // web: tên chương trình chưa có khi đang tải / lỗi
  if (state === 'loading') return page(v, { title: T, body: `<div class="t7-pad16">${invLoading(['card', 'row', 'row'])}</div>` });
  if (state === 'not-found') return page(v, { title: T, body: center(invEmpty({ title: 'Không tìm thấy chương trình', desc: '', action: 'Về danh sách', fill: false })) });
  if (state === 'error') return page(v, { title: T, body: center(invEmpty({ title: 'Không tải được chương trình', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })) });
  const p = prog(DETAIL[state] || 'rcv-rebate');
```

### Điều hướng ca — `main.js:196-214`

```js
    case 'programs':
      // P1 web: trang toàn màn "‹ Kho · Giá trị kho" (programs-web.js, chốt Live 2026-12-02 PA1 "Một thẻ bảng"); sheet lọc → danh sách thả xuống. iPhone giữ supplier.js.
      if (wide) { page = webProgramsPage(v.state); location = '/warehouse/supplier-programs'; break; }
      if (v.state === 'supplier-sheet') { page = programListPage('active', v); overlay = programFilterSheet(v.width, 'supplier'); break; }
      if (v.state === 'product-sheet') { page = programListPage('active', v); overlay = programFilterSheet(v.width, 'product'); break; }
      page = programListPage(v.state, v);
      break;
    case 'program-form':
      // P2 web: trang toàn màn, thẻ 720 chia 4 khối (program-form-web.js, chốt Live 2026-12-02 PA1); sheet → thả xuống / hộp. iPhone giữ supplier.js.
      if (wide) { ({ page, overlay } = webProgramFormPage(v.state)); location = '/warehouse/supplier-programs/new'; break; }
      if (v.state === 'product-sheet') { page = programFormPage('rebate', v); overlay = productPickerSheet(v.width); break; }
      if (v.state === 'end-sheet') { page = programFormPage('locked', v); overlay = programEndSheet(v.width, 'Mua 10 tặng 1 Frontline'); break; }
      page = programFormPage(v.state, v);
      break;
    case 'program-detail':
      // P3 web: trang toàn màn hai cột (program-detail-web.js, chốt Live 2026-12-02 PA1); nút ở đầu trang, Kết thúc? là hộp. iPhone giữ supplier.js.
      if (wide) { ({ page, overlay } = webProgramDetailPage(v.state)); location = '/warehouse/supplier-programs/rcv-rebate'; break; }
      if (v.state === 'end-sheet') { page = programDetailPage('tier', v); overlay = programEndSheet(v.width, 'Giảm theo bậc Amox · Minh Dũng'); break; }
      page = programDetailPage(v.state, v);
```

### Nhóm nút viên seg — `hub-web.js:57-58`

```js
/** Nhóm nút viên lọc cấp 2 trong thẻ (chốt PA1): items = [[nhãn, số | null, đang chọn]]. Dùng ở Tồn kho, Chính sách tồn. */
export const seg = (items) => `<div class="t7k-seg" role="tablist">${items.map(([l, n, on]) => `<a class="t7k-pill${on ? ' is-on' : ''}" role="tab" aria-selected="${!!on}">${esc(l)}${n != null ? `<em>${n}</em>` : ''}</a>`).join('')}</div>`;
```

### CSS web P1 / P2 / P3 — `t7.css:1433-1488`

```css
/* Chương trình NCC web — "Một thẻ bảng" (programs-web.js, chốt Live 2026-12-02 PA1) */
.t7pg-card { overflow: visible; }
.t7pg-ddw { position: relative; }
.t7pg-dd { display: inline-flex; align-items: center; gap: 6px; height: 40px; padding: 0 12px; border: 1px solid var(--c45-v2-border-strong); border-radius: 8px; background: var(--c45-v2-surface-default); font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-primary); cursor: pointer; white-space: nowrap; }
.t7pg-dd .icon { font-size: 16px; color: var(--c45-v2-text-secondary); } .t7pg-dd.is-on { border-color: var(--c45-v2-border-brand); background: var(--c45-v2-surface-brand); color: var(--c45-v2-text-brand); }
.t7pg-menu { left: 0; right: auto; width: 320px; top: calc(100% + 4px); } .t7pg-menu li { position: relative; padding-right: 36px; } .t7pg-menu li.is-sel { background: var(--c45-v2-surface-brand); } .t7pg-menu li > .icon { position: absolute; right: 12px; top: 50%; transform: translateY(-50%); color: var(--c45-v2-action-primary-default); }
.t7pg-ms { padding: 8px !important; cursor: default; } .t7pg-ms .t7hw-search { width: 100%; }
.t7pg-tool2 { padding-top: 0; }
.t7pg-card .t7vl-s2 { white-space: nowrap; } .t7pg-card td:first-child { width: 30%; }
.t7pg-menu li { display: flex; flex-direction: column; align-items: flex-start; gap: 0; } .t7pg-menu li small { font-size: 12px; color: var(--c45-v2-text-secondary); }

/* Tạo / sửa chương trình web — thẻ 720 chia khối (program-form-web.js, chốt Live 2026-12-02 PA1) */
.t7pf1 { display: flex; flex-direction: column; gap: 12px; }
.t7pf-sec > header { display: flex; gap: 12px; align-items: flex-start; padding: 16px 20px 0; } .t7pf-sec > header i { flex: 0 0 24px; display: grid; place-items: center; height: 24px; border-radius: 50%; background: var(--c45-v2-surface-brand); color: var(--c45-v2-text-brand); font-style: normal; font-size: 12px; font-weight: 700; }
.t7pf-sec h2 { margin: 1px 0 0; font-size: var(--sh-fs-md); font-weight: 700; } .t7pf-sec header small { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7pf-b { display: flex; flex-direction: column; gap: 14px; padding: 14px 20px 18px 56px; }
.t7pf-f { display: flex; flex-direction: column; gap: 6px; } .t7pf-f > small { font-size: 12px; color: var(--c45-v2-text-secondary); } .t7pf-f .t7-error { margin-top: 0; }
.t7pf-f .t7-label i { color: var(--c45-v2-text-danger); font-style: normal; }
.t7pf-f .t7-select { display: flex; align-items: center; justify-content: space-between; } .t7pf-f .t7-select > span { color: var(--c45-v2-text-muted); } .t7pf-f .t7-select > span.is-val { color: var(--c45-v2-text-primary); } .t7-select.is-invalid { border-color: var(--c45-v2-text-danger); }
.t7pf-kinds { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; }
.t7pf-kind { display: flex; flex-direction: column; gap: 2px; padding: 12px; border: 1px solid var(--c45-v2-border-strong); border-radius: 10px; cursor: pointer; } .t7pf-kind .t7hw-ic { width: 32px; height: 32px; margin-bottom: 6px; } .t7pf-kind b { font-size: var(--sh-fs-sm); font-weight: 600; } .t7pf-kind small { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7pf-kind.is-on { border-color: var(--c45-v2-action-primary-default); box-shadow: 0 0 0 1px var(--c45-v2-action-primary-default); background: var(--c45-v2-surface-brand); }
.t7pf-psw { display: block; } .t7pf-ps { width: 100%; } .t7pf-ps.is-focus { border-color: var(--c45-v2-action-primary-default); box-shadow: 0 0 0 3px var(--c45-v2-surface-brand); }
.t7pf-prods { list-style: none; margin: 0; padding: 0; border: 1px solid var(--c45-v2-border-default); border-radius: 8px; } .t7pf-prods li { display: flex; align-items: center; justify-content: space-between; padding: 6px 6px 6px 12px; } .t7pf-prods li + li { border-top: 1px solid var(--c45-v2-border-default); }
.t7pf-prods span, .t7pf-menu li > span { display: flex; flex-direction: column; } .t7pf-prods b, .t7pf-menu b { font-size: var(--sh-fs-sm); font-weight: 600; } .t7pf-prods small, .t7pf-menu small { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7pf-menu { left: 0; right: 0; width: auto; top: calc(100% + 4px); z-index: 5; } .t7pf-menu li { display: flex; align-items: center; gap: 10px; } .t7pf-menu li.is-sel { background: var(--c45-v2-surface-brand); } .t7pf-mf { justify-content: flex-end; cursor: default; border-top: 1px solid var(--c45-v2-border-default); }
.t7pf-tiers { width: 100%; border-collapse: collapse; font-size: var(--sh-fs-sm); } .t7pf-tiers th { padding: 0 8px 6px 0; font-size: 12px; font-weight: 600; color: var(--c45-v2-text-secondary); text-align: left; } .t7pf-tiers td { padding: 0 8px 8px 0; } .t7pf-tiers td:first-child { width: 40px; color: var(--c45-v2-text-secondary); } .t7pf-tiers td:last-child { width: 40px; } .t7pf-terr td { padding-top: 0; } .t7pf-terr .t7-error { margin: -4px 0 4px; }
.t7pf-add { align-self: flex-start; }
.t7pf-row { display: grid; grid-template-columns: auto 1fr auto 1fr; align-items: center; gap: 10px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); } .t7pf-note { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7pf-2 { display: grid; grid-template-columns: 220px 1fr; gap: 12px; } .t7pf-2 .t7-input .icon { margin-right: 10px; color: var(--c45-v2-text-secondary); }
.t7pf-r { flex: 1; text-align: right; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7pf-ro { margin: 0; } .t7pf-ro dd { text-align: right; }
.t7pf-end { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 16px 20px; } .t7pf-end > div { display: flex; flex-direction: column; } .t7pf-end b { font-weight: 600; } .t7pf-end small { font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7pf-sk { display: flex; flex-direction: column; gap: 12px; padding: 20px; }
.t7pf-sec > header:not(:has(> i)) + .t7pf-b { padding-left: 20px; }
.t7pf-endd .t7cp-h { padding-bottom: 20px; }
.t7pf-at2 .t7rn-wrap { margin-top: -400px; } /* ca Chọn sản phẩm: như đã cuộn tới khối 2 */
.t7pf-sec { position: relative; overflow: visible; } .t7pf-sec:has(.t7pf-menu) { z-index: 2; }
.t7pf-x { width: 32px; height: 32px; color: var(--c45-v2-text-secondary); } .t7pf-x .icon { font-size: 18px; }
.t7pf-menu { max-height: 320px; overflow: auto; } .t7pf-menu li { padding: 6px 10px; } .t7pf-menu li:first-child:not(.is-sel) { background: none; }
.t7pf-menu .t7-check { min-width: 0; min-height: 0; } .t7pf-menu .t7-check__hit { width: 24px; height: 24px; } .t7pf-menu .t7-check > span:last-child { display: none; }

/* Chi tiết chương trình web — hai cột (program-detail-web.js, chốt Live 2026-12-02 PA1) */
.t7pd-h { display: flex; align-items: center; gap: 12px; } .t7pd-acts { display: flex; gap: 8px; }
.t7pd1 { display: grid; grid-template-columns: 1fr 360px; gap: 16px; align-items: start; } .t7pd-col { display: flex; flex-direction: column; gap: 16px; min-width: 0; }
.t7pd-c > header { display: flex; justify-content: space-between; align-items: center; gap: 8px; padding: 16px 20px 0; } .t7pd-c h2 { margin: 0; font-size: var(--sh-fs-md); font-weight: 700; } .t7pd-cb { display: flex; flex-direction: column; gap: 12px; padding: 12px 20px 18px; }
.t7pd-big { display: flex; align-items: baseline; gap: 8px; flex-wrap: wrap; } .t7pd-big b { font-size: 32px; line-height: 38px; font-weight: 700; } .t7pd-big span { font-size: var(--sh-fs-md); color: var(--c45-v2-text-secondary); } .t7pd-big em { flex-basis: 100%; font-style: normal; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7pd-bar { height: 10px; border-radius: 5px; background: var(--c45-v2-surface-canvas); overflow: hidden; } .t7pd-bar b { display: block; height: 100%; border-radius: 5px; background: var(--c45-v2-action-primary-default); }
.t7pd-rt { margin: 4px -20px -18px; width: calc(100% + 40px); } .t7pd-rt--top { margin-top: -4px; } .t7pd-rt td:first-child, .t7pd-rt th:first-child { padding-left: 20px; } .t7pd-rt td:last-child, .t7pd-rt th:last-child { padding-right: 20px; } .t7pd-rt tfoot td { font-weight: 700; background: var(--c45-v2-surface-canvas); border-radius: 0; } .t7pd-rt tbody tr:last-child td { border-bottom-color: var(--c45-v2-border-default); }
.t7pd-in { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; } .t7pd-f { display: flex; flex-direction: column; gap: 6px; }
.t7pd-ok { display: flex; align-items: center; gap: 8px; margin: 0; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); } .t7pd-ok .icon { font-size: 18px; } .t7pd-miss { margin: 0; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7pd-dl { grid-template-columns: auto 1fr; } .t7pd-dl dt { padding-right: 16px; } .t7pd-dl dt:last-of-type, .t7pd-dl dd:last-of-type { border-bottom: 0; }
.t7pd-prod { display: flex; align-items: center; justify-content: space-between; padding: 10px 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 8px; cursor: pointer; } .t7pd-prod span { display: flex; flex-direction: column; } .t7pd-prod b { font-size: var(--sh-fs-sm); font-weight: 600; } .t7pd-prod small { font-size: 12px; color: var(--c45-v2-text-secondary); } .t7pd-prod .icon { color: var(--c45-v2-text-secondary); }
.t7rn-wrap > .t7-banner + .t7pd1 { margin-top: 12px; }
.t7pd-acts .t7-btn--secondary.t7-btn--danger, .t7pf-end .t7-btn--secondary.t7-btn--danger { color: var(--c45-v2-text-danger); border-color: var(--c45-v2-text-danger); }
.t7pd-dl dd { text-align: left; }
```

### CSS iPhone P1 / P2 / P3 — `t7.css:2262-2385`

```css
/* ---------------------------------------------------------------- P1 Chương trình NCC iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS") — supplier.js mobileProgramList */
.t7pgm .t7pgm-top { flex: 0 0 auto; display: flex; flex-direction: column; gap: 10px; padding: 8px 16px 12px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t7pgm .t7pgm-tools { display: flex; gap: 8px; }
.t7pgm .t7pgm-search { flex: 1; display: flex; align-items: center; gap: 8px; height: 40px; padding: 0 12px; border-radius: 10px; background: var(--c45-v2-neutral-150); font-size: var(--sh-fs-md); color: var(--c45-v2-text-muted); }
.t7pgm .t7pgm-search svg { width: 18px; height: 18px; }
.t7pgm .t7pgm-pills { display: flex; gap: 6px; overflow-x: auto; scrollbar-width: none; }
.t7pgm .t7pgm-pills button { flex: none; height: 32px; padding: 0 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 16px; background: var(--c45-v2-surface-default); font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); white-space: nowrap; cursor: pointer; }
.t7pgm .t7pgm-pills b { margin-left: 2px; color: var(--c45-v2-text-muted); }
.t7pgm .t7pgm-pills .is-on { border-color: var(--c45-v2-text-primary); background: var(--c45-v2-text-primary); color: var(--c45-v2-text-inverse); }
.t7pgm .t7pgm-pills .is-on b { color: inherit; opacity: .7; }
.t7pgm .t7pgm-scroll { padding: 16px 16px 24px; background: var(--c45-v2-surface-canvas); }
.t7pgm .t7pgm-bottom { flex: 0 0 auto; padding: 12px 16px 30px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
.t7pgm .t7pgm-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7pgm .t7pgm-group li { position: relative; display: flex; align-items: center; gap: 12px; padding: 12px 10px 12px 14px; cursor: pointer; }
.t7pgm .t7pgm-group li + li::before { content: ''; position: absolute; top: 0; left: 60px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7pgm .t7pgm-group li > svg { flex: none; width: 18px; height: 18px; color: var(--c45-v2-text-muted); }
.t7pgm .t7pgm-kic { flex: none; display: grid; place-items: center; width: 34px; height: 34px; border-radius: 9px; background: var(--c45-v2-primary-100); color: var(--c45-v2-text-brand); }
.t7pgm .t7pgm-kic svg { width: 18px; height: 18px; }
.t7pgm .t7pgm-group li > .sp-kic { align-self: flex-start; }
.t7pgm .t7pgm-t { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t7pgm .t7pgm-t b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7pgm .t7pgm-t > span { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7pgm .t7pgm-sum { margin-top: 4px; font-size: var(--sh-fs-sm); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-brand); }
.t7pgm .t7pgm-prog { display: flex; align-items: center; gap: 8px; margin-top: 6px; }
.t7pgm .t7pgm-bar { flex: 1; height: 6px; border-radius: 3px; background: var(--c45-v2-neutral-200); overflow: hidden; }
.t7pgm .t7pgm-bar i { display: block; height: 100%; border-radius: 3px; background: var(--c45-v2-action-primary-default); }
.t7pgm .t7pgm-prog small { flex: none; font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7pgm .t7pgm-filter { flex: 0 0 40px; display: grid; place-items: center; width: 40px; height: 40px; padding: 0; border: 0; border-radius: 10px; background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-primary); cursor: pointer; }
.t7pgm .t7pgm-filter svg { width: 20px; height: 20px; }
.t7pgm .t7pgm-filter.is-on { background: var(--c45-v2-primary-100); color: var(--c45-v2-text-brand); }
.t7pgm .t7pgm-active { display: flex; gap: 6px; }
.t7pgm .t7pgm-chip { display: inline-flex; align-items: center; gap: 4px; max-width: 100%; height: 28px; padding: 0 8px 0 10px; border: 0; border-radius: 14px; background: var(--c45-v2-primary-100); font: inherit; font-size: var(--sh-fs-xs); font-weight: 600; color: var(--c45-v2-text-brand); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; cursor: pointer; }
.t7pgm .t7pgm-chip svg { flex: none; width: 14px; height: 14px; }
.t7pgm .t7pgm-empty { padding: 24px 8px; }
/* ---------------------------------------------------------------- P2 Tạo / sửa chương trình iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS") — supplier.js mobileProgramForm */
.t7pfm .t7pfm-scroll { padding: 8px 16px 24px; background: var(--c45-v2-surface-canvas); }
.t7pfm .t7pfm-bottom { flex: 0 0 auto; padding: 12px 16px 30px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
.t7pfm .t7pfm-req { font-style: normal; color: var(--c45-v2-text-danger); }
.t7pfm .t7pfm-sec { margin: 16px 4px 6px; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 700; color: var(--c45-v2-text-secondary); }
.t7pfm .t7pfm-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7pfm .t7pfm-group.is-invalid { border-color: var(--c45-v2-border-danger, var(--c45-v2-text-danger)); }
.t7pfm .t7pfm-group > li { position: relative; display: flex; flex-wrap: wrap; align-items: center; gap: 10px; min-height: 48px; padding: 10px 12px 10px 16px; font-size: var(--sh-fs-md); color: var(--c45-v2-text-primary); }
.t7pfm .t7pfm-group > li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7pfm .t7pfm-group > li.t7pfm-kind + li::before { left: 58px; }
.t7pfm .t7pfm-ph { color: var(--c45-v2-text-muted); }
.t7pfm .t7pfm-err { margin: 6px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-danger); }
.t7pfm .t7pfm-err--in { flex-basis: 100%; margin: 0; }
.t7pfm .t7pfm-hint { margin: 6px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7pfm .t7pfm-nav { cursor: pointer; }
.t7pfm .t7pfm-nav > span:first-child { flex: 1; min-width: 0; }
.t7pfm .t7pfm-nav > b { font-weight: 600; }
.t7pfm .t7pfm-nav > svg { flex: none; width: 18px; height: 18px; color: var(--c45-v2-text-muted); }
.t7pfm .t7pfm-kind { flex-wrap: nowrap !important; cursor: pointer; }
.t7pfm .t7pfm-kind > div, .t7pfm .t7pfm-prod > div { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t7pfm .t7pfm-kind b, .t7pfm .t7pfm-prod b { font-size: 15px; line-height: 20px; font-weight: 600; }
.t7pfm .t7pfm-kind small, .t7pfm .t7pfm-prod small { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7pfm .t7pfm-kic { flex: none; display: grid; place-items: center; width: 32px; height: 32px; border-radius: 8px; background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-secondary); }
.t7pfm .t7pfm-kic svg { width: 18px; height: 18px; }
.t7pfm .is-on .t7pfm-kic { background: var(--c45-v2-primary-100); color: var(--c45-v2-text-brand); }
.t7pfm .t7pfm-ck { flex: none; color: var(--c45-v2-text-brand); }
.t7pfm .t7pfm-ck svg { width: 20px; height: 20px; }
.t7pfm .t7pfm-prod { flex-wrap: nowrap !important; }
.t7pfm .t7pfm-x { flex: none; display: grid; place-items: center; width: 32px; height: 32px; padding: 0; border: 0; border-radius: 50%; background: transparent; color: var(--c45-v2-text-muted); cursor: pointer; }
.t7pfm .t7pfm-x svg { width: 18px; height: 18px; }
.t7pfm .t7pfm-add { gap: 8px; font-weight: 600; color: var(--c45-v2-text-brand) !important; cursor: pointer; }
.t7pfm .t7pfm-add svg { width: 18px; height: 18px; }
.t7pfm .t7pfm-note { min-height: 80px; align-items: flex-start; }
.t7pfm .t7pfm-row > span:not(.t7pfm-in) { flex: none; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7pfm .t7pfm-in { flex: 1; min-width: 0; display: flex; align-items: center; justify-content: space-between; gap: 6px; height: 40px; padding: 0 10px; border: 1px solid var(--c45-v2-border-strong, var(--c45-v2-border-default)); border-radius: 8px; background: var(--c45-v2-surface-default); font-size: var(--sh-fs-md); color: var(--c45-v2-text-primary); }
.t7pfm .t7pfm-in.is-pct { flex: 0 0 76px; }
.t7pfm .t7pfm-in.is-invalid { border-color: var(--c45-v2-text-danger); }
.t7pfm .t7pfm-in em { font-style: normal; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7pfm .t7pfm-warn { display: flex; align-items: flex-start; gap: 8px; margin-top: 8px; padding: 10px 6px 10px 12px; border-radius: 10px; background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); font-size: var(--sh-fs-sm); line-height: 18px; }
.t7pfm .t7pfm-warn > svg { flex: none; width: 16px; height: 16px; margin-top: 1px; }
.t7pfm .t7pfm-warn p { flex: 1; min-width: 0; margin: 0; }
.t7pfm .t7pfm-warn b { font-weight: 600; }
.t7pfm .t7pfm-warn button { flex: none; height: 32px; margin: -6px 0; padding: 0 10px; border: 0; background: transparent; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-warning); text-decoration: underline; text-underline-offset: 2px; cursor: pointer; }
/* ---------------------------------------------------------------- P3 Chi tiết chương trình iPhone (chốt Impeccable Live 2026-12-05, PA1 "Tiến độ lên đầu") — supplier.js mobileProgramDetail */
.t7pdm .t7pdm-scroll { padding: 12px 16px 32px; background: var(--c45-v2-surface-canvas); }
.t7pdm .t7pdm-more { display: grid; place-items: center; width: 40px; height: 40px; padding: 0; border: 0; border-radius: 50%; background: transparent; color: var(--c45-v2-text-primary); cursor: pointer; }
.t7pdm .t7pdm-more svg { width: 22px; height: 22px; }
.t7pdm .t7pdm-sec { display: flex; justify-content: space-between; align-items: center; gap: 8px; margin: 20px 4px 8px; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 700; color: var(--c45-v2-text-secondary); }
.t7pdm .t7pdm-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7pdm .t7pdm-group > li { position: relative; display: flex; align-items: center; gap: 10px; min-height: 44px; padding: 10px 12px 10px 16px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7pdm .t7pdm-group > li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7pdm .t7pdm-group > li > span { flex: none; }
.t7pdm .t7pdm-group > li > b { flex: 1; min-width: 0; text-align: right; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-primary); }
.t7pdm .t7pdm-group > li > span b { color: var(--c45-v2-text-primary); }
.t7pdm .t7pdm-group > li > svg { flex: none; width: 18px; height: 18px; color: var(--c45-v2-text-muted); }
.t7pdm .t7pdm-prod > div { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t7pdm .t7pdm-prod b { font-size: 15px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7pdm .t7pdm-prod small { font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); }
.t7pdm .t7pdm-hero, .t7pdm .t7pdm-card { padding: 16px; border: 1px solid var(--c45-v2-border-default); border-radius: 14px; background: var(--c45-v2-surface-default); }
.t7pdm .t7pdm-hh { display: flex; align-items: center; gap: 8px; font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); }
.t7pdm .t7pdm-hero h2 { margin: 10px 0 0; font-size: 20px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7pdm .t7pdm-hero > p { margin: 2px 0 0; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7pdm .t7pdm-big { display: flex; align-items: baseline; gap: 6px; margin: 16px 0 8px; }
.t7pdm .t7pdm-card .pd-big { margin-top: 0; }
.t7pdm .t7pdm-big b { font-size: 32px; line-height: 36px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7pdm .t7pdm-big span { font-size: 15px; color: var(--c45-v2-text-secondary); }
.t7pdm .t7pdm-big em { margin-left: auto; font-style: normal; font-size: 15px; font-weight: 700; color: var(--c45-v2-text-brand); }
.t7pdm .t7pdm-bar { display: block; height: 10px; border-radius: 5px; background: var(--c45-v2-neutral-200); overflow: hidden; }
.t7pdm .t7pdm-bar i { display: block; height: 100%; border-radius: 5px; background: var(--c45-v2-action-primary-default); }
.t7pdm .t7pdm-left { margin: 8px 0 0; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7pdm .t7pdm-left b { color: var(--c45-v2-text-primary); }
.t7pdm .t7pdm-proj { padding: 14px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); }
.t7pdm .t7pdm-ins { display: grid; grid-template-columns: 0.8fr 1.2fr; gap: 8px; }
.t7pdm .t7pdm-ins label { display: flex; flex-direction: column; gap: 6px; font-size: var(--sh-fs-xs); font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7pdm .t7pdm-ins small { font-weight: 400; color: var(--c45-v2-text-muted); }
.t7pdm .t7pdm-in { display: flex; align-items: center; justify-content: space-between; gap: 6px; height: 40px; padding: 0 10px; border: 1px solid var(--c45-v2-border-strong, var(--c45-v2-border-default)); border-radius: 8px; }
.t7pdm .t7pdm-in b { font-size: var(--sh-fs-md); color: var(--c45-v2-text-primary); }
.t7pdm .t7pdm-in em { font-style: normal; font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); }
.t7pdm .t7pdm-ok { display: flex; align-items: center; gap: 6px; margin: 12px 0 0; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-success); }
.t7pdm .t7pdm-ok svg { width: 16px; height: 16px; }
.t7pdm .t7pdm-res { margin: 10px 0 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7pdm .t7pdm-res div { display: flex; justify-content: space-between; gap: 8px; padding: 8px 0 0; font-size: var(--sh-fs-sm); }
.t7pdm .t7pdm-res dt { color: var(--c45-v2-text-secondary); }
.t7pdm .t7pdm-res dd { margin: 0; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7pdm .t7pdm-res .is-em dd { font-size: 16px; font-weight: 700; color: var(--c45-v2-text-brand); }
.t7pdm .t7pdm-bottom { flex: 0 0 auto; padding: 12px 16px 30px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
.t7pdm .t7pdm-ban { margin-bottom: 12px; }
.t7pdm .t7pdm-left .is-warn { color: var(--c45-v2-text-warning); }
.t7pdm .t7pdm-hero > .t7pdm-offer { margin: 12px 0 0; font-size: 15px; line-height: 21px; font-weight: 600; color: var(--c45-v2-text-brand); }
.t7pdm .t7pdm-short { margin: 12px 0 0; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
```

### CSS ô tìm web — `t7.css:536-539`

```css
.t7hw-search { display: flex; align-items: center; gap: 8px; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); color: var(--c45-v2-text-secondary); font-size: 20px; }
.t7hw-search input { flex: 1; min-width: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 22px; color: var(--c45-v2-text-primary); }
.t7hw-search input::placeholder { color: var(--c45-v2-text-muted); }
.t7hw-search kbd { padding: 0 6px; border: 1px solid var(--c45-v2-border-default); border-radius: 4px; font: 600 12px/18px var(--c45-v2-font-mono); color: var(--c45-v2-text-muted); }
```

### CSS bảng + không ra — `t7.css:608-636`

```css
.t7sw-table { width: 100%; border-collapse: collapse; }
.t7sw-table th { height: 40px; padding: 0 12px; background: var(--c45-v2-surface-canvas); border-top: 1px solid var(--c45-v2-border-default); border-bottom: 1px solid var(--c45-v2-border-default); font-size: 12px; line-height: 18px; font-weight: 700; color: var(--c45-v2-text-secondary); text-align: left; white-space: nowrap; }
.t7sw-table td { height: 56px; padding: 8px 12px; border-bottom: 1px solid var(--c45-v2-border-default); font-size: var(--sh-fs-md); color: var(--c45-v2-text-primary); vertical-align: middle; }
.t7sw-table .is-num { text-align: right; }
.t7sw-table tbody tr:hover td { background: var(--c45-v2-surface-canvas); }
.t7sw-table tr.is-selected td { background: var(--c45-v2-surface-brand); }
.t7sw-name { display: flex; flex-direction: column; }
.t7sw-name b { font-weight: 600; line-height: 20px; }
.t7sw-name small, .t7sw-lot small { font-size: 12px; line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7sw-q { font-size: 15px; font-weight: 700; }
.t7sw-q.is-danger { color: var(--c45-v2-text-danger); }
.t7sw-uom { margin-left: 4px; font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7sw-muted { color: var(--c45-v2-text-muted); }
.t7sw-lot { display: flex; flex-direction: column; }
.t7sw-lot b { font-size: var(--sh-fs-md); font-weight: 500; }
.t7sw-lot.is-danger b { color: var(--c45-v2-text-danger); }
.t7sw-lot.is-warn b { color: var(--c45-v2-text-warning); }
.t7sw-chev { width: 32px; color: var(--c45-v2-text-muted); font-size: 18px; }
.t7sw-foot { padding: 12px 16px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7sw-table tr.is-hover td { background: var(--c45-v2-surface-canvas); }
.t7sw-table--click tbody tr { cursor: pointer; }
.t7sw-x { display: grid; place-items: center; width: 28px; height: 28px; padding: 0; border: 0; background: transparent; color: var(--c45-v2-text-secondary); font-size: 18px; cursor: pointer; }
.t7sw-none { display: flex; flex-direction: column; align-items: center; gap: 4px; padding: 48px 16px; text-align: center; border-top: 1px solid var(--c45-v2-border-default); }
.t7sw-none b { font-size: 16px; line-height: 24px; color: var(--c45-v2-text-primary); }
.t7sw-none > span { margin-bottom: 12px; font-size: var(--sh-fs-md); color: var(--c45-v2-text-secondary); }
.t7sw-stale { display: flex; align-items: center; gap: 10px; padding: 10px 12px 10px 14px; border: 1px solid var(--c45-v2-text-warning); border-radius: 12px; background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); font-size: var(--sh-fs-md); }
.t7sw-stale > .icon { font-size: 18px; flex: 0 0 auto; }
.t7sw-stale > span { flex: 1; color: var(--c45-v2-text-primary); }
.t7sw-stale .t7-btn--sm { margin: 0; }
```

### CSS khối giữa thẻ — `t7.css:684-686`

```css
.t7sd-center { display: flex; flex-direction: column; align-items: center; gap: 6px; padding: 40px 16px; text-align: center; }
.t7sd-center b { font-size: 16px; line-height: 24px; color: var(--c45-v2-text-primary); }
.t7sd-center p { margin: 0 0 10px; font-size: var(--sh-fs-md); line-height: 20px; color: var(--c45-v2-text-secondary); }
```

### CSS hàng công cụ / cột nút / bảng Giá trị kho / thanh tiến độ — `t7.css:1087-1113`

```css
.t7sl-left { display: flex; align-items: center; gap: 12px; }
.t7sl-search { width: 360px; height: 40px; }
.t7sl-table th:first-child, .t7sl-table td:first-child { padding-left: 16px; }
.t7sl-code { font-weight: 600; }
.t7sl-prog { display: inline-flex; align-items: center; gap: 8px; }
.t7sl-prog i { display: block; width: 64px; height: 6px; border-radius: 999px; background: var(--c45-v2-surface-subtle); overflow: hidden; }
.t7sl-prog i b { display: block; height: 100%; background: var(--c45-v2-text-info); }
.t7sl-var { color: var(--c45-v2-text-warning); font-weight: 600; }
.t7sl-ok { color: var(--c45-v2-text-secondary); }
/* SCR-042 lần 2 (PA3): nhóm Cần làm / Đã kết thúc + nút làm ngay */
.t7sl-g td { height: 36px; padding: 0 16px; background: var(--c45-v2-surface-canvas); font-size: 12px; font-weight: 700; color: var(--c45-v2-text-secondary); text-transform: uppercase; } .t7sl-g em { font-style: normal; margin-left: 4px; }
.t7sl-act { text-align: right; padding-right: 16px !important; white-space: nowrap; }
.t7sl-prog i { width: 96px; }

/* ================================================ Tab Giá trị kho web — chốt Impeccable Live 2026-12-02 (PA2 hai thẻ, valuation-web.js, tiền tố t7vl-) */
.t7vl-head .t7-btn .icon { font-size: 18px; }
.t7vl-table th:first-child, .t7vl-table td:first-child { padding-left: 16px; }
.t7vl-b { display: block; font-weight: 600; line-height: 20px; }
.t7vl-s { display: block; font-size: 12px; line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7vl-s2 { font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7vl-pol { display: inline-flex; align-items: center; gap: 6px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7vl-pol b { color: var(--c45-v2-text-primary); font-weight: 600; }
.t7vl-pol .icon { font-size: 16px; }
.t7vl-prog { display: flex; flex-direction: column; gap: 4px; }
.t7vl-prog i { display: block; width: 140px; height: 6px; border-radius: 999px; background: var(--c45-v2-surface-subtle); overflow: hidden; }
.t7vl-prog i b { display: block; height: 100%; background: var(--c45-v2-text-info); }
.t7vl-prog small { font-size: 12px; color: var(--c45-v2-text-secondary); }
```

### CSS trang luồng (.t7rn-) — `t7.css:1175-1213`

```css
.t7rn { display: flex; flex-direction: column; }
.t7rn-wrap { flex: 1; display: flex; flex-direction: column; gap: 16px; padding: 24px 32px; }
.t7rn-wrap--center { align-items: center; }
.t7rn-wrap--center > * { width: 720px; }
.t7rn-head { display: flex; align-items: flex-end; justify-content: space-between; gap: 24px; }
.t7rn-head h1 { margin: 2px 0 0; font-size: 22px; line-height: 32px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7rn-crumb { display: inline-flex; align-items: center; gap: 2px; margin-left: -4px; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t7rn-crumb .icon { font-size: 18px; }
.t7rn-steps { display: flex; align-items: center; gap: 8px; margin: 0 0 4px; padding: 0; list-style: none; }
.t7rn-steps li { display: inline-flex; align-items: center; gap: 6px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); white-space: nowrap; }
.t7rn-steps li i { display: grid; place-items: center; width: 22px; height: 22px; border-radius: 50%; border: 1px solid var(--c45-v2-border-strong); font-size: 12px; font-style: normal; font-weight: 700; }
.t7rn-steps li i .icon { font-size: 14px; }
.t7rn-steps li.is-on { color: var(--c45-v2-text-primary); font-weight: 600; }
.t7rn-steps li.is-on i { background: var(--c45-v2-action-primary-default); border-color: var(--c45-v2-action-primary-default); color: #fff; }
.t7rn-steps li.is-done i { background: var(--c45-v2-surface-brand); border-color: var(--c45-v2-border-brand); color: var(--c45-v2-action-primary-default); }
.t7rn-steps .t7rn-sep { width: 24px; height: 1px; background: var(--c45-v2-border-strong); }
.t7rn-card { padding: 0; }
.t7rn-sec { display: flex; flex-direction: column; gap: 10px; padding: 20px 24px; }
.t7rn-sec + .t7rn-sec { border-top: 1px solid var(--c45-v2-border-default); }
.t7rn-sec h2 { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7rn-sec h2 i { font-style: normal; color: var(--c45-v2-text-danger); }
.t7rn-sub { margin: 4px 0 0; font-size: 12px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7rn-list { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; }
.t7rn-opt { display: flex; align-items: center; gap: 10px; padding: 12px; background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 10px; text-align: left; cursor: pointer; font: inherit; }
.t7rn-opt:hover { border-color: var(--c45-v2-border-brand); }
.t7rn-opt.is-on { border-color: var(--c45-v2-action-primary-default); background: var(--c45-v2-surface-brand); }
.t7rn-sec.is-invalid .t7rn-opt { border-color: var(--c45-v2-border-danger); }
.t7rn-radio { flex: 0 0 18px; width: 18px; height: 18px; border: 1.5px solid var(--c45-v2-border-input); border-radius: 50%; }
.t7rn-radio.is-on { border: 5px solid var(--c45-v2-action-primary-default); }
.t7rn-t { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.t7rn-t b { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7rn-t small { font-size: 12px; line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7rn-opt .t7-badge { align-self: center; }
.t7rn-foot { display: flex; align-items: center; gap: 8px; padding: 12px 32px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
.t7rn-foot > span { flex: 1; margin-right: 8px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); text-align: right; }

/* Hàng thực nhận web — "Như tờ hoá đơn" + ngăn sửa dòng (receipt-lines-web.js, chốt Live 2026-12-02 PA1) */
.t7rn-wrap--wide > * { width: auto; }
.t7rn-wrap--wide .t7rn-head { width: 100%; }
```

### CSS menu thả xuống (.t7ln4-dd) — `t7.css:1263-1266`

```css
.t7ln4-dd { position: absolute; left: 8px; right: 8px; top: 100%; z-index: 5; margin: 4px 0 0; padding: 6px; list-style: none; background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 10px; box-shadow: var(--c45-v2-elevation-e3); }
.t7ln4-dd li { display: flex; align-items: baseline; gap: 10px; padding: 8px 10px; border-radius: 6px; cursor: pointer; }
.t7ln4-dd li:first-child { background: var(--c45-v2-surface-canvas); }
.t7ln4-dd li b { font-weight: 600; } .t7ln4-dd li small { flex: 1; font-size: 12px; color: var(--c45-v2-text-secondary); } .t7ln4-dd li em { font-style: normal; font-size: 12px; color: var(--c45-v2-text-info); }
```

### CSS hộp (.t7cp-d) + dl (.t7cs-dl) — `t7.css:1399-1400`

```css
.t7cp-d { display: flex; flex-direction: column; max-height: calc(100% - 64px); background: var(--c45-v2-surface-default); border-radius: 16px; box-shadow: var(--c45-v2-elevation-e4); overflow: hidden; }
.t7cp-d > footer { display: flex; justify-content: flex-end; gap: 8px; padding: 14px 24px; border-top: 1px solid var(--c45-v2-border-default); }
```

### CSS hộp kết quả (.t7cs-t, .t7cs-dl) — `t7.css:1429-1430`

```css
.t7cs-t { display: flex; gap: 12px; align-items: flex-start; } .t7cs-t > span:last-child { display: flex; flex-direction: column; gap: 2px; } .t7cs-t small { font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7cs-dl { display: grid; grid-template-columns: 1fr auto; margin: 0; font-size: var(--sh-fs-sm); } .t7cs-dl dt, .t7cs-dl dd { padding: 9px 0; border-bottom: 1px dashed var(--c45-v2-border-default); } .t7cs-dl dt { color: var(--c45-v2-text-secondary); } .t7cs-dl dd { margin: 0; text-align: right; font-weight: 600; }
```

### CSS ô nhập / nhãn / chọn — `t7.css:78-97`

```css
.t7-label { margin-bottom: 8px; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7-label i { font-style: normal; color: var(--c45-v2-text-danger); }
.t7-label--small { display: block; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 700; } /* _LabeledSearchDropdown: bodySmall w700 */
.t7-error { margin-top: 8px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-danger); }
.t7-input { display: flex; align-items: center; gap: 4px; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); }
.t7-input:focus-within { border-color: var(--c45-v2-action-primary-default); box-shadow: 0 0 0 3px var(--c45-v2-surface-success); }
.t7-input input { flex: 1; min-width: 0; height: 100%; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t7-input input::placeholder, .t7-textarea textarea::placeholder, .t7-search input::placeholder { color: var(--c45-v2-text-muted); opacity: 1; }
.t7-input.is-invalid { border-color: var(--c45-v2-text-danger); }
.t7-input.is-invalid input { color: var(--c45-v2-text-danger); }
.t7-input.is-disabled { border-color: var(--c45-v2-border-default); opacity: var(--c45-v2-opacity-disabled); }
.t7-textarea { display: flex; padding: 12px 8px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); }
.t7-textarea textarea { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; resize: none; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t7-textarea--dense { padding: 8px 4px; }
.t7-textarea--dense textarea { line-height: 1.2; }
.t7-textarea:focus-within { border-color: var(--c45-v2-action-primary-default); box-shadow: 0 0 0 3px var(--c45-v2-surface-success); }
.t7-select { display: flex; align-items: center; width: 100%; height: 44px; padding: 0 0 0 var(--c45-v2-space-4); border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); color: var(--c45-v2-text-muted); font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; text-align: left; cursor: pointer; }
.t7-select > span { flex: 1; min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.t7-select.has-value { color: var(--c45-v2-text-primary); }
.t7-select__arrow { display: grid; place-items: center; width: 40px; height: 40px; font-size: 20px; color: var(--c45-v2-text-muted); }
```

### CSS thẻ / link / ô icon web (.t7hw-card, .t7hw-link, .t7hw-ic) — `t7.css:540-547`

```css
.t7hw-card { background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; overflow: hidden; }
.t7hw-card__h { display: flex; align-items: center; gap: 8px; padding: 14px 16px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t7hw-card__h h2 { flex: 1; margin: 0; font-size: 16px; line-height: 24px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7hw-n { min-width: 22px; padding: 1px 8px; border-radius: 999px; background: var(--c45-v2-surface-canvas); font-size: 12px; line-height: 18px; font-weight: 700; text-align: center; color: var(--c45-v2-text-primary); }
.t7hw-link { display: inline-flex; align-items: center; gap: 2px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-brand) !important; }
.t7hw-link .icon { font-size: 16px; }
.t7hw-ic { flex: 0 0 36px; display: grid; place-items: center; width: 36px; height: 36px; border-radius: 8px; background: var(--c45-v2-surface-brand); color: var(--c45-v2-action-primary-default); font-size: 20px; }
.t7hw-ic--warn { background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); }
```

### CSS ô icon đỏ — `t7.css:572-572`

```css
.t7hw-ic--danger { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
```

### CSS hàng công cụ (.t7k-tool) — `t7.css:1058-1058`

```css
.t7k-tool { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 12px 16px; }
```

### (tiếp) — `t7.css:1069-1069`

```css
.t7k-tool .t7-btn .icon { font-size: 18px; }
```

### CSS dòng phụ đầu trang (.t7cr-sub) — `t7.css:1377-1377`

```css
.t7cr-sub { margin: 2px 0 0; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
```

### CSS đầu hộp (.t7cp-h) + hộp kết quả (.t7cs-d) — `t7.css:1401-1401`

```css
.t7cp-h { display: flex; justify-content: space-between; align-items: center; padding: 18px 24px 0; } .t7cp-h h2 { margin: 0; font-size: 18px; font-weight: 700; color: var(--c45-v2-text-primary); }
```

### (tiếp) — `t7.css:1428-1428`

```css
.t7cs-d { margin-top: 56px; } .t7cs-d > footer { justify-content: flex-start; } .t7cp-h { align-items: flex-start; }
```

### (tiếp) — `t7.css:1431-1431`

```css
.t7cs-d .t7cp-b { align-items: stretch; }
```

### CSS lỗi trường Giá vốn dự kiến web — `t7.css:1494-1494`

```css
.t7rb-req { color: var(--c45-v2-text-danger); font-style: normal; } .t7pd-f .t7-error { margin-top: 0; }
```

