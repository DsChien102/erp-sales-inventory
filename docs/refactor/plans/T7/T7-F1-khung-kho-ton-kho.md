# T7-F1 Khung Kho + Home iPhone + Tồn kho (SCR-090, SCR-001) — Implementation Plan

> Phase: 10-8 (Theme 7 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-14, kể cả các mục "Mặc định Claude chọn") | Làm ✅ | Review ✅ (lượt 2, chờ `db_check.sh`)
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 7 (Kho & Giá vốn)" (kể cả "Rà luồng 2026-12-06", "Bổ sung 2026-12-07"); mục "Theme 7" → "Quy ước chung cho mọi plan G5" (cấu trúc code, SQL, `tools/db_check.sh`).

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** Web (≥ 1024) có trang **Kho** một khung (đầu trang "Kho" + 6 tab gạch chân có số việc chờ) và tab **Tồn kho** là bảng đủ ngang; iPhone có **Home Kho** lưới 2 cột (bỏ trang khu vực SCR-091…096) và **Tồn kho** thẻ có thước tồn — đúng prototype Theme 7 đã chốt; RPC trả thêm số sản phẩm / mốc dữ liệu cho đầu trang và mục tiêu + lô gần hạn nhất cho từng dòng.

**Architecture:** Không thêm shell route: các route Kho giữ nguyên chỗ trong `ShellRoute(StoreShell)` (StoreShell bó 1120 canh giữa = `.t7k`). Trang gốc của một tab **đã chuyển** tự bọc thân bằng `WarehouseWebFrame` ở khổ rộng (khung tự cuộn, tự tạo `WarehouseHubCubit` khởi đầu bằng tóm tắt đệm sẵn ở `WarehouseHubRepository` → đổi tab không nháy số); route gốc tab dùng `WarehouseTabPage` (khổ rộng không hiệu ứng chuyển trang, khổ hẹp như cũ). `/warehouse` khổ rộng chuyển hướng `/warehouse/stock`; khổ hẹp là Home lưới. `StockListPage` giữ cubit, rẽ `StockListNarrow` / `StockListWide`.

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system`; Postgres (Supabase) migration.

**Nguồn hình:** `specs/themes/theme-07/03.design/prototype/html/app/{hub-web.js, stock-web.js, hub.js (mobileHubBody), stock.js (mobileStockList), data.js, ds.js}`, `styles/t7.css`. Không dựng theo các câu "Flutter: …" trong `cases.js` (đó là app cũ).

## Thiết kế chung cho T7-F1…F12

Người dùng duyệt 2026-12-14 cùng plan này, kể cả các dòng "**Mặc định Claude chọn**".

### Chia plan (làm theo thứ tự)

Theo 6 tab của trang Kho web (`cases.js` GROUPS). Số ca = `cases.js` (2026-12-14), mỗi ca × 390 / 1280 trừ ca chỉ một khổ.

| Plan | Màn | Ca | Ghi chú |
|---|---|---|---|
| **F1** | Khung Kho web + Home iPhone SCR-090 + Tồn kho SCR-001 | 4 + 8 | Plan này. Bỏ SCR-091…096 |
| F2 | Chi tiết tồn SCR-003 (web hộp 900 trên bảng) + sheet lô / nguồn (iPhone) + Lịch sử giá vốn (hộp 640 / sheet) + So sánh NCC P5 | 8 + 3 + 4 + 4 | Dựng **hạ tầng hộp giữ route** `InventorySubroutePage` (chép `SalesSubroutePage`, không import chéo feature) — lần đầu cần |
| F3 | Chính sách tồn SCR-062 / 063 (tab Ngưỡng tồn · Cận hạn; web hộp 560 có thước) + sheet sửa ngưỡng / số ngày riêng / thêm SP (iPhone) + Ngưỡng một SP (iPhone) | 16 + 4 + 5 | Bật tab "Chính sách tồn" trong khung |
| F4 | Nhận hàng: danh sách SCR-007 + phiếu đã ghi SCR-011 (web hộp 960) + kết quả SCR-012 (web = toast + hộp) | 7 + 5 + 2 | Bật tab "Nhận hàng" |
| F5 | Lập phiếu nhận SCR-008 → 009 → 084 → 010 (web trang toàn màn "‹ Kho · Nhận hàng" 3 bước; iPhone "Từng bước") + sheet chọn SP / đơn vị | 7 + 4 + 5 + 2 + 6 | |
| F6 | Kiểm kê: danh sách SCR-042 + tạo phiên SCR-043 | 6 + 11 | Bật tab "Kiểm kê" |
| F7 | Kiểm kê: đếm mù SCR-044 + đếm lại SCR-045 + kết quả SCR-047 (web hộp 960 biên bản) | 13 + 6 + 3 | |
| F8 | Tab Giá trị kho (SCR-072 gộp thẻ Chương trình NCC) + Chốt kỳ SCR-074 + kết quả SCR-077 | 8 + 14 + 4 | Bật tab "Giá trị kho"; iPhone thanh viên Giá vốn \| Chương trình NCC (`mobileSwitch`) |
| F9 | Chương trình NCC P1 + tạo / sửa P2 + chi tiết P3 | 9 + 14 + 12 | |
| F10 | Ghi nhận chiết khấu P4 + kết quả | 9 + 4 | |
| F11 | Tab Báo cáo: NXT SCR-055 (+ thả xuống kỳ) + thẻ kho + chi tiết biến động SCR-056 | 9 + 6 + 6 | Bật tab "Báo cáo"; iPhone thanh viên NXT \| Lãi gộp \| Nhập hàng theo NCC |
| F12 | Lãi gộp + Nhập hàng theo NCC (trong tab Báo cáo) | 7 + 5 | |

### Mặc định dùng chung

- **Ngưỡng web = 1024** (`warehouseUsesWebLayout(Size)` = `width >= VBreakpoints.desktop`), như prototype (`main.js:63`) và T8 / T5-F5 trở đi; 840…1023 dùng bố cục iPhone (StoreShell < 1024 cũng chưa có thanh bên). **Mặc định Claude chọn.**
- **Nguồn:** web = `app/*-web.js`; iPhone = hàm `mobile*` / nhánh iPhone ghi trong memory "theme7-iphone-dang-lam" (vd. `mobileStockList`, `.t7sm`). So **mọi ca** (như T5-F*, thay quy ước G5 cũ "chỉ trạng thái chính").
- **Khung web:** trang gốc tab đã chuyển tự bọc `WarehouseWebFrame(active: WarehouseTab.<x>, child: …)` ở khổ rộng và đổi route của nó sang `WarehouseTabPage`; F1 chỉ Tồn kho. Tab chưa chuyển vẫn bấm được — mở trang cũ (không khung).
- **Màn con web:** xem / sửa nhỏ = hộp giữ route trên bảng tab (`InventorySubroutePage` — route trong StoreShell, hộp vẽ ở Overlay gốc bằng `OverlayPortal`, phủ cả thanh bên; xem T7-F2 'Thay đổi so với Thiết kế chung'); luồng nhiều bước = trang toàn màn có thanh bên, nút "‹ Kho · <tab>"; web không có trang kết quả (toast + mở chi tiết vừa tạo). iPhone: màn kết quả đóng bằng × "Đóng"; trang đích mở từ Home có ← "Quay về Kho".
- **Bỏ phân vai trò** (memory "khong-phan-vai-tro", rà luồng 2026-12-06): Flutter bỏ mọi nhánh `isOwner` / `ownerOnly` của UI Kho. **Server giữ nguyên** việc che số tài chính / chặn RPC chủ (`financial_masked`, `v_is_owner` ở `20261112001`, `20261113001`, `20261116001`, `20261117001`, `20261119001`, `get_warehouse_hub_summary`): app chỉ có tài khoản chủ nên không thấy khác; trường bị che (`null`) hiện "—". **Mặc định Claude chọn** — đổi server là việc riêng nếu sau này có nhân viên.
- **Dữ liệu mẫu test** chép đúng `app/data.js` (8 sản phẩm, mốc 01/12/2026 09:41); chuỗi mẫu chỉ ở `test/`.
- **Ảnh:** chụp lại bằng `node tools/capture.mjs <màn>` lúc viết plan (prototype đổi sau ảnh 2026-12-07 — commit eee228765), chép `plans/T7/img/T7-F<n>/proto-<màn>__<ca>-390|1280.png`. Ảnh cũ `img/G5-*` và golden G5 giữ tới plan thay màn đó thì xoá.

### Rà luồng 2026-12-06 / bổ sung 2026-12-07 → plan

| Điểm (PLAN.md dòng Theme 7) | Plan | Loại |
|---|---|---|
| Bỏ phân vai trò, mọi tài khoản vào mọi màn | F1 (Hub, khung, `WarehouseHubCubit`) + mỗi plan bỏ nhánh của màn mình | UI |
| Số trên tab web theo từng ca (Kiểm kê = phiên dở, Giá trị kho = số việc trên dải, kho trống không số) | F1 (Q7) | UI + dữ liệu thật |
| Kho trống có "Lập phiếu nhận" (iPhone) | F1 (Q14) | UI |
| Số chương trình đạt mốc = 1 | — (dữ liệu mẫu) | mẫu |
| Chi tiết tồn dùng chỉ báo chính (Tylosin "Có lô hết hạn"); sheet Nguồn: dòng Nhận hàng gần nhất có ›; So sánh NCC "Xem chương trình" (hai khổ); bỏ ca Nhận hàng mở từ Chi tiết tồn | F2 | UI |
| iPhone sheet sửa số ngày cận hạn riêng (thước có lô, "Dùng mặc định" trong Nâng cao) | F3 | UI |
| Phiếu An Việt chỉ "Tính vào Chiết khấu đạt mốc"; PN-261201-01 nội dung riêng; "Xem phiếu" từ kết quả mở phiếu vừa ghi; hàng không theo lô không tính lô ("3 lô") | F4 (kết quả → phiếu vừa ghi; đếm lô) · còn lại mẫu — đã làm ở F4 (Q2, Q16) | UI + mẫu |
| Đếm mù → Đếm lại → Kết quả một mạch KK-261201-01 | F7 | mẫu |
| Chốt kỳ ca "Đã công bố" chỉ đọc; nút chốt kỳ: có lần tính chờ → "Tiếp tục chốt kỳ" mở lần tính, đã công bố → ẩn | F8 | UI |
| Báo cáo Nhập hàng theo NCC tháng 11 từ 4 phiếu (15.002.000 đ); Minh Dũng 28/11 Nobivac 30 hộp | F12 / F2 | mẫu |
| Mọi ca của một màn cùng tiêu đề | mọi plan | UI |
| `capture.mjs` không chụp ca chỉ-web ở khổ iPhone | — (công cụ, đã sửa) | — |

## Global Constraints

- Chữ, câu lỗi, tên + tham số RPC giữ nguyên trừ điều ghi ở Quyết định. Chữ mới lấy **nguyên văn** từ code prototype bên dưới.
- Không đổi màu / font Mosaic. Màu `context.vColors` (tên thật: `background` = canvas, `surface`, `surfaceAlt`, `surfaceBrand`, `borderDefault`, `borderStrong`, `borderInput`, `borderBrand`, `textPrimary` / `textSecondary` / `textMuted` / `textBrand`, `primary`, `success(Bg)`, `warning(Bg)`, `danger(Bg)`, `info(Bg)` — **không** có `textWarning` / `textDanger`: dùng `warning` / `danger`) hoặc `VColors.neutral150` / `neutral200`; khoảng cách `VSpacing`, bo `VRadius`. Giá trị không có token ghi số kèm `// t7.css:<dòng>` (vd. `#E5A41F` warning-400, `#B53232` danger-500, `#E8F6EC` primary-100 CSS — **khác** `VColors.primary100` `#DDEBE0`, `#FFF4D6` / `#8A5A00` số vàng Home).
- **Cỡ chữ (bài học T5-F8):** token Flutter không trùng CSS (`bodyDefault` 14/22 w500, `bodySmall` 13/20 w500, `caption` 12/18 w600, `headingH3` 18/26 w700, `headingH2` 22/32 w700). Mọi cỡ ghi ở Quyết định phải ra **đúng số** (`copyWith(fontSize:, height: lh/fs, fontWeight:)` + comment dòng CSS).
- **Độ đậm:** rule CSS không ghi `font-weight` = **w400** (vd. `.t7k-title p`, `.t7sm-txt span`, `.t7sm-scale`, `.t7sw-name small`, `.t7sw-foot`, `.t7hw1-start p`, `.t7hbm-grid button > span`); `<b>` không có rule độ đậm = w700. Không để mặc định w600 của `caption` / w500 của `bodySmall`.
- **Số:** chữ số `font-family: mono` (`.t7-mono`) dùng `VTypography` mono của DS (JetBrains Mono) + `FontFeature.tabularFigures()`.
- **Thanh trên iPhone:** `VAppBar` có `subtitle` (DS 56 + vạch 1; prototype `.t7-appbar` 57, `--sub` 64 — `t7.css:39-40`), nút ← 48 `VIcons.arrowLeft`, tiêu đề 18/26 w700 trái, phụ đề 12/18 w600 `textSecondary` (`t7.css:44-45`). Kiểm cặp ảnh, lệch chiều cao thanh ≤ 8 px ghi Kết quả, không tự vẽ thanh khác.
- **Ranh giới feature (SCOPE 3.1):** code mới trong `features/inventory/`. **Không** sửa `core/router/app_router.dart`, `store_shell.dart` (Q2, Q11). `cd apps/erp && dart run tool/check_feature_imports.dart` không thêm vi phạm.
- **SQL:** sửa thẳng migration gốc (`20261110001_inventory_core.sql`, `20261112001_inventory_stock_view.sql`) theo "Quy tắc migration"; **lệnh DB người dùng tự chạy** (memory "khong-tu-chay-db"): plan ghi lệnh `tools/db_check.sh --no-reset inventory_stock_view inventory_core` để người dùng chạy và dán kết quả.
- **Kiểm test:** file test nào có sửa thì chạy **cả file** (không `--plain-name`). Không `flutter test` toàn app.
- **Golden:** viền nhóm có con `Material` màu → `DecorationPosition.foreground` (bài học T5-F9); không bọc `TickerMode(false)` quanh host tự tải; review **tự mở từng cặp ảnh**, không tin bảng lệch của người làm.

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | `bool warehouseUsesWebLayout(Size size) => size.width >= VBreakpoints.desktop;` ở `logic/hub/warehouse_layout.dart` (logic thuần, nhận `Size`). Mọi màn Kho rẽ khổ bằng hàm này; `inventoryIsWide` cũ giữ cho màn chưa chuyển | Thiết kế chung |
| Q2 | **Route giữ nguyên chỗ** (không `ShellRoute` mới — `ShellRoute` bọc `Navigator` con trong khung cuộn sẽ lỗi bố cục, và đổi hình cây theo đường dẫn làm mất state Navigator; route đích nằm dưới shell mới còn có thể bị go_router dựng thêm trang cha khi `push` từ PCC / đối tác). Đổi duy nhất: `GoRoute('/warehouse/stock')` (`stock_routes.dart:9`) chuyển `builder` → `pageBuilder: (c, s) => WarehouseTabPage(key: s.pageKey, name: s.name, child: StockListPage(…))`. `WarehouseTabPage<T> extends Page<T>` (`presentation/hub/warehouse_tab_page.dart`, một lớp cho hai khổ — `Page.canUpdate` so `runtimeType`): `PageRoute` có `transitionDuration` = 0 khi `warehouseUsesWebLayout(MediaQuery.sizeOf(navigator!.context))`, còn lại 300 ms + `Theme.of(context).pageTransitionsTheme.buildTransitions` (khuôn `SalesSubroutePage`, `sales_subroute_page.dart:63-66, 187-201`). Giữ mọi đường dẫn + tên route (`app_router.dart:693/696` đối tác, `product_pcc_parts.dart:68` PCC, `stocktake_rules.dart:57-61`, `reports_models.dart:381`) | Đổi tab web không trượt trang; không rủi ro điều hướng |
| Q3 | **Tab:** `enum WarehouseTab { stock, receipts, stocktakes, valuation, reports, policy }` ở `presentation/hub/warehouse_tabs.dart` với `label` ("Tồn kho", "Nhận hàng", "Kiểm kê", "Giá trị kho", "Báo cáo", "Chính sách tồn" — `hub-web.js:34`), `icon` (`VIcons.warehouse`, `cloudUpload`, `checkList`, `coins`, `history`, `shield`; prototype `listCheck` không có trong `VIcons` → `checkList`), `route` (`/warehouse/stock`, `/warehouse/receipts`, `/warehouse/stocktakes`, `/warehouse/costing`, `/warehouse/reports/stock`, `/warehouse/stock-policy`) | `hub-web.js:34-54` |
| Q4 | **`/warehouse`**: `GoRoute.redirect` → khổ rộng (`warehouseUsesWebLayout(MediaQuery.sizeOf(context))`) và `state.uri.path == '/warehouse'` → `'/warehouse/stock'`. `WarehouseHubPage` thêm phòng khi kéo cửa sổ từ hẹp sang rộng: `LayoutBuilder` rộng → `addPostFrameCallback(context.go('/warehouse/stock'))`, vẽ `SizedBox.shrink()`. "Quản lý" trên thanh bên vẫn sáng (`more_entries.dart:76` `matchPrefixes` có `/warehouse`) | Web mở Kho = tab Tồn kho (`hub-web.js:62-65`) |
| Q5 | **Bỏ trang khu vực SCR-091…096 (hai khổ).** `/warehouse/area/:areaId` giữ thành redirect: `inventory`→`/warehouse/stock`, `movement`→`/warehouse/receipts`, `control`→`/warehouse/stocktakes`, `valuation`→`/warehouse/costing`, `history`→`/warehouse/reports/stock`, `setup`→`/warehouse/stock-policy`, khác → `/warehouse`. Xoá `warehouse_area_page.dart`, `warehouse_entries.dart` (grep 2026-12-14: chỉ hub page / area page / hub routes dùng) | Memory "theme7-iphone-dang-lam" 2026-12-05 |
| Q6 | **RPC `get_warehouse_hub_summary`** (sửa thẳng `20261110001_inventory_core.sql:1045-1150`) trả thêm ở **mức trên** (cả nhánh `activated = false`): `warehouse_name` ← `inventory.warehouses.display_name` của `v_actor->>'warehouse_id'` (như `list_stock_overview`), `as_of` ← `now()`, `product_count` ← `count(*)` của cùng truy vấn `_product_stock_rows` ở bước 3 (nhánh chưa kích hoạt: `0`). Không đổi tham số, khoá cũ giữ. **Mặc định Claude chọn** (đầu trang web + phụ đề Home cần "8 sản phẩm · Dữ liệu đến …") | `hub-web.js:31`, `hub.js:101` |
| Q7 | **Số tab / số thẻ Home** (`int warehouseTabCount(WarehouseTab tab, WarehouseHubSummary s)` ở `logic/hub/warehouse_hub_view.dart`): chưa kích hoạt → 0; `stock` = `problems?.count ?? 0`; `stocktakes` = `openStocktakes`; `valuation` = `(programsReached > 0 ? 1 : 0) + (costRunsPending > 0 ? 1 : 0)` (số **việc**, không cộng "Kỳ chưa chốt" — `hub-web.js:41`); còn lại 0. Số 0 → ẩn viên. Hub chưa tải xong / lỗi → ẩn mọi viên | `hub-web.js:36-43`, `hub.js:89` |
| Q8 | **Phụ đề đầu trang / Home** (`String? warehouseHeadSubtitle(WarehouseHubSummary s)`): kích hoạt → `"<warehouseName> · <productCount> sản phẩm · Dữ liệu đến <HH:mm, dd/MM/yyyy>"` (`formatStockContextAsOf(asOf)` có sẵn, giờ máy); chưa kích hoạt → `"<warehouseName> · Chưa có biến động"`; thiếu `asOf` (máy chủ chưa áp migration) → bỏ đoạn "Dữ liệu đến"; hub đang tải / lỗi → `null` (ẩn) | `hub-web.js:31`, `hub.js:101` |
| Q9 | **Bỏ vai trò:** `WarehouseHubCubit` bỏ tham số `isOwner`, `WarehouseHubLoaded` bỏ `isOwner`; Home luôn 6 thẻ, phụ đề Báo cáo luôn "Thẻ kho, biến động, lãi gộp, nhập hàng theo NCC" | Thiết kế chung |
| Q10 | **Số tab không cũ, không nháy:** `WarehouseHubRepository` giữ `WarehouseHubSummary? get lastSummary` (gán sau mỗi `getSummary()` thành công; repository là `LazySingleton` — `injection.dart:91`). `WarehouseHubCubit({required WarehouseHubRepository repository})`: trạng thái đầu = `lastSummary != null ? WarehouseHubLoaded(lastSummary) : WarehouseHubLoading()`; `refresh()` tải lại, đang `Loaded` thì không phát `Loading`, lỗi khi đã có dữ liệu thì giữ dữ liệu cũ. `WarehouseWebFrame` (StatefulWidget) tự tạo cubit ở `initState` + `refresh()`, `close` ở `dispose` ⇒ mỗi lần vào một tab (route mới) là một lần tải, số cũ hiện ngay | Thay shell giữ cubit (Q2) |
| Q11 | **Bó bề ngang: không đổi `store_shell.dart`.** StoreShell bọc route Kho trong `VContentWidth` 1120 canh giữa (`store_shell.dart:219`) — trùng `.t7k { max-width: 1120px; margin: 0 auto }`; khung chỉ thêm đệm 28/32/40. Trang Kho cũ giữ nguyên bó như nay | `t7.css:1045` |
| Q12 | **`WarehouseWebFrame({required WarehouseTab active, required Widget child, Widget? stickyBottom})`** (`presentation/hub/warehouse_web_frame.dart`) ← `.t7hw-page` + `.t7k`: `ColoredBox(background)` → `SingleChildScrollView` (khung **sở hữu** cuộn; `child` không tự cuộn, cao theo nội dung) → `Padding(fromLTRB(32, 28, 32, 40))` → `Column(crossAxisAlignment: stretch)`: (a) đầu trang `Row(crossAxisAlignment: baseline)`: "Kho" 22/32 w700 `textPrimary`, khe 12, phụ đề Q8 13/20 **w400** `textSecondary` một dòng `ellipsis`; (b) thanh tab: lề 16 trên / 20 dưới, vạch dưới 1 `borderStrong`, khe 4, cuộn ngang khi chật; mỗi tab đệm `10/12/12/12`, icon 18 + khe 6 + nhãn 15/20 w600 `textSecondary`, đang chọn `textBrand` + gạch 2 `primary` đè vạch; rê chuột → `textPrimary`; viên số `warningBg` / `warning` 12/18 w700 min 20 đệm 0/6 bo 999. Tab: `Semantics(button, selected)`, `InkWell` → `context.go(tab.route)` (tab đang chọn không làm gì); `Key('warehouse_tab_<name>')`; (c) `child`. `stickyBottom` để F5 / F8 (thanh dính đáy) — F1 không dùng | `t7.css:528, 1045-1057` |
| Q13 | **Nhóm nút viên** `WarehouseSegmented` (`presentation/hub/warehouse_segmented.dart`, dùng lại ở F3/F4/F6/F11) ← `.t7k-seg/.t7k-pill`: rãnh `canvas` viền 1 `borderDefault` bo 10 đệm 3 khe 2; viên cao 32 đệm 0/12 bo 7, 13 w600 `textSecondary`, số 12 w700 `textSecondary` cách nhãn 12 (gap 6 + `margin-left` 6 — `t7.css:1530` `.t7k-seg .t7k-pill em` đứng sau đè `:1062` / `:1064`; sửa 2026-12-14 theo ảnh proto, review R7); viên chọn nền `surface` + bóng `0 1 2 rgba(14,17,22,.10)`, chữ `textPrimary`, số vẫn `textSecondary`. Tham số `List<WarehouseSegment> items` (`label`, `int? count`), `int selected`, `ValueChanged<int> onSelected`; `Semantics(selected:)` | `t7.css:1059-1064` |
| Q14 | **iPhone Tồn kho `StockListNarrow`** ← `mobileStockList` (`stock.js:115-136`): `VAppBar(title: 'Tồn kho', subtitle: contextLine khi có dữ liệu, leading: ← 'Quay về Kho')` (← `pop` hoặc `go('/warehouse')`); dải công cụ (chỉ khi có dữ liệu) nền `surface`, đệm 12/16, khe 10, vạch dưới: ô tìm 40 bo 10 nền `VColors.neutral150`, icon tìm 18, chữ 14/20 w500, gợi ý "Tên, mã sản phẩm hoặc mã vạch", nút × 36 (icon 20) khi có chữ — focus: viền `primary` nền `surface`; dưới là `K7FilterChips` giữ (Tất cả n · Hết hàng · Tồn thấp · Cận hạn · Hết hạn), lề âm 16 để cuộn sát mép. Thân đệm 12/16/32, thẻ cách 8. Tải: `InventoryLoading(['search','row','row','row','row'])`; lỗi / bị chặn: `InventoryEmpty` giữa "Không thể tải dữ liệu tồn kho" + `e.userMessage()` + "Thử lại"; kho trống: giữa "Chưa có dữ liệu tồn kho" + "Kho chưa có hàng. Lập phiếu nhận đầu tiên để bắt đầu theo dõi tồn kho." + "Lập phiếu nhận" (`context.push('/warehouse/receipts/new')`, rà luồng 2026-12-06); dữ liệu cũ: `InventoryStale('Dữ liệu có thể đã cũ', 'Hãy làm mới trước khi sử dụng.', 'Làm mới')` + khe 12 trên chồng thẻ; không ra: `InventoryEmpty` "Không có kết quả phù hợp" / "Thử tên, mã sản phẩm hoặc chọn bộ lọc khác." / "Xóa tìm kiếm và bộ lọc" | `stock.js:115-136` |
| Q15 | **Thẻ iPhone `StockMobileCard`** ← `mobileStockCard` + `.t7sm-card`: đệm 12/14, viền 1 `borderDefault`, bo 12, nền `surface`, khe dọc 8. Hàng trên: tên 15/20 w600 + mã 13/18 **w400** `textSecondary` \| số khả dụng mono 20/24 w700 (0 → `danger`) + đvt 13 **w400** `textSecondary`, canh đường chân chữ, khe 4. Thước `StockMeterBar` (Q16). Chân (chỉ khi có badge hoặc dòng lô): vạch trên 1, đệm trên 8, `Wrap(spacing 8, runSpacing 6)`: badge nhỏ (đệm 2/8, 12/18 w600, nền `dangerBg`/`warningBg`, chữ `danger`/`warning`) **chỉ khi** chỉ báo chính có tone; dòng lô 12/16 w600 `danger`/`warning` (Q17). Chạm thẻ → `context.push('/warehouse/stock/<id>', extra: name)`; `Key('stock_row_<productId>')` | `stock.js:101-112`, `t7.css:1611-1630` |
| Q16 | **Thước** `StockMeterView? stockMeterView(StockOverviewItem i)` (`logic/stock/stock_list_view.dart`): `cap = targetLevel ?? threshold`; `cap == null` → `StockMeterView.none()` (rãnh gạch đứt 6 / khe 4 màu `neutral200`, dưới "Chưa có ngưỡng tồn"); có → `fill = min(1, available / cap)`, `tick = threshold / cap`, `tone` = `danger` (khả dụng 0) / `warning` (≤ ngưỡng) / `ok`. Vẽ: cao 6 bo 3 rãnh `VColors.neutral200`; đầy `primary` / `#E5A41F` / `#B53232`; vạch ngưỡng rộng 2, nhô 3 trên + dưới, `textPrimary`. Dưới thước (lề trên −4): "Ngưỡng <n>" trái, "Mục tiêu <n> <đvt>" phải, 12/16 **w400** `textSecondary` số đều. `cap == 0` → coi như `fill = 0`, `tick = 0` (tránh chia 0) | `stock.js:88-99`, `t7.css:1620-1626` |
| Q17 | **Dòng lô** `StockLotNote? stockLotNote(StockOverviewItem i)`: `nearestLot` hết hạn → `danger` "Lô <mã> hết hạn <HSD> · <formatStockQuantity(physical, uom)>"; cận hạn → `warning` "Lô <mã> hết hạn <HSD> · còn <days> ngày"; khác → `null`. HSD = `LotDate.format()` (`30/12/2026`, `11/2027`) | `stock.js:76-82` |
| Q18 | **RPC `list_stock_overview`** (sửa thẳng `20261112001_inventory_stock_view.sql:12-68`) thêm mỗi dòng: `target_level` ← `product_stock_policies.target_level`; `nearest_lot` ← lô **đầu tiên** của sản phẩm theo lô (`tracking_mode = 'lot'`) có `stock_balances.physical_quantity > 0` ở kho hiện tại, xếp `_lot_expiry_end(expiry_date, expiry_precision) asc nulls last, lot_code asc` (lô hết hạn đứng trước lô cận hạn, rồi lô sớm nhất — đúng `nearestLot` web và `lotNote` iPhone); dạng **y như một phần tử `lots` của `get_stock_detail`** (`lot_id, lot_code, expiry_date, expiry_precision, physical, is_expired, is_near_expiry, days_to_expiry`, cùng biểu thức + `_near_expiry_days(p_tenant_id, p.id)`), không có → `null`. Viết bằng `left join lateral (… limit 1)`. Model: `StockOverviewItem` thêm `num? targetLevel`, `StockLot? nearestLot` (dùng `StockLot.fromJson` có sẵn); thiếu khoá → `null` | Web cột "Ngưỡng / mục tiêu", "Lô gần hạn nhất"; iPhone thước + dòng lô |
| Q19 | **Web tab Tồn kho `StockListWide`** ← `stock-web.js`: (a) dữ liệu cũ: dải `.t7sw-stale` trên thẻ (viền 1 `warning`, bo 12, nền `warningBg`, đệm 10/12/10/14, khe 10, icon `VIcons.warning` 18 `warning`, chữ 14 `textPrimary` "**Dữ liệu có thể đã cũ.** Hãy làm mới trước khi sử dụng.", nút "Làm mới" `secondary` `small`), khe 16; (b) thẻ `.t7hw-card` (nền `surface`, viền 1, bo 12, cắt góc): hàng công cụ đệm 12/16, hai đầu: `WarehouseSegmented` 5 lọc có số (tải: không số) \| ô tìm 320 × 40 (viền 1 `borderInput` bo 8, icon 20 `textSecondary`, chữ 14/22, gợi ý `textMuted`; rỗng → phím "/" (đệm 0/6, viền 1 `borderDefault` bo 4, mono 12/18 w600 `textMuted`); có chữ → nút × 28 icon 18); (c) bảng Q20; (d) chân "Hiển thị <n> / <tổng> sản phẩm" đệm 12/16, 13 **w400** `textSecondary`. Không ra: trong thẻ dưới hàng công cụ, vạch trên, đệm 48/16, giữa: "Không có kết quả phù hợp" 16/24 w700, "Thử tên, mã sản phẩm hoặc chọn bộ lọc khác." 14 w400 `textSecondary` (đệm dưới 12), nút `secondary` "Xóa tìm kiếm và bộ lọc". Kho trống / lỗi: thẻ `.t7hw1-start` đệm 20/16 khe 12: ô icon 36 bo 8 (`surfaceBrand`/`primary` icon `inbox`; lỗi `dangerBg`/`danger` icon `error`) + tiêu đề 16/24 w600 + câu 14/20 w400 `textSecondary` (đệm 4 trên, 12 dưới) + nút ("Lập phiếu nhận" `primary` / "Thử lại" `secondary`). Tải: thẻ có hàng công cụ (lọc không số) + đầu bảng + 6 dòng khung xương (rộng 180/60/60/70/90/100, cao 14 bo 4) | `stock-web.js:24-44`, `t7.css:540, 572-576, 608-636` |
| Q20 | **Bảng web** (tự dựng `Row`, không `K7Table`): đầu 40 nền `background`, vạch trên + dưới, chữ 12/18 w700 `textSecondary`; dòng cao 56 (đệm 8/12), vạch dưới, rê chuột nền `background`, con trỏ tay, Enter / Space mở. Cột (đệm ngang 12 mỗi ô): Sản phẩm `Expanded` (tên 14/20 w600 + "<mã>[ · theo lô]" 12/16 w400 `textSecondary`) · Khả dụng 120 phải (mono 15 w700, 0 → `danger`; đvt 12 w400 `textSecondary` cách 4) · Tồn vật lý 104 phải (mono 14 w400) · Ngưỡng / mục tiêu 176 phải (mono "n / m" hoặc "Chưa đặt" `textMuted`) · Lô gần hạn nhất 152 (HSD mono 14 w500 — hết hạn `danger`, cận hạn `warning` — + "Lô <mã>" 12/16 w400; không có lô "—" `textMuted`) · Chỉ báo 196 (`StockIndicatorBadge` có sẵn, chỉ báo chính theo lọc) · › 32 (`chevronRight` 18 `textMuted`). Độ rộng cột đo từ ảnh 1280 (HTML bảng tự co) — **Mặc định Claude chọn**, lệch ≤ 12 px ghi Kết quả. Bấm dòng → `context.push('/warehouse/stock/<id>', extra: name)` (F2 đổi thành hộp); `Key('stock_row_<productId>')` | `stock-web.js:13-20, 37-38`, `t7.css:608-628` |
| Q21 | **Phím "/"**: khi tab Tồn kho web đang hiện và tiêu điểm không ở ô nhập, gõ "/" → focus ô tìm (`CallbackShortcuts` + `Focus` quanh thân tab; bỏ qua khi `FocusManager.primaryFocus?.context` thuộc `EditableText`) | Phím gợi ý có trên ảnh |
| Q22 | **Bỏ cột chi tiết web cũ:** xoá `K7Split` + `StockDetailPanel` khỏi `stock_list_page.dart`, `StockListState.selectedProductId` / `selected`, `StockListCubit.select()` (grep 2026-12-14 trước khi xoá: `grep -rn "StockDetailPanel\|selectedProductId\|\.select(" apps/erp/lib/features/inventory apps/erp/test/features/inventory`) và 5 test `*_1280` liên quan cột phải trong `stock_list_page_test.dart` | `stock-web.js:4` "bỏ cột chi tiết bên phải" |
| Q23 | **Home iPhone `WarehouseHubPage`** ← `mobileHubBody` (`hub.js:84-100`): `VAppBar(title: 'Kho', subtitle: Q8, leading ← 'Quay lại' → go('/more'))` giữ thanh dưới (nhánh "Thêm"); thân nền `background` đệm 12/16/24: ô tìm (nút) 40 bo 10 nền `VColors.neutral200`, icon 18, chữ 14 `textMuted` "Tên, mã sản phẩm hoặc mã vạch" → `context.push('/warehouse/stock?focus=1')` (`StockListPage(autofocusSearch: true)`); chưa kích hoạt: `VBanner` info "Kho chưa có hàng" / "Tạo phiếu nhận đầu tiên để bắt đầu theo dõi tồn kho và biến động." + nút "Lập phiếu nhận" (→ `/warehouse/receipts/new`), lề trên 12; lưới 2 cột khe 8 lề trên 12 (`GridView`/`Wrap` hai cột bằng nhau, thẻ cao tối thiểu 120 — các thẻ cùng hàng cao bằng nhau): thẻ đệm 12 viền 1 bo 12 nền `surface`; hàng đầu (lề dưới 8): ô icon 32 bo 8 nền `#E8F6EC` icon 18 `textBrand` \| viên số mono 13/22 w700 nền `#FFF4D6` chữ `#8A5A00` min 24 đệm 0/8 bo 12 (ẩn khi 0); tiêu đề 15/20 w700; phụ đề 12/16 w400 `textSecondary` (khe 4). Thẻ + phụ đề theo `hub.js:89-97` bỏ vai trò (Q9); Giá trị kho khi có việc: ghép các phần **khác 0** "<n> chương trình đạt mốc" · "<n> lần tính chờ công bố" (prototype luôn in cả hai — **sửa kèm**: tránh "0 lần tính …"). Bấm thẻ → `context.push(tab.route)`; `Key('hub_tile_<name>')`. Tải: `InventoryLoading(['search','card','row','row'])`; lỗi: `InventoryEmpty` "Chưa tải được Kho" + `e.userMessage()` + "Thử lại" (giữ). Bỏ: "Cần chú ý", 3 nút nhanh, "Quản lý kho" | `hub.js:84-104`, `t7.css:2725-2736` |
| Q24 | **`StockListPage`** thêm `bool autofocusSearch = false` (query `focus=1` ở `stock_routes.dart`), giữ `initialQuery` (`q=`), `stale`, `initialFilter`; trang giữ một `TextEditingController` + `FocusNode` dùng chung hai khổ (đổi bề ngang không mất chữ); rẽ `warehouseUsesWebLayout(MediaQuery.sizeOf(context))` → `WarehouseWebFrame(active: WarehouseTab.stock, child: StockListWide(…))` (không `Scaffold` / app bar) / `StockListNarrow` | Hai khổ một trạng thái |
| Q25 | `/warehouse/stock` mở trong khung: `checkStale` khi app quay lại (giữ `WidgetsBindingObserver`) và sau khi đóng chi tiết (giữ) | Giữ hành vi |

## Ảnh

Nguồn: `tools/proto-final/` **chụp lại 2026-12-14** (`node tools/capture.mjs hub`, `… stock`). Đã chép `img/T7-F1/` (20 ảnh). Hub chỉ iPhone (`only: 'iphone'`). Cột Flutter: golden Task 8.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| hub__loaded | ![](img/T7-F1/proto-hub__loaded-390.png) | ![](img/T7-F1/flutter-hub__loaded-390.png) | — (web = stock__loaded) | — |
| hub__not-activated | ![](img/T7-F1/proto-hub__not-activated-390.png) | ![](img/T7-F1/flutter-hub__not-activated-390.png) | — (= stock__empty) | — |
| hub__loading | ![](img/T7-F1/proto-hub__loading-390.png) | ![](img/T7-F1/flutter-hub__loading-390.png) | — | — |
| hub__error | ![](img/T7-F1/proto-hub__error-390.png) | ![](img/T7-F1/flutter-hub__error-390.png) | — | — |
| stock__loaded | ![](img/T7-F1/proto-stock__loaded-390.png) | ![](img/T7-F1/flutter-stock__loaded-390.png) | ![](img/T7-F1/proto-stock__loaded-1280.png) | ![](img/T7-F1/flutter-stock__loaded-1280.png) |
| stock__filter-low | ![](img/T7-F1/proto-stock__filter-low-390.png) | ![](img/T7-F1/flutter-stock__filter-low-390.png) | ![](img/T7-F1/proto-stock__filter-low-1280.png) | ![](img/T7-F1/flutter-stock__filter-low-1280.png) |
| stock__search | ![](img/T7-F1/proto-stock__search-390.png) | ![](img/T7-F1/flutter-stock__search-390.png) | ![](img/T7-F1/proto-stock__search-1280.png) | ![](img/T7-F1/flutter-stock__search-1280.png) |
| stock__no-result | ![](img/T7-F1/proto-stock__no-result-390.png) | ![](img/T7-F1/flutter-stock__no-result-390.png) | ![](img/T7-F1/proto-stock__no-result-1280.png) | ![](img/T7-F1/flutter-stock__no-result-1280.png) |
| stock__stale | ![](img/T7-F1/proto-stock__stale-390.png) | ![](img/T7-F1/flutter-stock__stale-390.png) | ![](img/T7-F1/proto-stock__stale-1280.png) | ![](img/T7-F1/flutter-stock__stale-1280.png) |
| stock__empty | ![](img/T7-F1/proto-stock__empty-390.png) | ![](img/T7-F1/flutter-stock__empty-390.png) | ![](img/T7-F1/proto-stock__empty-1280.png) | ![](img/T7-F1/flutter-stock__empty-1280.png) |
| stock__loading | ![](img/T7-F1/proto-stock__loading-390.png) | ![](img/T7-F1/flutter-stock__loading-390.png) | ![](img/T7-F1/proto-stock__loading-1280.png) | ![](img/T7-F1/flutter-stock__loading-1280.png) |
| stock__error | ![](img/T7-F1/proto-stock__error-390.png) | ![](img/T7-F1/flutter-stock__error-390.png) | ![](img/T7-F1/proto-stock__error-1280.png) | ![](img/T7-F1/flutter-stock__error-1280.png) |

Bề ngang khác (không có prototype): `flutter-stock__loaded-1024.png` (bảng vừa 1024 − 84 thanh bên, cột Sản phẩm co), `flutter-stock__loaded-900.png` (bố cục iPhone, Q1).

## Bảng "Đang làm gì"

| Chỗ | Hiện tại | Sau F1 |
|---|---|---|
| `/warehouse` iPhone | Hub: ô tìm, 3 nút nhanh, "Cần chú ý", "Quản lý kho" 6 khu | Lưới 2 cột 6 thẻ (Q23) |
| `/warehouse` web | Hub hai cột trong 720 | Chuyển hướng `/warehouse/stock` (Q4) |
| `/warehouse/area/:id` | Trang khu vực | Chuyển hướng tới màn đích (Q5) |
| `/warehouse/stock` iPhone | `VStockRow` + chip | Thẻ có thước + dòng lô (Q14–Q17) |
| `/warehouse/stock` web | Bó 1160, bảng 4 cột + cột chi tiết phải | Trong khung Kho, bảng 7 cột, bấm dòng mở chi tiết (Q19–Q22) |
| Tab Nhận hàng … Chính sách tồn (web) | Trang riêng | Vẫn trang cũ (không khung) — F3…F12 chuyển |

## Review Focus

1. Kéo cửa sổ qua lại mốc 1024 khi đang ở `/warehouse` hoặc `/warehouse/stock` có chữ tìm → không mất chữ tìm / lọc, `/warehouse` rộng tự sang tab Tồn kho (Task 4 test `resize_hub_to_wide_goes_stock`, Task 7 test `resize_keeps_query`).
2. Nhận hàng xong quay lại tab Tồn kho → số tab cập nhật mà không nháy ẩn (Task 3 test `refresh_keeps_loaded_while_fetching`, `cubit_starts_from_last_summary`; Task 4 test `frame_shows_cached_counts_then_refreshes`).
3. Gõ "/" trong ô tìm hoặc ô khác → ký tự vào ô, không nhảy tiêu điểm (Task 7 test `slash_in_field_types_slash`).
4. Sản phẩm không theo lô, lô không HSD, HSD theo tháng, cap = 0 → không lỗi, không chia 0, "—" / "Chưa đặt" đúng (Task 1 SQL ca, Task 3 test `meter_cap_zero`, `lot_note_month_precision`).
5. Máy chủ chưa áp migration (thiếu `product_count` / `nearest_lot` / `target_level`) → app vẫn chạy: phụ đề bỏ đoạn thiếu, thước dùng ngưỡng (Task 2 test `missing_new_keys_are_null`).

---

### Task 0: Test giữ hành vi trên code cũ

**Files:** Test: `apps/erp/test/features/inventory/presentation/stock/stock_list_page_test.dart`, `stock_flow_test.dart`, `stock_routes_test.dart`, `test/features/inventory/presentation/hub/*.dart`

- [ ] **Step 1:** `cd apps/erp && flutter test test/features/inventory/presentation/stock test/features/inventory/presentation/hub test/features/inventory/logic/stock` — ghi số đạt / lỗi vào Kết quả (mốc trước khi sửa).
- [ ] **Step 2:** Ghi bảng test sẽ **xoá / viết lại** (Q5, Q22, Q23): `warehouse_hub_pages_test.dart` (mọi test khu vực, nút nhanh, "Cần chú ý", chủ / nhân viên, hai cột web), `warehouse_hub_receipt_entry_test.dart` (`quick_action_*`, `area_entry_*`), `warehouse_hub_routes_test.dart` (`area_route_opens_area`, `valuation_area_redirects_non_owner`), `stock_list_page_test.dart` (`list_detail_ready_1280`, `row_tap_changes_aside_not_route_1280`, `selected_falls_back_to_first_visible_1280`, `aside_error_shows_retry_1280`, `refresh_reloads_aside_1280`). Hành vi giữ (viết lại theo widget mới): lọc chip, tìm, rỗng, xoá lọc, dữ liệu cũ + làm mới, chạm dòng mở `/warehouse/stock/:id`, `/inventory` → Kho, banner kho trống → `/warehouse/receipts/new`.

### Task 1: SQL — tóm tắt Hub + danh sách tồn (Q6, Q18)

**Files:**
- Modify: `supabase/migrations/20261110001_inventory_core.sql` (`get_warehouse_hub_summary`)
- Modify: `supabase/migrations/20261112001_inventory_stock_view.sql` (`list_stock_overview`)
- Modify: `supabase/tests/inventory_core.sql`, `supabase/tests/inventory_stock_view.sql`
- Modify: `apps/erp/test/features/inventory/data/inventory_core_sql_contract_test.dart`, `stock_view_sql_contract_test.dart`

- [ ] **Step 1: Test hợp đồng (đỏ).** `inventory_core_sql_contract_test.dart`: test `hub_summary_returns_head_fields` — thân `get_warehouse_hub_summary` chứa `'warehouse_name'`, `'as_of'`, `'product_count'` ở **cả hai** `jsonb_build_object` mức trên. `stock_view_sql_contract_test.dart`: test `overview_returns_target_and_nearest_lot` — thân `list_stock_overview` chứa `'target_level'`, `'nearest_lot'`, `left join lateral`, `_near_expiry_days(p_tenant_id, p.id)`, `nulls last`.
- [ ] **Step 2:** `cd apps/erp && flutter test test/features/inventory/data/inventory_core_sql_contract_test.dart test/features/inventory/data/stock_view_sql_contract_test.dart` → FAIL.
- [ ] **Step 3: Sửa SQL** theo Q6 / Q18 (khoá ← nguồn: `warehouse_name ← inventory.warehouses.display_name`, `as_of ← now()`, `product_count ← count(*) from _product_stock_rows(p_tenant_id)` [nhánh chưa kích hoạt 0], `target_level ← product_stock_policies.target_level`, `nearest_lot ← lateral lots × stock_balances` cùng biểu thức `get_stock_detail` `20261112001:180-215`). Cập nhật dòng `-- Touches` nếu đổi.
- [ ] **Step 4: Test SQL chạy được** — `supabase/tests/inventory_stock_view.sql` thêm ca: sản phẩm theo lô có lô hết hạn + lô cận hạn → `nearest_lot.lot_code` = lô hết hạn, `is_expired = true`; sản phẩm không theo lô → `nearest_lot is null`; có chính sách 30 / 80 → `target_level = 80`. `supabase/tests/inventory_core.sql` thêm: chưa kích hoạt → `product_count = 0`, `warehouse_name` khác rỗng; đã kích hoạt → `product_count = jsonb_array_length(list_stock_overview(t)->'products')`.
- [ ] **Step 5:** chạy lại Step 2 → PASS. **Người dùng chạy** `tools/db_check.sh` (reset + `plpgsql_check` + mọi test SQL) và dán kết quả vào Kết quả; nợ đã biết ở `tools/db_check_known.txt`.

### Task 2: Model + repository (Q6, Q18)

**Files:**
- Modify: `apps/erp/lib/features/inventory/data/hub/warehouse_hub_summary.dart`, `warehouse_hub_repository.dart`
- Modify: `apps/erp/lib/features/inventory/data/stock/stock_models.dart`
- Test: `apps/erp/test/features/inventory/data/hub/warehouse_hub_repository_test.dart`, `apps/erp/test/features/inventory/data/stock/stock_models_test.dart` (tạo nếu chưa có)

**Interfaces — Produces:** `WarehouseHubSummary({required bool activated, WarehouseAttention? problems, int openStocktakes, int programsReached, DateTime? costPeriodToClose, int costRunsPending, String warehouseName = '', int? productCount, DateTime? asOf})`; `StockOverviewItem` thêm `final num? targetLevel; final StockLot? nearestLot;` (vào `props`).

- [ ] **Step 1: Test (đỏ):** `repository_maps_head_fields` (`{'activated': true, 'warehouse_name': 'Kho chính', 'as_of': '2026-12-01T02:41:00Z', 'product_count': 8, 'problems': {...}}` → `warehouseName == 'Kho chính'`, `productCount == 8`, `asOf == DateTime.parse(...).toLocal()`); `missing_new_keys_are_null` (bản cũ không khoá mới → `productCount == null`, `asOf == null`, `warehouseName == ''`; `StockOverviewItem.fromJson` thiếu → `targetLevel == null`, `nearestLot == null`); `overview_item_reads_nearest_lot` (`nearest_lot: {lot_code: 'TY2408', expiry_date: '2026-10-31', expiry_precision: 'DAY', physical: 11, is_expired: true, is_near_expiry: false, days_to_expiry: -31}` → `nearestLot!.code == 'TY2408'`, `isExpired`, `expiry!.format() == '31/10/2026'`) — tên trường `StockLot` lấy theo class có sẵn.
- [ ] **Step 2:** `cd apps/erp && flutter test test/features/inventory/data/hub/warehouse_hub_repository_test.dart test/features/inventory/data/stock/stock_models_test.dart` → FAIL.
- [ ] **Step 3:** sửa model + repository (đọc `res['warehouse_name']`, `res['as_of']`, `res['product_count']` ở mức trên, cả nhánh chưa kích hoạt).
- [ ] **Step 4:** chạy lại → PASS.

### Task 3: Logic — bố cục, số tab, phụ đề, thước, dòng lô; cubit (Q1, Q7–Q10, Q16, Q17, Q22)

**Files:**
- Create: `apps/erp/lib/features/inventory/logic/hub/warehouse_layout.dart`, `logic/hub/warehouse_hub_view.dart`, `logic/stock/stock_list_view.dart`
- Modify: `logic/hub/warehouse_hub_cubit.dart`, `warehouse_hub_state.dart`, `logic/stock/stock_list_cubit.dart`, `stock_list_state.dart`
- Test: `apps/erp/test/features/inventory/logic/hub/warehouse_hub_view_test.dart`, `logic/hub/warehouse_hub_cubit_test.dart`, `logic/stock/stock_list_view_test.dart`, `logic/stock/stock_list_cubit_test.dart` (sửa nếu có)

**Interfaces — Produces:**
- `bool warehouseUsesWebLayout(Size size)`
- Logic không import presentation ⇒ hàm thuần nhận tên tab (`WarehouseTab.name`): `int warehouseTabCount(String tabName, WarehouseHubSummary s)` với `tabName` ∈ `stock|receipts|stocktakes|valuation|reports|policy`; `String? warehouseHeadSubtitle(WarehouseHubSummary s)`; `String warehouseHubTileSubtitle(String tabName, WarehouseHubSummary s)` (chuỗi `hub.js:90-95`, Q23)
- `enum StockMeterTone { ok, warning, danger }`; `final class StockMeterView { final bool hasPolicy; final double fill; final double tick; final StockMeterTone tone; final num? threshold; final num? cap; }`; `StockMeterView stockMeterView(StockOverviewItem i)`
- `enum StockLotNoteTone { danger, warning }`; `final class StockLotNote { final String text; final StockLotNoteTone tone; }`; `StockLotNote? stockLotNote(StockOverviewItem i)`
- `String stockThresholdLabel(StockOverviewItem i)` → `"10 / 30"` / `"Chưa đặt"` (dùng `formatQuantity`)
- `WarehouseHubCubit({required WarehouseHubRepository repository})`, `Future<void> load()`, `Future<void> refresh()`; `WarehouseHubLoaded({required WarehouseHubSummary summary})`

- [ ] **Step 1: Test (đỏ)** với mẫu `data.js` (Nobivac 120 / 30 / 80, lô DH2509 30/12/2026 cận hạn 29 ngày; Tylosin 3 / 8 / 24, lô TY2408 31/10/2026 hết hạn 11 lọ; Enrofloxacin 0 / 10 / 30; Oxytetracycline không ngưỡng): `meter_tones` (Enro → danger fill 0 tick 1/3; Amox 41 / 50 / 80 → warning fill 0.5125; Nobivac → ok fill 1); `meter_none_without_policy` (Oxy → `hasPolicy == false`); `meter_cap_zero` (ngưỡng 0 mục tiêu 0 → fill 0, tick 0, không ném); `lot_note_expired` → "Lô TY2408 hết hạn 31/10/2026 · 11 lọ" danger; `lot_note_near` → "Lô DH2509 hết hạn 30/12/2026 · còn 29 ngày" warning; `lot_note_month_precision` (lô `11/2027` không cận hạn → `null`); `tab_counts` (summary problems 4, openStocktakes 2, programsReached 1, costRunsPending 1, costPeriodToClose 2026-11-01 → stock 4, stocktakes 2, valuation 2, receipts 0); `tab_counts_not_activated_zero`; `head_subtitle` → "Kho chính · 8 sản phẩm · Dữ liệu đến 09:41, 01/12/2026" (asOf giờ máy 2026-12-01 09:41); `head_subtitle_not_activated` → "Kho chính · Chưa có biến động"; `tile_subtitles` (Tồn kho "8 sản phẩm · 4 cần chú ý", Kiểm kê "2 phiên đang dở", Giá trị kho "1 chương trình đạt mốc · 1 lần tính chờ công bố", Giá trị kho khi costRunsPending 0 → "1 chương trình đạt mốc"); `refresh_keeps_loaded_while_fetching` (cubit đã `Loaded` → `refresh()` không phát `Loading`; repo ném → vẫn `Loaded` cũ); `hub_state_has_no_owner_flag` (biên dịch: `WarehouseHubLoaded(summary: s)`).
- [ ] **Step 2:** `cd apps/erp && flutter test test/features/inventory/logic/hub test/features/inventory/logic/stock` → FAIL.
- [ ] **Step 3:** viết hàm + sửa cubit (bỏ `isOwner`, thêm `refresh`; `StockListCubit` bỏ `select` / `selectedProductId` theo Q22 sau khi grep). Sửa nơi gọi `WarehouseHubCubit(isOwner: …)` (grep).
- [ ] **Step 4:** chạy lại → PASS; `cd apps/erp && dart analyze lib/features/inventory test/features/inventory` = 0 lỗi.

### Task 4: Route + `WarehouseTabPage` + `WarehouseWebFrame` + `WarehouseSegmented` (Q2–Q5, Q10, Q12, Q13)

**Files:**
- Create: `apps/erp/lib/features/inventory/presentation/hub/warehouse_tabs.dart`, `warehouse_tab_page.dart`, `warehouse_web_frame.dart`, `warehouse_segmented.dart`
- Modify: `presentation/hub/warehouse_hub_routes.dart` (Q4, Q5), `presentation/stock/stock_routes.dart` (Q2, Q24), `data/hub/warehouse_hub_repository.dart` (`lastSummary`, Q10)
- Delete: `presentation/hub/warehouse_area_page.dart`, `presentation/hub/warehouse_entries.dart`
- Test: `apps/erp/test/features/inventory/presentation/hub/warehouse_hub_routes_test.dart` (viết lại), `warehouse_web_frame_test.dart` (mới), `warehouse_entry_parity_test.dart` (giữ, chạy lại)

**Interfaces — Consumes:** Task 3. **Produces:** `WarehouseTab` (Q3); `WarehouseTabPage<T>({required LocalKey key, String? name, required Widget child})`; `WarehouseWebFrame({required WarehouseTab active, required Widget child, Widget? stickyBottom})` (tự tạo `WarehouseHubCubit`, Q10); `WarehouseSegmented({required List<WarehouseSegment> items, required int selected, required ValueChanged<int> onSelected, bool showCounts = true})`, `WarehouseSegment({required String label, int? count})`; `WarehouseHubRepository.lastSummary`.

- [ ] **Step 1: Test (đỏ)** — router thật (`ShellRoute(StoreShell)` + nhánh "Thêm" + các `*Routes()` Kho như `app_router.dart`, fake repo như `warehouse_hub_routes_test.dart` cũ): `hub_iphone_has_bottom_navigation` (giữ); `web_warehouse_redirects_stock` (1280 × 800 `/warehouse` → `/warehouse/stock`, `Key('warehouse_tab_stock')` đang chọn); `resize_hub_to_wide_goes_stock` (390 → 1280 khi ở `/warehouse`); `area_routes_redirect_targets` (`/warehouse/area/inventory` → `/warehouse/stock`, `movement` → `/warehouse/receipts`, `control` → `/warehouse/stocktakes`, `valuation` → `/warehouse/costing`, `history` → `/warehouse/reports/stock`, `setup` → `/warehouse/stock-policy`, `zzz` → `/warehouse`); `frame_tabs_labels_counts` (6 nhãn đúng thứ tự; viên 4 / 2 / 2 trên Tồn kho / Kiểm kê / Giá trị kho; không viên Nhận hàng); `frame_hidden_counts_not_activated`; `frame_head_subtitle` ("Kho chính · 8 sản phẩm · Dữ liệu đến 09:41, 01/12/2026"); `tab_tap_goes_route` (bấm "Nhận hàng" → `/warehouse/receipts`, trang cũ không có `WarehouseWebFrame`); `frame_shows_cached_counts_then_refreshes` (repo đã có `lastSummary` → viên số hiện ngay khung đầu, repo được gọi 1 lần nữa); `tab_switch_no_transition_wide` (1280: sau `go('/warehouse/stock')` một `pump()` là thấy trang, không cần `pumpAndSettle` 300 ms); `pcc_push_stock_detail_back_returns_caller` (đang ở `/products/items/p1` → `push('/warehouse/stock/p1')` → ← về lại trang PCC, không về danh sách tồn); `partner_push_receipt_back_returns_caller` (đang ở trang NCC → `push('/warehouse/receipts/r1')` → ← về NCC); `hub_push_stock_back_returns_hub` (390: Home → thẻ Tồn kho → ← "Quay về Kho" về Home, thanh dưới còn); `inventory_redirect` (`/inventory` → `/warehouse`); `segmented_selects` (bấm viên 2 gọi `onSelected(2)`, viên chọn `Semantics(selected: true)`, `showCounts: false` ẩn số).
- [ ] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/hub/warehouse_hub_routes_test.dart test/features/inventory/presentation/hub/warehouse_web_frame_test.dart` → FAIL.
- [ ] **Step 3:** dựng theo Q2–Q5, Q10, Q12, Q13 (bảng ánh xạ mục Khung web).
- [ ] **Step 4:** chạy lại → PASS; chạy cả `test/features/inventory/presentation/hub`, `test/features/dashboard/presentation`, `test/features/more` (lối vào Kho) — ghi kết quả.
- [ ] **Step 5:** `cd apps/erp && dart run tool/check_feature_imports.dart` không thêm vi phạm.

### Task 5: iPhone — Home Kho (Q23)

**Files:**
- Modify: `apps/erp/lib/features/inventory/presentation/hub/warehouse_hub_page.dart`
- Test: `apps/erp/test/features/inventory/presentation/hub/warehouse_hub_pages_test.dart` (viết lại), `warehouse_hub_receipt_entry_test.dart` (viết lại)

- [ ] **Step 1: Test (đỏ)** 390 × 844: `hub_grid_six_tiles` (6 `Key('hub_tile_<name>')` đúng thứ tự Q3, tiêu đề + phụ đề Q23, viên 4 / 2 / 2); `hub_tile_opens_route` (mỗi thẻ → đúng `tab.route`); `hub_search_opens_stock_focused` (→ `/warehouse/stock?focus=1`, ô tìm có focus); `hub_not_activated_banner` ("Kho chưa có hàng", "Lập phiếu nhận" → `/warehouse/receipts/new`; không viên số; Tồn kho "Chưa có hàng trong kho"); `hub_error_retry` (giữ); `hub_no_attention_quick_actions` (không còn "Cần chú ý", "Quản lý kho", nút nhanh); `hub_back_goes_more`; `hub_appbar_subtitle`.
- [ ] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/hub/warehouse_hub_pages_test.dart test/features/inventory/presentation/hub/warehouse_hub_receipt_entry_test.dart` → FAIL.
- [ ] **Step 3:** dựng theo Q23 + bảng ánh xạ mục Home.
- [ ] **Step 4:** chạy lại → PASS.

### Task 6: iPhone — Tồn kho (Q14–Q17, Q24, Q25)

**Files:**
- Modify: `apps/erp/lib/features/inventory/presentation/stock/stock_list_page.dart`
- Create: `apps/erp/lib/features/inventory/presentation/stock/stock_list_narrow.dart`, `stock_mobile_card.dart`, `stock_meter_bar.dart`
- Test: `apps/erp/test/features/inventory/presentation/stock/stock_list_page_test.dart` (viết lại phần 390), `stock_flow_test.dart`

**Interfaces — Consumes:** Task 3 (`stockMeterView`, `stockLotNote`). **Produces:** `StockMeterBar({required StockMeterView view, required String uom})` (F2 chi tiết tồn iPhone dùng lại — `stockMeter` dùng chung, `stock.js:84-86`).

- [ ] **Step 1: Test (đỏ)** 390 × 844, mẫu `data.js` 8 sản phẩm: `list_ready_390` (thứ tự "Tất cả" theo mức gấp: Enrofloxacin, Tylosin, Amox, Nobivac, …; Enro số "0" màu `danger`); `card_meter_and_scale` (Amox: "Ngưỡng 50", "Mục tiêu 80 hộp"; Oxy: "Chưa có ngưỡng tồn"); `card_foot_badge_and_lot` (Tylosin badge "Có lô hết hạn" + "Lô TY2408 hết hạn 31/10/2026 · 11 lọ"; Frontline không có chân); `chip_tap_filters_390`; `search_clear_button`; `empty_has_create_receipt` (bấm → `/warehouse/receipts/new`); `filter_empty_clear_resets`; `stale_banner_refresh`; `error_retry_390`; `row_tap_opens_detail_route`; `focus_query_autofocus` (`autofocusSearch: true` → ô tìm có focus); `back_goes_warehouse`.
- [ ] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stock/stock_list_page_test.dart test/features/inventory/presentation/stock/stock_flow_test.dart` → FAIL.
- [ ] **Step 3:** dựng theo Q14–Q17, Q24 + bảng ánh xạ mục iPhone Tồn kho.
- [ ] **Step 4:** chạy lại → PASS.

### Task 7: Web — tab Tồn kho (Q19–Q22, Q24)

**Files:**
- Create: `apps/erp/lib/features/inventory/presentation/stock/stock_list_wide.dart`
- Modify: `stock_list_page.dart` (xoá `StockDetailPanel`, `K7Split`, nhánh cột phải)
- Test: `stock_list_page_test.dart` (phần 1280), `stock_routes_test.dart`

- [ ] **Step 1: Test (đỏ)** 1280 × 800 trong router thật (khung Q12): `web_table_columns` (7 đầu cột đúng chữ; dòng Tylosin: "SP-000122 · theo lô", "3" + "lọ", "14", "8 / 24", "31/10/2026" màu `danger` + "Lô TY2408", badge "Có lô hết hạn"); `web_threshold_unset` (Oxy "Chưa đặt"); `web_seg_counts` ("Tất cả 8", "Hết hàng 1", "Tồn thấp 2", "Cận hạn 1", "Hết hạn 1"); `web_seg_filters` (bấm "Tồn thấp" → 2 dòng, chân "Hiển thị 2 / 8 sản phẩm"); `web_search_and_clear` (gõ "amox" → 1 dòng, nút × xoá); `slash_focuses_search` (gõ "/" khi không ở ô → ô tìm focus); `slash_in_field_types_slash`; `web_no_result_clear`; `web_stale_strip_refresh`; `web_empty_card_create_receipt`; `web_error_card_retry`; `web_loading_skeleton_no_counts`; `web_row_tap_opens_detail` (→ `/warehouse/stock/<id>`); `resize_keeps_query` (1280 gõ "amox" → 390 → ô vẫn "amox"); `web_no_aside` (không còn `StockDetailPanel`).
- [ ] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stock` → FAIL.
- [ ] **Step 3:** dựng theo Q19–Q21 + bảng ánh xạ mục Web Tồn kho.
- [ ] **Step 4:** chạy lại cả thư mục → PASS; `dart analyze lib/features/inventory test/features/inventory` = 0.

### Task 8: Golden + đối chiếu ảnh

**Files:** Create: `apps/erp/test/features/inventory/presentation/golden/t7f1_golden_test.dart`, `apps/erp/test/features/inventory/support/t7f1_samples.dart`

- [ ] **Step 1:** golden theo khuôn `test/features/einvoice/presentation/golden/t8f1_golden_test.dart` (nạp Inter + JetBrains Mono, router thật có `StoreShell`, fake repo, giờ ghim 01/12/2026 09:41): 4 ca `hub__*` 390 + 8 ca `stock__*` × 390 / 1280 + `stock__loaded-1024`, `stock__loaded-900` → `docs/refactor/plans/T7/img/T7-F1/flutter-<ca>-<w>.png`. Ca `stock__stale`: `StaleWatcher` giả trả cũ.
- [ ] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/golden/t7f1_golden_test.dart --update-goldens` rồi chạy lại không cờ → PASS.
- [ ] **Step 3:** mở **từng cặp** proto / flutter (bảng Ảnh), ghi mỗi lệch (vị trí, px, lý do / đã sửa) vào "Đối chiếu ảnh"; sửa tới khi chỉ còn lệch có chủ đích (thanh trạng thái iOS, chiều cao app bar ≤ 8 px).

### Task 9: Dọn + tài liệu

- [ ] **Step 1:** grep không còn: `WarehouseAreaPage`, `warehouseAreaEntries`, `WarehouseArea.`, `isOwner` trong `lib/features/inventory/{logic/hub,presentation/hub,presentation/stock}`, `StockDetailPanel`.
- [ ] **Step 2:** chạy lại toàn bộ `cd apps/erp && flutter test test/features/inventory test/features/dashboard/presentation` (test G5 cũ ở màn khác có thể đỏ do Q2 / Q5 — sửa nếu do route; ghi bảng) + `dart analyze lib test` + `dart run tool/check_feature_imports.dart`.
- [ ] **Step 3:** PLAN.md dòng Theme 7: cột "Plan chuyển Flutter" đổi dấu F1; ghi Kết quả.

## Kiểm tay (người dùng)

1. `supabase db reset` local → đăng nhập → Thêm → Kho (iPhone): lưới 6 thẻ, số khớp dữ liệu; bấm từng thẻ.
2. Web 1280: Kho → tab Tồn kho, đầu trang "Kho chính · n sản phẩm · Dữ liệu đến …"; lọc / tìm / "/"; bấm dòng mở chi tiết (trang cũ tới F2).
3. Nhận một phiếu rồi quay lại tab Tồn kho: số tab, cột lô gần hạn nhất cập nhật.

## Kết quả

- **Mốc test trước khi sửa (Task 0):** `flutter test test/features/inventory/presentation/stock test/features/inventory/presentation/hub test/features/inventory/logic/stock` → **82 passed, 0 failed**.
- **Bảng test xoá / viết lại (Task 0 Step 2):**
  - `warehouse_hub_pages_test.dart`: viết lại 8 test lưới 6 thẻ Home iPhone (bỏ test khu vực SCR-091…096, nút nhanh, "Cần chú ý", phân vai trò, 2 cột web).
  - `warehouse_hub_receipt_entry_test.dart`: viết lại test `receipts_tile_opens_receipts_route` (bỏ `quick_action_*`, `area_entry_*`).
  - `warehouse_hub_routes_test.dart`: viết lại 10 test redirect `/warehouse`, `/warehouse/area/:id`, `WarehouseTabPage`, đẩy/quay lại.
  - `stock_list_page_test.dart`: viết lại 12 test 390 + 15 test 1280 (bỏ 5 test `*_1280` cột chi tiết phải `StockDetailPanel`).
  - `warehouse_hub_test.dart`: bỏ nhóm `WarehouseEntries` (do xoá `warehouse_entries.dart`).
  - `stock_list_test.dart`: bỏ `selected_falls_back_to_first_visible` (Q22).
  - `reports_flow_test.dart`, `supplier_program_flow_test.dart`: bỏ phụ thuộc `WarehouseAreaPage` (Q5), bắt đầu thẳng từ route màn đích.
- **Kết quả kiểm sau cùng:**
  - SQL contract (`inventory_core_sql_contract_test.dart`, `stock_view_sql_contract_test.dart`): **39 passed, 0 failed**.
  - Model + repo (`warehouse_hub_repository_test.dart`, `stock_models_test.dart`): **10 passed, 0 failed**.
  - Logic (`logic/hub`, `logic/stock`): **36 passed, 0 failed**.
  - Stock list (`stock_list_page_test.dart`): **27 passed, 0 failed**.
  - Standalone hub (`warehouse_web_frame_test.dart`, `warehouse_hub_pages_test.dart`, `warehouse_hub_receipt_entry_test.dart`): **14 passed, 0 failed**.
  - Fixed legacy (`warehouse_hub_test.dart`, `reports_flow_test.dart`, `supplier_program_flow_test.dart`, `warehouse_hub_pages_test.dart`): **14 passed, 0 failed**.
  - Golden (`t7f1_golden_test.dart`): **22 passed, 0 failed** (không cờ `--update-goldens`).
  - `dart analyze lib/features/inventory test/features/inventory`: **No issues found!**
  - `dart run tool/check_feature_imports.dart`: không thêm vi phạm mới trong `features/inventory/` (chỉ còn 1 vi phạm cũ ở `data/reports/reports_repository.dart:3`).
  - **Lệnh DB để người dùng tự chạy:** `tools/db_check.sh --no-reset inventory_stock_view inventory_core` (chưa chạy theo ràng buộc).
  - **Ghi nhận test G5 cũ còn đỏ khi chạy cả thư mục** (`task-277`: 833 đạt / 34 lỗi — ngoài phạm vi F1 hoặc do Q5/Q23):
    - `stock_flow_test.dart`, `stock_routes_test.dart`, `goods_receipt_flow_test.dart`, `stock_policy_flow_test.dart`, `stock_policy_routes_test.dart`, `supplier_rebate_flow_test.dart` (test luồng G5 cũ kỳ vọng `Tồn kho cần chú ý` / `WarehouseAreaPage` — các plan F2…F12 sẽ thay).
    - `costing_golden_test.dart`, `stocktake_golden_test.dart`, `supplier_rebate_golden_test.dart`, `home_golden_test.dart`, `shell_golden_test.dart` (lệch golden cũ ngoài F1).
    - `warehouse_hub_routes_test.dart` (`area_routes_redirect_targets` cần kiểm tra lại khi chạy đơn lẻ do `appRouter` dùng chung trạng thái giữa các test).
- **Lệch plan / Ruling:**
  - `WarehouseHubTileSubtitle` cho thẻ "Nhận hàng": đổi từ `"Lập phiếu nhận từ nhà cung cấp"` sang `"Nhận hàng theo chứng từ nhà cung cấp"` cho khớp nguyên văn `proto-hub__loaded-390.png`.
  - Bảng web `StockListWide` (cả trạng thái thường và loading skeleton): bọc `LayoutBuilder` + `SingleChildScrollView(horizontal)` với `minTableWidth = 960` để khổ `1024` (776px vùng nội dung) không bị tràn 4px.
  - Phím tắt `/`: dùng `HardwareKeyboard.instance.addHandler` thay vì `Focus(onKeyEvent)` để bắt được `/` ngay cả khi chưa có widget con nào giữ tiêu điểm.
  - `WarehouseWebFrame`: dùng `Material(color: vColors.background)` thay `ColoredBox` để `InkWell` bên trong có `Material` ancestor khi render ngoài `Scaffold`.

### Đối chiếu ảnh prototype ↔ Flutter

| Ca | Khổ | Trạng thái | Ghi chú lệch |
|---|---|---|---|
| `hub__loaded` | 390 | ✅ Khớp | Có chủ đích: không vẽ thanh trạng thái iOS; phụ đề `VAppBar` cắt 1 dòng `ellipsis` theo DS (proto xuống 2 dòng); test router không dựng thanh dưới (app thật giữ qua `StatefulShellRoute`). Đã sửa chữ thẻ Nhận hàng khớp proto. |
| `hub__not-activated` | 390 | ✅ Khớp | Có chủ đích: không thanh trạng thái iOS; banner `VBanner` info + nút primary "Lập phiếu nhận" khớp layout & màu. |
| `hub__loading` | 390 | ✅ Khớp | Khối khung xương `InventoryLoading(['search','card','row','row'])` đúng thứ tự. |
| `hub__error` | 390 | ✅ Khớp | `InventoryEmpty` "Chưa tải được Kho" + "Thử lại". |
| `stock__loaded` | 390 | ✅ Khớp | Đã sửa lỗi viền đôi `TextField` trong ô tìm xám (thêm `enabledBorder`/`focusedBorder: InputBorder.none`). Thước tồn, vạch ngưỡng, badge, dòng lô khớp proto. |
| `stock__loaded` | 1280 | ✅ Khớp | Bảng 7 cột, số mono, màu cảnh báo/nguy hiểm, badge chỉ báo, chân "Hiển thị 8 / 8 sản phẩm" khớp gần 1:1. Đã sửa viền đôi ô tìm web. |
| `stock__filter-low` | 390 / 1280 | ✅ Khớp | Đã kiểm golden pass. |
| `stock__search` | 390 / 1280 | ✅ Khớp | Đã kiểm golden pass. |
| `stock__no-result` | 390 / 1280 | ✅ Khớp | Khối "Không có kết quả phù hợp" + nút "Xóa tìm kiếm và bộ lọc" khớp proto. |
| `stock__stale` | 390 / 1280 | ✅ Khớp | Dải cảnh báo vàng `.t7sw-stale` trên thẻ bảng + nút "Làm mới" khớp proto. |
| `stock__empty` | 390 / 1280 | ✅ Khớp | Thẻ `.t7hw1-start` icon `inbox` + "Lập phiếu nhận" khớp proto. |
| `stock__loading` | 390 / 1280 | ✅ Khớp | Hàng công cụ không số + 6 dòng skeleton khớp proto. |
| `stock__error` | 390 / 1280 | ✅ Khớp | Thẻ lỗi icon `warning` nền `dangerBg` + nút "Thử lại" khớp proto. |
| `stock__loaded` | 1024 | ✅ Khớp | Bảng cuộn ngang mượt (`minTableWidth = 960`), 0 lỗi overflow. |
| `stock__loaded` | 900 | ✅ Khớp | Tự động dùng bố cục iPhone (`< 1024`, Q1). |

## Review

**Lượt 1 (2026-12-14, Claude) — còn sửa.** Đã tự chạy lại `flutter test test/features/inventory test/features/dashboard/presentation`: +839 −31. Để tách lỗi có sẵn, đã chạy cùng các test trên một worktree ở HEAD (bản trước F1, có chép ảnh golden sang):
- **Lỗi có sẵn, không do F1:** golden `costing` (1), `stocktake` (5), `supplier_rebate` (5) và `home` (10) đỏ y hệt ở HEAD. Golden `shell` (2) đỏ do thay đổi `store_shell.dart` / `erp_side_navigation.dart` đang sửa dở ngoài plan; ở HEAD thì đạt.
- **Lỗi do F1:** 8 test đạt ở HEAD (+24) nhưng đỏ sau F1. Cụ thể là R1 và R2.

SQL (Q6, Q18) đúng plan: `nearest_lot` dùng cùng biểu thức với `get_stock_detail`; khoá mới có ở cả nhánh chưa kích hoạt. Route (Q2, Q4, Q5) và `WarehouseTabPage` cũng đúng plan. Ảnh đã tự mở và so: `stock__loaded-1280`, `stock__loaded-390`, `hub__loaded-390`. Riêng iPhone Tồn kho khớp tốt.

| # | Mức | Vấn đề | Cách sửa |
|---|---|---|---|
| R1 | Lỗi | 7 test luồng / route cũ đỏ vì F1 bỏ Home cũ ("Tồn kho cần chú ý", "Thiết lập kho", "Chương trình đạt mốc", lối vào khu vực): `stock/stock_flow_test` (e2e 390), `stock/stock_routes_test` (`hub_attention_row_opens_stock`, `quick_action_tra_cuu_ton_opens_stock`), `goods_receipt/goods_receipt_flow_test` (`receive_flow_end_to_end_390`), `stock_policy/stock_policy_flow_test` (`flow_1_web_1280_hub_edit_impact_and_save`), `stock_policy/stock_policy_routes_test` (`setup_area_lists_stock_policy_and_navigates`), `supplier_rebate/supplier_rebate_flow_test`. Task 9 Step 2 bắt sửa; báo cáo lại đẩy sang F2…F12. | Viết lại đường vào theo UI mới. iPhone: Home → `Key('hub_tile_<tab>')`. Web: `/warehouse` → tab `Key('warehouse_tab_<tab>')`, hoặc `go` thẳng route. Test nào chỉ kiểm khu vực đã bỏ thì xoá và ghi vào bảng ở Kết quả. Chạy lại **cả file**. |
| R2 | Lỗi | `hub/warehouse_hub_routes_test.dart` `area_routes_redirect_targets` đỏ **cả khi chạy riêng** (báo cáo ghi "do chạy chung suite" là sai): GetIt chưa đăng ký `CostingRepository`, `ReportsRepository` nên trang đích `/warehouse/costing` và `/warehouse/reports/stock` ném lỗi. | Đăng ký fake hai repository trong `setUp` của test, hoặc chỉ kiểm `GoRouterState.uri` sau redirect mà không dựng trang đích. |
| R3 | Lỗi | Phím "/" (`stock_list_wide.dart:47-74`) gắn vào `HardwareKeyboard` toàn cục và không kiểm trang có đang hiện. Khi đã `push` chi tiết tồn, route Tồn kho vẫn sống (`maintainState`). Gõ "/" ở trang chi tiết hoặc hộp thoại, lúc tiêu điểm không ở ô nhập, sẽ kéo tiêu điểm về ô tìm bị che và nuốt phím. Sai Q21: "khi tab Tồn kho web đang hiện". | Trong handler thêm điều kiện `ModalRoute.of(context)?.isCurrent == true`. Thêm test `slash_ignored_when_covered` (1280: mở chi tiết, gõ "/" → ô tìm không có focus). |
| R4 | Lệch ảnh | Cột bảng web lệch quá 12 px so với `proto-stock__loaded-1280`. Mép phải Khả dụng: 538 (Flutter) / 511 (proto). Mép phải Ngưỡng / mục tiêu: 818 / 787. Chữ Chỉ báo bắt đầu: 994 / 964. Cột Sản phẩm (`Expanded`) rộng hơn khoảng 28 px, cột Chỉ báo hẹp hơn tương ứng. Báo cáo ghi "khớp gần 1:1" là chưa đúng. | Đo lại trên ảnh proto: Sản phẩm ≈ 248, Chỉ báo ≈ 218–224. Cách làm: cho cột Chỉ báo nhận phần dư (`Expanded`), cột Sản phẩm cố định; hoặc chia phần dư theo tỉ lệ. Chụp lại golden 1280 / 1024, ghi các lệch còn lại vào "Đối chiếu ảnh". |
| R5 | Lệch ảnh | Thẻ Home iPhone cao khoảng 108 px, trong khi Q23 yêu cầu tối thiểu 120; proto khoảng 126 (`hub__loaded-390`). | Đặt chiều cao tối thiểu 120 theo Q23, vẫn giữ các thẻ cùng hàng cao bằng nhau. So lại ảnh. |
| R6 | Nhỏ | Golden `hub__*-390` không có thanh dưới, trong khi Q23 giữ thanh dưới và Task 8 yêu cầu "router thật có `StoreShell`". | Dựng golden Home qua nhánh "Thêm" của `StoreShell` để thấy thanh dưới, như `proto-hub__loaded-390`. |
| R7 | Nhỏ | Nhóm nút viên web hẹp hơn proto (khoảng 455 so với 480 px): khe giữa nhãn và số trông hẹp hơn. | Đo lại theo `t7.css:1059-1064` (`.t7k-pill` đệm 0/12, số cách 6) và sửa nếu lệch. |

**Lượt 2 (2026-12-14, Claude sửa thẳng theo yêu cầu người dùng) — R1–R7 xong.**

| # | Đã sửa | File |
|---|---|---|
| R1 | Viết lại đường vào theo UI mới: thẻ `hub_tile_stock` / ô `hub_search` (`stock_routes_test`: `hub_attention_row_opens_stock` → `hub_tile_stock_opens_stock`, `quick_action_tra_cuu_ton_opens_stock` → `hub_search_opens_stock`); e2e Tồn kho vào bằng thẻ, đếm `StockMobileCard`; nhận hàng: banner mở thẳng phiếu mới (Q23); chính sách tồn: `setup_area_lists_…` → `setup_area_redirects_to_stock_policy` + `hub_tile_policy_opens_stock_policy`, luồng web bấm tab `warehouse_tab_policy`; chiết khấu mở thẳng `/warehouse/supplier-programs?status=REACHED` (lối vào mới ở tab Giá trị kho — F8) | `test/.../stock/stock_routes_test.dart`, `stock/stock_flow_test.dart`, `goods_receipt/goods_receipt_flow_test.dart`, `stock_policy/stock_policy_routes_test.dart`, `stock_policy/stock_policy_flow_test.dart`, `supplier_rebate/supplier_rebate_flow_test.dart` |
| R2 | Harness đăng ký fake `CostingRepository`, `ReportsRepository` | `test/features/inventory/support/inventory_router_harness.dart` |
| R3 | Handler "/" bỏ qua khi `ModalRoute.of(context)?.isCurrent == false`; test `slash_ignored_when_covered` (đỏ → xanh) | `stock_list_wide.dart`, `stock_list_page_test.dart` |
| R4 | Cột Sản phẩm / Chỉ báo chia phần dư theo `flex` 248 : 226 (đo proto 1280), cột số giữ Q20. Ảnh 1280: mép phải Khả dụng 509 / proto 511, Ngưỡng 789 / 787, Lô bắt đầu 813 / 811, Chỉ báo 965 / 964 (≤ 2 px) | `stock_list_wide.dart` |
| R5 | Nguyên nhân: CSS `gap: 4` cộng `margin-bottom: 8` nên hàng icon → tiêu đề là 12 (Flutter để 8); đệm 12 + viền 1 = 13 vì viền vẽ foreground. Thẻ 2 dòng phụ đề nay ra 126 như proto; test `hub_tile_min_height_120` | `warehouse_hub_page.dart`, `warehouse_hub_pages_test.dart` |
| R6 | Golden dựng `StatefulShellRoute` + `ErpTabScaffold`, Home trong nhánh "Thêm" nên có thanh dưới | `golden/t7f1_golden_test.dart` |
| R7 | Số trong viên cách nhãn 12, màu `textSecondary` ở mọi trạng thái (`t7.css:1530`; Q13 đã sửa câu chữ). Nhóm viên 1280: 484 px / proto 480 | `warehouse_segmented.dart` |
| Thêm | Khổ 1024: nhóm viên lọc bị cuộn / cắt. Nay nhóm viên giữ đủ bề ngang, ô tìm co lại (tối đa 320) như `flex-shrink` của CSS | `stock_list_wide.dart` |

Kiểm: `flutter test test/features/inventory test/features/dashboard/presentation` chỉ còn 23 golden đỏ, đều có sẵn từ trước (costing 1, stocktake 5, supplier_rebate 5, home 10, shell 2 — xem lượt 1). Golden `t7f1` 22/22 đạt sau khi chụp lại. `dart analyze lib/features/inventory test/features/inventory` = 0 (27 issue của `lib test` đều ở `sales`, việc khác). `check_feature_imports` không thêm vi phạm (inventory chỉ còn `reports_repository.dart:3` cũ).

Lệch có chủ đích còn lại:
- Không vẽ thanh trạng thái iOS.
- Phụ đề `VAppBar` Home chỉ một dòng `ellipsis` (DS), proto xuống hai dòng.
- Bảng web ở khổ 1024 cuộn ngang (`minTableWidth` 960), cột Chỉ báo nằm ngoài khung đầu. Proto không có ảnh 1024; bảng HTML sẽ tự co cột.
- Ca lọc (`filter-low`): bảng HTML proto co cột theo nội dung nên vị trí cột khác ca đầy đủ; Flutter giữ cột theo ca loaded.

Chưa có: kết quả `tools/db_check.sh --no-reset inventory_stock_view inventory_core` (người dùng chạy và dán vào đây). Review ✅ phần Flutter; SQL chờ kết quả này.

## Ánh xạ phần tử → Flutter

### Khung web (`hub-web.js:30-54`, `t7.css:528, 1045-1064`)

| Phần tử | Flutter | Số đo |
|---|---|---|
| `.t7hw-page` | `ColoredBox(background)` + `SingleChildScrollView` | cuộn cả trang |
| `.t7k` | `Center` → `ConstrainedBox(maxWidth: 1120)` → `Padding(32, 28, 32, 40)` | `t7.css:1045` |
| `.t7k-title h1` "Kho" | `Text` 22/32 w700 `textPrimary` | `:1049` |
| `.t7k-title p` phụ đề | `Text` 13/20 w400 `textSecondary`, 1 dòng | `:1050`, khe 12 baseline `:1048` |
| `.t7k-tabs` | `SingleChildScrollView(horizontal)` + `Row(spacing 4)`, `Border(bottom: borderStrong 1)`, lề 16 / 20 | `:1051` |
| `.t7k-tab` | `InkWell` đệm 10/12/12/12, icon 18 + 6 + nhãn 15/20 w600 | `:1052-1053` |
| `.t7k-tab.is-on` | chữ / icon `textBrand`, gạch dưới 2 `primary` (đè vạch: `Transform.translate(0, 1)` hoặc `Stack`) | `:1055` |
| `.t7k-tab em` | viên `warningBg` / `warning` 12/18 w700, min 20, đệm 0/6, bo 999 | `:1056` |
| `.t7k-body` | `Column(spacing 16)` | `:1057` |
| `.t7k-seg` / `.t7k-pill` | `WarehouseSegmented` (Q13) | `:1059-1064` |

### iPhone Home (`hub.js:84-104`, `t7.css:2725-2736`)

| Phần tử | Flutter | Số đo |
|---|---|---|
| `appBar('Kho', {leading: backBtn(), subtitle})` | `VAppBar(title, subtitle, leading: IconButton(VIcons.arrowLeft, tooltip 'Quay lại'))` | `t7.css:39-45` |
| `.t7hbm` | `ListView(padding: fromLTRB(16, 12, 16, 24))` nền `background` | `:2725` |
| `.t7hbm-search` | `Semantics(button)` + `InkWell` cao 40, bo 10, nền `VColors.neutral200`, đệm 0/12, icon `search` 18 + khe 8 + chữ 14 `textMuted`; `Key('hub_search')` | `:2726-2727` |
| `.t7hbm-banner` + `banner('info', …)` | `VBanner(status: info, title, description, footer: VButton('Lập phiếu nhận'))`, lề trên 12 | `:2728` |
| `.t7hbm-grid` | 2 cột, khe 8, lề trên 12; hàng cao bằng nhau (`IntrinsicHeight` + `Row` mỗi cặp) | `:2729` |
| `button` thẻ | `Material(surface)` + viền 1 `borderDefault` bo 12 (viền `foreground`), đệm 12, `minHeight 120`, `Column(spacing 4)` | `:2730` |
| `.t7hbm-top` | `Row(spaceBetween)`, lề dưới 8 | `:2731` |
| `.t7hbm-ic` | 32 × 32 bo 8 nền `#E8F6EC`, icon 18 `textBrand` | `:2733-2734` |
| `.t7hbm-top b` | viên mono 13/22 w700 nền `#FFF4D6` chữ `#8A5A00`, min 24, đệm 0/8, bo 12 | `:2732` |
| `button > b` | 15/20 w700 `textPrimary` | `:2735` |
| `button > span` | 12/16 w400 `textSecondary` | `:2736` |

### iPhone Tồn kho (`stock.js:76-136`, `t7.css:1601-1630`)

| Phần tử | Flutter | Số đo |
|---|---|---|
| `appBar('Tồn kho', {subtitle: contextLine(), leading: back('Quay về Kho')})` | `VAppBar` + `IconButton(VIcons.arrowLeft, tooltip 'Quay về Kho')` | `t7.css:39-45` |
| `.t7sm-tools` | `Container(surface, border bottom 1)`, đệm 12/16, `Column(spacing 10)` | `:1601` |
| `.t7sm-search` | `TextField` trong hộp 40 bo 10 nền `neutral150` (focus: viền `primary`, nền `surface`), đệm trái 12 phải 2, icon 18 + 8, chữ 14/20 w500; `Key('stock_search_field')` | `:1603-1608` |
| `.t7sm-search__clear` | `IconButton` 36, icon `close` 20 `textSecondary`, tooltip "Xóa tìm kiếm" | `:1607-1608` |
| `filterChips` (`.t7-chips`) | `K7FilterChips` giữ, lề âm 16 + đệm 16 | `:1602`, `:451-455` |
| `.t7sm-scroll` / `.t7sm-stack` | `ListView.separated(padding 16/12/16/32, separator 8)` | `:1609-1610` |
| `.t7sm-card` … `.t7sm-lot` | `StockMobileCard` (Q15) + `StockMeterBar` (Q16) | `:1611-1630` |
| `invStale` | `InventoryStale` + khe 12 | `ds.js:480` |
| `invEmpty` | `InventoryEmpty(fill: false)` canh giữa | `ds.js:471` |
| `invLoading([...])` | `InventoryLoading` cùng khối | `ds.js:468` |

### Web Tồn kho (`stock-web.js`, `t7.css:536-540, 572-576, 608-636`)

| Phần tử | Flutter | Số đo |
|---|---|---|
| `.t7sw-stale` | dải Q19a | `:633-636` |
| `.t7hw-card` | `DecoratedBox(surface, border 1 borderDefault, bo 12, foreground)` + `ClipRRect` | `:540` |
| `.t7k-tool` | `Padding(16/12)` + `Row(spaceBetween, spacing 16)` | `:1058` |
| `.t7hw-search.t7k-search` | hộp 320 × 40, viền 1 `borderInput`, bo 8, đệm 0/12, icon 20, `TextField` 14/22; `kbd` / nút × | `:536-539`, `:1065`, `:629` |
| `.t7sw-table th` | hàng đầu 40, nền `background`, vạch trên / dưới, 12/18 w700 `textSecondary`, đệm 0/12 | `:609` |
| `.t7sw-table td` | dòng 56, đệm 8/12, vạch dưới, 14 `textPrimary` | `:610` |
| `.t7sw-name` | tên 14/20 w600 + phụ 12/16 w400 | `:614-616` |
| `.t7sw-q` / `.t7sw-uom` | mono 15 w700 (0 `danger`) + 12 w400 `textSecondary` cách 4 | `:617-619` |
| `.t7sw-lot` | HSD mono 14 w500 (`danger` / `warning`) + "Lô …" 12/16 w400 | `:621-624` |
| `.t7sw-muted` | `textMuted` | `:620` |
| `indicatorBadge` | `StockIndicatorBadge` có sẵn ("Bình thường" success không chấm; chấm rỗng tone danger; "Chưa có ngưỡng tồn" nền `borderDefault`) | `stock.js:22-30` |
| `.t7sw-chev` | cột 32, `chevronRight` 18 `textMuted` | `:625` |
| `.t7sw-foot` | đệm 12/16, 13 w400 `textSecondary` | `:626` |
| `.t7sw-none` | Q19 không ra | `:630-632` |
| `.t7hw1-start` + `.t7hw-ic(--danger)` | Q19 trống / lỗi | `:546-547, 572-575` |

### Token CSS → Flutter

| CSS | Giá trị | Flutter |
|---|---|---|
| `--c45-v2-surface-canvas` | `#F6F8F9` | `vColors.background` |
| `--c45-v2-surface-default` | trắng | `vColors.surface` |
| `--c45-v2-border-default` / `-strong` / `-input` | — / `#D0D5DA` / `#868E98` | `borderDefault` / `borderStrong` / `borderInput` |
| `--c45-v2-text-primary` / `-secondary` / `-muted` / `-brand` | … / … / `#6B7480` / `#26612F` | `textPrimary` / `textSecondary` / `textMuted` / `textBrand` |
| `--c45-v2-text-warning` / `surface-warning` | `#935A0A` / `#F9F1E2` | `warning` / `warningBg` |
| `--c45-v2-text-danger` / `surface-danger` | — | `danger` / `dangerBg` |
| `--c45-v2-action-primary-default` | `#2F7A3A` | `primary` |
| `--c45-v2-neutral-150` / `-200` | `#F1F3F5` / `#E5E8EB` | `VColors.neutral150` / `neutral200` |
| `--c45-v2-primary-100` | `#E8F6EC` | `Color(0xFFE8F6EC)` (≠ `VColors.primary100`) |
| `--c45-v2-warning-400` / `danger-500` | `#E5A41F` / `#B53232` | literal |
| `--sh-fs-xs/sm/md/h3` | 12 / 13 / 14 / 18 | cỡ chữ ghi ở Quyết định |
| `--c45-v2-radius-input` | 8 | `VRadius` tương ứng hoặc 8 |

## Code prototype (chép nguyên văn)

Nguồn: `specs/themes/theme-07/03.design/prototype/html/` (sau commit eee228765, 2026-12-10). Token tra ở `specs/prototype/shared/tokens.css` + `shell.css:7` (bảng Token ngay sau).

### Web — khung trang Kho, tab, số tab, nhóm nút viên — `app/hub-web.js:23-54`

```js
/** Việc chờ xử lý (ngoài tồn kho); staff → bỏ việc của chủ. */
function tasks(isOwner) {
  const t = [];
  if (HUB.openStocktakes) t.push({ area: 'control', ic: 'listCheck', title: 'Kiểm kê đang dở', sub: `${HUB.openStocktakes} phiên chưa ghi nhận`, act: 'Tiếp tục', n: HUB.openStocktakes });
  if (isOwner && HUB.programsReached) t.push({ area: 'valuation', ic: 'coins', title: 'Chương trình đạt mốc', sub: `${HUB.programsReached} chương trình chờ ghi nhận chiết khấu`, act: 'Ghi nhận', n: HUB.programsReached });
  if (isOwner && HUB.costPeriodToClose) t.push({ area: 'valuation', ic: 'calendar', title: `Kỳ ${HUB.costPeriodToClose} chưa chốt giá vốn`, sub: 'Tháng đã kết thúc, cần chốt giá vốn', act: 'Chốt kỳ' });
  if (isOwner && HUB.costRunsPending) t.push({ area: 'valuation', ic: 'coins', title: 'Lần tính giá vốn chờ công bố', sub: `${HUB.costRunsPending} lần tính đã tính, chờ công bố`, act: 'Xem', n: HUB.costRunsPending });
  return t;
}
const areasFor = (isOwner) => AREAS.filter((a) => isOwner || !a.ownerOnly).map((a) => ({ ...a, entries: ENTRIES[a.id].filter((e) => isOwner || !e.ownerOnly) }));

