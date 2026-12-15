# T7-F2 Chi tiết tồn + sheet lô / nguồn + Lịch sử giá vốn + So sánh NCC (SCR-003, P5) — Implementation Plan

> Phase: 10-8 (Theme 7 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-14, kể cả cách vẽ hộp bằng `OverlayPortal` và các mục "Mặc định Claude chọn") | Làm ✅ | Review ✅ (lượt 2, chờ `db_check.sh` của người dùng cho SQL Task 1)
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 7 (Kho & Giá vốn)" ("Rà luồng 2026-12-06", "Bổ sung 2026-12-07"); [T7-F1](T7-F1-khung-kho-ton-kho.md) mục "Thiết kế chung cho T7-F1…F12" + Global Constraints (áp nguyên cho plan này).
> **Phụ thuộc:** làm sau T7-F1 (dùng `warehouseUsesWebLayout`, `WarehouseWebFrame`, `StockMeterBar`, `StockOverviewItem.nearestLot`, mẫu `t7f1_samples.dart`).

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** Web (≥ 1024) bấm dòng bảng Tồn kho mở **hộp Chi tiết tồn 900** đè trên bảng (giữ route `/warehouse/stock/:id`), trong hộp có bảng lô, thẻ Giá vốn | Nguồn cập nhật, chân "Lịch sử giá vốn" (hộp 640 chồng lên) · "So sánh nhà cung cấp" (cùng hộp đổi nội dung) · "Xem thẻ kho"; iPhone có **trang Chi tiết tồn** kiểu thước tồn + nhóm iOS, **sheet Lô** có thước thời gian tới hạn, **sheet Nguồn** có dòng phiếu nhận ›, **sheet Lịch sử giá vốn** nhóm iOS và **So sánh NCC** dạng thanh so giá — đúng prototype Theme 7 đã chốt.

**Architecture:** Dựng `InventorySubroutePage` (chép khung `SalesSubroutePage`, không import chéo feature) nhưng **giữ route trong navigator của StoreShell** và vẽ nền chắn + hộp bằng `OverlayPortal.targetsRootOverlay` ở khổ rộng (Q1 — thay cách `parentNavigatorKey: rootNavigatorKey` của Thiết kế chung F1, có bằng chứng test). `StockDetailPage` giữ `StockDetailCubit`, rẽ `StockDetailWide` (nội dung hộp, có chế độ So sánh NCC) / `StockDetailNarrow`. Lịch sử giá vốn: web `showDialog` 640, iPhone sheet riêng; cả hai trả `runId` cho nơi gọi mở lần tính. Hai RPC trả thêm trường (`near_expiry_days`; `run_id`, `run_kind`, `period_month`).

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system`; Postgres (Supabase) migration.

**Nguồn hình:** `specs/themes/theme-07/03.design/prototype/html/app/{stock-detail-web.js, stock.js (mobileDetail, mobileLotSheet, provenanceSheet), costing.js (mobileCostVersionsSheet, VERSIONS), supplier.js (COMPARE, mobileCompare), data.js}`, `styles/t7.css`. Không dựng theo câu "Flutter: …" trong `cases.js`, không theo `detailBody` / `heroCard` / `costBlock` / `lotSheet` (web) / `costVersionsSheet` (web) / `supplierComparePage` nhánh web (đó là app cũ).

## Thay đổi so với "Thiết kế chung" F1 (người dùng duyệt 2026-12-14)

F1 ghi: "Màn con web: xem / sửa nhỏ = hộp giữ route trên bảng tab (route con `parentNavigatorKey: rootNavigatorKey`, phủ cả thanh bên)". **Không dùng được cho Kho** — test tạm 2026-12-14 (go_router 17.5.0, xoá sau khi chạy):

| Cách | Kết quả |
|---|---|
| Route hộp `parentNavigatorKey: rootNavigatorKey` dưới `ShellRoute`, rồi `push` một route khác trong cùng `ShellRoute` (như "Xem thẻ kho", "Sửa ngưỡng", "Điều chỉnh lô", "Xem chương trình" — **mọi** nút của hộp) | **Lỗi** `navigator.dart:4068 '!keyReservation.contains(key)'`: go_router nhân bản `ShellRouteMatch` cùng `pageKey` / `navigatorKey` (`match.dart:616-656`) |
| Như trên nhưng đóng hộp rồi `push` | Chạy, nhưng ← về bảng (mất hộp); iPhone cũng là route gốc ⇒ ← từ thẻ kho không về Chi tiết tồn |
| **Route trong navigator StoreShell, hộp vẽ bằng `OverlayPortal.targetsRootOverlay`** (`Visibility(maintainState)` + `ExcludeFocus` khi route không trên cùng) | **Chạy:** hộp + nền chắn phủ cả thanh bên (1280 × 800), `push` trang khác đè lên (hộp còn trong cây, không hit-test được), ← về lại hộp, `initState` chỉ 1 lần; iPhone là trang thường trong StoreShell |

⇒ Plan này dùng cách thứ ba (Q1) cho mọi hộp giữ route của Kho (F3…F12 dùng lại). Task 9 sửa dòng "Màn con web" ở Thiết kế chung F1. **Mặc định Claude chọn.**

## Global Constraints

Áp nguyên Global Constraints của T7-F1 (chữ nguyên văn, màu `context.vColors`, cỡ chữ ra đúng số + comment dòng CSS, rule CSS không `font-weight` = w400, số mono `VTypography` mono + `tabularFigures`, `VAppBar` có `subtitle`, ranh giới feature, SQL sửa thẳng migration gốc + **người dùng tự chạy** `tools/db_check.sh`, test sửa file nào chạy cả file, golden viền `foreground`, review tự mở từng cặp ảnh). Thêm:

- `--c45-v2-elevation-e4` = `BoxShadow(offset: Offset(0, 24), blurRadius: 56, color: Color(0x330E1116))` (`specs/prototype/shared/tokens.css:146`, DS không có token) — dùng cho hộp 900 và 640.
- Token tra 2026-12-14 (`tokens.css`): `surface-subtle` `#E5E8EB` = `VColors.neutral200`; `neutral-300` `#D0D5DA` = `VColors.neutral300`; `icon-muted` `#9AA3AD` = `VColors.neutral400` (**không** phải `textMuted` `#6B7480`); `icon-secondary` `#6B7480` = `textMuted`; `primary-200` `#B8DFBD` (≠ `VColors.primary200` `#BDD9C2` → literal); `warning-300` `#F0BC4E`, `warning-400` `#E5A41F`, `danger-500` `#B53232` → literal + `// tokens.css:<dòng>`.
- Không đổi chữ ký RPC (chỉ thêm khoá trả về).

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | **`InventorySubroutePage<T> extends Page<T>`** (`presentation/patterns/inventory_subroute_page.dart`, + `InventorySubrouteScope(isDialog, maxWidth)`), một lớp cho hai khổ (`Page.canUpdate` so `runtimeType`). Tham số: `maxWidth`, `radius = 16`, `background` (mặc định `vColors.background` = canvas, `t7.css:672`), `shadow = e4`, `maxHeightInset = 48` (`max-height: calc(100% - 48px)`, `t7.css:673`), `onDismiss`. Route `PageRoute`: `opaque = false`, `maintainState = true`, `barrierColor = null`; **khổ rộng** (`warehouseUsesWebLayout(MediaQuery.sizeOf(navigator!.context))`): `buildPage` trả `OverlayPortal.targetsRootOverlay(controller, child: SizedBox.shrink(), overlayChildBuilder: …)` — controller `show()` ở `install()`; `overlayChildBuilder` trả `FadeTransition(opacity: animation)` → `Visibility(visible: isCurrent, maintainState: true)` (Offstage + `TickerMode(false)`, **giữ cây con** — không trả `SizedBox.shrink()`: test 2026-12-14 cho thấy cách đó huỷ hộp mỗi lần bị che, mất cubit / chế độ So sánh / `refresh()` sau Sửa ngưỡng) → `ExcludeFocus(excluding: !isCurrent)` (Esc của trang che không tới hộp) → `Stack`: nền chắn `VColors.neutral900` α 0.48 (`GestureDetector` chạm → dismiss, `Key('inventory_subroute_scrim')`) + `Center` → `ConstrainedBox(maxWidth, maxHeight: cao cửa sổ − 48)` → `DecoratedBox(radius, shadow)` → `ClipRRect` → `Material(color: background)` → `InventorySubrouteScope(isDialog: true)` → child; override `didChangeNext` / `didPopNext` → `changedInternalState()`; chuyển cảnh 150 ms (fade đặt **trong** `overlayChildBuilder` như trên; `buildTransitions` khổ rộng trả `child` nguyên). **Khổ hẹp:** `ColoredBox(background)` + child đầy màn, `InventorySubrouteScope(isDialog: false)`, 300 ms `pageTransitionsTheme`. Esc (`Shortcuts` + `DismissIntent`) và chạm nền → `onDismiss ?? navigator.maybePop()`. `ScaffoldMessenger` riêng trong hộp (như Sales). Con luôn bọc `KeyedSubtree(key: _childKey)` (`GlobalKey` của route) ở **cả hai nhánh** ⇒ kéo cửa sổ qua 1024 chuyển con giữa portal và trang mà không mất `State` / cubit. Chép thân từ `sales_subroute_page.dart:1-202`, thay hàm khổ + thêm portal; ghi `// Chép từ SalesSubroutePage (T5) — gom về core/ sau.` | Bảng "Thay đổi so với Thiết kế chung"; khung T5 đã chạy |
| Q2 | **Route** (`stock_routes.dart`): `GoRoute(':productId', name 'warehouse.stock.detail')` đổi `builder` → `pageBuilder: (c, s) => InventorySubroutePage(key: s.pageKey, name: 'warehouse.stock.detail', maxWidth: 900, child: StockDetailPage(productId, initialName: s.extra is String ? s.extra as String : null, initialView: s.uri.queryParameters['view'] == 'suppliers' ? StockDetailView.suppliers : StockDetailView.detail))`. **Không** `parentNavigatorKey`. Route con `suppliers` giữ đường dẫn + tên, thêm `redirect`: khổ rộng → `'/warehouse/stock/<id>?view=suppliers'`; khổ hẹp → `null` (trang toàn màn `SupplierComparePage` như nay). Giữ mọi nơi gọi (`receipt_line_editor_page.dart:36`, `product_pcc_parts.dart:68`, F1 bảng) | Một mạch hai khổ; web không chồng hai hộp |
| Q3 | **Kéo cửa sổ khi đang ở `/suppliers` (hẹp → rộng):** route đã dựng không chạy lại redirect ⇒ `SupplierComparePage` khổ rộng (`warehouseUsesWebLayout`) tự `addPostFrameCallback(() => context.go('/warehouse/stock/<id>?view=suppliers'))` — ngăn xếp còn bảng + một hộp Chi tiết tồn ở chế độ So sánh, ← về bảng (dùng `go` thay `pushReplacement` vì luật `visible` F3 giữ hộp dưới được vẽ khi hộp khác chồng). **Mặc định Claude chọn** | Không để vỡ bố cục |
| Q4 | **`StockDetailPage`** giữ `StockDetailCubit` + `WidgetsBindingObserver` (`checkStale` khi app quay lại). Thêm `enum StockDetailView { detail, suppliers }` (`logic/stock/stock_detail_view.dart`), tham số `initialView`. Rẽ `InventorySubrouteScope.maybeOf(context)?.isDialog == true` → `StockDetailWide(view, onViewChanged)` (state `_view` ở trang); không → `StockDetailNarrow`. Bỏ nhánh `denied` riêng: lỗi quyền vẽ như lỗi tải (bỏ phân vai trò — F1). Bỏ `isOwner` ở mọi chỗ (Q20). `formatStockAsOfDot` chuyển từ `stock_provenance_sheet.dart` sang `logic/stock/stock_detail_view.dart` | Hai khổ một cubit |
| Q5 | **Hộp web — đầu `.t7sd-dialog__h`:** nền `surface`, vạch dưới 1 `borderDefault`, đệm `24/20/24/16` (`fromLTRB(24, 20, 24, 16)`), `Row(crossStart, spaceBetween, khe 12)`: trái `Column` — (chế độ So sánh: link "‹ Chi tiết tồn" `chevronLeft` 18 + chữ 13/20 w600 `textBrand`, lề trái −4, lề dưới 4, `Key('stock_detail_back_to_detail')`) tên 22/30 w700 `textPrimary` (So sánh: "So sánh nhà cung cấp"), phụ 14/20 **w400** `textSecondary` "<mã> · <đvt>[ · theo lô]" (So sánh: "<tên> · <mã> · giá theo <đvt>"); phải nút × (`IconButton` 40, `VIcons.close` 20, tooltip "Đóng", `Key('stock_detail_close')`) → `maybePop`. **Thân `.t7sd-dialog__b`:** `SingleChildScrollView` đệm `24/20`, `Column(stretch, spacing 16)`. **Chân `.t7sd-dialog__f`** (chỉ khi `ready`): nền `surface`, vạch trên 1, đệm `24/14`, `Row(khe 8)`: chế độ chi tiết "Lịch sử giá vốn" `VButton.tertiary` (ẩn khi `cost == null`) · `Spacer` · "So sánh nhà cung cấp" `secondary` · "Xem thẻ kho" `secondary`; chế độ So sánh: `Spacer` · "Đóng" `secondary` | `stock-detail-web.js:35-40, 60-64, 113-115`, `t7.css:649-650, 672-676, 683` |
| Q6 | **Web — 3 ô số `.t7sd-stats`:** `Row` ba ô tỉ lệ `flex 13 : 10 : 10` (1.3fr 1fr 1fr), khe 12, cao bằng nhau (`IntrinsicHeight`); mỗi ô đệm 16/14, nền `surface`, viền 1 bo 12, `Column(crossStart, khe 4)`: nhãn 13/20 w400 `textSecondary`; số mono 18/26 w700 (ô Khả dụng 24/32; khả dụng 0 → `danger`); ô 1 thêm viên chỉ báo chính `primaryIndicator(stockIndicators(...))` khi có tone (`.t7hw-pill`: đệm 2/8, bo 999, 12/18 w600, nền `dangerBg`/`warningBg`, chữ `danger`/`warning`); ô 2 thêm "<n đvt> hết hạn, không bán được" 12/16 w400 `danger` khi `expiredQuantity > 0`; ô 3 "Ngưỡng / mục tiêu": số "n / m" hoặc "—", link "Sửa ngưỡng" / "Đặt ngưỡng" 13/20 w600 `textBrand` (`Key('stock_detail_threshold')`) | `stock-detail-web.js:14-21`, `t7.css:548-550, 651-657` |
| Q7 | **Web — dải lô hết hạn `.t7sd-alert`** (khi `expiredQuantity > 0`): viền 1 `danger`, bo 12, nền `dangerBg`, đệm `14/10/12/10`, `Row(center, khe 10)`: `VIcons.error` 18 `danger` · chữ 14 `textPrimary` "**Có lô hết hạn.** <n đvt> không đủ điều kiện bán." (`Expanded`) · `VButton.secondary.small` "Điều chỉnh lô hết hạn" | `stock-detail-web.js:34`, `t7.css:658-661` |
| Q8 | **Web — tiêu đề khối `h3`:** "LÔ VÀ HẠN DÙNG" / "GIÁ VỐN" / "NGUỒN CẬP NHẬT" 12/18 w700 `textSecondary` **chữ hoa** (`toUpperCase()`), lề trên 4, khe tới khối −8 + 16 = 8 (`t7.css:676`). **Bảng lô** (`.t7sd-lots`, chỉ khi `isLotTracked`; không theo lô: câu "Sản phẩm không quản lý theo lô." 13/20 w400 `textSecondary`): thẻ nền `surface` viền 1 bo 12 cắt góc; đầu 40 nền `background`, vạch dưới, 12/18 w700 `textSecondary`, cột Lô · HSD · Tồn (phải) · Tình trạng · (nút, phải); dòng cao 48, vạch dưới (trừ dòng cuối), ô đệm ngang 12: "Lô <mã>" 14/20 w600; HSD mono 14 w400 (`danger` hết hạn / `warning` cận hạn); tồn mono 14 w400 "<n đvt>"; tình trạng: viên "Hết hạn" (danger) / "Cận hạn · còn <n> ngày" (warning) / "—" `textMuted`; nút `VButton.secondary.small` "Điều chỉnh" chỉ ở lô hết hạn. Thứ tự `webSortLots`: hết hạn trước, rồi cận hạn, rồi theo thứ tự máy chủ (HSD tăng) — sắp **ổn định**. Độ rộng cột đo từ ảnh `stock-detail__expired-1280` (Lô 174, HSD 186, Tồn 112, Tình trạng `Expanded`, nút 120) — **Mặc định Claude chọn**, lệch ≤ 12 px ghi Kết quả | `stock-detail-web.js:9-11, 22-25`, `t7.css:609-610, 662-665, 677-679` |
| Q9 | **Web — hai thẻ `.t7sd-2`:** `Row(khe 16)` hai `Expanded` (khi `cost == null` chỉ thẻ Nguồn, rộng đủ — `:has(> :only-child)`), mỗi thẻ đệm 16, nền `surface`, viền 1 bo 12, `Column(khe 12)`: tiêu đề h3 (Q8) + bảng khoá–giá trị `.t7sd-kv` (`Row(spaceBetween)`, dòng cách 8, 14/20: khoá w400 `textSecondary`, giá trị w600 `textPrimary` phải; số mono). Giá vốn: "Giá vốn chính thức" (`officialUnitCost == null` → "Chưa công bố" w500 `textMuted`, còn lại mono "<tiền>/<đvt>") · "Bình quân liên hoàn" (null → "—") · "Giá trị tồn (sổ)"; dưới: "Phương pháp: <Bình quân liên hoàn \| Bình quân cuối kỳ>[. Xuất kho đang dùng giá tạm (bình quân liên hoàn).]" 13/20 w400 `textSecondary` lề trên 10 (câu sau khi `officialUnitCost == null`). Nguồn: "Dữ liệu đến" mono `formatStockAsOfDot` · "<nhãn> gần nhất" mono "<dd/MM/yyyy> · <±n đvt>" (không biến động: "Biến động gần nhất" / "Chưa có biến động" không mono) — **không** bấm được trên web (prototype không có link). Tiền = `MoneyFormatter.formatMinor` ("185.000đ") | `stock-detail-web.js:26-33, 62`, `t7.css:666-670, 680-682, 687` |
| Q10 | **Web — ca khác:** dữ liệu cũ: dải `.t7sw-stale` của F1 (Q19a) chữ "**Dữ liệu có thể đã cũ.** Dữ liệu đến <HH:mm · dd/MM/yyyy>. Hãy làm mới trước khi sử dụng." + "Làm mới" → `refresh()`, đầu thân; đang tải (chưa có dữ liệu): đầu hộp tên `initialName ?? 'Chi tiết tồn kho'`, phụ để trống, thân: hàng 3 khung xương 96 bo 12 (tỉ lệ Q6) · khung 160 · hàng 2 khung 120 khe 16; không chân; lỗi: thân `.t7sd-center` đệm 40/16 `Column(center, khe 6)`: ô icon 36 bo 8 `dangerBg` / `danger` `VIcons.error` 20 · "Không thể tải chi tiết tồn kho" 16/24 w700 · `e.userMessage()` 14/20 w400 `textSecondary` (lề dưới 10) · `VButton.secondary` "Thử lại" | `stock-detail-web.js:41, 53-59`, `t7.css:684-686` |
| Q11 | **iPhone — trang `StockDetailNarrow`** ← `mobileDetail`: `Scaffold(background)` + `VAppBar(title: tên, subtitle: "<mã> · <đvt>[ · theo lô]", leading ← tooltip "Quay lại")` (← `pop`, không pop được → `go('/warehouse/stock')`); thân `ListView` đệm `16/0/16/32`. **Đầu `.t7sd-hero`** (lề ngang −16 = hết bề ngang): nền `surface`, vạch dưới, đệm `16/16/16/14`, `Column(khe 10)`: (a) hai cột bằng nhau khe 12: nhãn 12/16 w600 `textSecondary` cao tối thiểu 22 — "Khả dụng" + khe 6 + viên chỉ báo chính (`.t7-badge--sm`: đệm 2/8, 12/18 w600, nền/chữ theo tone, bo 999) khi có tone; số mono 30/36 w700 (0 → `danger`) + khe 4 + đvt 14 w500 **sans** `textSecondary` canh chân chữ; cột 2 "Tồn vật lý" số mono 20/26 w600 `textSecondary` đệm trên 10 + đvt như trên; (b) thước `StockMeterBar(view: stockMeterFor(available, threshold, target), uom)` (F1, Q16 — dùng `stockMeterFor` Q12); (c) khi `expiredQuantity > 0`: "Không đủ điều kiện bán: Hết hạn <n đvt>" 13/18 w600 `danger`; (d) chân: vạch trên 1, đệm trên 10, `Row(spaceBetween)`: "<kho> · Dữ liệu đến <HH:mm, dd/MM/yyyy>" 12/16 w400 `textSecondary` (`Flexible`, ellipsis) \| link "Sửa ngưỡng" / "Đặt ngưỡng" 13/20 w600 `textBrand` vùng chạm 44 (`Key('stock_detail_threshold')`) | `stock.js:211-236`, `t7.css:1634-1643` |
| Q12 | **Thước dùng chung:** thêm `StockMeterView stockMeterFor({required num available, num? threshold, num? target})` ở `logic/stock/stock_list_view.dart` (F1); `stockMeterView(StockOverviewItem i)` của F1 đổi thành `stockMeterFor(available: i.available, threshold: i.threshold, target: i.targetLevel)` — test F1 giữ nguyên phải xanh. Nếu F1 chưa làm khi F2 bắt đầu: **dừng**, F2 cần F1 | Advisor: kiểu F1 nhận `StockOverviewItem`, chi tiết có `StockDetail` |
| Q13 | **iPhone — dưới đầu trang** (thứ tự `stock.js:235`): (1) dữ liệu cũ: lề trên 16, `InventoryStale('Dữ liệu có thể đã cũ', 'Dữ liệu đến <dot>. Hãy làm mới trước khi sử dụng.', 'Làm mới')`; (2) có lô hết hạn: lề trên 16, `VBanner(danger, 'Có lô hết hạn', 'Lô <mã · mã> · <n đvt> không đủ điều kiện bán.')` + khe 8 + `VButton.secondary` "Điều chỉnh lô hết hạn" (canh trái); (3) theo lô: tiêu đề nhóm `.t7sd-sec` (lề `4/20/4/8`, `Row(spaceBetween)`: "Lô và hạn dùng" 13/18 w600 `textSecondary` \| "<n> lô" 13/18 w500) + nhóm `.t7sd-group` (viền 1 bo 12 nền `surface` cắt góc; vạch giữa dòng 1 `borderDefault` lùi trái 16): mỗi lô `InkWell` cao tối thiểu 48 đệm `16/10/8/10` khe 12: chữ (`Expanded`, khe 2) "Lô <mã>" 15/20 w600 · "HSD <HSD>" 13/18 w400 `textSecondary` · tình trạng 12/16 w600 `danger` "Hết hạn" / `warning` "Cận hạn · còn <n> ngày" | tồn mono 15 w700 | `chevronRight` 18 `VColors.neutral400` → sheet Lô (Q15); `Key('stock_lot_<lotId>')`; thứ tự `sortStockLots` (HSD tăng, mã); (4) Giá vốn (khi `cost != null`): tiêu đề "Giá vốn"; nhóm: 3 dòng khoá–giá trị (cao ≥ 48, đệm `16/10/16/10`, 14: khoá w400 `textSecondary`, giá trị w600 `textPrimary`, "Chưa công bố" `textMuted` w600; số mono) + dòng "Lịch sử giá vốn" 15/20 w600 `textBrand` + › (`Key('stock_detail_cost_versions')`); dưới nhóm "Phương pháp: <…>.[ Xuất kho đang dùng giá tạm (bình quân liên hoàn).]" 12/16 w400 `textSecondary` lề `4/8/4/0`; (5) nhóm liên kết lề trên 20: hai dòng ô icon 32 bo 8 `surfaceBrand` icon 18 `primary` (`coins`, `history`) + "So sánh nhà cung cấp" / "Giá gốc và ưu đãi theo từng nhà cung cấp"; "Nguồn và thời điểm cập nhật" / "Xem nguồn số liệu và lịch sử" + › | `stock.js:237-256`, `t7.css:1644-1665` |
| Q14 | **iPhone — ca khác:** tải: `VAppBar(title: initialName ?? 'Chi tiết tồn kho')`, thân `InventoryLoading(['card','row','row','row'])` đệm 16; lỗi: `InventoryEmpty('Không thể tải chi tiết tồn kho', e.userMessage(), 'Thử lại')` giữa màn (giữ) | `stock.js:196-198` |
| Q15 | **Sheet Lô iPhone `StockLotSheet`** ← `mobileLotSheet` (chỉ khổ hẹp; web không có sheet lô — bảng lô có sẵn HSD / số ngày / "Điều chỉnh"). `showModalBottomSheet` (nền `surface`, bo trên `VRadius.sheet`, tay nắm, `isScrollControlled`, `useSafeArea`). Đầu đệm `16/4/16/12`: "Lô <mã>" 20/26 w700 + "<tên SP> · HSD <HSD>" 13/18 w400 `textSecondary` (lề trên 2) \| nút × tròn 36 nền `VColors.neutral150` icon `close` 18 `textSecondary`, lề `−4` trên `−8` phải, tooltip "Đóng". Thẻ thời gian (lề ngang 16, đệm 14, viền 1 bo 12, `Column(khe 8)`): hàng trên `spaceBetween`: tiêu đề 20/26 w700 (`ok` `success` / `warning` / `danger`) "Còn <n> ngày" / "Đã hết hạn <n> ngày" \| `.t7-badge--sm` "Còn hạn" (success) / "Cận hạn" (warning) / "Hết hạn" (danger); thước cao 8 `Row(khe 2)` bo 4 mỗi đoạn: Còn hạn `flex 2` `#B8DFBD`, Cận hạn `flex 1` `#F0BC4E`, Hết hạn `flex 1` `#B53232` (chỉ khi đã hết hạn); vạch hôm nay rộng 3 bo 2 `textPrimary` nhô 4 trên/dưới ở `pos`%; trục 11/14 w400 `textSecondary` lưới `2:1:1` ("Còn hạn" · "Cận hạn <dd/MM>" · "Hết hạn <dd/MM>" — chữ cuối canh phải, khi đã hết hạn canh trái); câu "Hôm nay <dd/MM/yyyy> · <ghi chú>" 13/18 w400 `textSecondary`. Hai số (đệm 16, hai cột khe 12): nhãn 12/16 w600 `textSecondary`, số mono 20/28 w700 "Tồn vật lý" / "Đủ điều kiện bán" (0 → `danger`). Lô hết hạn: `VButton.secondary` đầy "Điều chỉnh lô hết hạn" đệm `16/0/16/8` → đóng sheet rồi gọi `onAdjustExpired`. **Lô không HSD:** không thẻ thời gian, chỉ hai số. Hàm thuần `LotTimelineView? lotTimelineView(StockLot lot, {required int? nearDays, required DateTime today})` (`logic/stock/stock_detail_view.dart`): `expiry` null → null; `end` = ngày cuối (tháng → ngày cuối tháng); `n = nearDays ?? 30`; `nearStart = end − n ngày`; `left = end − today` (ngày); `expired = lot.isExpired`; `tone = expired ? danger : lot.isNearExpiry ? warning : ok`; `pos = clamp(((today − nearStart) + 2n) / ((expired ? 4 : 3) · n), 0, 1)`; `headline`; `note` = "lượng của lô này không đủ điều kiện bán." / "vẫn đủ điều kiện bán theo chính sách hiện tại." / "đủ điều kiện bán."; `sellable = expired ? 0 : physical`. `today` = ngày (giờ máy) của `detail.asOf` | `stock.js:259-308`, `t7.css:1667-1692` |
| Q16 | **Sheet Nguồn iPhone `StockProvenanceSheet`** ← `provenanceSheet` (chỉ khổ hẹp; web là thẻ Q9). `showVAdaptiveSheet(title: 'Nguồn và thời điểm cập nhật')` giữ; thân đệm 16: "<tên> · <kho>" 13/20 w400 `textSecondary`, khe 12, `VKeyValueGroup` ("Dữ liệu đến" mono; "<nhãn> gần nhất" mono "<dd/MM/yyyy> · ±n đvt"); **dòng biến động bấm được khi `kind == 'RECEIPT'` và `intentType == 'GOODS_RECEIPT'`** (rà luồng 2026-12-06): thêm `chevronRight` 18 `VColors.neutral400` cuối dòng, `Semantics(button, label 'Mở phiếu nhận gần nhất')`, `Key('provenance_open_receipt')` → đóng sheet rồi `push('/warehouse/receipts/<intentId>')`; bỏ nút chữ "Mở phiếu nhận" cũ; khe 12; `VButton.secondary` đầy icon `history` "Xem thẻ kho và lịch sử" → đóng sheet rồi mở thẻ kho | `stock.js:317-328`, PLAN.md rà luồng |
| Q17 | **Lịch sử giá vốn — dữ liệu.** RPC `list_cost_versions` (sửa thẳng `20261118001_inventory_costing.sql:1194-1243`) thêm mỗi phần tử: `run_id` ← `cr.id`, `run_kind` ← `cr.kind`, `period_month` ← `to_char(cr.period_month, 'YYYY-MM-DD')`. `CostVersion` thêm `String? runId`, `CostRunKind? runKind`, `DateTime? periodMonth` (thiếu khoá → null). Hàm thuần `List<CostVersionRowView> costVersionRows(CostVersionList l)` (`logic/costing/costing_rules.dart`): theo thứ tự máy chủ (mới → cũ); mỗi dòng `price` = "<moneyWithSpace(round)>" ("342.000 đ"), `isCurrent` = dòng đầu, `runTitleWeb` = "Chốt kỳ MM/yyyy" / "Cập nhật giữa kỳ MM/yyyy", `runTitleMobile` = "Chốt kỳ MM/yyyy" / "Giữa kỳ MM/yyyy" (thiếu `runKind`/`periodMonth` → `runCode`), `date` = `formatDateDdMmYyyy(publishedAt)`, `code` = `runCode`; `delta` = `round(cur) − round(prev)` với `prev` = dòng kế (cũ hơn), dòng cuối → `null` ("Lần đầu công bố"); `deltaText` = `signedMoney(delta)`, `pctText` = "<+\|−><|delta|/prev·100 một chữ số, dấu phẩy>%" (prev = 0 → bỏ %) | Advisor; `stock-detail-web.js:87-96`, `costing.js:460-470` |
| Q18 | **Lịch sử giá vốn — web** `showCostVersionsDialog(context, {productId, name, code, uom, method}) → Future<String?>` (`presentation/costing/cost_versions_dialog.dart`): `showDialog` (navigator gốc, nền chắn α 0.48 chồng thêm lên hộp 900 như prototype), hộp 640, bo 16, bóng e4, nền `surface`, cao ≤ 85% (`.t7pa`); đầu đệm `24/18/16/12`: "Lịch sử giá vốn" 18/26 w700 + "<tên> · <mã> · giá vốn chính thức theo <đvt>" 13/20 w400 `textSecondary` (lề trên 2) \| × ; thân đệm `24/0/24/16` khe 12; chân vạch trên đệm `24/14` canh phải "Đóng" `secondary`. Bảng (`.t7sw-table.t7cv-table`): đầu 40 nền `background` 12/18 w700 "Ngày công bố" · "Lần tính" · "Giá vốn / <đvt>" (phải) · "Thay đổi" (phải) · (32); dòng cao 60, vạch dưới, dòng đang dùng nền `surfaceBrand`: ngày mono 14 w400; lần tính "Chốt kỳ 10/2026" 14/20 w600 + mã mono 12/18 w400 `textSecondary`; giá mono 14 w700 + badge sm "Đang dùng" success (dòng đầu) canh phải; thay đổi mono 14 w600 + "+1,0%" 12/16 w400 `textSecondary` canh phải, dòng cuối "Lần đầu công bố" 13 w400 `textSecondary`; › 20 `textSecondary`. Chạm dòng có `runId` → `Navigator.pop(runId)`; không `runId` → không bấm được, không ›. Dưới bảng ⓘ 16 + "Phương pháp <Bình quân liên hoàn>. Bấm một dòng để xem lần tính đã công bố." 13/20 w400 `textSecondary`. Rỗng / lỗi `.t7sw-none` (đệm 48/16, vạch trên, giữa): "Chưa có giá vốn chính thức" / "Sản phẩm đang dùng giá tạm theo <phương pháp viết thường> cho tới lần công bố đầu tiên." — "Không tải được lịch sử giá vốn" / "Kiểm tra kết nối rồi thử lại." + "Thử lại". Tải: bảng có đầu + 3 dòng khung xương (80 / 140 / 90 / 70 × 14 bo 4) | `stock-detail-web.js:74-101`, `t7.css:773-784, 1131-1146` |
| Q19 | **Lịch sử giá vốn — iPhone** `showCostVersionsSheet(context, {productId, name, uom, method}) → Future<String?>` (viết lại `cost_versions_sheet.dart`): `showModalBottomSheet` nền **`background`** (canvas), bo trên `VRadius.sheet`, tay nắm, cao ≤ 95%; đầu đệm `16/4/16/12` "Lịch sử giá vốn" 20/26 w700 + "<tên> · giá chính thức theo <đvt>" 13/18 w400 | nút × tròn 36 nền `VColors.neutral200`; thân đệm `16/0/16/8`; nhóm trắng viền 1 bo 12: mỗi dòng cao ≥ 56 đệm `16/10/8/10` khe 10: chữ (`Expanded`, khe 2) giá "<giá>/<đvt>" mono 15/20 w700 (+ khe 6 + badge sm "Đang dùng") · "<Chốt kỳ \| Giữa kỳ MM/yyyy> · <dd/MM/yyyy>" 13/18 w400 `textSecondary` | thay đổi (phải: mono 13/18 w600 + 12/16 w400 `textSecondary`; dòng cuối "Lần đầu công bố" 12/16) | › 18 `VColors.neutral400`; vạch giữa dòng lùi trái 16; câu ⓘ 14 "Phương pháp <…>. Bấm một lần để xem lần tính đã công bố." 12/16 w400 lề `4/10/4/4`. **Không** nút "Đóng". Rỗng: nhóm đệm 16 "Chưa có giá vốn chính thức" 15/20 w600 + câu 13/18 w400; tải: nhóm đệm 16 `InventoryLoading(['row','row','row'])`; lỗi: nhóm đệm 16 `InventoryEmpty(fill: false)` "Không tải được lịch sử giá vốn" / "Kiểm tra kết nối rồi thử lại." / "Thử lại" | `costing.js:452-474`, `t7.css:1695-1717` |
| Q20 | **Bỏ vai trò** (F1): bỏ mọi `detail.isOwner` (`stock_detail_body.dart:178, 304, 321`), `StockDetail.isOwner` giữ ở model (không dùng). `cost == null` (máy chủ che) → ẩn khối / thẻ Giá vốn + nút "Lịch sử giá vốn" (không có gì để hiện). **Bỏ lối "Nhận hàng" từ Chi tiết tồn** (`onReceive` → `/warehouse/receipts/new?product_id=`, rà luồng 2026-12-06 "bỏ ca Nhận hàng mở từ Chi tiết tồn"). Ghi chú "Chưa cấu hình ngưỡng tồn…" + "Đặt ngưỡng tồn" của bản cũ bỏ (prototype mới: thước gạch đứt + link "Đặt ngưỡng"). **Mặc định Claude chọn** | Rà luồng 2026-12-06 |
| Q21 | **Điều hướng từ Chi tiết tồn** (hai khổ, từ trang / hộp: `context.push` thẳng — Q1 cho phép; từ **sheet / hộp 640 trên navigator gốc: đóng trước rồi mới `push`** bằng router lấy trước khi đóng): Sửa / Đặt ngưỡng → `push<bool>('/warehouse/stock-policy/product/<id>')`, `true` → `refresh()`, còn lại `checkStale()` (F3: web hộp 560 chồng trên hộp Chi tiết tồn, iPhone trang; `extra: name`); Điều chỉnh lô hết hạn (dải / banner) → một lô `'/warehouse/stocktakes/new?lotId=<lotId>'`, nhiều lô `'?productId=<id>'` (giữ); "Điều chỉnh" ở dòng lô / sheet Lô → `'?lotId=<lotId>'`; Xem thẻ kho / "Xem thẻ kho và lịch sử" → `'/warehouse/reports/stock/<id>?back=stock'` (giữ); phiếu nhận (Q16) → `'/warehouse/receipts/<intentId>'`; lần tính (Q18/Q19) → `'/warehouse/costing/runs/<runId>'`; So sánh NCC: web đổi `_view` (không route), iPhone `push('/warehouse/stock/<id>/suppliers')`; trong So sánh: "Xem chương trình" → `'/warehouse/supplier-programs/<programId>'`, "Thêm ưu đãi" → `'/warehouse/supplier-programs/new?supplierId=…&productId=…'` rồi `load()` lại (giữ). Mã đường dẫn `Uri.encodeComponent` / `encodeQueryComponent` như nay | Một chỗ, có test |
| Q22 | **So sánh NCC — web trong hộp** (`SupplierCompareWide`, `presentation/supplier_rebate/supplier_compare_wide.dart`, dựng `SupplierCompareCubit` riêng khi `_view == suppliers`, giữ khi quay lại chi tiết thì đóng): thân hộp `Column(khe 16)`: thẻ `.t7cmp-card` (nền `surface`, viền 1 bo 12, cắt góc) chứa bảng: đầu 40 nền `background` không vạch trên, 12/18 w700 "Nhà cung cấp" · "Giá gốc gần nhất" (phải) · "Bình quân giá gốc" (phải) · "Đã nhập" (phải) · "Ưu đãi"; dòng cao ≥ 72, vạch dưới (trừ cuối), dòng "Mua lẻ / khác" (`isSystem`) nền `background`. Ô: tên 14/20 w600 (`Wrap` khe 6/8) + badge sm "Rẻ nhất" success khi `partnerId == cheapestId`; số (`.t7cmp-num` canh phải khe 2): trên mono 14 w600, dưới 12/16 w400 `textSecondary` — Giá gốc gần nhất "<số> đ" / ngày "dd/MM" mono; Bình quân "<số> đ" / "Thấp nhất" (rẻ nhất) · "—" (system) · "+0,8% so với rẻ nhất" (% mono); Đã nhập "<mua>[ + <tặng>] <đvt>" / "<n> lần nhập[ · có tặng]"; Ưu đãi (`Column(crossStart, khe 4)`): system "—" `textMuted`; có `program`: tên 13/20 w600 + badge sm trạng thái (`programStatusLabel/Tone`), nếu loại chiết khấu đạt mốc: thanh 120 × 6 bo 999 rãnh `VColors.neutral200` đầy `#E5A41F` theo `progress/target` + "<a> / <b> <đvt>" mono 12 `textSecondary` (khe 8); link "Xem chương trình" 13 w600 `textBrand`; `otherProgram`: "Đang có chương trình khác: <tên>" 12/18 w400 `textSecondary` + "Xem chương trình"; không: "Chưa có ưu đãi" + link icon `plus` 14 "Thêm ưu đãi". Cột: Nhà cung cấp `flex`, 3 cột số 136 / 136 / 112, Ưu đãi 282 (đo ảnh `supplier-compare__default-1280`) — **Mặc định Claude chọn**, lệch ≤ 12 px ghi Kết quả. Dưới thẻ: ⓘ 16 + "Rẻ nhất tính theo bình quân giá gốc các lần nhập. \"Mua lẻ / khác\" là hàng nhập không gắn nhà cung cấp." 13/20 w400. Tải: thẻ bảng đầu + 4 dòng khung xương (180 / 90 / 90 / 70 / 160); lỗi: `.t7sd-center` danger "Không tải được so sánh" / "Kiểm tra kết nối rồi thử lại." / "Thử lại"; rỗng: `.t7sd-center` ô icon `store` `surfaceBrand`/`primary` "Chưa nhập sản phẩm này từ nhà cung cấp nào" / "So sánh sẽ có sau phiếu nhận đầu tiên." (không nút). Hàm thuần (`logic/supplier_rebate/rebate_rules.dart`): `String? cheaperPctText(num avg, num minAvg)` → "+0,8%" (một chữ số, phẩy); `num? minRealAvg(List<SupplierCompareRow>)` (bỏ system, bỏ null) | `stock-detail-web.js:110-146`, `t7.css:1149-1172` |
| Q23 | **So sánh NCC — iPhone** (`SupplierComparePage` khổ hẹp, viết lại thân): `VAppBar(title 'So sánh nhà cung cấp', subtitle '<tên> · giá theo <đvt>' (đã tải), leading ← 'Quay lại')` — bỏ `VPageScaffold` fullWidth; thân `ListView` đệm `16/12/16/32` nền `background`: câu "Bình quân giá gốc / <đvt> · thanh ngắn hơn là rẻ hơn" 12/16 w400 `textSecondary` lề `4/0/4/8`; thẻ (khe 8) đệm `14/12`, viền 1 bo 12 nền `surface` (system: nền trong, viền **gạch đứt** `borderStrong` — `CustomPaint` hoặc `DottedBorder` tự vẽ), `Column(khe 6)`: tên 15/20 w600 + badge sm "Rẻ nhất"; thanh: `Row(khe 8)` vạch cao 10 bo 5 rộng `barWidthFraction` × (bề ngang còn lại) màu `primary` (rẻ nhất) / `VColors.neutral300` + số mono 15 w700 "<bq> đ"; meta 12/16 w400 `textSecondary` `spaceBetween`: "Gần nhất <số> đ · dd/MM" (số mono) \| "<n> lần nhập · <mua>[ + <tặng> tặng] <đvt>"; ô ưu đãi (không với system) lề trên 4 nền `background` bo 10: có chương trình đệm 10/12 `Column(khe 6)`: tên 13/18 w600 + badge trạng thái `spaceBetween`; thanh `Expanded` cao 6 bo 3 rãnh `VColors.neutral200` đầy `primary` + "<a> / <b> <đvt>" mono 12 + link "Xem" 12 w600 `textBrand`; khác / không: `Row(spaceBetween)` đệm `12/6/6/6` chữ 12/16 + link "Xem" / "+ Thêm ưu đãi"; câu ⓘ 14 cuối lề `4/12/4/0` 12/16. `double barWidthFraction(num avg, num min, num max)` = `max == min ? 1 : (8 + round((avg − min)/(max − min) · 92)) / 100` (`max` gồm system, `min` bỏ system). Tải: `InventoryLoading()` giữa; lỗi / rỗng giữ chữ cũ | `supplier.js:505-534`, `t7.css:1720-1744` |
| Q24 | **SQL `get_stock_detail`** (sửa thẳng `20261112001_inventory_stock_view.sql:72-287`): thêm khoá mức trên `near_expiry_days` ← `v_near_days` (đã tính ở nhánh theo lô; không theo lô → `null`). `StockDetail` thêm `int? nearExpiryDays` | Thước sheet Lô (Q15) |
| Q25 | **Dọn:** xoá `stock_detail_body.dart` (`StockHeroCard`, `StockDetailBody`, `sortStockLots` → chuyển sang `logic/stock/stock_detail_view.dart`), `stock_cost_block.dart`; viết lại `stock_lot_sheet.dart`, `stock_provenance_sheet.dart`, `cost_versions_sheet.dart`. Grep 2026-12-14 nơi dùng: chỉ `stock_detail_page.dart`, `stock_list_page.dart` (F1 đã bỏ panel — grep lại trước khi xoá), test `stock_detail_page_test.dart`, `cost_versions_sheet_test.dart`. Ảnh cũ `img/G5-*` của SCR-003 / P5 / lịch sử giá vốn: xoá (grep `G5-` trong `plans/T7/` chỉ các file ảnh màn này) | Không giữ code cũ |

