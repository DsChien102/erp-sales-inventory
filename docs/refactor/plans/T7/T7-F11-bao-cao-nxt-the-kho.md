# T7-F11 Báo cáo NXT (SCR-055) + Thẻ kho + Chi tiết biến động (SCR-056) — Implementation Plan

> Phase: 10-8 (Theme 7 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-15, theo mặc định D1–D7) | Làm ✅ | Review ✅ (lần 2 — Claude sửa R1–R6, 2026-12-15)
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 7 (Kho & Giá vốn)"; `cases.js:278-310` (NXT 9 ca, thẻ kho 6 ca, biến động 6 ca); `report-web.js`, `stock-card-web.js`, `movement-web.js` (web chốt Live 2026-12-02); `report.js` (`mobileStockReport`, `mobilePeriodSheet`, `mobileStockCard`, `mobileMovement` — iPhone chốt Live 2026-12-05); `main.js:182-194`; [T7-F1](T7-F1-khung-kho-ton-kho.md) "Thiết kế chung cho T7-F1…F12" + Global Constraints; [T7-F2](T7-F2-chi-tiet-ton.md) (`InventorySubroutePage`, nút "Xem thẻ kho"); [T7-F7](T7-F7-kiem-ke-dem-mu-dem-lai-ket-qua.md) (route `stocktakes/:sessionId/result` — đích "Mở phiếu gốc" kiểm kê, F7 dòng 6 hẹn F11); [T7-F8](T7-F8-gia-tri-kho-chot-ky.md) (`WarehouseMobileSwitch`, `InventoryDialogFrame`, `InventoryIconBox`, hộp `runs/:runId/result`); [T7-F9](T7-F9-chuong-trinh-ncc.md) (`InventoryFlowPage`, `InventoryCenterCard`); [T7-F10](T7-F10-ghi-nhan-chiet-khau.md) (D3 bỏ ca quyền) — áp nguyên.
> **Phụ thuộc:** làm **sau F10** (F10 đã làm + review ✅ 2026-12-15; đã thêm `InventoryFlowFooter.banner`, `InventorySlip.metaFooter`, `InventoryStatPair` trong `patterns/`). Dùng: `warehouseUsesWebLayout`, `WarehouseWebFrame`, `WarehouseTabPage`, `WarehouseWebCard`, `WarehouseSegmented`, `WarehouseWebSearchField`, `WarehouseNoResult`, `WarehouseMobileSwitch` (`presentation/hub/`), `InventoryFlowPage`, `InventoryDialogFrame`, `InventoryIconBox`, `InventoryCenterCard`, `InventorySubroutePage` / `InventorySubrouteScope`, `InventoryLoading` / `InventoryEmpty`, `showInventoryCanvasSheet` (`patterns/`), `StockReportCubit` / `StockCardCubit` / `MovementDetailCubit` (giữ hành vi), `report_period.dart` (`ReportPeriod`, `reportPeriodRange`, `reportPeriodLabel`, `customRangeError`, `kindOf`), `reports_rules.dart` (`movementLabel`, `signedQty`, `asOfText`), `moneyWithSpace` / `signedMoney` (`logic/costing/costing_rules.dart`).
> **Không thuộc F11:** Lãi gộp + hộp chi tiết SP, Nhập hàng theo NCC (F12 — F11 chỉ nối nút viên / thanh viên sang route cũ, D4). `ReportPeriodSheet` + `ReportPeriodBar` cũ giữ cho Lãi gộp / Nhập theo NCC tới F12 (và khung tải / lỗi thẻ kho iPhone — Q8e).

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** Web (≥ 1024): **tab "Báo cáo"** của trang Kho bật — thẻ trắng: hàng công cụ (nút viên Nhập – xuất – tồn | Lãi gộp | Nhập hàng theo NCC · nút kỳ "📅 Tháng 12/2026 ▾" mở **thả xuống 320** · ô "Tìm sản phẩm" 260), dải 4 số (Kỳ · Sản phẩm có biến động · Tổng giá trị cuối kỳ · Số liệu đến), bảng tiêu đề 2 tầng (Số lượng | Giá trị; Nhập "+" xanh, Xuất "−" đỏ, Cuối kỳ kèm chênh, dòng không biến động mờ), chân "Không cộng…" | "Tổng giá trị cuối kỳ"; bấm dòng → **Thẻ kho** trang toàn màn "‹ Kho · Báo cáo", "Thẻ kho · <tên>" + dòng phụ | nút kỳ; một thẻ: nhóm nút lô (có số) / câu "không theo lô", dải 5 số, sổ Ngày · Chứng từ · Diễn giải (người làm) · Lô · Nhập · Xuất · Tồn ›, dòng Tồn đầu / cuối kỳ nền xám; bấm dòng sổ → **Chi tiết biến động** hộp 640 trên thẻ kho (dòng sáng): Trước → Sau, "Nguồn" 3 mốc ngang, dl, chân Đóng | Mở phiếu gốc. iPhone: **NXT** app bar "Báo cáo" + thanh viên, dải trắng (nút kỳ viên + "khoảng · đến 09:41", ô tìm xám), dải 3 số, nhóm iOS (tên, "Đầu a +nhập −xuất", phải tồn cuối + giá trị ›), sheet **Chọn kỳ** kiểu nhóm iOS; **Thẻ kho** chip lô đen, thẻ 4 ô + dòng Giá trị, nhóm iOS (Tồn đầu kỳ · biến động · Tồn cuối kỳ); **Chi tiết biến động** "Thanh tồn" (thẻ ±số + thanh kẻ sọc), nhóm iOS, dòng "Mở phiếu gốc". Đúng prototype Theme 7 đã chốt.