const head = (sub) => `<header class="t7k-head"><div class="t7k-title"><h1>Kho</h1><p>${esc(sub)}</p></div></header>`;
const sub = (state) => (state === 'not-activated' ? 'Kho chính · Chưa có biến động' : `Kho chính · ${PRODUCTS.length} sản phẩm · Dữ liệu đến 09:41, 01/12/2026`);

/** Tab của trang Kho web: id khu → nhãn tab (khu 1 chức năng mang tên chức năng). */
const TAB_LABEL = { inventory: 'Tồn kho', movement: 'Nhận hàng', control: 'Kiểm kê', valuation: 'Giá trị kho', history: 'Báo cáo', setup: 'Chính sách tồn' };
/** Số việc chờ trên tab (thay tab Tổng quan, bỏ 2026-12-02): Tồn kho = sản phẩm cần chú ý, Kiểm kê = phiên dở, Giá trị kho = việc giá vốn / NCC. */
function tabCount(id, isOwner, over = {}) {
  if (over[id] != null) return over[id]; // số theo ca đang vẽ (rà luồng 2026-12-06: tab Giá trị kho = số việc trên dải "Cần bạn xử lý")
  if (id === 'inventory') return hubProblems()?.count || 0;
  if (id === 'control') return HUB.openStocktakes;
  // Web tab Giá trị kho (chốt Live 2026-12-02 lần 2): số = việc ở dải "Cần bạn xử lý"; "Kỳ chưa chốt" gộp vào việc công bố khi lần tính kỳ đó đã sẵn sàng.
  if (id === 'valuation') return tasks(isOwner).filter((t) => t.area === 'valuation' && t.act !== 'Chốt kỳ').length;
  return 0;
}
function tabs(activeId, isOwner, counts, over = {}) {
  const items = areasFor(isOwner).map((a) => ({ ...a, title: TAB_LABEL[a.id], icon: a.entries.length === 1 ? a.entries[0].icon : a.icon }));
  return `<nav class="t7k-tabs" aria-label="Kho">${items.map((x) => {
    const n = counts ? tabCount(x.id, isOwner, over) : 0;
    return `<a class="t7k-tab${x.id === activeId ? ' is-on' : ''}"${x.id === activeId ? ' aria-current="page"' : ''}>${icon(x.icon)}<span>${esc(x.title)}</span>${n ? `<em>${n}</em>` : ''}</a>`;
  }).join('')}</nav>`;
}
```

### Web — tab Tồn kho — `app/stock-web.js:1-44`

```js
// SCR-001 Tồn kho & khả dụng — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (phương án 1 "Bảng đủ ngang"). iPhone giữ stock.js.
// Là tab "Tồn kho" của trang Kho web (hub-web.js kho(): đầu trang "Kho" + thanh tab) — người dùng chốt 2026-12-02 bỏ trang riêng;
// thẻ bảng: hàng công cụ = nhóm nút viên lọc có số (seg, chốt Live lần 3 PA1) + ô tìm 320 bên phải · bảng Sản phẩm · Khả dụng · Tồn vật lý · Ngưỡng / mục tiêu · Lô gần hạn nhất · Chỉ báo · ›.
// Bỏ cột chi tiết bên phải của Flutter: bấm dòng mở Chi tiết tồn (SCR-003).
import { button, esc, icon, skeleton } from './ds.js';
import { PRODUCTS, STOCK_FILTERS, filterCount, visibleProducts } from './data.js';
import { indicatorBadge } from './stock.js';
import { kho, seg } from './hub-web.js';