## Ảnh

Nguồn: `tools/proto-final/` **chụp lại 2026-12-14** (`python3 tools/serve.py` + `node tools/capture.mjs stock-detail|stock-sheet|cost-versions|supplier-compare`), đã chép `img/T7-F2/` (35 ảnh). `stock-sheet` chỉ iPhone. Cột Flutter: golden Task 8.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| stock-detail__lots (Nobivac) | ![](img/T7-F2/proto-stock-detail__lots-390.png) | ![](img/T7-F2/flutter-stock-detail__lots-390.png) | ![](img/T7-F2/proto-stock-detail__lots-1280.png) | ![](img/T7-F2/flutter-stock-detail__lots-1280.png) |
| stock-detail__expired (Tylosin) | ![](img/T7-F2/proto-stock-detail__expired-390.png) | ![](img/T7-F2/flutter-stock-detail__expired-390.png) | ![](img/T7-F2/proto-stock-detail__expired-1280.png) | ![](img/T7-F2/flutter-stock-detail__expired-1280.png) |
| stock-detail__no-threshold (Oxy) | ![](img/T7-F2/proto-stock-detail__no-threshold-390.png) | ![](img/T7-F2/flutter-stock-detail__no-threshold-390.png) | ![](img/T7-F2/proto-stock-detail__no-threshold-1280.png) | ![](img/T7-F2/flutter-stock-detail__no-threshold-1280.png) |
| stock-detail__out (Enro) | ![](img/T7-F2/proto-stock-detail__out-390.png) | ![](img/T7-F2/flutter-stock-detail__out-390.png) | ![](img/T7-F2/proto-stock-detail__out-1280.png) | ![](img/T7-F2/flutter-stock-detail__out-1280.png) |
| stock-detail__normal (Royal Canin) | ![](img/T7-F2/proto-stock-detail__normal-390.png) | ![](img/T7-F2/flutter-stock-detail__normal-390.png) | ![](img/T7-F2/proto-stock-detail__normal-1280.png) | ![](img/T7-F2/flutter-stock-detail__normal-1280.png) |
| stock-detail__stale | ![](img/T7-F2/proto-stock-detail__stale-390.png) | ![](img/T7-F2/flutter-stock-detail__stale-390.png) | ![](img/T7-F2/proto-stock-detail__stale-1280.png) | ![](img/T7-F2/flutter-stock-detail__stale-1280.png) |
| stock-detail__loading | ![](img/T7-F2/proto-stock-detail__loading-390.png) | ![](img/T7-F2/flutter-stock-detail__loading-390.png) | ![](img/T7-F2/proto-stock-detail__loading-1280.png) | ![](img/T7-F2/flutter-stock-detail__loading-1280.png) |
| stock-detail__error | ![](img/T7-F2/proto-stock-detail__error-390.png) | ![](img/T7-F2/flutter-stock-detail__error-390.png) | ![](img/T7-F2/proto-stock-detail__error-1280.png) | ![](img/T7-F2/flutter-stock-detail__error-1280.png) |
| stock-sheet__lot-near | ![](img/T7-F2/proto-stock-sheet__lot-near-390.png) | ![](img/T7-F2/flutter-stock-sheet__lot-near-390.png) | — (web = stock-detail__lots) | — |
| stock-sheet__lot-expired | ![](img/T7-F2/proto-stock-sheet__lot-expired-390.png) | ![](img/T7-F2/flutter-stock-sheet__lot-expired-390.png) | — (= stock-detail__expired) | — |
| stock-sheet__provenance | ![](img/T7-F2/proto-stock-sheet__provenance-390.png) | ![](img/T7-F2/flutter-stock-sheet__provenance-390.png) | — (thẻ Nguồn trong hộp) | — |
| cost-versions__list (Royal Canin) | ![](img/T7-F2/proto-cost-versions__list-390.png) | ![](img/T7-F2/flutter-cost-versions__list-390.png) | ![](img/T7-F2/proto-cost-versions__list-1280.png) | ![](img/T7-F2/flutter-cost-versions__list-1280.png) |
| cost-versions__empty (Nobivac) | ![](img/T7-F2/proto-cost-versions__empty-390.png) | ![](img/T7-F2/flutter-cost-versions__empty-390.png) | ![](img/T7-F2/proto-cost-versions__empty-1280.png) | ![](img/T7-F2/flutter-cost-versions__empty-1280.png) |
| cost-versions__loading | ![](img/T7-F2/proto-cost-versions__loading-390.png) | ![](img/T7-F2/flutter-cost-versions__loading-390.png) | ![](img/T7-F2/proto-cost-versions__loading-1280.png) | ![](img/T7-F2/flutter-cost-versions__loading-1280.png) |
| cost-versions__error | ![](img/T7-F2/proto-cost-versions__error-390.png) | ![](img/T7-F2/flutter-cost-versions__error-390.png) | ![](img/T7-F2/proto-cost-versions__error-1280.png) | ![](img/T7-F2/flutter-cost-versions__error-1280.png) |
| supplier-compare__default (Nobivac) | ![](img/T7-F2/proto-supplier-compare__default-390.png) | ![](img/T7-F2/flutter-supplier-compare__default-390.png) | ![](img/T7-F2/proto-supplier-compare__default-1280.png) | ![](img/T7-F2/flutter-supplier-compare__default-1280.png) |
| supplier-compare__empty | ![](img/T7-F2/proto-supplier-compare__empty-390.png) | ![](img/T7-F2/flutter-supplier-compare__empty-390.png) | ![](img/T7-F2/proto-supplier-compare__empty-1280.png) | ![](img/T7-F2/flutter-supplier-compare__empty-1280.png) |
| supplier-compare__loading | ![](img/T7-F2/proto-supplier-compare__loading-390.png) | ![](img/T7-F2/flutter-supplier-compare__loading-390.png) | ![](img/T7-F2/proto-supplier-compare__loading-1280.png) | ![](img/T7-F2/flutter-supplier-compare__loading-1280.png) |
| supplier-compare__error | ![](img/T7-F2/proto-supplier-compare__error-390.png) | ![](img/T7-F2/flutter-supplier-compare__error-390.png) | ![](img/T7-F2/proto-supplier-compare__error-1280.png) | ![](img/T7-F2/flutter-supplier-compare__error-1280.png) |

