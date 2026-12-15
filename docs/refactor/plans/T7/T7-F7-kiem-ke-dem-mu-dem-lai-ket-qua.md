# T7-F7 Kiểm kê: Đếm mù (SCR-044) + Chênh lệch và đếm lại (SCR-045) + Kết quả (SCR-047, web hộp 960 "Biên bản kiểm kê") — Implementation Plan

> Phase: 10-8 (Theme 7 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-14, theo mặc định D1–D3) | Làm ✅ | Review ✅ (2026-12-15, lần 2)
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 7 (Kho & Giá vốn)" ("Rà luồng 2026-12-06": bỏ phân vai trò; Đếm mù → Đếm lại → Kết quả là **một mạch** KK-261201-01); [T7-F1](T7-F1-khung-kho-ton-kho.md) "Thiết kế chung cho T7-F1…F12" + Global Constraints; [T7-F2](T7-F2-chi-tiet-ton.md) (`InventorySubroutePage`), [T7-F4](T7-F4-nhan-hang-danh-sach-phieu.md) (hộp 960 `ReceiptDialogFrame`, kết quả web = toast + hộp `ReceiptResultPage`, PDF `receipt_pdf.dart`), [T7-F5](T7-F5-lap-phieu-nhan.md) (`InventoryFlowPage`, `InventoryFlowSteps`, `InventoryFlowFooter`, `ReceiptBottomBar`, `ReceiptWhy`), [T7-F6](T7-F6-kiem-ke-danh-sach-tao.md) (tab Kiểm kê, `stocktakeOpenedLabel`, mẫu `t7f6_samples.dart`) — áp nguyên.
> **Phụ thuộc:** làm sau F1–F6 (2026-12-14 cả sáu đã làm + review). Dùng: `warehouseUsesWebLayout`, `WarehouseWebCard`, `WarehouseWebSearchField`, `WarehouseSegmented` (`presentation/hub/`), `InventoryFlowPage` / `InventoryFlowSteps` / `InventoryFlowFooter` (`patterns/inventory_flow_page.dart`), `InventorySubroutePage` / `InventorySubrouteScope`, `showInventoryTopToast`, `InventoryDropdownField` / `InventoryDropdownPanel` / `InventoryDropdownRow`, `InventoryDashedBorderPainter`, `InventoryStale`, `InventoryEmpty`, `InventoryLoading` (`patterns/`), `ReceiptDialogFrame` / `ReceiptCenterMessage` (`goods_receipt/receipt_dialog_frame.dart`), `ReceiptPaperHead` / `ReceiptDashedDividerPainter` (`goods_receipt/receipt_cost_table.dart`), `ReceiptBottomBar` / `ReceiptWhy` (`goods_receipt/widgets/receipt_mobile_blocks.dart`), `ReceiptPdfRunner` (`goods_receipt/receipt_pdf_runner.dart`), `showStocktakeConfirmSheet`, `showStocktakeUnexpectedSheet`, `stocktakeStatusBadge`, `stocktakeRouteFor`, `varianceLabel`, `defaultLossReason`, `parseStocktakeCount` (`stocktake/`), `stocktakeOpenedLabel` (F6 `logic/stocktake/stocktake_list_view.dart`).
> **Không thuộc F7:** "Mở phiếu gốc" từ chi tiết biến động (F11 — sẽ mở route `/warehouse/stocktakes/:id/result` của F7). Danh sách + tạo phiên (F6) chỉ sửa đúng chỗ ghi ở Q2.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** Web (≥ 1024) Đếm mù và Đếm lại là **bước 2 / bước 3** của trang toàn màn kiểm kê "‹ Kho · Kiểm kê" (thanh 4 bước như F6), mỗi bước **một thẻ**: đầu thẻ (tiến độ "3/10 mặt hàng đã đếm" + thanh / "2 mặt hàng lệch · 8 khớp sổ") + câu ⓘ; hàng công cụ nhóm nút viên lọc (+ ô tìm / quét ở Đếm mù) + gợi ý "Enter sang dòng tiếp"; bảng gõ số liền (dòng đang gõ nền xanh; Đếm mù có cột #, hàng cuối là ô "Thêm hàng thực tế" thả xuống mở lên trên; Đếm lại có Theo sổ · Đếm đầu · Chênh lệch · ô Đếm lại + "Vẫn n" · chip Lý do); chân dính "Hủy phiên" đỏ trái · lý do chặn · nút chính → hộp xác nhận. Ghi nhận / huỷ xong web **không có trang kết quả**: về tab Kiểm kê (phiên sang "Đã kết thúc", số tab giảm), toast giữa phía trên, hộp 960 "Biên bản kiểm kê" (đầu biên bản 4 cột, bảng "Điều chỉnh vào tồn kho", "n mặt hàng khớp sổ" | tổng "Giá trị điều chỉnh"; khớp sổ / đã huỷ = khung báo); "Xem kết quả" / "Xem" ở bảng mở **cùng hộp, không toast**. iPhone: Đếm mù "Danh sách đếm nhanh" (dải trắng cố định: thước + n/N, ô tìm, phân đoạn Chưa đếm | Đã đếm | Tất cả; nhóm dòng + ô số 112; "+ Thêm hàng thực tế" viền đứt; ⋯ chứa "Hủy phiên"), Đếm lại "Bảng đối chiếu" (dải 3 ô, mỗi mặt hàng một thẻ 3 cột số + "Vẫn n" + phân đoạn Lý do; sheet "Mặt hàng khớp" nền canvas), Kết quả "Biên lai" (✓ / !, giá trị điều chỉnh lớn, đường cắt, "Tồn kho đã đổi" theo **lô**, chân tờ, đáy Về kiểm kê | Xem tồn kho). Đúng prototype Theme 7 đã chốt; sửa các lỗi dữ liệu / logic làm màn hiện sai (mục "Bằng chứng").

**Architecture:** Route `:sessionId/count`, `:sessionId/recount` giữ `builder` (trang trên tab, như `new` của F6); `StocktakeCountPage` / `StocktakeRecountPage` giữ cubit + controller ô số (`Map<lineId, TextEditingController>` + `FocusNode` ở `State`, đổi khổ không mất chữ), rẽ `warehouseUsesWebLayout` → `*Wide` (trong `InventoryFlowPage`) / `*Narrow`. Route `:sessionId/result` đổi `builder` → `pageBuilder: InventorySubroutePage(maxWidth: 960, topInset: 88)` (khuôn F4 `warehouse.receipts.result`, **bỏ** redirect): web = hộp trên tab Kiểm kê, iPhone = trang biên lai; toast chỉ khi `extra is StocktakeFinished` (nộp / ghi nhận / huỷ vừa xong). Danh sách + khung Kho tải lại khi ngăn xếp route đổi (`InventoryRouterRefresh`, Q2) để bảng sau hộp đã đúng. Không đổi SQL.

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system`, `printing` / `pdf` (như F4).

**Nguồn hình:** `specs/themes/theme-07/03.design/prototype/html/app/{stocktake-count-web.js (webStocktakeCountPage), stocktake-recount-web.js (webStocktakeRecountPage), stocktake-result-web.js (webStocktakeResult), stocktake.js:187-213 (mobileStocktakeCount), :214-245 (stocktakeCountPage — chỉ các ca iPhone khung cũ), :247-248 (unexpectedSheet), :250-271 (mobileStocktakeRecount), :272-286 (stocktakeRecountPage — chỉ lock-lost iPhone), :288-298 (mobileMatchedSheet), :300-326 (mobileStocktakeResult), :180-185 (confirmSheet), stocktake-new-web.js:11-15 (stocktakeSteps, stocktakeFlowPage), main.js:137-153}`, `styles/t7.css`. **Không** dựng theo nhánh web cũ trong `stocktake.js` (`stocktakeCountPage` web `:230-245`, `stocktakeRecountPage` web `:279-286`, `stocktakeResultPage` web `:327-346` — `VPageScaffold` + `K7Table` / `K4ResultPage`), không theo `SCR-044.md` / `SCR-045.md` / `SCR-047.md` chỗ khác prototype (vd. tình trạng hàng thực tế Bán được | Cách ly | Hỏng, "Hủy phiên" cuối nội dung — prototype chốt sau) và không theo các câu "Flutter: …" trong `cases.js`. Riêng các ca iPhone `loading` / `error` / `lock-lost` / `conflict` của Đếm mù và `lock-lost` của Đếm lại, prototype **vẽ bằng khung cũ** `page()` (`stocktake.js:216-221, 276`) — đó là bản chốt cho iPhone ở các ca này.

## Bằng chứng (đọc 2026-12-14)

| # | Chỗ | Thấy | Hậu quả nếu không sửa |
|---|---|---|---|
| B1 | `stocktake_result_page.dart:181-189` | "Tồn kho đã đổi" lấy `session.stockChanges` — `stock_changes` của `_post_movements` gộp **theo sản phẩm** | Tylosin 2 lô (TY2408 11, TY2511 3) hiện "Tylosin 20% 14 → 13 lọ"; prototype "Tylosin 20% · Lô TY2408 · 11 → 10 lọ" + badge "Thiếu 1 lọ" (`stocktake.js:317-320`). Sửa: lấy từ **dòng** `adjustQty ≠ 0`: trước = `bookQty` (= `book_qty_at_commit`, `20261116001:719-722`), sau = `bookQty + adjustQty` (Q3) |
| B2 | `stocktake_recount_cubit.dart:58-63, 139-143` | Lý do chỉ có cho dòng **lần đếm đầu** thiếu (`line.variance < 0`); server xét thiếu theo **đếm lại − sổ** (`submit_stocktake_recount:1576-1590`, thiếu mà không gửi lý do → `coalesce(..., 'LOSS')`) | Đếm đầu thừa, đếm lại thiếu → app không hỏi lý do, server tự ghi "Thất thoát" (sai khi hàng hỏng / hết hạn); đếm đầu thiếu, đếm lại = sổ → app vẫn bắt chọn lý do vô nghĩa. **Sửa kèm** (Q5) |
| B3 | `stocktake_count_cubit.dart:368-383` `_computeVisibleIds` | Giữ thứ tự `session.lines` ⇒ hàng thực tế vừa thêm nằm **cuối** | Prototype hai khổ đặt hàng thực tế **lên đầu** (`stocktake-count-web.js:36`, `stocktake.js:228`) — người đếm vừa thêm phải cuộn xuống tìm (Q4) |
| B4 | `stocktake_routes.dart:93-104` + `stocktake_result_page.dart` | Kết quả là trang `K4ResultPage` riêng ở mọi khổ; nộp / huỷ xong `context.go(.../result)` | Web prototype không có trang kết quả: tab Kiểm kê + toast + hộp 960 biên bản (`main.js:152-153`, `stocktake-result-web.js:2-5`) (Q1, Q12) |
| B5 | `stocktake_list_page.dart:78-88`, `warehouse_web_frame.dart:43-49` | Danh sách / số tab chỉ tải lại khi route của nó trở lại `isCurrent` | Ghi nhận xong `go('/warehouse/stocktakes/<id>/result')`: route tab **không** thành `isCurrent` (hộp đè lên) ⇒ sau hộp vẫn thấy KK-261201-01 "Đang đếm" ở nhóm "Cần làm", tab "Kiểm kê 2" (Q2) |
| B6 | `inventory_top_toast.dart:44` | `VToast(type: VToastType.success)` cứng | Huỷ phiên cần toast vàng "Đã hủy phiên … · không tạo điều chỉnh" (`stocktake-result-web.js:27, 56`) (Q7b) |
| B7 | `receipt_dialog_frame.dart:124` `ReceiptCenterMessage({danger})` | Chỉ tông thương hiệu / đỏ | Đếm mù / Đếm lại web ca `lock-lost` (`lock`), `conflict` (`alert`) dùng ô icon **vàng** `.t7hw-ic--warn` (`t7.css:547`) (Q7e) |
| B8 | prototype `stocktake-result-web.js:36-37` + `stocktake-web.js:29` | Ca `adjusted` đổi s1 thành `completed` nhưng khung `kho(...)` giữ số tab "Kiểm kê 2" | Ảnh sau hộp sai luật "số tab = số phiên dở" (rà luồng 2026-12-06) — phải là 1. **Sửa kèm** prototype (Task 0 Step 4) |
| B9 | `stocktake_count_page.dart` / `stocktake_recount_page.dart` | `VPageScaffold` + `K7Table` (web) / `StocktakeLineCard`, `StocktakeRecountCard` (iPhone), chip lọc `K7FilterChips`, "Thêm hàng thực tế" / "Hủy phiên" là nút cuối nội dung; phụ đề "mã · phạm vi · người đếm" | Viết lại hai khổ (Q8–Q11, Q13–Q15) |
| B10 | `stocktake_count_cubit.dart:239-260`, `stocktake_recount_cubit.dart:162-183` | Lỗi nộp hiện `inventoryErrorMessage(...)` | Prototype hai khổ: "Không nộp được kết quả. Vui lòng thử lại." / "Không ghi nhận được. Vui lòng thử lại." ⇒ dùng câu này khi lỗi mạng, lỗi khác giữ thông điệp server (khuôn F6 Q12) |
| B11 | `stocktake_golden_test.dart` | Chỉ còn SCR-044/045/047 (F6 đã bỏ 042/043), ảnh ở `img/G5-5/` | F7 thay ba màn ⇒ xoá cả test + thư mục ảnh (Q17) |
| B12 | `_post_movements` (`20261110001_inventory_core.sql:678-690`) | `COUNT_LOSS` / `WRITE_OFF` ghi `amount_vnd` **âm**, `COUNT_GAIN` dương ⇒ `adjust_value_vnd`, `adjustment_value_vnd` đã có dấu | **Không phải lỗi** — ghi lại để không ai "sửa dấu" ở app. Định dạng theo prototype (Q3) |

## Cần người dùng duyệt

| # | Câu hỏi | Mặc định Claude chọn | Phương án khác |
|---|---|---|---|
| D1 | **Web "Thêm hàng thực tế" với sản phẩm theo lô** — prototype web chỉ vẽ thả xuống tên sản phẩm (`stocktake-count-web.js:45`), sheet cũ có bước chọn lô sẵn có / lô mới + HSD | Chọn ở thả xuống: SP **không theo lô** → thêm ngay (dòng mới lên đầu bảng, focus ô số); SP **theo lô** → hộp 480 "Thêm hàng thực tế" (`showStocktakeUnexpectedSheet(initialProduct: …)`, web = hộp) mở **sẵn bước lô** của sheet cũ | (b) Web bỏ thả xuống: bấm ô thêm mở hộp sheet cũ đủ 2 bước (lệch ảnh `unexpected-sheet-1280`) |
| D2 | **"In biên bản"** (hộp kết quả web) | Dựng PDF biên bản riêng `stocktake_pdf.dart` (khổ A4: đầu biên bản + bảng điều chỉnh + tổng; khớp / huỷ = câu báo) bằng font của F4 (tách `loadInventoryPdfFonts`), in qua `ReceiptPdfRunner.print` — như F4 D1 | (b) Ẩn nút "In biên bản" tới khi có yêu cầu |
| D3 | **Bảng Đếm lại web ở cửa sổ 1024** — 6 cột cố định đo ở 1280 (Lô 116 + Theo sổ 90 + Đếm đầu 96 + Chênh lệch 140 + Đếm lại 195 + Lý do 279 = 916 px; ô số + "Vẫn n" và chip không xuống dòng) ⇒ cửa sổ 1024 (thẻ ≈ 800–880 px) tràn ≈ 150–250 px. Cùng vấn đề F5 bước 2 đang chờ chọn (a / b / c) | Thẻ giữ rộng theo cửa sổ; **bảng cuộn ngang** (`SingleChildScrollView` ngang, bảng rộng tối thiểu = 1054 — thẻ ở 1280), đầu thẻ / hàng công cụ / chân không cuộn; ≥ 1280 không có thanh cuộn. Chọn như F5 khi người dùng chốt F5 | (b) Dưới 1280: "Vẫn n" xuống dưới ô số, chip lý do được xuống dòng (cột Đếm lại 140, Lý do 160) · (c) Cột Lý do thành ô thả xuống một dòng |

---

## Global Constraints

Áp nguyên Global Constraints của T7-F1 và phần thêm của F2–F6 (chữ nguyên văn, màu `context.vColors`, cỡ chữ ra đúng số + comment dòng CSS, rule CSS không `font-weight` = w400, `<b>` không rule = w700, số mono `VTypography.monoFontFamily` + `tabularFigures`, ranh giới feature, test sửa file nào chạy cả file, golden viền `foreground`, review tự mở từng cặp ảnh). Thêm:

- Token CSS ↔ Flutter như F6 (`--sh-fs-xs/sm/md` = 12/13/14; `--c45-v2-surface-subtle` = `VColors.neutral200`; `--c45-v2-neutral-150` = `VColors.neutral150`; `--c45-v2-neutral-50` = `VColors.neutral50`; `--c45-v2-text-info` = `info`; `--c45-v2-icon-warning` / `--c45-v2-text-warning` = `warning`; `--c45-v2-text-inverse` = `surface`; `--c45-v2-shadow-1` = `0 2px 8px rgba(14,17,22,.04)`). Icon prototype → DS: `plus` = `VIcons.add`, `alert` = `VIcons.warning`, `checkCircle` = `VIcons.success`, `eye` = `VIcons.visibility`, `moreVert`, `lock`, `arrowRight`, `chevronRight`, `info`, `check`, `close`, `search`, `error` giữ tên.
- **Không đổi SQL / RPC** (dữ liệu đủ: `get_stocktake_session` trả `draft_qty`, `first_qty`, `recount_qty`, `book_qty`, `adjust_qty`, `adjust_value_vnd`, `completed_by_name`, `cancel_reason`…). Không sửa `core/router/app_router.dart`, `store_shell.dart`.
- Sửa widget dùng chung (Q7) thì chạy lại **không** `--update-goldens`: `test/features/inventory/presentation/golden/t7f1_golden_test.dart` … `t7f6_golden_test.dart` (6 file, `ls` 2026-12-14; F2 có sheet Lịch sử giá vốn — Q7g), `presentation/patterns/*`, `presentation/goods_receipt/*`, `presentation/costing/*` — ảnh cũ không đổi.

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | **Route + điều hướng** (`stocktake_routes.dart`): (a) `:sessionId/count`, `:sessionId/recount` giữ `builder`; callback đổi thành `onNavigate(String id, StocktakeStatus status, {bool finished = false})`: `counting`/`recount` → `go(stocktakeRouteFor(...))`; `completed`/`cancelled` → `go('/warehouse/stocktakes/$id/result', extra: finished ? const StocktakeFinished() : null)`. (b) `:sessionId/result` → `pageBuilder: InventorySubroutePage<void>(key: state.pageKey, name: 'warehouse.stocktakes.result', maxWidth: 960, background: context.vColors.background, topInset: 88 /* t7.css:1305 */, child: StocktakeResultPage(sessionId, finished: state.extra is StocktakeFinished, ...))` — **không** redirect (mở thẳng từ bảng / F11 được). `class StocktakeFinished { const StocktakeFinished(); }` ở `logic/stocktake/stocktake_result_view.dart`. (c) Cubit: `navigatedStatus` + `navigatedFinished` (true chỉ khi nộp / ghi nhận / huỷ **của mình** vừa xong; `load()` gặp phiên đã sang bước khác → false). (d) Thoát: web crumb "‹ Kho · Kiểm kê" → `go('/warehouse/stocktakes')`; iPhone ← → `canPop ? pop : go('/warehouse/stocktakes')` (giữ `backToList`); `lock-lost` "Về kiểm kê" → `go('/warehouse/stocktakes')`; `conflict` "Tải lại" → `go(stocktakeRouteFor(id, stateChangeStatus))` (giữ). Kết quả: × / "Đóng" (web) → `canPop ? pop : go('/warehouse/stocktakes')`; × / "Về kiểm kê" (iPhone) → `go('/warehouse/stocktakes')`; "Xem tồn kho" → `go('/warehouse/stock')`. (e) Danh sách F6 `onOpen` giữ `push(stocktakeRouteFor(...))` — kết quả mở hộp **không** toast | B4, `main.js:152-153` |
| Q2 | **Tải lại sau hộp** (B5): `patterns/inventory_router_refresh.dart` — `mixin InventoryRouterRefresh<T extends StatefulWidget> on State<T>`: ở `didChangeDependencies` lấy `GoRouter.maybeOf(context)?.routerDelegate`, `addListener`; mỗi lần `currentConfiguration.uri` **khác** lần trước → gọi `onRouteStackChanged()`; `dispose` bỏ nghe. Dùng ở `_StocktakeListViewState` (→ `StocktakeListCubit.load()` — không phát `loading` khi đã có dữ liệu, F6 Q3) và `WarehouseWebFrame` (→ `_cubit.refresh()`). Giữ logic `isCurrent` cũ (test không router vẫn chạy). **Mặc định Claude chọn** (không sửa `app_router.dart` để gắn `RouteObserver`) | B5 |
| Q3 | **Hàm thuần kết quả** (`logic/stocktake/stocktake_result_view.dart`, mới): `enum StocktakeOutcome { adjusted, matched, cancelled }` (`cancelled` theo `status`; `completed` + có dòng `adjustQty ≠ 0` → `adjusted`, không → `matched`); `List<StocktakeLine> stocktakeAdjustedLines(s)` (giữ thứ tự dòng); `int stocktakeCountedAtCancel(s)` = `firstSubmittedAt == null ? lines.where(draftQty != null).length : lines.length` (như F6 Q1); `({String text, VToastType type}) stocktakeResultToast(s)` — adjusted "Đã ghi nhận kiểm kê <mã> · tồn kho đã điều chỉnh" success; matched "Đã hoàn tất kiểm kê <mã> · khớp sổ, không điều chỉnh" success; cancelled "Đã hủy phiên <mã> · không tạo điều chỉnh" warning (`stocktake-result-web.js:17, 22, 27`); `String stocktakeDialogSubtitle(s)` — adjusted "<phạm vi> · <lý do> · ghi nhận <dd/MM/yyyy HH:mm>"; matched "<phạm vi> · hoàn tất <…>"; cancelled "<phạm vi> · hủy <…>" (giờ máy; `:17, 22, 27`); `List<(String, String, bool)> stocktakeWebFacts(s, {required DateTime now})` — adjusted Phạm vi · Người đếm · Mở lúc (mono) · Ghi nhận (`completedByName ?? '—'`) · Lý do · Ghi nhận lúc (mono); matched Phạm vi · Người đếm · Mở lúc · Hoàn tất lúc; cancelled Phạm vi · Người đếm · Mở lúc · Đã đếm "<c>/<n> mặt hàng" · Lý do hủy (`cancelReason` rỗng → '—') · Hủy lúc (giờ dạng `stocktakeOpenedLabel` F6: `dd/MM HH:mm`, khác năm thêm năm; `:18, 23, 28`); `({String title, String desc}) stocktakeMobileHead(o)` ("Đã hoàn tất kiểm kê" / "Điều chỉnh chênh lệch đã được ghi vào tồn kho." · "Đã hoàn tất kiểm kê" / "Kết quả thực tế khớp số sổ. Không cần tạo điều chỉnh." · "Đã hủy phiên" / "Không tạo điều chỉnh. Lịch sử đếm được giữ."); `List<(String, String, bool)> stocktakeMobileMeta(s)` (adjusted Phiên (mono) · Phạm vi · Người ghi nhận · Ghi nhận lúc; matched Phiên · Phạm vi · Hoàn tất lúc; cancelled Phiên · Phạm vi · Lý do · Thời điểm — giờ `dd/MM/yyyy HH:mm`; `stocktake.js:312-316`); `String stocktakeMobileAdjSummary(s)` → "<n> dòng · Thiếu <a> · thừa <b> mặt hàng"; `List<({StocktakeLine line, num before, num after})> stocktakeStockChanges(s)` (B1); `String stocktakeLossReasonLabel(StocktakeLossReason?)` → Thất thoát / Hỏng / Hết hạn / '—'; **tiền**: `String stocktakeWebMoney(int? v, {bool unit = false})` → `null` → '—'; âm "−" (U+2212) + `195.500` (+ " đ" khi `unit`), dương "+…" (**Mặc định Claude chọn** — prototype chỉ có số âm); `String stocktakeMobileMoney(int? v)` → "-265.500đ" (gạch nối ASCII, không cách — nguyên văn `stocktake.js:318`), dương "+…đ", `null` → '—'. Tổng = `adjustmentValueVnd` (đã có dấu, B12) | `stocktake-result-web.js`, `stocktake.js:300-326` |
| Q4 | **Đếm mù — hàm thuần + cubit** (`logic/stocktake/stocktake_count_view.dart`, mới): `String stocktakeCountTitle(StocktakeSession? s)` → "Đếm mù · <mã>" / "Đếm mù" (đang tải, lỗi tải); `String stocktakeCountMobileSubtitle(s)` → "<mã> · <phạm vi>" (`stocktake.js:194`, B9); `String stocktakeLineIndexLabel(s, line)` → hàng thực tế "+", khác = thứ tự trong các dòng **không phải** hàng thực tế + 1 (`stocktake-count-web.js:39`); `String stocktakeLotText(line)` → "Lô <mã>" / "Không theo lô" (iPhone) và ô Lô web: mã mono hoặc "Không theo lô" `textMuted`; `StocktakeLotState stocktakeLotState(line)` → `unexpected` (badge info "Hàng thực tế") / `expired` (badge danger "Hết hạn") / `sellable` (chữ "Bán được" `textMuted`) (`:15`); `String? stocktakeNextFocus(List<String> visibleIds, Map<String,String> inputs, String currentId)` → dòng hiện sau `currentId` có ô **trống** (SCR-044.md:36 "Enter → ô của mặt hàng chưa đếm kế tiếp"), không có → null; `String stocktakeCountSubmitError({required bool network, required String message})` → mạng "Không nộp được kết quả. Vui lòng thử lại." / khác `message` (B10). **Cubit** (`stocktake_count_cubit.dart`): `_computeVisibleIds` đặt dòng `isUnexpected` lên **đầu** (theo thứ tự thêm), rồi các dòng khác theo `line_no` (B3); giữ "gõ số không dựng lại danh sách lọc" (`setCount` không tính lại `visibleLineIds`); `addUnexpected` thêm id mới vào `visibleLineIds` ở **đầu** (mọi bộ lọc, kể cả "Đã đếm"); `submitErrorIsNetwork`; `navigatedFinished` (Q1c). Giữ: lưu nháp 400 ms, khoá idempotency nộp / huỷ, `_handleStateChanged` (lock-lost / conflict), `fetchUnexpectedOptions` | B3, B10, `stocktake-count-web.js`, `stocktake.js:187-229` |
| Q5 | **Đếm lại — hàm thuần + cubit** (`logic/stocktake/stocktake_recount_view.dart`, mới): `enum StocktakeRecountFilter { varianceOnly('Cần đếm lại'), matched('Khớp'), all('Tất cả') }` (web; iPhone luôn `varianceOnly`, "Khớp" mở sheet); `bool stocktakeNeedsReason(StocktakeLine line, String rawInput)` → `parse(rawInput)` có số → `số < bookQty`; ô trống → `(line.variance ?? 0) < 0` (B2 — khớp luật server); `String stocktakeKeepLabel(line, {required bool web})` → web "Vẫn <firstQty>" (`stocktake-recount-web.js:39`), iPhone "Vẫn <formatStockQuantity(firstQty, uom)>" ("Vẫn 39 hộp", `stocktake.js:264`); `String stocktakeQtyUom(num n, String uom)` → "41 hộp" (`:15` `q`); `String stocktakeRecountSubmitError({network, message})` → "Không ghi nhận được. Vui lòng thử lại." / `message`. **Cubit**: thêm `filter` + `setFilter` (web); `setCount` khi dòng **chuyển sang cần lý do** mà chưa có trong `reasons` → đặt `defaultLossReason(line)`; `submitRecount` gửi `lossReason` khi `stocktakeNeedsReason(line, input)` (thay `line.variance < 0`), không thì `null`; `load` đặt `reasons` cho dòng `stocktakeNeedsReason(line, input ban đầu)`; `submitErrorIsNetwork`; `navigatedFinished`. Giữ `applySameAsFirst`, khoá idempotency, `_handleStateChanged` | B2, B10 |
| Q6 | **Kết quả — cubit** giữ `StocktakeResultCubit` (`load` → `ready` / `error`); thêm `errorIsNetwork` cho câu lỗi (mạng "Kiểm tra kết nối rồi thử lại.", khác `userMessage`) | — |
| Q7 | **Dùng chung (không chép):** (a) `InventoryFlowFooter` thêm `Widget? leading` — đặt **trước** chữ lý do (`.t7rn-foot > .t7cn-cancel { margin-right: auto }`, `:1331`); link "Hủy phiên" = `InventoryTextLink(label, danger: true)` 13/20 w600 `danger` (`.t7hw-link` `:544` + `.t7ln-del` `:1226`), con trỏ tay, `Semantics(button)`. (b) `showInventoryTopToast` thêm `VToastType type = VToastType.success` (B6). (c) `ReceiptPaperHead` thêm `String? caption` — dưới tiêu đề, mono 12 w400 `textSecondary` (`.t7ln4-top small`, `:1236`). (d) `InventoryDropdownField` thêm `bool openAbove = false` — `CompositedTransformFollower(targetAnchor: topLeft, followerAnchor: bottomLeft, offset: Offset(horizontalInset, -verticalGap))` (`.t7cn-addrow .t7ln4-dd { bottom: calc(100% - 8px); margin: 0 0 4px }`, `:1340`). (e) `ReceiptCenterMessage` thêm `bool warn = false` — ô icon 36 bo 8 nền `warningBg` icon `warning` 20 (`.t7hw-ic--warn`, `:546-547`) (B7). (f) **Mới** `patterns/inventory_slip.dart` `InventorySlip({required VIcons icon, bool warn = false, required String title, required String desc, Widget? amount, Widget? middle, required List<(String, String, bool)> meta})` + `InventorySlipAmount(label, value, caption)` + `InventorySlipCut` — tờ biên lai `.t7kq` (F8 SCR-077, F10 P4 sẽ dùng lại). (g) **Mới** `patterns/inventory_canvas_sheet.dart` `showInventoryCanvasSheet<T>({title, subtitle, child})` — khung sheet nền canvas, đầu 20/26 w700 + phụ 13/18, nút × tròn 36 `VColors.neutral200` (`.t7mm-head`, `.t7mm-x`, `:2013-2018`) tách từ `cost_versions_sheet.dart` (F2, `:14-130` — cùng số đo `:1695-1700`); `showCostVersionsSheet` đổi sang dùng, ảnh F2 không đổi. (h) `patterns/inventory_pdf_fonts.dart` `loadInventoryPdfFonts()` tách từ `receipt_pdf.dart:362` `_loadFonts` (D2). (i) Mới `patterns/inventory_text_link.dart` `InventoryTextLink({label, onTap, bool danger = false})` 13/20 w600 `textBrand` / `danger`, con trỏ tay, `Semantics(button)` (`.t7hw-link` `:544`) — grep 2026-12-14: feature `inventory` chưa có widget link dùng chung. Dùng cho "Hủy phiên" (Q7a), "Vẫn 39" (Q13) | B6, B7, F8/F10 |
| Q8 | **Web `StocktakeCountWide`** ← `webStocktakeCountPage`: `InventoryFlowPage(crumb: 'Kho · Kiểm kê', onCrumb: Q1d, title: stocktakeCountTitle, headTrailing: InventoryFlowSteps(labels: ['Tạo phiên','Đếm mù','Đếm lại','Ghi nhận'], current: 1), width: null /* .t7rn-wrap--wide */)`. Thân = **một** `WarehouseWebCard` (`.t7hw-card.t7cn1`) cắt góc: **(a) đầu thẻ** `.t7cn1-h` (đệm LTRB `20, 16, 20, 4`, `Row(spaceBetween, center, khe 24)`): trái `.t7cn1-p` `Row(center, khe 12)`: `Text.rich` mono "3" 24 w700 `textPrimary` + "/10" 16 **w700** `textSecondary` (`b small` kế thừa 700) · "mặt hàng đã đếm" 13 w400 `textSecondary` · thanh `.t7cn-bar` 180×8 bo 999 nền `VColors.neutral200` phần đầy `info` (`:1328`); phải `.t7ln-note` `Row(khe 6)` `VIcons.info` 16 + "Số theo sổ chỉ hiện sau khi nộp lần đếm đầu." 13/20 w400 `textSecondary`. **(b) hàng công cụ** `.t7k-tool` (đệm 12/16, `spaceBetween`, khe 16): trái `.t7sl-left` `Row(khe 12)`: `WarehouseSegmented` [("Chưa đếm", n), ("Đã đếm", n), ("Tất cả", n)] → `setFilter` + `WarehouseWebSearchField(width: 320, height: 40, hint: 'Tìm hoặc quét sản phẩm', kbd "/" khi rỗng, × 'Xóa tìm kiếm' khi có chữ)` (`.t7cn-search`, `:1330`); phải `.t7cn-kbd` 12 w400 `textSecondary`: phím "Enter" (đệm 1/6, viền 1 `borderDefault` bo 4, w600) + " sang dòng tiếp". Phím "/" (không đang gõ trong ô) → focus ô tìm. **(c) bảng** (tự dựng `Row`, khuôn `_StockTableRow` F1; không `K7Table`): đầu 40 nền `background`, vạch trên + dưới, 12/18 w700 `textSecondary`: "#" · "Sản phẩm" · "Lô" · "Tình trạng lô" · "Đếm được" (phải). Cột (đo `stocktake-count__partial-1280`, card 1054 — **Mặc định Claude chọn**, lệch ≤ 12 px ghi Kết quả): # **49** (đệm trái 20, mono 14 w400 `textSecondary`, `stocktakeLineIndexLabel`) · Sản phẩm `Expanded(flex: 351)` (tên 14 **w600** `textPrimary` + mã 12 w400 `textSecondary`, `.t7cn-t td > b`, `td small` `:1335`) · Lô `Expanded(flex: 193)` (mã mono 14 w400 / "Không theo lô" 14 `textMuted`) · Tình trạng lô `Expanded(flex: 289)` (`VBadge.small` info "Hàng thực tế" / danger "Hết hạn" / chữ "Bán được" 14 `textMuted`) · Đếm được **172** (canh phải, đệm phải 20 `:1336, 1344`): ô `.t7ln-in.t7cn-in` **140×36** đệm 0/10, viền 1 `borderInput` bo 8 nền `surface`, chữ mono 13 w400 `textPrimary` canh phải, gợi ý "—", hậu tố đơn vị 12 `textSecondary` lề trái 6 (`:1214-1216, 1329`); focus viền `primary` + vòng 3 `surfaceBrand`; chỉ nhận số ≥ 0 (giữ `parseStocktakeCount`; bộ lọc nhập = `_SingleDecimalTextInputFormatter` của `k7_edit_cell.dart:6` **chuyển** sang `patterns/inventory_decimal_formatter.dart` `InventoryDecimalInputFormatter` (public) — `K7EditCell` dùng lại, ô số mới dùng; không chép). Dòng cao **52** (`:1335`), đệm dọc 8 / ngang 12, vạch dưới `borderDefault`; dòng có ô đang focus nền `surfaceBrand` (`tr.is-on`, `:1337`); rê chuột nền `background`. Enter trong ô → `stocktakeNextFocus` (cuộn tới), không còn → bỏ focus. Mở trang: focus ô của dòng **đầu** chưa đếm (ảnh có `is-focus`). Khoá `Key('count_row_<lineId>')`, ô `Key('count_input_<lineId>')`. **Không ra** (có tìm, 0 dòng): một hàng `.t7ln4-none` (đệm 28/8, giữa, 14 `textSecondary`): "Không tìm thấy sản phẩm" w700 + xuống dòng "Thử mã, tên hoặc bộ lọc khác.". **Chưa đếm hết sạch** ("Chưa đếm", không tìm, 0 dòng): hàng `.t7ln4-none`: `VIcons.check` 16 `success` + " Đã đếm hết các mặt hàng. Kiểm lại ở \"Đã đếm\" hoặc nộp kết quả." (`:43`, `:1339`). **(d) hàng thêm** `.t7cn-addrow` (Q10). **Chân** `InventoryFlowFooter(leading: InventoryTextLink('Hủy phiên', danger) → Q11, reason: còn ? 'Còn <n> mặt hàng chưa đếm' : '', warning: lỗi nộp (B10), actions: [VButton.primary 'Nộp kết quả đếm' (mờ khi còn; loading khi `submitting`) → Q11])`. **Đang tải**: thẻ: đầu (đệm như (a)) khung xương 32×240 bo 6; hàng công cụ khung xương 40×520 bo 8; 5 khung xương cao 52 bo 0 rộng hết (`:24`); chân không "Hủy phiên", lý do '', nút mờ. **Lỗi tải / lock-lost / conflict**: thẻ `ReceiptCenterMessage` — lỗi (`VIcons.error`, danger, "Không tải được phiên kiểm kê", "Kiểm tra kết nối rồi thử lại.", `VButton.secondary` "Thử lại" → `load`); lock-lost (`VIcons.lock`, warn, "Phiên không còn hiệu lực", "Phiên đã bị hủy. Số đã đếm vẫn được lưu.", "Về kiểm kê"); conflict (`VIcons.warning`, warn, "Người khác vừa nộp phiên này", "Tải lại để xem bước hiện hành của phiên.", "Tải lại"); chân **rỗng** (`InventoryFlowFooter(actions: [])` — thanh trắng có vạch, `:25-27` `'<span></span>'`) | `stocktake-count-web.js`, `t7.css:1328-1345` |
| Q9 | **iPhone `StocktakeCountNarrow`** ← `mobileStocktakeCount`: `Scaffold(background)` + `VAppBar(title: 'Đếm mù', subtitle: stocktakeCountMobileSubtitle, leading: ← 'Quay lại', actions: [StocktakeMoreMenu])`. **⋯** = `MenuAnchor` (khuôn `catalog/.../product_unit_row_menu.dart:86`): nút 40 tròn `VIcons.moreVert` 22 `textPrimary` lề phải 4 (`.t7bcm-more`, `:1931`), tooltip / semantics "Thao tác khác: Hủy phiên"; một mục "Hủy phiên" chữ `danger` → Q11 (**Mặc định Claude chọn** — prototype không vẽ menu mở). **Dải cố định** `.t7bcm-tools` (ngoài vùng cuộn; đệm LTRB `16, 10, 16, 12`, nền `surface`, vạch dưới, `Column(khe 10)`): thước `Row(khe 10)`: `Expanded` cao 6 bo 3 nền `VColors.neutral150` phần đầy **`primary`** + "3/10" mono 13 w700 `textPrimary`, `Semantics(label: 'Đã đếm', value: '3/10')`; ô tìm `.t7bcm-search` (cao 40, đệm LTRB `12, 0, 4, 0`, bo 10, nền `VColors.neutral150`, viền 1 trong suốt; focus viền `primary` nền `surface`; `VIcons.search` 18 `textSecondary` khe 8; chữ 14/20 w500; gợi ý "Tìm hoặc quét sản phẩm trong phạm vi"; có chữ → nút × 32 icon 16 `textSecondary` "Xoá"; `filled: false` — bài học F6); phân đoạn `StocktakeCompactSegmented` (Q15) "Chưa đếm <n>" · "Đã đếm <n>" · "Tất cả <n>" (số w700 `textMuted` lề trái 2, `:1944`). **Vùng cuộn** đệm `12/16/24`: câu `.t7bcm-blind` (`Row(crossStart, khe 8)`, lề LTRB `4, 0, 4, 10`, `VIcons.visibility` 16, 12/16 w400 `textSecondary`) "Đếm mù: số theo sổ chỉ hiện sau khi nộp lần đếm đầu."; **nhóm** `.t7bcm-group` (viền 1 bo 12 `surface`, cắt góc), mỗi dòng (cao ≥ 60, đệm LTRB `16, 8, 10, 8`, khe 10; vạch giữa thụt trái 16): `Expanded(Column(crossStart, khe 2))` tên 15/20 w600 `textPrimary` + `Text.rich` 13/18 w400 `textSecondary` "Lô TY2408" / "Không theo lô" (+ " · " + "Hết hạn" w600 `danger` khi hết hạn) (+ `VBadge.small` info "Hàng thực tế" khi hàng thực tế) · ô `.t7bcm-qty` **112×44** đệm 0/10 viền 1 `borderInput` bo 10 nền `surface` (focus viền **2** `primary`), chữ mono **17 w700** canh phải, gợi ý "—", hậu tố 13 `textSecondary` lề trái 6, `semanticLabel` "Số đếm <tên>"; bàn phím số, `TextInputAction.next` → `stocktakeNextFocus`. **Đã đếm hết** ("Chưa đếm", không tìm, 0 dòng): thẻ `.t7bcm-done` (viền 1 bo 12 `surface`, đệm 32/16, `Column(center, khe 4)`): `VIcons.success` 32 `success` + "Đã đếm hết <n> mặt hàng" 15 w700 `textPrimary` + "Kiểm lại ở \"Đã đếm\" rồi nộp kết quả." 13 w400 `textSecondary`. **Không ra**: `.t7bcm-msg` (đệm trên 32) `InventoryEmpty(fill: false, 'Không tìm thấy sản phẩm', 'Thử mã, tên hoặc bộ lọc khác.')` không nút. **Nút thêm** `.t7bcm-add` (lề trên 12, rộng hết, đệm 12, viền **gạch đứt** 1 `borderStrong` bo 12 — `InventoryDashedBorderPainter`; `Wrap(center, khe 4/6)`: `VIcons.add` + "Thêm hàng thực tế" 13 w600 `textBrand` + dòng riêng "có trong kho nhưng ngoài danh sách" 12 w500 `textSecondary`) → `showStocktakeUnexpectedSheet`. **Thanh đáy** `ReceiptBottomBar` (khe 8): (lỗi nộp) `VBanner(warning, title: stocktakeCountSubmitError)` · (còn) "Còn <n> mặt hàng chưa đếm" 12/16 w400 `textSecondary` giữa (`.t7bcm-why`) · `VButton.primary` đầy "Nộp kết quả đếm" (mờ khi còn). **Đang tải** (khung cũ `page()`): `VAppBar('Đếm mù', leading ←)` không phụ đề (chưa có phiên — **lệch có chủ đích**, ảnh có "KK-… · Toàn kho · Lê Quốc Bảo"), `InventoryLoading(['text','search','row','row'])` đệm 16, không thanh đáy. **Lỗi tải**: `VAppBar('Đếm mù', ←)`, giữa `InventoryEmpty(fill: false, 'Không tải được phiên kiểm kê', 'Kiểm tra kết nối rồi thử lại.', 'Thử lại')`. **lock-lost / conflict**: `VAppBar(title: 'Đếm mù', subtitle: '<mã> · <phạm vi> · <người đếm>' (khung cũ `stocktake.js:216`), **không** nút ←, không ⋯)`, đệm 16 `InventoryStale(...)` chữ như Q8, không thanh đáy | `stocktake.js:187-221`, `t7.css:1931-1966` |
| Q10 | **Web hàng "Thêm hàng thực tế"** (`widgets/stocktake_unexpected_add_field.dart`, mới): hàng cuối bảng (ô # trống 49; phần còn lại đệm LTRB `12, 12, 20, 16`, **không** vạch dưới — `.t7cn-addrow` `:1338`): `WarehouseWebSearchField`-kiểu `.t7hw-search` cao 44 rộng hết, icon đầu `VIcons.add`, gợi ý "Thêm hàng thực tế ngoài phạm vi: tìm tên, mã hoặc quét mã vạch" (không phím "/"). Focus lần đầu → `cubit.fetchUnexpectedOptions()` (giữ kết quả trong `State`). `InventoryDropdownField(openAbove: true, horizontalInset: 0, verticalGap: 4)` + `InventoryDropdownPanel`: gõ ≥ 1 ký tự, lọc `normalizeForSearch` theo tên + mã, tối đa 8; mục `InventoryDropdownRow` `Row(baseline, khe 10)`: tên 13 w600 + "<mã> · <đvt>" 12 `textSecondary` `Expanded` (`.t7ln4-dd li`, `:1264-1266`); mục đầu nền `background`; ↑↓ Enter Esc + rê như F5 Q8. Trạng thái thả xuống (**Mặc định Claude chọn** — prototype không vẽ): đang tải "Đang tải sản phẩm…" 13 `textSecondary`; lỗi → thông điệp + link "Thử lại"; không còn SP "Không còn sản phẩm để thêm"; không khớp "Không tìm thấy sản phẩm". Chọn (D1): SP `trackingMode` không theo lô → `cubit.addUnexpected(productId)` → xoá chữ, dòng mới lên đầu (Q4), focus ô số dòng mới; theo lô → `showStocktakeUnexpectedSheet(context, cubit: …, initialProduct: p)` (thêm tham số: mở thẳng bước lô, nút "Quay lại" ở bước lô đóng hộp) → trả dòng → focus ô số. Lỗi thêm → `VToast` lỗi (giữ thông điệp server). Ca `unexpected-sheet` (ảnh): gõ "Brav" | `stocktake-count-web.js:16, 45`, `t7.css:1338-1340, 1263-1266` |
| Q11 | **Hộp / sheet Đếm mù + Đếm lại** (giữ `showStocktakeConfirmSheet` — web = hộp 480 có ×, iPhone sheet đáy; chữ nguyên văn `main.js:141-149`): Nộp → `title: 'Nộp lần đếm đầu?'`, `description: 'Sau khi nộp, số sổ và chênh lệch mới được hiển thị. Không sửa được lần đếm này.'`, `confirmLabel: 'Nộp kết quả'` → `prepareSubmitKey` + `submitFirst`. Huỷ (Đếm mù + Đếm lại) → `title: 'Hủy phiên kiểm kê?'`, `description: 'Không tạo điều chỉnh; toàn bộ lịch sử đếm được giữ.'`, `withReason: true`, `reasonLabel: 'Lý do'` (+ "*"), `reasonHint: 'Bắt buộc để lưu lịch sử quyết định.'`, `confirmLabel: 'Hủy phiên'`, `danger: true` (nút mờ khi chưa nhập — có sẵn `canConfirm`) → `cancel(reason)`. Ghi nhận → `title: 'Ghi nhận điều chỉnh?'`, `description: 'Kết quả đếm lại được lưu, không sửa được. Dòng còn lệch được điều chỉnh vào tồn kho theo số đếm.'`, `confirmLabel: 'Ghi nhận'` → `submitRecount`. Chỉ sửa sheet nếu ảnh lệch (đo `confirm`, `cancel` 390 / 1280) | `stocktake.js:180-185`, `main.js:141-149` |
| Q12 | **Web hộp kết quả `StocktakeResultDialog`** ← `webStocktakeResult` (khuôn F4 `ReceiptResultDialog`): `ReceiptDialogFrame(title: Row(baseline): "Phiên " + mã mono + `VBadge` (`stocktakeStatusBadge`) lề trái 6 (`:1352`), subtitle: stocktakeDialogSubtitle, body: [paper], footer: Row(khe 8): VButton.tertiary 'In biên bản' (D2) · Spacer · (không huỷ) VButton.secondary 'Xem tồn kho' · VButton.primary 'Đóng', onClose: Q1d)`. **Tờ** `StocktakeReportPaper` (`.t7ln4-paper.t7rd-paper`: nền `surface`, viền 1 bo 12, đệm **20/24** — `:1301` đè `:1232`): `ReceiptPaperHead(supplierName: 'Biên bản kiểm kê', caption: mã, columns: 4, facts: stocktakeWebFacts)`; rồi theo `StocktakeOutcome`: **adjusted** — `.t7rs-cap` (lề trên 14, 12 w700 `textSecondary` **in hoa**) "ĐIỀU CHỈNH VÀO TỒN KHO (<n>)"; bảng `.t7ln4-t` (lề trên 8; đầu đệm 10/8, 12 w700 `textSecondary`, vạch dưới `borderStrong`; ô đệm 12/8, 13 w400 `textPrimary`, canh **trên**, vạch dưới **gạch đứt** `borderDefault` — `ReceiptDashedDividerPainter`): Sản phẩm (tên w600 + mã 12 `textSecondary`) · Lô (mono / "Không theo lô" `textMuted`) · Sổ · Đếm đầu · Đếm lại (mono, phải) · Chênh lệch (`VBadge.small` warning `varianceLabel(adjustQty, uom)`) · Lý do (`stocktakeLossReasonLabel`) · Giá trị (mono phải, `stocktakeWebMoney`); độ rộng cột đo ảnh `adjusted-1280` (**Mặc định Claude chọn**, lệch ≤ 12 ghi); hàng cuối `.t7rv-bottom` (lề trên 16, `Row(spaceBetween, center, khe 24)`): `.t7ln-note` `VIcons.check` 16 + "<n> mặt hàng khớp sổ, không điều chỉnh." (n = dòng − dòng điều chỉnh) · khối tổng `.t7ln4-tot.t7rd-tot` rộng **320** lề trên 12: đệm trên 8, vạch trên **2** `textPrimary`, `Row(spaceBetween)` "Giá trị điều chỉnh" 13 `textSecondary` + mono **18 w700** `textPrimary` `stocktakeWebMoney(total, unit: true)` ("−265.500 đ"). **matched** — `.t7rs-empty.is-ok` (lề trên 16, đệm 14/16, bo 10, nền `successBg`, `Row(crossStart, khe 10)`, 13 `textSecondary`): `VIcons.check` 18 `success` + `Column`: "Kết quả thực tế khớp số sổ." w700 `textPrimary` + "Không cần tạo điều chỉnh. <n> mặt hàng khớp.". **cancelled** — `.t7rs-empty` nền `background`: `VIcons.info` 18 `textSecondary` + "Phiên đã hủy, không tạo điều chỉnh." w700 + "Toàn bộ lịch sử đếm (<c>/<n> mặt hàng) được giữ." (`stocktakeCountedAtCancel`). **Toast**: `finished && isDialog` → sau khung đầu tiên có dữ liệu, `showInventoryTopToast(message, type)` (Q3), một lần; `dispose` đóng toast. **Đang tải / lỗi** trong hộp như `ReceiptResultDialog` (lỗi: `ReceiptCenterMessage(error, danger, 'Không tải được kết quả kiểm kê', Q6, 'Thử lại')`; chân chỉ "Đóng") | `stocktake-result-web.js`, `t7.css:1300-1305, 1350-1356, 1232-1251` |
| Q13 | **Web `StocktakeRecountWide`** ← `webStocktakeRecountPage`: `InventoryFlowPage(..., title: 'Đếm lại · <mã>' (tải: 'Đếm lại'), headTrailing: InventoryFlowSteps(current: 2))`. Thẻ `.t7cn1`: **đầu** `.t7cn1-h`: trái `.t7rq-sum` `Row(khe 24)` 13 w400 `textSecondary`: mono "2" 24 w700 **`warning`** lề phải 4 + "mặt hàng lệch" · mono "8" 24 w700 `textPrimary` + "khớp sổ"; phải `.t7ln-note` "Kết quả lần đếm đầu được giữ nguyên trong lịch sử.". **Công cụ**: `WarehouseSegmented` [("Cần đếm lại", n), ("Khớp", n), ("Tất cả", n)] → `setFilter`; phải "Enter sang dòng tiếp" (ẩn khi lọc "Khớp"). **Bảng** đầu: Sản phẩm · Lô · Theo sổ (phải) · Đếm đầu (phải) · Chênh lệch · Đếm lại (phải) · Lý do (lọc "Khớp": hai cột cuối đầu trống). Cột (đo `recount__default-1280` — **Mặc định Claude chọn**, lệch ≤ 12 ghi): Sản phẩm `Expanded` (đệm trái 20) · Lô 116 · Theo sổ 90 · Đếm đầu 96 · Chênh lệch 140 · Đếm lại 195 · Lý do 279 (đệm phải 20); cửa sổ < 1280 theo D3. Dòng cần đếm lại (cao 52): sổ / đếm đầu mono 14 "41 hộp" (`stocktakeQtyUom`) · `VBadge.small` warning `varianceLabel(variance, uom)` · `.t7rq-rc` `Row(khe 10)`: ô **120**×36 (`.t7rq-t .t7cn-in`, `:1345`; như Q8) + link "Vẫn 39" 13/20 w600 `textBrand` → `applySameAsFirst` · `.t7rq-pills` `Row(khe 4)` khi `stocktakeNeedsReason`: chip `.t7sc-chip` (cao 28, đệm 0/12, viền 1 `borderDefault` bo 999, 12 w600 `textSecondary`; rê viền `borderBrand` chữ `textPrimary`; chọn viền `borderBrand` nền `surfaceBrand` chữ `textBrand` — `:1323-1325`; tách `_ReasonChip` (`stocktake_create_wide.dart:508`, private) thành `widgets/stocktake_chip.dart` `StocktakeChip({label, selected, onTap})`, F6 Tạo phiên đổi sang dùng — chạy lại `stocktake_create_page_test.dart` + `t7f6_golden_test.dart` không cờ) "Thất thoát" · "Hỏng" · "Hết hạn", `Semantics(inMutuallyExclusiveGroup)`; không cần lý do → ô trống. Dòng khớp (lọc Khớp / Tất cả): sổ, đếm đầu (= `firstQty`), `VBadge.small` success "Khớp", hai ô trống. "Tất cả" = dòng cần đếm lại trước, rồi dòng khớp (**Mặc định Claude chọn**). Dòng có ô đang focus nền `surfaceBrand`; Enter → ô trống kế tiếp trong các dòng cần đếm lại. **Chân** `InventoryFlowFooter(leading: 'Hủy phiên' → Q11, reason: còn ? 'Còn <n> mặt hàng chưa đếm lại' : '', warning: lỗi ghi nhận (Q5), actions: [VButton.primary 'Ghi nhận điều chỉnh' → Q11])`. **lock-lost**: thẻ `ReceiptCenterMessage(lock, warn, 'Phiên không còn hiệu lực', 'Phiên đã bị hủy hoặc đã mở khóa. Số đã đếm vẫn được lưu.', 'Về kiểm kê')`, chân rỗng. **conflict / tải / lỗi tải** (prototype không vẽ): như Q8 (chữ "Không tải được phiên kiểm kê") — **Mặc định Claude chọn** | `stocktake-recount-web.js`, `t7.css:1345-1348` |
| Q14 | **iPhone `StocktakeRecountNarrow`** ← `mobileStocktakeRecount`: `VAppBar(title: 'Chênh lệch và đếm lại', subtitle: '<mã> · Đếm lại lần 1', ←, ⋯ Q9)`. Cuộn đệm `12/16/24`: **dải 3 ô** `.t7rcv-sum` (viền 1 bo 12 `surface`, cắt góc, 3 cột bằng nhau, vạch trái giữa ô; ô đệm 10/12 `Column(crossStart, khe 2)`: nhãn 12/16 `textSecondary` một dòng + số mono 20/26 w700): "Mặt hàng lệch" (số **`warning`**) · "Khớp" (cả ô là nút → sheet "Mặt hàng khớp"; "Xem" 12 w600 `textBrand` + `VIcons.chevronRight` 14 đặt **trên phải** (phải 8, trên 10), `Semantics(button, label: 'Xem <n> mặt hàng khớp')`) · "Đã đếm lại" "<done>/<n>". Câu `.t7rcv-note` (lề LTRB `4, 10, 4, 14`, 12/16 w400 `textSecondary`) "Kết quả vòng trước được giữ nguyên trong lịch sử.". Đầu cột `.t7rcv-colh` (lưới `1fr 1fr 128` khe 8, đệm LTRB `13, 0, 13, 6`, 12/16 w600 `textSecondary`): "Theo sổ" · "Đếm đầu" · "Đếm lại" (phải). **Thẻ** mỗi dòng cần đếm lại `.t7rcv-card` (đệm 12, viền 1 bo 12 `surface`, `Column(khe 10)`, thẻ sau lề trên 8): đầu `Row(crossStart, khe 8)`: `Expanded(Column(khe 2))` tên 15/20 w600 + "Lô TY2408 · **Hết hạn**" 13/18 (`Hết hạn` w600 `danger`) · `VBadge.small` warning `varianceLabel(variance, uom)`; hàng số `.t7rcv-row` (lưới `1fr 1fr 128` khe 8, đệm dọc 8, vạch trên + dưới): sổ mono **18 w700** `textPrimary` + đvt 12 w500 `textSecondary` font thường lề trái 4 · đếm đầu như vậy màu **`warning`** · ô `.t7rcv-qty` 128×44 (như Q9 ô số, `:1976-1979`); hàng `.t7rcv-foot` (canh phải, lề trên −4 → `Transform.translate(0,-4)`): viên `.t7rcv-keep` cao 32 đệm 0/12 viền 1 `borderDefault` bo 16 nền `surface` 12 w600 `textBrand` `stocktakeKeepLabel(web: false)`; (cần lý do) `.t7rcv-reason` `Row(center, khe 10)`: "Lý do" rộng 36 12 w600 `textSecondary` + `Expanded(StocktakeCompactSegmented(['Thất thoát','Hỏng','Hết hạn']))`. **Thanh đáy** `ReceiptBottomBar`: (lỗi) `VBanner(warning, stocktakeRecountSubmitError)` · (còn) "Còn <n> mặt hàng chưa đếm lại" · `VButton.primary` đầy "Ghi nhận điều chỉnh". **lock-lost**: khung cũ — `VAppBar(title, subtitle, không ←)`, `InventoryStale('Phiên không còn hiệu lực', 'Phiên đã bị hủy hoặc đã mở khóa. Số đã đếm vẫn được lưu.', 'Về kiểm kê')`. Tải / lỗi tải / conflict: như Q9 (tiêu đề "Chênh lệch và đếm lại") | `stocktake.js:250-276`, `t7.css:1969-2010` |
| Q15 | **Widget nhỏ iPhone**: (a) `widgets/stocktake_compact_segmented.dart` `StocktakeCompactSegmented<T>({items: List<(T, String, int?)>, selected, onChanged, semanticsLabel})` — rãnh đệm 2 bo **9** nền `VColors.neutral150`, ô bằng nhau cao **32** bo **7**, 13 w600 `textSecondary` (một dòng, `nowrap`); chọn nền `surface` chữ `textPrimary` bóng shadow-1; số (nếu có) w700 `textMuted` lề trái 2 (`.t7bcm-seg` `:1941-1944` = `.t7rcv-rs` `:1973-1975`; khác `StocktakeScopeSegmented` F6 36 / 10 / 8 / 14 — không gộp). (b) **Sheet "Mặt hàng khớp"** `widgets/stocktake_matched_sheet.dart` ← `mobileMatchedSheet`: `showInventoryCanvasSheet(title: 'Mặt hàng khớp', subtitle: '<n> mặt hàng · Đếm được bằng số theo sổ')`; thân đệm LTRB `16, 0, 16, 8` cuộn: nhóm `.t7mm-group` (viền 1 bo 12 `surface`, cắt góc), dòng (cao ≥ 56, đệm 10/16, khe 10, vạch thụt 16): `Expanded(Column(khe 2))` tên 15/20 w600 + "Lô DH2509 · SP-000184" / "Không theo lô · SP-…" 13/18 `textSecondary` · `Column(crossEnd, khe 2)`: mono 15/20 w700 `formatStockQuantity(bookQty, uom)` + `Row(khe 2)` `VIcons.check` 14 + "Khớp" 12/16 w600 `success`; **không** nút "Đóng" (`:2013-2028`). Web không dùng (lọc "Khớp") | `stocktake.js:288-298` |
| Q16 | **iPhone `StocktakeResultNarrow`** ← `mobileStocktakeResult`: `Scaffold(background)` + `VAppBar('Kết quả kiểm kê', leading: × 'Đóng' → Q1d)`; cuộn đệm 16 nền `background`: `InventorySlip` (Q7f): tờ viền 1 bo **16** nền `surface` bóng `0 2 8 rgba(14,17,22,.06)` (`:2042`); đầu `.t7kq-top` (đệm LTRB `20, 24, 20, 20`, giữa): vòng **44** nền `success` (huỷ: `warning`) icon 24 `surface` (`check` / `warning`) · tiêu đề lề trên 12, 18/24 w700 · mô tả lề trên 4, 13/18 w400 `textSecondary`; (adjusted) `.t7kq-amt` lề trên 16 `Column(khe 2)`: "Giá trị điều chỉnh" 12 `textSecondary` · mono **28/34 w700** `stocktakeMobileMoney(total)` · `stocktakeMobileAdjSummary` 12 `textSecondary`; (adjusted) **đường cắt** `.t7kq-cut` (lề ngang 16, vạch 1 **gạch đứt** `borderStrong`, hai nửa vòng 16 ở hai mép tờ nền `background` viền `borderDefault` — `CustomPainter`, `:2051-2054`) + `.t7kq-mid` (đệm LTRB `16, 12, 16, 4`): "Tồn kho đã đổi" 12/16 w700 `textSecondary` lề dọc 4; mỗi `stocktakeStockChanges` một hàng (`Row(center, khe 10)`, đệm dọc 10, vạch giữa): tên 15/20 w600 + "Lô …" / "Không theo lô" 13/18 `textSecondary` · `Column(crossEnd, khe 4)`: `Row(khe 4)` mono 15 `textSecondary`: trước **gạch ngang** (gạch `textMuted`) · `VIcons.arrowRight` 14 `textMuted` · sau w700 `textPrimary` + " <đvt>", `Semantics(label: '<trước> thành <sau> <đvt>')` + `VBadge.small` warning `varianceLabel(after − before, uom)`; **chân tờ** `.t7kq-meta` (đệm LTRB `16, 12, 16, 16`, vạch trên, nền `VColors.neutral50`, bo dưới 16): mỗi `stocktakeMobileMeta` `Row(spaceBetween, khe 12)` đệm dọc 3, 12/18: nhãn `textSecondary` · giá trị w600 `textPrimary` (mono khi cờ). **Đáy** `.t7kq-bottom` (`ReceiptBottomBar`): huỷ → `VButton.primary` đầy "Về kiểm kê"; khác → lưới 2 cột khe 8: `VButton.secondary` "Về kiểm kê" · `VButton.primary` "Xem tồn kho". Tải / lỗi tải giữ như trang cũ (`InventoryLoading`, `InventoryEmpty('Không tải được kết quả kiểm kê', Q6, 'Thử lại')`) | `stocktake.js:300-326`, `t7.css:2031-2064` |
| Q17 | **Dọn**: xoá `stocktake_golden_test.dart` + `docs/refactor/plans/T7/img/G5-5/` (B11); `widgets/stocktake_line_card.dart`, `widgets/stocktake_recount_card.dart`, `_CountBottomBar`, `_RecountBottomBar`, `StocktakeCountFilter.label` nếu thừa (grep nơi dùng trước — `stocktake_flow_test.dart`, `t7f6` …); `K4ResultPage`, `K7EditCell`, `K7FilterChips` **không** xoá nếu nơi khác còn dùng (bộ lọc số đã chuyển sang `InventoryDecimalInputFormatter` ở Task 3 nên xoá `K7EditCell` không mất nó) (`grep -rln "K4ResultPage\|K7EditCell\|K7FilterChips" apps/erp/lib`) — hết nơi dùng thì xoá luôn pattern + test của nó. `test/.../stocktake/failures/` (nếu sinh lại) xoá | Không giữ code cũ |
| Q18 | **Bỏ vai trò** (F1): không nhánh vai trò ở UI; "Giá trị" / "Giá trị điều chỉnh" `null` (server che) → "—" | Thiết kế chung F1 |

## Ảnh

Nguồn: `tools/proto-final/` **chụp 2026-12-14** (`python3 tools/serve.py` + `node tools/capture.mjs stocktake-count` / `stocktake-recount` / `stocktake-result`), đã chép `img/T7-F7/` (44 ảnh). Task 0 sửa B8 rồi chụp lại `stocktake-result__adjusted-1280`. Cột Flutter: golden Task 10.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| stocktake-count__partial | ![](img/T7-F7/proto-stocktake-count__partial-390.png) | ![](img/T7-F7/flutter-stocktake-count__partial-390.png) | ![](img/T7-F7/proto-stocktake-count__partial-1280.png) | ![](img/T7-F7/flutter-stocktake-count__partial-1280.png) |
| stocktake-count__all-counted | ![](img/T7-F7/proto-stocktake-count__all-counted-390.png) | ![](img/T7-F7/flutter-stocktake-count__all-counted-390.png) | ![](img/T7-F7/proto-stocktake-count__all-counted-1280.png) | ![](img/T7-F7/flutter-stocktake-count__all-counted-1280.png) |
| stocktake-count__filter-done | ![](img/T7-F7/proto-stocktake-count__filter-done-390.png) | ![](img/T7-F7/flutter-stocktake-count__filter-done-390.png) | ![](img/T7-F7/proto-stocktake-count__filter-done-1280.png) | ![](img/T7-F7/flutter-stocktake-count__filter-done-1280.png) |
| stocktake-count__no-result ("xyz") | ![](img/T7-F7/proto-stocktake-count__no-result-390.png) | ![](img/T7-F7/flutter-stocktake-count__no-result-390.png) | ![](img/T7-F7/proto-stocktake-count__no-result-1280.png) | ![](img/T7-F7/flutter-stocktake-count__no-result-1280.png) |
| stocktake-count__unexpected | ![](img/T7-F7/proto-stocktake-count__unexpected-390.png) | ![](img/T7-F7/flutter-stocktake-count__unexpected-390.png) | ![](img/T7-F7/proto-stocktake-count__unexpected-1280.png) | ![](img/T7-F7/flutter-stocktake-count__unexpected-1280.png) |
| stocktake-count__unexpected-sheet (web: thả xuống "Brav") | ![](img/T7-F7/proto-stocktake-count__unexpected-sheet-390.png) | ![](img/T7-F7/flutter-stocktake-count__unexpected-sheet-390.png) | ![](img/T7-F7/proto-stocktake-count__unexpected-sheet-1280.png) | ![](img/T7-F7/flutter-stocktake-count__unexpected-sheet-1280.png) |
| stocktake-count__confirm | ![](img/T7-F7/proto-stocktake-count__confirm-390.png) | ![](img/T7-F7/flutter-stocktake-count__confirm-390.png) | ![](img/T7-F7/proto-stocktake-count__confirm-1280.png) | ![](img/T7-F7/flutter-stocktake-count__confirm-1280.png) |
| stocktake-count__cancel | ![](img/T7-F7/proto-stocktake-count__cancel-390.png) | ![](img/T7-F7/flutter-stocktake-count__cancel-390.png) | ![](img/T7-F7/proto-stocktake-count__cancel-1280.png) | ![](img/T7-F7/flutter-stocktake-count__cancel-1280.png) |
| stocktake-count__submit-error | ![](img/T7-F7/proto-stocktake-count__submit-error-390.png) | ![](img/T7-F7/flutter-stocktake-count__submit-error-390.png) | ![](img/T7-F7/proto-stocktake-count__submit-error-1280.png) | ![](img/T7-F7/flutter-stocktake-count__submit-error-1280.png) |
| stocktake-count__lock-lost | ![](img/T7-F7/proto-stocktake-count__lock-lost-390.png) | ![](img/T7-F7/flutter-stocktake-count__lock-lost-390.png) | ![](img/T7-F7/proto-stocktake-count__lock-lost-1280.png) | ![](img/T7-F7/flutter-stocktake-count__lock-lost-1280.png) |
| stocktake-count__conflict | ![](img/T7-F7/proto-stocktake-count__conflict-390.png) | ![](img/T7-F7/flutter-stocktake-count__conflict-390.png) | ![](img/T7-F7/proto-stocktake-count__conflict-1280.png) | ![](img/T7-F7/flutter-stocktake-count__conflict-1280.png) |
| stocktake-count__loading | ![](img/T7-F7/proto-stocktake-count__loading-390.png) | ![](img/T7-F7/flutter-stocktake-count__loading-390.png) | ![](img/T7-F7/proto-stocktake-count__loading-1280.png) | ![](img/T7-F7/flutter-stocktake-count__loading-1280.png) |
| stocktake-count__error | ![](img/T7-F7/proto-stocktake-count__error-390.png) | ![](img/T7-F7/flutter-stocktake-count__error-390.png) | ![](img/T7-F7/proto-stocktake-count__error-1280.png) | ![](img/T7-F7/flutter-stocktake-count__error-1280.png) |
| stocktake-recount__default | ![](img/T7-F7/proto-stocktake-recount__default-390.png) | ![](img/T7-F7/flutter-stocktake-recount__default-390.png) | ![](img/T7-F7/proto-stocktake-recount__default-1280.png) | ![](img/T7-F7/flutter-stocktake-recount__default-1280.png) |
| stocktake-recount__filled | ![](img/T7-F7/proto-stocktake-recount__filled-390.png) | ![](img/T7-F7/flutter-stocktake-recount__filled-390.png) | ![](img/T7-F7/proto-stocktake-recount__filled-1280.png) | ![](img/T7-F7/flutter-stocktake-recount__filled-1280.png) |
| stocktake-recount__matched-sheet (web: lọc "Khớp") | ![](img/T7-F7/proto-stocktake-recount__matched-sheet-390.png) | ![](img/T7-F7/flutter-stocktake-recount__matched-sheet-390.png) | ![](img/T7-F7/proto-stocktake-recount__matched-sheet-1280.png) | ![](img/T7-F7/flutter-stocktake-recount__matched-sheet-1280.png) |
| stocktake-recount__confirm | ![](img/T7-F7/proto-stocktake-recount__confirm-390.png) | ![](img/T7-F7/flutter-stocktake-recount__confirm-390.png) | ![](img/T7-F7/proto-stocktake-recount__confirm-1280.png) | ![](img/T7-F7/flutter-stocktake-recount__confirm-1280.png) |
| stocktake-recount__submit-error | ![](img/T7-F7/proto-stocktake-recount__submit-error-390.png) | ![](img/T7-F7/flutter-stocktake-recount__submit-error-390.png) | ![](img/T7-F7/proto-stocktake-recount__submit-error-1280.png) | ![](img/T7-F7/flutter-stocktake-recount__submit-error-1280.png) |
| stocktake-recount__lock-lost | ![](img/T7-F7/proto-stocktake-recount__lock-lost-390.png) | ![](img/T7-F7/flutter-stocktake-recount__lock-lost-390.png) | ![](img/T7-F7/proto-stocktake-recount__lock-lost-1280.png) | ![](img/T7-F7/flutter-stocktake-recount__lock-lost-1280.png) |
| stocktake-result__adjusted | ![](img/T7-F7/proto-stocktake-result__adjusted-390.png) | ![](img/T7-F7/flutter-stocktake-result__adjusted-390.png) | ![](img/T7-F7/proto-stocktake-result__adjusted-1280.png) | ![](img/T7-F7/flutter-stocktake-result__adjusted-1280.png) |
| stocktake-result__matched | ![](img/T7-F7/proto-stocktake-result__matched-390.png) | ![](img/T7-F7/flutter-stocktake-result__matched-390.png) | ![](img/T7-F7/proto-stocktake-result__matched-1280.png) | ![](img/T7-F7/flutter-stocktake-result__matched-1280.png) |
| stocktake-result__cancelled | ![](img/T7-F7/proto-stocktake-result__cancelled-390.png) | ![](img/T7-F7/flutter-stocktake-result__cancelled-390.png) | ![](img/T7-F7/proto-stocktake-result__cancelled-1280.png) | ![](img/T7-F7/flutter-stocktake-result__cancelled-1280.png) |

Ảnh Flutter thêm (không có prototype): `flutter-stocktake-count__lot-step-1280.png` (D1: hộp bước lô sau khi chọn SP theo lô), `flutter-stocktake-count__partial-1024.png` (bảng ở cửa sổ 1024), `flutter-stocktake-recount__default-1024.png` (D3), `flutter-stocktake-count__more-menu-390.png` (⋯ mở), `flutter-stocktake-recount__all-1280.png` (lọc "Tất cả"), `flutter-stocktake-recount__surplus-then-loss-390.png` (B2: đếm đầu thừa, đếm lại thiếu → hiện Lý do), `flutter-stocktake-result__from-list-1280.png` (mở từ bảng: không toast), `flutter-stocktake-result__loading-1280.png`, `flutter-stocktake-result__error-1280.png`.

**Lệch có chủ đích (biết trước):** tiêu đề web / phụ đề iPhone khi đang tải không có mã phiên (Q8, Q9); số tab "Kiểm kê" sau ghi nhận theo dữ liệu thật (ảnh đã sửa B8); dấu "+" cho giá trị dương (Q3); trạng thái thả xuống thêm hàng thực tế (Q10); ⋯ menu (Q9); recount conflict / tải / lỗi tải (Q13, Q14); thanh trạng thái iOS; đáy iPhone theo vùng an toàn (`ReceiptBottomBar`) thay 30 cố định.

## Bảng "Đang làm gì"

| Chỗ | Hiện tại | Sau F7 |
|---|---|---|
| `/warehouse/stocktakes/:id/count` web | `VPageScaffold` "Đếm mù", `K7Table` 4 cột tối đa 820, chip lọc, nút "Thêm hàng thực tế" / "Hủy phiên" cuối nội dung | Bước 2 trang luồng: một thẻ tiến độ + nút viên + bảng # cột, hàng thêm thả xuống, chân "Hủy phiên" đỏ (Q8, Q10) |
| `/warehouse/stocktakes/:id/count` iPhone | Thẻ `StocktakeLineCard` + ô 132 | Dải cố định + nhóm dòng ô 112 + nút viền đứt + ⋯ (Q9) |
| `/warehouse/stocktakes/:id/recount` web | `K7Table` 7 cột, `VSegmentedControl` lý do, "Xem 8 mặt hàng khớp" | Bước 3: nút viên Cần đếm lại · Khớp · Tất cả, chip lý do, "Vẫn n" (Q13) |
| `/warehouse/stocktakes/:id/recount` iPhone | `StocktakeRecountCard` | Dải 3 ô + thẻ 3 cột số + sheet canvas "Mặt hàng khớp" (Q14, Q15) |
| `/warehouse/stocktakes/:id/result` | `K4ResultPage` mọi khổ | Web: hộp 960 biên bản trên tab + toast; iPhone: biên lai (Q12, Q16) |
| Logic | Lý do theo đếm đầu; hàng thực tế cuối; tồn đổi theo SP | Q4, Q5, Q3 (B1–B3) |
| Dùng chung | Chân luồng không có trái; toast chỉ xanh; tờ phiếu không dòng phụ; thả xuống chỉ mở xuống; ô báo không vàng | Q7 |

## Review Focus

1. Đếm đầu thừa → đếm lại thiếu: hiện Lý do và **gửi** lý do; đếm đầu thiếu → đếm lại = sổ: ẩn Lý do, không gửi — Task 2 `needs_reason_follows_recount`, `submit_sends_reason_by_recount`.
2. "Tồn kho đã đổi" theo **lô** (Tylosin TY2408 11 → 10), không theo sản phẩm — Task 1 `stock_changes_per_line`.
3. Web: ghi nhận / huỷ → tab Kiểm kê **đã cập nhật** (phiên ở "Đã kết thúc", số tab giảm) + toast đúng tông + hộp; "Xem kết quả" ở bảng → hộp **không** toast — Task 9 `flow_record_wide_lands_on_tab_dialog`, `result_from_list_no_toast`.
4. Hàng thực tế vừa thêm lên đầu, gõ số không làm dòng nhảy khỏi bộ lọc "Chưa đếm"; Enter sang ô trống kế tiếp — Task 2 `unexpected_first`, Task 4 `count_wide_enter_next_empty`.
5. D1: SP theo lô mở hộp bước lô; SP không theo lô thêm ngay — Task 4 `add_unexpected_wide_lot_step`.
6. Widget dùng chung sau khi sửa (Q7): ảnh F2/F4/F5/F6 không đổi — Task 3 Step 4.

---

### Task 0: Mốc test + bảng xoá / viết lại + sửa prototype B8

**Files:** Test: `apps/erp/test/features/inventory/presentation/stocktake/*`, `test/features/inventory/logic/stocktake/*`; Modify: `specs/themes/theme-07/03.design/prototype/html/app/stocktake-web.js`

- [x] **Step 1:** kiểm phụ thuộc: `grep -rl "class InventoryFlowPage\|class InventorySubroutePage\|class ReceiptDialogFrame\|class ReceiptPaperHead\|class ReceiptBottomBar\|class InventoryDropdownField\|stocktakeOpenedLabel" apps/erp/lib/features/inventory` ra đủ; thiếu → dừng, báo người dùng.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stocktake test/features/inventory/logic/stocktake test/features/inventory/data/stocktake` — ghi số đạt / lỗi (mốc).
- [x] **Step 3:** ghi bảng **xoá / viết lại** vào Kết quả: `stocktake_count_page_test.dart`, `stocktake_recount_page_test.dart`, `stocktake_result_page_test.dart` (viết lại theo Q8–Q16), `stocktake_flow_test.dart` (phần đếm → kết quả viết lại; phần danh sách / tạo của F6 giữ), `stocktake_golden_test.dart` (xoá, Q17), `stocktake_count_cubit_test.dart` (thêm ca Q4). Hành vi **giữ** (viết lại theo widget mới): lưu nháp 400 ms, ô trống = chưa đếm / "0" = đã đếm, nộp một lần (idempotency giữ khi thử lại), nộp có lệch → Đếm lại, nộp khớp → kết quả khớp sổ, huỷ bắt lý do, STATE_CHANGED → lock-lost / conflict, "Vẫn n" điền đếm đầu, lý do mặc định "Hết hạn" cho lô hết hạn.
- [x] **Step 4:** sửa prototype B8 **tại chỗ**: `stocktake-web.js:29` `kho('loaded', 'control', true, inner, state === 'empty' ? { control: 0 } : {})` → `kho('loaded', 'control', true, inner, { control: state === 'empty' ? 0 : sessions.filter((r) => OPEN.includes(r.status)).length })` (kiểm `kho` nhận `control` là số tab Kiểm kê — `hub-web.js`; ca `loaded` vẫn ra 2). `python3 tools/serve.py` + `node tools/capture.mjs stocktake-result` và `node tools/capture.mjs stocktakes`; chép lại `web/stocktake-result__adjusted.png` → `img/T7-F7/proto-stocktake-result__adjusted-1280.png`; mở ảnh kiểm tab "Kiểm kê 1"; ảnh `stocktakes__*-1280` của F6 không đổi (so cũ ↔ mới). Tắt server đã bật.

### Task 1: Hàm thuần kết quả + mẫu dữ liệu (Q3, Q6)

**Files:**
- Create: `apps/erp/lib/features/inventory/logic/stocktake/stocktake_result_view.dart` (Q3, `StocktakeFinished`)
- Modify: `logic/stocktake/stocktake_result_cubit.dart`, `stocktake_result_state.dart` (Q6)
- Create: `apps/erp/test/features/inventory/support/t7f7_samples.dart` — chép `stocktake.js` `LINES` (10 dòng: id uuid kiểu F6 `00000000-0000-4000-8000-0000000004xx`, SP / lô dùng hằng của `t7f6_samples.dart`, `bookQty` theo `book`, Tylosin TY2408 `isExpired`); `t7f7CountingSession()` (KK-261201-01, Toàn kho, Lê Quốc Bảo, mở `2026-12-01 08:30`, nháp a=0, b=11, d=39); `t7f7RecountSession()` (`RECOUNT`, `firstSubmittedAt` có; mọi dòng `firstQty = bookQty` trừ d 39 / sổ 41 và b 10 / sổ 11 → `needsRecount`, `variance` −2 / −1); `t7f7AdjustedSession()` (`COMPLETED` `ADJUSTED`, đếm lại d 39, b 10, `adjustQty` −2 / −1, `adjustValueVnd` −195500 / −70000, `adjustmentValueVnd` −265500, `completedByName` Phạm Thu Hà, `completedAt` `2026-12-01 10:15`, lý do "Kiểm kê định kỳ", loss reason LOSS / EXPIRED); `t7f7MatchedSession()` (KK-261110-01, "Nobivac DHPPi · Lô DH2507", Phạm Thu Hà, mở `2026-11-10 09:12`, hoàn tất `09:40`, 1 dòng); `t7f7CancelledSession()` (KK-261102-01, Toàn kho, Lê Quốc Bảo, mở `2026-11-02 14:30`, huỷ `14:52`, "Mở nhầm phạm vi", 10 dòng nháp 4, `firstSubmittedAt` null); `t7f7UnexpectedOptions()` (Bravecto chó 10–20kg SP-000210 viên **theo lô** có lô BV2701; NexGard Spectra M SP-000215 viên không theo lô; Vitamin B12 thú y SP-000233 lọ không theo lô); `FakeStocktakeRepository` của F6 mở rộng (hoặc lớp mới cùng file) đủ `get`, `saveDraft`, `unexpectedOptions`, `addUnexpected`, `submitFirst`, `submitRecount`, `cancel` (ghi tham số, đếm lần gọi, ném lỗi theo cấu hình).
- Test: `test/features/inventory/logic/stocktake/stocktake_result_view_test.dart` (mới)

- [x] **Step 1: Test (đỏ)** — `outcome_kinds` (adjusted / matched / cancelled); `stock_changes_per_line` (Amox 41 → 39 "Không theo lô"; Tylosin TY2408 11 → 10 — **không** 14 → 13); `counted_at_cancel` (chưa nộp: 4/10; đã nộp rồi huỷ: 10/10); `toast_text_and_type` (ba câu + success / success / warning); `dialog_subtitle` ("Toàn kho · Kiểm kê định kỳ · ghi nhận 01/12/2026 10:15", "Nobivac DHPPi · Lô DH2507 · hoàn tất 10/11/2026 09:40", "Toàn kho · hủy 02/11/2026 14:52"); `web_facts` (adjusted 6 cặp đúng thứ tự `stocktake-result-web.js:18`, "Mở lúc" "01/12 08:30" mono; cancelled "Đã đếm" "4/10 mặt hàng"); `mobile_head_meta` (adjusted 4 cặp, "Ghi nhận lúc" "01/12/2026 10:15"; cancelled "Lý do" "Mở nhầm phạm vi", "Thời điểm"); `adj_summary` ("2 dòng · Thiếu 2 · thừa 0 mặt hàng"); `money_format` (web −195500 → "−195.500", tổng "−265.500 đ", dương "+70.000", null "—"; iPhone "-265.500đ"); `loss_reason_label`; cubit `result_error_network_flag`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/logic/stocktake/stocktake_result_view_test.dart` → FAIL.
- [x] **Step 3:** viết theo Q3, Q6 (giờ hiển thị theo giờ máy như F6 `stocktakeOpenedLabel`; test dùng `DateTime` địa phương).
- [x] **Step 4:** chạy lại → PASS.

### Task 2: Hàm thuần + cubit Đếm mù / Đếm lại (Q1c, Q4, Q5)

**Files:**
- Create: `logic/stocktake/stocktake_count_view.dart` (Q4), `logic/stocktake/stocktake_recount_view.dart` (Q5)
- Modify: `logic/stocktake/stocktake_count_cubit.dart`, `stocktake_count_state.dart`, `stocktake_recount_cubit.dart`, `stocktake_recount_state.dart`
- Test: `test/features/inventory/logic/stocktake/stocktake_count_view_test.dart`, `stocktake_recount_view_test.dart` (mới), `stocktake_count_cubit_test.dart`, `stocktake_recount_cubit_test.dart` (có thì sửa, chưa có thì tạo)

- [x] **Step 1: Test (đỏ)** — view: `count_title` ("Đếm mù · KK-261201-01" / "Đếm mù"); `mobile_subtitle` ("KK-261201-01 · Toàn kho"); `index_label` (dòng c → "3", hàng thực tế "+"); `lot_state` (b expired, x unexpected, c sellable); `next_focus_skips_filled` (Chưa đếm: sau c là e; sau dòng cuối → null; bỏ qua dòng đã có số); `submit_error_text`; `needs_reason_follows_recount` (đếm đầu −2: ô trống → true, nhập 41 → false, nhập 39 → true; đếm đầu +1, nhập thấp hơn sổ → true); `keep_label` (web "Vẫn 39", iPhone "Vẫn 39 hộp"); `qty_uom` ("41 hộp"). Cubit đếm: `unexpected_first` (thêm Bravecto → `visibleLineIds.first` = dòng mới ở "Chưa đếm" và "Đã đếm"); `typing_keeps_filter_rows` (gõ số ở "Chưa đếm" không bớt dòng; `setFilter` lại mới bớt); `submit_network_flag`; `navigated_finished` (luật: `navigatedFinished = true` khi nộp / ghi nhận / huỷ **của cubit này** trả về, bất kể trạng thái trả về; `load()` gặp phiên đã sang bước khác → `false`; chỉ route `result` đọc cờ này); `cancel_finished_true`. Cubit đếm lại: `submit_sends_reason_by_recount` (dòng đếm đầu +1, đếm lại < sổ → gửi `lossReason` mặc định; dòng đếm đầu −2, đếm lại = sổ → `lossReason` null); `reason_default_on_cross` (gõ làm dòng chuyển sang thiếu → `reasons[id]` = `defaultLossReason`); `filter_matched_all` (Cần đếm lại 2, Khớp 8, Tất cả 10 thứ tự lệch trước); `submit_retry_keeps_key` (giữ).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/logic/stocktake` → FAIL.
- [x] **Step 3:** viết theo Q4, Q5, Q1c (grep mọi nơi dùng `StocktakeCountFilter`, `navigatedStatus`, `reasons`, `_computeVisibleIds` trước khi đổi).
- [x] **Step 4:** chạy lại → PASS.

### Task 3: Dùng chung (Q7, Q2)

**Files:**
- Modify: `presentation/patterns/inventory_flow_page.dart` (Q7a), `patterns/inventory_top_toast.dart` (Q7b), `goods_receipt/receipt_cost_table.dart` (Q7c), `patterns/inventory_dropdown.dart` (Q7d), `goods_receipt/receipt_dialog_frame.dart` (Q7e), `costing/cost_versions_sheet.dart` (Q7g), `goods_receipt/receipt_pdf.dart` (Q7h), `hub/warehouse_web_frame.dart`, `stocktake/stocktake_list_page.dart` (Q2)
- Create: `patterns/inventory_decimal_formatter.dart` (Q8; `k7_edit_cell.dart` đổi sang dùng), `patterns/inventory_slip.dart` (Q7f), `patterns/inventory_canvas_sheet.dart` (Q7g), `patterns/inventory_pdf_fonts.dart` (Q7h), `patterns/inventory_router_refresh.dart` (Q2), `patterns/inventory_text_link.dart` (Q7i)
- Test: `test/features/inventory/presentation/patterns/inventory_flow_page_test.dart`, `inventory_slip_test.dart`, `inventory_router_refresh_test.dart` (mới), `inventory_dropdown_test.dart` (có thì sửa)

- [x] **Step 1: Test (đỏ)** — `footer_leading_left` (leading ở mép trái, chữ lý do canh phải); `toast_warning_type`; `paper_head_caption` (mono 12 dưới tiêu đề); `dropdown_open_above` (đáy thả xuống = đỉnh ô − 4); `center_message_warn` (ô icon nền `warningBg`); `slip_layout` (vòng 44, số 28, meta nền `neutral50`, đường cắt có hai nửa vòng); `canvas_sheet_head` (tiêu đề 20, × 36 nền `neutral200`); `router_refresh_calls_on_uri_change` (go sang route con → gọi 1 lần; cùng uri → không gọi).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/patterns` → FAIL.
- [x] **Step 3:** viết theo Q7, Q2 (mỗi tham số mới có mặc định giữ hành vi cũ).
- [x] **Step 4:** chạy lại → PASS; chạy **không** cờ: `test/features/inventory/presentation/golden` (mọi file t7f*), `presentation/goods_receipt`, `presentation/costing`, `presentation/stocktake/stocktake_list_page_test.dart`, `presentation/hub` → PASS (ảnh cũ không đổi).

### Task 4: Web — Đếm mù + hàng thêm hàng thực tế (Q8, Q10, Q11, D1)

**Files:**
- Create: `presentation/stocktake/stocktake_count_wide.dart`, `widgets/stocktake_unexpected_add_field.dart`
- Modify: `presentation/stocktake/stocktake_count_page.dart` (rẽ khổ; giữ cubit, controller + FocusNode theo `lineId`), `widgets/stocktake_unexpected_sheet.dart` (`initialProduct`)
- Test: `test/features/inventory/presentation/stocktake/stocktake_count_page_test.dart` (viết lại phần web)

- [x] **Step 1: Test (đỏ)** (1280×800, mẫu Task 1): `count_wide_head` ("3", "/10", "mặt hàng đã đếm", thanh 180 phần đầy 30%); `count_wide_filters` (Chưa đếm 7 / Đã đếm 3 / Tất cả 10; bấm "Đã đếm" → 3 dòng có số); `count_wide_index_and_lot_cells`; `count_wide_enter_next_empty` (Enter ở ô c → focus ô e; dòng focus nền `surfaceBrand`); `count_wide_no_result` / `count_wide_all_counted_row`; `add_unexpected_wide_non_lot` (gõ "Nex" → chọn → `addUnexpected` gọi, dòng "+" đầu bảng, focus ô); `add_unexpected_wide_lot_step` (gõ "Brav" → chọn → hộp "Thêm hàng thực tế" ở bước lô); `dropdown_opens_above`; `count_wide_submit_confirm` (đếm đủ → nút sáng → hộp "Nộp lần đếm đầu?" → "Nộp kết quả" → `submitFirst` 1 lần); `count_wide_cancel_reason_required`; `count_wide_submit_error_network` (chữ vàng ở chân); `count_wide_lock_lost_conflict` (thẻ giữa ô icon vàng, chân rỗng); `count_wide_loading_error`; `slash_focuses_search`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stocktake/stocktake_count_page_test.dart` → FAIL.
- [x] **Step 3:** viết theo Q8, Q10, Q11.
- [x] **Step 4:** chạy lại → PASS.

### Task 5: iPhone — Đếm mù (Q9, Q11, Q15a)

**Files:** Create: `presentation/stocktake/stocktake_count_narrow.dart`, `widgets/stocktake_compact_segmented.dart`, `widgets/stocktake_more_menu.dart`; Test: `stocktake_count_page_test.dart` (phần iPhone)

- [x] **Step 1: Test (đỏ)** (390×844): `count_narrow_tools_fixed` (thước + "3/10" ngoài vùng cuộn, phân đoạn "Chưa đếm 7"); `count_narrow_rows` (tên + "Lô TY2408 · Hết hạn" màu `danger`, ô 112×44); `count_narrow_unexpected_badge_first`; `count_narrow_all_counted_card`; `count_narrow_add_opens_sheet`; `more_menu_cancel` (⋯ → "Hủy phiên" → sheet lý do); `count_narrow_submit_error_banner`; `count_narrow_lock_lost_no_back`; `count_narrow_loading_no_subtitle`.
- [x] **Step 2:** chạy file → FAIL. **Step 3:** viết theo Q9, Q15a. **Step 4:** → PASS.

### Task 6: Web — Đếm lại (Q13, Q11)

**Files:** Create: `presentation/stocktake/stocktake_recount_wide.dart`, `widgets/stocktake_chip.dart` (Q13); Modify: `stocktake_recount_page.dart` (rẽ khổ), `stocktake_create_wide.dart` (dùng `StocktakeChip`); Test: `stocktake_recount_page_test.dart` (phần web), chạy lại không cờ `stocktake_create_page_test.dart`, `golden/t7f6_golden_test.dart`

- [x] **Step 1: Test (đỏ)**: `recount_wide_summary` ("2" màu `warning` "mặt hàng lệch", "8 khớp sổ"); `recount_wide_rows` ("41 hộp", "39 hộp", badge "Thiếu 2 hộp", "Vẫn 39" điền ô, chip "Hết hạn" chọn sẵn ở Tylosin); `recount_wide_filter_matched` (8 dòng badge "Khớp", không ô, không "Enter sang dòng tiếp"); `recount_wide_filter_all` (lệch trước); `recount_wide_reason_hides_when_equal_book` (nhập 41 → chip ẩn); `recount_wide_confirm_submit`; `recount_wide_submit_error`; `recount_wide_lock_lost`; `recount_wide_1024_scrolls` (D3 mặc định: cửa sổ 1024 không lỗi tràn, bảng cuộn ngang, chân + đầu thẻ không cuộn).
- [x] **Step 2:** FAIL. **Step 3:** viết theo Q13, D3. **Step 4:** PASS.

### Task 7: iPhone — Đếm lại + sheet Mặt hàng khớp (Q14, Q15b)

**Files:** Create: `presentation/stocktake/stocktake_recount_narrow.dart`, `widgets/stocktake_matched_sheet.dart`; Test: `stocktake_recount_page_test.dart` (phần iPhone)

- [x] **Step 1: Test (đỏ)**: `recount_narrow_strip` (3 ô, "Đã đếm lại 0/2", bấm ô Khớp → sheet "Mặt hàng khớp" "8 mặt hàng · Đếm được bằng số theo sổ", không nút "Đóng", × đóng); `recount_narrow_card` (3 cột số thẳng hàng với đầu cột — so `dx` "Theo sổ" ↔ "41"; "Vẫn 39 hộp" điền ô; Lý do phân đoạn); `recount_narrow_surplus_then_loss` (B2: ảnh thêm); `recount_narrow_submit_error_banner`; `recount_narrow_lock_lost`.
- [x] **Step 2:** FAIL. **Step 3:** viết theo Q14, Q15b. **Step 4:** PASS.

### Task 8: Kết quả — hộp web + biên lai iPhone + PDF (Q12, Q16, D2)

**Files:** Create: `presentation/stocktake/stocktake_result_dialog.dart`, `stocktake_result_narrow.dart`, `stocktake_report_paper.dart`, `stocktake_pdf.dart` (D2); Modify: `stocktake_result_page.dart` (rẽ `InventorySubrouteScope.isDialog`, toast, PDF), `stocktake_routes.dart` (Q1); Test: `stocktake_result_page_test.dart` (viết lại), `test/.../stocktake/stocktake_pdf_test.dart` (mới)

- [x] **Step 1: Test (đỏ)**: `result_dialog_adjusted` (tiêu đề "Phiên KK-261201-01" + badge "Đã xong", phụ đề, đầu biên bản 6 cặp 4 cột, "ĐIỀU CHỈNH VÀO TỒN KHO (2)", hai dòng "−195.500" / "−70.000", "8 mặt hàng khớp sổ, không điều chỉnh.", "−265.500 đ", chân In biên bản · Xem tồn kho · Đóng); `result_dialog_matched_cancelled` (khung báo; huỷ không "Xem tồn kho"); `result_toast_only_when_finished` (`finished` → toast đúng chữ + tông; không → không toast); `result_value_masked` (giá trị null → "—"); `result_narrow_slip` (vòng 44 xanh / vàng, "-265.500đ", "2 dòng · Thiếu 2 · thừa 0 mặt hàng", "Tồn kho đã đổi" 2 dòng theo lô, meta 4 cặp, đáy 2 nút / huỷ 1 nút); `result_actions_navigate` (Xem tồn kho → `/warehouse/stock`; Đóng web → pop; Về kiểm kê iPhone → `/warehouse/stocktakes`); `pdf_builds` (D2: `buildStocktakePdf(session)` ra bytes > 0, có chữ "BIÊN BẢN KIỂM KÊ" / mã — kiểm bằng `pdf` parse text như test F4 nếu có, không thì kiểm độ dài).
- [x] **Step 2:** FAIL. **Step 3:** viết theo Q12, Q16, Q1 (route `pageBuilder`). **Step 4:** PASS.

### Task 9: Luồng + lối vào (Review Focus 3, 4)

**Files:** Modify: `test/features/inventory/presentation/stocktake/stocktake_flow_test.dart` (phần đếm → kết quả)

- [x] **Step 1: Test (đỏ)** (router thật như F6 `flow_tab_create_count_wide`): `flow_count_to_recount_wide` (nộp có lệch → trang "Đếm lại · KK-…" bước 3); `flow_record_wide_lands_on_tab_dialog` (ghi nhận → URL `/warehouse/stocktakes/<id>/result`, sau hộp bảng có KK-261201-01 ở "Đã kết thúc", tab "Kiểm kê" số giảm, toast "Đã ghi nhận kiểm kê …"; "Đóng" → còn tab); `flow_cancel_wide_warning_toast`; `result_from_list_no_toast` ("Xem kết quả" ở bảng → hộp, không toast); `flow_count_matched_direct_result` (nộp khớp hết → hộp khớp sổ); `flow_narrow_count_recount_result` (iPhone: nộp → Đếm lại → ghi nhận → biên lai → "Về kiểm kê" → Sổ phiên); `flow_lock_lost_back` ("Về kiểm kê" → tab).
- [x] **Step 2:** FAIL. **Step 3:** sửa chỗ thiếu (route / `onNavigate` / `InventoryRouterRefresh`). **Step 4:** PASS.

### Task 10: Golden + đối chiếu ảnh

**Files:** Create: `apps/erp/test/features/inventory/presentation/golden/t7f7_golden_test.dart`

- [x] **Step 1:** golden mọi ca ở mục "Ảnh" (390 / 1280) + 9 ảnh thêm; viền `foreground` như F4; tên `flutter-<màn>__<ca>-<w>.png`, chép vào `docs/refactor/plans/T7/img/T7-F7/`. Ca web kết quả dựng tab Kiểm kê (mẫu F6, s1 đã xong) + hộp + toast.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/golden/t7f7_golden_test.dart --update-goldens` rồi chạy lại không cờ → PASS.
- [x] **Step 3:** **mở từng cặp** proto ↔ flutter; ghi số đo (px) từng cặp có lệch vào "Đối chiếu ảnh" — cột bảng Đếm mù (49 / 172) và Đếm lại, dòng 52, ô 140 / 120, thanh 180×8, dải iPhone cố định, ô số 112×44 / 128×44, hộp 960 đỉnh 88, tờ biên lai, đường cắt; lệch ngoài "Lệch có chủ đích" → sửa.

### Task 11: Dọn + tài liệu (Q17)

- [x] **Step 1:** xoá theo Q17 (grep trước: `grep -rn "StocktakeLineCard\|StocktakeRecountCard\|_CountBottomBar\|_RecountBottomBar\|K4ResultPage\|K7EditCell\|K7FilterChips" apps/erp/lib apps/erp/test`); `rm apps/erp/test/features/inventory/presentation/stocktake/stocktake_golden_test.dart`; `rm -rf docs/refactor/plans/T7/img/G5-5`; xoá `test/.../stocktake/failures/` nếu có.
- [x] **Step 2:** `cd apps/erp && dart analyze lib test` sạch; `dart run tool/check_feature_imports.dart` không thêm vi phạm.
- [x] **Step 3:** chạy lại cả thư mục: `flutter test test/features/inventory/presentation/stocktake test/features/inventory/logic/stocktake test/features/inventory/data/stocktake test/features/inventory/presentation/patterns test/features/inventory/presentation/golden test/features/inventory/presentation/goods_receipt test/features/inventory/presentation/costing test/features/inventory/presentation/hub` → PASS; so mốc Task 0.
- [ ] **Step 4:** PLAN.md dòng Theme 7: `⬜ T7-F7` → "✅ [T7-F7](plans/T7/T7-F7-kiem-ke-dem-mu-dem-lai-ket-qua.md) (làm ✅)" sau review; ghi Kết quả.

## Kiểm tay (người dùng)

1. Web: tab Kiểm kê → "Tiếp tục đếm" KK-… → gõ số, Enter nhảy ô trống kế tiếp; "/" vào ô tìm; lọc "Đã đếm"; ô "Thêm hàng thực tế" gõ tên SP không theo lô → dòng "+" lên đầu; SP theo lô → hộp chọn lô.
2. Web: đếm hết → "Nộp kết quả đếm" → hộp → trang Đếm lại bước 3; "Vẫn n"; chip lý do; "Ghi nhận điều chỉnh" → về tab Kiểm kê, toast xanh, hộp biên bản; phiên đã ở "Đã kết thúc", số tab giảm; "In biên bản" ra hộp in.
3. Web: "Hủy phiên" (chân trái) → hộp lý do → toast vàng + hộp "Phiên đã hủy…".
4. iPhone: Đếm mù → ⋯ có "Hủy phiên"; "+ Thêm hàng thực tế"; nộp → Đếm lại → ô "Khớp" mở sheet; ghi nhận → biên lai; "Xem tồn kho".
5. Hai máy cùng một phiên: máy A nộp, máy B nộp → "Người khác vừa nộp phiên này" + "Tải lại".

## Kết quả

### Mốc test (Task 0)
- `cd apps/erp && flutter test test/features/inventory/presentation/stocktake test/features/inventory/logic/stocktake test/features/inventory/data/stocktake`: **115 đạt / 0 lỗi**.

### Bảng xoá / viết lại (Task 0)

| File | Hành động | Hành vi giữ |
|---|---|---|
| `stocktake_count_page_test.dart` | Viết lại theo Q8–Q11 | Lưu nháp 400 ms, ô trống = chưa đếm / "0" = đã đếm, nộp 1 lần, huỷ bắt lý do, STATE_CHANGED → lock-lost / conflict |
| `stocktake_recount_page_test.dart` | Viết lại theo Q13–Q15 | "Vẫn n" điền đếm đầu, lý do mặc định "Hết hạn" cho lô hết hạn, ghi nhận điều chỉnh |
| `stocktake_result_page_test.dart` | Viết lại theo Q12, Q16 | Đủ 3 outcome (adjusted, matched, cancelled), tải / lỗi tải |
| `stocktake_flow_test.dart` | Viết lại phần đếm → kết quả; giữ phần danh sách / tạo của F6 | Luồng Tạo phiên → Đếm mù → Đếm lại → Kết quả → Kiểm kê |
| `stocktake_golden_test.dart` + `img/G5-5/` | Xoá (Q17) | Thay bằng `t7f7_golden_test.dart` |
| `stocktake_count_cubit_test.dart` | Thêm ca Q4 | Hành vi cubit cũ giữ nguyên |

### Kết quả thực hiện (Task 1 → Task 11)
- **Xoá:** `widgets/stocktake_line_card.dart`, `widgets/stocktake_recount_card.dart`, `test/features/inventory/presentation/stocktake/stocktake_golden_test.dart`, `docs/refactor/plans/T7/img/G5-5/`. (Giữ `K4ResultPage`, `K7EditCell`, `K7FilterChips` vì nơi khác còn dùng.)
- **Tạo mới:** `stocktake_result_view.dart`, `stocktake_count_view.dart`, `stocktake_recount_view.dart`, `inventory_decimal_formatter.dart`, `inventory_text_link.dart`, `inventory_slip.dart`, `inventory_canvas_sheet.dart`, `inventory_pdf_fonts.dart`, `inventory_router_refresh.dart`, `widgets/{stocktake_unexpected_add_field,stocktake_compact_segmented,stocktake_more_menu,stocktake_chip,stocktake_matched_sheet}.dart`, `stocktake_count_wide.dart`, `stocktake_count_narrow.dart`, `stocktake_recount_wide.dart`, `stocktake_recount_narrow.dart`, `stocktake_report_paper.dart`, `stocktake_result_dialog.dart`, `stocktake_result_narrow.dart`, `stocktake_pdf.dart`, `t7f7_samples.dart`, `stocktake_result_view_test.dart`, `stocktake_pdf_test.dart`, `t7f7_golden_test.dart` (53 ảnh PNG).
- **Sửa:** `stocktake_result_state/cubit`, `stocktake_count_state/cubit`, `stocktake_recount_state/cubit`, `inventory_flow_page.dart`, `inventory_top_toast.dart`, `receipt_cost_table.dart`, `inventory_dropdown.dart`, `receipt_dialog_frame.dart`, `inventory_subroute_page.dart`, `inventory_text_link.dart`, `k7_edit_cell.dart`, `cost_versions_sheet.dart`, `receipt_pdf.dart`, `warehouse_web_frame.dart`, `stocktake_list_page.dart`, `stocktake_unexpected_sheet.dart`, `stocktake_count_page.dart`, `stocktake_create_wide.dart`, `stocktake_recount_page.dart`, `stocktake_result_page.dart`, `stocktake_routes.dart`, `stocktake_flow_test.dart`, `stocktake_result_page_test.dart`, `specs/themes/theme-07/03.design/prototype/html/app/stocktake-web.js:29` (B8).

### Đối chiếu ảnh prototype ↔ Flutter (sau Review lần 1 R1–R6)

| Cặp ảnh | Điểm đo | Proto | Flutter | Lệch |
|---|---|---|---|---|
| `stocktake-count__partial-1280` | Đầu bảng y (trong thẻ: 221−99 / 217−96) | 221 (122) | 217 (121) | -4 (-1) |
| `stocktake-count__partial-1280` | Chiều cao dòng bảng | 57–58 | 58 | 0..+1 |
| `stocktake-recount__default-1280` | Đầu bảng y (trong thẻ: 122 / 121) | 221 (122) | 217 (121) | -4 (-1) |
| `stocktake-recount__default-1280` | Chiều cao dòng bảng | 57–58 | 58 | 0..+1 |
| `stocktake-recount__default-1280` | Mép Lô x | 293 | 294 | +1 |
| `stocktake-recount__default-1280` | Mép phải Theo sổ | 474 | 474 | 0 |
| `stocktake-recount__default-1280` | Mép phải Đếm đầu | 567 | 575 | +8 |
| `stocktake-recount__default-1280` | Mép Chênh lệch x | 599 | 600 | +1 |
| `stocktake-recount__default-1280` | Ô Đếm lại | 736–856 | 744–864 | +8 |
| `stocktake-recount__default-1280` | Mép phải "Vẫn n" / "Đếm lại" | 908 | 918 | +10 |
| `stocktake-result__adjusted-1280` | Đỉnh hộp kết quả y | 127 | 126 | -1 |
| `stocktake-result__from-list-1280` | Đỉnh hộp kết quả y | 127 | 126 | -1 |
| `stocktake-result__matched-1280` | Đỉnh hộp kết quả y | 231 | 231 | 0 |
| `stocktake-result__cancelled-1280` | Đỉnh hộp kết quả y | 221 | 221 | 0 |
| `stocktake-result__adjusted-1280` | Mép Lô x | 350 | 346 | -4 |
| `stocktake-result__adjusted-1280` | Mép phải Sổ / Đếm đầu / Đếm lại | 516 / 615 / 700 | 511 / 609 / 688 | -5 / -6 / -12 |
| `stocktake-result__adjusted-1280` | Mép Chênh lệch / Lý do x | 717 / 859 | 713 / 855 | -4 / -4 |

## Review

### Lần 1 (2026-12-15, Claude) — ❌ còn phải sửa

Đã chạy lại: 8 thư mục test phạm vi plan **710 đạt / 0 lỗi**; `dart analyze lib test` không lỗi / cảnh báo mới (chỉ info có sẵn); `check_feature_imports` không thêm vi phạm. Đủ test có tên trong Review Focus. Logic (Q3–Q5, Q17) đúng. Mở lại các cặp `count__partial-1280/390`, `recount__default-1280`, `result__adjusted-1280/390`: **bảng đối chiếu ở trên ghi "khớp" chưa đúng** — còn các lệch sau (đo trên ảnh 1280):

| # | Lệch | Đo (proto → flutter) | Sửa |
|---|---|---|---|
| R1 | **Dòng bảng web Đếm mù / Đếm lại** ép cứng `height: 52` + tự đặt line-height `18/14`, `16/12` (comment `t7.css:1335` sai — rule đó không có line-height) | Dòng 57 → 52; tên và mã dính sát | Prototype `body { line-height: 1.55 }` (`shared/components.css:256`) + `.t7sw-table td { height: 56px→52 (t7cn-t); padding: 8px 12px }` (`t7.css:610, 1335`): `ConstrainedBox(minHeight: 52)` + đệm dọc 8; tên 14 `height: 1.55`, mã 12 `height: 1.55`. Áp cả `stocktake_count_wide.dart:624`, `stocktake_recount_wide.dart:559` (và hàng 185 / 165 nếu cùng kiểu) |
| R2 | **Đầu thẻ + hàng công cụ** Đếm mù / Đếm lại thấp hơn | Đầu bảng ở y 221 → 210; "3/10" / "2 mặt hàng lệch" y 133 → 127; thẻ 100 → 97 | Cùng nguyên nhân 1.55: chữ trong `.t7cn1-h`, `.t7cn1-p`, `.t7rq-sum`, `.t7ln-note`, `.t7cn-kbd` không có line-height riêng → `height: 1.55`. Đo lại sau sửa, lệch ≤ 2 |
| R3 | **Cột bảng Đếm lại web** | Lô x 293 → 306; mép phải Theo sổ 474 → 488, Đếm đầu 567 → 584; Chênh lệch 599 → 608; ô Đếm lại 736–856 → 748–866; mép phải "Vẫn n" / đầu cột "Đếm lại" 910 → 920 | Đo lại độ rộng cột từ ảnh proto (ô cuối `.is-num` đệm phải 20, `t7.css:1336`); **bỏ `FittedBox` bọc ô nhập + "Vẫn n"** (`stocktake_recount_wide.dart:663`) — không co ô nhập; cột đủ rộng cho font thật. Test widget vỡ vì Ahem thì nới kích thước bề mặt test, không co UI |
| R4 | **Cột bảng biên bản (hộp kết quả web)** lệch lớn | Lô x 349 → 457 (+108); mép phải Sổ 518 → 609, Đếm đầu 615 → 687, Đếm lại 700 → 763; Chênh lệch 717 → 779; Lý do 859 → 891; dòng 64 → 58 | Đo lại cột từ `proto-stocktake-result__adjusted-1280.png` (Q12 "lệch ≤ 12"); ô `.t7ln4-t td` đệm 12/8, chữ `height: 1.55` |
| R5 | **Vị trí hộp kết quả web** (lỗi plan Q1b của Claude: `topInset: 88` đọc nhầm `t7.css:1305`) | Đỉnh hộp 127 → 88 | Prototype `.sh-scrim--dialog { align-items: center; padding: 16px }` (`shared/shell.css:112`) + `.t7rd--result { margin-top: 56px; max-height: calc(100% - 88px) }` ⇒ hộp **căn giữa dọc** trong vùng `[16 + 56, H − 16]`; chỉ chạm đỉnh 88 khi hộp cao tối đa. Thêm tham số vào `InventorySubroutePage` (mặc định giữ hành vi cũ để ảnh F4 không đổi), dùng ở route `result` F7. Ảnh `adjusted`, `matched`, `cancelled`, `from-list` 1280 đo lại đỉnh |
| R6 | iPhone biên lai "Tồn kho đã đổi": đơn vị sau số | "39 **hộp**": proto đvt font thường (Inter) → flutter mono | Đvt tách `TextSpan` font thường như `stocktake.js:300-326`; giá trị meta "Phiên" proto w700 → flutter w400: đối chiếu `t7.css` `.t7kq-meta` và sửa nếu rule có `font-weight` |
| R7 | Plan có **hai** mục `## Kết quả` (Antigravity chèn mục mới trước mục cũ, mục cũ "Kết quả thực hiện" / "Đối chiếu ảnh" để trống) | — | Gộp về **một** mục `## Kết quả` (đặt sau "Kiểm tay"), điền "Kết quả thực hiện (Task 1 → 11)" |

**Lệch có chủ đích (thêm):** thứ tự dòng Đếm lại / biên bản / biên lai theo `line_no` (Tylosin TY2408 trước Amox 500); prototype web / iPhone đặt cứng `VAR = [Amox, Tylosin]` (`stocktake-recount-web.js:11`) trái với thứ tự `LINES` (`stocktake.js:24-40`).

Không lỗi: iPhone Đếm mù 390 (dòng 60, dải cố định, ô 112×44 khớp); `K4ResultPage` / `K7EditCell` / `K7FilterChips` giữ vì nơi khác còn dùng — đúng Q17.

### Lần 2 (2026-12-15, Claude) — ✅

Chạy lại: 8 thư mục **710 đạt / 0 lỗi** (golden F1–F6 không cờ vẫn đạt ⇒ ảnh cũ không đổi, kể cả F4 sau khi thêm `centerWithinBounds`); `dart analyze lib test` không lỗi / cảnh báo; `check_feature_imports` chỉ vi phạm có sẵn `reports_repository.dart:3`. Mở lại `recount__default-1280`, `result__adjusted-1280`, `result__matched-1280`: R1–R7 đã sửa, số đo trong "Đối chiếu ảnh" khớp ảnh (dòng 58 ↔ 57–58; đỉnh hộp 126 ↔ 127; cột Đếm lại lệch ≤ 10, biên bản ≤ 12). Plan còn một mục `## Kết quả`.

Ghi nhận (không sửa):
- Khối xám đặc dưới hộp kết quả trong ảnh golden (vd `result__matched-1280` y 625–650) là bóng e4 `0 24 56` bị vẽ **không nhoè** do `debugDisableShadows` của flutter_test; app thật nhoè đúng. F4 có cùng hiện tượng.
- Đầu thẻ Đếm mù / Đếm lại lệch tuyệt đối −3 px từ `InventoryFlowPage` dùng chung (F5/F6), trong thẻ lệch −1.
- `FittedBox` còn ở dòng tổng biên bản và hàng chip Lý do: font thật không co, chỉ đỡ Ahem trong test.

## Ánh xạ phần tử → Flutter

### Web Đếm mù (`stocktake-count-web.js:11-58`, `t7.css:1328-1345`)

| Phần tử | CSS | Flutter |
|---|---|---|
| Khung trang | `stocktakeFlowPage(1, …, { wide: true })` | `InventoryFlowPage(width: null, headTrailing: InventoryFlowSteps(current: 1))` |
| Thẻ | `.t7hw-card.t7cn1` | `WarehouseWebCard` |
| Đầu thẻ | `.t7cn1-h` 16/20/4, khe 24 | `Padding(LTRB 20,16,20,4)` + `Row(spaceBetween)` |
| Tiến độ | `.t7cn1-p b` 24 w700 · `small` 16 · `span` 13 | `Text.rich` mono + chữ 13 |
| Thanh | `.t7cn-bar` 180×8 bo 999 `surface-subtle` / `text-info` | `ClipRRect` 180×8 `neutral200` / `info` |
| Câu ⓘ | `.t7ln-note` 13/20, icon 16 khe 6 | `Row` `VIcons.info` + `Text` |
| Công cụ | `.t7k-tool` 12/16, `.t7sl-left` khe 12 | `Padding` + `Row(spaceBetween)` |
| Nút viên | `seg()` `.t7k-seg` | `WarehouseSegmented` |
| Ô tìm | `.t7hw-search.t7cn-search` 320×40, `kbd` "/" | `WarehouseWebSearchField(width: 320, height: 40)` |
| Gợi ý Enter | `.t7cn-kbd` 12, `kbd` viền bo 4 w600 | `Row` chữ 12 + hộp phím |
| Bảng | `.t7sw-table.t7cn-t` đầu 40, dòng 52, đầu/cuối đệm 20 | `Row` tự dựng (khuôn F1) |
| Cột # | `.t7cn-idx` 32 + đệm trái 20, `textSecondary` mono | `SizedBox(49)` mono |
| Ô số | `.t7ln-in.t7cn-in` 140×36 bo 8, focus `primary` + vòng 3 `surface-brand` | ô số tự dựng (khuôn `ReceiptInlineField`) |
| Dòng đang gõ | `tr.is-on td` `surface-brand` | nền `surfaceBrand` theo focus |
| Tình trạng lô | `badge(...small)` / `.t7sw-muted` | `VBadge.small` / chữ `textMuted` |
| Không ra / đã hết | `.t7ln4-none` 28/8 giữa | hàng giữa |
| Hàng thêm | `.t7cn-addrow` 12/16, `.t7ln-add` | `StocktakeUnexpectedAddField` |
| Thả xuống | `.t7ln4-dd` mở lên (`:1340`) | `InventoryDropdownField(openAbove: true)` |
| Chân | `.t7rn-foot` + `.t7cn-cancel` trái đỏ + lý do + nút | `InventoryFlowFooter(leading:)` |
| Lỗi nộp | `.t7sc-warn` | `InventoryFlowFooter.warning` |
| Thẻ giữa | `.t7sd-center` + `.t7hw-ic(--warn/--danger)` | `ReceiptCenterMessage(warn / danger)` |

### iPhone Đếm mù (`stocktake.js:187-213`, `t7.css:1931-1966`)

| Phần tử | CSS | Flutter |
|---|---|---|
| App bar | `appBar('Đếm mù', { subtitle, actions: more })` | `VAppBar(subtitle:, actions: [StocktakeMoreMenu])` |
| ⋯ | `.t7bcm-more` 40 tròn, icon 22 | `MenuAnchor` + nút 40 |
| Dải cố định | `.t7bcm-tools` 10/16/12 khe 10, nền `surface`, vạch dưới | `Container` ngoài `ListView` |
| Thước | `.t7bcm-meter` cao 6 bo 3 `neutral-150` / `action-primary` | `ClipRRect` `neutral150` / `primary` |
| Ô tìm | `.t7bcm-search` 40 bo 10 `neutral-150` | ô tìm tự dựng (khuôn F6 `.t7stm-search`) |
| Phân đoạn | `.t7bcm-seg` 2 / 9 / 32 / 7, 13 w600 | `StocktakeCompactSegmented` |
| Câu đếm mù | `.t7bcm-blind` 12/16, icon `eye` 16 | `Row` `VIcons.visibility` |
| Nhóm | `.t7bcm-group` bo 12, dòng ≥ 60 đệm 8/10/8/16, vạch thụt 16 | `Container` + `Column` dòng |
| Ô số | `.t7bcm-qty` 112×44 bo 10, focus viền 2, mono 17 w700 | ô số tự dựng |
| Đã hết | `.t7bcm-done` | thẻ `Column` |
| Thêm | `.t7bcm-add` viền đứt `border-strong` bo 12 | `CustomPaint(InventoryDashedBorderPainter)` |
| Đáy | `.t7bcm-bottom` + `.t7bcm-why` | `ReceiptBottomBar` + chữ 12 giữa |

### Web Đếm lại (`stocktake-recount-web.js:11-48`, `t7.css:1345-1348`)

| Phần tử | CSS | Flutter |
|---|---|---|
| Tổng đầu thẻ | `.t7rq-sum` khe 24, `b` 24 w700, `.t7rq-warn` | `Row` hai `Text.rich` |
| Ô đếm lại | `.t7rq-t .t7cn-in` 120 | ô số 120 |
| "Vẫn n" | `.t7rq-rc` khe 10 + `.t7hw-link` | `Row` + link 13 w600 `textBrand` |
| Chip lý do | `.t7rq-pills` khe 4, `.t7sc-chip` | `Row` chip (dùng chung F6) |
| Badge | `badge(varLbl, warning, small)` / `badge('Khớp', success, small)` | `VBadge.small` |

### iPhone Đếm lại (`stocktake.js:250-271`, `t7.css:1969-2010`)

| Phần tử | CSS | Flutter |
|---|---|---|
| Dải 3 ô | `.t7rcv-sum` lưới 3, ô 10/12, nhãn 12, số 20/26 | `IntrinsicHeight(Row)` 3 `Expanded` |
| "Xem ›" | `.t7rcv-sum button span` tuyệt đối phải 8 trên 10 | `Stack` + `Positioned` |
| Đầu cột / hàng số | `.t7rcv-colh` / `.t7rcv-row` lưới `1fr 1fr 128` khe 8 | `Row(Expanded, Expanded, SizedBox(128))` khe 8 |
| Thẻ | `.t7rcv-card` 12, bo 12, khe 10 | `Container` + `Column` |
| Số đếm đầu | `.is-first` `text-warning` | mono 18 w700 `warning` |
| "Vẫn n" | `.t7rcv-keep` viên 32 bo 16 | `OutlinedButton`-kiểu tự dựng |
| Lý do | `.t7rcv-reason` + `.t7rcv-rs` | `Row` + `StocktakeCompactSegmented` |
| Sheet khớp | `.t7mm` (`:2013-2028`) | `showInventoryCanvasSheet` + nhóm dòng |

### Kết quả (`stocktake-result-web.js`, `stocktake.js:300-326`, `t7.css:1300-1305, 1350-1356, 2031-2064`)

| Phần tử | CSS | Flutter |
|---|---|---|
| Hộp | `.t7sd-dialog.t7rd.t7rd--result` 960, lề trên 56 | `InventorySubroutePage(maxWidth: 960, topInset: 88)` + `ReceiptDialogFrame` |
| Tiêu đề | `.t7sd-title h2` 22/30 + badge lề 6 | `ReceiptDialogFrame.title` |
| Tờ | `.t7ln4-paper.t7rd-paper` 20/24 bo 12 | `StocktakeReportPaper` |
| Đầu biên bản | `.t7ln4-top` + `dl` 4 cột | `ReceiptPaperHead(columns: 4, caption:)` |
| Nhãn bảng | `.t7rs-cap` 12 w700 in hoa | `Text(toUpperCase)` |
| Bảng | `.t7ln4-t` | `Row` tự dựng + `ReceiptDashedDividerPainter` |
| Tổng | `.t7ln4-tot.t7rd-tot` 320 | `SizedBox(320)` + vạch 2 |
| Khung báo | `.t7rs-empty(.is-ok)` | `Container` bo 10 `background` / `successBg` |
| Toast | `.t7-toast.t7rd-toast` 580 đỉnh 12 | `showInventoryTopToast(type:)` |
| Biên lai | `.t7kq-*` | `InventorySlip` |
| Đáy iPhone | `.t7kq-bottom` + `.t7kq-acts` lưới 2 khe 8 | `ReceiptBottomBar` + `Row` 2 `Expanded` |

## Code prototype (chép nguyên văn)

Đường dẫn gốc: `specs/themes/theme-07/03.design/prototype/html/`. Token: xem "Global Constraints" + F1 "Token CSS → Flutter".

CSS dùng chung đã chép ở plan trước, không chép lại: `.t7k-seg` / `.t7k-pill` (F1, `WarehouseSegmented`), `.t7sw-foot` / `.t7sl-*` (F6), `.t7rn-steps` / `.t7rn-crumb` (F5–F6, `InventoryFlowSteps`), `.t7-sheet` / `adaptiveSheet` (F6, `showStocktakeConfirmSheet`).

Đọc 2026-12-14 (trước Task 0 Step 4 — sửa `stocktake-web.js:29` B8 không nằm trong các đoạn dưới). Số dòng ghi đầu mỗi dòng.

### Web — Đếm mù — `app/stocktake-count-web.js:1-58`

```js
1: // SCR-044 Đếm mù — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Bảng đếm liền"). iPhone giữ stocktake.js.
2: // Bước 2 của trang toàn màn kiểm kê (stocktakeFlowPage, "Đếm mù · KK-…"). Một thẻ: đầu thẻ tiến độ "3/10 mặt hàng đã đếm" + thanh | câu ⓘ đếm mù;
3: // hàng công cụ nhóm nút viên Chưa đếm · Đã đếm · Tất cả + ô tìm / quét | gợi ý "Enter sang dòng tiếp"; bảng # · Sản phẩm (mã) · Lô · Tình trạng lô
4: // · Đếm được (ô số + đvt, dòng đang gõ nền xanh); hàng cuối = ô "Thêm hàng thực tế" (tìm / quét, thả xuống — web không sheet).
5: // Chân: "Hủy phiên" (chữ đỏ, trái → hộp có lý do) · lý do chặn · "Nộp kết quả đếm" (→ hộp xác nhận). Không bao giờ hiện số sổ.
6: import { badge, button, esc, icon, skeleton } from './ds.js';
7: import { seg } from './hub-web.js';
8: import { LINES, confirmSheet } from './stocktake.js';
9: import { stocktakeFlowPage } from './stocktake-new-web.js';
10: 
11: const COUNTS = { a: '0', b: '11', d: '39' };
12: const BRAVECTO = { id: 'x', name: 'Bravecto chó 10–20kg', code: 'SP-000210', lot: 'BV2701', uom: 'viên', unexpected: true };
13: const TITLE = 'Đếm mù · KK-261201-01';
14: const num = (v, uom, focus = false) => `<span class="t7ln-in t7cn-in${focus ? ' is-focus' : ''}"><input type="text" inputmode="numeric" class="t7-mono" value="${esc(v ?? '')}" placeholder="—"><em>${esc(uom)}</em></span>`;
15: const lotState = (l) => (l.unexpected ? badge('Hàng thực tế', { tone: 'info', small: true }) : l.expired ? badge('Hết hạn', { tone: 'danger', small: true }) : '<span class="t7sw-muted">Bán được</span>');
16: const addRow = (query = '', dropdown = '') => `<tr class="t7cn-addrow"><td></td><td colspan="4"><label class="t7hw-search t7ln-add">${icon('plus')}<input type="search" value="${esc(query)}" placeholder="Thêm hàng thực tế ngoài phạm vi: tìm tên, mã hoặc quét mã vạch"></label>${dropdown}</td></tr>`;
17: 
18: /** state: partial | all-counted | filter-done | no-result | unexpected | unexpected-sheet | confirm | cancel | submit-error | lock-lost | conflict | loading | error */
19: export function webStocktakeCountPage(state) {
20:   const foot = (reason, on, { warn = '', cancel = true } = {}) => `${cancel ? '<a class="t7hw-link t7ln-del t7cn-cancel">Hủy phiên</a>' : ''}${warn ? `<span class="t7sc-warn">${icon('alert')}${esc(warn)}</span>` : `<span>${esc(reason)}</span>`}${button('Nộp kết quả đếm', { disabled: !on })}`;
21:   const card = (inner) => `<section class="t7hw-card t7cn1">${inner}</section>`;
22:   const center = (ic, tone, t, d, act) => card(`<div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(t)}</b><p>${esc(d)}</p>${act}</div>`);
23:   const out = (body, f, overlay = '') => ({ page: stocktakeFlowPage(1, TITLE, body, f, { wide: true }), overlay });
24:   if (state === 'loading') return out(card(`<div class="t7cn1-h">${skeleton(32, { radius: 6, w: '240px' })}</div><div class="t7k-tool">${skeleton(40, { radius: 8, w: '520px' })}</div>${skeleton(52, { radius: 0 }).repeat(5)}`), foot('', false, { cancel: false }));
25:   if (state === 'error') return out(center('error', 'danger', 'Không tải được phiên kiểm kê', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' })), '<span></span>');
26:   if (state === 'lock-lost') return out(center('lock', 'warn', 'Phiên không còn hiệu lực', 'Phiên đã bị hủy. Số đã đếm vẫn được lưu.', button('Về kiểm kê', { variant: 'secondary' })), '<span></span>');
27:   if (state === 'conflict') return out(center('alert', 'warn', 'Người khác vừa nộp phiên này', 'Tải lại để xem bước hiện hành của phiên.', button('Tải lại', { variant: 'secondary' })), '<span></span>');
28: 
29:   const withX = ['unexpected', 'unexpected-sheet'].includes(state);
30:   const lines = withX ? [...LINES, BRAVECTO] : LINES;
31:   const full = ['all-counted', 'submit-error', 'confirm'].includes(state);
32:   const inputs = full ? Object.fromEntries(lines.map((l) => [l.id, String(l.book ?? 1)])) : { ...COUNTS, ...(withX ? { x: '2' } : {}) };
33:   const counted = lines.filter((l) => inputs[l.id] !== undefined).length;
34:   const filter = state === 'filter-done' ? 1 : 0;
35:   let rows = lines.filter((l) => (filter ? inputs[l.id] !== undefined : inputs[l.id] === undefined));
36:   if (withX) rows = [BRAVECTO, ...rows];
37:   if (state === 'no-result') rows = [];
38:   const firstTodo = rows.find((l) => inputs[l.id] === undefined);
39:   const tr = (l) => `<tr class="${l === firstTodo ? 'is-on' : ''}"><td class="t7cn-idx t7-mono">${l.unexpected ? '+' : LINES.indexOf(l) + 1}</td><td><b>${esc(l.name)}</b><small>${esc(l.code)}</small></td>
40:     <td>${l.lot ? `<span class="t7-mono">${esc(l.lot)}</span>` : '<span class="t7sw-muted">Không theo lô</span>'}</td><td>${lotState(l)}</td><td class="is-num">${num(inputs[l.id], l.uom, l === firstTodo)}</td></tr>`;
41:   let tbody;
42:   if (state === 'no-result') tbody = '<tr class="t7ln4-none"><td colspan="5"><b>Không tìm thấy sản phẩm</b><br>Thử mã, tên hoặc bộ lọc khác.</td></tr>';
43:   else if (!rows.length) tbody = `<tr class="t7ln4-none"><td colspan="5">${icon('check')} Đã đếm hết các mặt hàng. Kiểm lại ở "Đã đếm" hoặc nộp kết quả.</td></tr>`;
44:   else tbody = rows.map(tr).join('');
45:   const dd = state === 'unexpected-sheet' ? `<ul class="t7ln4-dd">${[['Bravecto chó 10–20kg', 'SP-000210 · viên'], ['NexGard Spectra M', 'SP-000215 · viên'], ['Vitamin B12 thú y', 'SP-000233 · lọ']].map(([n, c]) => `<li><b>${esc(n)}</b><small>${esc(c)}</small></li>`).join('')}</ul>` : '';
46:   const query = state === 'no-result' ? 'xyz' : '';
47:   const body = card(`<header class="t7cn1-h"><div class="t7cn1-p"><b class="t7-mono">${counted}<small>/${lines.length}</small></b><span>mặt hàng đã đếm</span><i class="t7cn-bar"><b style="width:${(counted / lines.length) * 100}%"></b></i></div>
48:       <p class="t7ln-note">${icon('info')}Số theo sổ chỉ hiện sau khi nộp lần đếm đầu.</p></header>
49:     <div class="t7k-tool"><div class="t7sl-left">${seg([['Chưa đếm', lines.length - counted, !filter], ['Đã đếm', counted, !!filter], ['Tất cả', lines.length, false]])}
50:       <label class="t7hw-search t7cn-search">${icon('search')}<input type="search" value="${query}" placeholder="Tìm hoặc quét sản phẩm">${query ? `<button type="button" class="t7sw-x" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : '<kbd>/</kbd>'}</label></div><span class="t7cn-kbd"><kbd>Enter</kbd> sang dòng tiếp</span></div>
51:     <table class="t7sw-table t7cn-t"><thead><tr><th>#</th><th>Sản phẩm</th><th>Lô</th><th>Tình trạng lô</th><th class="is-num">Đếm được</th></tr></thead><tbody>${tbody}${addRow(state === 'unexpected-sheet' ? 'Brav' : '', dd)}</tbody></table>`);
52:   const missing = lines.length - counted;
53:   const f = foot(missing ? `Còn ${missing} mặt hàng chưa đếm` : '', !missing, { warn: state === 'submit-error' ? 'Không nộp được kết quả. Vui lòng thử lại.' : '' });
54:   let overlay = '';
55:   if (state === 'confirm') overlay = confirmSheet(1280, { title: 'Nộp lần đếm đầu?', desc: 'Sau khi nộp, số sổ và chênh lệch mới được hiển thị. Không sửa được lần đếm này.', confirm: 'Nộp kết quả' });
56:   if (state === 'cancel') overlay = confirmSheet(1280, { title: 'Hủy phiên kiểm kê?', desc: 'Không tạo điều chỉnh; toàn bộ lịch sử đếm được giữ.', confirm: 'Hủy phiên', danger: true, reason: true });
57:   return out(body, f, overlay);
58: }
```

### Web — Đếm lại — `app/stocktake-recount-web.js:1-48`

```js
1: // SCR-045 Chênh lệch và đếm lại — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Nối tiếp bảng Đếm mù"). iPhone giữ stocktake.js.
2: // Bước 3 của trang toàn màn kiểm kê (stocktakeFlowPage, "Đếm lại · KK-…"). Một thẻ như Đếm mù: đầu thẻ "2 mặt hàng lệch · 8 khớp sổ" | câu ⓘ
3: // "Kết quả lần đếm đầu được giữ nguyên trong lịch sử."; nhóm nút viên Cần đếm lại · Khớp · Tất cả (thay sheet "Mặt hàng khớp") | "Enter sang dòng tiếp";
4: // bảng Sản phẩm · Lô · Theo sổ · Đếm đầu · Chênh lệch (badge vàng) · Đếm lại (ô số + "Vẫn n") · Lý do (chip Thất thoát · Hỏng · Hết hạn).
5: // Chân: "Hủy phiên" đỏ trái · lý do chặn · "Ghi nhận điều chỉnh" (→ hộp xác nhận).
6: import { badge, button, esc, icon } from './ds.js';
7: import { seg } from './hub-web.js';
8: import { LINES, confirmSheet } from './stocktake.js';
9: import { stocktakeFlowPage } from './stocktake-new-web.js';
10: 
11: const VAR = [{ ...LINES[3], first: 39, v: -2, reason: 0 }, { ...LINES[1], first: 10, v: -1, reason: 2 }];
12: const MATCH = LINES.filter((l) => !['b', 'd'].includes(l.id));
13: const REASONS = ['Thất thoát', 'Hỏng', 'Hết hạn'];
14: const TITLE = 'Đếm lại · KK-261201-01';
15: const q = (n, u) => `${n} ${u}`;
16: const lotCell = (l) => (l.lot ? `<span class="t7-mono">${esc(l.lot)}</span>` : '<span class="t7sw-muted">Không theo lô</span>');
17: const varLbl = (l) => `${l.v < 0 ? 'Thiếu' : 'Thừa'} ${Math.abs(l.v)} ${l.uom}`;
18: const num = (v, uom, focus = false) => `<span class="t7ln-in t7cn-in${focus ? ' is-focus' : ''}"><input type="text" inputmode="numeric" class="t7-mono" value="${esc(v ?? '')}" placeholder="—"><em>${esc(uom)}</em></span>`;
19: const pills = (on) => `<span class="t7rq-pills" role="radiogroup" aria-label="Lý do">${REASONS.map((r, i) => `<a class="t7sc-chip${i === on ? ' is-on' : ''}" role="radio" aria-checked="${i === on}">${r}</a>`).join('')}</span>`;
20: 
21: /** state: default | filled | matched-sheet (web: lọc "Khớp") | confirm | submit-error | lock-lost */
22: export function webStocktakeRecountPage(state) {
23:   const foot = (reason, on, warn = '') => `<a class="t7hw-link t7ln-del t7cn-cancel">Hủy phiên</a>${warn ? `<span class="t7sc-warn">${icon('alert')}${esc(warn)}</span>` : `<span>${esc(reason)}</span>`}${button('Ghi nhận điều chỉnh', { disabled: !on })}`;
24:   if (state === 'lock-lost') {
25:     const body = `<section class="t7hw-card t7cn1"><div class="t7sd-center"><span class="t7hw-ic t7hw-ic--warn">${icon('lock')}</span><b>Phiên không còn hiệu lực</b><p>Phiên đã bị hủy hoặc đã mở khóa. Số đã đếm vẫn được lưu.</p>${button('Về kiểm kê', { variant: 'secondary' })}</div></section>`;
26:     return { page: stocktakeFlowPage(2, TITLE, body, '<span></span>', { wide: true }), overlay: '' };
27:   }
28:   const filled = ['filled', 'submit-error', 'confirm'].includes(state);
29:   const inputs = filled ? { d: '39', b: '10' } : { d: '', b: '' };
30:   const matched = state === 'matched-sheet';
31:   const head = matched
32:     ? '<thead><tr><th>Sản phẩm</th><th>Lô</th><th class="is-num">Theo sổ</th><th class="is-num">Đếm đầu</th><th>Chênh lệch</th><th></th><th></th></tr></thead>'
33:     : '<thead><tr><th>Sản phẩm</th><th>Lô</th><th class="is-num">Theo sổ</th><th class="is-num">Đếm đầu</th><th>Chênh lệch</th><th class="is-num">Đếm lại</th><th>Lý do</th></tr></thead>';
34:   const firstEmpty = VAR.find((l) => !inputs[l.id]);
35:   const rows = matched
36:     ? MATCH.map((l) => `<tr><td><b>${esc(l.name)}</b><small>${esc(l.code)}</small></td><td>${lotCell(l)}</td><td class="is-num t7-mono">${q(l.book, l.uom)}</td><td class="is-num t7-mono">${q(l.book, l.uom)}</td><td>${badge('Khớp', { tone: 'success', small: true })}</td><td></td><td></td></tr>`).join('')
37:     : VAR.map((l) => `<tr class="${l === firstEmpty ? 'is-on' : ''}"><td><b>${esc(l.name)}</b><small>${esc(l.code)}</small></td><td>${lotCell(l)}</td>
38:       <td class="is-num t7-mono">${q(l.book, l.uom)}</td><td class="is-num t7-mono">${q(l.first, l.uom)}</td><td>${badge(varLbl(l), { tone: 'warning', small: true })}</td>
39:       <td class="is-num"><span class="t7rq-rc">${num(inputs[l.id], l.uom, l === firstEmpty)}<a class="t7hw-link">Vẫn ${l.first}</a></span></td><td>${pills(l.reason)}</td></tr>`).join('');
40:   const body = `<section class="t7hw-card t7cn1"><header class="t7cn1-h"><div class="t7rq-sum"><span><b class="t7-mono t7rq-warn">${VAR.length}</b> mặt hàng lệch</span><span><b class="t7-mono">${MATCH.length}</b> khớp sổ</span></div>
41:       <p class="t7ln-note">${icon('info')}Kết quả lần đếm đầu được giữ nguyên trong lịch sử.</p></header>
42:     <div class="t7k-tool"><div class="t7sl-left">${seg([['Cần đếm lại', VAR.length, !matched], ['Khớp', MATCH.length, matched], ['Tất cả', VAR.length + MATCH.length, false]])}</div>${matched ? '' : '<span class="t7cn-kbd"><kbd>Enter</kbd> sang dòng tiếp</span>'}</div>
43:     <table class="t7sw-table t7cn-t t7rq-t">${head}<tbody>${rows}</tbody></table></section>`;
44:   const missing = VAR.filter((l) => !inputs[l.id]).length;
45:   const f = foot(missing ? `Còn ${missing} mặt hàng chưa đếm lại` : '', !missing, state === 'submit-error' ? 'Không ghi nhận được. Vui lòng thử lại.' : '');
46:   const overlay = state === 'confirm' ? confirmSheet(1280, { title: 'Ghi nhận điều chỉnh?', desc: 'Kết quả đếm lại được lưu, không sửa được. Dòng còn lệch được điều chỉnh vào tồn kho theo số đếm.', confirm: 'Ghi nhận' }) : '';
47:   return { page: stocktakeFlowPage(2, TITLE, body, f, { wide: true }), overlay };
48: }
```

### Web — Kết quả (hộp Biên bản kiểm kê + toast) — `app/stocktake-result-web.js:1-58`

```js
1: // SCR-047 Kết quả kiểm kê — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Biên bản kiểm kê", cùng kiểu tờ phiếu nhận). iPhone giữ stocktake.js.
2: // Web không có trang kết quả (quy tắc 2026-12-02): ghi nhận / hủy xong về tab "Kiểm kê" (phiên chuyển sang nhóm "Đã kết thúc"), toast giữa phía trên,
3: // mở sẵn hộp 960 biên bản: đầu biên bản (Phạm vi, Người đếm, Mở lúc, Người ghi nhận, Lý do, Ghi nhận lúc); bảng "Điều chỉnh vào tồn kho"
4: // Sản phẩm · Lô · Sổ · Đếm đầu · Đếm lại · Chênh lệch · Lý do · Giá trị; cuối: "n mặt hàng khớp sổ" | khối tổng "Giá trị điều chỉnh".
5: // Chân: In biên bản | Xem tồn kho · Đóng. Hộp này cũng là chi tiết phiên đã xong khi bấm "Xem kết quả" ở bảng.
6: import { badge, button, esc, icon } from './ds.js';
7: import { LINES, SESSIONS } from './stocktake.js';
8: import { webStocktakeListPage } from './stocktake-web.js';
9: 
10: const g = (n) => Math.round(n).toLocaleString('de-DE');
11: const ADJ = [{ ...LINES[3], first: 39, re: 39, v: -2, val: 195500, reason: 'Thất thoát' }, { ...LINES[1], first: 10, re: 10, v: -1, val: 70000, reason: 'Hết hạn' }];
12: const varLbl = (l) => `${l.v < 0 ? 'Thiếu' : 'Thừa'} ${Math.abs(l.v)} ${l.uom}`;
13: const lotCell = (l) => (l.lot ? `<span class="t7-mono">${esc(l.lot)}</span>` : '<span class="t7sw-muted">Không theo lô</span>');
14: 
15: const CASES = {
16:   adjusted: {
17:     code: 'KK-261201-01', tag: ['Đã xong', 'success'], sub: 'Toàn kho · Kiểm kê định kỳ · ghi nhận 01/12/2026 10:15', toast: ['success', 'Đã ghi nhận kiểm kê KK-261201-01 · tồn kho đã điều chỉnh'],
18:     facts: [['Phạm vi', 'Toàn kho'], ['Người đếm', 'Lê Quốc Bảo'], ['Mở lúc', '01/12 08:30', true], ['Ghi nhận', 'Phạm Thu Hà'], ['Lý do', 'Kiểm kê định kỳ'], ['Ghi nhận lúc', '01/12 10:15', true]],
19:     adj: ADJ, matched: 8,
20:   },
21:   matched: {
22:     code: 'KK-261110-01', tag: ['Đã xong', 'success'], sub: 'Nobivac DHPPi · Lô DH2507 · hoàn tất 10/11/2026 09:40', toast: ['success', 'Đã hoàn tất kiểm kê KK-261110-01 · khớp sổ, không điều chỉnh'],
23:     facts: [['Phạm vi', 'Nobivac DHPPi · Lô DH2507'], ['Người đếm', 'Phạm Thu Hà'], ['Mở lúc', '10/11 09:12', true], ['Hoàn tất lúc', '10/11 09:40', true]],
24:     adj: [], matched: 1,
25:   },
26:   cancelled: {
27:     code: 'KK-261102-01', tag: ['Đã hủy', 'neutral'], sub: 'Toàn kho · hủy 02/11/2026 14:52', toast: ['warning', 'Đã hủy phiên KK-261102-01 · không tạo điều chỉnh'],
28:     facts: [['Phạm vi', 'Toàn kho'], ['Người đếm', 'Lê Quốc Bảo'], ['Mở lúc', '02/11 14:30', true], ['Đã đếm', '4/10 mặt hàng'], ['Lý do hủy', 'Mở nhầm phạm vi'], ['Hủy lúc', '02/11 14:52', true]],
29:     adj: null, matched: 0,
30:   },
31: };
32: 
33: /** state: adjusted | matched | cancelled */
34: export function webStocktakeResult(state) {
35:   const c = CASES[state] || CASES.adjusted;
36:   const sessions = state === 'adjusted' ? SESSIONS.map((r) => (r.id === 's1' ? { ...r, status: 'completed', counted: 10, variance: 2 } : r)) : SESSIONS;
37:   const page = webStocktakeListPage('loaded', { sessions });
38:   const dl = c.facts.map(([k, val, mono]) => `<dt>${esc(k)}</dt><dd${mono ? ' class="t7-mono"' : ''}>${esc(val)}</dd>`).join('');
39:   let content;
40:   if (c.adj === null) {
41:     content = `<div class="t7rs-empty">${icon('info')}<span><b>Phiên đã hủy, không tạo điều chỉnh.</b>Toàn bộ lịch sử đếm (4/10 mặt hàng) được giữ.</span></div>`;
42:   } else if (!c.adj.length) {
43:     content = `<div class="t7rs-empty is-ok">${icon('check')}<span><b>Kết quả thực tế khớp số sổ.</b>Không cần tạo điều chỉnh. ${c.matched} mặt hàng khớp.</span></div>`;
44:   } else {
45:     const rows = c.adj.map((l) => `<tr><td><b>${esc(l.name)}</b><small>${esc(l.code)}</small></td><td>${lotCell(l)}</td><td class="is-num t7-mono">${l.book}</td><td class="is-num t7-mono">${l.first}</td><td class="is-num t7-mono">${l.re}</td><td>${badge(varLbl(l), { tone: 'warning', small: true })}</td><td>${esc(l.reason)}</td><td class="is-num t7-mono">−${g(l.val)}</td></tr>`).join('');
46:     const total = c.adj.reduce((a, l) => a + l.val, 0);
47:     content = `<p class="t7rs-cap">Điều chỉnh vào tồn kho (${c.adj.length})</p>
48:       <table class="t7ln4-t t7rv-t"><thead><tr><th>Sản phẩm</th><th>Lô</th><th class="is-num">Sổ</th><th class="is-num">Đếm đầu</th><th class="is-num">Đếm lại</th><th>Chênh lệch</th><th>Lý do</th><th class="is-num">Giá trị</th></tr></thead><tbody>${rows}</tbody></table>
49:       <div class="t7rv-bottom"><p class="t7ln-note">${icon('check')}${c.matched} mặt hàng khớp sổ, không điều chỉnh.</p><div class="t7ln4-tot t7rd-tot"><div class="is-total"><span>Giá trị điều chỉnh</span><b class="t7-mono">−${g(total)} đ</b></div></div></div>`;
50:   }
51:   const paper = `<section class="t7ln4-paper t7rd-paper"><header class="t7ln4-top"><div><b>Biên bản kiểm kê</b><small class="t7-mono">${esc(c.code)}</small></div><dl>${dl}</dl></header>${content}</section>`;
52:   const head = `<div class="t7sd-title"><h2>Phiên <span class="t7-mono">${esc(c.code)}</span> ${badge(c.tag[0], { tone: c.tag[1] })}</h2><small>${esc(c.sub)}</small></div>`;
53:   const foot = `${button('In biên bản', { variant: 'tertiary' })}<span class="t7-grow"></span>${state === 'cancelled' ? '' : button('Xem tồn kho', { variant: 'secondary' })}${button('Đóng')}`;
54:   const dialog = `<div class="sh-scrim sh-scrim--dialog"><section class="t7sd-dialog t7rd t7rd--result" role="dialog" aria-modal="true" aria-label="Phiên ${esc(c.code)}">
55:     <header class="t7sd-dialog__h">${head}<button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header><div class="t7sd-dialog__b">${paper}</div><footer class="t7sd-dialog__f">${foot}</footer></section></div>`;
56:   const toast = `<div class="t7-toast t7-toast--${c.toast[0]} t7rd-toast" role="status"><span class="t7-toast__icon">${icon(c.toast[0] === 'success' ? 'check' : 'alert')}</span><span class="t7-toast__msg">${esc(c.toast[1])}</span><button type="button" class="t7-toast__close" aria-label="Đóng">${icon('close')}</button></div>`;
57:   return { page, overlay: dialog + toast };
58: }
```

### Khung luồng kiểm kê + thanh bước — `app/stocktake-new-web.js:9-15`

```js
9: const crumb = `<a class="t7rn-crumb">${icon('chevronLeft')}Kho · Kiểm kê</a>`;
10: const STEPS = ['Tạo phiên', 'Đếm mù', 'Đếm lại', 'Ghi nhận'];
11: /** Thanh bước luồng kiểm kê. step: 0…3 */
12: export const stocktakeSteps = (step) => `<ol class="t7rn-steps">${STEPS.map((t, i) => `<li class="${i === step ? 'is-on' : i < step ? 'is-done' : ''}"><i>${i < step ? icon('check') : i + 1}</i><span>${t}</span></li>`).join('<li class="t7rn-sep" aria-hidden="true"></li>')}</ol>`;
13: /** Khung trang toàn màn của luồng kiểm kê. opts.wide: bỏ cột 720 giữa. */
14: export const stocktakeFlowPage = (step, title, body, foot, { wide = false } = {}) => `<div class="t7hw-page t7rn"><div class="t7rn-wrap ${wide ? 't7rn-wrap--wide' : 't7rn-wrap--center'}">
15:   <header class="t7rn-head"><div>${crumb}<h1>${esc(title)}</h1></div>${stocktakeSteps(step)}</header>${body}</div><footer class="t7rn-foot">${foot}</footer></div>`;
```

### Nhóm nút viên `seg` — `app/hub-web.js:57-58`

```js
57: /** Nhóm nút viên lọc cấp 2 trong thẻ (chốt PA1): items = [[nhãn, số | null, đang chọn]]. Dùng ở Tồn kho, Chính sách tồn. */
58: export const seg = (items) => `<div class="t7k-seg" role="tablist">${items.map(([l, n, on]) => `<a class="t7k-pill${on ? ' is-on' : ''}" role="tab" aria-selected="${!!on}">${esc(l)}${n != null ? `<em>${n}</em>` : ''}</a>`).join('')}</div>`;
```

### Dữ liệu mẫu LINES + nhãn chênh lệch — `app/stocktake.js:24-40`

```js
24: /** Dòng đếm của phiên toàn kho (10 dòng: sản phẩm × lô). book: số sổ (chỉ hiện sau lần đếm đầu). */
25: export const LINES = [
26:   { id: 'a', name: 'Enrofloxacin 10%', code: 'SP-000091', lot: null, uom: 'chai', book: 0 },
27:   { id: 'b', name: 'Tylosin 20%', code: 'SP-000122', lot: 'TY2408', uom: 'lọ', book: 11, expired: true },
28:   { id: 'c', name: 'Tylosin 20%', code: 'SP-000122', lot: 'TY2511', uom: 'lọ', book: 3 },
29:   { id: 'd', name: 'Amox 500', code: 'SP-000066', lot: null, uom: 'hộp', book: 41 },
30:   { id: 'e', name: 'Nobivac DHPPi', code: 'SP-000184', lot: 'DH2509', uom: 'hộp', book: 50 },
31:   { id: 'f', name: 'Nobivac DHPPi', code: 'SP-000184', lot: 'DH2507', uom: 'hộp', book: 70 },
32:   { id: 'g', name: 'Frontline Plus chó 10–20kg', code: 'SP-000203', lot: 'FP2606', uom: 'tuýp', book: 36 },
33:   { id: 'h', name: 'Royal Canin Mini Adult 2kg', code: 'SP-000031', lot: null, uom: 'gói', book: 18 },
34:   { id: 'i', name: 'Pate Whiskas cá ngừ 85g', code: 'SP-000045', lot: 'WK2603', uom: 'lon', book: 96 },
35:   { id: 'j', name: 'Oxytetracycline LA', code: 'SP-000147', lot: null, uom: 'chai', book: 11 },
36: ];
37: /** stocktakeLineSub: "mã · Lô X · Bán được" (khoảng trắng không ngắt). */
38: const lineSub = (l) => `${l.code} · ${l.lot ? `Lô ${l.lot}` : 'Không theo lô'} · ${l.expired ? 'Hết hạn' : 'Bán được'}`;
39: /** varianceLabel: "Thiếu 2 hộp" / "Thừa 1 lọ". */
40: const varianceLabel = (v, uom) => `${v < 0 ? 'Thiếu' : 'Thừa'} ${qty(Math.abs(v), uom)}`;
```

### Khung cũ `page()` (ca iPhone loading / error / lock-lost / conflict) — `app/stocktake.js:42-56`

```js
42: // ---------------------------------------------------------------- khung
43: const back = (label = 'Quay lại') => `<button type="button" class="t7-appbar__back" aria-label="${esc(label)}">${icon('arrowLeft')}</button>`;
44: /** VPageScaffold fullWidth trên web (kín cột 1120), bottomBar = thanh đáy có gạch. */
45: function page(v, { title, subtitle = '', leading = back(), body, bottom = '' }) {
46:   const wide = v.width >= 1024;
47:   const html = scaffold({ appbar: appBar(title, { subtitle, leading }), body, bottomBar: bottom, placeWidth: wide ? 100000 : v.width, windowWidth: v.width });
48:   return wide ? html.replace(/max-width:[0-9]+px/g, '') : html;
49: }
50: const scroll = (inner) => `<div class="t7-scroll t7-pad16">${inner}</div>`;
51: /** Thanh đáy kiểu kiểm kê: web hàng canh phải [lý do] [nút]; iPhone InventoryReasonFooter. */
52: function footBar(wide, label, blocker, { tone = '', warn = '' } = {}) {
53:   const w = warn ? `${banner('warning', warn)}<i class="t7-gap" style="height:12px"></i>` : '';
54:   if (wide) return `<div class="t7st-foot">${w}<div class="t7st-foot__row">${blocker ? `<span>${esc(blocker)}</span>` : ''}${button(label, { disabled: !!blocker, tone })}</div></div>`;
55:   return `<div class="t7st-foot">${w}<div class="t7rc-rfoot">${blocker ? `<p>${esc(blocker)}</p>` : ''}${button(label, { full: true, disabled: !!blocker, tone })}</div></div>`;
56: }
```

### Sheet xác nhận (hộp 480 web / sheet iPhone) — `app/stocktake.js:180-185`

```js
180: export function confirmSheet(w, { title, desc, confirm, danger = false, reason = false, reasonValue = '' }) {
181:   const body = `<div class="t7-pad16all"><p class="t7-body2">${esc(desc)}</p>
182:     ${reason ? `<i class="t7-gap" style="height:12px"></i><div class="t7-field">${fieldLabel('Lý do', true)}${input({ value: reasonValue, hint: 'Bắt buộc để lưu lịch sử quyết định.' })}</div>` : ''}
183:     <i class="t7-gap" style="height:16px"></i><div class="t7-row2 t7-row2--8">${button('Quay lại', { variant: 'secondary', full: true })}${button(confirm, { full: true, tone: danger ? 'danger' : '', disabled: reason && !reasonValue })}</div></div>`;
184:   return adaptiveSheet(w, body, { title });
185: }
```

### iPhone — Đếm mù + ca khung cũ — `app/stocktake.js:187-229`

```js
187: // ---------------------------------------------------------------- SCR-044 đếm mù
188: const COUNTS = { a: '0', b: '11', d: '39' };
189: // SCR-044 iPhone (chốt Impeccable Live 2026-12-05, PA1 "Danh sách đếm nhanh" — CSS .t7bcm): app bar "Đếm mù" + "mã · phạm vi" + ⋯ (Hủy phiên nằm trong menu);
190: // dải trắng cố định: thanh tiến độ + n/N, ô tìm, phân đoạn Chưa đếm | Đã đếm | Tất cả; câu ⓘ đếm mù một dòng; nhóm dòng tên + lô (Hết hạn đỏ)
191: // | ô số 112 kèm đvt; "+ Thêm hàng thực tế" viền đứt cuối danh sách; đáy "Còn n mặt hàng chưa đếm" + "Nộp kết quả đếm".
192: function mobileStocktakeCount(state, { lines, inputs, counted, filter, visible }) {
193:   const more = `<button type="button" class="t7bcm-more" aria-label="Thao tác khác: Hủy phiên">${icon('moreVert')}</button>`;
194:   const bar = appBar('Đếm mù', { subtitle: 'KK-261201-01 · Toàn kho', leading: back(), actions: more });
195:   const pct = Math.round(counted / lines.length * 100);
196:   const segs = [['TODO', 'Chưa đếm', lines.length - counted], ['DONE', 'Đã đếm', counted], ['ALL', 'Tất cả', lines.length]];
197:   const q = state === 'no-result' ? 'xyz' : '';
198:   const tools = `<div class="t7bcm-tools"><div class="t7bcm-prog"><div class="t7bcm-meter" role="progressbar" aria-valuenow="${counted}" aria-valuemax="${lines.length}" aria-label="Đã đếm"><i style="width:${pct}%"></i></div><b class="t7-mono">${counted}/${lines.length}</b></div>
199:     <label class="t7bcm-search">${icon('search')}<input type="search" value="${q}" placeholder="Tìm hoặc quét sản phẩm trong phạm vi">${q ? `<button type="button" class="t7bcm-clear" aria-label="Xoá">${icon('close')}</button>` : ''}</label>
200:     <div class="t7bcm-seg" role="tablist">${segs.map(([k, t, n]) => `<button type="button" role="tab" aria-selected="${k === filter}"${k === filter ? ' class="is-on"' : ''}>${t} <b>${n}</b></button>`).join('')}</div></div>`;
201:   const meta = (l) => `${l.lot ? `Lô ${esc(l.lot)}` : 'Không theo lô'}${l.expired ? ' · <em class="t7bcm-exp">Hết hạn</em>' : ''}`;
202:   let list;
203:   if (!visible.length && filter === 'TODO' && state !== 'no-result') list = `<div class="t7bcm-done">${icon('checkCircle')}<b>Đã đếm hết ${lines.length} mặt hàng</b><span>Kiểm lại ở "Đã đếm" rồi nộp kết quả.</span></div>`;
204:   else if (!visible.length) list = `<div class="t7bcm-msg">${invEmpty({ title: 'Không tìm thấy sản phẩm', desc: 'Thử mã, tên hoặc bộ lọc khác.', fill: false })}</div>`;
205:   else list = `<ul class="t7bcm-group">${visible.map((l) => `<li><div class="t7bcm-gl"><b>${esc(l.name)}</b><span>${meta(l)}</span>${l.unexpected ? badge('Hàng thực tế', { tone: 'info', small: true }) : ''}</div>
206:     <span class="t7bcm-qty"><input type="text" inputmode="numeric" value="${esc(inputs[l.id] ?? '')}" placeholder="—" aria-label="Số đếm ${esc(l.name)}"><em>${esc(l.uom)}</em></span></li>`).join('')}</ul>`;
207:   const body = `<p class="t7bcm-blind">${icon('eye')}<span>Đếm mù: số theo sổ chỉ hiện sau khi nộp lần đếm đầu.</span></p>${list}
208:     <button type="button" class="t7bcm-add">${icon('plus')} Thêm hàng thực tế <small>có trong kho nhưng ngoài danh sách</small></button>`;
209:   const missing = lines.length - counted;
210:   const bottom = `${state === 'submit-error' ? banner('warning', 'Không nộp được kết quả. Vui lòng thử lại.') : ''}${missing ? `<p class="t7bcm-why">Còn ${missing} mặt hàng chưa đếm</p>` : ''}${button('Nộp kết quả đếm', { full: true, disabled: !!missing })}`;
211:   return `<div class="t7-page t7bcm">${bar}${tools}<div class="t7-scroll t7bcm-scroll">${body}</div><div class="t7bcm-bottom">${bottom}</div></div>`;
212: }
213: /** state: partial | all-counted | filter-done | no-result | unexpected | lock-lost | conflict | submit-error | loading | error */
214: export function stocktakeCountPage(state, v) {
215:   const wide = v.width >= 1024;
216:   const subtitle = 'KK-261201-01 · Toàn kho · Lê Quốc Bảo';
217:   const base = (body, bottom = '', leading = back()) => page(v, { title: 'Đếm mù', subtitle, leading, body, bottom });
218:   if (state === 'loading') return base(scroll(invLoading(['text', 'search', 'row', 'row'])));
219:   if (state === 'error') return page(v, { title: 'Đếm mù', body: `<div class="t7-scroll t7-pad16 t7-vcenter">${invEmpty({ title: 'Không tải được phiên kiểm kê', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })}</div>` });
220:   if (state === 'lock-lost') return base(scroll(invStale('Phiên không còn hiệu lực', 'Phiên đã bị hủy. Số đã đếm vẫn được lưu.', 'Về kiểm kê')), '', '');
221:   if (state === 'conflict') return base(scroll(invStale('Người khác vừa nộp phiên này', 'Tải lại để xem bước hiện hành của phiên.', 'Tải lại')), '', '');
222:   const lines = state === 'unexpected' ? [...LINES, { id: 'x', name: 'Bravecto chó 10–20kg', code: 'SP-000210', lot: 'BV2701', uom: 'viên', unexpected: true }] : LINES;
223:   const inputs = state === 'all-counted' || state === 'submit-error' ? Object.fromEntries(lines.map((l) => [l.id, String(l.book ?? 1)])) : { ...COUNTS, ...(state === 'unexpected' ? { x: '2' } : {}) };
224:   const counted = lines.filter((l) => inputs[l.id] !== undefined).length;
225:   const filter = state === 'filter-done' ? 'DONE' : 'TODO';
226:   let visible = lines.filter((l) => (filter === 'DONE' ? inputs[l.id] !== undefined : inputs[l.id] === undefined));
227:   if (state === 'no-result') visible = [];
228:   if (state === 'unexpected') visible = [lines[lines.length - 1], ...visible];
229:   if (!wide) return mobileStocktakeCount(state, { lines, inputs, counted, filter, visible });
```

### Sheet Thêm hàng thực tế (iPhone) — `app/stocktake.js:246-248`

```js
246: /** Sheet "Thêm hàng thực tế". */
247: export const unexpectedSheet = (w) => adaptiveSheet(w, `<div class="t7-pad16all">${searchBar({ hint: 'Tìm hoặc quét sản phẩm' })}<i class="t7-gap" style="height:8px"></i>
248:   ${[['Bravecto chó 10–20kg', 'SP-000210 · viên'], ['NexGard Spectra M', 'SP-000215 · viên'], ['Vitamin B12 thú y', 'SP-000233 · lọ']].map(([t, s]) => listRow({ title: t, subtitle: s })).join('')}</div>`, { title: 'Thêm hàng thực tế' });
```

### iPhone — Chênh lệch và đếm lại + lock-lost khung cũ — `app/stocktake.js:250-278`

```js
250: // ---------------------------------------------------------------- SCR-045 chênh lệch và đếm lại
251: const VAR = [{ ...LINES[3], first: 39, v: -2 }, { ...LINES[1], first: 10, v: -1 }];
252: // SCR-045 iPhone (chốt Impeccable Live 2026-12-05, PA3 "Bảng đối chiếu" — CSS .t7rcv): app bar + ⋯ (Hủy phiên trong menu);
253: // dải 3 ô Mặt hàng lệch (vàng) | Khớp + "Xem ›" (mở sheet Mặt hàng khớp) | Đã đếm lại n/N; câu lịch sử; đầu cột Theo sổ · Đếm đầu · Đếm lại;
254: // mỗi mặt hàng một thẻ: tên + lô (Hết hạn đỏ) + badge thiếu | hàng 3 cột số thẳng hàng (Đếm đầu vàng, ô đếm lại 128) | "Vẫn n" viên phải | Lý do phân đoạn.
255: function mobileStocktakeRecount(state, inputs, reasons) {
256:   const more = `<button type="button" class="t7rcv-more" aria-label="Thao tác khác: Hủy phiên">${icon('moreVert')}</button>`;
257:   const bar = appBar('Chênh lệch và đếm lại', { subtitle: 'KK-261201-01 · Đếm lại lần 1', leading: back(), actions: more });
258:   const done = VAR.filter((l) => inputs[l.id]).length;
259:   const sum = `<div class="t7rcv-sum"><div><small>Mặt hàng lệch</small><b class="t7-mono">${VAR.length}</b></div><button type="button" aria-label="Xem 8 mặt hàng khớp"><small>Khớp</small><b class="t7-mono">8</b><span>Xem ${icon('chevronRight')}</span></button><div><small>Đã đếm lại</small><b class="t7-mono">${done}/${VAR.length}</b></div></div>`;
260:   const lot = (l) => `${l.lot ? `Lô ${esc(l.lot)}` : 'Không theo lô'}${l.expired ? ' · <em class="t7rcv-exp">Hết hạn</em>' : ''}`;
261:   const seg = (sel) => `<div class="t7rcv-rs" role="radiogroup" aria-label="Lý do">${reasons.map((r, i) => `<button type="button" role="radio" aria-checked="${i === sel}"${i === sel ? ' class="is-on"' : ''}>${r}</button>`).join('')}</div>`;
262:   const cards = VAR.map((l, i) => `<section class="t7rcv-card"><div class="t7rcv-head"><div><b>${esc(l.name)}</b><span>${lot(l)}</span></div>${badge(varianceLabel(l.v, l.uom), { tone: 'warning', small: true })}</div>
263:     <div class="t7rcv-row"><span class="t7-mono">${l.book}<em>${esc(l.uom)}</em></span><span class="t7-mono is-first">${l.first}<em>${esc(l.uom)}</em></span><span class="t7rcv-qty"><input type="text" inputmode="numeric" value="${esc(inputs[l.id])}" placeholder="—" aria-label="Đếm lại ${esc(l.name)}"><em>${esc(l.uom)}</em></span></div>
264:     <div class="t7rcv-foot"><button type="button" class="t7rcv-keep">Vẫn ${esc(qty(l.first, l.uom))}</button></div>
265:     <div class="t7rcv-reason"><small>Lý do</small>${seg(i === 1 ? 2 : 0)}</div></section>`).join('');
266:   const body = `${sum}<p class="t7rcv-note">Kết quả vòng trước được giữ nguyên trong lịch sử.</p><div class="t7rcv-colh" aria-hidden="true"><span>Theo sổ</span><span>Đếm đầu</span><span>Đếm lại</span></div>${cards}`;
267:   const missing = VAR.length - done;
268:   const bottom = `${state === 'submit-error' ? banner('warning', 'Không ghi nhận được. Vui lòng thử lại.') : ''}${missing ? `<p class="t7rcv-why">Còn ${missing} mặt hàng chưa đếm lại</p>` : ''}${button('Ghi nhận điều chỉnh', { full: true, disabled: !!missing })}`;
269:   return `<div class="t7-page t7rcv">${bar}<div class="t7-scroll t7rcv-scroll">${body}</div><div class="t7rcv-bottom">${bottom}</div></div>`;
270: }
271: /** state: default | filled | lock-lost | submit-error */
272: export function stocktakeRecountPage(state, v) {
273:   const wide = v.width >= 1024;
274:   const sub = 'KK-261201-01 · Đếm lại lần 1';
275:   const reasons = ['Thất thoát', 'Hỏng', 'Hết hạn'];
276:   if (state === 'lock-lost') return page(v, { title: 'Chênh lệch và đếm lại', subtitle: sub, leading: '', body: scroll(invStale('Phiên không còn hiệu lực', 'Phiên đã bị hủy hoặc đã mở khóa. Số đã đếm vẫn được lưu.', 'Về kiểm kê')) });
277:   const inputs = state === 'filled' || state === 'submit-error' ? { d: '39', b: '10' } : { d: '' , b: '' };
278:   if (!wide) return mobileStocktakeRecount(state, inputs, reasons);
```

### iPhone — Sheet Mặt hàng khớp — `app/stocktake.js:288-297`

```js
288: }
289: /** Sheet "Mặt hàng khớp". iPhone (chốt Impeccable Live 2026-12-05, PA1 "Danh sách nhóm iOS" — CSS .t7mm, cùng khung sheet Lịch sử giá vốn):
290:  * nền canvas, tiêu đề + "n mặt hàng · Đếm được bằng số theo sổ" + nút × tròn; nhóm dòng tên | lô · mã, phải số mono + ✓ Khớp; bỏ nút "Đóng". */
291: function mobileMatchedSheet() {
292:   const items = LINES.filter((l) => !['b', 'd'].includes(l.id));
293:   const rows = items.map((l) => `<li><div class="t7mm-t"><b>${esc(l.name)}</b><span>${l.lot ? `Lô ${esc(l.lot)}` : 'Không theo lô'} · ${esc(l.code)}</span></div><div class="t7mm-n"><b class="t7-mono">${esc(qty(l.book, l.uom))}</b><small>${icon('check')}Khớp</small></div></li>`).join('');
294:   return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7mm" role="dialog" aria-modal="true" aria-label="Mặt hàng khớp"><div class="sh-sheet__handle" aria-hidden="true"></div>
295:     <div class="t7mm-head"><div><h2>Mặt hàng khớp</h2><p>${items.length} mặt hàng · Đếm được bằng số theo sổ</p></div><button type="button" class="t7mm-x" aria-label="Đóng">${icon('close')}</button></div>
296:     <div class="t7mm-body"><ul class="t7mm-group">${rows}</ul></div></section></div>`;
297: }
```

### iPhone — Kết quả (biên lai) — `app/stocktake.js:300-329`

```js
300: // ---------------------------------------------------------------- SCR-047 kết quả (K4ResultPage)
301: // SCR-047 iPhone (chốt Impeccable Live 2026-12-05, PA3 "Biên lai" — CSS .t7kq): một tờ biên lai trên nền canvas: dấu ✓ tròn (vàng ! khi hủy),
302: // tiêu đề + mô tả, giá trị điều chỉnh chữ lớn + "n dòng · Thiếu · thừa"; đường cắt nét đứt; "Tồn kho đã đổi" từng dòng 41 → 39 hộp + badge Thiếu;
303: // chân tờ thông tin phiên; hai nút cố định đáy (Đã hủy: chỉ "Về kiểm kê"). Khớp sổ / Đã hủy không có khối giá trị và thay đổi tồn.
304: function mobileStocktakeResult(state) {
305:   const back = `<button type="button" class="t7-appbar__back" aria-label="Đóng">${icon('close')}</button>`;
306:   const warn = state === 'cancelled';
307:   const head = {
308:     adjusted: ['Đã hoàn tất kiểm kê', 'Điều chỉnh chênh lệch đã được ghi vào tồn kho.'],
309:     matched: ['Đã hoàn tất kiểm kê', 'Kết quả thực tế khớp số sổ. Không cần tạo điều chỉnh.'],
310:     cancelled: ['Đã hủy phiên', 'Không tạo điều chỉnh. Lịch sử đếm được giữ.'],
311:   }[state];
312:   const meta = {
313:     adjusted: [['Phiên', 'KK-261201-01', true], ['Phạm vi', 'Toàn kho'], ['Người ghi nhận', 'Phạm Thu Hà'], ['Ghi nhận lúc', '01/12/2026 10:15']],
314:     matched: [['Phiên', 'KK-261110-01', true], ['Phạm vi', 'Nobivac DHPPi · Lô DH2507'], ['Hoàn tất lúc', '10/11/2026 09:40']],
315:     cancelled: [['Phiên', 'KK-261102-01', true], ['Phạm vi', 'Toàn kho'], ['Lý do', 'Mở nhầm phạm vi'], ['Thời điểm', '02/11/2026 14:52']],
316:   }[state];
317:   const changes = [[LINES[3], 41, 39], [{ ...LINES[1] }, 11, 10]];
318:   const amt = state === 'adjusted' ? `<div class="t7kq-amt"><small>Giá trị điều chỉnh</small><b class="t7-mono">-265.500đ</b><span>2 dòng · Thiếu 2 · thừa 0 mặt hàng</span></div>` : '';
319:   const mid = state === 'adjusted' ? `<div class="t7kq-cut" aria-hidden="true"></div><div class="t7kq-mid"><h3>Tồn kho đã đổi</h3><ul>${changes.map(([l, a, b]) => `<li><div class="t7kq-ct"><b>${esc(l.name)}</b><span>${l.lot ? `Lô ${esc(l.lot)}` : 'Không theo lô'}</span></div>
320:     <div class="t7kq-cn"><span class="t7-mono" aria-label="${a} thành ${b} ${esc(l.uom)}"><s>${a}</s>${icon('arrowRight')}<b>${b}</b> ${esc(l.uom)}</span>${badge(varianceLabel(b - a, l.uom), { tone: 'warning', small: true })}</div></li>`).join('')}</ul></div>` : '';
321:   const slip = `<article class="t7kq-slip"><div class="t7kq-top"><span class="t7kq-ic${warn ? ' is-warn' : ''}">${icon(warn ? 'alert' : 'check')}</span><h2>${head[0]}</h2><p>${head[1]}</p>${amt}</div>${mid}
322:     <dl class="t7kq-meta">${meta.map(([k, val, m]) => `<div><dt>${k}</dt><dd${m ? ' class="t7-mono"' : ''}>${esc(val)}</dd></div>`).join('')}</dl></article>`;
323:   const acts = warn ? button('Về kiểm kê', { full: true }) : `<div class="t7kq-acts">${button('Về kiểm kê', { variant: 'secondary', full: true })}${button('Xem tồn kho', { full: true })}</div>`;
324:   return `<div class="t7-page t7kq">${appBar('Kết quả kiểm kê', { leading: back })}<div class="t7-scroll t7kq-scroll">${slip}</div><div class="t7kq-bottom">${acts}</div></div>`;
325: }
326: /** state: adjusted | matched | cancelled */
327: export function stocktakeResultPage(state, v) {
328:   const wide = v.width >= 1024;
329:   if (!wide) return mobileStocktakeResult(state);
```

### Điều hướng ca — `app/main.js:137-153`

```js
137:     case 'stocktake-count':
138:       // SCR-044 web: bước 2 "Bảng đếm liền" (stocktake-count-web.js, chốt Live 2026-12-02 PA1); web không sheet thêm hàng thực tế. iPhone stocktake.js mobileStocktakeCount (chốt Live 2026-12-05 PA1).
139:       if (wide) { ({ page, overlay } = webStocktakeCountPage(v.state)); break; }
140:       if (v.state === 'unexpected-sheet') { page = stocktakeCountPage('partial', v); overlay = unexpectedSheet(v.width); break; }
141:       if (v.state === 'confirm') { page = stocktakeCountPage('all-counted', v); overlay = confirmSheet(v.width, { title: 'Nộp lần đếm đầu?', desc: 'Sau khi nộp, số sổ và chênh lệch mới được hiển thị. Không sửa được lần đếm này.', confirm: 'Nộp kết quả' }); break; }
142:       if (v.state === 'cancel') { page = stocktakeCountPage('partial', v); overlay = confirmSheet(v.width, { title: 'Hủy phiên kiểm kê?', desc: 'Không tạo điều chỉnh; toàn bộ lịch sử đếm được giữ.', confirm: 'Hủy phiên', danger: true, reason: true }); break; }
143:       page = stocktakeCountPage(v.state, v);
144:       break;
145:     case 'stocktake-recount':
146:       // SCR-045 web: bước 3 "Nối tiếp bảng Đếm mù" (stocktake-recount-web.js, chốt Live 2026-12-02 PA1); web không sheet Mặt hàng khớp (lọc "Khớp"). iPhone stocktake.js mobileStocktakeRecount (chốt Live 2026-12-05 PA3).
147:       if (wide) { ({ page, overlay } = webStocktakeRecountPage(v.state)); break; }
148:       if (v.state === 'matched-sheet') { page = stocktakeRecountPage('default', v); overlay = matchedSheet(v.width); break; }
149:       if (v.state === 'confirm') { page = stocktakeRecountPage('filled', v); overlay = confirmSheet(v.width, { title: 'Ghi nhận điều chỉnh?', desc: 'Kết quả đếm lại được lưu, không sửa được. Dòng còn lệch được điều chỉnh vào tồn kho theo số đếm.', confirm: 'Ghi nhận' }); break; }
150:       page = stocktakeRecountPage(v.state, v);
151:       break;
152:     // SCR-047 web: không trang kết quả — tab Kiểm kê + toast + hộp "Biên bản kiểm kê" (stocktake-result-web.js, chốt Live 2026-12-02 PA1); iPhone giữ stocktake.js.
153:     case 'stocktake-result': if (wide) { ({ page, overlay } = webStocktakeResult(v.state)); location = '/warehouse'; break; } page = stocktakeResultPage(v.state, v); break;
```

### CSS Toast — `styles/t7.css:203-210`

```css
203: .t7-toast { position: absolute; z-index: 95; left: 31px; right: 31px; display: flex; align-items: center; gap: 12px; padding: 4px 4px 4px 16px; border-radius: var(--c45-v2-radius-5); background: var(--c45-v2-surface-toast); box-shadow: var(--c45-v2-elevation-e2); }
204: .t7-toast__icon { display: grid; place-items: center; width: 26px; height: 26px; flex: 0 0 26px; border-radius: var(--c45-v2-radius-pill); color: var(--c45-v2-surface-default); font-size: 16px; }
205: .t7-toast--success .t7-toast__icon { background: var(--c45-v2-action-primary-default); }
206: .t7-toast--danger .t7-toast__icon { background: var(--c45-v2-text-danger); }
207: .t7-toast--info .t7-toast__icon { background: var(--c45-v2-text-info); }
208: .t7-toast--warning .t7-toast__icon { background: var(--c45-v2-text-warning); }
209: .t7-toast__msg { flex: 1; min-width: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-surface-default); }
210: .t7-toast__close { display: grid; place-items: center; width: 44px; height: 44px; flex: 0 0 44px; border: 0; background: transparent; color: var(--c45-v2-surface-default); font-size: 20px; cursor: pointer; }
```

### CSS Ô tìm / link / ô icon thẻ web — `styles/t7.css:536-547, 572`

```css
536: .t7hw-search { display: flex; align-items: center; gap: 8px; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); color: var(--c45-v2-text-secondary); font-size: 20px; }
537: .t7hw-search input { flex: 1; min-width: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 22px; color: var(--c45-v2-text-primary); }
538: .t7hw-search input::placeholder { color: var(--c45-v2-text-muted); }
539: .t7hw-search kbd { padding: 0 6px; border: 1px solid var(--c45-v2-border-default); border-radius: 4px; font: 600 12px/18px var(--c45-v2-font-mono); color: var(--c45-v2-text-muted); }
540: .t7hw-card { background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; overflow: hidden; }
541: .t7hw-card__h { display: flex; align-items: center; gap: 8px; padding: 14px 16px; border-bottom: 1px solid var(--c45-v2-border-default); }
542: .t7hw-card__h h2 { flex: 1; margin: 0; font-size: 16px; line-height: 24px; font-weight: 600; color: var(--c45-v2-text-primary); }
543: .t7hw-n { min-width: 22px; padding: 1px 8px; border-radius: 999px; background: var(--c45-v2-surface-canvas); font-size: 12px; line-height: 18px; font-weight: 700; text-align: center; color: var(--c45-v2-text-primary); }
544: .t7hw-link { display: inline-flex; align-items: center; gap: 2px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-brand) !important; }
545: .t7hw-link .icon { font-size: 16px; }
546: .t7hw-ic { flex: 0 0 36px; display: grid; place-items: center; width: 36px; height: 36px; border-radius: 8px; background: var(--c45-v2-surface-brand); color: var(--c45-v2-action-primary-default); font-size: 20px; }
547: .t7hw-ic--warn { background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); }
572: .t7hw-ic--danger { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
```

### CSS Bảng web + muted + nút × — `styles/t7.css:608-613, 620, 627-629`

```css
608: .t7sw-table { width: 100%; border-collapse: collapse; }
609: .t7sw-table th { height: 40px; padding: 0 12px; background: var(--c45-v2-surface-canvas); border-top: 1px solid var(--c45-v2-border-default); border-bottom: 1px solid var(--c45-v2-border-default); font-size: 12px; line-height: 18px; font-weight: 700; color: var(--c45-v2-text-secondary); text-align: left; white-space: nowrap; }
610: .t7sw-table td { height: 56px; padding: 8px 12px; border-bottom: 1px solid var(--c45-v2-border-default); font-size: var(--sh-fs-md); color: var(--c45-v2-text-primary); vertical-align: middle; }
611: .t7sw-table .is-num { text-align: right; }
612: .t7sw-table tbody tr:hover td { background: var(--c45-v2-surface-canvas); }
613: .t7sw-table tr.is-selected td { background: var(--c45-v2-surface-brand); }
620: .t7sw-muted { color: var(--c45-v2-text-muted); }
627: .t7sw-table tr.is-hover td { background: var(--c45-v2-surface-canvas); }
628: .t7sw-table--click tbody tr { cursor: pointer; }
629: .t7sw-x { display: grid; place-items: center; width: 28px; height: 28px; padding: 0; border: 0; background: transparent; color: var(--c45-v2-text-secondary); font-size: 18px; cursor: pointer; }
```

### CSS Hộp + thẻ giữa — `styles/t7.css:649-650, 672-676, 683-686`

```css
649: .t7sd-title h2 { margin: 0; font-size: 22px; line-height: 30px; font-weight: 700; color: var(--c45-v2-text-primary); }
650: .t7sd-title small { font-size: var(--sh-fs-md); line-height: 20px; color: var(--c45-v2-text-secondary); }
672: .t7sd-dialog, .t7sd-drawer { display: flex; flex-direction: column; background: var(--c45-v2-surface-canvas); box-shadow: var(--c45-v2-elevation-e4); }
673: .t7sd-dialog { width: 900px; max-height: calc(100% - 48px); border-radius: 16px; overflow: hidden; }
674: .t7sd-dialog__h { display: flex; align-items: flex-start; justify-content: space-between; gap: 12px; padding: 20px 24px 16px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
675: .t7sd-dialog__b { flex: 1; min-height: 0; overflow-y: auto; display: flex; flex-direction: column; gap: 16px; padding: 20px 24px; }
676: .t7sd-dialog__b h3 { margin: 4px 0 -8px; font-size: 12px; line-height: 18px; font-weight: 700; color: var(--c45-v2-text-secondary); text-transform: uppercase; }
683: .t7sd-dialog__f { display: flex; align-items: center; gap: 8px; padding: 14px 24px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
684: .t7sd-center { display: flex; flex-direction: column; align-items: center; gap: 6px; padding: 40px 16px; text-align: center; }
685: .t7sd-center b { font-size: 16px; line-height: 24px; color: var(--c45-v2-text-primary); }
686: .t7sd-center p { margin: 0 0 10px; font-size: var(--sh-fs-md); line-height: 20px; color: var(--c45-v2-text-secondary); }
```

### CSS Hàng công cụ + nhóm trái — `styles/t7.css:1058, 1069, 1087`

```css
1058: .t7k-tool { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 12px 16px; }
1069: .t7k-tool .t7-btn .icon { font-size: 18px; }
1087: .t7sl-left { display: flex; align-items: center; gap: 12px; }
```

### CSS Trang luồng + chân — `styles/t7.css:1176-1180, 1208-1217, 1221-1226`

```css
1176: .t7rn-wrap { flex: 1; display: flex; flex-direction: column; gap: 16px; padding: 24px 32px; }
1177: .t7rn-wrap--center { align-items: center; }
1178: .t7rn-wrap--center > * { width: 720px; }
1179: .t7rn-head { display: flex; align-items: flex-end; justify-content: space-between; gap: 24px; }
1180: .t7rn-head h1 { margin: 2px 0 0; font-size: 22px; line-height: 32px; font-weight: 700; color: var(--c45-v2-text-primary); }
1208: .t7rn-foot { display: flex; align-items: center; gap: 8px; padding: 12px 32px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
1209: .t7rn-foot > span { flex: 1; margin-right: 8px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); text-align: right; }
1210: 
1211: /* Hàng thực nhận web — "Như tờ hoá đơn" + ngăn sửa dòng (receipt-lines-web.js, chốt Live 2026-12-02 PA1) */
1212: .t7rn-wrap--wide > * { width: auto; }
1213: .t7rn-wrap--wide .t7rn-head { width: 100%; }
1214: .t7ln-in { display: inline-flex; align-items: center; height: 36px; padding: 0 10px; background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-input); border-radius: 8px; box-sizing: border-box; }
1215: .t7ln-in input { flex: 1; min-width: 0; width: 100%; border: 0; outline: 0; background: none; font: inherit; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-primary); }
1216: .t7ln-in em { margin-left: 6px; font-style: normal; font-size: 12px; color: var(--c45-v2-text-secondary); }
1217: .t7ln-in.is-bad { border-color: var(--c45-v2-border-danger); background: var(--c45-v2-surface-danger); }
1221: .t7ln-add { flex: 1; max-width: 480px; }
1222: .t7ln-note { display: flex; align-items: center; gap: 6px; margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; color: var(--c45-v2-text-secondary); }
1223: .t7ln-note .icon { flex: 0 0 auto; font-size: 16px; }
1224: .t7ln-offer { font-size: 12px; line-height: 18px; color: var(--c45-v2-text-info); font-weight: 600; }
1225: .t7ln-err { display: block; margin-top: 4px; font-size: 12px; color: var(--c45-v2-text-danger); }
1226: .t7ln-del, .t7hw-link.t7ln-del { color: var(--c45-v2-text-danger) !important; }
```

### CSS Tờ phiếu / bảng / tổng / thả xuống (.t7ln4-) — `styles/t7.css:1232-1251, 1261-1266`

```css
1232: .t7ln4-paper { background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; padding: 24px 28px; }
1233: .t7ln4-top { display: flex; justify-content: space-between; gap: 24px; padding-bottom: 16px; border-bottom: 2px solid var(--c45-v2-text-primary); }
1234: .t7ln4-top > div { display: flex; flex-direction: column; }
1235: .t7ln4-top b { font-size: 18px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
1236: .t7ln4-top small { font-size: 12px; color: var(--c45-v2-text-secondary); }
1237: .t7ln4-top dl { display: grid; grid-template-columns: auto auto; gap: 2px 16px; margin: 0; font-size: var(--sh-fs-sm); }
1238: .t7ln4-top dt { color: var(--c45-v2-text-secondary); } .t7ln4-top dd { margin: 0; text-align: right; font-weight: 600; color: var(--c45-v2-text-primary); }
1239: .t7ln4-t { width: 100%; border-collapse: collapse; margin-top: 8px; }
1240: .t7ln4-t th { padding: 10px 8px; font-size: 12px; font-weight: 700; color: var(--c45-v2-text-secondary); text-align: left; border-bottom: 1px solid var(--c45-v2-border-strong); }
1241: .t7ln4-t td { padding: 12px 8px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-primary); border-bottom: 1px dashed var(--c45-v2-border-default); vertical-align: top; }
1242: .t7ln4-t .is-num { text-align: right; }
1243: .t7ln4-t td > b { display: block; font-weight: 600; } .t7ln4-t td small { display: block; font-size: 12px; color: var(--c45-v2-text-secondary); }
1244: .t7ln4-t tr.is-on td { background: var(--c45-v2-surface-danger); }
1245: .t7ln4-t tr { cursor: pointer; }
1246: .t7ln4-lot { display: block; } .t7ln4-lot em { font-style: normal; font-weight: 600; color: var(--c45-v2-text-danger); }
1247: .t7ln4-addrow td { border-bottom: 0; padding-top: 16px; } .t7ln4-addrow .t7ln-add { max-width: none; }
1248: .t7ln4-tot { margin-left: auto; width: 300px; margin-top: 12px; display: flex; flex-direction: column; gap: 6px; }
1249: .t7ln4-tot div { display: flex; justify-content: space-between; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
1250: .t7ln4-tot b { color: var(--c45-v2-text-primary); font-weight: 600; }
1251: .t7ln4-tot .is-total { padding-top: 8px; border-top: 2px solid var(--c45-v2-text-primary); } .t7ln4-tot .is-total b { font-size: 18px; font-weight: 700; }
1261: .t7ln4-none td { padding: 28px 8px; text-align: center; color: var(--c45-v2-text-secondary); cursor: default; }
1262: .t7ln4-addrow td { position: relative; }
1263: .t7ln4-dd { position: absolute; left: 8px; right: 8px; top: 100%; z-index: 5; margin: 4px 0 0; padding: 6px; list-style: none; background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 10px; box-shadow: var(--c45-v2-elevation-e3); }
1264: .t7ln4-dd li { display: flex; align-items: baseline; gap: 10px; padding: 8px 10px; border-radius: 6px; cursor: pointer; }
1265: .t7ln4-dd li:first-child { background: var(--c45-v2-surface-canvas); }
1266: .t7ln4-dd li b { font-weight: 600; } .t7ln4-dd li small { flex: 1; font-size: 12px; color: var(--c45-v2-text-secondary); } .t7ln4-dd li em { font-style: normal; font-size: 12px; color: var(--c45-v2-text-info); }
```

### CSS Hộp kết quả (.t7rd) + tổng — `styles/t7.css:1290, 1300-1305`

```css
1290: .t7rv-bottom { display: flex; justify-content: space-between; align-items: flex-start; gap: 24px; margin-top: 16px; }
1300: .t7rd { width: 960px; }
1301: .t7rd-paper { padding: 20px 24px; } .t7rd-paper .t7ln4-top dl { grid-template-columns: auto auto auto auto; }
1302: .t7rd-tot { width: 320px; }
1303: .t7rd-new td { background: var(--c45-v2-surface-brand); }
1304: .t7rd-toast { left: 50% !important; right: auto; top: 12px; bottom: auto !important; width: 580px; transform: translateX(-50%); z-index: 96; }
1305: .t7rd--result { margin-top: 56px; max-height: calc(100% - 88px); }
```

### CSS Chip + chữ vàng chân — `styles/t7.css:1322-1325`

```css
1322: .t7rn-foot > .t7sc-warn { display: inline-flex; align-items: center; justify-content: flex-end; gap: 6px; color: var(--c45-v2-text-warning); font-weight: 600; } .t7sc-warn .icon { font-size: 18px; }
1323: .t7sc-chip { display: inline-flex; align-items: center; height: 28px; padding: 0 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 999px; font-size: 12px; font-weight: 600; color: var(--c45-v2-text-secondary); cursor: pointer; }
1324: .t7sc-chip:hover { border-color: var(--c45-v2-border-brand); color: var(--c45-v2-text-primary); }
1325: .t7sc-chip.is-on { border-color: var(--c45-v2-border-brand); background: var(--c45-v2-surface-brand); color: var(--c45-v2-text-brand); }
```

### CSS Đếm mù / Đếm lại web (.t7cn / .t7rq) + biên bản (.t7rs) — `styles/t7.css:1328-1356`

```css
1328: .t7cn-bar { display: block; width: 180px; height: 8px; border-radius: 999px; background: var(--c45-v2-surface-subtle); overflow: hidden; } .t7cn-bar b { display: block; height: 100%; background: var(--c45-v2-text-info); }
1329: .t7cn-in { width: 140px; } .t7cn-in input { text-align: right; } .t7cn-in.is-focus { border-color: var(--c45-v2-action-primary-default); box-shadow: 0 0 0 3px var(--c45-v2-surface-brand); }
1330: .t7cn-search { width: 320px; height: 40px; }
1331: .t7rn-foot > .t7cn-cancel { margin-right: auto; } .t7rn-foot > .t7cn-cancel + span { flex: 1; text-align: right; }
1332: .t7cn1-h { display: flex; justify-content: space-between; align-items: center; gap: 24px; padding: 16px 20px 4px; }
1333: .t7cn1-p { display: flex; align-items: center; gap: 12px; } .t7cn1-p b { font-size: 24px; font-weight: 700; color: var(--c45-v2-text-primary); } .t7cn1-p b small { font-size: 16px; color: var(--c45-v2-text-secondary); } .t7cn1-p > span { font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
1334: .t7cn-kbd { font-size: 12px; color: var(--c45-v2-text-secondary); } .t7cn-kbd kbd { padding: 1px 6px; border: 1px solid var(--c45-v2-border-default); border-radius: 4px; font: inherit; font-weight: 600; }
1335: .t7cn-t td { height: 52px; } .t7cn-t td small { display: block; font-size: 12px; color: var(--c45-v2-text-secondary); } .t7cn-t td > b { font-weight: 600; }
1336: .t7cn-t .is-num { text-align: right; padding-right: 20px; } .t7cn-idx { width: 32px; padding-left: 20px !important; color: var(--c45-v2-text-secondary); }
1337: .t7cn-t tr.is-on td { background: var(--c45-v2-surface-brand); }
1338: .t7cn-addrow td { position: relative; border-bottom: 0; padding-top: 12px; padding-bottom: 16px; } .t7cn-addrow .t7ln-add { max-width: none; width: 100%; }
1339: .t7cn-t .t7ln4-none td .icon { font-size: 16px; vertical-align: -3px; color: var(--c45-v2-text-success); }
1340: .t7cn-addrow .t7ln4-dd { top: auto; bottom: calc(100% - 8px); margin: 0 0 4px; left: 0; right: 0; }
1341: .t7rn-foot > .t7cn-cancel { color: var(--c45-v2-text-danger) !important; }
1342: 
1343: /* Đếm lại web — "Nối tiếp bảng Đếm mù" (stocktake-recount-web.js, chốt Live 2026-12-02 PA1) */
1344: .t7cn-t th:first-child, .t7cn-t td:first-child { padding-left: 20px; } .t7cn-t th:last-child, .t7cn-t td:last-child { padding-right: 20px; }
1345: .t7rq-t .t7cn-in { width: 120px; }
1346: .t7rq-pills { display: inline-flex; gap: 4px; white-space: nowrap; }
1347: .t7rq-rc { display: inline-flex; align-items: center; gap: 10px; white-space: nowrap; }
1348: .t7rq-sum { display: flex; gap: 24px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); } .t7rq-sum b { font-size: 24px; font-weight: 700; margin-right: 4px; color: var(--c45-v2-text-primary); } .t7rq-sum .t7rq-warn { color: var(--c45-v2-text-warning); }
1349: 
1350: /* Kết quả kiểm kê web — hộp "Biên bản kiểm kê" (stocktake-result-web.js, chốt Live 2026-12-02 PA1); dùng lại .t7rd-* của phiếu nhận */
1351: .t7rs-cap { margin: 14px 0 0; font-size: 12px; font-weight: 700; color: var(--c45-v2-text-secondary); text-transform: uppercase; }
1352: .t7sd-title h2 .t7-badge { vertical-align: 4px; margin-left: 6px; }
1353: .t7rd-paper .t7rv-bottom { align-items: center; }
1354: .t7rs-empty { display: flex; align-items: flex-start; gap: 10px; margin-top: 16px; padding: 14px 16px; border-radius: 10px; background: var(--c45-v2-surface-canvas); font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
1355: .t7rs-empty > .icon { flex: 0 0 auto; font-size: 18px; } .t7rs-empty span { display: flex; flex-direction: column; } .t7rs-empty b { color: var(--c45-v2-text-primary); }
1356: .t7rs-empty.is-ok { background: var(--c45-v2-surface-success); } .t7rs-empty.is-ok > .icon { color: var(--c45-v2-text-success); }
```

### CSS Chân luồng: chữ lý do sau Hủy phiên + dính đáy — `styles/t7.css:1378, 1426`

```css
1378: .t7rn-foot > .t7cn-cancel + span, .t7rn-foot > span:first-child + span { flex: 1; text-align: right; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
1426: .t7rn-foot { position: sticky; bottom: 0; z-index: 3; }
```

### CSS iPhone Đếm mù (.t7bcm) — `styles/t7.css:1931-1966`

```css
1931: .t7bcm .t7bcm-more { display: grid; place-items: center; width: 40px; height: 40px; margin-right: 4px; padding: 0; border: 0; border-radius: 50%; background: transparent; color: var(--c45-v2-text-primary); font-size: 22px; cursor: pointer; }
1932: .t7bcm .t7bcm-tools { flex: 0 0 auto; display: flex; flex-direction: column; gap: 10px; padding: 10px 16px 12px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
1933: .t7bcm .t7bcm-prog { display: flex; align-items: center; gap: 10px; }
1934: .t7bcm .t7bcm-prog b { font-size: var(--sh-fs-sm); font-weight: 700; color: var(--c45-v2-text-primary); }
1935: .t7bcm .t7bcm-meter { flex: 1; height: 6px; border-radius: 3px; background: var(--c45-v2-neutral-150); overflow: hidden; }
1936: .t7bcm .t7bcm-meter i { display: block; height: 100%; border-radius: 3px; background: var(--c45-v2-action-primary-default); }
1937: .t7bcm .t7bcm-search { display: flex; align-items: center; gap: 8px; height: 40px; padding: 0 4px 0 12px; border: 1px solid transparent; border-radius: 10px; background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-secondary); font-size: 18px; }
1938: .t7bcm .t7bcm-search:focus-within { border-color: var(--c45-v2-action-primary-default); background: var(--c45-v2-surface-default); }
1939: .t7bcm .t7bcm-search input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-primary); }
1940: .t7bcm .t7bcm-clear { display: grid; place-items: center; width: 32px; height: 32px; padding: 0; border: 0; background: transparent; color: var(--c45-v2-text-secondary); font-size: 16px; }
1941: .t7bcm .t7bcm-seg { display: grid; grid-template-columns: repeat(3, 1fr); padding: 2px; border-radius: 9px; background: var(--c45-v2-neutral-150); }
1942: .t7bcm .t7bcm-seg button { height: 32px; padding: 0; border: 0; border-radius: 7px; background: transparent; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); cursor: pointer; }
1943: .t7bcm .t7bcm-seg .is-on { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-primary); box-shadow: var(--c45-v2-shadow-1); }
1944: .t7bcm .t7bcm-seg b { margin-left: 2px; color: var(--c45-v2-text-muted); }
1945: .t7bcm .t7bcm-scroll { padding: 12px 16px 24px; }
1946: .t7bcm .t7bcm-blind { display: flex; gap: 8px; margin: 0 4px 10px; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
1947: .t7bcm .t7bcm-blind svg { flex: 0 0 16px; font-size: 16px; }
1948: .t7bcm .t7bcm-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
1949: .t7bcm .t7bcm-group li { position: relative; display: flex; align-items: center; gap: 10px; min-height: 60px; padding: 8px 10px 8px 16px; }
1950: .t7bcm .t7bcm-group li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
1951: .t7bcm .t7bcm-gl { flex: 1; min-width: 0; display: flex; flex-direction: column; align-items: flex-start; gap: 2px; }
1952: .t7bcm .t7bcm-gl b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
1953: .t7bcm .t7bcm-gl > span { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
1954: .t7bcm .t7bcm-exp { font-style: normal; font-weight: 600; color: var(--c45-v2-text-danger); }
1955: .t7bcm .t7bcm-qty { flex: none; box-sizing: border-box; display: flex; align-items: center; width: 112px; height: 44px; padding: 0 10px; border: 1px solid var(--c45-v2-border-input); border-radius: 10px; background: var(--c45-v2-surface-default); }
1956: .t7bcm .t7bcm-qty:focus-within { border: 2px solid var(--c45-v2-action-primary-default); padding: 0 9px; }
1957: .t7bcm .t7bcm-qty input { flex: 1; width: 0; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font-family: var(--c45-v2-font-mono); font-size: 17px; font-weight: 700; text-align: right; color: var(--c45-v2-text-primary); }
1958: .t7bcm .t7bcm-qty em { margin-left: 6px; font-style: normal; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
1959: .t7bcm .t7bcm-add { display: flex; flex-wrap: wrap; align-items: center; justify-content: center; gap: 4px 6px; width: 100%; margin-top: 12px; padding: 12px; border: 1px dashed var(--c45-v2-border-strong); border-radius: 12px; background: transparent; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
1960: .t7bcm .t7bcm-add small { flex-basis: 100%; text-align: center; font-size: var(--sh-fs-xs); font-weight: 500; color: var(--c45-v2-text-secondary); }
1961: .t7bcm .t7bcm-done { display: flex; flex-direction: column; align-items: center; gap: 4px; padding: 32px 16px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); text-align: center; font-size: 32px; color: var(--c45-v2-text-success); }
1962: .t7bcm .t7bcm-done b { font-size: 15px; color: var(--c45-v2-text-primary); }
1963: .t7bcm .t7bcm-done span { font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
1964: .t7bcm .t7bcm-msg { padding-top: 32px; }
1965: .t7bcm .t7bcm-bottom { flex: 0 0 auto; display: flex; flex-direction: column; gap: 8px; padding: 12px 16px 30px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
1966: .t7bcm .t7bcm-why { margin: 0; text-align: center; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
```

### CSS iPhone Đếm lại (.t7rcv) — `styles/t7.css:1969-2010`

```css
1969: .t7rcv .t7rcv-exp { font-style: normal; font-weight: 600; color: var(--c45-v2-text-danger); }
1970: .t7rcv .t7rcv-more { display: grid; place-items: center; width: 40px; height: 40px; margin-right: 4px; padding: 0; border: 0; border-radius: 50%; background: transparent; color: var(--c45-v2-text-primary); font-size: 22px; cursor: pointer; }
1971: .t7rcv .t7rcv-bottom { flex: 0 0 auto; display: flex; flex-direction: column; gap: 8px; padding: 12px 16px 30px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
1972: .t7rcv .t7rcv-why { margin: 0; text-align: center; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
1973: .t7rcv .t7rcv-rs { display: grid; grid-template-columns: repeat(3, 1fr); padding: 2px; border-radius: 9px; background: var(--c45-v2-neutral-150); }
1974: .t7rcv .t7rcv-rs button { height: 32px; padding: 0 4px; border: 0; border-radius: 7px; background: transparent; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); cursor: pointer; white-space: nowrap; }
1975: .t7rcv .t7rcv-rs .is-on { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-primary); box-shadow: var(--c45-v2-shadow-1); }
1976: .t7rcv .t7rcv-qty { flex: none; box-sizing: border-box; display: flex; align-items: center; height: 44px; padding: 0 10px; border: 1px solid var(--c45-v2-border-input); border-radius: 10px; background: var(--c45-v2-surface-default); }
1977: .t7rcv .t7rcv-qty:focus-within { border: 2px solid var(--c45-v2-action-primary-default); padding: 0 9px; }
1978: .t7rcv .t7rcv-qty input { flex: 1; width: 0; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font-family: var(--c45-v2-font-mono); font-size: 17px; font-weight: 700; text-align: right; color: var(--c45-v2-text-primary); }
1979: .t7rcv .t7rcv-qty em { margin-left: 6px; font-style: normal; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
1980: .t7rcv .t7rcv-scroll { padding: 12px 16px 24px; }
1981: .t7rcv .t7rcv-sum { display: grid; grid-template-columns: repeat(3, 1fr); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
1982: .t7rcv .t7rcv-sum > * { display: flex; flex-direction: column; align-items: flex-start; gap: 2px; padding: 10px 12px; border: 0; background: transparent; font: inherit; text-align: left; }
1983: .t7rcv .t7rcv-sum > * + * { border-left: 1px solid var(--c45-v2-border-default); }
1984: .t7rcv .t7rcv-sum small { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); white-space: nowrap; }
1985: .t7rcv .t7rcv-sum b { font-size: 20px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
1986: .t7rcv .t7rcv-sum > div:first-child b { color: var(--c45-v2-text-warning); }
1987: .t7rcv .t7rcv-sum button { cursor: pointer; }
1988: .t7rcv .t7rcv-sum button span { display: inline-flex; align-items: center; font-size: var(--sh-fs-xs); font-weight: 600; color: var(--c45-v2-text-brand); }
1989: .t7rcv .t7rcv-sum button { position: relative; }
1990: .t7rcv .t7rcv-sum button span { position: absolute; right: 8px; top: 10px; }
1991: .t7rcv .t7rcv-sum button svg { font-size: 14px; }
1992: .t7rcv .t7rcv-note { margin: 10px 4px 14px; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
1993: .t7rcv .t7rcv-colh, .t7rcv .t7rcv-row { display: grid; grid-template-columns: 1fr 1fr 128px; gap: 8px; align-items: center; }
1994: .t7rcv .t7rcv-colh { padding: 0 13px 6px; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-secondary); }
1995: .t7rcv .t7rcv-colh span:last-child { text-align: right; }
1996: .t7rcv .t7rcv-card { display: flex; flex-direction: column; gap: 10px; padding: 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); }
1997: .t7rcv .t7rcv-card + .t7rcv-card { margin-top: 8px; }
1998: .t7rcv .t7rcv-head { display: flex; align-items: flex-start; gap: 8px; }
1999: .t7rcv .t7rcv-head > div { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
2000: .t7rcv .t7rcv-head b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
2001: .t7rcv .t7rcv-head span { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
2002: .t7rcv .t7rcv-row { padding: 8px 0; border-top: 1px solid var(--c45-v2-border-default); border-bottom: 1px solid var(--c45-v2-border-default); }
2003: .t7rcv .t7rcv-row > span.t7-mono { font-size: 18px; font-weight: 700; color: var(--c45-v2-text-primary); }
2004: .t7rcv .t7rcv-row > span.is-first { color: var(--c45-v2-text-warning); }
2005: .t7rcv .t7rcv-row em { margin-left: 4px; font-family: var(--c45-v2-font-sans, inherit); font-style: normal; font-size: var(--sh-fs-xs); font-weight: 500; color: var(--c45-v2-text-secondary); }
2006: .t7rcv .t7rcv-foot { display: flex; justify-content: flex-end; margin-top: -4px; }
2007: .t7rcv .t7rcv-keep { height: 32px; padding: 0 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 16px; background: var(--c45-v2-surface-default); font: inherit; font-size: var(--sh-fs-xs); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
2008: .t7rcv .t7rcv-reason { display: flex; align-items: center; gap: 10px; }
2009: .t7rcv .t7rcv-reason small { flex: none; width: 36px; font-size: var(--sh-fs-xs); font-weight: 600; color: var(--c45-v2-text-secondary); }
2010: .t7rcv .t7rcv-reason .t7rcv-rs { flex: 1; }
```

### CSS iPhone Sheet Mặt hàng khớp (.t7mm) — `styles/t7.css:2013-2028`

```css
2013: .t7mm.t7-sheet { background: var(--c45-v2-surface-canvas); }
2014: .t7mm .t7mm-head { display: flex; justify-content: space-between; gap: 12px; padding: 4px 16px 12px; }
2015: .t7mm .t7mm-head h2 { margin: 0; font-size: 20px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
2016: .t7mm .t7mm-head p { margin: 2px 0 0; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
2017: .t7mm .t7mm-x { flex: 0 0 36px; display: grid; place-items: center; width: 36px; height: 36px; margin: -4px -8px 0 0; padding: 0; border: 0; border-radius: 50%; background: var(--c45-v2-neutral-200); color: var(--c45-v2-text-secondary); font-size: 18px; cursor: pointer; }
2018: .t7mm .t7mm-body { min-height: 0; overflow: auto; padding: 0 16px 8px; }
2019: .t7mm .t7mm-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
2020: .t7mm .t7mm-group li { position: relative; display: flex; align-items: center; gap: 10px; min-height: 56px; padding: 10px 16px; }
2021: .t7mm .t7mm-group li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
2022: .t7mm .t7mm-t { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
2023: .t7mm .t7mm-t b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
2024: .t7mm .t7mm-t span { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
2025: .t7mm .t7mm-n { flex: none; display: flex; flex-direction: column; align-items: flex-end; gap: 2px; }
2026: .t7mm .t7mm-n b { font-size: 15px; line-height: 20px; font-weight: 700; color: var(--c45-v2-text-primary); }
2027: .t7mm .t7mm-n small { display: inline-flex; align-items: center; gap: 2px; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-success); }
2028: .t7mm .t7mm-n small svg { font-size: 14px; }
```

### CSS iPhone Biên lai (.t7kq) — `styles/t7.css:2031-2064`

```css
2031: .t7kq .t7kq-bottom { flex: 0 0 auto; padding: 12px 16px 30px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
2032: .t7kq .t7kq-acts { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; }
2033: .t7kq .t7kq-ct { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
2034: .t7kq .t7kq-ct b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
2035: .t7kq .t7kq-ct span { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
2036: .t7kq .t7kq-cn { flex: none; display: flex; flex-direction: column; align-items: flex-end; gap: 4px; }
2037: .t7kq .t7kq-cn .t7-mono { display: inline-flex; align-items: center; gap: 4px; font-size: 15px; color: var(--c45-v2-text-secondary); }
2038: .t7kq .t7kq-cn s { text-decoration-color: var(--c45-v2-text-muted); }
2039: .t7kq .t7kq-cn svg { font-size: 14px; color: var(--c45-v2-text-muted); }
2040: .t7kq .t7kq-cn b { font-weight: 700; color: var(--c45-v2-text-primary); }
2041: .t7kq .t7kq-scroll { padding: 16px; background: var(--c45-v2-surface-canvas); }
2042: .t7kq .t7kq-slip { border: 1px solid var(--c45-v2-border-default); border-radius: 16px; background: var(--c45-v2-surface-default); box-shadow: 0 2px 8px rgba(14, 17, 22, 0.06); }
2043: .t7kq .t7kq-top { display: flex; flex-direction: column; align-items: center; padding: 24px 20px 20px; text-align: center; }
2044: .t7kq .t7kq-ic { display: grid; place-items: center; width: 44px; height: 44px; border-radius: 50%; background: var(--c45-v2-text-success); color: var(--c45-v2-text-inverse); font-size: 24px; }
2045: .t7kq .t7kq-top h2 { margin: 12px 0 0; font-size: 18px; line-height: 24px; font-weight: 700; color: var(--c45-v2-text-primary); }
2046: .t7kq .t7kq-top p { margin: 4px 0 0; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
2047: .t7kq .t7kq-amt { display: flex; flex-direction: column; align-items: center; gap: 2px; margin-top: 16px; }
2048: .t7kq .t7kq-amt small { font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); }
2049: .t7kq .t7kq-amt b { font-size: 28px; line-height: 34px; font-weight: 700; color: var(--c45-v2-text-primary); }
2050: .t7kq .t7kq-amt span { font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); }
2051: .t7kq .t7kq-cut { position: relative; height: 1px; margin: 0 16px; border-top: 1px dashed var(--c45-v2-border-strong); }
2052: .t7kq .t7kq-cut::before, .t7kq .t7kq-cut::after { content: ''; position: absolute; top: -9px; width: 16px; height: 16px; border-radius: 50%; background: var(--c45-v2-surface-canvas); border: 1px solid var(--c45-v2-border-default); }
2053: .t7kq .t7kq-cut::before { left: -25px; clip-path: inset(0 0 0 50%); }
2054: .t7kq .t7kq-cut::after { right: -25px; clip-path: inset(0 50% 0 0); }
2055: .t7kq .t7kq-mid { padding: 12px 16px 4px; }
2056: .t7kq .t7kq-mid h3 { margin: 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 700; color: var(--c45-v2-text-secondary); }
2057: .t7kq .t7kq-mid ul { margin: 0; padding: 0; list-style: none; }
2058: .t7kq .t7kq-mid li { display: flex; align-items: center; gap: 10px; padding: 10px 0; }
2059: .t7kq .t7kq-mid li + li { border-top: 1px solid var(--c45-v2-border-default); }
2060: .t7kq .t7kq-meta { margin: 0; padding: 12px 16px 16px; border-top: 1px solid var(--c45-v2-border-default); background: var(--c45-v2-neutral-50, var(--c45-v2-surface-canvas)); border-radius: 0 0 16px 16px; }
2061: .t7kq .t7kq-meta div { display: flex; justify-content: space-between; gap: 12px; padding: 3px 0; font-size: var(--sh-fs-xs); line-height: 18px; }
2062: .t7kq .t7kq-meta dt { color: var(--c45-v2-text-secondary); }
2063: .t7kq .t7kq-meta dd { margin: 0; font-weight: 600; color: var(--c45-v2-text-primary); }
2064: .t7kq .t7kq-ic.is-warn { background: var(--c45-v2-icon-warning); }
```