**Architecture:** `/warehouse/reports/stock` đổi `pageBuilder` → `WarehouseTabPage` (như `/warehouse/costing`); `StockReportPage` rẽ `warehouseUsesWebLayout` → `WarehouseWebFrame(active: WarehouseTab.reports, child: StockReportWide)` / `StockReportNarrow`. `:productId` giữ `builder`; `StockCardPage` rẽ → `StockCardWide` (`InventoryFlowPage`, `width: null`) / `StockCardNarrow`. `/warehouse/movements/:movementId` đổi `pageBuilder` → `InventorySubroutePage` (khổ rộng = hộp 640 trên trang dưới; hẹp = trang thường) như `costing/runs/:runId/result` (F8); `MovementDetailPage` rẽ `InventorySubrouteScope.isDialog` → `MovementDetailDialog` / `MovementDetailNarrow`. Chọn kỳ: web `ReportPeriodButton` + thả xuống (`OverlayPortal`), iPhone `showReportPeriodSheetNarrow` (`showInventoryCanvasSheet`). Hàm thuần mới `logic/reports/report_view.dart`. Cubit giữ. Sửa kèm SQL: nguồn kiểm kê có `session_id` (D1).

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system`, Postgres (migration mới).

## Bằng chứng (đọc 2026-12-15)

| # | Chỗ | Thấy | Hậu quả nếu không sửa |
|---|---|---|---|
| B1 | `20261119001_inventory_reports.sql:109-121` `_movement_source` nhánh `STOCKTAKE` | `'target', null`; `MovementSource.route` (`reports_models.dart:377-391`) trả `null` cho `STOCKTAKE`; `supabase/tests/inventory_reports.sql:482-489` khẳng định target null | Ca `movement/count` (`cases.js:303`): "Mở phiếu gốc mở kết quả phiên kiểm kê" — app không có đích. F7 dòng 6 hẹn F11 nối `/warehouse/stocktakes/:id/result`. D1 |
| B2 | `get_stock_card` `:389` | `v_closing_value` chỉ tính khi `p_lot_id is null`; `value_movements` không có cột lô | Prototype ca `lot-filter` vẫn hiện "Giá trị cuối kỳ 12.950.000 đ" (`70 * 185000` — sai cả với cuối kỳ 35 hộp; `stock-card-web.js:30`, `report.js:218, 247`). D2 |
| B3 | iPhone dòng "đến …" | NXT ghi **giờ** (`report.js:126` `AS_OF.split(' · ')[1]` → "đến 09:41"), Thẻ kho ghi **ngày** (`:212` `AS_OF.slice(0, 5)` → "đến 01/12") — cùng một trường `as_of` | Hai quy tắc cho một số. D3 |
| B4 | Màu "nhập" | iPhone `.t7nxm/.t7skm/.t7mvm .is-in` = `text-success` (#2F7A3A); web `.t7nx-in`, `.t7kc-s .is-in`, `.t7mv-arrow .is-in` = `text-brand` | Không phải lỗi (hai khổ chốt riêng) — ghi Global Constraints để không lẫn |
| B5 | `reports_routes.dart:38-63` | `/warehouse/reports/stock` `builder` → `StockReportPage` (`VPageScaffold` mọi khổ) | Bấm tab "Báo cáo" web ra trang cũ ngoài khung Kho. Q1a |
| B6 | `reports_routes.dart:64-72` | `/warehouse/movements/:id` `builder` → trang 960 mọi khổ | Web phải là hộp 640 trên Thẻ kho (`movement-web.js`). Q1c |
| B7 | `report_status.dart:4,13` `ReportStatus.denied` + `InventoryDenied` ở 3 trang | Ca quyền | Rà luồng 2026-12-06 bỏ phân vai trò (`cases.js` không còn ca `staff` / `denied` cho 3 màn này — chỉ sót trong chú thích JS). D5 |
| B8 | `stock-card-web.js:29`, `report.js:215` | Ca `empty` (không dòng biến động) bỏ ô / dòng "Giá trị cuối kỳ" dù server có số | Quy tắc hiện: `rows.isEmpty` ⇒ bỏ. Hàm thuần Q2d |
| B9 | `movement-web.js:22` | Ca `count` (Tylosin) web vẽ nền là bảng NXT tháng 11 ("prototype chưa có sổ Tylosin") | Golden Flutter nền là Thẻ kho Tylosin — lệch nền **đúng**, chỉ so hộp 640 |
| B10 | `ds.js:28` `box`, `shared/icons.js:22` `checkCircle` | Lucide `box` đã có trong DS: `VIcons.inventory` → `_Lucide.box` (`v_icons.dart:765-766`); `checkCircle` (vòng + dấu tích) đã có = `VIcons.success` (`v_icons.dart:729-730` → `_Lucide.checkCircle2`) | **Không** thêm icon, không sửa `c45_design_system`: `box` = `VIcons.inventory`, mốc đầu = `VIcons.success` — Q11c (soát 2026-12-15) |
| B11 | `reports_golden_test.dart:84-127` | Golden G5 `055_READY`, `055_FINANCIAL_RESTRICTED`, `055_EMPTY`, `055_CARD_LOTS`, `056_READY` | F11 vẽ lại ⇒ xoá 5 ca + ảnh (như F10 B9); giữ `GROSS_PROFIT_PRODUCT`, `SUPPLIER_PURCHASES` |
| B12 | `report_period_sheet.dart:63-78` `ReportPeriodSheet.show` | Dùng ở 4 trang (NXT, thẻ kho, lãi gộp, nhập NCC); `showVAdaptiveSheet` + chip | Không đổi (giữ ảnh Lãi gộp / NCC tới F12); F11 dựng picker mới (Q4, Q5) |
| B13 | `report-web.js:29` ca `error` | `tool(false)` vẫn in "khoảng · Số liệu đến 01/12/2026 · 09:41" | Lỗi tải không có `as_of`. Flutter: dòng phụ lỗi chỉ khoảng ngày (Q3f) — không sửa prototype (không phải lỗi bố cục) |
| B14 | `.t7pkm-group + .pk-group { margin-top: 12px }` (`t7.css:2479`) | Gõ sai tên lớp → không áp | Khe giữa nhóm Tháng / nhóm Từ–Đến ngày lấy theo **ảnh** `proto-stock-report__period-custom-390` (đo px), không theo 12 |
| B15 | `data.js:23` `money` | iPhone tiền **không** cách "39.856.100đ"; web `money` riêng (`report-web.js:10`) "39.856.100 đ" | Ghi Global Constraints |
| B16 | `report.js:100` `NOV_ROWS` Enrofloxacin | Cuối tháng 11 = 0 (6 + 0 − 6) nhưng bảng tháng 12 vẫn có dòng ("3 / 8"); SQL `get_stock_report:201` chỉ giữ dòng `in_period_count > 0 or opening_qty <> 0` ⇒ dữ liệu thật tháng 12 có 7 dòng | Không sửa SQL (không tồn, không biến động thì không có dòng). Golden giữ 8 dòng cho khớp ảnh; ghi ở Đối chiếu ảnh |

## Cần người dùng duyệt

| # | Câu hỏi | Mặc định Claude chọn | Phương án khác |
|---|---|---|---|
| D1 | **"Mở phiếu gốc" của biến động kiểm kê** (B1) | **Sửa kèm SQL**: migration mới `20261215001_inventory_movement_source_stocktake.sql` `create or replace` `_movement_source` (chép nguyên `20261119001:31-127`, chỉ đổi nhánh STOCKTAKE `'target', jsonb_build_object('session_id', p_intent_id)`); `MovementSource.stocktakeSessionId` + `route` → `/warehouse/stocktakes/<id>/result` (hộp 960 F7); sửa `supabase/tests/inventory_reports.sql:482-489` khẳng định `session_id`. Người dùng chạy `tools/db_check.sh --no-reset inventory_reports` | (b) Không sửa SQL: ẩn "Mở phiếu gốc" khi nguồn là kiểm kê |
| D2 | **Giá trị cuối kỳ khi lọc một lô** (B2) | Server trả `null` ⇒ **bỏ ô** (web dải 4 ô; iPhone bỏ dòng Giá trị, dải bo đủ 4 góc). **Sửa prototype** `stock-card-web.js:29-30`, `report.js:215, 218, 247` (lọc lô ⇒ không giá trị), chụp lại `stock-card__lot-filter` hai khổ | (b) Thêm SQL ước giá trị lô = tồn lô × bình quân (không khớp sổ giá trị) |
| D3 | **Dòng "đến …" iPhone** (B3) | Một quy tắc `reportAsOfShort`: kỳ chứa hôm nay (`period.includesToday`) ⇒ giờ "HH:mm"; kỳ đã qua ⇒ ngày "dd/MM" — khớp ảnh NXT tháng này ("đến 09:41") và Thẻ kho tháng 11 ("đến 01/12"). **Sửa prototype** `report.js:126` dùng cùng quy tắc ⇒ chụp lại `stock-report__last-month-390` ("đến 01/12") | (b) Luôn "dd/MM HH:mm" (dài, dễ xuống dòng ở 390) |
| D4 | **Lãi gộp / Nhập theo NCC trước F12** | Nút viên web + thanh viên iPhone `go` sang route cũ (`/warehouse/reports/gross-profit?from&to`, `/supplier-purchases?from&to`, giữ kỳ); đặt thêm `WarehouseMobileSwitch` ở đầu trang cũ hai báo cáo đó (khổ hẹp) để quay lại NXT được (như F8 D4) | (b) Chỉ đặt ở NXT; trang cũ đợi F12 |
| D5 | **Không có quyền** (B7) | Như F10 D3: bỏ nhánh `InventoryDenied` ở 3 màn F11; `classifyReportError` trả `message = ex.userMessage()` cho `denied`; 3 màn vẽ `denied` như `error` (tiêu đề = câu lỗi tải của màn, mô tả = `message`). `ReportStatus.denied` giữ (Lãi gộp / NCC F12 còn dùng) | (b) Giữ thẻ "Không có quyền" (không có trong prototype) |
| D6 | **Crumb Thẻ kho web mở từ hộp Chi tiết tồn** (`?back=stock`) | Crumb theo nơi mở: "Kho · Tồn kho" → `go('/warehouse/stock/<id>')` (giữ hành vi `fromStock` hiện có, mở lại hộp Chi tiết tồn); từ NXT: "Kho · Báo cáo" → `canPop ? pop : go('/warehouse/reports/stock?from&to')` | (b) Luôn "Kho · Báo cáo" như ảnh (bấm lại về hộp Chi tiết tồn — chữ lệch nơi đến) |
| D7 | **"Mở phiếu gốc" trên hộp 640** | `push(route)` — hộp phiếu nhận 960 (F4) / kết quả kiểm kê 960 (F7) chồng trên hộp 640 (luật F3: hộp dưới vẫn vẽ); đóng hộp trên về lại hộp biến động. Nguồn đơn bán / trả hàng → trang Theme 5 (rời Kho, như cũ). `route == null` (OTHER) ⇒ ẩn nút (web) / dòng "Mở phiếu gốc" (iPhone) | (b) `go(route)` (đóng hộp biến động). **Soát 2026-12-15:** route đích là route con trong tab (kiểm kê `stocktake_routes.dart:124`) — Task 8 kiểm bằng route thật; đỏ thì dùng (b) |

## Global Constraints

Áp nguyên Global Constraints của T7-F1 và phần thêm của F2–F10 (chữ nguyên văn, màu `context.vColors`, cỡ chữ ra đúng số + comment dòng CSS, **rule CSS không `font-weight` = w400 — ghi `fontWeight` tường minh ở mọi `VTypography.*.copyWith`** (bẫy F9 R1: `bodySmall` mặc định w500, `caption` w600, `monoNumeric` w500), `<b>` không rule = w700, chữ không ghi `line-height` thì cao dòng **1.55** (F7 R1), số mono `VTypography.monoFontFamily` + `tabularFigures`, ranh giới feature, test sửa file nào chạy cả file, golden viền `foreground`, golden bật `debugDisableShadows = false` khi có bóng (F9 R10), review tự mở từng cặp ảnh). Thêm:

- Token CSS ↔ Flutter như F1 + F8–F10, thêm: `--c45-v2-text-success` = `success` (#2F7A3A), `--c45-v2-neutral-100` = `VColors.neutral100` (#F6F8F9 — có định nghĩa, `var(…, fallback)` không dùng fallback), `--c45-v2-neutral-200` = `VColors.neutral200` (#E5E8EB), `--c45-v2-text-inverse` = `textInverse`, `--c45-v2-elevation-e4` = `0 24 56 rgba(14,17,22,.20)`. Icon prototype → DS: `calendar`, `chevronDown`, `chevronRight`, `chevronLeft`, `arrowLeft`, `search`, `close`, `check`, `info`, `error`, `receipt`, `edit`, `box` = `VIcons.inventory` (Lucide `box` — B10), `checkCircle` = `VIcons.success` — B10.
- **Màu nhập / xuất theo khổ** (B4): web nhập `textBrand`, xuất `danger`; iPhone nhập `success`, xuất `danger`. Dấu trừ U+2212 ("−") mọi nơi (`signedQty`).
- **Tiền theo khổ** (B15): web "39.856.100 đ" (`moneyWithSpace`); iPhone "39.856.100đ" (không cách — `formatVnd` không khoảng như prototype `data.js:23`; dùng hàm đang có của `reports_ui.dart` nếu đã đúng, không thì thêm `moneyNoSpace` vào `report_view.dart`). `null` (server che — `financialMasked`) ⇒ "—" ở **cả hai khổ** (Thiết kế chung F1); không bỏ ô / cột như ca `staff` cũ của prototype.
- Chữ ô bảng web 14 (`.t7sw-table td` đặt `font-size` thẳng trên `td` ⇒ đè 13 của `.t7kc-t` / `.t7rr-table`); tiêu đề cột 12/18 w700.
- Không đổi: `core/router/app_router.dart`, `store_shell.dart`, `ReportPeriodSheet` / `ReportPeriodBar` (B12), `gross_profit_*`, `supplier_purchase_*` (trừ đặt thanh viên D4), cubit Lãi gộp / NCC, `CostStrip`.
- SQL chỉ thêm migration D1; **không** sửa migration đã áp. `supabase db push` do người dùng chạy.
- Sửa widget dùng chung (`WarehouseMobileSwitch`, `InventoryDialogFrame.titleSpan`) thì chạy lại **không** `--update-goldens`: `t7f1_golden_test.dart` … `t7f10_golden_test.dart`, `reports_golden_test.dart` (đã bỏ 5 ca — B11) — ảnh cũ không đổi.
- Ô nhập thật: ô tìm NXT web = `WarehouseWebSearchField(width: 260)` (cao 40 sẵn — `warehouse_web_search_field.dart:34`); ô tìm iPhone = `TextField` vẽ theo `.t7nxm-search`; ô ngày thả xuống web = `TextField` gõ `dd/mm/yyyy` + icon lịch mở `showDatePicker`; dòng ngày sheet iPhone bấm mở `showDatePicker`.

## Quyết định

| # | Quyết định | Nguồn |
|---|---|---|
| Q1 | **Route** (`reports_routes.dart`): (a) `/warehouse/reports/stock` → `pageBuilder: (c, s) => WarehouseTabPage(key: s.pageKey, name: 'warehouse.reports', child: _withRepository(repository, StockReportPage(initialPeriod: _periodOf(s), onBack: …)))` (khuôn `costing_routes.dart:41-64`). (b) `:productId` giữ `builder`; truyền `initialName: s.extra is String ? s.extra as String : null` (tiêu đề lúc tải — Q7a). NXT mở thẻ kho: `push('/warehouse/reports/stock/<id>?from&to', extra: row.name)` (web + iPhone); Chi tiết tồn F2 (`stock_detail_page.dart:139`) thêm `extra: detail.name`. (c) `/warehouse/movements/:movementId` → `pageBuilder: InventorySubroutePage<void>(key: s.pageKey, name: 'warehouse.movements.detail', maxWidth: 640 /* movement-web.js:15 */, topInset: 72 /* shell.css:112 (16) + .t7cs-d 56 — t7.css:1428 */, centerWithinBounds: true, background: c.vColors.surface, shadow: [e4], child: MovementDetailPage(...))` — cùng khuôn `costing/runs/:runId/result`; đo đỉnh hộp trên ảnh `proto-movement__sale-1280` (≈ y 146), lệch > 2 px thì chỉnh `topInset` và ghi lại. (d) Mở thẳng URL biến động khổ rộng ⇒ hộp trên nền trống (route cấp cao nhất, go_router không dựng trang nào bên dưới — khác route kết quả F7 / F8 nằm trong route tab); "Đóng" / × → `canPop ? pop : go('/warehouse/reports/stock')`. (e) Quay lại: NXT iPhone ← "Quay về Kho" → `canPop ? pop : go('/warehouse')` (giữ `onBack`); thẻ kho crumb / ← → D6; biến động iPhone ← → như (d). (f) Dòng sổ sáng khi hộp mở: `StockCardWide` giữ `String? _openMovementId` — gán khi bấm, `await context.push(...)` trả về thì xoá. (g) `WarehouseHubRoutes` `area/history` → `/warehouse/reports/stock` giữ | `main.js:182-194`, F8 Q1 |
| Q2 | **Hàm thuần** `logic/reports/report_view.dart`: (a) `bool stockReportRowIdle(StockReportRow r)` → `r.inQty == 0 && r.outQty == 0`; `int stockReportMovedCount(List<StockReportRow>)` → số dòng không idle. (b) `String? closingDeltaText(StockReportRow r)` → `d = closing − opening`; `0` ⇒ `null`; khác ⇒ `signedQty(d)`. (c) `String reportAsOfShort(ReportPeriod p, DateTime asOf, DateTime today)` → D3 (`p.includesToday(today)` ⇒ `HH:mm`, khác ⇒ `dd/MM`; giờ máy như `asOfText`). (d) `bool stockCardShowsValue(StockCard c, {String? lotId})` → `lotId == null && c.rows.isNotEmpty` (B8, D2) — **không** dựa vào `closingValue == null`: lọc lô (null theo thiết kế) ⇒ bỏ ô; che số (`financialMasked`, null do quyền) ⇒ **giữ ô, hiện "—"** theo Thiết kế chung F1 (web và iPhone). (e) `num stockCardAllLotsQty(List<StockCardLot>)` → tổng `closingQty` (viên / chip "Tất cả lô"). (f) `String stockCardEdgeLabel(String head, DateTime d)` → `'$head · dd/MM/yyyy'` (web: "Tồn đầu kỳ · 01/11/2026" với `from`, "Tồn cuối kỳ · 30/11/2026" với `to`). (g) `String movementTitle(MovementDetail m)` → `'${movementLabel(m.movementKind, m.intentType, m.reason)} ${m.source.docCode}'`; `String movementProductLine(MovementDetail m)` → `m.lotCode` có (và `product.isLotTracked`) ⇒ `'${name} · Lô ${lot}'`, không ⇒ `name`. (h) `String movementChangeText(MovementDetail m)` → `0` ⇒ `'Tồn không đổi'`; `< 0` ⇒ `'Tồn giảm ${formatQuantity(|d|)} ${uom}'`; `> 0` ⇒ `'Tồn tăng …'`; `String movementBalanceText(m)` → `'Số dư sau biến động: ${formatQuantity(after)} ${uom}'`. (i) `({double keep, double change}) movementMeter(num before, num after)` → `max = max(before, after)`, `0` ⇒ 1; `keep = round(min / max * 100) / 100`; `change = 1 − keep` (`report.js:280-281`). (j) `String movementSignedWithUom(m)` → `'${signedQty(d)} ${uom}'` (`0` ⇒ `'0 ${uom}'`) | `report-web.js`, `stock-card-web.js`, `movement-web.js`, `report.js` |
| Q3 | **Web NXT** `presentation/reports/stock_report_wide.dart` (`StockReportWide`) — một `WarehouseWebCard` (`.t7hw-card`): (a) **hàng công cụ** `.t7k-tool` (đệm 12/16, `Row(spaceBetween, khe 16)`): `WarehouseSegmented(items: [('Nhập – xuất – tồn'), ('Lãi gộp'), ('Nhập hàng theo NCC')] không số, selected: 0, onSelected: D4)` \| `Row(khe 12)` (`.t7rr-right`): `ReportPeriodButton` (Q4) + ô tìm `WarehouseWebSearchField(width: 260, hint: 'Tìm sản phẩm', showShortcut: chữ rỗng /* <kbd>/</kbd> */, onClear)` — ẩn ô tìm ở ca `error` và `empty`. (b) **dòng phụ** `.t7rr-sub` (đệm 0/16/10, 12/18 `textSecondary` w400) chỉ ở ca `loading` (khoảng ngày), `error` (khoảng ngày — B13), `empty` / `search-empty` (`'${range} · Số liệu đến ${asOfText(asOf)}'`). Ca có dòng: không dòng phụ, thay bằng (c). (c) **dải 4 số** `.t7cr1-strip.t7nx1-s` (lề 0/16/12; viền 1 `borderDefault` bo 12 nền `surface`; 4 ô bằng nhau, vạch dọc 1 giữa ô; ô đệm 14/20 khe 2; nhãn 12 w600 `textSecondary`; số mono **16**/30 w600 không xuống dòng — `t7.css:1511` đè cỡ 20 của `:1384`): Kỳ = `reportPeriodRange`; Sản phẩm có biến động = `'$moved / $total'`; Tổng giá trị cuối kỳ = `moneyWithSpace(total)` (`null` ⇒ "—"); Số liệu đến = `asOfText(asOf)`. Widget `ReportStatStrip` (Q11a). (d) **bảng** `.t7sw-table.t7rr-table.t7nx1-t` (tràn hết thẻ): **tầng 1** `.t7nx1-g`: ô nền `background`, vạch trên 1, đệm trên 8 dưới 4 ngang 12, chữ 11 hoa w700 `textMuted` giãn .02em canh giữa; "SỐ LƯỢNG" trải `nQty` cột (4, +1 nếu `showAvailable`) vạch dưới **2** `borderDefault`; "GIÁ TRỊ" (nếu `!financialMasked`) không vạch dưới; ô đầu / cuối trống. **Tầng 2**: cao 40 đệm 0/12 nền `background` vạch trên / dưới 1, 12/18 w700 `textSecondary` không xuống dòng; cột số canh phải; cột đầu đệm trái 16: Sản phẩm · Đầu kỳ · Nhập · Xuất · Cuối kỳ · (Khả dụng) · (Cuối kỳ — nhóm Giá trị) · (chevron 32). **Dòng** cao tối thiểu 56 đệm 8/12 vạch dưới 1, chữ 14 `textPrimary`: Sản phẩm `Column` (tên w600 cao 20; "mã · đvt" 12/16 `textSecondary`); Đầu kỳ mono; Nhập mono `textBrand` "+n" hoặc "—" (cả "—" cũng `textBrand` — `td.t7nx-in`); Xuất mono `danger` "−n" / "—"; Cuối kỳ `Column(crossEnd)`: số mono **w700** + (Q2b) 11 `textBrand` (tăng) / `danger` (giảm); Khả dụng mono (`null` "—"); Giá trị `moneyWithSpace` (`null` "—"); chevron `VIcons.chevronRight` 18 `textMuted`. Dòng idle (Q2a): mọi ô `textMuted` — kể cả "—" ở Nhập / Xuất và số Cuối kỳ (`.t7nx1-t tr.is-idle td` độ ưu tiên (0,2,2) thắng `td.t7nx-in` (0,2,1)); tên `textSecondary` (`t7.css:1515`); "mã · đvt" giữ `textSecondary` (`.t7sw-name small`). Hover nền `background`, con trỏ tay; bấm → mở thẻ kho (Q1b). (e) **chân** `.t7rr-foot` (đệm 12/16, `spaceBetween` khe 16, 13 `textSecondary`): "Không cộng các số lượng khác đơn vị thành một tổng giả." \| "Tổng giá trị cuối kỳ" + 8 + số mono 15 w700 `textPrimary` (`null` ⇒ "—"). (f) **ca khác**: `loading` → (a) có ô tìm + (b) + bảng **một tầng** (tiêu đề như tầng 2) + 6 dòng khung xương (tên 160×14 bo 4, số 50×14 bo 4, ô chevron trống); `error` → (a) không ô tìm + (b) + `WarehouseNoResult`-khuôn `.t7sw-none` (đệm 48/16, vạch trên 1, khe 4; tiêu đề 16/24 w700 "Không tải được báo cáo nhập – xuất – tồn."; mô tả 14 `textSecondary` lề dưới 12 "Kiểm tra kết nối rồi thử lại."; `VButton(variant: secondary, 'Thử lại')`) — kiểm `WarehouseNoResult` khớp `.t7sw-none` (`t7.css:630-632`), khớp thì dùng, lệch thì tham số hoá; `empty` (không tìm, không dòng) → (a) không ô tìm + (b) + none "Không có biến động trong kỳ" / "Đổi khoảng ngày hoặc sản phẩm để xem dữ liệu khác." / "Xem tháng trước" (→ `setPeriod(ReportPeriod.lastMonth(today))`); `search-empty` → (a) ô tìm giữ chữ + nút × + (b) + none … "Xem tất cả" (→ xoá ô tìm + `search('')`) | `report-web.js:20-59`, `t7.css:608-632, 1058, 1121-1128, 1382-1384, 1511-1515, 1532` |
| Q4 | **Web Chọn kỳ** `presentation/reports/report_period_dropdown.dart`: (a) `ReportPeriodButton({required ReportPeriod period, required DateTime today, required ValueChanged<ReportPeriod> onChanged})` — nút `.t7rr-period`: `VButton` secondary cao 40 khe 6, `VIcons.calendar` 16 + nhãn `reportPeriodLabel` + `VIcons.chevronDown` 16; đang mở ⇒ viền `primary` + vòng 3 `surfaceBrand` (`t7.css:1518`). (b) Thả xuống `.t7nxp.t7nxp1`: `OverlayPortal` + `CompositedTransformFollower` (khuôn `inventory_filter_dropdown.dart`), neo **mép phải** nút, cách dưới 6; rộng 320 (Tùy chọn mở: 360); đệm 6, nền `surface`, viền 1 `borderDefault`, **bo 12**, bóng `0 12 32 rgba(16,24,40,.14)` — **không** dùng `InventoryDropdownPanel` (bo 10, bóng khác). Dòng `li` đệm 10/12 bo 8, `Row(spaceBetween)`: `Column`: nhãn 13 w600 `textPrimary` + phụ 12 `textSecondary` (Tháng này / Tháng trước: khoảng ngày **mono**; Tùy chọn: "Chọn từ ngày – đến ngày" sans). Dòng đang chọn (`kindOf`) nền `surfaceBrand` + `VIcons.check` `primary`. "Tùy chọn" lề trên 4 vạch trên 1, `VIcons.chevronRight` `textSecondary` (mở: `chevronDown`, nền `surfaceBrand`, bo 8 8 0 0). Chọn Tháng này / Tháng trước ⇒ `onChanged` + đóng (không "Quay lại"). (c) Khối Tùy chọn `.t7nxp-cust` (đệm 10/12/8, khe 10): lưới 2 cột khe 8: mỗi ô `Column(khe 4)`: nhãn 12 ("Từ ngày" / "Đến ngày") + ô `.t7-input` (cao 44 — khuôn `_Field` F9) chữ sans 14/22 w500 (`.t7-input input`, `t7.css:84` — Review R4c; plan cũ ghi mono là sai), `VIcons.calendar` phải lề phải 8 `textSecondary` (bấm mở `showDatePicker`); giá trị đầu = kỳ hiện tại; lỗi (`customRangeError`) ⇒ viền ô **Đến ngày** `danger` + câu `.t7-error` 12 `danger` lề trên −4; chân `Row(end, khe 8)`: `VButton(size: small, variant: secondary, 'Quay lại')` (gập khối) \| `VButton(size: small, 'Áp dụng')` (tắt khi lỗi) ⇒ `onChanged` + đóng. (d) Esc / bấm ngoài ⇒ đóng. Dùng ở NXT web và Thẻ kho web (`headTrailing`) | `report-web.js:13-25`, `t7.css:1518-1524` |
| Q5 | **iPhone sheet Chọn kỳ** `presentation/reports/report_period_sheet_narrow.dart` `Future<ReportPeriod?> showReportPeriodSheetNarrow(BuildContext, {required ReportPeriod current, required DateTime today})` qua `showInventoryCanvasSheet` (nền `background`, tay nắm): (a) đầu `.t7pkm-head` (đệm 4/16/12, `Row(spaceBetween, khe 12)`): "Chọn kỳ" 20/26 w700 + "Báo cáo tính theo khoảng ngày này" 13/18 `textSecondary` lề trên 2 \| nút × tròn 36 nền `VColors.neutral200` `VIcons.close` 18 `textSecondary` (lề −4/−8/0/0). (b) thân đệm 0/16: nhóm `.t7pkm-group` (viền 1, bo 12, nền `surface`; dòng cao tối thiểu 52 đệm 8/12/8/16 khe 10, vạch giữa thụt trái 16): `Column(khe 2)`: nhãn 15 w600 + khoảng ngày mono 12 `textSecondary` (Tùy chọn không phụ); chọn ⇒ `VIcons.check` 20 `textBrand`. Bấm Tháng này / Tháng trước ⇒ `pop(period)`. (c) Tùy chọn ⇒ nhóm thứ hai (khe theo ảnh — B14): "Từ ngày" / "Đến ngày" chữ 14 `textPrimary` giãn, giá trị mono 15 w600, `VIcons.chevronRight` 18 `textMuted`; bấm ⇒ `showDatePicker`; lỗi ⇒ viền nhóm `danger`, giá trị Đến ngày `danger`, câu 12/16 `danger` lề 6/4/0 "Ngày bắt đầu phải trước ngày kết thúc". Đáy `.t7pkm-act` đệm 16/16/0 + `SafeArea`: `VButton('Áp dụng', full)` (tắt khi lỗi) ⇒ `pop`. (d) Mở từ NXT + Thẻ kho iPhone | `report.js:64-78`, `t7.css:2472-2492` |
| Q6 | **iPhone NXT** `stock_report_narrow.dart` (`StockReportNarrow`): `Scaffold(background)`, `VAppBar('Báo cáo', leading: ← 'Quay về Kho')`; `WarehouseMobileSwitch(items: 3 nhãn, selected: 0, joined: true /* .t7msw không kề .t7-scroll ⇒ đệm dưới 2, không vạch — t7.css:2739, 2743 */, onSelected: D4)`. (a) **dải trên** `.t7nxm-top` (đệm 8/16/12, khe 10, nền `surface`, vạch dưới 1): `Row(khe 10)`: nút kỳ viên `.t7nxm-period` (cao 34 đệm 0/10 viền 1 `borderDefault` bo 17 nền `surface`; `VIcons.calendar` 16 `textSecondary` + nhãn 13 w600 `textPrimary` + `chevronDown` 16; khe 6) → Q5 \| `'${range} · đến ${reportAsOfShort}'` 12/16 `textSecondary` (co dòng); ô tìm `.t7nxm-search` (cao 40 đệm 0/12 bo 10 nền `VColors.neutral150`, `VIcons.search` 18 `textMuted`, khe 8, `TextField` 14 gợi ý "Tìm sản phẩm" `textMuted`; có chữ ⇒ nút × 28 `textMuted` lề phải −6) — ẩn ở ca `empty`. (b) **cuộn** `.t7nxm-scroll` (đệm 16/16/24, nền `background`): dải `.t7nxm-strip` (lề dưới 12, viền 1 bo 12 nền `surface`; cột 0.8 / 0.9 / 1.5 fr (giữ cả khi che số — ô giá trị "—"); ô đệm 10/12 khe 2; dt 12 `textSecondary` không xuống dòng; dd mono 17/24 w700 không xuống dòng): Sản phẩm = số dòng; Có biến động = Q2a; Giá trị cuối kỳ = tiền không cách. Nhóm `.t7nxm-group` (viền 1 bo 12 nền `surface`; dòng cao tối thiểu 58 đệm 10/8/10/16 khe 10, vạch giữa thụt 16; bấm → thẻ kho): trái `Expanded(Column(khe 3))`: tên 15/20 w600; hàng mono 12 khe 8: "Đầu n" `textSecondary` · "+in" (`in > 0` ⇒ `success` w600, `0` ⇒ `textMuted`) · "−out" (`danger` w600 / `textMuted`); phải `Column(crossEnd, khe 2)`: số mono 15 w700 + " " + đvt sans 12 w500 `textSecondary`; giá trị mono 12 `textSecondary` (null ⇒ "—"); `VIcons.chevronRight` 18 `textMuted`. Câu `.t7nxm-foot` (lề 10/4/0, 12/16 `textMuted`) "Không cộng các số lượng khác đơn vị thành một tổng giả." (c) **ca khác**: `empty` / `search-empty` → khối `.t7nxm-empty` (đệm 32/8) `InventoryEmpty('Không có biến động trong kỳ', 'Đổi khoảng ngày hoặc sản phẩm để xem dữ liệu khác.', 'Xem tháng trước' / 'Xem tất cả')` thay dải + nhóm; `loading` → không dải trên, thanh viên **không** `joined` + cuộn đệm 16 `InventoryLoading([search, row, row, row])`; `error` → thanh viên không `joined` + giữa `InventoryEmpty('Không tải được báo cáo nhập – xuất – tồn.', 'Kiểm tra kết nối rồi thử lại.', 'Thử lại')` (`report.js:146`) | `report.js:115-146`, `t7.css:2439-2470, 2739-2743` |
| Q7 | **Web Thẻ kho** `stock_card_wide.dart` (`StockCardWide`) trong `InventoryFlowPage(crumb: D6, title: 'Thẻ kho · ${name}', subtitle: ready ? '${code} · ${uom} · ${range} · Số liệu đến ${asOfText(asOf)}' : null, width: null /* .t7rn-wrap--wide */, headTrailing: ReportPeriodButton)`: (a) `name` = `data.product.name`, đang tải / lỗi ⇒ `initialName` (Q1b), không có ⇒ "Thẻ kho". (b) Thân một `WarehouseWebCard`: **hàng công cụ** `.t7k-tool` (đệm 12/16): sản phẩm theo lô ⇒ `WarehouseSegmented(items: [('Tất cả lô', Q2e), …lots.map(('Lô ${lotCode}', closingQty))], selected: theo lotId, onSelected: cubit.selectLot)` — `WarehouseSegment.count` là `int?` (`warehouse_segmented.dart:8`) còn `closingQty` là `num`: truyền `q.toInt()` khi `q == q.truncate()`, số lẻ thì ghép vào `label` (`'Lô X · 2,5'`) và `count: null`; **không** đổi kiểu `WarehouseSegment` (ảnh F1–F10) (số viên 12 `textSecondary` lề trái 6 — `t7.css:1530`); không theo lô ⇒ `.t7kc-nolot` `Row(khe 8)`: `VIcons.info` 16 + "Sản phẩm không quản lý theo lô." 13 `textSecondary`. (c) **dải** `.t7cr1-strip.t7kc-s` (lề 0/16/12; ô bằng nhau 4 hoặc 5 — Q2d; nhãn "Đầu kỳ (${uom})", "Nhập (${uom})", "Xuất (${uom})", "Cuối kỳ (${uom})", "Giá trị cuối kỳ (đ)" 12 w600 `textSecondary`; số mono **18**/30 w600 không xuống dòng — `t7.css:1527`): Nhập "+n" / "0" màu `textBrand` (cả "0"); Xuất "−n" / "0" `danger`; Giá trị `moneyWithSpace`. (d) **sổ** `.t7sw-table.t7sw-table--click.t7kc-t` (`t7.css:609-610` — bài học F10 R2: ô tiêu đề cao 40 đệm 0/12, 12/18 w700; ô thân **cao tối thiểu 56** đệm 8/12 căn giữa dọc, chữ 14 — kể cả dòng Tồn đầu / cuối kỳ; cột đầu đệm trái 16 `:1528`): cột Ngày · Chứng từ · Diễn giải · (Lô — chỉ theo lô) · Nhập · Xuất · Tồn · chevron; cột đầu đệm trái 16; dòng **Tồn đầu kỳ** / **Tồn cuối kỳ** `.t7kc-edge` (nền `background`, w700): ô nhãn trải đến trước cột Tồn, chữ Q2f; Tồn mono; ô chevron trống; không bấm. Dòng biến động: ngày mono `dd/MM/yyyy`; chứng từ mono; Diễn giải `Column`: `movementLabel` w600 cao 20 (`.t7vl-b`) + người làm 12/16 `textSecondary` (`.t7vl-s`); Lô mono (`null` "—"); Nhập mono `textBrand` "+n" (âm ⇒ trống); Xuất mono `danger` "−n"; Tồn mono **w700**; chevron. Dòng đang mở hộp (Q1f) nền `surfaceBrand`; hover nền `background`; bấm → `push('/warehouse/movements/${movementId}')`. (e) Không dòng ⇒ `.t7sw-none` "Không có biến động trong kỳ" / "Đổi khoảng ngày hoặc sản phẩm để xem dữ liệu khác." / lọc lô ⇒ "Xem tất cả" (`selectLot(null)`), không ⇒ "Xem tháng trước". (f) `loading` → thẻ `.t7pf-sk` (đệm 20 khe 12): khung xương 40 bo 8 rộng 40% · 64 bo 10 · 220 bo 8; `error`/`denied` → `InventoryCenterCard(VIcons.error, danger, 'Không tải được thẻ kho.', 'Kiểm tra kết nối rồi thử lại.' / message, 'Thử lại')` (`.t7sd-center`) | `stock-card-web.js`, `t7.css:684-686, 1058, 1104-1105, 1382-1384, 1466, 1527-1535` |
| Q8 | **iPhone Thẻ kho** `stock_card_narrow.dart` (`StockCardNarrow`): `Scaffold(background)`, `VAppBar('Thẻ kho', subtitle: '${name} · ${code} · ${uom}', leading ←)`. (a) **dải trên** `.t7skm-top` như Q6a (nút kỳ viên + `'${range} · đến ${reportAsOfShort}'`), dòng hai: theo lô ⇒ chip `.t7skm-chips` (cuộn ngang khe 6; chip cao 32 đệm 0/12 viền 1 `borderDefault` bo 16 nền `surface`, 13 w600 `textSecondary`, số w600 `textMuted` lề trái 2 — "Tất cả lô **85**"; chọn: viền + nền `textPrimary`, chữ `textInverse`, số cùng màu chữ opacity .7); không lô ⇒ "Sản phẩm không quản lý theo lô." 13/18 `textSecondary`. (b) **cuộn** đệm 16/16/24 nền `background`: dải `.t7skm-strip` 4 ô bằng nhau (viền 1, bo 12 12 0 0; Q2d sai ⇒ bo 12 + lề dưới 16 — `.is-solo`; ô đệm 10/12 khe 2; dt 12 `textSecondary`; dd mono 17/24 w700 `textPrimary`; Nhập ≠ 0 ⇒ "+n" `success`, Xuất ≠ 0 ⇒ "−n" `danger`, bằng 0 ⇒ "0" `textPrimary`); dòng Giá trị `.t7skm-val` (Q2d đúng; đệm 10/12, viền 1 trừ trên, bo 0 0 12 12, nền `VColors.neutral100`, 13 `textSecondary` "Giá trị cuối kỳ" \| mono 15 w700 `textPrimary` tiền không cách; lề dưới 16). (c) nhóm `.t7skm-group` (viền 1 bo 12 nền `surface`, vạch thụt 16): dòng **Tồn đầu kỳ** / **Tồn cuối kỳ** `.t7skm-edge` (cao tối thiểu 44, `spaceBetween`, đệm 0/16, nền `VColors.neutral100`, 13 w600 `textSecondary`; số mono 15 **w700** `textPrimary` "85 hộp"; không bấm); dòng biến động (cao tối thiểu 56 đệm 10/8/10/16 khe 10): `Expanded(Column(khe 1))`: `movementLabel` 15/20 w600; "<mono dd/MM> · <chứng từ>" 12/16 `textSecondary`; "Lô X · <người>" (bỏ phần rỗng) 12/16 `textSecondary` \| `Column(crossEnd, khe 2)`: `signedQty` mono 16 w700 (`success` / `danger`) + "Tồn n" mono 12 `textSecondary` \| `chevronRight` 18 `textMuted`; bấm → `push` biến động. (d) Không dòng ⇒ dải `.is-solo` + `.t7skm-empty` (đệm 24/8) `InventoryEmpty(…, lô ? 'Xem tất cả' : 'Xem tháng trước')`. (e) `loading` / `error` / `denied` **giữ khung cũ** (`report.js:234-238` rơi về `page()`): `VAppBar('Thẻ kho')` không phụ đề, thân đệm 16: `ReportPeriodBar` (không "Số liệu đến" khi tải) + 12 + `InventoryLoading([search, card, row, row])` / `InventoryEmpty('Không tải được thẻ kho.', 'Kiểm tra kết nối rồi thử lại.' / message, 'Thử lại')` — đối chiếu `proto-stock-card__{loading,error}-390` | `report.js:201-238`, `t7.css:2494-2529` |
| Q9 | **Web hộp Chi tiết biến động** `movement_detail_dialog.dart` (`MovementDetailDialog`): `InventoryDialogFrame(width: 640, leading: InventoryIconBox(icon: out ? VIcons.receipt : VIcons.inventory, tone: out ? danger : brand /* .t7hw-ic mặc định = surfaceBrand + primary */), title: movementTitle(m), titleSpan: TextSpan(label + ' ' + TextSpan(docCode, mono)) 18 w700 (Q11g), subtitle: Q2g 13 `textSecondary`, showClose: true, footer: [Spacer, VButton(secondary, 'Đóng'), if (route != null) VButton('Mở phiếu gốc')])` — đầu canh trên (`.t7cs-d .t7cp-h`); thân `.t7cp-b` (đệm 10/24/20, khe 10, giãn ngang): (a) **khối Trước → Sau** `.t7mv-hero` (nền `background`, bo 12, đệm 16/20; lưới `1fr auto 1fr` khe 12 canh giữa): trái `Column`: "Trước" 12 `textSecondary` + số mono 32/38 w700; giữa `Column(khe 2)`: viên (đệm 2/10, bo 999, nền `surface`, mono 13 w700 `danger`/`textBrand`) Q2j + `VIcons.chevronRight` 20 `textMuted`; phải `Column(crossEnd)` "Sau" + số; hàng dưới trải 3 cột, lề trên −6, 12 `textSecondary` canh giữa: `'${uom}'` + (lô ? `' · Lô ${lot}'`). (b) nhãn mục "NGUỒN" (`.t7cp-cap`: lề trên 8, 12 w700 `textSecondary` hoa). (c) **3 mốc ngang** `.t7mv-h` (lề trên −4; 3 cột bằng nhau khe 8; mỗi mốc đệm trên 30 khe 2; tròn 24 nền `surfaceBrand` icon 14 `textBrand` ở góc trên trái; nối mốc: vạch 2 `borderDefault` từ trái 30 đến phải 4 ở y 12, trừ mốc cuối): (`VIcons.success`, docCode, "Giao dịch nguồn được hoàn tất") · (`VIcons.info`, "Đã ghi nhận kho", `asOfText(recordedAt)`) · (`VIcons.edit`, Q2h, Q2h balance); chữ đậm 13 w600, phụ 12 `textSecondary`. (d) **dl** `.t7cs-dl.t7pd-dl` (13; lưới `auto 1fr`; dt `textSecondary` đệm phải 16; dd w600 **canh trái** — `t7.css:1488` đè `:1430`; mỗi dòng đệm 9/0 vạch dưới 1 **gạch đứt** `borderDefault`, dòng cuối không vạch): Ngày nghiệp vụ (mono `dd/MM/yyyy`) · Ngày ghi nhận (mono `asOfText`) · Người thực hiện · Tác động giá trị (mono `signedMoney`, `null` ⇒ bỏ dòng). (e) `loading` → `InventoryDialogFrame(leading: InventoryIconBox(VIcons.receipt, brand), title: 'Chi tiết biến động', body: khung xương 96 bo 12 · 60 bo 8 · 120 bo 8, footer: [Spacer, VButton(secondary, 'Đóng')])`; `error`/`denied` → `(InventoryIconBox(VIcons.error, danger), title: 'Không tải được chi tiết biến động.', subtitle: 'Kiểm tra kết nối rồi thử lại.' / message, body: null, footer: [Spacer, VButton(secondary, 'Đóng'), VButton('Thử lại')])` | `movement-web.js`, `t7.css:1399-1405, 1428-1431, 1484, 1488, 1536-1540` |
| Q10 | **iPhone Chi tiết biến động** `movement_detail_narrow.dart` (`MovementDetailNarrow`): `Scaffold(background)`, `VAppBar('Chi tiết biến động', leading ←)`, cuộn `.t7mvm-scroll` (đệm 16/16/24): (a) **thẻ** `.t7mvm-card` (đệm 16, viền 1, bo **16**, nền `surface`, lề dưới 16): `Row(spaceBetween, crossStart, khe 12)`: `Column(khe 2)`: `movementLabel` 18/24 w700 + chứng từ mono 12 `textSecondary` \| Q2j mono 20 w700 (`danger` giảm / `success` tăng); **thanh** `.t7mvm-meter` (cao 10, lề trên 16, bo 5, nền `VColors.neutral150`): phần giữ (Q2i `keep`) nền `primary` + phần đổi kẻ sọc 45° (vạch 4 / trống 4, màu `danger` / `success`, opacity .45) — `MovementMeterPainter` (Q11b); hàng mốc (lề trên 8, 13 `textSecondary`, `spaceBetween`): "Trước " + mono **w700** `textPrimary` n \| "Sau " + mono w700 "n đvt". (b) **nhóm** `.t7mvm-group` (viền 1 bo 12 nền `surface`; dòng cao tối thiểu 46 đệm 0/16 `spaceBetween` khe 12, vạch thụt 16): dt 14 `textSecondary` \| dd 14 w600 `textPrimary` canh phải: Sản phẩm · (Lô — theo lô và có lô, mono) · Ngày nghiệp vụ (mono) · Ghi nhận (mono `asOfText`) · Người thực hiện · (Tác động giá trị mono `signedMoney`). (c) **dòng mở phiếu** `.t7mvm-link` (`route != null`; lề trên 16, viền 1 bo 12 nền `surface`; dòng cao tối thiểu 56 đệm 8/8/8/16 khe 12): `VIcons.inventory` 20 `textBrand` · `Column(khe 2)`: "Mở phiếu gốc" 15 **w700** `textBrand` + "<chứng từ> · đã hoàn tất" mono 12 `textSecondary` · `chevronRight` 18 `textMuted`. Không thanh đáy. (d) `loading` → `VAppBar('Chi tiết biến động')` + đệm 16 `InventoryLoading([heading, card, card])`; `error`/`denied` → giữa `InventoryEmpty('Không tải được chi tiết biến động.', …, 'Thử lại')` | `report.js:273-297`, `t7.css:2531-2558` |
| Q11 | **Dùng chung**: (a) `ReportStatStrip` (`presentation/reports/widgets/report_stat_strip.dart`, `.t7cr1-strip`): `cells: List<ReportStatCell(label, value, Color? color)>`, `valueSize` (16 NXT / 18 thẻ kho), ô bằng nhau, vạch dọc giữa, lề 0/16/12; **không** đổi `CostStrip`. (b) `MovementMeterPainter` (`reports/widgets/movement_meter.dart`). (c) Icon `box` = `VIcons.inventory` có sẵn (Lucide `box`, `v_icons.dart:765-766`) — **không** sửa `c45_design_system`; mốc "hoàn tất" dùng `VIcons.success` có sẵn. (d) `WarehouseMobileSwitch.joined` (bool, mặc định `false` — giữ ảnh F8 / F9): `true` ⇒ đệm `16,10,16,2`, không vạch dưới. (e) `MovementSource.stocktakeSessionId` (`target.session_id`) + `route` STOCKTAKE ⇒ `/warehouse/stocktakes/$id/result` (D1); thêm trường vào `props` (`reports_models.dart:394`) để Equatable so được. (f) `classifyReportError` `denied` ⇒ `message: ex.userMessage()` (D5). (g) `InventoryDialogFrame.titleSpan` (`InlineSpan?`, mặc định `null` ⇒ vẽ `title` như cũ — ảnh F8 / F10 không đổi): `title` hiện là `String` (`inventory_dialog_frame.dart:22`), Q9 cần nhãn sans + chứng từ mono | — |
| Q12 | **Giữ hành vi**: debounce tìm 300 ms giữ danh sách cũ (`StockReportCubit.search`); đổi kỳ / lô gọi lại RPC; vé `_request` chống trả lời cũ; kỳ đọc từ `?from&to` (`ReportPeriod.fromQuery`); cột Khả dụng chỉ khi `showAvailable` (server) | `stock_report_cubit.dart`, `stock_card_cubit.dart` |
| Q13 | **Xoá / viết lại**: viết lại `stock_report_page.dart`, `stock_card_page.dart`, `movement_detail_page.dart` thành khung rẽ khổ; xoá `stock_card_strip.dart` (và phần `reports_ui.dart` chỉ 3 trang này dùng — `grep` trước, Lãi gộp / NCC còn dùng thì giữ); xoá 5 ca golden + ảnh (B11); viết lại `stock_report_page_test.dart`, `stock_card_page_test.dart`, `movement_detail_page_test.dart`, ca 055/056 trong `reports_flow_test.dart`; `report_period_sheet_test.dart` giữ | B5–B7, B11 |

## Ảnh

Nguồn: `specs/themes/theme-07/03.design/prototype/html/tools/proto-final/{iphone,web}/{stock-report,stock-card,movement}__*.png` **chụp 2026-12-15 09:31**, đã chép `img/T7-F11/` (42 ảnh). Task 0 chụp lại `stock-card__lot-filter` hai khổ (D2) và `stock-report__last-month-390` (D3). Cột Flutter: golden Task 9.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| stock-report__this-month | ![](img/T7-F11/proto-stock-report__this-month-390.png) | ![](img/T7-F11/flutter-stock-report__this-month-390.png) | ![](img/T7-F11/proto-stock-report__this-month-1280.png) | ![](img/T7-F11/flutter-stock-report__this-month-1280.png) |
| stock-report__last-month | ![](img/T7-F11/proto-stock-report__last-month-390.png) | ![](img/T7-F11/flutter-stock-report__last-month-390.png) | ![](img/T7-F11/proto-stock-report__last-month-1280.png) | ![](img/T7-F11/flutter-stock-report__last-month-1280.png) |
| stock-report__search-empty | ![](img/T7-F11/proto-stock-report__search-empty-390.png) | ![](img/T7-F11/flutter-stock-report__search-empty-390.png) | ![](img/T7-F11/proto-stock-report__search-empty-1280.png) | ![](img/T7-F11/flutter-stock-report__search-empty-1280.png) |
| stock-report__empty | ![](img/T7-F11/proto-stock-report__empty-390.png) | ![](img/T7-F11/flutter-stock-report__empty-390.png) | ![](img/T7-F11/proto-stock-report__empty-1280.png) | ![](img/T7-F11/flutter-stock-report__empty-1280.png) |
| stock-report__period-sheet | ![](img/T7-F11/proto-stock-report__period-sheet-390.png) | ![](img/T7-F11/flutter-stock-report__period-sheet-390.png) | ![](img/T7-F11/proto-stock-report__period-sheet-1280.png) | ![](img/T7-F11/flutter-stock-report__period-sheet-1280.png) |
| stock-report__period-custom | ![](img/T7-F11/proto-stock-report__period-custom-390.png) | ![](img/T7-F11/flutter-stock-report__period-custom-390.png) | ![](img/T7-F11/proto-stock-report__period-custom-1280.png) | ![](img/T7-F11/flutter-stock-report__period-custom-1280.png) |
| stock-report__period-error | ![](img/T7-F11/proto-stock-report__period-error-390.png) | ![](img/T7-F11/flutter-stock-report__period-error-390.png) | ![](img/T7-F11/proto-stock-report__period-error-1280.png) | ![](img/T7-F11/flutter-stock-report__period-error-1280.png) |
| stock-report__loading | ![](img/T7-F11/proto-stock-report__loading-390.png) | ![](img/T7-F11/flutter-stock-report__loading-390.png) | ![](img/T7-F11/proto-stock-report__loading-1280.png) | ![](img/T7-F11/flutter-stock-report__loading-1280.png) |
| stock-report__error | ![](img/T7-F11/proto-stock-report__error-390.png) | ![](img/T7-F11/flutter-stock-report__error-390.png) | ![](img/T7-F11/proto-stock-report__error-1280.png) | ![](img/T7-F11/flutter-stock-report__error-1280.png) |
| stock-card__lots | ![](img/T7-F11/proto-stock-card__lots-390.png) | ![](img/T7-F11/flutter-stock-card__lots-390.png) | ![](img/T7-F11/proto-stock-card__lots-1280.png) | ![](img/T7-F11/flutter-stock-card__lots-1280.png) |
| stock-card__lot-filter | ![](img/T7-F11/proto-stock-card__lot-filter-390.png) | ![](img/T7-F11/flutter-stock-card__lot-filter-390.png) | ![](img/T7-F11/proto-stock-card__lot-filter-1280.png) | ![](img/T7-F11/flutter-stock-card__lot-filter-1280.png) |
| stock-card__no-lot | ![](img/T7-F11/proto-stock-card__no-lot-390.png) | ![](img/T7-F11/flutter-stock-card__no-lot-390.png) | ![](img/T7-F11/proto-stock-card__no-lot-1280.png) | ![](img/T7-F11/flutter-stock-card__no-lot-1280.png) |
| stock-card__empty | ![](img/T7-F11/proto-stock-card__empty-390.png) | ![](img/T7-F11/flutter-stock-card__empty-390.png) | ![](img/T7-F11/proto-stock-card__empty-1280.png) | ![](img/T7-F11/flutter-stock-card__empty-1280.png) |
| stock-card__loading | ![](img/T7-F11/proto-stock-card__loading-390.png) | ![](img/T7-F11/flutter-stock-card__loading-390.png) | ![](img/T7-F11/proto-stock-card__loading-1280.png) | ![](img/T7-F11/flutter-stock-card__loading-1280.png) |
| stock-card__error | ![](img/T7-F11/proto-stock-card__error-390.png) | ![](img/T7-F11/flutter-stock-card__error-390.png) | ![](img/T7-F11/proto-stock-card__error-1280.png) | ![](img/T7-F11/flutter-stock-card__error-1280.png) |
| movement__sale | ![](img/T7-F11/proto-movement__sale-390.png) | ![](img/T7-F11/flutter-movement__sale-390.png) | ![](img/T7-F11/proto-movement__sale-1280.png) | ![](img/T7-F11/flutter-movement__sale-1280.png) |
| movement__count | ![](img/T7-F11/proto-movement__count-390.png) | ![](img/T7-F11/flutter-movement__count-390.png) | ![](img/T7-F11/proto-movement__count-1280.png) | ![](img/T7-F11/flutter-movement__count-1280.png) |
| movement__receipt | ![](img/T7-F11/proto-movement__receipt-390.png) | ![](img/T7-F11/flutter-movement__receipt-390.png) | ![](img/T7-F11/proto-movement__receipt-1280.png) | ![](img/T7-F11/flutter-movement__receipt-1280.png) |
| movement__no-lot | ![](img/T7-F11/proto-movement__no-lot-390.png) | ![](img/T7-F11/flutter-movement__no-lot-390.png) | ![](img/T7-F11/proto-movement__no-lot-1280.png) | ![](img/T7-F11/flutter-movement__no-lot-1280.png) |
| movement__loading | ![](img/T7-F11/proto-movement__loading-390.png) | ![](img/T7-F11/flutter-movement__loading-390.png) | ![](img/T7-F11/proto-movement__loading-1280.png) | ![](img/T7-F11/flutter-movement__loading-1280.png) |
| movement__error | ![](img/T7-F11/proto-movement__error-390.png) | ![](img/T7-F11/flutter-movement__error-390.png) | ![](img/T7-F11/proto-movement__error-1280.png) | ![](img/T7-F11/flutter-movement__error-1280.png) |

Ảnh thêm (không có proto): `flutter-stock-report__this-month-1024.png` (bảng 8 cột ở 1024 — cột không cắt chữ, dải 4 số không tràn), `flutter-stock-card__lots-1024.png`, `flutter-stock-report__period-dropdown-last-1280.png` (Tháng trước đang chọn). Ca `movement__count` web: nền Flutter là Thẻ kho Tylosin, proto là bảng NXT (B9) — chỉ so hộp.

### Đối chiếu ảnh

Đo lại 2026-12-15 (Review lần 2, sau khi sửa R1–R6) bằng mặt cắt dọc PNG (`scratchpad/tools/seg.py`: đoạn trắng / canvas theo một cột x). Ảnh proto iPhone có thanh trạng thái ⇒ mọi y của proto 390 lệch +31 so với Flutter; proto web có thanh bên 84 ⇒ nội dung lệch ngang +42 (golden T7 từ F6 không vẽ thanh bên / số trên tab). So **chiều cao từng khối**, không so y tuyệt đối.

| Cặp | Proto | Flutter | Ghi chú |
|---|---|---|---|
| `stock-report__this-month-1280` | tầng 1 tiêu đề 40 · tầng 2 39 · dòng 56 · dải số 80 | 40 · 38 · 56 · 79 | Tầng 1 trước là 31 (thiếu `th { height: 40 }`) — đã sửa. Mẫu số theo `data.js` (R1): SP-000066…, Khả dụng 120 / 3, Tylosin 1.029.000, RC 6.120.000; tổng 39.856.100 |
| `stock-report__last-month-1280` | tầng 39 / 39 · dòng 55–56 | 39 / 38 · 55 | Không cột Khả dụng |
| `stock-report__period-sheet-1280`, `period-error-1280` | như this-month | như this-month | Thả xuống 360 khi Tùy chọn mở; error: viền Đến ngày đỏ |
| `stock-report__period-custom-1280` | thả xuống 562→920 (358), ô ngày 44, chữ sans | 521→879 (358), ô 44, sans 14 | R4: nút + dải giữ "Tháng 12/2026" / "01/12 – 01/12/2026"; bỏ con trỏ khi chụp |
| `stock-report__search-empty-1280`, `empty-1280`, `error-1280` | khối trống 206 | 203 | ±3 |
| `stock-report__loading-1280` | tiêu đề 39 · 6 dòng 55 | 38 · 55 | |
| `stock-report__this-month-390` | dải 3 số 66 · dòng nhóm 63+1 | 66 · 64+1 | R3: "120 hộp" có khoảng trắng; trước là 62 / 61 |
| `stock-report__last-month-390` | dải 65 · dòng 63 | 65 · 64 | "đến 01/12" (D3) |
| `stock-report__search-empty-390`, `empty-390` | khối trống 93 + chữ 46 / 38 | 93 + 48 / 38 | ±2 |
| `stock-report__period-sheet-390` | dòng nhóm 60 / 59 / 51 | 60 / 60 / 52 | Trước 56 / 56 — đã sửa cao dòng. Tay nắm sheet (Material, `showInventoryCanvasSheet` dùng chung F7 / F9) cao hơn proto ~12: **không sửa** (đổi golden F7 / F9) |
| `stock-report__period-custom-390`, `period-error-390` | nhóm ngày 52 / 51 | 52 / 52 | Khe hai nhóm 0 (B14) |
| `stock-report__loading-390` | 44 · 12 · 64 ×3 | 44 · 12 · 64 ×3 | |
| `stock-report__error-390` | nút cách đầu khối 213 | 217 | ±4 |
| `stock-card__lots-1280` | hàng công cụ 65 · dải 78 · tiêu đề 39 · dòng 56 | 64 · 79 · 38 · 56 | |
| `stock-card__lot-filter-1280` | dải 4 ô 79 · dòng 55 | 79 · 55 | D2 |
| `stock-card__no-lot-1280` | công cụ 44 · dải 79 · dòng 55 | 43 · 79 · 55 | |
| `stock-card__empty-1280` | khối trống 206 | 203 | |
| `stock-card__loading-1280`, `error-1280` | khung 72 · 64 · 220 / thẻ 232 | 71 · 64 · 220 / 228 | |
| `stock-card__lots-390` | dải 65 · dòng Giá trị 43 · đầu / cuối kỳ 44 · dòng 73 | 65 · 43 · 44 · 73 | Dòng Giá trị trước 41, dải 62 — đã sửa |
| `stock-card__lot-filter-390`, `no-lot-390`, `empty-390` | dải 65 · đầu kỳ 44 · dòng 73 | 65 · 44 · 73 | |
| `stock-card__loading-390`, `error-390` | khung cũ (Q8e) | khớp ±2 | |
| `movement__sale/count/receipt/no-lot-1280` | hộp 640 đỉnh 146 · đáy 709 | 147 · 708 | R2: khối Trước → Sau 112 (proto 112), dl dòng 39, cột nhãn theo nhãn dài nhất. Trước: 153 / 702 |
| `movement__loading-1280` | 196 → 660 | 200 → 655 | |
| `movement__error-1280` | 357 → 498 (141) | 347 → 508 (161) | Lệch do `InventoryDialogFrame` dùng chung (đệm đầu khi `body: null`, chân 76 so với 72) — **không sửa** (đổi ảnh F8 / F10) |
| `movement__sale/count/receipt-390` | thẻ 77 · nhóm dòng 45–46 · dòng Mở phiếu gốc 61 | 75 · 46 · 61 | Dòng Mở phiếu gốc trước 57 — đã sửa |
| `movement__no-lot-390` | thẻ 77 · dòng 46 | 75 · 46 | Không dòng Lô |
| `movement__loading-390`, `error-390` | 24 · 12 · 96 / khối lỗi | khớp | |
| Ảnh thêm `stock-report__this-month-1024`, `stock-card__lots-1024`, `period-dropdown-last-1280` | — | chụp lại | Không có proto; Antigravity đã mở (không tràn / cắt chữ) |

## Bảng "Đang làm gì"

| Chỗ | Hiện tại | Sau F11 |
|---|---|---|
| `/warehouse/reports/stock` web | `VPageScaffold` "Báo cáo nhập – xuất – tồn" ngoài khung Kho, `ReportPeriodBar`, bảng `K7Table` | Tab "Báo cáo" trong `WarehouseWebFrame`: thẻ — nút viên + nút kỳ thả xuống + ô tìm, dải 4 số, bảng 2 tầng, chân (Q3, Q4) |
| `/warehouse/reports/stock` iPhone | `VPageScaffold`, `VListRow` | App bar "Báo cáo" + thanh viên + dải trắng + dải 3 số + nhóm iOS; sheet Chọn kỳ nhóm iOS (Q5, Q6) |
| `/warehouse/reports/stock/:id` web | `VPageScaffold` + chip + `StockCardStrip` + bảng | Trang luồng "‹ Kho · Báo cáo" rộng hết + thẻ (viên lô, dải 5 số, sổ) (Q7) |
| `/warehouse/reports/stock/:id` iPhone | Như web, `VListRow` | Chip lô đen, thẻ 4 ô + Giá trị, nhóm iOS (Q8) |
| `/warehouse/movements/:id` web | Trang 960 `K7Split` + thanh đáy | Hộp 640 trên Thẻ kho (dòng sáng) (Q1c, Q9) |
| `/warehouse/movements/:id` iPhone | Như web | Thẻ "Thanh tồn" + nhóm iOS + dòng "Mở phiếu gốc" (Q10) |
| SQL | Nguồn kiểm kê `target null` | `target.session_id` (D1) |
| Dùng chung | — | `ReportStatStrip`, `MovementMeterPainter`, `ReportPeriodButton`, `showReportPeriodSheetNarrow`, `InventoryDialogFrame.titleSpan`, `WarehouseMobileSwitch.joined` (Q11) |

## Review Focus

1. Tab "Báo cáo" web nằm trong khung Kho (thanh tab sáng "Báo cáo", không hiệu ứng chuyển trang); iPhone Home Kho thẻ Báo cáo mở NXT — Task 8 `reports_tab_in_frame_wide`, `hub_card_opens_report_narrow`.
2. Kỳ: chọn Tháng trước / Tùy chọn (web thả xuống, iPhone sheet) gọi lại RPC đúng `from/to`; ngày sai chặn Áp dụng; mở thẻ kho mang theo kỳ — Task 3, Task 8 `card_keeps_period`.
3. Thẻ kho → bấm dòng sổ → hộp 640 trên thẻ kho (dòng sáng), Đóng về thẻ kho (dòng hết sáng); "Mở phiếu gốc" kiểm kê mở kết quả F7 (D1) — Task 8 `movement_dialog_over_card_wide`, `open_stocktake_source`.
4. Lọc lô: dải 4 ô, không Giá trị (D2); không dòng ⇒ không Giá trị (B8) — Task 1, Task 6.
5. Màu nhập web xanh thương hiệu / iPhone xanh `success` (B4) — đối chiếu ảnh.
6. Golden F1–F10 không đổi (sửa `WarehouseMobileSwitch`, `InventoryDialogFrame`) — Task 2.

---

### Task 0: Mốc test + prototype + SQL (D1, D2, D3)

**Files:** Modify: `specs/themes/theme-07/03.design/prototype/html/app/stock-card-web.js`, `app/report.js`; Create: `supabase/migrations/20261215001_inventory_movement_source_stocktake.sql`; Modify: `supabase/tests/inventory_reports.sql`, `supabase/migrations/REGISTRY.yaml`, `apps/erp/test/features/inventory/data/reports_sql_contract_test.dart`

- [x] **Step 1:** mốc: `cd apps/erp && flutter test test/features/inventory/logic/reports test/features/inventory/presentation/reports test/features/inventory/data/reports` — ghi số đạt / lỗi sẵn vào Kết quả.
- [x] **Step 2 (D2):** `stock-card-web.js`: `cells` bỏ ô giá trị khi `lot` (điều kiện `staff || state === 'empty' || lot`), xoá biến `value` theo lô; `report.js:215` `showVal = … && !lot`, `:218` bỏ nhánh `lot ? 70 * 185000`, `:247` nhánh web cũ cũng bỏ khi `lot`.
- [x] **Step 3 (D3):** `report.js` thêm `asOfShort(p)` = `p === LAST_MONTH ? '01/12' : '09:41'` (kỳ chứa hôm nay ⇒ giờ) và dùng ở `:126` + `:212`.
- [x] **Step 4:** chụp lại bằng `node tools/capture.mjs` (theo README `tools/`) ca `stock-card__lot-filter` (iphone + web) và `stock-report__last-month` (iphone); chép đè `img/T7-F11/proto-…`; mở ảnh mới xác nhận (lot-filter: dải 4 ô, không dòng Giá trị; last-month iPhone: "đến 01/12").
- [x] **Step 5 (D1):** migration chép nguyên `20261119001_inventory_reports.sql:31-127` (`create or replace function inventory._movement_source …` kèm `grant`/`comment` nếu file gốc có ngay sau — `grep -n "_movement_source" 20261119001_inventory_reports.sql`), chỉ đổi `:120` thành `'target', jsonb_build_object('session_id', p_intent_id)`; chép **cả** `revoke all on function inventory._movement_source(uuid, text, uuid) from public, anon, authenticated;` (`:129`). Sửa `supabase/migrations/REGISTRY.yaml:338` `_movement_source:` → `20261215001_inventory_movement_source_stocktake.sql`. Test SQL `:482-489`: khẳng định `(v_det->'source'->'target'->>'session_id')::uuid = v_session`, đổi câu `raise` cho khớp. Thêm ca `movement_source_stocktake_has_session_id` vào `reports_sql_contract_test.dart` (đọc file `20261215001`: có `'session_id', p_intent_id` và `revoke all on function inventory._movement_source`); chạy cả file.
- [ ] **Step 6:** báo người dùng chạy `supabase db reset` (local) rồi `tools/db_check.sh --no-reset inventory_reports` — **không tự chạy** (memory "Không tự chạy DB"); ghi kết quả khi có.

### Task 1: Hàm thuần + dữ liệu (Q2, Q11e, Q11f)

**Files:** Create: `apps/erp/lib/features/inventory/logic/reports/report_view.dart`, `apps/erp/test/features/inventory/logic/reports/report_view_test.dart`; Modify: `data/reports/reports_models.dart` (`MovementSource`), `logic/reports/report_status.dart`, `test/features/inventory/data/reports/reports_models_test.dart`

- [x] **Step 1:** test đỏ trước: `idle_row`, `moved_count`, `closing_delta_signs` (+35 / −2 / null), `as_of_short_this_month_time` ("09:41"), `as_of_short_last_month_date` ("01/12"), `card_value_hidden_when_lot_or_empty` (closingValue null ⇒ false; rows rỗng ⇒ false), `all_lots_qty` (50 + 35 = 85), `edge_label`, `movement_title_count_expired` ("Hết hạn KK-261201-02"), `product_line_no_lot`, `change_text_three_ways`, `meter_keep` (68 → 55 ⇒ keep 0.81), `meter_zero_before` (0 → 30 ⇒ keep 0), `stocktake_source_route` (`target.session_id` ⇒ `/warehouse/stocktakes/<id>/result`; thiếu ⇒ null), `denied_message_from_exception`.
- [x] **Step 2:** viết code tới khi xanh; `flutter test test/features/inventory/logic/reports test/features/inventory/data/reports` → PASS.

### Task 2: Dùng chung (Q11a–d)

**Files:** Create: `presentation/reports/widgets/report_stat_strip.dart`, `presentation/reports/widgets/movement_meter.dart`; Modify: `presentation/hub/warehouse_mobile_switch.dart`, `presentation/patterns/inventory_dialog_frame.dart` (`titleSpan`); Test: `test/features/inventory/presentation/reports/widgets/report_stat_strip_test.dart`, `…/movement_meter_test.dart`, `test/features/inventory/presentation/hub/warehouse_mobile_switch_test.dart` (thêm ca `joined`)

- [x] **Step 1:** test: strip 4 / 5 ô bằng rộng, vạch giữa n−1; painter vẽ đủ phần keep (đo bằng `find.byType(CustomPaint)` + golden nhỏ); `joined` ⇒ đệm dưới 2, không `Border`.
- [x] **Step 2:** code (icon `box` dùng `VIcons.inventory` có sẵn — không sửa `c45_design_system`, B10).
- [x] **Step 3:** chạy lại **không** cờ: `flutter test test/features/inventory/presentation/golden test/features/inventory/presentation/hub` → ảnh F1–F10 không đổi.

### Task 3: Chọn kỳ hai khổ (Q4, Q5)

**Files:** Create: `presentation/reports/report_period_dropdown.dart`, `presentation/reports/report_period_sheet_narrow.dart`; Test: `…/reports/report_period_dropdown_test.dart`, `…/reports/report_period_sheet_narrow_test.dart`

- [x] **Step 1:** test: `dropdown_opens_under_button_right_aligned` (mép phải panel = mép phải nút ± 1, đỉnh = đáy nút + 6), `pick_last_month_applies_and_closes`, `custom_invalid_disables_apply` (20/11 > 10/11 ⇒ câu lỗi + Áp dụng tắt), `custom_apply`, `escape_closes`; sheet: `tap_this_month_pops`, `custom_shows_dates_group`, `custom_error_red_group`, `close_button_pops_null`.
- [x] **Step 2:** code → PASS.

### Task 4: Web NXT (Q3, Q1a)

**Files:** Create: `presentation/reports/stock_report_wide.dart`; Modify: `stock_report_page.dart`, `reports_routes.dart`; Test: `…/reports/stock_report_page_test.dart` (viết lại)

- [x] **Step 1:** test web (1280): `wide_in_warehouse_frame` (`find.byKey(Key('warehouse_tab_reports'))` sáng), `strip_four_cells` ("01/12 – 01/12/2026", "3 / 8", "39.856.100 đ", "01/12/2026 · 09:41"), `two_tier_header` ("SỐ LƯỢNG", "GIÁ TRỊ"), `available_only_this_month`, `in_out_signs_colors`, `idle_row_muted`, `closing_delta`, `row_tap_pushes_card_with_period_and_name`, `search_debounced`, `search_empty_view_all_clears`, `empty_shows_last_month_action`, `error_retry`, `segment_goes_gross_profit_keeps_period` (D4), `denied_renders_error_card` (D5).
- [x] **Step 2:** code → PASS.

### Task 5: iPhone NXT (Q6, D4)

**Files:** Create: `presentation/reports/stock_report_narrow.dart`; Modify: `stock_report_page.dart`, `gross_profit_page.dart`, `supplier_purchase_page.dart` (chỉ thêm `WarehouseMobileSwitch` khổ hẹp — D4); Test: `stock_report_page_test.dart` (ca 390), `gross_profit_page_test.dart`, `supplier_purchase_page_test.dart` (ca thanh viên)

- [x] **Step 1:** test 390: `narrow_appbar_bao_cao_switch_joined`, `strip_three_cells`, `io_line_colors` (+35 `success`, −0 `textMuted`), `value_dash_when_masked`, `period_pill_opens_sheet_narrow`, `as_of_short`, `empty_no_search`, `loading_switch_not_joined`, `switch_to_gross_profit_and_back` (D4).
- [x] **Step 2:** code → PASS; chạy lại `reports_golden_test.dart` không cờ — `GROSS_PROFIT_PRODUCT` / `SUPPLIER_PURCHASES` 390 **có đổi** do thanh viên D4 ⇒ cập nhật hai ảnh đó, ghi vào Kết quả (1280 không đổi).

### Task 6: Thẻ kho hai khổ (Q7, Q8, D2, D6)

**Files:** Create: `presentation/reports/stock_card_wide.dart`, `stock_card_narrow.dart`; Modify: `stock_card_page.dart`, `reports_routes.dart` (Q1b), `stock/stock_detail_page.dart:139` (`extra: name`); Delete: `stock_card_strip.dart` (sau `grep`); Test: `stock_card_page_test.dart` (viết lại)

- [x] **Step 1:** test 1280: `flow_page_crumb_bao_cao`, `crumb_ton_kho_when_from_stock` (D6 → `go('/warehouse/stock/<id>')`), `title_uses_initial_name_while_loading`, `lot_segments_with_counts` ("Tất cả lô 85", "Lô DH2509 50", "Lô DH2507 35"), `select_lot_reloads_and_drops_value_cell` (D2), `no_lot_sentence_no_lot_column`, `edge_rows_with_dates`, `row_tap_highlights_until_pop` (Q1f), `empty_view_all_when_lot`; 390: `chips_black_selected`, `strip_solo_when_no_value`, `edge_rows_neutral100`, `row_signed_colors_success_danger`, `loading_keeps_old_frame`.
- [x] **Step 2:** code → PASS.

### Task 7: Chi tiết biến động hai khổ (Q9, Q10, Q1c, D7)

**Files:** Create: `presentation/reports/movement_detail_dialog.dart`, `movement_detail_narrow.dart`; Modify: `movement_detail_page.dart`, `reports_routes.dart`; Test: `movement_detail_page_test.dart` (viết lại)

- [x] **Step 1:** test: dialog (bọc `InventorySubrouteScope(isDialog: true)`): `hero_before_after_pill` ("68", "−13 hộp", "55", "hộp · Lô DH2509"), `three_steps`, `dl_rows_value_dropped_when_null`, `open_source_hidden_when_route_null`, `open_source_pushes_route` (D7), `close_pops`, `loading_frame`, `error_retry`; narrow: `card_signed_qty_success_when_in`, `meter_painter_present`, `group_no_lot_row_when_untracked`, `link_row_opens_source`, `link_hidden_when_route_null`.
- [x] **Step 2:** code → PASS.

### Task 8: Route + luồng (Q1)

**Files:** Modify: `reports_routes.dart`; Test: `test/features/inventory/presentation/reports/reports_flow_test.dart` (viết lại ca 055/056)

- [x] **Step 1:** test với router thật (`app_router` + fake repo, khuôn F8 `costing_flow_test`): `reports_tab_in_frame_wide` (tab bấm → `/warehouse/reports/stock`, thanh tab còn, không transition), `hub_card_opens_report_narrow`, `card_keeps_period` (Tháng trước → dòng → URL có `from=2026-11-01&to=2026-11-30`), `movement_dialog_over_card_wide` (thẻ kho vẫn vẽ dưới hộp, dòng sáng; Đóng ⇒ hết sáng), `direct_movement_open_wide` (mở thẳng URL ⇒ có hộp; Đóng ⇒ `/warehouse/reports/stock`), `open_stocktake_source` (D1 ⇒ `/warehouse/stocktakes/<id>/result`; khổ rộng kiểm thêm `find.byType(StockCardWide)` và hộp biến động **vẫn còn** dưới hộp kết quả, `find.byType(StocktakeListWide)` không có), `open_receipt_source` (như trên với `/warehouse/receipts/<id>`), `back_from_card_narrow`. **Dùng route thật** `stocktakeRoutes(...)` / `goodsReceiptRoutes(...)` thay route giả `/warehouse/receipts/:id` ở `reports_flow_test.dart:40` (route kết quả kiểm kê là route con của tab `/warehouse/stocktakes` — `stocktake_routes.dart:124`; `push` từ `/warehouse/movements/:id` có thể dựng thêm trang tab Kiểm kê bên dưới). Đỏ ⇒ đổi D7 sang (b) `go(route)`, ghi vào Kết quả.
- [x] **Step 2:** code → PASS.

### Task 9: Golden + đối chiếu ảnh

**Files:** Create: `apps/erp/test/features/inventory/presentation/golden/t7f11_golden_test.dart`; Modify: `reports_golden_test.dart` (bỏ 5 ca — B11)

- [x] **Step 1:** golden 21 ca × (390, 1280) + 3 ảnh thêm; `debugDisableShadows = false` khi chụp (trả `true` ở `finally`); ca `period-*` web = NXT + thả xuống mở (custom: 01/11–15/11; error: 20/11–10/11), iPhone = NXT + sheet; ca `movement__*` web = Thẻ kho + hộp 640 (dòng tương ứng sáng; `count` nền Thẻ kho Tylosin — B9); hộp bọc **như route thật** (`Padding(EdgeInsets.fromLTRB(16, 72, 16, 16))` + `Center`, đúng `inventory_subroute_page.dart` `centerWithinBounds`), **không** `Positioned(top: 72)` (bài học F10 R3). Mẫu theo `report.js:95-112, 176-187, 267-272` + `data.js` (hôm nay 01/12/2026 09:41; Nobivac DHPPi SP-000184 hộp, đầu kỳ 85, lô DH2509 50 / DH2507 35, giá trị 15.725.000 — ảnh web lots ghi 15.725.000 đ; Amox 500 không lô; Tylosin TY2408).
- [x] **Step 2:** `flutter test …/t7f11_golden_test.dart --update-goldens` rồi chạy lại không cờ → PASS.
- [x] **Step 3:** **mở từng cặp** proto ↔ flutter (42 cặp + 3 ảnh thêm), ghi "Đối chiếu ảnh": hàng công cụ (viên, nút kỳ 40, ô tìm 260), dải số (ô 14/20, số 16 / 18, vạch dọc), bảng 2 tầng (vạch 2 dưới "SỐ LƯỢNG", chữ 11 hoa), dòng mờ, chênh 11, chân; thả xuống (neo phải, 320 / 360, bo 12, bóng); trang thẻ kho (crumb, h1, dòng phụ, nút kỳ phải), viên lô, sổ (dòng đầu / cuối nền xám, Diễn giải hai dòng); hộp 640 (đỉnh y, khối Trước → Sau, mốc ngang, dl gạch đứt canh trái); iPhone: thanh viên `joined`, dải trắng, dải số, nhóm iOS (vạch thụt 16), chip đen, thanh tồn kẻ sọc, sheet nhóm iOS (khe hai nhóm — B14).
- [x] **Step 4:** `rm` ảnh 5 ca G5 cũ (đường lấy từ `_goldenPath` của `reports_golden_test.dart`).

### Task 10: Dọn + tài liệu (Q13)

- [x] **Step 1:** `grep -rn "StockCardStrip\|InventoryDenied" apps/erp/lib/features/inventory/presentation/reports` — 3 màn F11 không còn; xoá file không dùng (Q13).
- [x] **Step 2:** `cd apps/erp && dart analyze lib test` — F11 0 issue; `dart run tool/check_feature_imports.dart` không thêm vi phạm.
- [x] **Step 3:** chạy lại: `flutter test test/features/inventory/logic/reports test/features/inventory/data/reports test/features/inventory/presentation/reports test/features/inventory/presentation/golden test/features/inventory/presentation/hub test/features/inventory/presentation/stock` → PASS (ghi số).
- [x] **Step 4:** (Claude sau review) PLAN.md dòng Theme 7: `📝 [T7-F11]` → `✅ [T7-F11](plans/T7/T7-F11-bao-cao-nxt-the-kho.md)`; ghi Kết quả.

## Kiểm tay (người dùng)

1. Web: Kho → tab "Báo cáo" → NXT tháng này trong khung; nút kỳ → Tháng trước → bảng đổi, cột Khả dụng mất; Tùy chọn 20/11 – 10/11 → lỗi, Áp dụng tắt.
2. Web: bấm dòng Nobivac → "‹ Kho · Báo cáo · Thẻ kho · Nobivac DHPPi" giữ kỳ; viên "Lô DH2507" → dải 4 ô; bấm dòng 25/11 → hộp 640, dòng sáng; "Đóng" → hết sáng.
3. Web: thẻ kho Tylosin → dòng "Hết hạn KK-…" → "Mở phiếu gốc" → hộp kết quả kiểm kê (cần migration D1).
4. iPhone: Home Kho → Báo cáo → thanh viên "Nhập – xuất – tồn"; nút kỳ → sheet nhóm iOS; "Lãi gộp" → trang cũ có thanh viên → "Nhập – xuất – tồn" quay lại.
5. iPhone: dòng sản phẩm → Thẻ kho (chip đen) → dòng → Chi tiết biến động (thanh kẻ sọc) → "Mở phiếu gốc".

## Kết quả

- **Task 0 (Mốc test + prototype + SQL D1/D2/D3):**
  - Mốc ban đầu: `82 / 82 passed`.
  - Sửa `stock-card-web.js`, `report.js` (D2 bỏ giá trị khi lọc lô, D3 `asOfShort`), chụp lại 3 ảnh proto (`stock-card__lot-filter-{390,1280}`, `stock-report__last-month-390`), mở xác nhận.
  - Tạo `supabase/migrations/20261215001_inventory_movement_source_stocktake.sql` (có `revoke all on function inventory._movement_source`), sửa `REGISTRY.yaml:338`, `supabase/tests/inventory_reports.sql:482-489`, thêm `movement_source_stocktake_has_session_id` vào `reports_sql_contract_test.dart` (`9 / 9 passed`).
  - Step 6 (`supabase db reset` + `tools/db_check.sh --no-reset inventory_reports`): chờ người dùng chạy.
- **Task 1 (Hàm thuần + dữ liệu):** Tạo `report_view.dart`, `report_view_test.dart`; sửa `reports_models.dart` (`MovementSource.stocktakeSessionId` + `route` + `props`), `report_status.dart` (D5). Test: `50 / 50 passed`.
- **Task 2 (Dùng chung):** Tạo `report_stat_strip.dart`, `movement_meter.dart` + tests; thêm `WarehouseMobileSwitch.joined`, `InventoryDialogFrame.titleSpan`. Golden F1–F10 + hub giữ nguyên (`423 / 423`, sửa key trùng `report_stat_cell_$i` → xanh).
- **Task 3 (Chọn kỳ hai khổ):** Tạo `report_period_dropdown.dart`, `report_period_sheet_narrow.dart` + tests. Test: `9 / 9 passed`.
- **Task 4–5 (NXT web + iPhone, D4):** Tạo `stock_report_wide.dart`, `stock_report_narrow.dart`; viết lại `stock_report_page.dart`, `stock_report_page_test.dart`; cập nhật `reports_routes.dart` (`WarehouseTabPage`); thêm `WarehouseMobileSwitch` khổ hẹp ở `gross_profit_page.dart`, `supplier_purchase_page.dart` và cập nhật golden G5 `GROSS-PROFIT-PRODUCT-390` / `SUPPLIER-PURCHASES-390`. Test: `19 / 19 passed`.
- **Task 6 (Thẻ kho hai khổ, D2/D6):** Tạo `stock_card_wide.dart`, `stock_card_narrow.dart`; viết lại `stock_card_page.dart`, `stock_card_page_test.dart`; sửa `reports_routes.dart` (`initialName`), `stock_detail_page.dart` (`extra: d.name`). Test: `10 / 10 passed`.
- **Task 7 (Chi tiết biến động hai khổ, D7):** Tạo `movement_detail_dialog.dart`, `movement_detail_narrow.dart`; viết lại `movement_detail_page.dart`, `movement_detail_page_test.dart`; sửa `reports_routes.dart` (`InventorySubroutePage` 640 `topInset: 72`, `centerWithinBounds: true`). Test: `10 / 10 passed`.
- **Task 8 (Route + luồng):** Viết lại `reports_flow_test.dart` dùng route thật `warehouseHubRoutes`, `reportsRoutes`, `stocktakeRoutes`, `goodsReceiptRoutes`. `open_stocktake_source` **PASS** với D7 (a) `push(route)` (`StockCardWide` và `MovementDetailDialog` vẫn còn dưới hộp kết quả kiểm kê, `StocktakeListWide` không có). Test: `8 / 8 passed`.
- **Task 9 (Golden + đối chiếu ảnh):** Bỏ 5 ca cũ trong `reports_golden_test.dart` và xoá 10 ảnh cũ G5; tạo `t7f11_golden_test.dart` (45 ảnh). Chụp `--update-goldens` và chạy lại không cờ → `45 / 45 passed`. Đã mở kiểm và sửa: `_NarrowStatStrip` flex `8/11/15` + padding 10, `_PeriodPill` padding 8 / gap 4, bọc `RepaintBoundary` ngoài `MaterialApp` để chụp `OverlayPortal`/sheet, bỏ viền kép `TextField` trong `report_period_dropdown.dart`.
- **Task 10 (Step 1–3):** Xoá `stock_card_strip.dart`; `dart analyze` toàn bộ file F11: `No issues found!`; `check_feature_imports.dart`: không thêm vi phạm mới; bộ test phạm vi Task 10 Step 3: **`666 / 666 passed`**. (Step 4 cập nhật `PLAN.md` để Claude làm sau review.)


**Sửa sau Review lần 1 (Claude, 2026-12-15):**
- R1: `t7f11_golden_test.dart` mẫu NXT theo `data.js:65-92` (mã, khả dụng, `cost.ledger`); mã Amox / Tylosin ở thẻ kho, biến động.
- R2: `movement_detail_dialog.dart` khối Trước → Sau khe 6 + cao dòng 1.55; dl cột nhãn rộng theo nhãn dài nhất (`TextPainter`) + đệm 16, cao dòng 1.55.
- R3: `stock_report_narrow.dart` khoảng trắng thuộc số mono ("120 hộp"), cao dòng 1.55 (dòng nhóm, dải số); `stock_card_narrow.dart` nhãn dải + dòng Giá trị 1.55.
- R4: `reportPeriodLabel(p, {today})` — "Tháng MM/yyyy" chỉ khi trọn tháng hoặc 01 → hôm nay (test `label_partial_month_is_range`); truyền `today` ở `ReportPeriodButton`, NXT / Thẻ kho iPhone, `ReportPeriodBar` (thêm tham số `today`; Lãi gộp / Nhập theo NCC truyền `clock()` — giữ ảnh G5); ô ngày thả xuống sans 14/22 w500; golden `period-custom/error-1280` giữ kỳ tháng này, nhập ô, bỏ focus.
- Thêm (đo ảnh): `stock_report_wide.dart` tầng 1 tiêu đề cao 40; `report_period_sheet_narrow.dart` dòng nhóm 1.55; `movement_detail_narrow.dart` dòng Mở phiếu gốc 1.55.
- R5: bỏ `__`/`___` ở `reports_flow_test.dart`, `stock_card_page_test.dart`, `stock_report_page_test.dart`, `t7f11_golden_test.dart`; bỏ tham số thừa `onGoLocation`; bỏ `@override getDetail` không tồn tại ở `_FakeReceiptRepo`.
- Kiểm: golden F11 45/45 (chụp lại rồi chạy không cờ); phạm vi Task 10 Step 3 + `data/reports_sql_contract_test.dart` + `presentation/stocktake` + `presentation/goods_receipt`: **945/945**; `dart analyze lib test` file F11 0 issue; `check_feature_imports` không thêm vi phạm.

## Review

**Lần 1 (2026-12-15) — chưa đạt, giao lại.** Claude chạy lại phạm vi Task 10 Step 3 + `data/reports_sql_contract_test.dart` + `presentation/stocktake` + `presentation/goods_receipt`: **944/944 đạt**. Migration `20261215001` đúng bản gốc `20261119001:31-129`, chỉ đổi `target` (diff sạch); `REGISTRY.yaml:338` đã trỏ file mới. Route Q1 đúng; D7 (a) xanh với route thật. Mở 6 cặp ảnh (`stock-report__this-month` 390/1280, `stock-card__lots-390`, `movement__sale` 390/1280, `period-custom-1280`) thấy lệch:

- **R1 — Dữ liệu mẫu golden NXT sai so với prototype** (`t7f11_golden_test.dart:45-52`). Mã SP tự đặt liên tiếp `SP-000185…191` (proto lấy `data.js`: Amox `SP-000066`, Enro `SP-000091`, Tylosin `SP-000122`, Oxy `SP-000147`, Frontline `SP-000203`, Royal Canin `SP-000031`…); Khả dụng Nobivac 118 (proto 120), Tylosin 14 (proto 3); giá trị Tylosin 1.036.000 (proto 1.029.000), Royal Canin 6.113.000 (proto 6.120.000). Sửa: lấy `code`, `available`, `cost.ledger` từ `data.js` đúng như `report.js:103-112` (`p.code`, `p.available`, `p.cost.ledger`); kiểm tổng vẫn 39.856.100. Áp cho mọi ca dùng mẫu NXT (web + iPhone).
- **R2 — Hộp Chi tiết biến động web thấp 12 px, lệch đỉnh 7 px** (proto đỉnh 146 / đáy 710, Flutter 153 / 702 — Q1c cho phép ±2). (a) Khối Trước → Sau (`movement_detail_dialog.dart:143-250`): `.t7mv-hero` là grid `gap: 12px`, dòng `small` `margin-top: -6px` ⇒ giữa hàng số và dòng "hộp · Lô …" có **6 px** (Flutter 0); chữ `small` không ghi `line-height` ⇒ **1.55** (Flutter 1.4). Proto khối cao 114, Flutter 102. (b) dl (`:385-430`): cột dt cố định `width: 140` nhưng `.t7pd-dl { grid-template-columns: auto 1fr }` ⇒ cột dt rộng theo nhãn dài nhất + đệm phải 16 (proto dd bắt đầu x = 456, Flutter 484). Dùng `Table` + `IntrinsicColumnWidth()` cho cột dt (hoặc đo nhãn dài nhất).
- **R3 — iPhone NXT** (`stock_report_narrow.dart`): (a) thiếu khoảng trắng giữa số tồn và đơn vị — Flutter "120hộp", "14lọ"; proto "120 hộp" (Q6b `số + " " + đvt`). (b) Dòng nhóm cao 62, proto 64: cột phải (số 15 + giá trị 12, khe 2) không ghi `line-height` ⇒ 1.55 (23,25 + 2 + 18,6 + đệm 20 ≈ 64). (c) Dải 3 số cao 62, proto 66: `dt` 12 không ghi `line-height` ⇒ 1.55. Kiểm lại `stock_card_narrow.dart` cùng lỗi (dải 4 ô proto cao hơn Flutter ~4 px).
- **R4 — Ca `period-custom` / `period-error` sai trạng thái + nhãn kỳ sai.** (a) Golden mở thả xuống khi kỳ **đã** là 01/11–15/11 (nút "Tháng 11/2026", dải Kỳ "01/11 – 15/11/2026"); proto đang nhập Tùy chọn thì kỳ hiện tại vẫn là **Tháng 12/2026** (nút + dải giữ tháng này), chỉ hai ô ngày mang 01/11 / 15/11 (lỗi: 20/11 / 10/11). Sửa golden: `initialPeriod` = tháng này, mở thả xuống → Tùy chọn → điền ô. (b) **Lỗi có sẵn** `reportPeriodLabel` (`report_period.dart:88-95`): chỉ xét `from.day == 1` và cùng tháng ⇒ kỳ 01/11–15/11 ra "Tháng 11/2026". Thêm điều kiện `to` là ngày cuối tháng; test `label_partial_month_is_range` ("01/11 – 15/11/2026"). (c) Chữ ô ngày thả xuống: proto **sans** 14 (`.t7-input`), Flutter mono nhỏ — Q4c ghi "chữ mono" là sai plan, theo ảnh: sans 14 `textPrimary`.
- **R5 — `dart analyze lib test` còn 4 issue ở test F11** (plan yêu cầu 0): `stock_report_page_test.dart:122` `unused_element_parameter` (`onGoLocation`), `unnecessary_underscores` ở `reports_flow_test.dart:95`, `stock_card_page_test.dart:133`, `stock_report_page_test.dart:174`.
- **R6 — Mục "Đối chiếu ảnh" chưa đủ**: chỉ 14 dòng / 45 ảnh và phần lớn ghi "khớp" không số đo (Task 9 Step 3 yêu cầu mở **từng cặp**, ghi số đo thật). Sau khi sửa R1–R4: chụp lại golden F11 (`--update-goldens` rồi chạy lại không cờ), mở đủ 21 cặp × 2 khổ + 3 ảnh thêm, mỗi dòng ghi số đo: bề rộng / vị trí thẻ, cao dòng bảng / nhóm, đỉnh hộp 640 (proto 146), cao khối Trước → Sau (proto 114).

Không đổi: dải cảnh golden web không có thanh bên / số trên tab (khuôn golden F6–F10); dấu trừ mono trông ngắn là do phông (`signedQty` dùng U+2212). Task 0 Step 6 (`db reset` + `db_check`) vẫn chờ người dùng.

**Lần 2 (2026-12-15) — đạt.** Người dùng bảo Claude sửa thẳng. Sửa R1–R6 (xem Kết quả "Sửa sau Review lần 1"), đo lại toàn bộ cặp bằng mặt cắt PNG và ghi số vào "Đối chiếu ảnh". Còn lệch có chủ ý, không sửa vì nằm ở widget dùng chung đã chốt ảnh F7–F10: tay nắm `showInventoryCanvasSheet` (~12 px), đệm đầu / chân `InventoryDialogFrame` khi `body: null` (`movement__error-1280` cao 161 so với 141). Task 0 Step 6 (`supabase db reset` + `tools/db_check.sh --no-reset inventory_reports`) vẫn chờ người dùng.

## Ánh xạ phần tử → Flutter

Xem bảng Quyết định Q3–Q10 (mỗi dòng đã ghi phần tử ← lớp CSS, số đo, token, dòng CSS). Bổ sung:

| Phần tử prototype | Flutter | CSS |
|---|---|---|
| `.t7hw-card` | `WarehouseWebCard` | `t7.css` (F1) |
| `.t7k-seg` / `.t7k-pill em` | `WarehouseSegmented` (số 12 `textSecondary` lề 6) | `:1059-1064, 1530` |
| `.t7hw-search.t7rr-search` | `WarehouseWebSearchField(width: 260)` cao 40 | `:536-539, 1122` |
| `.t7rr-period` | `ReportPeriodButton` | `:1123-1124, 1518` |
| `.t7nxp.t7nxp1` | thả xuống Q4 | `:1519-1524` |
| `.t7cr1-strip.t7nx1-s` / `.t7kc-s` | `ReportStatStrip(valueSize: 16 / 18)` | `:1382-1384, 1511, 1527` |
| `.t7sw-table` th / td | `Table` / `Row` tự vẽ (khuôn bảng F4–F8) | `:608-628` |
| `.t7sw-none` | `WarehouseNoResult` (kiểm khớp) | `:630-632` |
| `.t7rn` + `.t7rn-wrap--wide` | `InventoryFlowPage(width: null)` | `:1175-1213` |
| `.t7cp-d.t7cs-d` 640 | `InventoryDialogFrame(width: 640)` trong `InventorySubroutePage` | `:1399-1405, 1428-1431` |
| `.t7hw-ic` / `--danger` | `InventoryIconBox(tone: brand / danger)` | `:546, 572` |
| `.t7msw` | `WarehouseMobileSwitch(joined:)` | `:2739-2743` |
| `.t7pkm` | `showReportPeriodSheetNarrow` | `:2472-2492` |
| `invEmpty` / `invLoading` | `InventoryEmpty` / `InventoryLoading` | `ds.js` |

## Code prototype (chép nguyên văn)

### Web — NXT + thả xuống Chọn kỳ — `report-web.js:1-60`

```js
// SCR-055 Báo cáo nhập – xuất – tồn — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Nhóm nút chọn báo cáo"; lần 2 PA1 "Thẻ bảng có nhóm cột" — dải số + tiêu đề 2 tầng). iPhone giữ report.js.
// Là tab "Báo cáo" của trang Kho web (hub-web.js kho()): bấm tab hiện thẳng báo cáo NXT tháng này (không còn bảng chọn chức năng).
// Hàng công cụ: nhóm nút viên chọn báo cáo [Nhập – xuất – tồn | Lãi gộp | Nhập hàng theo NCC] (chủ cửa hàng; nhân viên chỉ có NXT → không có nhóm nút)
//   | nút kỳ "📅 Tháng 12/2026 ▾" + ô "Tìm sản phẩm"; dòng "khoảng ngày · Số liệu đến …"; bảng Sản phẩm · Đầu kỳ · Nhập · Xuất · Cuối kỳ · (Khả dụng — tháng này)
//   · (Giá trị cuối kỳ — trừ nhân viên) · › (bấm dòng mở thẻ kho); chân: câu "Không cộng…" | "Tổng giá trị cuối kỳ".
import { button, esc, icon, skeleton } from './ds.js';
import { kho, seg } from './hub-web.js';
import { LAST_MONTH, THIS_MONTH, reportPeriodLabel, reportPeriodRange, stockReportRows } from './report.js';