const tabs = (sel = 'all', noCount = false) => seg(STOCK_FILTERS.map(([k, l, i]) => [l, noCount ? null : filterCount(PRODUCTS, i), k === sel]));
const search = (value = '') => `<label class="t7hw-search t7k-search">${icon('search')}<input type="search" value="${esc(value)}" placeholder="Tên, mã sản phẩm hoặc mã vạch">${value ? `<button type="button" class="t7sw-x" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : '<kbd>/</kbd>'}</label>`;
const name = (p) => `<span class="t7sw-name"><b>${esc(p.name)}</b><small>${esc(p.code)}${p.lotTracked ? ' · theo lô' : ''}</small></span>`;
const nearestLot = (p) => {
  const l = p.lots.find((x) => x.expired) || p.lots.find((x) => x.near) || p.lots[0];
  if (!l) return '<span class="t7sw-muted">—</span>';
  return `<span class="t7sw-lot${l.expired ? ' is-danger' : l.near ? ' is-warn' : ''}"><b class="t7-mono">${esc(l.expiry)}</b><small>Lô ${esc(l.code)}</small></span>`;
};
const threshold = (p) => (p.threshold == null ? '<span class="t7sw-muted">Chưa đặt</span>' : `<span class="t7-mono">${p.threshold} / ${p.target}</span>`);
const avail = (p) => `<b class="t7-mono t7sw-q${p.available === 0 ? ' is-danger' : ''}">${formatN(p.available)}</b><small class="t7sw-uom">${esc(p.uom)}</small>`;
const formatN = (n) => n.toLocaleString('de-DE');
const foot = (n) => `<footer class="t7sw-foot">Hiển thị ${n} / ${PRODUCTS.length} sản phẩm</footer>`;

// ---------------------------------------------------------------- bảng đủ ngang (chốt PA1)
const STATES = { loaded: ['all', ''], 'filter-low': ['low', ''], search: ['all', 'amox'], 'no-result': ['expired', 'royal'], selected: ['all', ''], stale: ['all', ''] };

/** state: loaded | filter-low | search | no-result | selected | stale | empty | loading | error | denied */
export function webStockListPage(state, { staff = false } = {}) {
  const wrap = (inner) => kho(state === 'empty' ? 'not-activated' : staff ? 'staff' : 'loaded', 'inventory', !staff, inner);
  if (state === 'empty') return wrap(`<section class="t7hw-card t7hw1-start"><span class="t7hw-ic">${icon('inbox')}</span><div><h2>Chưa có dữ liệu tồn kho</h2><p>Kho chưa có hàng. Lập phiếu nhận đầu tiên để bắt đầu theo dõi tồn kho.</p>${button('Lập phiếu nhận')}</div></section>`);
  if (state === 'error') return wrap(`<section class="t7hw-card t7hw1-start"><span class="t7hw-ic t7hw-ic--danger">${icon('error')}</span><div><h2>Không thể tải dữ liệu tồn kho</h2><p>Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.</p>${button('Thử lại', { variant: 'secondary' })}</div></section>`);
  const tableHead = '<thead><tr><th>Sản phẩm</th><th class="is-num">Khả dụng</th><th class="is-num">Tồn vật lý</th><th class="is-num">Ngưỡng / mục tiêu</th><th>Lô gần hạn nhất</th><th>Chỉ báo</th><th></th></tr></thead>';
  if (state === 'loading') {
    const sk = `<tr>${[180, 60, 60, 70, 90, 100, 0].map((w) => `<td>${w ? skeleton(14, { radius: 4, w: `${w}px` }) : ''}</td>`).join('')}</tr>`;
    return wrap(`<section class="t7hw-card"><div class="t7k-tool">${tabs('all', true)}${search()}</div><table class="t7sw-table">${tableHead}<tbody>${sk.repeat(6)}</tbody></table></section>`);
  }
  const [filter, query] = STATES[state] || STATES.loaded;
  const ind = STOCK_FILTERS.find(([k]) => k === filter)[2];
  const list = visibleProducts(PRODUCTS, ind, query);
  const stale = state === 'stale' ? `<div class="t7sw-stale">${icon('alert')}<span><b>Dữ liệu có thể đã cũ.</b> Hãy làm mới trước khi sử dụng.</span>${button('Làm mới', { variant: 'secondary', size: 'small' })}</div>` : '';
  const body = list.length
    ? `<table class="t7sw-table t7sw-table--click">${tableHead}<tbody>${list.map((p) => `<tr${state === 'selected' && p.id === 'tylo' ? ' class="is-hover"' : ''}><td>${name(p)}</td><td class="is-num">${avail(p)}</td><td class="is-num"><span class="t7-mono">${formatN(p.physical)}</span></td><td class="is-num">${threshold(p)}</td><td>${nearestLot(p)}</td><td>${indicatorBadge(p, ind)}</td><td class="t7sw-chev">${icon('chevronRight')}</td></tr>`).join('')}</tbody></table>${foot(list.length)}`
    : `<div class="t7sw-none"><b>Không có kết quả phù hợp</b><span>Thử tên, mã sản phẩm hoặc chọn bộ lọc khác.</span>${button('Xóa tìm kiếm và bộ lọc', { variant: 'secondary' })}</div>`;
  return wrap(`${stale}<section class="t7hw-card"><div class="t7k-tool">${tabs(filter)}${search(query)}</div>${body}</section>`);
}
```