Bề ngang khác (không có prototype): `flutter-stock-detail__expired-1024.png` (hộp 900 trong cửa sổ 1024, phủ thanh bên), `flutter-stock-detail__lots-1280x640.png` (cửa sổ thấp: hộp cao 592, thân cuộn, đầu + chân dính).

**Lệch có chủ đích (biết trước):** ảnh 1280 prototype vẽ trang Kho F1 dưới nền chắn — Flutter giống nếu F1 xong; thanh trạng thái iOS; hộp 640 web ca `list` của prototype đè lên hộp Royal Canin (ca `normal`) — Flutter chụp cùng cảnh.

## Bảng "Đang làm gì"

| Chỗ | Hiện tại | Sau F2 |
|---|---|---|
| `/warehouse/stock/:id` web | Trang riêng bó 1160, hai cột 5 \| 7 | Hộp 900 trên bảng Tồn kho, phủ thanh bên (Q1, Q5–Q10) |
| `/warehouse/stock/:id` iPhone | Thẻ hero + VListRow lô + StockCostBlock | Đầu trang thước tồn + nhóm iOS (Q11–Q14) |
| Sheet Lô | VKeyValueGroup + banner (hai khổ) | iPhone thước thời gian (Q15); web không có (bảng lô) |
| Sheet Nguồn | Hai dòng + "Mở phiếu nhận" (không hiện vì trang không truyền) | iPhone dòng phiếu nhận › (Q16); web thẻ trong hộp |
| Lịch sử giá vốn | Sheet VListRow + "Đóng" (chỉ chủ) | Web hộp 640 bảng thay đổi; iPhone sheet nhóm iOS; bấm dòng mở lần tính (Q17–Q19) |
| So sánh NCC | `VPageScaffold` fullWidth bảng 6 cột hai khổ | Web: cùng hộp đổi nội dung (Q22); iPhone: thẻ thanh so giá (Q23) |

## Review Focus

1. Từ hộp web bấm "Xem thẻ kho" / "Sửa ngưỡng" / "Điều chỉnh" / "Xem chương trình" → trang đích **hiện trên cùng, bấm được**, không lỗi khoá; ← về lại hộp (không về bảng) — Task 3 `box_push_shell_route_then_back`, Task 5 `web_links_open_targets`.
2. Kéo cửa sổ qua 1024 khi hộp đang mở / khi đang ở `/suppliers` iPhone → không lỗi, không mất cubit; hộp ↔ trang (Task 3 `resize_box_to_page_keeps_state`, Task 7 `narrow_compare_resized_to_wide_opens_box`).
3. Lô không HSD / HSD theo tháng / `near_expiry_days` null (sản phẩm không có chính sách riêng, máy chủ cũ) → sheet Lô không lỗi, dùng 30 ngày; không chia 0 khi `n = 0` (Task 2 `lot_timeline_no_expiry`, `lot_timeline_month_precision`, `lot_timeline_null_near_days_uses_30`, `lot_timeline_zero_days`).
4. Lịch sử giá vốn: một phiên bản (chỉ "Lần đầu công bố"), giá trước = 0, máy chủ chưa áp migration (không `run_id`) → dòng không bấm, chữ "Lần tính" dùng mã (Task 2 `version_rows_*`).
5. Máy chủ che số (`cost == null`, `financial_masked`) → không hiện khối Giá vốn / nút lịch sử, So sánh không "Rẻ nhất", số "—" (Task 5 `cost_null_hides_cost`, Task 7 `masked_compare_no_cheapest`).

---

### Task 0: Test giữ hành vi trên code cũ

**Files:** Test: `apps/erp/test/features/inventory/presentation/stock/stock_detail_page_test.dart`, `stock_flow_test.dart`, `stock_routes_test.dart`, `presentation/costing/cost_versions_sheet_test.dart`, `presentation/supplier_rebate/supplier_compare_page_test.dart`, `logic/costing/cost_versions_cubit_test.dart`, `logic/supplier_rebate/supplier_compare_cubit_test.dart`

- [x] **Step 1:** `cd apps/erp && flutter test test/features/inventory/presentation/stock test/features/inventory/presentation/costing/cost_versions_sheet_test.dart test/features/inventory/presentation/supplier_rebate/supplier_compare_page_test.dart test/features/inventory/logic/costing test/features/inventory/logic/supplier_rebate` — **92 đạt / 0 lỗi** (mốc).
- [x] **Step 2:** Ghi bảng test **xoá / viết lại**: `stock_detail_page_test.dart` (mọi test hai cột web, `isOwner`, denied riêng, "Đặt ngưỡng tồn"), `cost_versions_sheet_test.dart` (VListRow + "Đóng"), `supplier_compare_page_test.dart` (bảng 6 cột hai khổ). Hành vi giữ (viết lại theo widget mới): tải / lỗi + thử lại, dữ liệu cũ + làm mới, sửa ngưỡng → làm mới khi lưu, điều chỉnh lô hết hạn một / nhiều lô, mở thẻ kho, so sánh "Xem chương trình" / "Thêm ưu đãi" + tải lại, rẻ nhất.

### Task 1: SQL — `near_expiry_days`, phiên bản giá vốn (Q17, Q24)

**Files:**
- Modify: `supabase/migrations/20261112001_inventory_stock_view.sql` (`get_stock_detail`), `supabase/migrations/20261118001_inventory_costing.sql` (`list_cost_versions`)
- Modify: `supabase/tests/inventory_stock_view.sql`, `supabase/tests/inventory_costing.sql` (tên thật: `ls supabase/tests | grep -i cost`)
- Modify: `apps/erp/test/features/inventory/data/stock_view_sql_contract_test.dart`, `costing_sql_contract_test.dart`