const AS_OF = '01/12/2026 · 09:41';
const REPORTS = ['Nhập – xuất – tồn', 'Lãi gộp', 'Nhập hàng theo NCC'];
const q = (n) => n.toLocaleString('de-DE');
const money = (n) => `${Math.round(n).toLocaleString('de-DE')} đ`;
const period = (p, menu = '') => `<span class="t7nxp-w"><button type="button" class="t7-btn t7-btn--secondary t7rr-period${menu ? ' is-open' : ''}" aria-expanded="${!!menu}">${icon('calendar')}<span>${esc(reportPeriodLabel(p))}</span>${icon('chevronDown')}</button>${menu}</span>`;
// Chọn kỳ web (chốt Live 2026-12-02 PA1 "Thả xuống 320"): thay sheet bằng thả xuống dưới nút kỳ — Tháng này / Tháng trước kèm khoảng ngày (chọn là áp, không "Quay lại"),
// Tùy chọn mở 2 ô Từ ngày | Đến ngày + Quay lại · Áp dụng ngay trong thả xuống. Khoảng ngày dưới mỗi lựa chọn là thêm cho web.
export function periodMenu(mode) {
  const opt = (t, d, on) => `<li class="${on ? 'is-sel' : ''}"><span><b>${t}</b><small class="t7-mono">${d}</small></span>${on ? icon('check') : ''}</li>`;
  const quick = `${opt('Tháng này', reportPeriodRange(THIS_MONTH), mode === 'this')}${opt('Tháng trước', reportPeriodRange(LAST_MONTH), mode === 'last')}`;
  if (mode === 'this' || mode === 'last') return `<div class="t7nxp t7nxp1" role="dialog" aria-label="Chọn kỳ"><ul>${quick}<li class="t7nxp-c"><span><b>Tùy chọn</b><small>Chọn từ ngày – đến ngày</small></span>${icon('chevronRight')}</li></ul></div>`;
  const bad = mode === 'custom-error';
  const date = (l, v, e = false) => `<label class="t7nxp-f"><span class="t7-label">${l}</span><span class="t7-input${e ? ' is-invalid' : ''}"><input type="text" class="t7-mono" value="${v}"${e ? ' aria-invalid="true"' : ''}>${icon('calendar')}</span></label>`;
  return `<div class="t7nxp t7nxp1" role="dialog" aria-label="Chọn kỳ"><ul>${quick}<li class="t7nxp-c is-sel is-open"><span><b>Tùy chọn</b><small>Chọn từ ngày – đến ngày</small></span>${icon('chevronDown')}</li></ul>
    <div class="t7nxp-cust"><div class="t7nxp-2">${date('Từ ngày', bad ? '20/11/2026' : '01/11/2026')}${date('Đến ngày', bad ? '10/11/2026' : '15/11/2026', bad)}</div>${bad ? '<p class="t7-error">Ngày bắt đầu phải trước ngày kết thúc</p>' : ''}
    <footer>${button('Quay lại', { variant: 'secondary', size: 'small' })}${button('Áp dụng', { size: 'small', disabled: bad })}</footer></div></div>`;
}
const search = (value = '') => `<label class="t7hw-search t7rr-search">${icon('search')}<input type="search" value="${esc(value)}" placeholder="Tìm sản phẩm">${value ? `<button type="button" class="t7sw-x" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : '<kbd>/</kbd>'}</label>`;

/** state: this-month | last-month | staff | search-empty | empty | loading | error | denied (như stockReportPage). */
export function webReportPage(state, { staff = state === 'staff', periodMode = '' } = {}) {
  const wrap = (inner) => kho(staff ? 'staff' : 'loaded', 'history', !staff, inner);
  const start = (ic, tone, title, desc, action) => wrap(`<section class="t7hw-card t7hw1-start"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><div><h2>${esc(title)}</h2><p>${esc(desc)}</p>${action}</div></section>`);
  const p = state === 'last-month' ? LAST_MONTH : THIS_MONTH;
  const showAvail = p === THIS_MONTH;
  const loading = state === 'loading';
  const tool = (withSearch, value = '', sub = true) => `<div class="t7k-tool">${staff ? '' : seg(REPORTS.map((l, i) => [l, null, i === 0]))}<div class="t7rr-right">${period(p, periodMode ? periodMenu(periodMode) : '')}${withSearch ? search(value) : ''}</div></div>
    ${sub ? `<div class="t7rr-sub">${esc(loading ? reportPeriodRange(p) : `${reportPeriodRange(p)} · Số liệu đến ${AS_OF}`)}</div>` : ''}`;
  const cols = ['Đầu kỳ', 'Nhập', 'Xuất', 'Cuối kỳ', ...(showAvail ? ['Khả dụng'] : []), ...(staff ? [] : ['Giá trị cuối kỳ'])];
  const head = `<thead><tr><th>Sản phẩm</th>${cols.map((c) => `<th class="is-num">${c}</th>`).join('')}<th></th></tr></thead>`;
  if (loading) {
    const sk = `<tr><td>${skeleton(14, { radius: 4, w: '160px' })}</td>${cols.map(() => `<td>${skeleton(14, { radius: 4, w: '50px' })}</td>`).join('')}<td></td></tr>`;
    return wrap(`<section class="t7hw-card">${tool(true)}<table class="t7sw-table t7rr-table">${head}<tbody>${sk.repeat(6)}</tbody></table></section>`);
  }
  if (state === 'error') return wrap(`<section class="t7hw-card">${tool(false)}<div class="t7sw-none"><b>Không tải được báo cáo nhập – xuất – tồn.</b><span>Kiểm tra kết nối rồi thử lại.</span>${button('Thử lại', { variant: 'secondary' })}</div></section>`);
  const none = (action) => `<div class="t7sw-none"><b>Không có biến động trong kỳ</b><span>Đổi khoảng ngày hoặc sản phẩm để xem dữ liệu khác.</span>${button(action, { variant: 'secondary' })}</div>`;
  if (state === 'empty') return wrap(`<section class="t7hw-card">${tool(false)}${none('Xem tháng trước')}</section>`);
  if (state === 'search-empty') return wrap(`<section class="t7hw-card">${tool(true, 'Bravecto')}${none('Xem tất cả')}</section>`);
  const rows = stockReportRows(p === LAST_MONTH ? 'last' : 'this');
  const total = rows.reduce((s, r) => s + (r.value || 0), 0);
  const moved = rows.filter((r) => r.in || r.out).length;
  // Bản chốt lần 2 (Live 2026-12-02 PA1 "Thẻ bảng có nhóm cột"): dải số thay dòng ngày; tiêu đề 2 tầng Số lượng | Giá trị; Nhập "+" xanh, Xuất "−" đỏ;
  // Cuối kỳ kèm chênh so với đầu kỳ; dòng không biến động mờ. Dải số, màu/dấu, chênh lệch là thêm cho web.
  const strip = `<div class="t7cr1-strip t7nx1-s">${[['Kỳ', reportPeriodRange(p)], ['Sản phẩm có biến động', `${moved} / ${rows.length}`], ...(staff ? [] : [['Tổng giá trị cuối kỳ', money(total)]]), ['Số liệu đến', AS_OF]].map(([k, v]) => `<div><span>${k}</span><b class="t7-mono">${esc(v)}</b></div>`).join('')}</div>`;
  const delta = (r) => { const d = r.closing - r.opening; return d === 0 ? '' : `<small class="t7nx-d ${d > 0 ? 'is-up' : 'is-dn'}">${d > 0 ? '+' : '−'}${q(Math.abs(d))}</small>`; };
  const nQty = 4 + (showAvail ? 1 : 0);
  const head2 = `<thead><tr class="t7nx1-g"><th></th><th colspan="${nQty}">Số lượng</th>${staff ? '' : '<th>Giá trị</th>'}<th></th></tr><tr><th>Sản phẩm</th><th class="is-num">Đầu kỳ</th><th class="is-num">Nhập</th><th class="is-num">Xuất</th><th class="is-num">Cuối kỳ</th>${showAvail ? '<th class="is-num">Khả dụng</th>' : ''}${staff ? '' : '<th class="is-num">Cuối kỳ</th>'}<th></th></tr></thead>`;
  const body = rows.map((r) => `<tr class="${r.in || r.out ? '' : 'is-idle'}"><td><span class="t7sw-name"><b>${esc(r.name)}</b><small>${esc(r.code)} · ${esc(r.uom)}</small></span></td><td class="is-num t7-mono">${q(r.opening)}</td><td class="is-num t7-mono t7nx-in">${r.in ? `+${q(r.in)}` : '—'}</td><td class="is-num t7-mono t7nx-out">${r.out ? `−${q(r.out)}` : '—'}</td><td class="is-num"><b class="t7-mono">${q(r.closing)}</b>${delta(r)}</td>${showAvail ? `<td class="is-num t7-mono">${r.available == null ? '—' : q(r.available)}</td>` : ''}${staff ? '' : `<td class="is-num t7-mono">${r.value == null ? '—' : money(r.value)}</td>`}<td class="t7sw-chev">${icon('chevronRight')}</td></tr>`).join('');
  const foot = `<footer class="t7rr-foot"><span>Không cộng các số lượng khác đơn vị thành một tổng giả.</span>${staff ? '' : `<span>Tổng giá trị cuối kỳ <b class="t7-mono">${money(total)}</b></span>`}</footer>`;
  return wrap(`<section class="t7hw-card">${tool(true, '', false)}${strip}<table class="t7sw-table t7sw-table--click t7rr-table t7nx1-t">${head2}<tbody>${body}</tbody></table>${foot}</section>`);
}
```