### iPhone — Home Kho (lưới 2 cột) — `app/hub.js:84-104`

```js
    { t: 'Kiểm kê', ic: 'listCheck', n: activated ? HUB.openStocktakes : 0, s: activated && HUB.openStocktakes ? `${HUB.openStocktakes} phiên đang dở` : 'Đếm, rà soát và xử lý chênh lệch' },
    isOwner && { t: 'Giá trị kho', ic: 'coins', n: activated ? valN : 0, s: activated && valN ? `${HUB.programsReached} chương trình đạt mốc · ${HUB.costRunsPending} lần tính chờ công bố` : 'Giá nhập, chi phí mua và giá vốn' },
    { t: 'Báo cáo', ic: 'history', n: 0, s: isOwner ? 'Thẻ kho, biến động, lãi gộp, nhập hàng theo NCC' : 'Thẻ kho và biến động' },
    { t: 'Chính sách tồn', ic: 'shield', n: 0, s: 'Ngưỡng tồn và số ngày cận hạn' },
  ].filter(Boolean);
  const grid = `<div class="t7hbm-grid">${tiles.map((x) => `<button type="button"><div class="t7hbm-top"><span class="t7hbm-ic">${icon(x.ic)}</span>${x.n ? `<b class="t7-mono">${x.n}</b>` : ''}</div><b>${esc(x.t)}</b><span>${esc(x.s)}</span></button>`).join('')}</div>`;
  const search = `<div class="t7hbm-search">${icon('search')}<span>Tên, mã sản phẩm hoặc mã vạch</span></div>`;
  return `<div class="t7-scroll t7hbm">${search}${bannerHtml ? `<div class="t7hbm-banner">${bannerHtml}</div>` : ''}${grid}</div>`;
}
const mobileHubSub = (state) => (state === 'not-activated' ? 'Kho chính · Chưa có biến động' : `Kho chính · ${PRODUCTS.length} sản phẩm · Dữ liệu đến 09:41, 01/12/2026`);

/** SCR-090. state: loaded | not-activated | staff | loading | error */
export function hubPage(state, v) {
  const wide = v.width >= 1024;
  return scaffold({
    appbar: appBar('Kho', wide ? { leading: '' } : { leading: backBtn(), subtitle: ['loading', 'error'].includes(state) ? '' : mobileHubSub(state) }),
    body: hubBody(state, wide),
    placeWidth: wide ? Math.min(1120, v.width - 84) : v.width,
    windowWidth: v.width,
  });
}
```