- [x] **Step 1: Test hợp đồng (đỏ):** `detail_returns_near_expiry_days` — thân `get_stock_detail` chứa `'near_expiry_days', v_near_days`; `cost_versions_return_run_fields` — thân `list_cost_versions` chứa `'run_id'`, `'run_kind'`, `'period_month'`, `to_char(cr.period_month`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/data/stock_view_sql_contract_test.dart test/features/inventory/data/costing_sql_contract_test.dart` → FAIL (10 đạt / 2 lỗi).
- [x] **Step 3:** sửa SQL theo Q17 / Q24 (chỉ thêm khoá; dòng `-- Touches` giữ).
- [x] **Step 4: Test SQL chạy được:** `inventory_stock_view.sql` thêm: sản phẩm theo lô có chính sách riêng 60 ngày → `near_expiry_days = 60`; không theo lô → `near_expiry_days is null`. Test costing thêm: sau một lần chốt kỳ công bố → phần tử đầu `run_kind = 'PERIOD_CLOSE'`, `run_id` = id lần tính, `period_month` dạng `YYYY-MM-01`.
- [x] **Step 5:** chạy lại Step 2 → PASS (12 đạt / 0 lỗi). **Người dùng cần chạy** `tools/db_check.sh --no-reset inventory_stock_view inventory_costing` rồi `tools/db_check.sh`.

### Task 2: Model + hàm thuần (Q12, Q15, Q17, Q22, Q23)

**Files:**
- Modify: `apps/erp/lib/features/inventory/data/stock/stock_models.dart` (`StockDetail.nearExpiryDays`), `data/costing/costing_models.dart` (`CostVersion.runId/runKind/periodMonth`)
- Create: `apps/erp/lib/features/inventory/logic/stock/stock_detail_view.dart`
- Modify: `logic/stock/stock_list_view.dart` (F1 — `stockMeterFor`), `logic/costing/costing_rules.dart`, `logic/supplier_rebate/rebate_rules.dart`
- Test: `test/features/inventory/data/stock/stock_models_test.dart`, `test/features/inventory/data/costing/*` (file model có sẵn — grep `CostVersion.fromJson`), `test/features/inventory/logic/stock/stock_detail_view_test.dart` (mới), `logic/stock/stock_list_view_test.dart` (F1, chạy lại), `logic/costing/costing_rules_test.dart`, `logic/supplier_rebate/rebate_rules_test.dart`

**Interfaces — Produces:**
- `enum StockDetailView { detail, suppliers }`
- `String formatStockAsOfDot(DateTime)` (chuyển chỗ), `List<StockLot> sortStockLots(List<StockLot>)` (chuyển chỗ), `List<StockLot> webSortLots(List<StockLot>)`
- `StockMeterView stockMeterFor({required num available, num? threshold, num? target})`
- `enum LotTimelineTone { ok, warning, danger }`; `final class LotTimelineView { final String headline; final LotTimelineTone tone; final double pos; final bool expired; final String nearStartLabel; final String expiryLabel; final String todayLabel; final String note; final num sellable; }`; `LotTimelineView? lotTimelineView(StockLot lot, {required int? nearDays, required DateTime today})`
- `final class CostVersionRowView { final String? runId; final String date; final String runTitleWeb; final String runTitleMobile; final String code; final String price; final bool isCurrent; final String? deltaText; final String? pctText; }`; `List<CostVersionRowView> costVersionRows(CostVersionList l)`
- `num? minRealAvg(List<SupplierCompareRow> rows)`; `String cheaperPctText(num avg, num minAvg)`; `double barWidthFraction(num avg, num min, num max)`

- [x] **Step 1: Test (đỏ)** (mẫu `data.js`, hôm nay 01/12/2026): `detail_reads_near_expiry_days` … `bar_width`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/logic/stock test/features/inventory/logic/costing/costing_rules_test.dart test/features/inventory/logic/supplier_rebate/rebate_rules_test.dart test/features/inventory/data/stock test/features/inventory/data/costing/costing_models_test.dart` → FAIL.
- [x] **Step 3:** viết model + hàm theo Interfaces / Q; `stockMeterView` (F1) gọi `stockMeterFor`; tạo `stock_detail_view.dart` (import cũ sẽ bỏ khi viết lại các trang/sheet ở Task 4–6).
- [x] **Step 4:** chạy lại → PASS (59/59 đạt).

### Task 3: Hạ tầng hộp `InventorySubroutePage` + route (Q1–Q3)

**Files:**
- Create: `apps/erp/lib/features/inventory/presentation/patterns/inventory_subroute_page.dart`
- Modify: `presentation/stock/stock_routes.dart`
- Test: `apps/erp/test/features/inventory/presentation/patterns/inventory_subroute_page_test.dart` (mới), `presentation/stock/stock_routes_test.dart`

**Interfaces — Produces:** `InventorySubroutePage<T>({required LocalKey key, String? name, Object? arguments, required double maxWidth, required Widget child, double radius = 16, Color? background, List<BoxShadow>? shadow, double maxHeightInset = 48, VoidCallback? onDismiss})`; `InventorySubrouteScope.maybeOf(context)` → `isDialog`, `maxWidth`; `const kInventoryDialogShadow` (e4).

- [x] **Step 1: Test (đỏ)** — router thật thu gọn như F1 Task 4 (`ShellRoute(StoreShell)` + `stockRoutes()` + fake repo): `box_covers_side_nav_1280` … `push_from_receipt_editor_wide`; giữ test F1 `pcc_push_stock_detail_back_returns_caller`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/patterns/inventory_subroute_page_test.dart test/features/inventory/presentation/stock/stock_routes_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q1–Q3 (chép `sales_subroute_page.dart`, thay `ordersUseWebLayout` → `warehouseUsesWebLayout`, thêm portal).
- [x] **Step 4:** chạy lại → PASS (14/14 đạt); `cd apps/erp && dart run tool/check_feature_imports.dart` không thêm vi phạm (không import `features/sales`).

### Task 4: iPhone — trang Chi tiết tồn (Q4, Q11, Q13, Q14, Q20, Q21)

**Files:**
- Modify: `apps/erp/lib/features/inventory/presentation/stock/stock_detail_page.dart`
- Create: `presentation/stock/stock_detail_narrow.dart`
- Delete: `presentation/stock/stock_detail_body.dart`, `stock_cost_block.dart` (Q25, grep trước)
- Test: `apps/erp/test/features/inventory/presentation/stock/stock_detail_page_test.dart` (viết lại phần 390), `stock_flow_test.dart`

- [x] **Step 1: Test (đỏ)** 390 × 844, mẫu `data.js`: `narrow_nobivac_hero` … `no_receive_entry`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stock/stock_detail_page_test.dart test/features/inventory/presentation/stock/stock_flow_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q4, Q11, Q13, Q14, Q20, Q21 + bảng ánh xạ "iPhone Chi tiết tồn"; xoá `stock_detail_body.dart`, `stock_cost_block.dart` (Q25).
- [x] **Step 4:** chạy lại → PASS (18/18 đạt).

### Task 5: Web — hộp Chi tiết tồn (Q5–Q10, Q20, Q21)

**Files:**
- Create: `apps/erp/lib/features/inventory/presentation/stock/stock_detail_wide.dart`
- Modify: `stock_detail_page.dart`
- Test: `stock_detail_page_test.dart` (phần 1280)

- [x] **Step 1: Test (đỏ)** 1280 × 800 router thật (Task 3): `web_header` … `web_no_receive_entry`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stock/stock_detail_page_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q5–Q10 + bảng ánh xạ "Web hộp Chi tiết tồn".
- [x] **Step 4:** chạy lại → PASS (30/30 `stock_detail_page_test.dart` đạt; toàn bộ `stock` ngoài test đỏ Task 6 đều đạt).

### Task 6: Sheet Lô, sheet Nguồn, Lịch sử giá vốn hai khổ (Q15, Q16, Q18, Q19)

**Files:**
- Modify (viết lại): `presentation/stock/stock_lot_sheet.dart`, `presentation/stock/stock_provenance_sheet.dart`, `presentation/costing/cost_versions_sheet.dart`
- Create: `presentation/costing/cost_versions_dialog.dart`
- Test: `presentation/stock/stock_lot_sheet_test.dart` (mới), `stock_provenance_sheet_test.dart` (mới), `presentation/costing/cost_versions_sheet_test.dart` (viết lại), `cost_versions_dialog_test.dart` (mới)

**Interfaces — Produces:** `StockLotSheet.show({required BuildContext context, required StockLot lot, required String productName, required String uom, required int? nearDays, required DateTime today, VoidCallback? onAdjustExpired})`; `StockProvenanceSheet.show({context, detail, VoidCallback? onOpenReceipt, VoidCallback? onOpenStockCard})`; `Future<String?> showCostVersionsSheet(BuildContext, {required String productId, required String name, required String uom, required CostMethod method})`; `Future<String?> showCostVersionsDialog(BuildContext, {required String productId, required String name, required String code, required String uom, required CostMethod method})`.

- [x] **Step 1: Test (đỏ):** `lot_sheet_near` … `detail_opens_run_after_close`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stock/stock_lot_sheet_test.dart test/features/inventory/presentation/stock/stock_provenance_sheet_test.dart test/features/inventory/presentation/costing/cost_versions_sheet_test.dart test/features/inventory/presentation/costing/cost_versions_dialog_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q15, Q16, Q18, Q19 + bảng ánh xạ; nối vào Task 4 / 5 (`StockLotSheet.show`, `showCostVersionsDialog`, `showCostVersionsSheet` → `push` lần tính sau khi đóng).
- [x] **Step 4:** chạy lại → PASS (toàn bộ test Task 6 đạt; ghi nhận `costing_golden_test.dart` G5-6 ngoài phạm vi F2).

### Task 7: So sánh nhà cung cấp hai khổ (Q3, Q22, Q23)

**Files:**
- Create: `apps/erp/lib/features/inventory/presentation/supplier_rebate/supplier_compare_wide.dart`
- Modify (viết lại thân): `presentation/supplier_rebate/supplier_compare_page.dart`; `stock_detail_wide.dart` (chế độ So sánh)
- Test: `presentation/supplier_rebate/supplier_compare_page_test.dart` (viết lại), `supplier_compare_wide_test.dart` (mới)

- [x] **Step 1: Test (đỏ):** 1280 trong hộp: `web_compare_single_scrim` … `masked_compare_no_cheapest`. 390: `narrow_compare_cards` … `narrow_compare_error`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/supplier_rebate/supplier_compare_page_test.dart test/features/inventory/presentation/supplier_rebate/supplier_compare_wide_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q22 / Q23 + bảng ánh xạ "So sánh NCC".
- [x] **Step 4:** chạy lại → PASS (toàn bộ test Task 7 đạt; 2 file golden/flow cũ của G5 sẽ liệt kê ở Task 9).

### Task 8: Golden + đối chiếu ảnh

**Files:** Create: `apps/erp/test/features/inventory/presentation/golden/t7f2_golden_test.dart`; Modify: `apps/erp/test/features/inventory/support/t7f1_samples.dart` (thêm chi tiết 8 SP, lô, giá vốn, biến động, VERSIONS, COMPARE theo `data.js` / `costing.js` / `supplier.js`)

- [x] **Step 1:** golden theo khuôn `t7f1_golden_test.dart` (router thật có `StoreShell` + trang Kho F1 dưới hộp, giờ ghim 01/12/2026 09:41): 8 ca `stock-detail__*` × 390 / 1280, 3 ca `stock-sheet__*` 390, 4 ca `cost-versions__*` × 390 / 1280 (web: hộp 640 trên hộp Royal Canin; iPhone: sheet trên trang chi tiết; `empty` dùng Nobivac), 4 ca `supplier-compare__*` × 390 / 1280, + `stock-detail__expired-1024`, `stock-detail__lots-1280x640` → `docs/refactor/plans/T7/img/T7-F2/flutter-<ca>-<w>.png`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/golden/t7f2_golden_test.dart --update-goldens` rồi chạy lại không cờ → PASS.
- [x] **Step 3:** mở **từng cặp** proto / flutter (bảng Ảnh), ghi mỗi lệch (vị trí, px, lý do / đã sửa) vào "Đối chiếu ảnh"; sửa tới khi chỉ còn lệch có chủ đích.

### Task 9: Dọn + tài liệu

- [x] **Step 1:** grep không còn: `StockDetailBody`, `StockHeroCard`, `StockCostBlock`, `isOwner` trong `lib/features/inventory/presentation/{stock,costing/cost_versions*,supplier_rebate/supplier_compare*}`, `VPageScaffold` trong `supplier_compare_page.dart`, `inventoryIsWide` trong các file F2. Xoá ảnh `img/G5-*` của SCR-003 / P5 / lịch sử giá vốn (Q25).
- [x] **Step 2:** chạy `cd apps/erp && flutter test test/features/inventory` (ghi bảng đỏ do màn khác + lý do) + `dart analyze lib test` + `dart run tool/check_feature_imports.dart`.
- [x] **Step 3:** T7-F1 mục "Mặc định dùng chung" dòng **Màn con web**: thay "(route con `parentNavigatorKey: rootNavigatorKey`, phủ cả thanh bên)" bằng "(`InventorySubroutePage` — route trong StoreShell, hộp vẽ ở Overlay gốc bằng `OverlayPortal`, phủ cả thanh bên; xem T7-F2 'Thay đổi so với Thiết kế chung')". PLAN.md dòng Theme 7: đổi dấu F2; ghi Kết quả.

## Kiểm tay (người dùng)

1. `supabase db reset` local → web 1280: Kho → Tồn kho → bấm Tylosin: hộp phủ cả thanh bên; "Điều chỉnh" → trang tạo phiên kiểm kê, ← về hộp; "Lịch sử giá vốn" → hộp 640, bấm dòng → lần tính; "So sánh nhà cung cấp" → cùng hộp đổi nội dung, "‹ Chi tiết tồn" quay lại; Esc đóng.
2. iPhone: Thêm → Kho → Tồn kho → Nobivac: chạm lô DH2509 → sheet thước thời gian; "Nguồn và thời điểm cập nhật" → chạm dòng Nhận hàng → phiếu nhận; "So sánh nhà cung cấp" → thẻ thanh so giá.
3. Kéo cửa sổ qua lại 1024 khi hộp đang mở.

## Kết quả

- **Mốc Task 0:** 92 đạt / 0 lỗi.
- **Kết quả sau Task 1 → 9:**
  - SQL contract (`stock_view_sql_contract_test.dart`, `costing_sql_contract_test.dart`): 12/12 đạt. **Người dùng cần chạy:** `tools/db_check.sh --no-reset inventory_stock_view inventory_costing` rồi `tools/db_check.sh` (agent không chạy lệnh `supabase` / `db_check.sh`).
  - Task 2 (model + logic): 59/59 đạt.
  - Task 3 (`InventorySubroutePage` + routes): 14/14 đạt; `dart run tool/check_feature_imports.dart` không thêm vi phạm mới ở `features/inventory`.
  - Task 4 (iPhone Chi tiết tồn): 18/18 đạt (`stock_detail_page_test` narrow + `stock_flow_test`).
  - Task 5 (Web hộp Chi tiết tồn): 30/30 `stock_detail_page_test` đạt.
  - Task 6 (Sheet Lô / Nguồn, Lịch sử giá vốn 2 khổ): toàn bộ test F2 đạt.
  - Task 7 (So sánh NCC 2 khổ): `supplier_compare_page_test` 6/6 đạt + `supplier_compare_wide_test` 8/8 đạt + `supplier_rebate_flow_test --plain-name compare_flow` đạt.
  - Task 8 (Golden): `t7f2_golden_test.dart` 37/37 đạt (giờ ghim `01/12/2026 09:41`).
  - Task 9 (toàn `test/features/inventory`): **876 đạt / 13 lỗi** ở lượt chạy đầy đủ; sau khi sửa lỗi overflow ở `supplier_compare_page.dart` (`Flexible` quanh thanh giá) và thêm `scrollUntilVisible` trong `supplier_compare_page_test.dart` (`narrow_compare_cards`), kiểm lại 2 test F2 đó **7/7 đạt** (`SupplierComparePage narrow` 6/6 + golden `supplier-compare__default-390` + `compare_flow` 1/1). 11 test đỏ còn lại đều ngoài phạm vi T7-F2 (golden cũ của các màn khác):

| File / test đỏ (ngoài T7-F2) | Lý do |
|---|---|
| `costing_golden_test.dart`: `077_COMPLETED_390_and_1280` | Golden cũ G5-6 (chưa thuộc F2). |
| `stocktake_golden_test.dart`: `capture_SCR_042/043/044/045/047_*` (5 test) | Golden cũ G5-4 của kiểm kê (chưa thuộc F2). |
| `supplier_rebate_golden_test.dart`: `capture_P4_READY`, `capture_P4_RESULT`, `capture_P3_PROJECTED`, `capture_P3_RECORDED`, `capture_P5_READY` (5 test) | Golden cũ G5-5b; riêng `flutter-P5-READY-{390,1280}.png` đã xoá theo Q25. |

  - `cd apps/erp && dart analyze lib test`: exit 0, 0 lỗi, 0 cảnh báo (28 info; duy nhất 1 info ở code F2 là `OverlayPortal.targetsRootOverlay` deprecated tại `inventory_subroute_page.dart:182` — dùng có chủ đích theo Q1).
- **File tạo mới:** `inventory_subroute_page.dart`, `stock_detail_view.dart`, `stock_detail_narrow.dart`, `stock_detail_wide.dart`, `cost_versions_dialog.dart`, `supplier_compare_wide.dart` + các file test `costing_models_test.dart`, `stock_detail_view_test.dart`, `inventory_subroute_page_test.dart`, `stock_lot_sheet_test.dart`, `stock_provenance_sheet_test.dart`, `cost_versions_dialog_test.dart`, `supplier_compare_wide_test.dart`, `t7f2_golden_test.dart`.
- **File sửa:** `supabase/migrations/20261112001_inventory_stock_view.sql`, `supabase/migrations/20261118001_inventory_costing.sql`, `supabase/tests/inventory_stock_view.sql`, `supabase/tests/inventory_costing.sql`, `stock_models.dart`, `costing_models.dart`, `stock_list_view.dart`, `costing_rules.dart`, `rebate_rules.dart`, `stock_routes.dart`, `stock_detail_page.dart`, `stock_lot_sheet.dart`, `stock_provenance_sheet.dart`, `cost_versions_sheet.dart`, `supplier_compare_page.dart`, `inventory_router_harness.dart`, `t7f1_samples.dart`, `T7-F1-khung-kho-ton-kho.md`, `PLAN.md` và các file test tương ứng.
- **File xoá:** `stock_detail_body.dart`, `stock_cost_block.dart`, 6 ảnh cũ `img/G5-2/{flutter,proto}-SCR-003-READY-{390,1280}.png` và `img/G5-5b/flutter-P5-READY-{390,1280}.png`.
- **Lệch plan / ghi chú kỹ thuật:**
  - `go_router` 17.5.0 không cập nhật `routerDelegate.currentConfiguration.uri` khi `push()` kèm cross-path `redirect` trong widget test (`push_from_receipt_editor_wide`), nên test xác nhận widget `StockDetailPage` + nền chắn và pop về `/warehouse/receipts`.
  - API DS thực tế: `VTypography.monoFontFamily`, `VIcon(icon: VIcons.xxx, ...)`, `VIcons.add` (không có `plus`), `VButton(variant: VButtonVariant.secondary)`, `VColorScheme` (cho `context.vColors`), `InventoryEmpty` không có tham số `fill`.
  - Bọc `Flexible` / `Wrap` ở các `Row` chật (kể cả thanh giá `supplier_compare_page.dart`) để tránh tràn khi chạy test với font `Ahem`, giữ nguyên kích thước CSS thực tế.

### Đối chiếu ảnh prototype ↔ Flutter

| Cặp ảnh (ca · khổ) | Ghi chú đối chiếu |
|---|---|
| `stock-detail__expired-1280` | **Đã sửa (Task 8 + R2):** hai thẻ `GIÁ VỐN` / `NGUỒN CẬP NHẬT` cao bằng nhau (`IntrinsicHeight`); bật `debugDisableShadows = false` → bóng e4 mờ mềm dưới hộp 900, hết dải xám cạnh cứng. |
| `stock-detail__expired-1024` | **Đã sửa (R2):** bóng e4 mờ mềm, hộp 900 gọn đẹp trên nền 1024. |
| `stock-detail__lots-1280`, `stock-detail__lots-1280x640`, `stock-detail__stale-1280` | **Đã sửa (R2):** bóng e4 mờ mềm, layout & cuộn gọn khớp prototype. |
| `stock-detail__lots-390` | Khớp layout thước tồn, nhóm iOS và cỡ chữ. |
| `stock-sheet__lot-near-390` | Khớp màu thước (`#B8DFBD`, `#F0BC4E`), vạch hôm nay và chữ. |
| `stock-sheet__lot-expired-390` | Khớp màu thước (`#B53232`), nút điều chỉnh lô hết hạn và số 0 đỏ. |
| `cost-versions__list-390` | Khớp nền canvas, nhóm iOS, không có nút "Đóng". |
| `cost-versions__list-1280`, `cost-versions__empty-1280`, `cost-versions__loading-1280` | **Đã sửa (R1 + R2):** cột `112 / Expanded / 108 / 126 / 28` + padding ngang 8 đồng bộ cả `loading-1280`, `list-1280`, `empty-1280`; bóng e4 mờ mềm trên cả hộp 640 và hộp 900. |
| `supplier-compare__default-1280` | **Đã sửa (R2 + R3 + R4):** bóng e4 mờ mềm; ô Ưu đãi An Việt dùng `Row` nên badge `Đạt mốc` đứng bên phải cùng hàng với tên chương trình; cột "Bình quân giá gốc" dùng `Text.rich` (`+0,8%` / `+3,6%` mono, ` so với rẻ nhất` thường `caption` 12/16 `textSecondary`). Khớp prototype. |
| `supplier-compare__error-1280` | **Đã sửa (R2):** bóng e4 mờ mềm, trạng thái lỗi giữa hộp gọn khớp prototype. |
| `supplier-compare__default-390` | **Đã sửa:** đặt giá sát ngay sau thanh so giá (`.t7scm-bar`); bọc `Flexible` cho thanh để tránh tràn ở `Ahem`. **Lệch nhỏ còn lại (chủ đích):** dòng meta phải ở thẻ 3 (`1 lần nhập · 40 + 2 tặng hộp`) xuống dòng 1 chữ `hộp` do bề rộng font mono Flutter ở `12px` (giữ đúng token `t7.css:1731`). |
| Các ca còn lại trong `t7f2_golden_test.dart` (tổng 37 ảnh) | Chụp lại toàn bộ với `debugDisableShadows = false` & kiểm lại không cờ `--update-goldens` → **37/37 đạt**. |

## Review

### Lượt 1 (2026-12-14, Claude)

Đã kiểm: `flutter test test/features/inventory` → 877 đạt / 12 lỗi. Trong đó 11 lỗi là golden cũ có sẵn từ trước F1 (costing 1, stocktake 5, supplier_rebate 5; xem T7-F1 Review), lỗi còn lại do F2 (R1). `dart analyze lib test`: 0 lỗi, 0 cảnh báo. `check_feature_imports`: không có vi phạm mới. SQL đúng Q17 / Q24. `InventorySubroutePage` đúng Q1 (route trong StoreShell + `OverlayPortal.targetsRootOverlay`, `Visibility(maintainState)` + `ExcludeFocus`). Ảnh iPhone `stock-detail__lots-390` khớp prototype.

| # | Mức | Vấn đề | Sửa |
|---|---|---|---|
| R1 | Lỗi | Golden `cost-versions__loading-1280` đỏ **cả khi chạy riêng** (lệch 0,23%, 2328 px ở hàng tiêu đề bảng): Task 8 đã nới cột `112 / Expanded / 108 / 126 / 28` + padding 8 nhưng chỉ chụp lại `list-1280`, không chụp lại `loading-1280`. Báo cáo ghi "37/37 đạt" là sai. | Chụp lại cả file `t7f2_golden_test.dart`, chạy lại không cờ → 37/37 |
| R2 | Lệch | `t7f2_golden_test.dart` thiếu `debugDisableShadows = false`, nên bóng e4 của hộp 900 / hộp 640 vẽ thành **dải xám cạnh cứng** dưới hộp, ở mọi ca 1280 / 1024 (vd `stock-detail__expired-1280` y≈776–800, `cost-versions__*-1280` y≈595–618). Đối chiếu ảnh không ghi lỗi này. | Bọc phần chụp bằng `debugDisableShadows = false; try { … } finally { debugDisableShadows = true; }` như `test/features/pricing/presentation/t4f5_detail_golden_test.dart:395-412`, rồi chụp lại |
| R3 | Lệch | Web So sánh NCC, ô Ưu đãi (`supplier_compare_wide.dart` ~437): tên chương trình + badge dùng `Wrap`, nên "Đạt mốc" rớt xuống dòng dưới "Chiết khấu đạt mốc · An Việt 2026". Prototype `.t7cmp-offt` (`t7.css:1165`) là flex một hàng, tên co và tự xuống dòng, badge đứng bên phải. | `Row(crossAxisAlignment: center)` gồm `Flexible(Text tên)` + `SizedBox(width: 8)` + badge |
| R4 | Nhỏ | Cột "Bình quân giá gốc" web: cả câu "+0,8% so với rẻ nhất" là mono (`avgSubMono = true`). Prototype (`stock-detail-web.js:139`) chỉ phần trăm là `.t7-mono`, " so với rẻ nhất" là chữ thường. | `Text.rich`: phần trăm mono + phần chữ dùng `VTypography.caption` (12 / 16, `textSecondary`) |
| R5 | Nhỏ | Task 8 Step 1, 2, 3 chưa tick. | Tick sau khi xong R1–R4 |

**Đã sửa R1–R5 (Antigravity):** bật `debugDisableShadows = false` qua `testGolden` trong `t7f2_golden_test.dart` (R2); sửa `_OfferCell` sang `Row` để badge `Đạt mốc` cùng hàng với tên chương trình (R3); tách `Text.rich` cột "Bình quân giá gốc" để chỉ phần `%` là mono (R4); chụp lại toàn bộ golden F2 và chạy lại không cờ → **37/37 đạt** (R1); tick Task 8 Step 1–3 (R5). Kiểm: `supplier_rebate` → **27 đạt / 5 lỗi** (5 lỗi đều là golden cũ G5-5b `supplier_rebate_golden_test.dart`, ngoài F2; riêng `supplier_compare_wide_test.dart` + `supplier_compare_page_test.dart` **14/14 đạt**); `dart analyze lib/features/inventory test/features/inventory` → **0 lỗi, 0 cảnh báo** (1 `info` có chủ đích tại `inventory_subroute_page.dart:182`).

Sau khi sửa R1–R4: chạy lại `t7f2_golden_test.dart` (37/37), `supplier_compare_wide_test.dart`, mở lại từng cặp ảnh 1280 / 1024 và ghi lại mục "Đối chiếu ảnh".

### Lượt 2 (2026-12-14, Claude)

Đã kiểm lại sau khi Antigravity sửa R1–R5: `t7f2_golden_test.dart` cùng `supplier_compare_wide_test.dart` và `supplier_compare_page_test.dart` → 51/51 đạt. `dart analyze lib/features/inventory test/features/inventory`: chỉ còn 1 info (`targetsRootOverlay` deprecated, dùng có chủ đích theo Q1). Đã mở lại ảnh `supplier-compare__default-1280` và `cost-versions__list-1280`: bóng e4 mờ đúng, badge "Đạt mốc" cùng hàng với tên chương trình, chỉ phần trăm là mono. R1–R5 đóng.

Chưa có: kết quả `tools/db_check.sh --no-reset inventory_stock_view inventory_costing` rồi `tools/db_check.sh` (người dùng chạy và dán vào đây). Review ✅ phần Flutter; SQL chỉ mới được kiểm bằng test hợp đồng.

## Ánh xạ phần tử → Flutter

### Hộp giữ route (`stock-detail-web.js:38-41`, `t7.css:672-676, 683-687`)

| Phần tử | Flutter | Số đo |
|---|---|---|
| `.sh-scrim--dialog` | `InventorySubroutePage` khổ rộng: `OverlayPortal.targetsRootOverlay` → `ColoredBox(neutral900 α .48)` + `GestureDetector` | phủ cả cửa sổ |
| `.t7sd-dialog` | `ConstrainedBox(maxWidth 900, maxHeight cao − 48)` → bóng e4 → `ClipRRect(16)` → `Material(background)` | `:672-673` |
| `.t7sd-dialog__h` | `Container(surface, border bottom 1)` đệm 24/20/24/16, `Row(crossStart, spaceBetween, 12)` | `:674` |
| `.t7sd-title h2` / `small` | 22/30 w700 / 14/20 w400 `textSecondary` | `:649-650` |
| `.t7-icon-btn` × | `IconButton(VIcons.close)` 40, tooltip "Đóng" | — |
| `.t7cmp-back` | `InkWell` `Row(chevronLeft 18, "Chi tiết tồn" 13/20 w600 textBrand)`, lề −4 trái, 4 dưới | `:1149-1150` |
| `.t7sd-dialog__b` | `Expanded(SingleChildScrollView(padding 24/20, Column(stretch, spacing 16)))` | `:675` |
| `.t7sd-dialog__b h3` | `Text(upper)` 12/18 w700 `textSecondary`, lề trên 4, dưới −8 (khe thực 8) | `:676` |
| `.t7sd-dialog__f` | `Container(surface, border top 1)` đệm 24/14 `Row(spacing 8)` | `:683` |
| `.t7sd-center` | `Column(center, spacing 6)` đệm 40/16; `b` 16/24 w700; `p` 14/20 w400 `textSecondary` lề dưới 10 | `:684-686` |
| `.t7hw-ic` / `--danger` | 36 × 36 bo 8, icon 20; `surfaceBrand`/`primary` hoặc `dangerBg`/`danger` | `:546, 572` |

### Web hộp Chi tiết tồn (`stock-detail-web.js:9-35, 50-64`, `t7.css:648-687`)

| Phần tử | Flutter | Số đo |
|---|---|---|
| `.t7sd-stats` | `IntrinsicHeight(Row(flex 13/10/10, spacing 12))` | `:651` |
| `.t7sd-stat` | `Container(surface, border 1, r12)` đệm 16/14, `Column(crossStart, spacing 4)` | `:652` |
| `.t7sd-stat span` / `b` / `--main b` / `small` | 13/20 w400 `textSecondary` / mono 18/26 w700 / 24/32 / 12/16 w400 `danger` | `:653-657` |
| `.t7hw-pill--danger/warning` | `Container(r999)` đệm 2/8, 12/18 w600 | `:548-550` |
| `.t7hw-link` | `InkWell` chữ 13/20 w600 `textBrand` | `:544` |
| `.t7sd-alert` | `Container(dangerBg, border 1 danger, r12)` đệm 14/10/12/10 `Row(spacing 10)` | `:658-661` |
| `.t7sd-lots` | thẻ `surface` viền 1 r12 cắt góc; đầu 40 (Q8); dòng 48 | `:662-665, 677-679` |
| `.t7sd-2` / `section` | `Row(spacing 16)` hai `Expanded`; thẻ đệm 16 `Column(spacing 12)` | `:680-682, 687` |
| `.t7sd-kv` | `Row(spaceBetween)` hàng cách 8, 14/20; `dt` w400 `textSecondary`; `dd` w600 phải; `.t7sd-muted` w500 `textMuted` | `:666-669` |
| `.t7sd-note` | 13/20 w400 `textSecondary`, lề trên 10 | `:670` |
| `.t7sw-stale` | dải F1 Q19a | `:633-636` |
| nút chân | `VButton.tertiary` / `secondary` (medium 44) | `ds.js button` |

### iPhone Chi tiết tồn (`stock.js:211-256`, `t7.css:1633-1665`)

| Phần tử | Flutter | Số đo |
|---|---|---|
| `appBar(p.name, {subtitle, leading: back('Quay lại')})` | `VAppBar(title, subtitle, leading IconButton(arrowLeft, 'Quay lại'))` | `t7.css:39-45` |
| `.t7sd-scroll` | `ListView(padding 16/0/16/32)` | `:1633` |
| `.t7sd-hero` | `Container(surface, border bottom)` lề ngang −16 (đặt ngoài đệm ngang của list), đệm 16/16/16/14, `Column(spacing 10)` | `:1634` |
| `.t7sd-nums` / `span` / `b` / `.is-zero` / `.t7sd-phys` / `small` | 2 cột khe 12 / 12/16 w600 min 22 khe 6 / mono 30/36 w700 / `danger` / mono 20/26 w600 `textSecondary` đệm trên 10 / sans 14 w500 `textSecondary` | `:1635-1641` |
| `stockMeter(p)` | `StockMeterBar(view: stockMeterFor(...), uom)` (F1) | `stock.js:84-99` |
| `.t7sd-bad` | 13/18 w600 `danger` | `:1642` |
| `.t7sd-herofoot` | vạch trên, đệm trên 10, `Row(spaceBetween, 8)`, 12/16 w400 `textSecondary`; `.t7-linkbtn` 13/20 w600 `textBrand` min 44 | `:1643`, `:477` |
| `.t7sd-block` | lề trên 16 | `:1644` |
| `.t7sd-sec` / `span` | `Padding(4/20/4/8)` `Row(spaceBetween)` 13/18 w600 / w500 `textSecondary` | `:1645-1646` |
| `.t7sd-group` / `--gap` | `Container(surface, border 1, r12)` cắt góc / lề trên 20 | `:1647-1648` |
| `.t7sd-row` / `.t7sd-kv` | min 48, đệm 16/10/8/10 (kv: phải 16), `Row(spacing 12)`; vạch giữa lùi 16 | `:1649-1654` |
| `.t7sd-txt b` / `span` / `.t7sd-link` / `em` | 15/20 w600 / 13/18 w400 `textSecondary` / `textBrand` / 12/16 w600 `warning`/`danger` | `:1655-1661` |
| `.t7sd-val` | mono 15 w700 | `:1662` |
| `.t7sd-chev` | `chevronRight` 18 `VColors.neutral400` (`icon-muted`) | `:1663` |
| `.t7sd-ico` | 32 × 32 r8 `surfaceBrand`, icon 18 `primary` | `:1664` |
| `.t7sd-note` | 12/16 w400 `textSecondary`, lề 4/8/4/0 | `:1665` |
| `banner('error', …)` | `VBanner(tone: danger, title, description)` | `t7.css:141-150` |
| `invStale` | `InventoryStale` | `ds.js:480` |

### Sheet Lô iPhone (`stock.js:288-308`, `t7.css:1667-1692`)

| Phần tử | Flutter | Số đo |
|---|---|---|
| `.t7-sheet` + `.sh-sheet__handle` | `showModalBottomSheet(isScrollControlled, useSafeArea, backgroundColor surface, shape top VRadius.sheet, showDragHandle)` | `t7.css:184` |
| `.t7lt-head` / `h2` / `p` | `Padding(16/4/16/12)` `Row(spaceBetween, 12)` / 20/26 w700 / 13/18 w400 `textSecondary` lề trên 2 | `:1668-1670` |
| `.t7lt-x` | 36 tròn `neutral150` icon `close` 18 `textSecondary`, `Transform.translate(8, −4)` | `:1671` |
| `.t7lt-time` | lề ngang 16, đệm 14, viền 1 r12, `Column(spacing 8)` | `:1672` |
| `.t7lt-top b` | 20/26 w700 màu tone | `:1673-1677` |
| `.t7lt-track` + `i` + `em` | cao 8 `Row(spacing 2)` đoạn r4 `Expanded(flex 2/1/1)`; vạch 3 × 16 r2 `textPrimary` `Positioned(left: pos·w − 1.5, top −4)` trong `Stack(clipBehavior: none)` | `:1678-1683` |
| `.t7lt-axis` | `Row` `Expanded(flex 2/1/1)` 11/14 w400 `textSecondary` một dòng | `:1684-1686` |
| `.t7lt-time p` | 13/18 w400 `textSecondary` lề trên 2 | `:1687` |
| `.t7lt-kv` / `span` / `b` | đệm 16, 2 cột khe 12 / 12/16 w600 / mono 20/28 w700 (`danger` khi 0) | `:1688-1691` |
| `.t7lt-actions` | `Padding(16/0/16/8)` `VButton(fullWidth)` | `:1692` |

### Lịch sử giá vốn (`stock-detail-web.js:74-101`, `costing.js:452-474`, `t7.css:773-784, 1131-1146, 1695-1717`)

| Phần tử | Flutter | Số đo |
|---|---|---|
| `.t7pa.t7pa--640` | `Dialog(insetPadding 16, backgroundColor surface, shape r16)` + `ConstrainedBox(maxWidth 640, maxHeight 85%)` + bóng e4 | `:773-774` |
| `.t7pa-h` / `h2` / `p` | đệm 24/18/16/12 / 18/26 w700 / 13/20 w400 lề trên 2 | `:775-777` |
| `.t7pa-b` | `Flexible(SingleChildScrollView(padding 24/0/24/16, Column(spacing 12)))` | `:778` |
| `.t7pa-f.t7pa-f--end` | vạch trên, đệm 24/14, `Row(end)` | `:783, 737` |
| `.t7cv-table td` / `tr.is-current` | dòng 60 / nền `surfaceBrand` | `:1131, 1133` |
| `.t7cv-run b` / `small` | 14/20 w600 / mono 12/18 w400 `textSecondary` | `:1134-1136` |
| `.t7cv-price` | `Column(crossEnd, spacing 4)` mono 14 w700 + badge sm | `:1137-1139` |
| `.t7cv-delta` / `.t7cv-first` | `Column(crossEnd, spacing 2)` mono 14 w600 + 12/16 w400 / 13 w400 `textSecondary` | `:1140-1143` |
| `.t7cv-chev` | `chevronRight` 20 `textSecondary`, cột 32 | `:1132, 1144` |
| `.t7cv-note` | `Row(spacing 6)` ⓘ 16 + 13/20 w400 `textSecondary` | `:1145-1146` |
| `.t7cv-m.t7-sheet` | `showModalBottomSheet(backgroundColor background)` | `:1695` |
| `.t7cv-mhead` / `.t7cv-x` | như sheet Lô, nút nền `neutral200` | `:1696-1699` |
| `.t7cv-mbody` / `.t7cv-mgroup` | đệm 16/0/16/8 / nhóm trắng viền 1 r12 | `:1700-1701` |
| `.t7cv-mgroup li` | min 56, đệm 16/10/8/10, `Row(spacing 10)`, vạch giữa lùi 16 | `:1706-1707` |
| `.t7cv-mtxt b` / `span` | mono 15/20 w700 + badge (khe 6) / 13/18 w400 | `:1708-1710` |
| `.t7cv-mdelta b` / `small` / `.t7cv-mfirst` | mono 13/18 w600 / 12/16 w400 / 12/16 w400 | `:1711-1714` |
| `.t7cv-mnote` | `Row(crossStart, spacing 6)` ⓘ 14 + 12/16 w400, lề 4/10/4/4 | `:1716-1717` |
| `.t7cv-mpad` / `.t7cv-mempty` | đệm 16 / `Column(spacing 4)` 15/20 w600 + 13/18 w400 | `:1702-1705` |

### So sánh NCC (`stock-detail-web.js:110-146`, `supplier.js:474-534`, `t7.css:1149-1172, 1720-1744`)

| Phần tử | Flutter | Số đo |
|---|---|---|
| `.t7cmp-card` | `Container(surface, border 1, r12)` cắt góc | `:1151` |
| `.t7cmp-table th` / `td` / `tr.is-muted` | đầu 40 không vạch trên / dòng ≥ 72 / nền `background` | `:1152-1155` |
| `.t7cmp-name` / `b` | `Wrap(spacing 8, runSpacing 6)` / 14/20 w600 | `:1156-1157` |
| `.t7cmp-num` / `b` / `small` | `Column(crossEnd, spacing 2)` / mono 14 w600 / 12/16 w400 `textSecondary` | `:1158-1160` |
| `.t7cmp-off` / `small` / `.t7hw-link` | `Column(crossStart, spacing 4)` / 12/18 w400 / 13 w600 `textBrand` icon 14 | `:1161-1164` |
| `.t7cmp-offt` / `b` | `Row(spacing 8)` / 13/20 w600 | `:1165-1166` |
| `.t7cmp-prog` / `i` / `b` / `small` | `Row(spacing 8)` / 120 × 6 r999 `surface-subtle` / `warning-400` / mono 12 `textSecondary` | `:1167-1170` |
| `.t7cmp-note` | `Row(spacing 6)` ⓘ 16 + 13/20 w400 | `:1171-1172` |
| `.t7scm` | `ListView(padding 16/12/16/32)` | `:1720` |
| `.t7scm-cap` | 12/16 w400 `textSecondary` lề 4/0/4/8 | `:1721` |
| `.t7scm-card` / `.is-sys` | đệm 14/12 viền 1 r12 `surface`, `Column(spacing 6)` / nền trong, viền gạch đứt `borderStrong` | `:1723-1724` |
| `.t7scm-top b` | 15/20 w600 | `:1725-1726` |
| `.t7scm-bar i` / `.is-best` / `b` | cao 10 r5 `neutral-300` / `primary` / mono 15 w700 | `:1727-1730` |
| `.t7scm-meta` | `Row(spaceBetween, 8)` 12/16 w400 `textSecondary` | `:1731` |
| `.t7scm-off` / `--line` | lề trên 4, đệm 10/12, r10 nền `background`, `Column(spacing 6)` / `Row(spaceBetween)` đệm 12/6/6/6 | `:1732-1734` |
| `.t7scm-off .t7-linkbtn` | 12 w600 `textBrand`, icon `plus` | `:1736` |
| `.t7scm-offt b` | 13/18 w600 | `:1737-1738` |
| `.t7scm-prog i` / `b` / `small` | `Expanded` cao 6 r3 `neutral-200` / `primary` / mono 12 | `:1739-1742` |
| `.t7scm-note` | `Row(crossStart, spacing 6)` ⓘ 14 + 12/16 w400 lề 4/12/4/0 | `:1743-1744` |

### Token CSS → Flutter

Như bảng Token của T7-F1, thêm (tra `specs/prototype/shared/tokens.css` 2026-12-14):

| CSS | Giá trị | Flutter |
|---|---|---|
| `--c45-v2-elevation-e4` | `0 24px 56px rgba(14,17,22,.20)` | `kInventoryDialogShadow` literal (`:146`) |
| `--c45-v2-surface-subtle` | `#E5E8EB` | `VColors.neutral200` (`:92`) |
| `--c45-v2-neutral-300` | `#D0D5DA` | `VColors.neutral300` (`:17`) |
| `--c45-v2-icon-muted` | `#9AA3AD` | `VColors.neutral400` (`:79`) |
| `--c45-v2-icon-secondary` | `#6B7480` | `textMuted` (`:81`) |
| `--c45-v2-primary-200` | `#B8DFBD` | literal (≠ `VColors.primary200`) (`:27`) |
| `--c45-v2-warning-300` / `-400` | `#F0BC4E` / `#E5A41F` | literal (`:41-42`) |
| `--c45-v2-danger-500` | `#B53232` | literal (`:7`) |
| `--c45-v2-neutral-900` α .48 | `#0E1116` | `VColors.neutral900.withValues(alpha: .48)` |
| `--c45-v2-text-success` / `surface-success` | — | `success` / `successBg` |

## Code prototype (chép nguyên văn)

Nguồn: `specs/themes/theme-07/03.design/prototype/html/` (bản 2026-12-14). Token tra ở `specs/prototype/shared/tokens.css`.

### Web — hộp Chi tiết tồn, hộp Lịch sử giá vốn 640, So sánh NCC trong hộp — `app/stock-detail-web.js:1-146`
```js
// SCR-003 Chi tiết tồn — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (phương án 1 "Hộp 900 trên bảng Tồn kho", kiểu chi tiết đơn T5).
// Mở từ dòng bảng ở tab Tồn kho của trang Kho web (stock-web.js). iPhone giữ stock.js.
import { button, esc, icon, skeleton } from './ds.js';
import { IND, asOfDot, byId, indicatorsOf, money, primaryIndicator, qty } from './data.js';
import { webStockListPage } from './stock-web.js';
import { VERSIONS, groupPlain, methodCopy, signedMoney } from './costing.js';
import { COMPARE, STATUS, SUPPLIERS, formatProgramQuantity, prog } from './supplier.js';

const lotTone = (l) => (l.expired ? 'danger' : l.near ? 'warning' : '');
const lotPill = (l) => (l.expired ? '<em class="t7hw-pill t7hw-pill--danger">Hết hạn</em>' : l.near ? `<em class="t7hw-pill t7hw-pill--warning">Cận hạn · còn ${l.days} ngày</em>` : '<span class="t7sw-muted">—</span>');
const sortLots = (p) => p.lots.slice().sort((a, b) => (a.expired ? -1 : 0) - (b.expired ? -1 : 0) || (a.near ? -1 : 0) - (b.near ? -1 : 0));

/** "Sửa ngưỡng" / "Đặt ngưỡng" mở tab Chính sách tồn với hộp sửa ngưỡng của sản phẩm (policy-web.js webThresholdSingle) — web chỉ sửa ngưỡng ở đó. */
function stats(p, { staff = false } = {}) {
  const k = primaryIndicator(indicatorsOf(p));
  return `<div class="t7sd-stats">
    <div class="t7sd-stat t7sd-stat--main"><span>Khả dụng</span><b class="t7-mono${p.available === 0 ? ' is-danger' : ''}">${esc(qty(p.available, p.uom))}</b>${k && IND[k].tone ? `<em class="t7hw-pill t7hw-pill--${IND[k].tone}">${esc(IND[k].label)}</em>` : ''}</div>
    <div class="t7sd-stat"><span>Tồn vật lý</span><b class="t7-mono">${esc(qty(p.physical, p.uom))}</b>${p.expiredQty ? `<small>${esc(qty(p.expiredQty, p.uom))} hết hạn, không bán được</small>` : ''}</div>
    ${`<div class="t7sd-stat"><span>Ngưỡng / mục tiêu</span><b class="t7-mono">${p.threshold == null ? '—' : `${p.threshold} / ${p.target}`}</b>${staff ? '' : `<a class="t7hw-link">${p.threshold == null ? 'Đặt ngưỡng' : 'Sửa ngưỡng'}</a>`}</div>`}
  </div>`;
}
function lotsTable(p) {
  if (!p.lotTracked) return '<p class="t7sd-note">Sản phẩm không quản lý theo lô.</p>';
  return `<table class="t7sw-table t7sd-lots"><thead><tr><th>Lô</th><th>HSD</th><th class="is-num">Tồn</th><th>Tình trạng</th><th></th></tr></thead><tbody>${sortLots(p).map((l) => `<tr><td><b>Lô ${esc(l.code)}</b></td><td><span class="t7-mono t7sd-hsd t7sd-hsd--${lotTone(l)}">${esc(l.expiry)}</span></td><td class="is-num"><span class="t7-mono">${esc(qty(l.physical, p.uom))}</span></td><td>${lotPill(l)}</td><td class="is-num">${l.expired ? button('Điều chỉnh', { variant: 'secondary', size: 'small' }) : ''}</td></tr>`).join('')}</tbody></table>`;
}
function cost(p) {
  const c = p.cost;
  const unit = (n) => `${money(n)}/${p.uom}`;
  return `<dl class="t7sd-kv"><dt>Giá vốn chính thức</dt><dd${c.provisional ? ' class="t7sd-muted"' : ' class="t7-mono"'}>${c.provisional || c.official == null ? 'Chưa công bố' : esc(unit(c.official))}</dd>
    <dt>Bình quân liên hoàn</dt><dd class="t7-mono">${esc(unit(c.moving))}</dd><dt>Giá trị tồn (sổ)</dt><dd class="t7-mono">${esc(money(c.ledger))}</dd></dl>
    <p class="t7sd-note">Phương pháp: ${c.method === 'PERIODIC' ? 'Bình quân cuối kỳ' : 'Bình quân liên hoàn'}${c.provisional ? '. Xuất kho đang dùng giá tạm (bình quân liên hoàn).' : ''}</p>`;
}
const source = (p) => `<dl class="t7sd-kv"><dt>Dữ liệu đến</dt><dd class="t7-mono">${esc(asOfDot())}</dd><dt>${esc(p.movement.label)} gần nhất</dt><dd class="t7-mono">${esc(p.movement.date)} · ${p.movement.delta > 0 ? '+' : ''}${esc(qty(p.movement.delta, p.uom))}</dd></dl>`;
const expiredBanner = (p) => (p.expiredQty ? `<div class="t7sd-alert">${icon('error')}<span><b>Có lô hết hạn.</b> ${esc(qty(p.expiredQty, p.uom))} không đủ điều kiện bán.</span>${button('Điều chỉnh lô hết hạn', { variant: 'secondary', size: 'small' })}</div>` : '');
const titleBlock = (p) => `<div class="t7sd-title"><h2>${esc(p.name)}</h2><small>${esc(p.code)} · ${esc(p.uom)}${p.lotTracked ? ' · theo lô' : ''}</small></div>`;