### Web — Thẻ kho — `stock-card-web.js:1-46`

```js
// SCR-055 · Thẻ kho — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Trang toàn màn"). iPhone giữ report.js.
// Trang toàn màn "‹ Kho · Báo cáo": "Thẻ kho · <tên>" + dòng mã · đvt · khoảng ngày · Số liệu đến | nút kỳ. Một thẻ: nhóm nút lô (hoặc câu "không theo lô");
// dải 5 số Đầu kỳ · Nhập (xanh) · Xuất (đỏ) · Cuối kỳ · Giá trị cuối kỳ (trừ nhân viên); sổ Ngày · Chứng từ · Diễn giải (người làm dưới) · Lô · Nhập · Xuất · Tồn ›,
// dòng Tồn đầu / cuối kỳ nền xám. Màu Nhập/Xuất, giá trị trong dải số, người làm trên web là thêm cho web.
import { button, esc, icon, skeleton } from './ds.js';
import { byId } from './data.js';
import { CARD_LINES, LAST_MONTH, movementLabel, reportPeriodLabel, reportPeriodRange, stockCard } from './report.js';

const AS_OF = '01/12/2026 · 09:41';
const q = (n) => n.toLocaleString('de-DE');
const money = (n) => `${Math.round(n).toLocaleString('de-DE')} đ`;
const periodBtn = `<button type="button" class="t7-btn t7-btn--secondary t7rr-period">${icon('calendar')}<span>${reportPeriodLabel(LAST_MONTH)}</span>${icon('chevronDown')}</button>`;

/** state: lots | lot-filter | no-lot | staff | empty | loading | error | denied */
export function webStockCardPage(state) {
  const id = state === 'no-lot' ? 'amx' : 'nob';
  const p = byId(id);
  const bare = ['loading', 'error'].includes(state);
  const sub = bare ? '' : `${p.code} · ${p.uom} · ${reportPeriodRange(LAST_MONTH)}${state === 'loading' ? '' : ` · Số liệu đến ${AS_OF}`}`;
  const shell = (body, withPeriod = true) => `<div class="t7hw-page t7rn"><div class="t7rn-wrap t7rn-wrap--wide"><header class="t7rn-head"><div><a class="t7rn-crumb">${icon('chevronLeft')}Kho · Báo cáo</a><h1>Thẻ kho · ${esc(p.name)}</h1>${sub ? `<p class="t7cr-sub">${esc(sub)}</p>` : ''}</div>${withPeriod ? periodBtn : ''}</header>${body}</div></div>`;
  const center = (ic, tone, t, d, a) => `<section class="t7hw-card"><div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(t)}</b><p>${esc(d)}</p>${a}</div></section>`;
  if (state === 'error') return shell(center('error', 'danger', 'Không tải được thẻ kho.', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' })));
  if (state === 'loading') return shell(`<section class="t7hw-card t7pf-sk">${skeleton(40, { radius: 8, w: '40%' })}${skeleton(64, { radius: 10 })}${skeleton(220, { radius: 8 })}</section>`);

  const lot = state === 'lot-filter' ? 'DH2507' : null;
  const c = stockCard(id, lot);
  if (state === 'empty') Object.assign(c, { in: 0, out: 0, closing: c.opening, rows: [] });
  const L = CARD_LINES[id];
  const tracked = p.lotTracked;
  const staff = state === 'staff';
  const tool = tracked
    ? `<div class="t7k-seg" role="tablist">${[[null, 'Tất cả lô', L.lots.reduce((s, l) => s + l[2], 0)], ...L.lots.map(([code, , close]) => [code, `Lô ${code}`, close])].map(([code, t, n]) => `<a class="t7k-pill${code === lot ? ' is-on' : ''}" role="tab" aria-selected="${code === lot}">${esc(t)}<em>${q(n)}</em></a>`).join('')}</div>`
    : `<p class="t7kc-nolot">${icon('info')}Sản phẩm không quản lý theo lô.</p>`;
  const value = lot ? 70 * 185000 : L.value;
  const cells = [['Đầu kỳ', q(c.opening)], ['Nhập', c.in ? `+${q(c.in)}` : '0', 'is-in'], ['Xuất', c.out ? `−${q(c.out)}` : '0', 'is-out'], ['Cuối kỳ', q(c.closing)], ...(staff || state === 'empty' ? [] : [['Giá trị cuối kỳ', money(value), '', 'đ']])];
  const strip = `<div class="t7cr1-strip t7kc-s" style="grid-template-columns:repeat(${cells.length},1fr)">${cells.map(([k, v, cls = '', u = p.uom]) => `<div class="${cls}"><span>${k} (${u})</span><b class="t7-mono">${v}</b></div>`).join('')}</div>`;
  let list;
  if (!c.rows.length) list = `<div class="t7sw-none"><b>Không có biến động trong kỳ</b><span>Đổi khoảng ngày hoặc sản phẩm để xem dữ liệu khác.</span>${button(lot ? 'Xem tất cả' : 'Xem tháng trước', { variant: 'secondary' })}</div>`;
  else {
    const span = tracked ? 6 : 5;
    const edge = (t, v) => `<tr class="t7kc-edge"><td colspan="${span}">${t}</td><td class="is-num t7-mono">${q(v)}</td><td></td></tr>`;
    list = `<table class="t7sw-table t7sw-table--click t7kc-t"><thead><tr><th>Ngày</th><th>Chứng từ</th><th>Diễn giải</th>${tracked ? '<th>Lô</th>' : ''}<th class="is-num">Nhập</th><th class="is-num">Xuất</th><th class="is-num">Tồn</th><th></th></tr></thead><tbody>
      ${edge('Tồn đầu kỳ · 01/11/2026', c.opening)}${c.rows.map((r) => `<tr><td class="t7-mono">${r.date}</td><td class="t7-mono">${esc(r.doc)}</td><td><b class="t7vl-b">${esc(movementLabel(r.kind, r.intent, r.reason))}</b>${r.actor ? `<small class="t7vl-s">${esc(r.actor)}</small>` : ''}</td>${tracked ? `<td class="t7-mono">${esc(r.lotCode || '—')}</td>` : ''}<td class="is-num t7-mono t7nx-in">${r.delta > 0 ? `+${q(r.delta)}` : ''}</td><td class="is-num t7-mono t7nx-out">${r.delta < 0 ? `−${q(-r.delta)}` : ''}</td><td class="is-num t7-mono"><b>${q(r.balance)}</b></td><td class="t7sw-chev">${icon('chevronRight')}</td></tr>`).join('')}${edge('Tồn cuối kỳ · 30/11/2026', c.closing)}</tbody></table>`;
  }
  return shell(`<section class="t7hw-card"><div class="t7k-tool">${tool}</div>${strip}${list}</section>`);
}
```