### iPhone — Tồn kho (thước, dòng lô, thẻ, trang) — `app/stock.js:20-30`

```js
// ---------------------------------------------------------------- chỉ báo
/** StockIndicatorBadge: không chỉ báo → "Bình thường" success; có tone → chấm (danger: chấm rỗng); "Chưa có ngưỡng tồn" → neutral nền borderDefault. */
export function indicatorBadge(p, filter = null) {
  const k = primaryIndicator(indicatorsOf(p), filter);
  if (!k) return dotBadge('Bình thường', { tone: 'success' }).replace('<i class="t7-dot" aria-hidden="true"></i>', '');
  const ind = IND[k];
  if (ind.tone) return dotBadge(ind.label, { tone: ind.tone, hollow: ind.tone === 'danger' });
  return `<span class="t7-badge t7-badge--nc">${esc(ind.label)}</span>`;
}
function webTable(list, filter, selected) {
  return table([
```

###  — `app/stock.js:74-136`

```js
// ---------------------------------------------------------------- iPhone (chốt Impeccable Live 2026-12-04, PA2 "Thước tồn so với ngưỡng")
/** Dòng lô cần chú ý dưới thẻ: lô hết hạn (đỏ) ưu tiên, sau đó lô cận hạn (vàng). */
function lotNote(p) {
  const ex = p.lots.find((l) => l.expired);
  if (ex) return { tone: 'danger', text: `Lô ${ex.code} hết hạn ${ex.expiry} · ${qty(ex.physical, p.uom)}` };
  const nr = p.lots.find((l) => l.near);
  if (nr) return { tone: 'warning', text: `Lô ${nr.code} hết hạn ${nr.expiry} · còn ${nr.days} ngày` };
  return null;
}

/**
 * Thước tồn: khả dụng / mục tiêu (đầy = mục tiêu), vạch đen = ngưỡng; xanh / vàng (≤ ngưỡng) / đỏ (0).
 * Chưa có ngưỡng → thước gạch đứt + "Chưa có ngưỡng tồn". Dùng chung thẻ danh sách và đầu trang chi tiết iPhone.
 */
function stockMeter(p) {
  const cap = p.target ?? p.threshold;
  if (cap == null) return `<div class="t7sm-meter t7sm-meter--none" aria-hidden="true"></div><div class="t7sm-scale"><span>${esc(IND.notConfigured.label)}</span></div>`;
  const tone = p.available === 0 ? 'danger' : p.available <= p.threshold ? 'warning' : 'ok';
  const fill = Math.min(100, Math.round((p.available / cap) * 100));
  const tick = Math.round((p.threshold / cap) * 100);
  return `<div class="t7sm-meter t7sm-meter--${tone}" role="img" aria-label="Khả dụng ${p.available} trên mục tiêu ${cap}, ngưỡng ${p.threshold}"><i style="width:${fill}%"></i><em style="left:${tick}%"></em></div>
    <div class="t7sm-scale"><span>Ngưỡng ${p.threshold}</span><span>Mục tiêu ${esc(qty(cap, p.uom))}</span></div>`;
}

/**
 * Thẻ sản phẩm iPhone: tên + mã | số khả dụng (mono 20 w700 + đvt; 0 đỏ); thước tồn; chân (gạch trên): badge chỉ báo có tone + dòng lô.
 */
function mobileStockCard(p, filter) {
  const k = primaryIndicator(indicatorsOf(p), filter);
  const badge = k && IND[k].tone ? `<span class="t7-badge t7-badge--sm t7-badge--${IND[k].tone}">${esc(IND[k].label)}</span>` : '';
  const note = lotNote(p);
  const meter = stockMeter(p);
  return `<article class="t7sm-card" role="button">
    <div class="t7sm-top"><div class="t7sm-txt"><b>${esc(p.name)}</b><span>${esc(p.code)}</span></div>
      <div class="t7sm-qty${p.available === 0 ? ' is-zero' : ''}"><b class="t7-mono">${p.available}</b><small>${esc(p.uom)}</small></div></div>
    ${meter}
    ${badge || note ? `<div class="t7sm-foot">${badge}${note ? `<span class="t7sm-lot t7sm-lot--${note.tone}">${esc(note.text)}</span>` : ''}</div>` : ''}
  </article>`;
}

/** SCR-001 iPhone: app bar "Tồn kho" + phụ đề ngữ cảnh; dải công cụ trắng (ô tìm nền xám, chip lọc cuộn ngang); thân là chồng thẻ. */
function mobileStockList(state) {
  const page = (tools, body, center = false) => `<div class="t7-page t7sm">${appBar('Tồn kho', { subtitle: contextLine(), leading: back('Quay về Kho') })}
    ${tools}<div class="t7-scroll t7sm-scroll${center ? ' t7-vcenter' : ''}">${body}</div></div>`;
  if (state === 'loading') return page('', invLoading(['search', 'row', 'row', 'row', 'row']));
  if (state === 'error') return page('', invEmpty({ title: 'Không thể tải dữ liệu tồn kho', desc: 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', action: 'Thử lại', fill: false }), true);
  // Kho trống (rà luồng 2026-12-06): như web — câu mời + nút "Lập phiếu nhận" (mở luồng Nhận hàng).
  if (state === 'empty') return page('', invEmpty({ title: 'Chưa có dữ liệu tồn kho', desc: 'Kho chưa có hàng. Lập phiếu nhận đầu tiên để bắt đầu theo dõi tồn kho.', action: 'Lập phiếu nhận', fill: false }), true);

  const s = STOCK_STATES[state] || STOCK_STATES.loaded;
  const ind = STOCK_FILTERS.find(([k]) => k === s.filter)[2];
  const visible = visibleProducts(PRODUCTS, ind, s.query);
  const clear = s.query ? `<button type="button" class="t7sm-search__clear" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : '';
  const tools = `<div class="t7sm-tools">
    <label class="t7sm-search">${icon('search')}<input type="search" value="${esc(s.query)}" placeholder="Tên, mã sản phẩm hoặc mã vạch">${clear}</label>
    ${filterChips(STOCK_FILTERS.map(([k, l, i]) => [k, l, filterCount(PRODUCTS, i)]), s.filter)}</div>`;
  const stale = s.stale ? `${invStale('Dữ liệu có thể đã cũ', 'Hãy làm mới trước khi sử dụng.', 'Làm mới')}<i class="t7-gap" style="height:12px"></i>` : '';
  if (!visible.length) {
    return page(tools, `${stale}${invEmpty({ title: 'Không có kết quả phù hợp', desc: 'Thử tên, mã sản phẩm hoặc chọn bộ lọc khác.', action: 'Xóa tìm kiếm và bộ lọc', fill: false })}`);
  }
  return page(tools, `${stale}<div class="t7sm-stack">${visible.map((p) => mobileStockCard(p, ind)).join('')}</div>`);
}