// ---------------------------------------------------------------- hộp 900 trên bảng Tồn kho (chốt PA1)
const shellDialog = (label, head, body, foot = '') => `<div class="sh-scrim sh-scrim--dialog"><section class="t7sd-dialog" role="dialog" aria-modal="true" aria-label="${esc(label)}">
    <header class="t7sd-dialog__h">${head}<button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t7sd-dialog__b">${body}</div>${foot ? `<footer class="t7sd-dialog__f">${foot}</footer>` : ''}</section></div>`;
const center = (ic, tone, title, desc, action) => `<div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(title)}</b><p>${esc(desc)}</p>${action}</div>`;

const PRODUCT = { lots: 'nob', expired: 'tylo', 'no-threshold': 'oxy', out: 'enro', normal: 'rc', staff: 'tylo', stale: 'nob', loading: 'nob', error: 'nob', denied: 'nob' };

/**
 * SCR-003 web: hộp 900 trên bảng Tồn kho (tab Tồn kho của trang Kho). Trả { page, overlay }.
 * state: lots | expired | no-threshold | out | normal | staff | stale | loading | error | denied
 * Không có sheet lô / nguồn trên web: HSD, số ngày còn lại, nút điều chỉnh nằm ngay trong bảng lô; nguồn cập nhật là thẻ trong hộp.
 */