### Web — Chi tiết biến động — `movement-web.js:1-42`

```js
// SCR-056 Chi tiết biến động — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Hộp 640 trên Thẻ kho"). iPhone giữ report.js.
// Bấm dòng sổ ở Thẻ kho → hộp 640 (dòng vừa bấm sáng): đầu "<Diễn giải> <chứng từ>" + "<sản phẩm> · Lô …" | ×; khối lớn Trước → Sau (±số đỏ / xanh ở giữa);
// "Nguồn" 3 mốc nằm ngang; Ngày nghiệp vụ · Ngày ghi nhận · Người thực hiện · Tác động giá trị (trừ nhân viên); chân Đóng | Mở phiếu gốc.
// Khối Trước → Sau dạng hình, mốc ngang, gộp Giá trị vào thông tin là thêm cho web.
import { button, esc, icon, skeleton } from './ds.js';
import { byId } from './data.js';
import { MOVES, movementLabel } from './report.js';
import { webStockCardPage } from './stock-card-web.js';
import { webReportPage } from './report-web.js';

const q = (n) => n.toLocaleString('de-DE');
const sm = (n) => `${n < 0 ? '−' : '+'}${Math.abs(n).toLocaleString('de-DE')} đ`;
const dialog = (head, body, foot) => `<div class="sh-scrim sh-scrim--dialog"><section class="t7cp-d t7cs-d" style="width:640px" role="dialog" aria-modal="true" aria-label="Chi tiết biến động">
  <header class="t7cp-h">${head}<button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>${body ? `<div class="t7cp-b">${body}</div>` : ''}<footer><span class="t7-grow"></span>${foot}</footer></section></div>`;
const plainHead = (ic, tone, t, d = '') => `<div class="t7cs-t"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><span><h2>${esc(t)}</h2>${d ? `<small>${esc(d)}</small>` : ''}</span></div>`;

/** state: sale | count | receipt | no-lot | loading | error → { page, overlay } */
export function webMovementPage(state) {
  const bgState = state === 'no-lot' ? 'no-lot' : 'lots';
  // Ca Kiểm kê (Tylosin): prototype chưa có sổ Tylosin → nền là bảng NXT tháng 11 thay vì thẻ kho Nobivac.
  let page = state === 'count' ? webReportPage('last-month') : webStockCardPage(bgState);
  const close = button('Đóng', { variant: 'secondary' });
  if (state === 'loading') return { page, overlay: dialog(plainHead('receipt', '', 'Chi tiết biến động'), `${skeleton(96, { radius: 12 })}${skeleton(60, { radius: 8 })}${skeleton(120, { radius: 8 })}`, close) };
  if (state === 'error') return { page, overlay: dialog(plainHead('error', 'danger', 'Không tải được chi tiết biến động.', 'Kiểm tra kết nối rồi thử lại.'), '', `${close}${button('Thử lại')}`) };

  const m = MOVES[state] || MOVES.sale;
  const p = byId(m.id);
  const after = m.before + m.delta;
  const label = movementLabel(m.kind, m.intent, m.reason);
  const lot = p.lotTracked && m.lot ? m.lot : '';
  // dòng sổ tương ứng sáng lên (bản prototype: chỉ khớp được khi dòng có trên thẻ kho đang vẽ)
  page = page.replace(`<td class="t7-mono">${esc(m.doc)}</td>`, `<td class="t7-mono">${esc(m.doc)}</td><!--sel-->`).replace(/<tr>(<td class="t7-mono">[^<]*<\/td><td class="t7-mono">[^<]*<\/td><!--sel-->)/, '<tr class="is-sel">$1');
  const out = m.delta < 0;
  const hero = `<div class="t7mv-hero"><div><span>Trước</span><b class="t7-mono">${q(m.before)}</b></div><div class="t7mv-arrow"><em class="t7-mono ${out ? 'is-out' : 'is-in'}">${out ? '−' : '+'}${q(Math.abs(m.delta))} ${esc(p.uom)}</em>${icon('chevronRight')}</div><div><span>Sau</span><b class="t7-mono">${q(after)}</b></div><small>${esc(p.uom)}${lot ? ` · Lô ${esc(lot)}` : ''}</small></div>`;
  const move = m.delta === 0 ? 'Tồn không đổi' : `${out ? 'Tồn giảm' : 'Tồn tăng'} ${q(Math.abs(m.delta))} ${p.uom}`;
  const steps = [['checkCircle', m.doc, 'Giao dịch nguồn được hoàn tất'], ['info', 'Đã ghi nhận kho', m.at], ['edit', move, `Số dư sau biến động: ${q(after)} ${p.uom}`]];
  const tl = `<ol class="t7mv-h">${steps.map(([ic, t, d]) => `<li><i>${icon(ic)}</i><b>${esc(t)}</b><small>${esc(d)}</small></li>`).join('')}</ol>`;
  const rows = [['Ngày nghiệp vụ', m.date, 1], ['Ngày ghi nhận', m.at, 1], ['Người thực hiện', m.actor], ...(m.value == null ? [] : [['Tác động giá trị', sm(m.value), 1]])];
  const dl = `<dl class="t7cs-dl t7pd-dl">${rows.map(([k, v, mono]) => `<dt>${esc(k)}</dt><dd${mono ? ' class="t7-mono"' : ''}>${esc(v)}</dd>`).join('')}</dl>`;
  const head = `<div class="t7cs-t"><span class="t7hw-ic${out ? ' t7hw-ic--danger' : ''}">${icon(out ? 'receipt' : 'box')}</span><span><h2>${esc(label)} <span class="t7-mono">${esc(m.doc)}</span></h2><small>${esc(p.name)}${lot ? ` · Lô ${esc(lot)}` : ''}</small></span></div>`;
  return { page, overlay: dialog(head, `${hero}<span class="t7cp-cap">Nguồn</span>${tl}${dl}`, `${close}${button('Mở phiếu gốc')}`) };
}
```