```

### Dữ liệu / luật (đã có ở Flutter — đối chiếu) — `app/data.js:8-60`

```js
/** formatQuantity: số nguyên → không thập phân; còn lại tối đa 3 chữ số, bỏ 0 cuối, dấu phẩy. */
export function formatQuantity(q) {
  if (q === Math.round(q)) return String(Math.round(q));
  return q.toFixed(3).replace(/0+$/, '').replace('.', ',');
}
/** formatStockQuantity: "41 hộp", "1,5 chai". */
export const qty = (q, uom) => `${formatQuantity(q)} ${uom}`;
/** formatStockContextAsOf: "09:41, 01/12/2026". */
export const asOfComma = () => `${NOW.hh}:${NOW.mm}, ${NOW.dd}/${NOW.mo}/${NOW.yyyy}`;
/** formatStockAsOfDot: "09:41 · 01/12/2026". */
export const asOfDot = () => `${NOW.hh}:${NOW.mm} · ${NOW.dd}/${NOW.mo}/${NOW.yyyy}`;
/** Dòng ngữ cảnh đầu danh sách / chi tiết. */
export const contextLine = () => `${WAREHOUSE} · Dữ liệu đến ${asOfComma()}`;

/** MoneyFormatter.formatMinor: "185.000đ". */
export const money = (n) => `${Math.round(n).toLocaleString('de-DE')}đ`;