export function webStockDetail(state, { product = null } = {}) {
  const p = byId(product || PRODUCT[state] || 'nob');
  const page = webStockListPage('loaded', { staff: state === 'staff' });
  if (state === 'error') return { page, overlay: shellDialog(p.name, titleBlock(p), center('error', 'danger', 'Không thể tải chi tiết tồn kho', 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', button('Thử lại', { variant: 'secondary' }))) };
  if (state === 'loading') {
    const sk = (h, w = '100%') => skeleton(h, { radius: 12, w });
    return { page, overlay: shellDialog(p.name, titleBlock(p), `<div class="t7sd-stats">${sk(96)}${sk(96)}${sk(96)}</div>${sk(160)}<div class="t7sd-2">${sk(120)}${sk(120)}</div>`) };
  }
  const staff = state === 'staff';
  const stale = state === 'stale' ? `<div class="t7sw-stale">${icon('alert')}<span><b>Dữ liệu có thể đã cũ.</b> Dữ liệu đến ${esc(asOfDot())}. Hãy làm mới trước khi sử dụng.</span>${button('Làm mới', { variant: 'secondary', size: 'small' })}</div>` : '';
  const body = `${stale}${stats(p, { staff })}${expiredBanner(p)}
      <h3>Lô và hạn dùng</h3>${lotsTable(p)}
      <div class="t7sd-2">${staff ? '' : `<section><h3>Giá vốn</h3>${cost(p)}</section>`}<section><h3>Nguồn cập nhật</h3>${source(p)}</section></div>`;
  const foot = `${staff ? '' : button('Lịch sử giá vốn', { variant: 'tertiary' })}<span class="t7-grow"></span>${button('So sánh nhà cung cấp', { variant: 'secondary' })}${button('Xem thẻ kho', { variant: 'secondary' })}`;
  return { page, overlay: shellDialog(p.name, titleBlock(p), body, foot) };
}


/**
 * Hộp "Lịch sử giá vốn" web (chốt Impeccable Live 2026-12-02, PA1 "Bảng so sánh"): mở từ chân hộp Chi tiết tồn, hộp 640 đè lên.
 * Đầu: tên SP · mã · "giá vốn chính thức theo <đvt>". Bảng Ngày công bố · Lần tính (Chốt kỳ / Cập nhật giữa kỳ + kỳ, mã nhỏ) · Giá vốn / đvt
 * (dòng đang dùng nền xanh nhạt + nhãn "Đang dùng") · Thay đổi so với lần trước (+đ và %; lần cũ nhất "Lần đầu công bố") · ›; bấm dòng mở
 * lần tính đã công bố (🆕 — Flutter chỉ liệt kê). Câu ⓘ phương pháp. Chân "Đóng" canh phải. state: list | empty | loading | error.
 */
export function webCostVersionsDialog(state, product) {
  const p = product;
  const head = `<header class="t7pa-h"><div><h2>Lịch sử giá vốn</h2><p>${esc(p.name)} · ${esc(p.code)} · giá vốn chính thức theo ${esc(p.uom)}</p></div><button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>`;
  const cols = `<thead><tr><th>Ngày công bố</th><th>Lần tính</th><th class="is-num">Giá vốn / ${esc(p.uom)}</th><th class="is-num">Thay đổi</th><th></th></tr></thead>`;
  let body;
  if (state === 'loading') {
    const sk = `<tr><td>${skeleton(14, { radius: 4, w: '80px' })}</td><td>${skeleton(14, { radius: 4, w: '140px' })}</td><td class="is-num">${skeleton(14, { radius: 4, w: '90px' })}</td><td class="is-num">${skeleton(14, { radius: 4, w: '70px' })}</td><td></td></tr>`;
    body = `<table class="t7sw-table t7cv-table">${cols}<tbody>${sk.repeat(3)}</tbody></table>`;
  } else if (state === 'error') {
    body = `<div class="t7sw-none"><b>Không tải được lịch sử giá vốn</b><span>Kiểm tra kết nối rồi thử lại.</span>${button('Thử lại', { variant: 'secondary' })}</div>`;
  } else if (state === 'empty') {
    body = `<div class="t7sw-none"><b>Chưa có giá vốn chính thức</b><span>Sản phẩm đang dùng giá tạm theo ${esc(methodCopy(p.cost.method)[0].toLowerCase())} cho tới lần công bố đầu tiên.</span></div>`;
  } else {
    const num = (s) => Number(s.replace(/\D/g, ''));
    const rows = VERSIONS.map(([c, , d, code], i) => {
      const [, yymm, k] = code.match(/GV-(\d{4})-([CG])/);
      const run = `${k === 'C' ? 'Chốt kỳ' : 'Cập nhật giữa kỳ'} ${yymm.slice(2)}/20${yymm.slice(0, 2)}`;
      const prev = VERSIONS[i + 1];
      const diff = prev ? num(c) - num(prev[0]) : null;
      const change = diff == null ? '<span class="t7cv-first">Lần đầu công bố</span>'
        : `<span class="t7cv-delta"><b class="t7-mono">${signedMoney(diff)}</b><small>${diff >= 0 ? '+' : '−'}${(Math.abs(diff) / num(prev[0]) * 100).toFixed(1).replace('.', ',')}%</small></span>`;
      return `<tr${i === 0 ? ' class="is-current"' : ''}><td><span class="t7-mono">${d}</span></td><td><span class="t7cv-run"><b>${run}</b><small class="t7-mono">${code}</small></span></td><td class="is-num"><span class="t7cv-price"><b class="t7-mono">${c}</b>${i === 0 ? '<span class="t7-badge t7-badge--sm t7-badge--success">Đang dùng</span>' : ''}</span></td><td class="is-num">${change}</td><td><span class="t7cv-chev">${icon('chevronRight')}</span></td></tr>`;
    }).join('');
    body = `<table class="t7sw-table t7sw-table--click t7cv-table">${cols}<tbody>${rows}</tbody></table>
      <p class="t7cv-note">${icon('info')}Phương pháp ${esc(methodCopy(p.cost.method)[0])}. Bấm một dòng để xem lần tính đã công bố.</p>`;
  }
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t7pa t7pa--640" role="dialog" aria-modal="true" aria-label="Lịch sử giá vốn">${head}<div class="t7pa-b">${body}</div><footer class="t7pa-f t7pa-f--end">${button('Đóng', { variant: 'secondary' })}</footer></section></div>`;
}

/**
 * P5 So sánh nhà cung cấp — web (chốt Impeccable Live 2026-12-02, PA1 "Ngay trong hộp Chi tiết tồn"): bấm "So sánh nhà cung cấp" ở chân hộp 900
 * → cùng hộp đổi nội dung (không trang riêng, không hộp chồng). Đầu: "‹ Chi tiết tồn" + "So sánh nhà cung cấp" + "tên · mã · giá theo đvt" + ×.
 * Thẻ bảng Nhà cung cấp (+ "Rẻ nhất") · Giá gốc gần nhất (+ ngày) · Bình quân giá gốc (+ "+x% so với rẻ nhất" / "Thấp nhất") · Đã nhập
 * (mua + tặng, số lần) · Ưu đãi (chương trình + nhãn + tiến độ | "Đang có chương trình khác" + Xem chương trình | "Chưa có ưu đãi" + Thêm ưu đãi
 * → Tạo chương trình chọn sẵn NCC + SP); dòng "Mua lẻ / khác" nền xám. Câu ⓘ cách tính rẻ nhất. Chân "Đóng". state: default | empty | loading | error.
 */
export function webSupplierCompare(state) {
  const p = byId('nob');
  const page = webStockListPage('loaded');
  const head = `<div class="t7sd-title"><a class="t7cmp-back">${icon('chevronLeft')}Chi tiết tồn</a><h2>So sánh nhà cung cấp</h2><small>${esc(p.name)} · ${esc(p.code)} · giá theo ${esc(p.uom)}</small></div>`;
  const foot = `<span class="t7-grow"></span>${button('Đóng', { variant: 'secondary' })}`;
  const box = (body) => ({ page, overlay: shellDialog('So sánh nhà cung cấp', head, body, foot) });
  const cols = `<thead><tr><th>Nhà cung cấp</th><th class="is-num">Giá gốc gần nhất</th><th class="is-num">Bình quân giá gốc</th><th class="is-num">Đã nhập</th><th>Ưu đãi</th></tr></thead>`;
  if (state === 'loading') {
    const sk = `<tr><td>${skeleton(14, { radius: 4, w: '180px' })}</td>${[90, 90, 70].map((w) => `<td class="is-num">${skeleton(14, { radius: 4, w: `${w}px` })}</td>`).join('')}<td>${skeleton(14, { radius: 4, w: '160px' })}</td></tr>`;
    return box(`<div class="t7cmp-card"><table class="t7sw-table t7cmp-table">${cols}<tbody>${sk.repeat(4)}</tbody></table></div>`);
  }
  if (state === 'error') return box(center('error', 'danger', 'Không tải được so sánh', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' })));
  if (state === 'empty') return box(center('store', '', 'Chưa nhập sản phẩm này từ nhà cung cấp nào', 'So sánh sẽ có sau phiếu nhận đầu tiên.', ''));
  const min = Math.min(...COMPARE.filter((r) => !r.system).map((r) => r.avg));
  const pct = (x) => `+${((x - min) / min * 100).toFixed(1).replace('.', ',')}%`;
  const num = (b, s) => `<span class="t7cmp-num"><b class="t7-mono">${b}</b><small>${s}</small></span>`;
  const offer = (r) => {
    if (r.system) return '<span class="t7sw-muted">—</span>';
    if (r.program) {
      const x = prog(r.program);
      const bar = x.kind === 'REBATE' ? `<span class="t7cmp-prog"><i><b style="width:${Math.round(Math.min(1, x.progress / x.target) * 100)}%"></b></i><small class="t7-mono">${formatProgramQuantity(x.progress)} / ${formatProgramQuantity(x.target)} ${esc(x.uom)}</small></span>` : '';
      return `<span class="t7cmp-off"><span class="t7cmp-offt"><b>${esc(x.name)}</b><span class="t7-badge t7-badge--sm t7-badge--${STATUS[x.status][1]}">${STATUS[x.status][0]}</span></span>${bar}<a class="t7hw-link">Xem chương trình</a></span>`; // rà luồng 2026-12-06: lối sang chương trình (đạt mốc → Ghi nhận chiết khấu)
    }
    if (r.other) return `<span class="t7cmp-off"><small>Đang có chương trình khác: ${esc(prog(r.other).name)}</small><a class="t7hw-link">Xem chương trình</a></span>`;
    return `<span class="t7cmp-off"><small>Chưa có ưu đãi</small><a class="t7hw-link">${icon('plus')} Thêm ưu đãi</a></span>`;
  };
  const rows = COMPARE.map((r) => {
    const best = !r.system && r.avg === min;
    return `<tr${r.system ? ' class="is-muted"' : ''}><td><span class="t7cmp-name"><b>${esc(r.name || SUPPLIERS[r.id])}</b>${best ? '<span class="t7-badge t7-badge--sm t7-badge--success">Rẻ nhất</span>' : ''}</span></td>
      <td class="is-num">${num(`${groupPlain(r.last)} đ`, `<span class="t7-mono">${r.on}</span>`)}</td>
      <td class="is-num">${num(`${groupPlain(r.avg)} đ`, r.system ? '—' : best ? 'Thấp nhất' : `<span class="t7-mono">${pct(r.avg)}</span> so với rẻ nhất`)}</td>
      <td class="is-num">${num(`${formatProgramQuantity(r.paid)}${r.free ? ` + ${formatProgramQuantity(r.free)}` : ''} ${esc(p.uom)}`, `${r.n} lần nhập${r.free ? ' · có tặng' : ''}`)}</td>
      <td>${offer(r)}</td></tr>`;
  }).join('');
  return box(`<div class="t7cmp-card"><table class="t7sw-table t7cmp-table">${cols}<tbody>${rows}</tbody></table></div>
    <p class="t7cmp-note">${icon('info')}Rẻ nhất tính theo bình quân giá gốc các lần nhập. "Mua lẻ / khác" là hàng nhập không gắn nhà cung cấp.</p>`);
}
```

### iPhone — trang Chi tiết tồn, sheet Lô, sheet Nguồn — `app/stock.js:137-329`
```js
// ---------------------------------------------------------------- chi tiết
/** StockHeroCard */
function heroCard(p, { staff }) {
  const inds = indicatorsOf(p);
  const issue = inds.includes('out') ? 'out' : inds.includes('low') ? 'low' : null;
  const hasNote = (p.expiredQty || 0) > 0;
  const hasPolicy = p.threshold != null;
  const badgeHtml = issue ? dotBadge(IND[issue].label, { tone: IND[issue].tone, hollow: IND[issue].tone === 'danger' }) : '';
  const policy = hasPolicy ? `<div class="t7-hero__foot${hasNote ? '' : ' t7-hero__foot--line'}"><span>Ngưỡng ${p.threshold} · Mục tiêu ${esc(qty(p.target ?? p.threshold, p.uom))}</span>${staff ? '' : '<button type="button" class="t7-linkbtn">Sửa ngưỡng</button>'}</div>` : '';
  return `<div class="t7-hero">
    <span class="t7-hero__label">Khả dụng</span>
    <div class="t7-hero__main"><b class="t7-mono">${esc(qty(p.available, p.uom))}</b>${badgeHtml}</div>
    <div class="t7-hero__row"><div><small>Tồn vật lý</small><b class="t7-mono">${esc(qty(p.physical, p.uom))}</b></div><div></div><div></div></div>
    ${hasNote ? `<p class="t7-hero__note">Không đủ điều kiện bán: Hết hạn ${esc(qty(p.expiredQty, p.uom))}</p>` : ''}
    ${policy}
  </div>`;
}

/** StockCostBlock (chỉ chủ cửa hàng: detail.cost != null). */
function costBlock(p, { showVersions = true } = {}) {
  const c = p.cost;
  const unit = (n) => `${money(n)}/${p.uom}`;
  const official = c.provisional || c.official == null ? 'Chưa công bố' : unit(c.official);
  return `<div class="t7-cost">
    <span class="t7-ctxlabel">Giá vốn</span>
    ${kvRow('Giá vốn chính thức', official, { mono: !c.provisional && c.official != null })}
    ${kvRow('Bình quân liên hoàn', c.moving == null ? '—' : unit(c.moving), { mono: c.moving != null })}
    ${kvRow('Giá trị tồn (sổ)', money(c.ledger), { mono: true })}
    ${showVersions ? `<div class="t7-cost__btn">${button('Lịch sử giá vốn', { variant: 'tertiary' })}</div>` : ''}
    <div class="t7-cost__foot"><span>Phương pháp: ${c.method === 'PERIODIC' ? 'Bình quân cuối kỳ' : 'Bình quân liên hoàn'}</span>${c.provisional ? '<span>Xuất kho đang dùng giá tạm (bình quân liên hoàn).</span>' : ''}</div>
  </div>`;
}

const lotBadge = (l) => (l.expired ? dotBadge('Hết hạn', { tone: 'danger', hollow: true }) : l.near ? dotBadge('Cận hạn', { tone: 'warning' }) : '');

/**
 * StockDetailBody. single: một cột (cột phải web của danh sách); không single + web: hai cột 5 | 7 khe 24.
 * page: trang chi tiết riêng (có "Điều chỉnh lô hết hạn" và "So sánh nhà cung cấp"); panel (cột phải danh sách) không có.
 */
export function detailBody(p, { wide, single = false, staff = false, page = false }) {
  const sortedLots = p.lots.slice().sort((a, b) => key(a.expiry) - key(b.expiry) || a.code.localeCompare(b.code));
  const expiredLots = sortedLots.filter((l) => l.expired);
  const expiredQty = expiredLots.reduce((s, l) => s + l.physical, 0);
  const summary = `<div class="t7-stackcol">${heroCard(p, { staff })}
    ${expiredLots.length ? `<i class="t7-gap" style="height:12px"></i>${banner('error', 'Có lô hết hạn', `Lô ${expiredLots.map((l) => l.code).join(' · ')} · ${qty(expiredQty, p.uom)} không đủ điều kiện bán.`)}${page ? `<i class="t7-gap" style="height:8px"></i><div class="t7-start">${button('Điều chỉnh lô hết hạn', { variant: 'secondary' })}</div>` : ''}` : ''}
    ${p.threshold == null ? `<i class="t7-gap" style="height:8px"></i><p class="t7-ctx">Chưa cấu hình ngưỡng tồn; chưa thể xác định trạng thái tồn thấp/bình thường.</p>${staff ? '' : `<i class="t7-gap" style="height:8px"></i><div class="t7-start">${button('Đặt ngưỡng tồn', { variant: 'secondary' })}</div>`}` : ''}
    ${staff ? '' : `<i class="t7-gap" style="height:12px"></i>${costBlock(p)}`}
  </div>`;

  const lotRow = (l) => listRow({ title: `Lô ${l.code}`, subtitle: `HSD ${l.expiry} · Tồn ${qty(l.physical, p.uom)}`, trailing: lotBadge(l), asCard: true });
  const lots = p.lotTracked ? `<section class="t7-section"><div class="t7-section__head"><h2 class="t7-section__title">Lô và hạn dùng</h2><span class="t7-ctx">${sortedLots.length} lô</span></div>
      ${wide ? table([{ label: 'Lô' }, { label: 'HSD' }, { label: 'Tồn', numeric: true }, { label: 'Tình trạng' }], sortedLots.map((l) => [
        `<b class="t7-cellb">Lô ${esc(l.code)}</b>`, `<span class="t7-mono t7-w400">${esc(l.expiry)}</span>`, `<span class="t7-mono t7-num t7-w400">${esc(qty(l.physical, p.uom))}</span>`, lotBadge(l)]), { cls: 't7-table--click' })
        : `<div class="t7-stack8">${sortedLots.map(lotRow).join('')}</div>`}</section><i class="t7-gap" style="height:12px"></i>` : '';
  const more = `<div class="t7-stackcol">${lots}
    ${page ? `${listRow({ title: 'So sánh nhà cung cấp', subtitle: 'Giá gốc và ưu đãi theo từng nhà cung cấp', lead: 'coins', asCard: true })}<i class="t7-gap" style="height:12px"></i>` : ''}
    ${listRow({ title: 'Nguồn và thời điểm cập nhật', subtitle: 'Xem nguồn số liệu và lịch sử', lead: 'history', asCard: true })}</div>`;

  if (wide && !single) return `<div class="t7-detail2"><div class="t7-detail2__a">${summary}</div><div class="t7-detail2__b">${more}</div></div>`;
  return `<div class="t7-stackcol">${summary}<i class="t7-gap" style="height:${single ? 16 : 12}px"></i>${more}</div>`;
}
function key(expiry) {
  const parts = expiry.split('/').map(Number);
  if (parts.length === 3) return parts[2] * 10000 + parts[1] * 100 + parts[0];
  if (parts.length === 2) return parts[1] * 10000 + parts[0] * 100 + 31;
  return parts[0] * 10000 + 1231;
}

const DETAIL_PRODUCT = { lots: 'nob', expired: 'tylo', 'no-threshold': 'oxy', out: 'enro', normal: 'rc', staff: 'tylo', stale: 'nob' };

/** SCR-003. state: lots | expired | no-threshold | out | normal | staff | stale | loading | error | denied */
export function stockDetailPage(state, v) {
  const wide = v.width >= 1024;
  const p = byId(DETAIL_PRODUCT[state] || 'nob');
  const subtitle = `${p.code} · ${p.uom}`;
  if (state === 'loading') return invPage({ title: p.name, subtitle, body: invLoading(['card', 'row', 'row', 'row']), wide });
  if (state === 'error') return invPage({ title: p.name, subtitle, body: invEmpty({ title: 'Không thể tải chi tiết tồn kho', desc: 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', action: 'Thử lại', fill: false }), wide, center: true });
  if (!wide) return mobileDetail(p, { staff: state === 'staff', stale: state === 'stale' });
  const stale = state === 'stale' ? `${invStale('Dữ liệu có thể đã cũ', `Dữ liệu đến ${asOfDot()}. Hãy làm mới trước khi sử dụng.`, 'Làm mới')}<i class="t7-gap" style="height:12px"></i>` : '';
  return invPage({ title: p.name, subtitle, wide, body: `${ctx()}<i class="t7-gap" style="height:12px"></i>${stale}${detailBody(p, { wide, staff: state === 'staff', page: true })}` });
}

// ---------------------------------------------------------------- chi tiết iPhone (chốt Impeccable Live 2026-12-04, PA1 "Thước tồn + nhóm iOS")
const chevI = () => `<i class="t7sd-chev">${icon('chevronRight')}</i>`;
const lotStatus = (l) => (l.expired ? ['danger', 'Hết hạn'] : l.near ? ['warning', `Cận hạn · còn ${l.days} ngày`] : null);

/**
 * Trang Chi tiết tồn iPhone. Đầu trang trắng hết bề ngang: Khả dụng (mono 30) + badge hết / thấp | Tồn vật lý; thước tồn;
 * dòng đỏ phần hết hạn; chân: ngữ cảnh "Kho chính · Dữ liệu đến …" | Sửa ngưỡng / Đặt ngưỡng (chủ).
 * Dưới: (dữ liệu cũ) · dải đỏ lô hết hạn + "Điều chỉnh lô hết hạn" · nhóm "Lô và hạn dùng" · nhóm "Giá vốn" (chủ) + câu phương pháp ·
 * nhóm liên kết So sánh nhà cung cấp, Nguồn và thời điểm cập nhật. Nhóm = khung trắng bo 12, dòng gạch lề 16.
 */
function mobileDetail(p, { staff = false, stale = false } = {}) {
  const inds = indicatorsOf(p);
  // Nhãn cạnh Khả dụng = chỉ báo chính như danh sách và hộp web (rà luồng 2026-12-06: Tylosin "Có lô hết hạn", không phải "Tồn thấp").
  const issue = primaryIndicator(inds);
  const badge = issue && IND[issue].tone ? `<span class="t7-badge t7-badge--sm t7-badge--${IND[issue].tone}">${esc(IND[issue].label)}</span>` : '';
  const action = staff ? '' : `<button type="button" class="t7-linkbtn">${p.threshold == null ? 'Đặt ngưỡng' : 'Sửa ngưỡng'}</button>`;
  const hero = `<section class="t7sd-hero">
    <div class="t7sd-nums"><div><span>Khả dụng ${badge}</span><b class="t7-mono${p.available === 0 ? ' is-zero' : ''}">${p.available}<small>${esc(p.uom)}</small></b></div>
      <div><span>Tồn vật lý</span><b class="t7-mono t7sd-phys">${p.physical}<small>${esc(p.uom)}</small></b></div></div>
    ${stockMeter(p)}
    ${p.expiredQty ? `<p class="t7sd-bad">Không đủ điều kiện bán: Hết hạn ${esc(qty(p.expiredQty, p.uom))}</p>` : ''}
    <div class="t7sd-herofoot"><span>${esc(contextLine())}</span>${action}</div>
  </section>`;
  const lots = p.lots.slice().sort((a, b) => key(a.expiry) - key(b.expiry) || a.code.localeCompare(b.code));
  const expired = lots.filter((l) => l.expired);
  const expiredBlock = expired.length ? `<div class="t7sd-block">${banner('error', 'Có lô hết hạn', `Lô ${expired.map((l) => l.code).join(' · ')} · ${qty(expired.reduce((s, l) => s + l.physical, 0), p.uom)} không đủ điều kiện bán.`)}
    <i class="t7-gap" style="height:8px"></i><div class="t7-start">${button('Điều chỉnh lô hết hạn', { variant: 'secondary' })}</div></div>` : '';
  const lotGroup = p.lotTracked ? `<h2 class="t7sd-sec">Lô và hạn dùng<span>${lots.length} lô</span></h2>
    <ul class="t7sd-group">${lots.map((l) => { const st = lotStatus(l); return `<li class="t7sd-row" role="button"><div class="t7sd-txt"><b>Lô ${esc(l.code)}</b><span>HSD ${esc(l.expiry)}</span>${st ? `<em class="t7sd-t--${st[0]}">${esc(st[1])}</em>` : ''}</div><b class="t7sd-val t7-mono">${esc(qty(l.physical, p.uom))}</b>${chevI()}</li>`; }).join('')}</ul>` : '';
  const c = p.cost;
  const unit = (n) => `${money(n)}/${p.uom}`;
  const official = c.provisional || c.official == null ? null : unit(c.official);
  const kv = (k, v, mono) => `<li class="t7sd-kv"><span>${k}</span><b class="${mono ? 't7-mono' : 't7sd-muted'}">${esc(v)}</b></li>`;
  const costGroup = staff ? '' : `<h2 class="t7sd-sec">Giá vốn</h2>
    <ul class="t7sd-group">${kv('Giá vốn chính thức', official ?? 'Chưa công bố', !!official)}${kv('Bình quân liên hoàn', c.moving == null ? '—' : unit(c.moving), c.moving != null)}${kv('Giá trị tồn (sổ)', money(c.ledger), true)}
      <li class="t7sd-row" role="button"><div class="t7sd-txt"><b class="t7sd-link">Lịch sử giá vốn</b></div>${chevI()}</li></ul>
    <p class="t7sd-note">Phương pháp: ${c.method === 'PERIODIC' ? 'Bình quân cuối kỳ' : 'Bình quân liên hoàn'}.${c.provisional ? ' Xuất kho đang dùng giá tạm (bình quân liên hoàn).' : ''}</p>`;
  const link = (ic, t, s) => `<li class="t7sd-row" role="button"><i class="t7sd-ico">${icon(ic)}</i><div class="t7sd-txt"><b>${t}</b><span>${s}</span></div>${chevI()}</li>`;
  const links = `<ul class="t7sd-group t7sd-group--gap">${link('coins', 'So sánh nhà cung cấp', 'Giá gốc và ưu đãi theo từng nhà cung cấp')}${link('history', 'Nguồn và thời điểm cập nhật', 'Xem nguồn số liệu và lịch sử')}</ul>`;
  const staleBlock = stale ? `<div class="t7sd-block">${invStale('Dữ liệu có thể đã cũ', `Dữ liệu đến ${asOfDot()}. Hãy làm mới trước khi sử dụng.`, 'Làm mới')}</div>` : '';
  return `<div class="t7-page t7sm t7sd">${appBar(p.name, { subtitle: `${p.code} · ${p.uom}${p.lotTracked ? ' · theo lô' : ''}`, leading: back('Quay lại') })}
    <div class="t7-scroll t7sd-scroll">${hero}${staleBlock}${expiredBlock}${lotGroup}${costGroup}${links}</div></div>`;
}

// ---------------------------------------------------------------- sheet (showVAdaptiveSheet: iPhone sheet đáy, web hộp 480)
/** Ngày HSD: "dd/mm/yyyy" hoặc "mm/yyyy" (cuối tháng). */
function expiryDate(expiry) {
  const parts = expiry.split('/').map(Number);
  return parts.length === 3 ? new Date(Date.UTC(parts[2], parts[1] - 1, parts[0])) : new Date(Date.UTC(parts[1], parts[0], 0));
}
const DAY = 86400000;
const ddmm = (d) => `${String(d.getUTCDate()).padStart(2, '0')}/${String(d.getUTCMonth() + 1).padStart(2, '0')}`;

/**
 * Sheet Lô iPhone (chốt Impeccable Live 2026-12-04, PA3 "Thước thời gian tới hạn").
 * Đầu: "Lô X" + "Tên SP · HSD …" | nút ×. Thẻ thời gian: "Còn n ngày" (xanh / vàng cận hạn) hoặc "Đã hết hạn n ngày" (đỏ) + badge;
 * thước Còn hạn (2 phần) · Cận hạn (1 phần = số ngày cận hạn theo chính sách SP) · Hết hạn (1 phần, chỉ khi đã hết hạn); vạch đen = hôm nay.
 * Dưới: Tồn vật lý | Đủ điều kiện bán (0 đỏ khi hết hạn); lô hết hạn có "Điều chỉnh lô hết hạn".
 */
function mobileLotSheet(p, l) {
  const n = Number(POLICY.overrides.find((o) => o.id === p.id)?.days ?? POLICY.defaultDays);
  const exp = expiryDate(l.expiry);
  const today = new Date(Date.UTC(+NOW.yyyy, +NOW.mo - 1, +NOW.dd));
  const nearStart = new Date(exp.getTime() - n * DAY);
  const left = Math.round((exp - today) / DAY);
  const expired = !!l.expired;
  const tone = expired ? 'danger' : l.near ? 'warning' : 'ok';
  const total = (expired ? 4 : 3) * n;
  const pos = Math.max(0, Math.min(100, (((today - nearStart) / DAY + 2 * n) / total) * 100));
  const headline = expired ? `Đã hết hạn ${-left} ngày` : `Còn ${left} ngày`;
  const badge = { danger: ['danger', 'Hết hạn'], warning: ['warning', 'Cận hạn'], ok: ['success', 'Còn hạn'] }[tone];
  const note = expired ? 'lượng của lô này không đủ điều kiện bán.' : l.near ? 'vẫn đủ điều kiện bán theo chính sách hiện tại.' : 'đủ điều kiện bán.';
  const sellable = expired ? 0 : l.physical;
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7lt" role="dialog" aria-modal="true" aria-label="Lô ${esc(l.code)}"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <div class="t7lt-head"><div><h2>Lô ${esc(l.code)}</h2><p>${esc(p.name)} · HSD ${esc(l.expiry)}</p></div><button type="button" class="t7lt-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t7lt-time">
      <div class="t7lt-top"><b class="t7lt-t--${tone}">${headline}</b><span class="t7-badge t7-badge--sm t7-badge--${badge[0]}">${badge[1]}</span></div>
      <div class="t7lt-track${expired ? ' is-expired' : ''}" role="img" aria-label="Hôm nay trên thước hạn dùng"><i class="t7lt-ok"></i><i class="t7lt-near"></i>${expired ? '<i class="t7lt-exp"></i>' : ''}<em style="left:${pos.toFixed(1)}%"></em></div>
      <div class="t7lt-axis${expired ? ' is-expired' : ''}"><span>Còn hạn</span><span>Cận hạn ${ddmm(nearStart)}</span><span>Hết hạn ${ddmm(exp)}</span></div>
      <p>Hôm nay ${NOW.dd}/${NOW.mo}/${NOW.yyyy} · ${note}</p>
    </div>
    <div class="t7lt-kv"><div><span>Tồn vật lý</span><b class="t7-mono">${esc(qty(l.physical, p.uom))}</b></div><div><span>Đủ điều kiện bán</span><b class="t7-mono${sellable === 0 ? ' is-zero' : ''}">${esc(qty(sellable, p.uom))}</b></div></div>
    ${expired ? `<div class="t7lt-actions">${button('Điều chỉnh lô hết hạn', { variant: 'secondary', full: true })}</div>` : ''}
  </section></div>`;
}

/** StockLotSheet (web giữ hộp cũ; iPhone: mobileLotSheet) */
export function lotSheet(p, l, windowWidth) {
  if (windowWidth < 1024) return mobileLotSheet(p, l);
  const body = `<div class="t7-pad16all">
    <p class="t7-ctx">${esc(p.name)} · HSD ${esc(l.expiry)}</p><i class="t7-gap" style="height:12px"></i>
    ${kvGroup([kvRow('Tồn vật lý', qty(l.physical, p.uom), { mono: true }), kvRow('Đủ điều kiện bán', qty(l.expired ? 0 : l.physical, p.uom), { mono: true })])}
    ${l.expired ? `<i class="t7-gap" style="height:12px"></i>${banner('error', 'Hết hạn', 'Lượng của lô này không đủ điều kiện bán.')}<i class="t7-gap" style="height:12px"></i>${button('Điều chỉnh lô hết hạn', { variant: 'secondary', full: true })}` : ''}
    ${l.near ? `<i class="t7-gap" style="height:12px"></i>${banner('warning', 'Cận hạn', `Còn ${l.days} ngày · vẫn đủ điều kiện bán theo chính sách hiện tại.`)}` : ''}
  </div>`;
  return adaptiveSheet(windowWidth, body, { title: `Lô ${l.code}` });
}

/** StockProvenanceSheet (mở từ trang chi tiết: có "Xem thẻ kho và lịch sử"; "Mở phiếu nhận" không hiện vì trang không truyền onOpenReceipt). */
/** Sheet Nguồn và thời điểm cập nhật (iPhone). Rà luồng 2026-12-06: dòng "Nhận hàng gần nhất" bấm được (›) — mở Phiếu nhận đã ghi, như hộp web. */
export function provenanceSheet(p, windowWidth) {
  const mv = p.movement;
  const sign = mv.delta > 0 ? '+' : '';
  const body = `<div class="t7-pad16all">
    <p class="t7-ctx">${esc(p.name)} · Kho chính</p><i class="t7-gap" style="height:12px"></i>
    ${kvGroup([kvRow('Dữ liệu đến', asOfDot(), { mono: true }), kvRow(`${mv.label} gần nhất`, `${mv.date} · ${sign}${qty(mv.delta, p.uom)}`, { mono: true }).replace('<div class="t7-kv">', '<div class="t7-kv t7-kv--link" role="button" aria-label="Mở phiếu nhận gần nhất">').replace(/<\/b><\/div>$/, `</b>${icon('chevronRight')}</div>`)])}
    <i class="t7-gap" style="height:12px"></i>${buttonIcon('Xem thẻ kho và lịch sử', 'history', { variant: 'secondary', full: true })}
  </div>`;
  return adaptiveSheet(windowWidth, body, { title: 'Nguồn và thời điểm cập nhật' });
}

```

### Định dạng / phương pháp (costing_rules) — `app/costing.js:12-30`
```js
// ---------------------------------------------------------------- hàm thuần (costing_rules.dart)
const pad2 = (n) => String(n).padStart(2, '0');
/** MoneyFormatter.formatMinorPlain: nhóm 3 bằng dấu chấm, âm → "-". */
export const groupPlain = (v) => `${v < 0 ? '-' : ''}${String(Math.abs(Math.round(v))).replace(/\B(?=(\d{3})+(?!\d))/g, '.')}`;
/** periodLabel: "MM/yyyy". month = [năm, tháng]. */
export const periodLabel = ([y, m]) => `${pad2(m)}/${y}`;
/** runTitle */
export const runTitle = (kind, month) => (kind === 'PERIOD_CLOSE' ? `Chốt kỳ ${periodLabel(month)}` : `Cập nhật giá vốn ${periodLabel(month)}`);
/** signedMoney: 0 → "0 đ"; dương "+1.234 đ"; âm "−1.234 đ" (U+2212). */
export const signedMoney = (v) => (v === 0 ? '0 đ' : `${v > 0 ? '+' : '−'}${groupPlain(Math.abs(v))} đ`);
/** moneyWithSpace: "1.234 đ" / "−1.234 đ". */
export const moneyWithSpace = (v) => `${v < 0 ? '−' : ''}${groupPlain(Math.abs(v))} đ`;
/** formatUnitCostOrTemp */
export const unitOrTemp = (u, uom) => (u == null ? 'Giá tạm' : `${moneyWithSpace(Math.round(u))}/${uom}`);
/** methodCopy → [nhãn, câu]. */
export const methodCopy = (m) => (m === 'PERIODIC'
  ? ['Bình quân cuối kỳ', 'giá vốn mỗi sản phẩm là giá trung bình của tồn đầu kỳ và hàng nhập cả kỳ.']
  : ['Bình quân liên hoàn', 'giá vốn tính lại sau mỗi lần nhập.']);
/** runStatus(CostRunRow) → { label, tone, subtitle }. */
```

### iPhone — sheet Lịch sử giá vốn, mẫu VERSIONS — `app/costing.js:440-486`
```js
    ${gap(16)}${kvGroup(facts)}${gap(16)}${footer(next, wide)}`;
  return k4page(scroll(body));
}

// ---------------------------------------------------------------- Sheet "Lịch sử giá vốn" (mở từ SCR-003, chỉ chủ cửa hàng)
/** Phiên bản giá vốn chính thức của Royal Canin Mini Adult 2kg (rc, chính thức 342.000đ/gói ở data.js). */
export const VERSIONS = [['342.000 đ', 'MOVING', '03/11/2026', 'GV-2610-C'], ['338.500 đ', 'MOVING', '16/10/2026', 'GV-2610-G'], ['335.000 đ', 'MOVING', '02/10/2026', 'GV-2609-C']];
/**
 * Sheet iPhone (chốt Impeccable Live 2026-12-04, PA2 "Danh sách nhóm iOS"): nền canvas; đầu "Lịch sử giá vốn" + "Tên SP · giá chính thức theo đvt" | ×.
 * Nhóm trắng bo 12: mỗi lần công bố một dòng — giá mono 15 w700 "/đvt" (+ badge "Đang dùng" ở lần mới nhất), dưới "Chốt kỳ / Giữa kỳ mm/yyyy · ngày công bố";
 * phải: thay đổi so với lần trước (+đ, %; lần cũ nhất "Lần đầu công bố") + ›. Câu ⓘ phương pháp. Không nút "Đóng" ở chân.
 */
function mobileCostVersionsSheet(state, p) {
  const uom = p.uom;
  const handle = '<div class="sh-sheet__handle" aria-hidden="true"></div>';
  const head = `<div class="t7cv-mhead"><div><h2>Lịch sử giá vốn</h2><p>${esc(p.name)} · giá chính thức theo ${esc(uom)}</p></div><button type="button" class="t7cv-x" aria-label="Đóng">${icon('close')}</button></div>`;
  let content;
  if (state === 'loading') content = `<div class="t7cv-mgroup t7cv-mpad">${invLoading(['row', 'row', 'row'])}</div>`;
  else if (state === 'error') content = `<div class="t7cv-mgroup t7cv-mpad">${invEmpty({ title: 'Không tải được lịch sử giá vốn', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })}</div>`;
  else if (state === 'empty') content = `<div class="t7cv-mgroup t7cv-mempty"><b>Chưa có giá vốn chính thức</b><span>Sản phẩm đang dùng giá tạm theo ${esc(methodCopy(p.cost.method)[0].toLowerCase())} cho tới lần công bố đầu tiên.</span></div>`;
  else {
    const num = (x) => Number(x.replace(/\D/g, ''));
    content = `<ul class="t7cv-mgroup">${VERSIONS.map(([c, , d, code], i) => {
      const [, yymm, k] = code.match(/GV-(\d{4})-([CG])/);
      const run = `${k === 'C' ? 'Chốt kỳ' : 'Giữa kỳ'} ${yymm.slice(2)}/20${yymm.slice(0, 2)}`;
      const prev = VERSIONS[i + 1];
      const diff = prev ? num(c) - num(prev[0]) : null;
      const change = diff == null ? '<span class="t7cv-mfirst">Lần đầu công bố</span>'
        : `<span class="t7cv-mdelta"><b class="t7-mono">${signedMoney(diff)}</b><small>${diff >= 0 ? '+' : '−'}${(Math.abs(diff) / num(prev[0]) * 100).toFixed(1).replace('.', ',')}%</small></span>`;
      return `<li role="button"><div class="t7cv-mtxt"><b class="t7-mono">${c}/${esc(uom)}${i === 0 ? ' <span class="t7-badge t7-badge--sm t7-badge--success">Đang dùng</span>' : ''}</b><span>${run} · ${d}</span></div>${change}<i class="t7cv-mchev">${icon('chevronRight')}</i></li>`;
    }).join('')}</ul>
    <p class="t7cv-mnote">${icon('info')}<span>Phương pháp ${esc(methodCopy(p.cost.method)[0])}. Bấm một lần để xem lần tính đã công bố.</span></p>`;
  }
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7cv-m" role="dialog" aria-modal="true" aria-label="Lịch sử giá vốn">${handle}${head}<div class="t7cv-mbody">${content}</div></section></div>`;
}

/** state: list | empty | loading | error. uom: đơn vị sản phẩm. product: SP mở sheet (iPhone dùng tên + đvt). */
export function costVersionsSheet(w, state, uom = 'gói', product = null) {
  if (w < 1024 && product) return mobileCostVersionsSheet(state, product);
  let content;
  if (state === 'loading') content = invLoading(['row', 'row', 'row']);
  else if (state === 'error') content = invEmpty({ title: 'Không tải được lịch sử giá vốn', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false });
  else if (state === 'empty') content = '<p class="t7cg-p">Chưa có giá vốn chính thức</p>';
  else content = `<div class="t7cg-rows">${VERSIONS.map(([c, m, d, code]) => listRow({ title: `${c}/${uom}`, subtitle: `${methodCopy(m)[0]} · Công bố ${d} · ${code}`, nav: false })).join('<hr>')}</div>`;
  return adaptiveSheet(w, `<div class="t7-pad16all">${content}${gap(16)}${button('Đóng', { variant: 'secondary', full: true })}</div>`, { title: 'Lịch sử giá vốn' });
}

```

### Định dạng / trạng thái chương trình (supplier_program_rules) — `app/supplier.js:15-27`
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
```

### Mẫu nhà cung cấp / chương trình — `app/supplier.js:38-53`
```js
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
```

### So sánh NCC — mẫu COMPARE + iPhone (mobileCompare) — `app/supplier.js:465-534`
```js
// ---------------------------------------------------------------- P5 So sánh nhà cung cấp (Nobivac DHPPi)
export const COMPARE = [
  // Rà luồng 2026-12-07 (người dùng chốt): An Việt thêm PN-261201-01 (35 hộp, giá gốc 184.825 đ/hộp, 01/12); Minh Dũng 28/11 là 30 hộp.
  { id: 'av', last: 184825, on: '01/12', avg: 182916, n: 3, paid: 250, free: 0, program: 'av-rebate' },
  { id: 'md', last: 188000, on: '28/11', avg: 188000, n: 1, paid: 30, free: 0, other: 'md-tier' },
  { id: 'vm', last: 181500, on: '14/08', avg: 181500, n: 1, paid: 40, free: 2 },
  { id: 'le', name: 'Mua lẻ / khác', last: 195000, on: '05/08', avg: 195000, n: 1, paid: 5, free: 0, system: true },
];
/** state: default | empty | loading | error */
export function supplierComparePage(state, v) {
  const wide = v.width >= 1024;
  const p = byId('nob');
  const base = { title: 'So sánh nhà cung cấp', leading: back('Quay lại'), full: true };
  if (state === 'loading') return page(v, { ...base, body: `<div class="t7-scroll t7-vcenter">${invLoading()}</div>` });
  if (state === 'error') return page(v, { ...base, body: invEmpty({ title: 'Không tải được so sánh', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại' }) });
  if (state === 'empty') return page(v, { ...base, subtitle: p.name, body: invEmpty({ title: 'Chưa nhập sản phẩm này từ nhà cung cấp nào.', desc: '' }) });
  const unit = (x) => `${groupPlain(x)} đ/${p.uom}`;
  const cheapest = 'vm';
  const name = (r) => `<span class="t7sp-sname"><b>${esc(r.name || SUPPLIERS[r.id])}</b>${r.id === cheapest ? badge('Rẻ nhất', { tone: 'success' }) : ''}</span>`;
  const offer = (r) => {
    if (r.system) return '<small class="t7sp-c2">—</small>';
    if (r.program) { const x = prog(r.program); return listRow({ title: x.name, subtitle: KIND_SHORT[x.kind], below: rowBelow(x), trailing: statusBadge(x), cls: 't7sp-offer' }); }
    if (r.other) return `<div class="t7-start"><small class="t7sp-c2">Đang có chương trình khác: ${esc(prog(r.other).name)}</small>${gap(4)}${button('Xem chương trình', { variant: 'link', size: 'small' })}</div>`;
    return `<div class="t7-start"><small class="t7sp-c2">Ưu đãi: Không có</small>${gap(4)}${button('Thêm ưu đãi', { variant: 'tertiary', size: 'small' }).replace('<span>', `${icon('plus')}<span>`)}</div>`;
  };
  let body;
  if (wide) body = `<div class="t7sp-cmp">${table([{ label: 'Nhà cung cấp', w: '145px' }, { label: 'Giá gốc gần nhất', w: '145px' }, { label: 'Bình quân giá gốc', w: '125px' }, { label: 'Số lần nhập', numeric: true, w: '85px' }, { label: 'SL mua / tặng', w: '125px' }, { label: 'Ưu đãi', w: '295px' }],
    COMPARE.map((r) => [name(r), `<span class="t7sp-c13p">${unit(r.last)} (${r.on})</span>`, `<span class="t7sp-c13p">${unit(r.avg)}</span>`, `<span class="t7sp-c13p">${r.n}</span>`, `<span class="t7sp-c13">${formatProgramQuantity(r.paid)} / ${formatProgramQuantity(r.free)} ${p.uom}</span>`, offer(r)]), { cls: 't7sp-cmptable' })}</div>`;
  else body = mobileCompare(p);
  if (!wide) return page(v, { ...base, subtitle: `${p.name} · giá theo ${p.uom}`, body });
  return page(v, { ...base, subtitle: p.name, body });
}


/**
 * So sánh nhà cung cấp iPhone (chốt Impeccable Live 2026-12-04, PA2 "Thanh so giá"). Câu đầu "Bình quân giá gốc / đvt · thanh ngắn hơn là rẻ hơn".
 * Mỗi NCC một thẻ: tên (+ "Rẻ nhất") · thanh dài theo bình quân giá gốc (8–100% từ rẻ nhất tới đắt nhất; rẻ nhất xanh, còn lại xám) + số bình quân ·
 * "Gần nhất … · ngày" | "n lần nhập · mua (+ tặng) đvt" · ô ưu đãi nền xám (chương trình + badge + tiến độ / "Đang có chương trình khác" + Xem /
 * "Chưa có ưu đãi" + "+ Thêm ưu đãi"). "Mua lẻ / khác" viền đứt, không ưu đãi. Câu ⓘ cách tính rẻ nhất.
 */
function mobileCompare(p) {
  const real = COMPARE.filter((r) => !r.system);
  const min = Math.min(...real.map((r) => r.avg));
  const max = Math.max(...COMPARE.map((r) => r.avg));
  const width = (x) => (max === min ? 100 : 8 + Math.round(((x - min) / (max - min)) * 92));
  const offer = (r) => {
    if (r.system) return '';
    if (r.program) {
      const x = prog(r.program);
      const pct = Math.round(Math.min(1, x.progress / x.target) * 100);
      // Rà luồng 2026-12-06: có nút "Xem" như dòng "Đang có chương trình khác" → Chi tiết chương trình (đạt mốc → Ghi nhận chiết khấu).
      return `<div class="t7scm-off"><div class="t7scm-offt"><b>${esc(x.name)}</b>${badge(STATUS[x.status][0], { tone: STATUS[x.status][1], small: true })}</div>
        <div class="t7scm-prog"><i><b style="width:${pct}%"></b></i><small class="t7-mono">${formatProgramQuantity(x.progress)} / ${formatProgramQuantity(x.target)} ${esc(x.uom)}</small><button type="button" class="t7-linkbtn">Xem</button></div></div>`;
    }
    if (r.other) return `<div class="t7scm-off t7scm-off--line"><small>Đang có chương trình khác: ${esc(prog(r.other).name)}</small><button type="button" class="t7-linkbtn">Xem</button></div>`;
    return `<div class="t7scm-off t7scm-off--line"><small>Chưa có ưu đãi</small><button type="button" class="t7-linkbtn">${icon('plus')} Thêm ưu đãi</button></div>`;
  };
  const card = (r) => {
    const best = !r.system && r.avg === min;
    return `<article class="t7scm-card${r.system ? ' is-sys' : ''}">
      <div class="t7scm-top"><b>${esc(r.name || SUPPLIERS[r.id])}</b>${best ? badge('Rẻ nhất', { tone: 'success', small: true }) : ''}</div>
      <div class="t7scm-bar"><i style="width:${width(r.avg)}%"${best ? ' class="is-best"' : ''}></i><b class="t7-mono">${groupPlain(r.avg)} đ</b></div>
      <div class="t7scm-meta"><span>Gần nhất <span class="t7-mono">${groupPlain(r.last)} đ</span> · ${r.on}</span><span>${r.n} lần nhập · ${formatProgramQuantity(r.paid)}${r.free ? ` + ${formatProgramQuantity(r.free)} tặng` : ''} ${esc(p.uom)}</span></div>
      ${offer(r)}</article>`;
  };
  return `<div class="t7-scroll t7scm">
    <p class="t7scm-cap">Bình quân giá gốc / ${esc(p.uom)} · thanh ngắn hơn là rẻ hơn</p>
    <div class="t7scm-stack">${COMPARE.map(card).join('')}</div>
    <p class="t7scm-note">${icon('info')}<span>Rẻ nhất tính theo bình quân giá gốc các lần nhập. "Mua lẻ / khác" là hàng nhập không gắn nhà cung cấp.</span></p></div>`;
}
```

### Dữ liệu mẫu sản phẩm + chính sách cận hạn — `app/data.js:62-99`
```js
// ---------------------------------------------------------------- sản phẩm (StockOverviewItem + chi tiết)
// lot: { code, expiry (LotDate.format), physical, expired, near, days }
export const PRODUCTS = [
  { id: 'nob', name: 'Nobivac DHPPi', code: 'SP-000184', barcode: '8938500001012', uom: 'hộp', physical: 120, available: 120, threshold: 30, target: 80, lotTracked: true,
    lots: [{ code: 'DH2509', expiry: '30/12/2026', physical: 50, near: true, days: 29 }, { code: 'DH2507', expiry: '30/11/2027', physical: 70 }],
    cost: { method: 'MOVING', official: null, moving: 185000, ledger: 22200000, provisional: true },
    movement: { label: 'Nhận hàng', date: '01/12/2026', delta: 35, kind: 'RECEIPT' } }, // Rà luồng 2026-12-07 (người dùng chốt): PN-261201-01 sáng 01/12 (trước 09:41) đã tính vào tồn
  { id: 'amx', name: 'Amox 500', code: 'SP-000066', barcode: '8938500004068', uom: 'hộp', physical: 41, available: 41, threshold: 50, target: 80, lotTracked: false, lots: [],
    cost: { method: 'MOVING', official: 96000, moving: 95500, ledger: 3915500, provisional: false },
    movement: { label: 'Xuất bán', date: '30/11/2026', delta: -3, kind: 'SALE' } },
  { id: 'enro', name: 'Enrofloxacin 10%', code: 'SP-000091', barcode: '8938500005096', uom: 'chai', physical: 0, available: 0, threshold: 10, target: 30, lotTracked: false, lots: [],
    cost: { method: 'MOVING', official: 62000, moving: 61000, ledger: 0, provisional: false },
    movement: { label: 'Xuất bán', date: '29/11/2026', delta: -6, kind: 'SALE' } },
  { id: 'tylo', name: 'Tylosin 20%', code: 'SP-000122', barcode: '8938500006123', uom: 'lọ', physical: 14, available: 3, threshold: 8, target: 24, lotTracked: true,
    lots: [{ code: 'TY2408', expiry: '31/10/2026', physical: 11, expired: true }, { code: 'TY2511', expiry: '11/2027', physical: 3 }],
    expiredQty: 11,
    cost: { method: 'MOVING', official: 74000, moving: 73500, ledger: 1029000, provisional: false },
    movement: { label: 'Nhận hàng', date: '01/12/2026', delta: 3, kind: 'RECEIPT' } }, // PN-261201-01: lô TY2511
  { id: 'oxy', name: 'Oxytetracycline LA', code: 'SP-000147', barcode: '8938500007144', uom: 'chai', physical: 11, available: 11, threshold: null, target: null, lotTracked: false, lots: [],
    cost: { method: 'MOVING', official: 48000, moving: 48000, ledger: 528000, provisional: false },
    movement: { label: 'Nhận hàng', date: '24/11/2026', delta: 31, kind: 'RECEIPT' } },
  { id: 'fro', name: 'Frontline Plus chó 10–20kg', code: 'SP-000203', barcode: '3661103042853', uom: 'tuýp', physical: 36, available: 36, threshold: 12, target: 40, lotTracked: true,
    lots: [{ code: 'FP2606', expiry: '06/2028', physical: 36 }],
    cost: { method: 'MOVING', official: 128000, moving: 129500, ledger: 4662000, provisional: false },
    movement: { label: 'Nhận hàng', date: '20/11/2026', delta: 24, kind: 'RECEIPT' } },
  { id: 'rc', name: 'Royal Canin Mini Adult 2kg', code: 'SP-000031', barcode: '3182550402170', uom: 'gói', physical: 18, available: 18, threshold: 6, target: 20, lotTracked: false, lots: [],
    cost: { method: 'MOVING', official: 342000, moving: 340000, ledger: 6120000, provisional: false },
    movement: { label: 'Xuất bán', date: '01/12/2026', delta: -2, kind: 'SALE' } },
  { id: 'wk', name: 'Pate Whiskas cá ngừ 85g', code: 'SP-000045', barcode: '8850125071712', uom: 'lon', physical: 96, available: 96, threshold: 24, target: 72, lotTracked: true,
    lots: [{ code: 'WK2603', expiry: '03/2027', physical: 96 }],
    cost: { method: 'MOVING', official: 14500, moving: 14600, ledger: 1401600, provisional: false },
    movement: { label: 'Nhận hàng', date: '15/11/2026', delta: 96, kind: 'RECEIPT' } },
];

/** Cờ lô theo sản phẩm. */
export const hasExpired = (p) => (p.expiredQty || 0) > 0 || p.lots.some((l) => l.expired);
export const hasNear = (p) => p.lots.some((l) => l.near);
export const indicatorsOf = (p) => stockIndicators({ available: p.available, threshold: p.threshold, hasExpired: hasExpired(p), hasNearExpiry: hasNear(p) });
```

###  — `app/data.js:124-124`
```js
export const POLICY = { revision: 7, defaultDays: '30', overrides: [{ id: 'nob', days: '60' }] };
```

### CSS — badge, linkbtn, link / pill web, ô icon — `styles/t7.css:121-124`
```css
.t7-badge { display: inline-flex; flex: 0 0 auto; align-self: flex-start; padding: 6px 10px; border-radius: var(--c45-v2-radius-pill); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; white-space: nowrap; }
.t7-badge--sm { padding: 2px 8px; font-size: var(--sh-fs-xs); line-height: 18px; }
.t7-badge--success { background: var(--c45-v2-surface-success); color: var(--c45-v2-text-success); }
.t7-badge--warning { background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); }
```

###  — `styles/t7.css:477-477`
```css
.t7-linkbtn { min-width: 44px; min-height: 44px; margin: -12px 0; padding: 0; border: 0; background: transparent; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
```

###  — `styles/t7.css:544-550`
```css
.t7hw-link { display: inline-flex; align-items: center; gap: 2px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-brand) !important; }
.t7hw-link .icon { font-size: 16px; }
.t7hw-ic { flex: 0 0 36px; display: grid; place-items: center; width: 36px; height: 36px; border-radius: 8px; background: var(--c45-v2-surface-brand); color: var(--c45-v2-action-primary-default); font-size: 20px; }
.t7hw-ic--warn { background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); }
.t7hw-pill { padding: 2px 8px; border-radius: 999px; font-style: normal; font-size: 12px; line-height: 18px; font-weight: 600; white-space: nowrap; }
.t7hw-pill--danger { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
.t7hw-pill--warning { background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); }
```

###  — `styles/t7.css:572-572`
```css
.t7hw-ic--danger { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
```

### CSS — dải dữ liệu cũ web — `styles/t7.css:630-636`
```css
.t7sw-none { display: flex; flex-direction: column; align-items: center; gap: 4px; padding: 48px 16px; text-align: center; border-top: 1px solid var(--c45-v2-border-default); }
.t7sw-none b { font-size: 16px; line-height: 24px; color: var(--c45-v2-text-primary); }
.t7sw-none > span { margin-bottom: 12px; font-size: var(--sh-fs-md); color: var(--c45-v2-text-secondary); }
.t7sw-stale { display: flex; align-items: center; gap: 10px; padding: 10px 12px 10px 14px; border: 1px solid var(--c45-v2-text-warning); border-radius: 12px; background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); font-size: var(--sh-fs-md); }
.t7sw-stale > .icon { font-size: 18px; flex: 0 0 auto; }
.t7sw-stale > span { flex: 1; color: var(--c45-v2-text-primary); }
.t7sw-stale .t7-btn--sm { margin: 0; }
```

### CSS — hộp Chi tiết tồn web (.t7sd-*) — `styles/t7.css:648-687`
```css
/* ================================================ SCR-003 Chi tiết tồn web — chốt Impeccable Live 2026-12-02 (stock-detail-web.js, tiền tố t7sd-) */
.t7sd-title h2 { margin: 0; font-size: 22px; line-height: 30px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7sd-title small { font-size: var(--sh-fs-md); line-height: 20px; color: var(--c45-v2-text-secondary); }
.t7sd-stats { display: grid; grid-template-columns: 1.3fr 1fr 1fr; gap: 12px; }
.t7sd-stat { display: flex; flex-direction: column; align-items: flex-start; gap: 4px; padding: 14px 16px; background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; }
.t7sd-stat span { font-size: var(--sh-fs-sm); line-height: 20px; color: var(--c45-v2-text-secondary); }
.t7sd-stat b { font-size: 18px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7sd-stat--main b { font-size: 24px; line-height: 32px; }
.t7sd-stat b.is-danger { color: var(--c45-v2-text-danger); }
.t7sd-stat small { font-size: 12px; line-height: 16px; color: var(--c45-v2-text-danger); }
.t7sd-alert { display: flex; align-items: center; gap: 10px; padding: 10px 12px 10px 14px; border: 1px solid var(--c45-v2-text-danger); border-radius: 12px; background: var(--c45-v2-surface-danger); font-size: var(--sh-fs-md); color: var(--c45-v2-text-primary); }
.t7sd-alert > .icon { flex: 0 0 auto; font-size: 18px; color: var(--c45-v2-text-danger); }
.t7sd-alert > span { flex: 1; }
.t7sd-alert .t7-btn--sm, .t7sd-lots .t7-btn--sm { margin: 0; }
.t7sd-lots td { height: 48px; }
.t7sd-lots b { font-weight: 600; }
.t7sd-hsd--danger { color: var(--c45-v2-text-danger); }
.t7sd-hsd--warning { color: var(--c45-v2-text-warning); }
.t7sd-kv { display: grid; grid-template-columns: 1fr auto; gap: 8px 12px; margin: 0; font-size: var(--sh-fs-md); line-height: 20px; }
.t7sd-kv dt { color: var(--c45-v2-text-secondary); }
.t7sd-kv dd { margin: 0; text-align: right; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7sd-kv dd.t7sd-muted { font-weight: 500; color: var(--c45-v2-text-muted); }
.t7sd-note { margin: 10px 0 0; font-size: var(--sh-fs-sm); line-height: 20px; color: var(--c45-v2-text-secondary); }
/* hộp 900 */
.t7sd-dialog, .t7sd-drawer { display: flex; flex-direction: column; background: var(--c45-v2-surface-canvas); box-shadow: var(--c45-v2-elevation-e4); }
.t7sd-dialog { width: 900px; max-height: calc(100% - 48px); border-radius: 16px; overflow: hidden; }
.t7sd-dialog__h { display: flex; align-items: flex-start; justify-content: space-between; gap: 12px; padding: 20px 24px 16px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t7sd-dialog__b { flex: 1; min-height: 0; overflow-y: auto; display: flex; flex-direction: column; gap: 16px; padding: 20px 24px; }
.t7sd-dialog__b h3 { margin: 4px 0 -8px; font-size: 12px; line-height: 18px; font-weight: 700; color: var(--c45-v2-text-secondary); text-transform: uppercase; }
.t7sd-dialog__b .t7sd-lots { background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; border-collapse: separate; border-spacing: 0; overflow: hidden; }
.t7sd-dialog__b .t7sd-lots th { border-top: 0; }
.t7sd-dialog__b .t7sd-lots tr:last-child td { border-bottom: 0; }
.t7sd-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
.t7sd-2 > section { display: flex; flex-direction: column; gap: 12px; padding: 16px; background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; }
.t7sd-2 h3 { margin: 0 !important; }
.t7sd-dialog__f { display: flex; align-items: center; gap: 8px; padding: 14px 24px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
.t7sd-center { display: flex; flex-direction: column; align-items: center; gap: 6px; padding: 40px 16px; text-align: center; }
.t7sd-center b { font-size: 16px; line-height: 24px; color: var(--c45-v2-text-primary); }
.t7sd-center p { margin: 0 0 10px; font-size: var(--sh-fs-md); line-height: 20px; color: var(--c45-v2-text-secondary); }
.t7sd-2:has(> :only-child) { grid-template-columns: 1fr; }
```

### CSS — hộp 640 (.t7pa-*) — `styles/t7.css:736-737`
```css
.t7pa--560 { width: 560px; }
.t7pa-f--end { justify-content: flex-end; }
```

###  — `styles/t7.css:773-784`
```css
.t7pa { display: flex; flex-direction: column; max-height: 85%; background: var(--c45-v2-surface-default); border-radius: 16px; box-shadow: var(--c45-v2-elevation-e4); overflow: hidden; }
.t7pa--480 { width: 480px; } .t7pa--520 { width: 520px; } .t7pa--640 { width: 640px; }
.t7pa-h { display: flex; align-items: flex-start; justify-content: space-between; gap: 12px; padding: 18px 16px 12px 24px; }
.t7pa-h h2 { margin: 0; font-size: 18px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7pa-h p { margin: 2px 0 0; font-size: var(--sh-fs-sm); line-height: 20px; color: var(--c45-v2-text-secondary); }
.t7pa-b { flex: 1; min-height: 0; overflow-y: auto; display: flex; flex-direction: column; gap: 12px; padding: 0 24px 16px; }
.t7pa-radio { flex: 0 0 18px; width: 18px; height: 18px; margin-top: 1px; border: 1.5px solid var(--c45-v2-border-input); border-radius: 50%; }
.t7pa-radio.is-on { border: 5px solid var(--c45-v2-action-primary-default); }
.t7pa-inline { display: flex; align-items: center; justify-content: space-between; gap: 8px; margin-top: 10px; }
.t7pa-inline small { font-weight: 600; color: var(--c45-v2-text-primary) !important; }
.t7pa-f { display: flex; align-items: center; gap: 8px; padding: 14px 24px; border-top: 1px solid var(--c45-v2-border-default); }
.t7pa-f > span { flex: 1; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
```

### CSS — Lịch sử giá vốn web (.t7cv-*) + So sánh NCC web (.t7cmp-*) — `styles/t7.css:1130-1172`
```css
/* Lịch sử giá vốn web — hộp 640 "Bảng so sánh" (chốt Live 2026-12-02 PA1, stock-detail-web.js webCostVersionsDialog) */
.t7cv-table td { height: 60px; }
.t7cv-table th:last-child, .t7cv-table td:last-child { width: 32px; padding-left: 0; }
.t7cv-table tr.is-current td { background: var(--c45-v2-surface-brand); }
.t7cv-run { display: flex; flex-direction: column; gap: 2px; min-width: 0; }
.t7cv-run b { font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7cv-run small { font-size: 12px; line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7cv-price { display: inline-flex; flex-direction: column; align-items: flex-end; gap: 4px; }
.t7cv-price b { font-size: var(--sh-fs-md); font-weight: 700; }
.t7cv-price .t7-badge { align-self: flex-end; }
.t7cv-delta { display: inline-flex; flex-direction: column; align-items: flex-end; gap: 2px; }
.t7cv-delta b { font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-primary); }
.t7cv-delta small { font-size: 12px; line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7cv-first { font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7cv-chev { display: grid; font-size: 20px; color: var(--c45-v2-text-secondary); }
.t7cv-note { display: flex; align-items: center; gap: 6px; margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; color: var(--c45-v2-text-secondary); }
.t7cv-note .icon { flex: 0 0 auto; font-size: 16px; }

/* So sánh nhà cung cấp web — trong hộp Chi tiết tồn (chốt Live 2026-12-02 PA1, stock-detail-web.js webSupplierCompare) */
.t7cmp-back { display: inline-flex; align-items: center; gap: 2px; margin: 0 0 4px -4px; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t7cmp-back .icon { font-size: 18px; }
.t7cmp-card { background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; overflow: hidden; }
.t7cmp-table th { border-top: 0; }
.t7cmp-table td { height: 72px; }
.t7cmp-table tr:last-child td { border-bottom: 0; }
.t7cmp-table tr.is-muted td { background: var(--c45-v2-surface-canvas); }
.t7cmp-name { display: inline-flex; align-items: center; flex-wrap: wrap; gap: 6px 8px; }
.t7cmp-name b { font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7cmp-num { display: inline-flex; flex-direction: column; align-items: flex-end; gap: 2px; }
.t7cmp-num b { font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-primary); }
.t7cmp-num small { font-size: 12px; line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7cmp-off { display: flex; flex-direction: column; align-items: flex-start; gap: 4px; }
.t7cmp-off small { font-size: 12px; line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7cmp-off .t7hw-link { display: inline-flex; align-items: center; gap: 4px; font-size: var(--sh-fs-sm); }
.t7cmp-off .t7hw-link .icon { font-size: 14px; }
.t7cmp-offt { display: flex; align-items: center; gap: 8px; }
.t7cmp-offt b { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7cmp-prog { display: flex; align-items: center; gap: 8px; }
.t7cmp-prog i { display: block; width: 120px; height: 6px; border-radius: 999px; background: var(--c45-v2-surface-subtle); overflow: hidden; }
.t7cmp-prog i b { display: block; height: 100%; background: var(--c45-v2-warning-400); }
.t7cmp-prog small { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7cmp-note { display: flex; align-items: center; gap: 6px; margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; color: var(--c45-v2-text-secondary); }
.t7cmp-note .icon { flex: 0 0 auto; font-size: 16px; }
```

### CSS — iPhone Chi tiết tồn, sheet Lô, sheet Lịch sử giá vốn, So sánh NCC — `styles/t7.css:1631-1744`
```css

/* ---------------------------------------------------------------- SCR-003 Chi tiết tồn iPhone (chốt Impeccable Live 2026-12-04, PA1 "Thước tồn + nhóm iOS"); dùng chung .t7sm-meter / .t7sm-scale */
.t7sd .t7sd-scroll { padding: 0 16px 32px; }
.t7sd .t7sd-hero { display: flex; flex-direction: column; gap: 10px; margin: 0 -16px; padding: 16px 16px 14px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t7sd .t7sd-nums { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
.t7sd .t7sd-nums span { display: flex; align-items: center; gap: 6px; min-height: 22px; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7sd .t7sd-nums b { display: flex; align-items: baseline; gap: 4px; font-size: 30px; line-height: 36px; font-weight: 700; font-variant-numeric: tabular-nums; color: var(--c45-v2-text-primary); }
.t7sd .t7sd-nums b.is-zero { color: var(--c45-v2-text-danger); }
.t7sd .t7sd-nums b.t7sd-phys { padding-top: 10px; font-size: 20px; line-height: 26px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7sd .t7sd-nums small { font-family: var(--c45-v2-font-sans); font-size: var(--sh-fs-md); font-weight: 500; color: var(--c45-v2-text-secondary); }
.t7sd .t7sd-bad { margin: 0; font-size: var(--sh-fs-sm); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-danger); }
.t7sd .t7sd-herofoot { display: flex; justify-content: space-between; align-items: center; gap: 8px; padding-top: 10px; border-top: 1px solid var(--c45-v2-border-default); font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7sd .t7sd-block { margin-top: 16px; }
.t7sd .t7sd-sec { display: flex; justify-content: space-between; margin: 20px 4px 8px; font-size: var(--sh-fs-sm); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7sd .t7sd-sec span { font-weight: 500; }
.t7sd .t7sd-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7sd .t7sd-group--gap { margin-top: 20px; }
.t7sd .t7sd-row, .t7sd .t7sd-kv { position: relative; display: flex; align-items: center; gap: 12px; min-height: 48px; padding: 10px 8px 10px 16px; }
.t7sd .t7sd-row { cursor: pointer; }
.t7sd .t7sd-kv { justify-content: space-between; padding-right: 16px; font-size: var(--sh-fs-md); }
.t7sd .t7sd-kv span { color: var(--c45-v2-text-secondary); }
.t7sd .t7sd-kv b { font-weight: 600; color: var(--c45-v2-text-primary); }
.t7sd .t7sd-kv b.t7sd-muted { color: var(--c45-v2-text-muted); }
.t7sd :is(.t7sd-row, .t7sd-kv) + :is(.t7sd-row, .t7sd-kv)::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7sd .t7sd-txt { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t7sd .t7sd-txt b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7sd .t7sd-txt span { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7sd .t7sd-txt b.t7sd-link { color: var(--c45-v2-text-brand); }
.t7sd .t7sd-txt em { font-size: var(--sh-fs-xs); line-height: 16px; }
.t7sd .t7sd-t--warning { font-style: normal; font-weight: 600; color: var(--c45-v2-text-warning); }
.t7sd .t7sd-t--danger { font-style: normal; font-weight: 600; color: var(--c45-v2-text-danger); }
.t7sd .t7sd-val { font-size: 15px; font-weight: 700; }
.t7sd .t7sd-chev { display: grid; color: var(--c45-v2-icon-muted); font-size: 18px; }
.t7sd .t7sd-ico { flex: 0 0 32px; display: grid; place-items: center; height: 32px; border-radius: 8px; background: var(--c45-v2-surface-brand); color: var(--c45-v2-action-primary-default); font-size: 18px; }
.t7sd .t7sd-note { margin: 8px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }

/* ---------------------------------------------------------------- SCR-003 sheet Lô iPhone (chốt Impeccable Live 2026-12-04, PA3 "Thước thời gian tới hạn") */
.t7lt .t7lt-head { display: flex; justify-content: space-between; gap: 12px; padding: 4px 16px 12px; }
.t7lt .t7lt-head h2 { margin: 0; font-size: 20px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7lt .t7lt-head p { margin: 2px 0 0; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7lt .t7lt-x { flex: 0 0 36px; display: grid; place-items: center; width: 36px; height: 36px; margin: -4px -8px 0 0; padding: 0; border: 0; border-radius: 50%; background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-secondary); font-size: 18px; cursor: pointer; }
.t7lt .t7lt-time { display: flex; flex-direction: column; gap: 8px; margin: 0 16px; padding: 14px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; }
.t7lt .t7lt-top { display: flex; justify-content: space-between; align-items: center; }
.t7lt .t7lt-top b { font-size: 20px; line-height: 26px; font-weight: 700; }
.t7lt .t7lt-t--ok { color: var(--c45-v2-text-success); }
.t7lt .t7lt-t--warning { color: var(--c45-v2-text-warning); }
.t7lt .t7lt-t--danger { color: var(--c45-v2-text-danger); }
.t7lt .t7lt-track { position: relative; display: flex; gap: 2px; height: 8px; }
.t7lt .t7lt-track i { border-radius: 4px; }
.t7lt .t7lt-ok { flex: 2; background: var(--c45-v2-primary-200); }
.t7lt .t7lt-near { flex: 1; background: var(--c45-v2-warning-300); }
.t7lt .t7lt-exp { flex: 1; background: var(--c45-v2-danger-500); }
.t7lt .t7lt-track em { position: absolute; top: -4px; bottom: -4px; width: 3px; margin-left: -1.5px; border-radius: 2px; background: var(--c45-v2-text-primary); }
.t7lt .t7lt-axis { white-space: nowrap; display: grid; grid-template-columns: 2fr 1fr 1fr; font-size: 11px; line-height: 14px; color: var(--c45-v2-text-secondary); }
.t7lt .t7lt-axis span:last-child { text-align: right; }
.t7lt .t7lt-axis.is-expired span:last-child { text-align: left; }
.t7lt .t7lt-time p { margin: 2px 0 0; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7lt .t7lt-kv { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; padding: 16px; }
.t7lt .t7lt-kv span { display: block; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7lt .t7lt-kv b { font-size: 20px; line-height: 28px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7lt .t7lt-kv b.is-zero { color: var(--c45-v2-text-danger); }
.t7lt .t7lt-actions { padding: 0 16px 8px; }

/* ---------------------------------------------------------------- Sheet Lịch sử giá vốn iPhone (chốt Impeccable Live 2026-12-04, PA2 "Danh sách nhóm iOS") */
.t7cv-m.t7-sheet { background: var(--c45-v2-surface-canvas); }
.t7cv-m .t7cv-mhead { display: flex; justify-content: space-between; gap: 12px; padding: 4px 16px 12px; }
.t7cv-m .t7cv-mhead h2 { margin: 0; font-size: 20px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7cv-m .t7cv-mhead p { margin: 2px 0 0; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7cv-m .t7cv-x { flex: 0 0 36px; display: grid; place-items: center; width: 36px; height: 36px; margin: -4px -8px 0 0; padding: 0; border: 0; border-radius: 50%; background: var(--c45-v2-neutral-200); color: var(--c45-v2-text-secondary); font-size: 18px; cursor: pointer; }
.t7cv-m .t7cv-mbody { min-height: 0; overflow: auto; padding: 0 16px 8px; }
.t7cv-m .t7cv-mgroup { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7cv-m .t7cv-mpad { padding: 16px; }
.t7cv-m .t7cv-mempty { display: flex; flex-direction: column; gap: 4px; padding: 16px; }
.t7cv-m .t7cv-mempty b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7cv-m .t7cv-mempty span { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7cv-m .t7cv-mgroup li { position: relative; display: flex; align-items: center; gap: 10px; min-height: 56px; padding: 10px 8px 10px 16px; cursor: pointer; }
.t7cv-m .t7cv-mgroup li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7cv-m .t7cv-mtxt { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t7cv-m .t7cv-mtxt b { display: flex; align-items: center; gap: 6px; font-size: 15px; line-height: 20px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7cv-m .t7cv-mtxt > span { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7cv-m .t7cv-mdelta { display: flex; flex-direction: column; align-items: flex-end; }
.t7cv-m .t7cv-mdelta b { font-size: var(--sh-fs-sm); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7cv-m .t7cv-mdelta small { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7cv-m .t7cv-mfirst { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7cv-m .t7cv-mchev { display: grid; color: var(--c45-v2-icon-muted); font-size: 18px; }
.t7cv-m .t7cv-mnote { display: flex; gap: 6px; margin: 10px 4px 4px; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7cv-m .t7cv-mnote svg { flex: 0 0 14px; margin-top: 1px; font-size: 14px; }

/* ---------------------------------------------------------------- P5 So sánh nhà cung cấp iPhone (chốt Impeccable Live 2026-12-04, PA2 "Thanh so giá") */
.t7scm { padding: 12px 16px 32px; }
.t7scm .t7scm-cap { margin: 0 4px 8px; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7scm .t7scm-stack { display: flex; flex-direction: column; gap: 8px; }
.t7scm .t7scm-card { display: flex; flex-direction: column; gap: 6px; padding: 12px 14px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); }
.t7scm .t7scm-card.is-sys { background: transparent; border-style: dashed; border-color: var(--c45-v2-border-strong); }
.t7scm .t7scm-top { display: flex; justify-content: space-between; align-items: flex-start; gap: 8px; }
.t7scm .t7scm-top > b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7scm .t7scm-bar { display: flex; align-items: center; gap: 8px; }
.t7scm .t7scm-bar i { height: 10px; border-radius: 5px; background: var(--c45-v2-neutral-300); }
.t7scm .t7scm-bar i.is-best { background: var(--c45-v2-action-primary-default); }
.t7scm .t7scm-bar b { flex: 0 0 auto; font-size: 15px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7scm .t7scm-meta { display: flex; justify-content: space-between; gap: 8px; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7scm .t7scm-off { display: flex; flex-direction: column; gap: 6px; margin-top: 4px; padding: 10px 12px; border-radius: 10px; background: var(--c45-v2-surface-canvas); }
.t7scm .t7scm-off[role="button"] { cursor: pointer; }
.t7scm .t7scm-off--line { flex-direction: row; align-items: center; justify-content: space-between; gap: 8px; padding: 6px 6px 6px 12px; }
.t7scm .t7scm-off small { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7scm .t7scm-off .t7-linkbtn { display: inline-flex; align-items: center; gap: 4px; margin: -8px 0; white-space: nowrap; font-size: var(--sh-fs-xs); }
.t7scm .t7scm-offt { display: flex; justify-content: space-between; align-items: center; gap: 8px; }
.t7scm .t7scm-offt b { font-size: var(--sh-fs-sm); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7scm .t7scm-prog { display: flex; align-items: center; gap: 8px; }
.t7scm .t7scm-prog i { flex: 1; height: 6px; border-radius: 3px; background: var(--c45-v2-neutral-200); overflow: hidden; }
.t7scm .t7scm-prog i b { display: block; height: 100%; background: var(--c45-v2-action-primary-default); }
.t7scm .t7scm-prog small { font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); }
.t7scm .t7scm-note { display: flex; gap: 6px; margin: 12px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7scm .t7scm-note svg { flex: 0 0 14px; margin-top: 1px; font-size: 14px; }
```