### Hàm thuần + kỳ + sheet Chọn kỳ iPhone — `report.js:13-78`

```js
// ---------------------------------------------------------------- hàm thuần (reports_rules.dart, report_period.dart)
const pad2 = (n) => String(n).padStart(2, '0');
/** movementLabel(kind, intentType, reason) */
export function movementLabel(kind, intent = '', reason = null) {
  switch (kind) {
    case 'RECEIPT': return 'Nhận hàng';
    case 'SALE': return intent === 'RETURN_EXCHANGE' ? 'Đổi hàng' : 'Bán hàng';
    case 'SALE_REVERSAL': return intent === 'SALES_CANCELLATION' ? 'Huỷ đơn' : 'Trả hàng';
    case 'RETURN_IN': return 'Trả hàng';
    case 'COUNT_GAIN': return 'Kiểm kê thừa';
    case 'COUNT_LOSS': case 'WRITE_OFF': return { DAMAGED: 'Hỏng', EXPIRED: 'Hết hạn', LOSS: 'Thất thoát' }[reason] || 'Kiểm kê thiếu';
    default: return 'Biến động kho';
  }
}
/** signedQty: "+20" · "−2" (U+2212) · "0". */
export const signedQty = (v) => (v === 0 ? '0' : `${v > 0 ? '+' : '−'}${formatQuantity(Math.abs(v))}`);
/** Kỳ báo cáo: from / to = [năm, tháng, ngày]. */
const dmy = ([y, m, d]) => `${pad2(d)}/${pad2(m)}/${y}`;
/** reportPeriodRange: "dd/MM – dd/MM/yyyy" (khác năm → đủ năm hai đầu). */
export const reportPeriodRange = ({ from, to }) => `${pad2(from[2])}/${pad2(from[1])}${from[0] !== to[0] ? `/${from[0]}` : ''} – ${dmy(to)}`;
/** reportPeriodLabel: "Tháng MM/yyyy" khi from là mùng 1 và cùng tháng với to; khác → khoảng ngày. */
export const reportPeriodLabel = (p) => (p.from[2] === 1 && p.from[0] === p.to[0] && p.from[1] === p.to[1] ? `Tháng ${pad2(p.from[1])}/${p.from[0]}` : reportPeriodRange(p));
/** Hôm nay 01/12/2026 (NOW ở data.js): Tháng này = 01/12 → 01/12; Tháng trước = 01/11 → 30/11. */
export const THIS_MONTH = { from: [2026, 12, 1], to: [2026, 12, 1] };
export const LAST_MONTH = { from: [2026, 11, 1], to: [2026, 11, 30] };
const AS_OF = '01/12/2026 · 09:41';

// ---------------------------------------------------------------- khung
const back = (label = 'Quay lại') => `<button type="button" class="t7-appbar__back" aria-label="${esc(label)}">${icon('arrowLeft')}</button>`;
/** VPageScaffold; maxW: null → web fullWidth; số → bề rộng nội dung web (056: 960). */
function page(v, { title, subtitle = '', leading = back(), body, bottom = '', maxW = null }) {
  const wide = v.width >= 1024;
  const html = scaffold({ appbar: appBar(title, { subtitle, leading }), body, bottomBar: bottom, placeWidth: wide ? 1120 : v.width, windowWidth: v.width });
  if (!wide) return html;
  return html.replace(/max-width:[0-9]+px/g, maxW ? `max-width:${maxW}px` : '');
}
const scroll = (inner) => `<div class="t7-scroll t7-pad16">${inner}</div>`;
const center = (inner) => `<div class="t7-scroll t7-pad16 t7-vcenter">${inner}</div>`;
const gap = (h) => `<i class="t7-gap" style="height:${h}px"></i>`;
const kvTitled = (title, rows) => kvGroup(rows).replace('<div class="t7-kvg">', `<div class="t7-kvg"><b class="t7st-kvt">${esc(title)}</b>`);
/** ReportTotalLine: "Nhãn " secondary + giá trị mono w600. */
const totalLine = (label, value) => `<p class="t7rp-total">${esc(label)} <b class="t7-mono">${esc(value)}</b></p>`;
const note = (t) => `<p class="t7rp-note">${esc(t)}</p>`;
const productCell = (name, sub) => `<div class="t7-cellname"><b>${esc(name)}</b>${sub ? `<small>${esc(sub)}</small>` : ''}</div>`;
const num = (t, bold = false) => `<span class="t7-mono${bold ? ' t7rp-b' : ''}">${esc(t)}</span>`;

/** ReportPeriodBar: nút secondary "📅 Tháng 12/2026 ▾" canh trái + khe 8 + dòng "range · Số liệu đến …" 13/20 secondary. */
export function periodBar(p, { asOf = AS_OF } = {}) {
  const btn = button(reportPeriodLabel(p), { variant: 'secondary' }).replace('<span>', `${icon('calendar')}<span>`).replace(/<\/span>(\s*)<\/button>/, `</span>${icon('chevronDown')}$1</button>`);
  return `<div class="t7rp-bar"><div class="t7-start">${btn}</div>${gap(8)}<p class="t7rp-note">${esc(asOf ? `${reportPeriodRange(p)} · Số liệu đến ${asOf}` : reportPeriodRange(p))}</p></div>`;
}
/**
 * Sheet "Chọn kỳ" iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS" — CSS .t7pkm; dùng chung mọi báo cáo): nền canvas, "Chọn kỳ" + phụ đề + nút × tròn.
 * Nhóm 3 dòng Tháng này / Tháng trước (kèm khoảng ngày mono) / Tùy chọn, dòng chọn ✓ (bấm là áp, không nút). Tùy chọn → nhóm Từ ngày › · Đến ngày › + nút "Áp dụng"; ngày sai → nhóm viền đỏ + lỗi dưới.
 */
function mobilePeriodSheet(mode) {
  const custom = mode === 'custom' || mode === 'custom-error';
  const err = mode === 'custom-error';
  const sel = custom ? 2 : mode === 'last' ? 1 : 0;
  const pre = [['Tháng này', reportPeriodRange(THIS_MONTH)], ['Tháng trước', reportPeriodRange(LAST_MONTH)], ['Tùy chọn', '']];
  const rows = pre.map(([t, r], i) => `<li role="radio" aria-checked="${i === sel}"><div><b>${t}</b>${r ? `<small class="t7-mono">${esc(r)}</small>` : ''}</div>${i === sel ? `<span class="t7pkm-ck">${icon('check')}</span>` : ''}</li>`).join('');
  const dates = custom ? `<ul class="t7pkm-group t7pkm-dates${err ? ' is-invalid' : ''}"><li role="button"><span>Từ ngày</span><b class="t7-mono">${err ? '20/11/2026' : '01/11/2026'}</b>${icon('chevronRight')}</li><li role="button"><span>Đến ngày</span><b class="t7-mono${err ? ' is-err' : ''}">${err ? '10/11/2026' : '15/11/2026'}</b>${icon('chevronRight')}</li></ul>${err ? '<p class="t7pkm-err">Ngày bắt đầu phải trước ngày kết thúc</p>' : ''}` : '';
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7pkm" role="dialog" aria-modal="true" aria-label="Chọn kỳ"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <div class="t7pkm-head"><div><h2>Chọn kỳ</h2><p>Báo cáo tính theo khoảng ngày này</p></div><button type="button" class="t7pkm-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t7pkm-body"><ul class="t7pkm-group">${rows}</ul>${dates}</div>${custom ? `<div class="t7pkm-act">${button('Áp dụng', { full: true })}</div>` : ''}</section></div>`;
}
```

### Dữ liệu mẫu NXT + iPhone NXT — `report.js:95-146`

```js
// ---------------------------------------------------------------- dữ liệu mẫu NXT
/**
 * Tháng 11/2026 theo sản phẩm: [id, đầu kỳ, nhập, xuất, giá trị cuối kỳ]. Tháng 12 (đến 09:41 01/12): nhập PN-261201-01 (DEC_IN), Royal Canin bán 2 gói;
 * cuối tháng 12 = tồn hiện tại (data.js), giá trị = giá trị sổ. Rà luồng 2026-12-07 (người dùng chốt): Nobivac nhận 28/11 là 30 hộp (Minh Dũng), PN-261201-01 tính vào tháng 12.
 */
const NOV_ROWS = [['nob', 85, 31, 31, 15725000], ['amx', 50, 24, 33, 3915500], ['enro', 6, 0, 6, 0], ['tylo', 11, 0, 0, 814000],
  ['oxy', 0, 31, 20, 528000], ['fro', 18, 24, 6, 4662000], ['rc', 25, 0, 14, 3740000], ['wk', 0, 96, 0, 1401600]];
const DEC_IN = { nob: 35, tylo: 3, rc: 9 };
/** StockReportRow: { id, name, code, uom, opening, in, out, closing, available, value }. */
export function stockReportRows(month) {
  return NOV_ROWS.map(([id, o, i, x, val]) => {
    const p = byId(id); const close = o + i - x;
    if (month === 'last') return { id, name: p.name, code: p.code, uom: p.uom, opening: o, in: i, out: x, closing: close, available: null, value: val };
    const out = id === 'rc' ? 2 : 0; // 01/12: chỉ Royal Canin bán 2 gói
    const inn = DEC_IN[id] || 0;
    return { id, name: p.name, code: p.code, uom: p.uom, opening: close, in: inn, out, closing: close + inn - out, available: p.available, value: p.cost.ledger };
  });
}

// ---------------------------------------------------------------- SCR-055 Báo cáo nhập – xuất – tồn
/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA1 "Dải số + nhóm iOS" — CSS .t7nxm): app bar "Nhập – xuất – tồn"; dải trắng trên: nút kỳ viên "📅 Tháng 12/2026 ▾" + "khoảng ngày · đến hh:mm" cùng dòng, ô tìm.
 * Dải 3 ô Sản phẩm · Có biến động · Giá trị cuối kỳ (nhân viên: bỏ ô giá trị); nhóm trắng mỗi sản phẩm: tên, "Đầu a +nhập −xuất" mono (nhập xanh, xuất đỏ, 0 mờ),
 * phải tồn cuối + đvt và giá trị cuối kỳ (nhân viên: không giá trị), ›. Câu "Không cộng các số lượng khác đơn vị thành một tổng giả."
 */