// ---------------------------------------------------------------- chỉ báo tồn (logic/stock/stock_indicator_rules.dart)
export const IND = {
  out: { label: 'Hết hàng', tone: 'danger' },
  expired: { label: 'Có lô hết hạn', tone: 'danger' },
  low: { label: 'Tồn thấp', tone: 'warning' },
  nearExpiry: { label: 'Có lô cận hạn', tone: 'warning' },
  notConfigured: { label: 'Chưa có ngưỡng tồn', tone: null },
};
const PRIORITY = ['out', 'expired', 'low', 'nearExpiry', 'notConfigured'];

/** stockIndicators */
export function stockIndicators({ available, threshold, hasExpired, hasNearExpiry }) {
  const res = [];
  if (available === 0) res.push('out');
  if (hasExpired) res.push('expired');
  if (threshold != null && available > 0 && available <= threshold) res.push('low');
  if (hasNearExpiry) res.push('nearExpiry');
  if (threshold == null) res.push('notConfigured');
  return res;
}
/** primaryIndicator (filter: khoá chip, null = Tất cả) */
export function primaryIndicator(all, filter = null) {
  if (filter) {
    if (all.includes(filter)) return filter;
    if (all.includes('notConfigured')) return 'notConfigured';
    return null;
  }
  return PRIORITY.find((k) => all.includes(k)) || null;
}
/** urgencyRank */
export function urgencyRank(all) {
  const u = ['out', 'expired', 'low', 'nearExpiry'];
  const i = u.findIndex((k) => all.includes(k));
  if (i >= 0) return i;
  return all.includes('notConfigured') ? 5 : 4;
}
```

###  — `app/data.js:100-121`

```js
export const byId = (id) => PRODUCTS.find((p) => p.id === id);

/** StockFilter (logic/stock/stock_list_rules.dart): [khoá, nhãn, chỉ báo]. */
export const STOCK_FILTERS = [['all', 'Tất cả', null], ['out', 'Hết hàng', 'out'], ['low', 'Tồn thấp', 'low'], ['nearExpiry', 'Cận hạn', 'nearExpiry'], ['expired', 'Hết hạn', 'expired']];
export const filterCount = (list, ind) => (ind ? list.filter((p) => indicatorsOf(p).includes(ind)).length : list.length);
/** visibleProducts: lọc chip + từ khoá; "Tất cả" sắp ổn định theo urgencyRank. */
export function visibleProducts(list, ind, query = '') {
  const q = query.trim().toLowerCase();
  const f = list.filter((p) => (!ind || indicatorsOf(p).includes(ind)) && (!q || `${p.name} ${p.code} ${p.barcode}`.toLowerCase().includes(q)));
  if (ind) return f;
  return f.map((p, i) => ({ p, i, r: urgencyRank(indicatorsOf(p)) })).sort((a, b) => a.r - b.r || a.i - b.i).map((x) => x.p);
}

// ---------------------------------------------------------------- Hub (data/hub/warehouse_hub_summary.dart)
/** Số "Cần chú ý" của tồn: đếm theo sản phẩm (out / low / expired / near). */
export function hubProblems(list = PRODUCTS) {
  const c = (k) => list.filter((p) => indicatorsOf(p).includes(k)).length;
  const products = list.filter((p) => ['out', 'low', 'expired', 'nearExpiry'].some((k) => indicatorsOf(p).includes(k))).length;
  const parts = [[c('out'), 'hết hàng'], [c('low'), 'tồn thấp'], [c('expired'), 'có lô hết hạn'], [c('nearExpiry'), 'có lô cận hạn']].filter(([n]) => n > 0).map(([n, t]) => `${n} ${t}`);
  return products ? { count: products, text: parts.join(' · ') } : null;
}
export const HUB = { activated: true, openStocktakes: 2, programsReached: 1, costPeriodToClose: '11/2026', costRunsPending: 1 };
```

### DS dùng chung — `app/ds.js:183-199`

```js
export function appBar(title, { subtitle = '', back = false, leading = '', center = false, actions = '' } = {}) {
  const lead = leading ? `<span class="t7-appbar__lead">${leading}</span>` : back ? `<span class="t7-appbar__lead"><button type="button" class="t7-appbar__back" aria-label="Quay lại">${icon('chevronLeft')}</button></span>` : '';
  return `<header class="t7-appbar${subtitle ? ' t7-appbar--sub' : ''}${lead ? ' has-lead' : ''}${center ? ' t7-appbar--center' : ''}">
    ${lead}
    <div class="t7-appbar__titles"><h1 class="t7-appbar__title">${esc(title)}</h1>${subtitle ? `<p class="t7-appbar__sub">${esc(subtitle)}</p>` : ''}</div>
    ${actions ? `<span class="t7-appbar__actions">${actions}</span>` : ''}
  </header>`;
}

/**
 * Thanh chuyển mục iPhone (thay hàng tab của trang Kho web): dải trắng dưới app bar, viên cuộn ngang, viên đang mở nền đậm.
 * Báo cáo: Nhập – xuất – tồn | Lãi gộp | Nhập hàng theo NCC (chỉ chủ); Giá trị kho: Giá vốn | Chương trình NCC.
 */
export const mobileSwitch = (items, on) => `<nav class="t7msw" role="tablist">${items.map((t, i) => `<button type="button" role="tab" aria-selected="${i === on}"${i === on ? ' class="is-on"' : ''}>${esc(t)}</button>`).join('')}</nav>`;
/** Trang iPhone của mục có thanh chuyển, ca đang tải / lỗi / trống: app bar tên mục + ← "Quay về Kho" + thanh viên + thân (+ đáy). */
export const mobileTabPage = (title, sw, body, { cls = '', bottom = '' } = {}) => `<div class="t7-page${cls ? ` ${cls}` : ''}">${appBar(title, { leading: `<button type="button" class="t7-appbar__back" aria-label="Quay về Kho">${icon('arrowLeft')}</button>` })}${sw}${body}${bottom}</div>`;
export const closeBtn = () => `<button type="button" class="t7-appbar__back" aria-label="Đóng">${icon('close')}</button>`;
```

###  — `app/ds.js:394-396`

```js
export const dotBadge = (label, { tone = 'neutral', hollow = false, small = false } = {}) =>
  `<span class="t7-badge t7-badge--${tone}${small ? ' t7-badge--sm' : ''}"><i class="t7-dot${hollow ? ' t7-dot--hollow' : ''}" aria-hidden="true"></i>${esc(label)}</span>`;

```

###  — `app/ds.js:466-486`

```js
/** InventoryLoading: khối VSkeleton theo loại (heading 24 r4 · card 96 r12 · row 64 r12 · search 44 r12 · text 13 r4), khe 12. */
const SKEL = { heading: [24, 4], card: [96, 12], row: [64, 12], search: [44, 12], text: [13, 4] };
export const invLoading = (blocks = ['heading', 'card', 'card']) => `<div class="t7-stack12" aria-label="Đang tải">${blocks.map((b) => skeleton(SKEL[b][0], { radius: SKEL[b][1] })).join('')}</div>`;

/** InventoryEmpty: VEmptyState (media inbox, tiêu đề, mô tả) + (khe 16 + VButton secondary). InventoryDenied: media lock, "Bạn chưa có quyền …", nút "Về Kho". */
export const invEmpty = ({ title, desc, action = '', fill = true }) => emptyState({
  header: [emptyMedia('inbox'), emptyTitle(title), emptyDesc(desc)],
  content: action ? `${gap(16)}<div class="t7-empty__act">${button(action, { variant: 'secondary' })}</div>` : '', fill,
});
export const invDenied = (what, next) => emptyState({
  header: [emptyMedia('lock'), emptyTitle(`Bạn chưa có quyền ${what}`), emptyDesc(next)],
  content: `${gap(16)}<div class="t7-empty__act">${button('Về Kho', { variant: 'secondary' })}</div>`,
});
/** InventoryStale: VBanner warning + khe 8 + VButton secondary. InventoryLocked: VBanner info. */
export const invStale = (title, desc, action = 'Tải lại') => `<div class="t7-stack8 t7-start">${banner('warning', title, desc)}${button(action, { variant: 'secondary' })}</div>`;
export const invLocked = (title, desc) => banner('info', title, desc);

/** K7FilterChips: hàng VChip cuộn ngang khe 8; chip chọn tone primary; count → " n" (0 → textSecondary). */
export const filterChips = (items, selected) => `<div class="t7-chips">${items.map(([key, label, count]) => `<button type="button" class="t7-chip t7-chip--${key === selected ? 'primary' : 'neutral'}" aria-pressed="${key === selected}"><span>${esc(label)}</span>${count != null ? `<em class="${count === 0 ? 'is-zero' : ''}"> ${count}</em>` : ''}</button>`).join('')}</div>`;