function mobileStockReport(state, month, p) {
  const masked = state === 'staff';
  const rows = state === 'search-empty' || state === 'empty' ? [] : stockReportRows(month);
  const moved = rows.filter((r) => r.in || r.out).length;
  const total = rows.reduce((t, r) => t + (r.value || 0), 0);
  const period = `<button type="button" class="t7nxm-period">${icon('calendar')}<span>${esc(reportPeriodLabel(p))}</span>${icon('chevronDown')}</button>`;
  const asof = `<span class="t7nxm-asof">${esc(reportPeriodRange(p))} · đến ${AS_OF.split(' · ')[1]}</span>`;
  const search = state === 'empty' ? '' : `<div class="t7nxm-search">${icon('search')}${state === 'search-empty' ? '<span class="is-val">Bravecto</span><button type="button" aria-label="Xoá">' + icon('close') + '</button>' : '<span>Tìm sản phẩm</span>'}</div>`;
  const io = (r) => `<span class="t7nxm-io"><span>Đầu ${formatQuantity(r.opening)}</span><span class="${r.in ? 'is-in' : 'is-zero'}">+${formatQuantity(r.in)}</span><span class="${r.out ? 'is-out' : 'is-zero'}">−${formatQuantity(r.out)}</span></span>`;
  let content;
  if (!rows.length) content = `<div class="t7nxm-empty">${invEmpty({ title: 'Không có biến động trong kỳ', desc: 'Đổi khoảng ngày hoặc sản phẩm để xem dữ liệu khác.', action: state === 'search-empty' ? 'Xem tất cả' : 'Xem tháng trước', fill: false })}</div>`;
  else {
    const strip = `<dl class="t7nxm-strip${masked ? ' is-masked' : ''}"><div><dt>Sản phẩm</dt><dd class="t7-mono">${rows.length}</dd></div><div><dt>Có biến động</dt><dd class="t7-mono">${moved}</dd></div>${masked ? '' : `<div><dt>Giá trị cuối kỳ</dt><dd class="t7-mono">${money(total)}</dd></div>`}</dl>`;
    const list = `<ul class="t7nxm-group">${rows.map((r) => `<li role="button"><div class="t7nxm-t"><b>${esc(r.name)}</b>${io(r)}</div><div class="t7nxm-r"><b class="t7-mono">${formatQuantity(r.closing)} <small>${esc(r.uom)}</small></b>${masked || r.value == null ? '' : `<small class="t7-mono">${money(r.value)}</small>`}</div>${icon('chevronRight')}</li>`).join('')}</ul>`;
    content = `${strip}${list}<p class="t7nxm-foot">Không cộng các số lượng khác đơn vị thành một tổng giả.</p>`;
  }
  const back = `<button type="button" class="t7-appbar__back" aria-label="Quay về Kho">${icon('arrowLeft')}</button>`;
  return `<div class="t7-page t7nxm">${appBar(masked ? 'Nhập – xuất – tồn' : 'Báo cáo', { leading: back })}${masked ? '' : mobileSwitch(REPORT_TABS, 0)}<div class="t7nxm-top"><div class="t7nxm-prow">${period}${asof}</div>${search}</div><div class="t7-scroll t7nxm-scroll">${content}</div></div>`;
}
/** state: this-month | last-month | staff | search-empty | empty | loading | error | denied (+ sheet Chọn kỳ ở main.js) */
export function stockReportPage(state, v) {
  const wide = v.width >= 1024;
  const base = { title: 'Báo cáo nhập – xuất – tồn', leading: back('Quay về Kho') };
  const month = state === 'last-month' ? 'last' : 'this';
  const p = month === 'last' ? LAST_MONTH : THIS_MONTH;
  if (!wide && ['this-month', 'last-month', 'staff', 'search-empty', 'empty'].includes(state)) return mobileStockReport(state, month, p);
  if (!wide) return mobileTabPage('Báo cáo', mobileSwitch(REPORT_TABS, 0), state === 'loading' ? scroll(invLoading(['search', 'row', 'row', 'row'])) : center(invEmpty({ title: 'Không tải được báo cáo nhập – xuất – tồn.', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })));
```

### Thẻ kho mẫu + iPhone Thẻ kho (+ khung tải / lỗi cũ) — `report.js:175-264`

```js
// ---------------------------------------------------------------- Thẻ kho (/warehouse/reports/stock/:productId)
const BAO = 'Lê Quốc Bảo'; const HA = 'Phạm Thu Hà';
/** StockCardLine tháng 11/2026: [ngày, chứng từ, kind, intent, reason, lô, ±sl, người]. balanceAfter tính dồn từ đầu kỳ. */
export const CARD_LINES = {
  nob: { opening: 85, lots: [['DH2509', 80, 50], ['DH2507', 5, 35]], value: 15725000, rows: [ // Rà luồng 2026-12-07 (người dùng chốt): Minh Dũng 28/11 nhận 30 hộp; PN-261201-01 (+35 DH2507) thuộc tháng 12
    ['03/11/2026', 'DH-261103-0012', 'SALE', 'SALE', null, 'DH2509', -6, BAO], ['12/11/2026', 'DH-261112-0031', 'SALE', 'SALE', null, 'DH2509', -10, BAO],
    ['15/11/2026', 'KK-261115-01', 'COUNT_LOSS', 'STOCKTAKE', null, 'DH2509', -2, HA], ['22/11/2026', 'TH-261122-0003', 'RETURN_IN', 'RETURN', null, 'DH2509', 1, BAO],
    ['25/11/2026', 'DH-261125-0047', 'SALE', 'SALE', null, 'DH2509', -13, BAO], ['28/11/2026', 'PN-261128-02', 'RECEIPT', 'RECEIPT', null, 'DH2507', 30, HA]] },
  amx: { opening: 50, lots: [], value: 3915500, rows: [
    ['05/11/2026', 'DH-261105-0018', 'SALE', 'SALE', null, null, -12, BAO], ['14/11/2026', 'DH-261114-0026', 'SALE', 'SALE', null, null, -9, BAO],
    ['21/11/2026', 'DH-261121-0040', 'SALE', 'SALE', null, null, -9, HA], ['24/11/2026', 'PN-261124-01', 'RECEIPT', 'RECEIPT', null, null, 24, BAO],
    ['30/11/2026', 'DH-261130-0058', 'SALE', 'SALE', null, null, -3, BAO]] },
};
/** Thẻ kho đã lọc: { product, opening, in, out, closing, rows[{…, balance}] }. lot: mã lô hoặc null (Tất cả lô). */
export function stockCard(id, lot = null) {
  const c = CARD_LINES[id];
  const lines = c.rows.map(([date, doc, kind, intent, reason, lotCode, delta, actor]) => ({ date, doc, kind, intent, reason, lotCode, delta, actor })).filter((l) => !lot || l.lotCode === lot);
  let bal = lot ? c.lots.find(([code]) => code === lot)[1] : c.opening;
  const opening = bal;
  const rows = lines.map((l) => { bal += l.delta; return { ...l, balance: bal }; });
  const inQ = rows.filter((r) => r.delta > 0).reduce((s, r) => s + r.delta, 0);
  const outQ = rows.filter((r) => r.delta < 0).reduce((s, r) => s - r.delta, 0);
  return { product: byId(id), opening, in: inQ, out: outQ, closing: bal, rows };
}
const cardTitle = (r) => movementLabel(r.kind, r.intent, r.reason);

/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS" — CSS .t7skm): dải trắng trên — nút kỳ viên + "khoảng ngày · đến 01/12" cùng dòng, chip lô (có số tồn) hoặc câu
 * "Sản phẩm không quản lý theo lô."; thẻ 4 ô Đầu kỳ · Nhập +(xanh) · Xuất −(đỏ) · Cuối kỳ + dòng Giá trị cuối kỳ (nhân viên/không biến động: bỏ);
 * nhóm trắng: Tồn đầu kỳ, mỗi biến động (diễn giải; "dd/MM · chứng từ"; "Lô · người"; phải ±sl màu + "Tồn n" ›), Tồn cuối kỳ.
 */
function mobileStockCard(state, id, p, subtitle) {
  const lot = state === 'lot-filter' ? 'DH2507' : null;
  const c = stockCard(id, lot);
  if (state === 'empty') Object.assign(c, { in: 0, out: 0, closing: c.opening, rows: [] });
  const tracked = p.lotTracked; const lots = CARD_LINES[id].lots;
  const period = `<button type="button" class="t7skm-period">${icon('calendar')}<span>${esc(reportPeriodLabel(LAST_MONTH))}</span>${icon('chevronDown')}</button>`;
  const asof = `<span class="t7skm-asof">${esc(reportPeriodRange(LAST_MONTH))} · đến ${AS_OF.slice(0, 5)}</span>`;
  const chips = tracked ? `<div class="t7skm-chips">${[['ALL', 'Tất cả lô', lots.reduce((t, l) => t + l[2], 0)], ...lots.map(([k, , n]) => [k, `Lô ${k}`, n])].map(([k, t, n]) => `<button type="button" aria-pressed="${(lot || 'ALL') === k}"${(lot || 'ALL') === k ? ' class="is-on"' : ''}>${esc(t)} <b>${formatQuantity(n)}</b></button>`).join('')}</div>`
    : '<p class="t7skm-nolot">Sản phẩm không quản lý theo lô.</p>';
  const showVal = state !== 'staff' && state !== 'empty';
  const cell = (k, val, cls = '', pre = '') => `<div><dt>${k}</dt><dd class="t7-mono${val ? cls : ''}">${val ? pre : ''}${formatQuantity(val)}</dd></div>`;
  const strip = `<dl class="t7skm-strip${showVal ? '' : ' is-solo'}">${cell('Đầu kỳ', c.opening)}${cell('Nhập', c.in, ' is-in', '+')}${cell('Xuất', c.out, ' is-out', '−')}${cell('Cuối kỳ', c.closing)}</dl>`;
  const value = showVal ? `<p class="t7skm-val"><span>Giá trị cuối kỳ</span><b class="t7-mono">${money(lot ? 70 * 185000 : CARD_LINES[id].value)}</b></p>` : '';
  const edge = (t, n) => `<li class="t7skm-edge"><span>${t}</span><b class="t7-mono">${esc(qty(n, p.uom))}</b></li>`;
  const row = (r) => `<li role="button"><div class="t7skm-t"><b>${esc(cardTitle(r))}</b><span><span class="t7-mono">${r.date.slice(0, 5)}</span> · ${esc(r.doc)}</span><span>${esc([tracked && r.lotCode ? `Lô ${r.lotCode}` : '', r.actor].filter(Boolean).join(' · '))}</span></div>
    <div class="t7skm-n"><b class="t7-mono ${r.delta > 0 ? 'is-in' : 'is-out'}">${signedQty(r.delta)}</b><small class="t7-mono">Tồn ${formatQuantity(r.balance)}</small></div>${icon('chevronRight')}</li>`;
  const list = c.rows.length ? `<ul class="t7skm-group">${edge('Tồn đầu kỳ', c.opening)}${c.rows.map(row).join('')}${edge('Tồn cuối kỳ', c.closing)}</ul>`
    : `<div class="t7skm-empty">${invEmpty({ title: 'Không có biến động trong kỳ', desc: 'Đổi khoảng ngày hoặc sản phẩm để xem dữ liệu khác.', action: lot ? 'Xem tất cả' : 'Xem tháng trước', fill: false })}</div>`;
  return `<div class="t7-page t7skm">${appBar('Thẻ kho', { subtitle, leading: back() })}<div class="t7skm-top"><div class="t7skm-prow">${period}${asof}</div>${chips}</div>
    <div class="t7-scroll t7skm-scroll">${strip}${value}${list}</div></div>`;
}
/** state: lots | lot-filter | no-lot | staff | empty | loading | error | denied (+ sheet Chọn kỳ ở main.js) */
export function stockCardPage(state, v) {
  const wide = v.width >= 1024;
  const id = state === 'no-lot' ? 'amx' : 'nob';
  const p = byId(id);
  const subtitle = state === 'loading' || state === 'error' ? '' : `${p.name} · ${p.code} · ${p.uom}`;
  const base = { title: 'Thẻ kho', subtitle };
  if (!wide && ['lots', 'lot-filter', 'no-lot', 'staff', 'empty'].includes(state)) return mobileStockCard(state, id, p, subtitle);
  const bar = periodBar(LAST_MONTH, { asOf: state === 'loading' ? null : AS_OF });
  let content;
  if (state === 'loading') content = invLoading(['search', 'card', 'row', 'row']);
  else if (state === 'error') content = invEmpty({ title: 'Không tải được thẻ kho.', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false });
  else {
    const lot = state === 'lot-filter' ? 'DH2507' : null;
    const c = stockCard(id, lot);
    if (state === 'empty') Object.assign(c, { in: 0, out: 0, closing: c.opening, rows: [] });
    const tracked = p.lotTracked;
    const chips = tracked ? filterChips([['ALL', 'Tất cả lô', CARD_LINES[id].lots.reduce((s, l) => s + l[2], 0)], ...CARD_LINES[id].lots.map(([code, , close]) => [code, `Lô ${code}`, close])], lot || 'ALL')
      : note('Sản phẩm không quản lý theo lô.');
    const strip = `<div class="t7rp-strip">${[['Đầu kỳ', c.opening], ['Nhập', c.in], ['Xuất', c.out], ['Cuối kỳ', c.closing]].map(([k, val]) => `<div><small>${k}</small><b class="t7-mono">${formatQuantity(val)}</b></div>`).join('')}</div>`;
    const value = state === 'staff' || state === 'empty' ? '' : `${gap(12)}${totalLine('Giá trị cuối kỳ', money(lot ? 70 * 185000 : CARD_LINES[id].value))}`;
    const head = `${chips}${gap(12)}${strip}${value}${gap(12)}`;
    let list;
    if (!c.rows.length) list = invEmpty({ title: 'Không có biến động trong kỳ', desc: 'Đổi khoảng ngày hoặc sản phẩm để xem dữ liệu khác.', action: lot ? 'Xem tất cả' : 'Xem tháng trước', fill: false });
    else if (wide) {
      const edge = (label, val) => ['', '', `<b class="t7rp-edge">${esc(label)}</b>`, ...(tracked ? [''] : []), '', '', num(formatQuantity(val), true)];
      list = table([{ label: 'Ngày nghiệp vụ' }, { label: 'Chứng từ' }, { label: 'Diễn giải' }, ...(tracked ? [{ label: 'Lô' }] : []), { label: 'Nhập', numeric: true }, { label: 'Xuất', numeric: true }, { label: 'Tồn', numeric: true }],
        [edge('Tồn đầu kỳ', c.opening), ...c.rows.map((r) => [num(r.date), num(r.doc), `<span class="t7-cell14">${esc(cardTitle(r))}</span>`, ...(tracked ? [`<span class="t7-cell14">${esc(r.lotCode || '—')}</span>`] : []),
          num(r.delta > 0 ? formatQuantity(r.delta) : ''), num(r.delta < 0 ? formatQuantity(-r.delta) : ''), num(formatQuantity(r.balance))]), edge('Tồn cuối kỳ', c.closing)], { cls: 't7-table--click' });
    } else {
      const edge = (label, val) => `<div class="t7rp-edgerow"><span>${esc(label)}</span><b class="t7-mono">${esc(qty(val, p.uom))}</b></div>`;
      list = `<div class="t7-stack8">${edge('Tồn đầu kỳ', c.opening)}${c.rows.map((r) => listRow({ title: `${cardTitle(r)} ${r.doc}`, subtitle: [r.date, tracked && r.lotCode ? `Lô ${r.lotCode}` : '', r.actor].filter(Boolean).join(' · '),
        trailing: `<span class="t7rp-delta"><b class="t7-mono">${signedQty(r.delta)}</b><small class="t7-mono">Tồn ${formatQuantity(r.balance)}</small></span>` })).join('')}${edge('Tồn cuối kỳ', c.closing)}</div>`;
    }
    content = `${head}${list}`;
  }
  return page(v, { ...base, body: scroll(`${bar}${gap(12)}${content}`) });
}
```

### Biến động mẫu + iPhone Chi tiết biến động — `report.js:266-297`

```js
// ---------------------------------------------------------------- SCR-056 Chi tiết biến động
export const MOVES = {
  sale: { id: 'nob', lot: 'DH2509', kind: 'SALE', intent: 'SALE', doc: 'DH-261125-0047', delta: -13, before: 68, date: '25/11/2026', at: '25/11/2026 · 15:22', actor: BAO, value: -13 * 184000 },
  receipt: { id: 'nob', lot: 'DH2507', kind: 'RECEIPT', intent: 'RECEIPT', doc: 'PN-261128-02', delta: 30, before: 55, date: '28/11/2026', at: '28/11/2026 · 10:05', actor: HA, value: 30 * 188000 },
  count: { id: 'tylo', lot: 'TY2408', kind: 'COUNT_LOSS', intent: 'STOCKTAKE', reason: 'EXPIRED', doc: 'KK-261201-02', delta: -11, before: 11, date: '01/12/2026', at: '01/12/2026 · 08:30', actor: BAO, value: -11 * 74000 },
  'no-lot': { id: 'amx', lot: null, kind: 'SALE', intent: 'SALE', doc: 'DH-261121-0040', delta: -9, before: 39, date: '21/11/2026', at: '21/11/2026 · 17:48', actor: HA, value: -9 * 95500 },
};
/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA2 "Thanh tồn" — CSS .t7mvm): app bar "Chi tiết biến động"; thẻ đầu diễn giải + chứng từ | ±sl đvt (đỏ giảm / xanh tăng);
 * thanh tồn — phần giữ nguyên đặc, phần đổi kẻ sọc (đỏ giảm / xanh tăng) + "Trước n · Sau n đvt"; nhóm iOS Sản phẩm · Lô (không lô: bỏ) · Ngày nghiệp vụ · Ghi nhận ·
 * Người thực hiện · Tác động giá trị (nhân viên: bỏ); dòng bấm "Mở phiếu gốc" + "chứng từ · đã hoàn tất" ›. Không thanh đáy.
 */
function mobileMovement(m, p) {
  const after = m.before + m.delta;
  const max = Math.max(m.before, after) || 1;
  const keep = Math.round((Math.min(m.before, after) / max) * 100);
  const dir = m.delta < 0 ? 'is-out' : 'is-in';
  const rows = [['Sản phẩm', esc(p.name), false], ...(p.lotTracked && m.lot ? [['Lô', m.lot, true]] : []), ['Ngày nghiệp vụ', m.date, true], ['Ghi nhận', m.at, true], ['Người thực hiện', esc(m.actor), false],
    ...(m.value == null ? [] : [['Tác động giá trị', signedMoney(m.value), true]])];
  const card = `<div class="t7mvm-card"><div class="t7mvm-ch"><div><b>${esc(movementLabel(m.kind, m.intent, m.reason))}</b><span class="t7-mono">${esc(m.doc)}</span></div><b class="t7-mono ${dir}">${signedQty(m.delta)} ${esc(p.uom)}</b></div>
    <div class="t7mvm-meter ${dir}" role="img" aria-label="Tồn từ ${m.before} thành ${after} ${esc(p.uom)}"><span style="width:${keep}%"></span><i style="width:${100 - keep}%"></i></div>
    <div class="t7mvm-mk"><span>Trước <b class="t7-mono">${formatQuantity(m.before)}</b></span><span>Sau <b class="t7-mono">${esc(qty(after, p.uom))}</b></span></div></div>`;
  const group = `<dl class="t7mvm-group">${rows.map(([k, val, mono]) => `<div><dt>${k}</dt><dd${mono ? ' class="t7-mono"' : ''}>${val}</dd></div>`).join('')}</dl>`;
  const link = `<ul class="t7mvm-link"><li role="button">${icon('box')}<div><b>Mở phiếu gốc</b><span class="t7-mono">${esc(m.doc)} · đã hoàn tất</span></div>${icon('chevronRight')}</li></ul>`;
  return `<div class="t7-page t7mvm">${appBar('Chi tiết biến động', { leading: back() })}<div class="t7-scroll t7mvm-scroll">${card}${group}${link}</div></div>`;
}
/** state: sale | count | receipt | no-lot | loading | error */
export function movementDetailPage(state, v) {
  const wide = v.width >= 1024;
  const opts = { maxW: 960 };
  if (state === 'loading') return page(v, { ...opts, title: 'Chi tiết biến động', body: `<div class="t7-pad16">${invLoading(['heading', 'card', 'card'])}</div>` });
  if (state === 'error') return page(v, { ...opts, title: 'Chi tiết biến động', body: center(invEmpty({ title: 'Không tải được chi tiết biến động.', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })) });
```

### Điều hướng ca — `main.js:182-194`

```js
    case 'stock-report': {
      const sheet = { 'period-sheet': 'this', 'period-custom': 'custom', 'period-error': 'custom-error' }[v.state];
      // web ≥ 1024: tab "Báo cáo" của trang Kho (report-web.js, chốt Live 2026-12-02 PA1); iPhone giữ report.js.
      // web: Chọn kỳ là thả xuống dưới nút kỳ (report-web.js periodMenu, chốt Live 2026-12-02 PA1), không sheet.
      if (wide) { page = webReportPage(sheet ? 'this-month' : v.state, { periodMode: sheet || '' }); break; }
      page = stockReportPage(sheet ? 'this-month' : v.state, v);
      if (sheet) overlay = periodSheet(v.width, sheet);
      break;
    }
    // Thẻ kho web: trang toàn màn "‹ Kho · Báo cáo" (stock-card-web.js, chốt Live 2026-12-02 PA1); iPhone giữ report.js.
    case 'stock-card': if (wide) { page = webStockCardPage(v.state); location = '/warehouse/reports/stock/nob'; break; } page = stockCardPage(v.state, v); break;
    // SCR-056 web: hộp 640 trên Thẻ kho (movement-web.js, chốt Live 2026-12-02 PA1); iPhone giữ report.js.
    case 'movement': if (wide) { ({ page, overlay } = webMovementPage(v.state)); location = '/warehouse/reports/stock/nob'; break; } page = movementDetailPage(v.state, v); break;
```

### Khung tab / viên / thanh viên — `hub-web.js:56-58`, `ds.js:196-200`

```js
export const kho = (state, activeId, isOwner, body, over = {}) => `<div class="t7hw-page"><div class="t7k">${head(sub(state))}${tabs(activeId, isOwner, state === 'loaded', over)}<div class="t7k-body">${body}</div></div></div>`;
/** Nhóm nút viên lọc cấp 2 trong thẻ (chốt PA1): items = [[nhãn, số | null, đang chọn]]. Dùng ở Tồn kho, Chính sách tồn. */
export const seg = (items) => `<div class="t7k-seg" role="tablist">${items.map(([l, n, on]) => `<a class="t7k-pill${on ? ' is-on' : ''}" role="tab" aria-selected="${!!on}">${esc(l)}${n != null ? `<em>${n}</em>` : ''}</a>`).join('')}</div>`;
```

```js
export const mobileSwitch = (items, on) => `<nav class="t7msw" role="tablist">${items.map((t, i) => `<button type="button" role="tab" aria-selected="${i === on}"${i === on ? ' class="is-on"' : ''}>${esc(t)}</button>`).join('')}</nav>`;
/** Trang iPhone của mục có thanh chuyển, ca đang tải / lỗi / trống: app bar tên mục + ← "Quay về Kho" + thanh viên + thân (+ đáy). */
export const mobileTabPage = (title, sw, body, { cls = '', bottom = '' } = {}) => `<div class="t7-page${cls ? ` ${cls}` : ''}">${appBar(title, { leading: `<button type="button" class="t7-appbar__back" aria-label="Quay về Kho">${icon('arrowLeft')}</button>` })}${sw}${body}${bottom}</div>`;
export const closeBtn = () => `<button type="button" class="t7-appbar__back" aria-label="Đóng">${icon('close')}</button>`;
export const REPORT_TABS = ['Nhập – xuất – tồn', 'Lãi gộp', 'Nhập hàng theo NCC'];
```

### CSS ô tìm + icon ô — `t7.css:536-547`, `:572`

```css
.t7hw-search { display: flex; align-items: center; gap: 8px; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); color: var(--c45-v2-text-secondary); font-size: 20px; }
.t7hw-search input { flex: 1; min-width: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 22px; color: var(--c45-v2-text-primary); }
.t7hw-search input::placeholder { color: var(--c45-v2-text-muted); }
.t7hw-search kbd { padding: 0 6px; border: 1px solid var(--c45-v2-border-default); border-radius: 4px; font: 600 12px/18px var(--c45-v2-font-mono); color: var(--c45-v2-text-muted); }
.t7hw-card { background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; overflow: hidden; }
.t7hw-card__h { display: flex; align-items: center; gap: 8px; padding: 14px 16px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t7hw-card__h h2 { flex: 1; margin: 0; font-size: 16px; line-height: 24px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7hw-n { min-width: 22px; padding: 1px 8px; border-radius: 999px; background: var(--c45-v2-surface-canvas); font-size: 12px; line-height: 18px; font-weight: 700; text-align: center; color: var(--c45-v2-text-primary); }
.t7hw-link { display: inline-flex; align-items: center; gap: 2px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-brand) !important; }
.t7hw-link .icon { font-size: 16px; }
.t7hw-ic { flex: 0 0 36px; display: grid; place-items: center; width: 36px; height: 36px; border-radius: 8px; background: var(--c45-v2-surface-brand); color: var(--c45-v2-action-primary-default); font-size: 20px; }
.t7hw-ic--warn { background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); }
```

```css
.t7hw-ic--danger { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
```

### CSS bảng + không kết quả — `t7.css:608-632`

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
```

### CSS thẻ giữa — `t7.css:684-686`

```css
.t7sd-center { display: flex; flex-direction: column; align-items: center; gap: 6px; padding: 40px 16px; text-align: center; }
.t7sd-center b { font-size: 16px; line-height: 24px; color: var(--c45-v2-text-primary); }
.t7sd-center p { margin: 0 0 10px; font-size: var(--sh-fs-md); line-height: 20px; color: var(--c45-v2-text-secondary); }
```

### CSS hàng công cụ + viên — `t7.css:1058-1069`

```css
.t7k-tool { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 12px 16px; }
.t7k-seg { display: inline-flex; gap: 2px; padding: 3px; border-radius: 10px; background: var(--c45-v2-surface-canvas); border: 1px solid var(--c45-v2-border-default); }
.t7k-pill { display: inline-flex; align-items: center; gap: 6px; height: 32px; padding: 0 12px; border-radius: 7px; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); white-space: nowrap; cursor: pointer; }
.t7k-pill:hover { color: var(--c45-v2-text-primary); }
.t7k-pill em { font-style: normal; font-size: 12px; font-weight: 700; color: var(--c45-v2-text-muted); }
.t7k-pill.is-on { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-primary); box-shadow: 0 1px 2px rgb(14 17 22 / 10%); }
.t7k-pill.is-on em { color: var(--c45-v2-text-brand); }
.t7k-search { width: 320px; height: 40px; }
.t7pw-bar--chips { padding-top: 0; }

/* ================================================ SCR-007 Phiếu nhận hàng web — chốt Impeccable Live 2026-12-02 (PA3 cột NCC trái, receipt-web.js, tiền tố t7rl-) */
.t7k-tool .t7-btn .icon { font-size: 18px; }
```

### CSS Diễn giải hai dòng — `t7.css:1104-1105`

```css
.t7vl-b { display: block; font-weight: 600; line-height: 20px; }
.t7vl-s { display: block; font-size: 12px; line-height: 16px; color: var(--c45-v2-text-secondary); }
```

### CSS báo cáo web chung — `t7.css:1121-1128`

```css
.t7rr-right { display: flex; align-items: center; gap: 12px; margin-left: auto; }
.t7rr-search { width: 260px; height: 40px; }
.t7rr-period { height: 40px; gap: 6px; }
.t7rr-period .icon { font-size: 16px; }
.t7rr-sub { padding: 0 16px 10px; font-size: 12px; line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7rr-table th:first-child, .t7rr-table td:first-child { padding-left: 16px; }
.t7rr-foot { display: flex; justify-content: space-between; gap: 16px; padding: 12px 16px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7rr-foot b { margin-left: 8px; font-size: 15px; color: var(--c45-v2-text-primary); }
```

### CSS trang luồng rộng — `t7.css:1175-1213`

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

### CSS dải số — `t7.css:1382-1384`

```css
.t7cr1-strip { display: grid; grid-template-columns: repeat(4, 1fr); background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; overflow: hidden; }
.t7cr1-strip > div { display: flex; flex-direction: column; gap: 2px; padding: 14px 20px; } .t7cr1-strip > div + div { border-left: 1px solid var(--c45-v2-border-default); }
.t7cr1-strip span { font-size: 12px; font-weight: 600; color: var(--c45-v2-text-secondary); } .t7cr1-strip b { font-size: 20px; line-height: 30px; font-weight: 600; } .t7cr1-strip .is-w { background: var(--c45-v2-surface-canvas); }
```

### CSS hộp — `t7.css:1399-1405`, `:1428-1431`, `:1466`, `:1484-1488`

```css
.t7cp-d { display: flex; flex-direction: column; max-height: calc(100% - 64px); background: var(--c45-v2-surface-default); border-radius: 16px; box-shadow: var(--c45-v2-elevation-e4); overflow: hidden; }
.t7cp-d > footer { display: flex; justify-content: flex-end; gap: 8px; padding: 14px 24px; border-top: 1px solid var(--c45-v2-border-default); }
.t7cp-h { display: flex; justify-content: space-between; align-items: center; padding: 18px 24px 0; } .t7cp-h h2 { margin: 0; font-size: 18px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7cp-b { display: flex; flex-direction: column; align-items: flex-start; gap: 10px; padding: 10px 24px 20px; overflow: auto; } .t7cp-b > p { margin: 0; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7cp-n { align-self: stretch; display: grid; grid-template-columns: 1fr 1fr; margin-top: 6px; border: 1px solid var(--c45-v2-border-default); border-radius: 10px; }
.t7cp-n > div { display: flex; flex-direction: column; gap: 2px; padding: 12px 16px; } .t7cp-n > div + div { border-left: 1px solid var(--c45-v2-border-default); } .t7cp-n span { font-size: 12px; font-weight: 600; color: var(--c45-v2-text-secondary); } .t7cp-n b { font-size: 20px; line-height: 30px; font-weight: 600; }
.t7cp-cap { margin-top: 8px; font-size: 12px; font-weight: 700; color: var(--c45-v2-text-secondary); text-transform: uppercase; }
```

```css
.t7cs-d { margin-top: 56px; } .t7cs-d > footer { justify-content: flex-start; } .t7cp-h { align-items: flex-start; }
.t7cs-t { display: flex; gap: 12px; align-items: flex-start; } .t7cs-t > span:last-child { display: flex; flex-direction: column; gap: 2px; } .t7cs-t small { font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7cs-dl { display: grid; grid-template-columns: 1fr auto; margin: 0; font-size: var(--sh-fs-sm); } .t7cs-dl dt, .t7cs-dl dd { padding: 9px 0; border-bottom: 1px dashed var(--c45-v2-border-default); } .t7cs-dl dt { color: var(--c45-v2-text-secondary); } .t7cs-dl dd { margin: 0; text-align: right; font-weight: 600; }
.t7cs-d .t7cp-b { align-items: stretch; }
.t7pf-sk { display: flex; flex-direction: column; gap: 12px; padding: 20px; }
.t7pd-dl { grid-template-columns: auto 1fr; } .t7pd-dl dt { padding-right: 16px; } .t7pd-dl dt:last-of-type, .t7pd-dl dd:last-of-type { border-bottom: 0; }
.t7pd-prod { display: flex; align-items: center; justify-content: space-between; padding: 10px 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 8px; cursor: pointer; } .t7pd-prod span { display: flex; flex-direction: column; } .t7pd-prod b { font-size: var(--sh-fs-sm); font-weight: 600; } .t7pd-prod small { font-size: 12px; color: var(--c45-v2-text-secondary); } .t7pd-prod .icon { color: var(--c45-v2-text-secondary); }
.t7rn-wrap > .t7-banner + .t7pd1 { margin-top: 12px; }
.t7pd-acts .t7-btn--secondary.t7-btn--danger, .t7pf-end .t7-btn--secondary.t7-btn--danger { color: var(--c45-v2-text-danger); border-color: var(--c45-v2-text-danger); }
.t7pd-dl dd { text-align: left; }
```

### CSS NXT web, thả xuống, thẻ kho web, biến động web — `t7.css:1510-1540`

```css
/* Báo cáo NXT web lần 2 — "Thẻ bảng có nhóm cột" (report-web.js, chốt Live 2026-12-02 PA1; tiền tố t7nx-) */
.t7nx1-s { margin: 0 16px 12px; } .t7nx1-s b { font-size: 16px; white-space: nowrap; }
.t7nx1-g th { padding-top: 8px; padding-bottom: 4px; border-bottom: 0; font-size: 11px; text-transform: uppercase; letter-spacing: .02em; color: var(--c45-v2-text-muted); text-align: center; } .t7nx1-g th[colspan] { border-bottom: 2px solid var(--c45-v2-border-default); }
.t7nx-in { color: var(--c45-v2-text-brand); } .t7nx-out { color: var(--c45-v2-text-danger); }
.t7nx-d { display: block; font-size: 11px; } .t7nx-d.is-up { color: var(--c45-v2-text-brand); } .t7nx-d.is-dn { color: var(--c45-v2-text-danger); }
.t7nx1-t tr.is-idle td { color: var(--c45-v2-text-muted); } .t7nx1-t tr.is-idle .t7sw-name b { color: var(--c45-v2-text-secondary); }

/* Chọn kỳ web — thả xuống 320 dưới nút kỳ (report-web.js periodMenu, chốt Live 2026-12-02 PA1) */
.t7nxp-w { position: relative; display: inline-flex; } .t7rr-period.is-open { border-color: var(--c45-v2-action-primary-default); box-shadow: 0 0 0 3px var(--c45-v2-surface-brand); }
.t7nxp { position: absolute; top: calc(100% + 6px); right: 0; z-index: 6; background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; box-shadow: 0 12px 32px rgba(16, 24, 40, .14); }
.t7nxp1 { width: 320px; padding: 6px; } .t7nxp1 ul { list-style: none; margin: 0; padding: 0; } .t7nxp1 li { display: flex; align-items: center; justify-content: space-between; padding: 10px 12px; border-radius: 8px; cursor: pointer; } .t7nxp1 li span { display: flex; flex-direction: column; } .t7nxp1 b { font-size: var(--sh-fs-sm); font-weight: 600; } .t7nxp1 small { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7nxp1 li.is-sel { background: var(--c45-v2-surface-brand); } .t7nxp1 li.is-sel .icon { color: var(--c45-v2-action-primary-default); } .t7nxp-c { margin-top: 4px; border-top: 1px solid var(--c45-v2-border-default); } .t7nxp-c .icon { color: var(--c45-v2-text-secondary); } .t7nxp-c.is-open { border-radius: 8px 8px 0 0; }
.t7nxp-cust { display: flex; flex-direction: column; gap: 10px; padding: 10px 12px 8px; } .t7nxp-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; } .t7nxp-f { display: flex; flex-direction: column; gap: 4px; } .t7nxp-f .t7-label { font-size: 12px; } .t7nxp-f .t7-input .icon { margin-right: 8px; color: var(--c45-v2-text-secondary); }
.t7nxp-cust .t7-error { margin: -4px 0 0; } .t7nxp-cust footer { display: flex; justify-content: flex-end; gap: 8px; }
.t7nxp1:has(.t7nxp-cust) { width: 360px; } .t7nxp-2 > * { min-width: 0; } .t7nxp-f .t7-input { min-width: 0; width: 100%; } .t7nxp-f .t7-input input { min-width: 0; width: 100%; }

/* Thẻ kho web — trang toàn màn (stock-card-web.js, chốt Live 2026-12-02 PA1) */
.t7kc-s { margin: 0 16px 12px; } .t7kc-s b { font-size: 18px; white-space: nowrap; } .t7kc-s .is-in b { color: var(--c45-v2-text-brand); } .t7kc-s .is-out b { color: var(--c45-v2-text-danger); }
.t7kc-t { font-size: var(--sh-fs-sm); } .t7kc-t th:first-child, .t7kc-t td:first-child { padding-left: 16px; }
.t7kc-edge td { background: var(--c45-v2-surface-canvas); font-weight: 700; }
.t7k-seg .t7k-pill em { margin-left: 6px; font-style: normal; font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7kc-nolot { display: flex; align-items: center; gap: 8px; margin: 0; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); } .t7kc-nolot .icon { font-size: 16px; }
.t7kc-t td.t7nx-in, .t7nx1-t td.t7nx-in { color: var(--c45-v2-text-brand); } .t7kc-t td.t7nx-out, .t7nx1-t td.t7nx-out { color: var(--c45-v2-text-danger); }

/* Chi tiết biến động web — hộp 640 trên Thẻ kho (movement-web.js, chốt Live 2026-12-02 PA1) */
.t7kc-t tr.is-sel td { background: var(--c45-v2-surface-brand); }
.t7mv-hero { display: grid; grid-template-columns: 1fr auto 1fr; align-items: center; gap: 12px; padding: 16px 20px; border-radius: 12px; background: var(--c45-v2-surface-canvas); } .t7mv-hero > div:not(.t7mv-arrow) { display: flex; flex-direction: column; } .t7mv-hero > div:last-of-type { align-items: flex-end; }
.t7mv-hero span { font-size: 12px; color: var(--c45-v2-text-secondary); } .t7mv-hero b { font-size: 32px; line-height: 38px; font-weight: 700; } .t7mv-hero > small { grid-column: 1 / -1; margin-top: -6px; font-size: 12px; color: var(--c45-v2-text-secondary); text-align: center; }
.t7mv-arrow { display: flex; flex-direction: column; align-items: center; gap: 2px; color: var(--c45-v2-text-muted); } .t7mv-arrow em { padding: 2px 10px; border-radius: 999px; background: var(--c45-v2-surface-default); font-style: normal; font-size: var(--sh-fs-sm); font-weight: 700; } .t7mv-arrow .is-out { color: var(--c45-v2-text-danger); } .t7mv-arrow .is-in { color: var(--c45-v2-text-brand); } .t7mv-arrow .icon { font-size: 20px; }
.t7mv-h { list-style: none; margin: -4px 0 0; padding: 0; display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; } .t7mv-h li { position: relative; display: flex; flex-direction: column; gap: 2px; padding-top: 30px; } .t7mv-h i { position: absolute; top: 0; left: 0; width: 24px; height: 24px; display: grid; place-items: center; border-radius: 50%; background: var(--c45-v2-surface-brand); color: var(--c45-v2-text-brand); } .t7mv-h i .icon { font-size: 14px; }
.t7mv-h li:not(:last-child)::after { content: ''; position: absolute; top: 12px; left: 30px; right: 4px; height: 2px; background: var(--c45-v2-border-default); } .t7mv-h b { font-size: var(--sh-fs-sm); font-weight: 600; } .t7mv-h small { font-size: 12px; color: var(--c45-v2-text-secondary); }
```

### CSS iPhone NXT, sheet Chọn kỳ, Thẻ kho, Biến động — `t7.css:2438-2558`

```css
/* ---------------------------------------------------------------- SCR-055 Báo cáo nhập – xuất – tồn iPhone (chốt Impeccable Live 2026-12-05, PA1 "Dải số + nhóm iOS") — report.js mobileStockReport */
.t7nxm .t7nxm-top { flex: 0 0 auto; display: flex; flex-direction: column; gap: 10px; padding: 8px 16px 12px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t7nxm .t7nxm-prow { display: flex; align-items: center; gap: 10px; }
.t7nxm .t7nxm-period { flex: none; display: inline-flex; align-items: center; gap: 6px; height: 34px; padding: 0 10px; border: 1px solid var(--c45-v2-border-default); border-radius: 17px; background: var(--c45-v2-surface-default); font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-primary); cursor: pointer; }
.t7nxm .t7nxm-period svg { width: 16px; height: 16px; color: var(--c45-v2-text-secondary); }
.t7nxm .t7nxm-asof { min-width: 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7nxm .t7nxm-search { display: flex; align-items: center; gap: 8px; height: 40px; padding: 0 12px; border-radius: 10px; background: var(--c45-v2-neutral-150); font-size: var(--sh-fs-md); color: var(--c45-v2-text-muted); }
.t7nxm .t7nxm-search svg { width: 18px; height: 18px; }
.t7nxm .t7nxm-scroll { padding: 16px 16px 24px; background: var(--c45-v2-surface-canvas); }
.t7nxm .t7nxm-strip { display: grid; grid-template-columns: 0.8fr 0.9fr 1.5fr; margin: 0 0 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7nxm .t7nxm-strip > div { display: flex; flex-direction: column; gap: 2px; padding: 10px 12px; }
.t7nxm .t7nxm-strip > div + div { border-left: 1px solid var(--c45-v2-border-default); }
.t7nxm .t7nxm-strip dt { font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); white-space: nowrap; }
.t7nxm .t7nxm-strip dd { margin: 0; font-size: 17px; line-height: 24px; font-weight: 700; color: var(--c45-v2-text-primary); white-space: nowrap; }
.t7nxm .t7nxm-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7nxm .t7nxm-group > li { position: relative; display: flex; align-items: center; gap: 10px; min-height: 58px; padding: 10px 8px 10px 16px; cursor: pointer; }
.t7nxm .t7nxm-group > li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7nxm .t7nxm-group > li > svg { flex: none; width: 18px; height: 18px; color: var(--c45-v2-text-muted); }
.t7nxm .t7nxm-t { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 3px; }
.t7nxm .t7nxm-t > b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7nxm .t7nxm-io { display: flex; gap: 8px; font-family: var(--c45-v2-font-mono, monospace); font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7nxm .is-in { color: var(--c45-v2-text-success); font-weight: 600; }
.t7nxm .is-out { color: var(--c45-v2-text-danger); font-weight: 600; }
.t7nxm .is-zero { color: var(--c45-v2-text-muted); }
.t7nxm .t7nxm-r { flex: none; display: flex; flex-direction: column; align-items: flex-end; gap: 2px; }
.t7nxm .t7nxm-r b { font-size: 15px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7nxm .t7nxm-r b small { font-family: var(--c45-v2-font-sans); font-size: var(--sh-fs-xs); font-weight: 500; color: var(--c45-v2-text-secondary); }
.t7nxm .t7nxm-r > small { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7nxm .t7nxm-foot { margin: 10px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-muted); }
.t7nxm .t7nxm-strip.is-masked { grid-template-columns: 1fr 1fr; }
.t7nxm .t7nxm-search .is-val { flex: 1; color: var(--c45-v2-text-primary); }
.t7nxm .t7nxm-search button { display: grid; place-items: center; width: 28px; height: 28px; margin-right: -6px; padding: 0; border: 0; background: transparent; color: var(--c45-v2-text-muted); cursor: pointer; }
.t7nxm .t7nxm-empty { padding: 32px 8px; }
/* ---------------------------------------------------------------- Sheet Chọn kỳ iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS") — report.js mobilePeriodSheet, dùng chung báo cáo */
.t7pkm.t7-sheet { background: var(--c45-v2-surface-canvas); }
.t7pkm .t7pkm-head { display: flex; justify-content: space-between; gap: 12px; padding: 4px 16px 12px; }
.t7pkm .t7pkm-head h2 { margin: 0; font-size: 20px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7pkm .t7pkm-head p { margin: 2px 0 0; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7pkm .t7pkm-x { flex: 0 0 36px; display: grid; place-items: center; width: 36px; height: 36px; margin: -4px -8px 0 0; padding: 0; border: 0; border-radius: 50%; background: var(--c45-v2-neutral-200); color: var(--c45-v2-text-secondary); font-size: 18px; cursor: pointer; }
.t7pkm .t7pkm-body { padding: 0 16px; }
.t7pkm .t7pkm-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7pkm .t7pkm-group + .pk-group { margin-top: 12px; }
.t7pkm .t7pkm-group > li { position: relative; display: flex; align-items: center; gap: 10px; min-height: 52px; padding: 8px 12px 8px 16px; cursor: pointer; }
.t7pkm .t7pkm-group > li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7pkm .t7pkm-group > li > div { flex: 1; display: flex; flex-direction: column; gap: 2px; }
.t7pkm .t7pkm-group b { font-size: 15px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7pkm .t7pkm-group small { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7pkm .t7pkm-ck { color: var(--c45-v2-text-brand); }
.t7pkm .t7pkm-ck svg { width: 20px; height: 20px; }
.t7pkm .t7pkm-dates > li > span { flex: 1; font-size: var(--sh-fs-md); color: var(--c45-v2-text-primary); }
.t7pkm .t7pkm-dates > li > svg { width: 18px; height: 18px; color: var(--c45-v2-text-muted); }
.t7pkm .t7pkm-act { padding: 16px 16px 0; }
.t7pkm .t7pkm-group.is-invalid { border-color: var(--c45-v2-text-danger); }
.t7pkm .t7pkm-dates .is-err { color: var(--c45-v2-text-danger); }
.t7pkm .t7pkm-err { margin: 6px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-danger); }
/* ---------------------------------------------------------------- Thẻ kho iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS") — report.js mobileStockCard */
.t7skm .t7skm-top { flex: 0 0 auto; display: flex; flex-direction: column; gap: 10px; padding: 8px 16px 12px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t7skm .t7skm-prow { display: flex; align-items: center; gap: 10px; }
.t7skm .t7skm-period { flex: none; display: inline-flex; align-items: center; gap: 6px; height: 34px; padding: 0 10px; border: 1px solid var(--c45-v2-border-default); border-radius: 17px; background: var(--c45-v2-surface-default); font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-primary); }
.t7skm .t7skm-period svg { width: 16px; height: 16px; color: var(--c45-v2-text-secondary); }
.t7skm .t7skm-asof { min-width: 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7skm .t7skm-scroll { padding: 16px 16px 24px; background: var(--c45-v2-surface-canvas); }
.t7skm .t7skm-strip { display: grid; grid-template-columns: repeat(4, 1fr); margin: 0; border: 1px solid var(--c45-v2-border-default); border-radius: 12px 12px 0 0; background: var(--c45-v2-surface-default); }
.t7skm .t7skm-strip > div { display: flex; flex-direction: column; gap: 2px; padding: 10px 12px; }
.t7skm .t7skm-strip > div + div { border-left: 1px solid var(--c45-v2-border-default); }
.t7skm .t7skm-strip dt { font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); }
.t7skm .t7skm-strip dd { margin: 0; font-size: 17px; line-height: 24px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7skm .t7skm-val { display: flex; justify-content: space-between; align-items: center; margin: 0 0 16px; padding: 10px 12px; border: 1px solid var(--c45-v2-border-default); border-top: 0; border-radius: 0 0 12px 12px; background: var(--c45-v2-neutral-100, var(--c45-v2-surface-default)); font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7skm .t7skm-val b { font-size: 15px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7skm .is-in { color: var(--c45-v2-text-success) !important; }
.t7skm .is-out { color: var(--c45-v2-text-danger) !important; }
.t7skm .t7skm-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7skm .t7skm-group > li { position: relative; display: flex; align-items: center; gap: 10px; min-height: 56px; padding: 10px 8px 10px 16px; cursor: pointer; }
.t7skm .t7skm-group > li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7skm .t7skm-group > li > svg { flex: none; width: 18px; height: 18px; color: var(--c45-v2-text-muted); }
.t7skm .t7skm-group > li.t7skm-edge { min-height: 44px; justify-content: space-between; padding-right: 16px; background: var(--c45-v2-neutral-100, var(--c45-v2-surface-canvas)); font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); cursor: default; }
.t7skm .t7skm-edge b { font-size: 15px; color: var(--c45-v2-text-primary); }
.t7skm .t7skm-t { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 1px; }
.t7skm .t7skm-t > b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7skm .t7skm-t > span { font-size: 12px; line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7skm .t7skm-n { flex: none; display: flex; flex-direction: column; align-items: flex-end; gap: 2px; }
.t7skm .t7skm-n b { font-size: 16px; font-weight: 700; }
.t7skm .t7skm-n small { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7skm .t7skm-d { flex: 0 0 40px; padding-top: 12px; font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7skm .t7skm-strip.is-solo { margin-bottom: 16px; border-radius: 12px; }
.t7skm .t7skm-nolot { margin: 0; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7skm .t7skm-empty { padding: 24px 8px; }
.t7skm .t7skm-chips { display: flex; gap: 6px; overflow-x: auto; }
.t7skm .t7skm-chips button { flex: none; height: 32px; padding: 0 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 16px; background: var(--c45-v2-surface-default); font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7skm .t7skm-chips b { margin-left: 2px; font-weight: 600; color: var(--c45-v2-text-muted); }
.t7skm .t7skm-chips .is-on { border-color: var(--c45-v2-text-primary); background: var(--c45-v2-text-primary); color: var(--c45-v2-text-inverse); }
.t7skm .t7skm-chips .is-on b { color: inherit; opacity: .7; }
/* ---------------------------------------------------------------- SCR-056 Chi tiết biến động iPhone (chốt Impeccable Live 2026-12-05, PA2 "Thanh tồn") — report.js mobileMovement */
.t7mvm .t7mvm-scroll { padding: 16px 16px 24px; background: var(--c45-v2-surface-canvas); }
.t7mvm .is-out { color: var(--c45-v2-text-danger) !important; }
.t7mvm .t7mvm-group { margin: 0; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7mvm .t7mvm-group > div { position: relative; display: flex; justify-content: space-between; align-items: center; gap: 12px; min-height: 46px; padding: 0 16px; }
.t7mvm .t7mvm-group > div + div::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7mvm .t7mvm-group dt { font-size: var(--sh-fs-md); color: var(--c45-v2-text-secondary); }
.t7mvm .t7mvm-group dd { margin: 0; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-primary); text-align: right; }
.t7mvm .t7mvm-card { padding: 16px; border: 1px solid var(--c45-v2-border-default); border-radius: 16px; background: var(--c45-v2-surface-default); margin-bottom: 16px; }
.t7mvm .t7mvm-ch { display: flex; justify-content: space-between; align-items: flex-start; gap: 12px; }
.t7mvm .t7mvm-ch > div { display: flex; flex-direction: column; gap: 2px; }
.t7mvm .t7mvm-ch > div b { font-size: 18px; line-height: 24px; color: var(--c45-v2-text-primary); }
.t7mvm .t7mvm-ch > div span { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7mvm .t7mvm-ch > b { font-size: 20px; font-weight: 700; }
.t7mvm .t7mvm-meter { display: flex; height: 10px; margin-top: 16px; border-radius: 5px; background: var(--c45-v2-neutral-150); overflow: hidden; }
.t7mvm .t7mvm-meter span { background: var(--c45-v2-action-primary-default); }
.t7mvm .t7mvm-meter i { background: repeating-linear-gradient(45deg, var(--c45-v2-text-danger) 0 4px, transparent 4px 8px); opacity: .45; }
.t7mvm .t7mvm-mk { display: flex; justify-content: space-between; margin-top: 8px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7mvm .t7mvm-mk b { color: var(--c45-v2-text-primary); }
.t7mvm .t7mvm-link { margin: 16px 0 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); }
.t7mvm .t7mvm-link li { display: flex; align-items: center; gap: 12px; min-height: 56px; padding: 8px 8px 8px 16px; cursor: pointer; }
.t7mvm .t7mvm-link li > svg:first-child { width: 20px; height: 20px; color: var(--c45-v2-text-brand); }
.t7mvm .t7mvm-link li > svg:last-child { width: 18px; height: 18px; color: var(--c45-v2-text-muted); }
.t7mvm .t7mvm-link div { flex: 1; display: flex; flex-direction: column; gap: 2px; }
.t7mvm .t7mvm-link b { font-size: 15px; color: var(--c45-v2-text-brand); }
.t7mvm .t7mvm-link span { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7mvm .is-in { color: var(--c45-v2-text-success) !important; }
.t7mvm .t7mvm-meter.is-out span, .t7mvm .t7mvm-meter.is-in span { background: var(--c45-v2-action-primary-default); color: inherit !important; }
.t7mvm .t7mvm-meter.is-in i { background: repeating-linear-gradient(45deg, var(--c45-v2-text-success) 0 4px, transparent 4px 8px); }
```

### CSS thanh viên — `t7.css:2739-2743`

```css
.t7msw { flex: 0 0 auto; display: flex; gap: 8px; padding: 10px 16px 2px; overflow-x: auto; scrollbar-width: none; background: var(--c45-v2-surface-default); }
.t7msw::-webkit-scrollbar { display: none; }
.t7msw button { flex: none; height: 32px; padding: 0 14px; border: 1px solid var(--c45-v2-border-default); border-radius: 16px; background: var(--c45-v2-surface-default); font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); white-space: nowrap; cursor: pointer; }
.t7msw .is-on { border-color: transparent; background: var(--c45-v2-text-primary); color: var(--c45-v2-surface-default); }
.t7msw:has(+ .t7-scroll) { padding-bottom: 12px; border-bottom: 1px solid var(--c45-v2-border-default); }
```