/** VConfirmDialog (showDialog, mọi khổ): hộp 280–440 bo 16 nền surface, đệm 24 (web) / 20; tiêu đề H3 w700; khe 8; câu bodyDefault textSecondary; khe 24; nút canh phải khe 8: Hủy (secondary) | hành động (primary, danger khi destructive). */
```

### CSS — app bar, ô tìm, chip, badge, rỗng — `styles/t7.css:39-45`

```css
.t7-appbar { flex: 0 0 auto; display: flex; align-items: center; height: 57px; padding: 0 var(--c45-v2-space-4); background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t7-appbar--sub { height: 64px; }
.t7-appbar__lead { display: grid; place-items: center; flex: 0 0 56px; width: 56px; height: 56px; margin: 0 var(--c45-v2-space-4) 0 calc(-1 * var(--c45-v2-space-4)); }
.t7-appbar__back { display: grid; place-items: center; width: 48px; height: 48px; padding: 0; border: 0; border-radius: var(--c45-v2-radius-pill); background: transparent; color: var(--c45-v2-text-primary); font-size: 24px; cursor: pointer; }
.t7-appbar__titles { min-width: 0; }
.t7-appbar__title { margin: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7-appbar__sub { margin: 2px 0 0; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
```

###  — `styles/t7.css:100-124`

```css
.t7-search { flex: 1; min-width: 0; display: flex; align-items: center; gap: 5px; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); color: var(--c45-v2-text-secondary); font-size: 20px; }
.t7-search input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t7-search input::-webkit-search-cancel-button { display: none; }
.t7-search:focus-within, .t7-search.is-focus { border-color: var(--c45-v2-action-primary-default); box-shadow: 0 0 0 3px var(--c45-v2-surface-success); }
.t7-search__clear { display: grid; place-items: center; width: 40px; height: 40px; margin-right: -10px; padding: 0; border: 0; border-radius: var(--c45-v2-radius-pill); background: transparent; color: var(--c45-v2-text-secondary); font-size: 20px; cursor: pointer; }

/* ------------------------------------------------ VChip / VBadge / VIconBox / VCard */
.t7-chip { display: inline-flex; align-items: center; gap: var(--c45-v2-space-2); max-width: 100%; padding: 6px var(--c45-v2-space-3); border: 1px solid; border-radius: var(--c45-v2-radius-pill); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; white-space: nowrap; cursor: pointer; }
.t7-chip > span { min-width: 0; overflow: hidden; text-overflow: ellipsis; }
.t7-chip--neutral { background: var(--c45-v2-surface-canvas); border-color: var(--c45-v2-border-strong); color: var(--c45-v2-text-primary); }
.t7-chip--primary { background: var(--c45-v2-surface-brand); border-color: var(--c45-v2-border-brand); color: var(--c45-v2-text-brand); }
.t7-chip--success { background: var(--c45-v2-surface-success); border-color: var(--c45-v2-border-success); color: var(--c45-v2-text-success); }
.t7-chip__icon { display: grid; font-size: 16px; }
.t7-chip__x { display: grid; margin-left: -4px; font-size: 16px; }
.t7-chip--remove { padding-right: var(--c45-v2-space-1); }
/* Expanded(VChip): Container chặt bề ngang → Row bị kéo đầy, chữ canh trái, cắt "…" */
.t7-chip--full { flex: 1 1 0; min-width: 0; justify-content: flex-start; }
.t7-hscroll { flex: 0 0 auto; overflow-x: auto; scrollbar-width: none; }
.t7-hscroll::-webkit-scrollbar { display: none; }
.t7-chiprow { display: flex; gap: var(--c45-v2-space-2); width: max-content; }

.t7-badge { display: inline-flex; flex: 0 0 auto; align-self: flex-start; padding: 6px 10px; border-radius: var(--c45-v2-radius-pill); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; white-space: nowrap; }
.t7-badge--sm { padding: 2px 8px; font-size: var(--sh-fs-xs); line-height: 18px; }
.t7-badge--success { background: var(--c45-v2-surface-success); color: var(--c45-v2-text-success); }
.t7-badge--warning { background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); }
```

###  — `styles/t7.css:153-167`

```css
.t7-empty { flex: 0 0 auto; display: flex; flex-direction: column; align-items: center; padding: var(--c45-v2-space-6); }
.t7-empty--fill { flex: 1; min-height: 0; justify-content: center; }
.t7-empty--surface { background: var(--c45-v2-surface-default); border-radius: var(--c45-v2-radius-card); }
.t7-empty__inner { display: flex; flex-direction: column; align-items: center; }
.t7-empty__head { max-width: 360px; display: flex; flex-direction: column; align-items: center; }
.t7-empty__media { background: var(--c45-v2-surface-canvas); color: var(--c45-v2-text-secondary); }
.t7-empty--danger .t7-empty__media { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
.t7-empty__title { margin: 0; text-align: center; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7-empty--danger .t7-empty__title { color: var(--c45-v2-text-danger); }
.t7-empty__desc { margin: 0; text-align: center; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }

/* VSkeleton */
.t7-skel { display: block; flex: 0 0 auto; background: var(--c45-v2-border-default); animation: t7-pulse 1.2s ease-in-out infinite alternate; }
@keyframes t7-pulse { from { opacity: 1; } to { opacity: .45; } }
@media (prefers-reduced-motion: reduce) { .t7-skel { animation: none; } }
```

###  — `styles/t7.css:229-253`

```css
.t7-badge--neutral { background: var(--c45-v2-surface-canvas); color: var(--c45-v2-text-primary); }
.t7-icon-btn--appbar { margin-right: -12px; }
.t7-small--muted { color: var(--c45-v2-text-muted); }
.t7-caption { margin: 0; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7-gap-h8 { display: block; flex: 0 0 8px; }
.t7-appbar__actions { margin-left: auto; margin-right: -12px; display: flex; }
.t7-appbar__actions .t7-icon-btn { font-size: 24px; }
.t7-appbar__titles { flex: 1; }


/* ================================================ Theme 5 — chung */
.t7-mono { font-family: var(--c45-v2-font-mono); font-style: normal; }
.t7-bottombar > .t7-col { padding: var(--c45-v2-space-4); }             /* bottomBar tự đệm 16 (Padding / SafeArea + Padding) */
.t7-row2 { display: flex; gap: var(--c45-v2-space-4); }
.t7-row2 > * { flex: 1 1 0; min-width: 0; }
.t7-row2--12 { gap: 12px; }
.t7-stack16 { display: flex; flex-direction: column; gap: var(--c45-v2-space-4); }
.t7-stack8 { display: flex; flex-direction: column; gap: var(--c45-v2-space-2); }
.t7-empty--primary .t7-empty__media { background: var(--c45-v2-surface-brand); color: var(--c45-v2-action-primary-default); }
.t7-empty--warning .t7-empty__media { background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); }
.t7-ibox--muted { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-secondary); }
.t7-badge--info { background: var(--c45-v2-surface-info); color: var(--c45-v2-text-info); }
.t7-badge--danger { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
.t7-banner__footer { margin: 4px 0 0 32px; }
.t7-bannerlink { padding: 0; border: 0; background: transparent; font: inherit; font-size: 11px; line-height: 16px; font-weight: 600; color: var(--c45-v2-action-primary-default); cursor: pointer; }
```

###  — `styles/t7.css:441-455`

```css
.t7-badge { align-items: center; }
.t7-dot { flex: 0 0 8px; width: 8px; height: 8px; margin-right: 4px; border-radius: 50%; background: currentColor; }
.t7-dot--hollow { background: transparent; border: 2px solid currentColor; }
.t7-badge--nc { background: var(--c45-v2-border-default); color: var(--c45-v2-text-primary); }

/* VStockRow trailing */
.t7-qty { display: flex; flex-direction: column; align-items: flex-end; gap: 4px; }
.t7-qty > b { font-size: 16px; line-height: 22px; font-weight: 700; color: var(--c45-v2-text-primary); white-space: nowrap; font-variant-numeric: tabular-nums; }

/* K7FilterChips */
.t7-chips { display: flex; gap: 8px; overflow-x: auto; scrollbar-width: none; }
.t7-chips::-webkit-scrollbar { display: none; }
.t7-chips .t7-chip { flex: 0 0 auto; gap: 0; }
.t7-chips .t7-chip em { font-style: normal; white-space: pre; }
.t7-chips .t7-chip em.is-zero { color: var(--c45-v2-text-secondary); }
```

### CSS — web khung + thẻ (.t7hw-*, .t7k-*) — `styles/t7.css:528-547`

```css
.t7hw-page { flex: 1; min-height: 0; overflow-y: auto; background: var(--c45-v2-surface-canvas); }
.t7hw { max-width: 1120px; margin: 0 auto; padding: 32px 32px 40px; display: flex; flex-direction: column; gap: 20px; }
.t7hw a { color: inherit; text-decoration: none; cursor: pointer; }
.t7hw-head { display: flex; align-items: flex-end; justify-content: space-between; gap: 24px; }
.t7hw-head h1 { margin: 0; font-size: 28px; line-height: 36px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7hw-head p { margin: 4px 0 0; font-size: var(--sh-fs-md); line-height: 20px; color: var(--c45-v2-text-secondary); }
.t7hw-head__acts { display: flex; gap: 8px; }
.t7hw-head__acts .t7-btn .icon { font-size: 18px; }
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

###  — `styles/t7.css:572-576`

```css
.t7hw-ic--danger { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
.t7hw1-start { display: flex; align-items: flex-start; gap: 12px; padding: 20px 16px; }
.t7hw1-start h2 { margin: 0; font-size: 16px; line-height: 24px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7hw1-start p { margin: 4px 0 12px; font-size: var(--sh-fs-md); line-height: 20px; color: var(--c45-v2-text-secondary); }
.t7hw1-skel { display: flex; flex-direction: column; gap: 12px; padding: 16px; }
```

###  — `styles/t7.css:1045-1065`

```css
.t7k { max-width: 1120px; margin: 0 auto; padding: 28px 32px 40px; display: flex; flex-direction: column; }
.t7k-head { display: flex; align-items: center; justify-content: space-between; gap: 24px; }
.t7k-head .t7-btn .icon { font-size: 18px; }
.t7k-title { display: flex; align-items: baseline; gap: 12px; min-width: 0; }
.t7k-title h1 { margin: 0; font-size: 22px; line-height: 32px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7k-title p { margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; color: var(--c45-v2-text-secondary); white-space: nowrap; }
.t7k-tabs { display: flex; gap: 4px; margin: 16px 0 20px; border-bottom: 1px solid var(--c45-v2-border-strong); overflow-x: auto; scrollbar-width: none; }
.t7k-tab { display: inline-flex; align-items: center; gap: 6px; padding: 10px 12px 12px; margin-bottom: -1px; border-bottom: 2px solid transparent; font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-secondary); white-space: nowrap; cursor: pointer; }
.t7k-tab .icon { font-size: 18px; }
.t7k-tab:hover { color: var(--c45-v2-text-primary); }
.t7k-tab.is-on { color: var(--c45-v2-text-brand); border-bottom-color: var(--c45-v2-action-primary-default); }
.t7k-tab em { min-width: 20px; padding: 0 6px; border-radius: 999px; background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); font-style: normal; font-size: 12px; line-height: 18px; font-weight: 700; text-align: center; }
.t7k-body { display: flex; flex-direction: column; gap: 16px; }
.t7k-tool { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 12px 16px; }
.t7k-seg { display: inline-flex; gap: 2px; padding: 3px; border-radius: 10px; background: var(--c45-v2-surface-canvas); border: 1px solid var(--c45-v2-border-default); }
.t7k-pill { display: inline-flex; align-items: center; gap: 6px; height: 32px; padding: 0 12px; border-radius: 7px; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); white-space: nowrap; cursor: pointer; }
.t7k-pill:hover { color: var(--c45-v2-text-primary); }
.t7k-pill em { font-style: normal; font-size: 12px; font-weight: 700; color: var(--c45-v2-text-muted); }
.t7k-pill.is-on { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-primary); box-shadow: 0 1px 2px rgb(14 17 22 / 10%); }
.t7k-pill.is-on em { color: var(--c45-v2-text-brand); }
.t7k-search { width: 320px; height: 40px; }
```

### CSS — web bảng Tồn kho (.t7sw-*) — `styles/t7.css:608-636`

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

### CSS — iPhone Tồn kho (.t7sm-*) — `styles/t7.css:1601-1630`

```css
.t7sm .t7sm-tools { flex: 0 0 auto; display: flex; flex-direction: column; gap: 10px; padding: 12px 16px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t7sm .t7sm-tools .t7-chips { margin: 0 -16px; padding: 0 16px; }
.t7sm .t7sm-search { display: flex; align-items: center; gap: 8px; height: 40px; padding: 0 2px 0 12px; border: 1px solid transparent; border-radius: 10px; background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-secondary); font-size: 18px; }
.t7sm .t7sm-search:focus-within { border-color: var(--c45-v2-action-primary-default); background: var(--c45-v2-surface-default); }
.t7sm .t7sm-search input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t7sm .t7sm-search input::-webkit-search-cancel-button { display: none; }
.t7sm .t7sm-search button { display: grid; place-items: center; width: 36px; height: 36px; padding: 0; border: 0; border-radius: 8px; background: transparent; font-size: 20px; cursor: pointer; }
.t7sm .t7sm-search__clear { color: var(--c45-v2-text-secondary); }
.t7sm .t7sm-scroll { padding: 12px 16px 32px; }
.t7sm .t7sm-stack { display: flex; flex-direction: column; gap: 8px; }
.t7sm .t7sm-card { display: flex; flex-direction: column; gap: 8px; padding: 12px 14px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); cursor: pointer; }
.t7sm .t7sm-top { display: flex; align-items: flex-start; gap: 12px; }
.t7sm .t7sm-txt { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.t7sm .t7sm-txt b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7sm .t7sm-txt span { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7sm .t7sm-qty { flex: 0 0 auto; display: flex; align-items: baseline; gap: 4px; }
.t7sm .t7sm-qty b { font-size: 20px; line-height: 24px; font-weight: 700; font-variant-numeric: tabular-nums; color: var(--c45-v2-text-primary); }
.t7sm .t7sm-qty small { font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7sm .t7sm-qty.is-zero b { color: var(--c45-v2-text-danger); }
.t7sm .t7sm-meter { position: relative; height: 6px; border-radius: 3px; background: var(--c45-v2-neutral-200); }
.t7sm .t7sm-meter i { position: absolute; inset: 0 auto 0 0; border-radius: 3px; background: var(--c45-v2-action-primary-default); }
.t7sm .t7sm-meter--warning i { background: var(--c45-v2-warning-400); }
.t7sm .t7sm-meter--danger i { background: var(--c45-v2-danger-500); }
.t7sm .t7sm-meter--none { background: repeating-linear-gradient(90deg, var(--c45-v2-neutral-200) 0 6px, transparent 6px 10px); }
.t7sm .t7sm-meter em { position: absolute; top: -3px; bottom: -3px; width: 2px; margin-left: -1px; border-radius: 1px; background: var(--c45-v2-text-primary); }
.t7sm .t7sm-scale { display: flex; justify-content: space-between; margin-top: -4px; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; }
.t7sm .t7sm-foot { display: flex; flex-wrap: wrap; align-items: center; gap: 6px 8px; padding-top: 8px; border-top: 1px solid var(--c45-v2-border-default); }
.t7sm .t7sm-lot { font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; }
.t7sm .t7sm-lot--danger { color: var(--c45-v2-text-danger); }
.t7sm .t7sm-lot--warning { color: var(--c45-v2-text-warning); }
```

### CSS — iPhone Home + thanh viên (.t7hbm-*, .t7msw) — `styles/t7.css:2725-2743`

```css
.t7hbm { padding: 12px 16px 24px; background: var(--c45-v2-surface-canvas); }
.t7hbm .t7hbm-search { display: flex; align-items: center; gap: 8px; height: 40px; padding: 0 12px; border-radius: 10px; background: var(--c45-v2-neutral-200); font-size: var(--sh-fs-md); color: var(--c45-v2-text-muted); }
.t7hbm .t7hbm-search svg { width: 18px; height: 18px; }
.t7hbm .t7hbm-banner { margin-top: 12px; }
.t7hbm .t7hbm-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin-top: 12px; }
.t7hbm .t7hbm-grid button { display: flex; flex-direction: column; align-items: stretch; gap: 4px; min-height: 120px; padding: 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); font: inherit; text-align: left; cursor: pointer; }
.t7hbm .t7hbm-top { display: flex; justify-content: space-between; align-items: center; margin-bottom: 8px; }
.t7hbm .t7hbm-top b { min-width: 24px; padding: 0 8px; border-radius: 12px; background: #FFF4D6; font-size: 13px; line-height: 22px; text-align: center; color: #8A5A00; }
.t7hbm .t7hbm-ic { display: grid; place-items: center; width: 32px; height: 32px; border-radius: 8px; background: var(--c45-v2-primary-100); color: var(--c45-v2-text-brand); }
.t7hbm .t7hbm-ic svg { width: 18px; height: 18px; }
.t7hbm .t7hbm-grid button > b { font-size: 15px; line-height: 20px; color: var(--c45-v2-text-primary); }
.t7hbm .t7hbm-grid button > span { font-size: 12px; line-height: 16px; color: var(--c45-v2-text-secondary); }

/* Thanh chuyển mục iPhone (thay hàng tab trang Kho web) — Báo cáo 3 viên, Giá trị kho 2 viên */
.t7msw { flex: 0 0 auto; display: flex; gap: 8px; padding: 10px 16px 2px; overflow-x: auto; scrollbar-width: none; background: var(--c45-v2-surface-default); }
.t7msw::-webkit-scrollbar { display: none; }
.t7msw button { flex: none; height: 32px; padding: 0 14px; border: 1px solid var(--c45-v2-border-default); border-radius: 16px; background: var(--c45-v2-surface-default); font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); white-space: nowrap; cursor: pointer; }
.t7msw .is-on { border-color: transparent; background: var(--c45-v2-text-primary); color: var(--c45-v2-surface-default); }
.t7msw:has(+ .t7-scroll) { padding-bottom: 12px; border-bottom: 1px solid var(--c45-v2-border-default); }
```
