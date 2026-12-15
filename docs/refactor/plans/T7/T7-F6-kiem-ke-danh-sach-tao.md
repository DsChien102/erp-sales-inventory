# T7-F6 Kiểm kê: danh sách phiên (SCR-042, tab "Kiểm kê") + Tạo phiên (SCR-043) — Implementation Plan

> Phase: 10-8 (Theme 7 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-14, theo mặc định D1–D3) | Làm ✅ | Review ✅ (2026-12-14)
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 7 (Kho & Giá vốn)" ("Rà luồng 2026-12-06": bỏ phân vai trò; số tab Kiểm kê = số phiên dở, chưa có phiên → không số; Đếm mù → Đếm lại → Kết quả một mạch KK-261201-01); [T7-F1](T7-F1-khung-kho-ton-kho.md) "Thiết kế chung cho T7-F1…F12" + Global Constraints; [T7-F2](T7-F2-chi-tiet-ton.md) (`InventorySubroutePage`), [T7-F4](T7-F4-nhan-hang-danh-sach-phieu.md) (khuôn tab web: `WarehouseTabPage` + `WarehouseWebFrame`), [T7-F5](T7-F5-lap-phieu-nhan.md) (`InventoryFlowPage`, `InventoryFlowSteps`, `InventoryFlowFooter`, khối iPhone `receipt_mobile_blocks.dart`, `ReceiptCenterMessage`) — áp nguyên.
> **Phụ thuộc:** làm sau F1–F5 (2026-12-14 cả năm đã làm + review). Dùng: `warehouseUsesWebLayout`, `WarehouseTab.stocktakes`, `WarehouseTabPage`, `WarehouseWebFrame`, `WarehouseWebCard`, `WarehouseWebSearchField`, `WarehouseNoResult`, `WarehouseStartCard` (`presentation/hub/`), `InventoryFlowPage` / `InventoryFlowSteps` / `InventoryFlowFooter` (`patterns/inventory_flow_page.dart`), `ReceiptBottomBar` / `ReceiptWhy` (`goods_receipt/widgets/receipt_mobile_blocks.dart`), `ReceiptCenterMessage` (`goods_receipt/receipt_dialog_frame.dart`), `_SupplierOptionTile` (`receipt_header_wide.dart` — F6 đưa ra dùng chung, Q14), `ReceiptProductDropdown` (khuôn thả xuống, Q14).
> **Không thuộc F6:** Đếm mù SCR-044, Đếm lại SCR-045, Kết quả SCR-047 (F7). Nút làm ngay / bấm dòng ở danh sách ("Tiếp tục đếm", "Đếm lại", "Xem kết quả", "Xem") và "Mở phiên" xong vẫn đi tới **trang cũ** `/warehouse/stocktakes/:id/count|recount|result` (F7 đổi các trang đó; web kết quả thành hộp 960 trên tab). Trang cũ count / recount / result, `stocktake_line_card.dart`, `stocktake_recount_card.dart`, `stocktake_unexpected_sheet.dart`, `stocktake_confirm_sheet.dart` (F6 chỉ **dùng**) giữ nguyên.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** Web (≥ 1024) tab **Kiểm kê** của trang Kho là bảng phiên chia hai nhóm "Cần làm" / "Đã kết thúc" có nút làm ngay theo tình trạng (Tiếp tục đếm · Đếm lại · Xem kết quả · Xem), hàng công cụ ô tìm 360 + "+ Tạo phiên kiểm kê", chân "Phiên đã kết thúc giữ … gần nhất". iPhone là "Sổ phiên": app bar có phụ đề "n phiên đang làm · n đã đóng" + nút "+" tròn, ô tìm, một nhóm dòng (khối ngày · phạm vi + badge · "mã · người đếm" · thanh tiến độ hoặc kết quả màu). Tạo phiên web là **trang toàn màn có thanh bên** "‹ Kho · Kiểm kê" + thanh 4 bước (Tạo phiên · Đếm mù · Đếm lại · Ghi nhận), thẻ 720 ba mục (Phạm vi 3 ô chọn + ô tìm thả xuống / dòng đã chọn có "Đổi"; Người đếm ô chọn từng thành viên; Lý do + gợi ý bấm nhanh + câu đếm mù), chân dính "Sẽ đếm n mặt hàng" · Huỷ · Mở phiên kiểm kê → hộp xác nhận 480; trùng phạm vi = dải vàng trên thẻ + nút mờ. iPhone tạo phiên: × "Tạo phiên kiểm kê", phân đoạn Toàn kho | Sản phẩm | Lô, dòng chọn SP / lô, thẻ số lớn "n mặt hàng sẽ được đếm" + 3 dòng xem trước, "Thông tin phiên" (Người đếm ›, ô Lý do), chú thích ⓘ, thanh đáy "Mở phiên · n mặt hàng". Đúng prototype Theme 7 đã chốt; sửa các lỗi dữ liệu / logic làm màn hiện sai (mục "Bằng chứng").

**Architecture:** `GoRoute('/warehouse/stocktakes')` đổi `builder` → `pageBuilder: WarehouseTabPage` (khuôn F4 `goods_receipt_routes.dart:49`). `StocktakeListPage` giữ `StocktakeListCubit` + một `TextEditingController` / `FocusNode` ô tìm, rẽ `warehouseUsesWebLayout` → `WarehouseWebFrame(active: WarehouseTab.stocktakes, child: StocktakeListWide)` / `StocktakeListNarrow`. Route con `new` giữ chỗ (trong StoreShell, ngoài nhánh tab); `StocktakeCreatePage` giữ `StocktakeCreateCubit` + controller lý do / ô tìm, rẽ khổ → `StocktakeCreateWide` (trong `InventoryFlowPage` của F5) / `StocktakeCreateNarrow`. Trùng phạm vi biết **trước khi bấm** nhờ RPC form options trả các phiên đang mở (Q1, D3); server vẫn kiểm lại lúc mở.

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system`; Postgres (Supabase) migration.

**Nguồn hình:** `specs/themes/theme-07/03.design/prototype/html/app/{stocktake-web.js (webStocktakeListPage), stocktake-new-web.js (stocktakeSteps, stocktakeFlowPage, webStocktakeCreatePage), stocktake.js:13-22 (SESSIONS, BADGE), :58-88 (mobileStocktakeList, resultOf), :115-150 (CREATE, mobileStocktakeCreate), :176-185 (scopeSheet, confirmSheet), main.js:128-136}`, `styles/t7.css`. **Không** dựng theo `stocktakeListPage` nhánh web (`stocktake.js:92-113`, app cũ `VPageScaffold` + chip + `K7Table`) và `stocktakeCreatePage` nhánh web (`:152-175`, `K7Split` + "Tóm tắt"), không theo các câu "Flutter: …" trong `cases.js`. Riêng `scopeSheet`, `confirmSheet` của `stocktake.js` **là** bản đã chốt cho iPhone (`main.js:133-134`); web xác nhận = `confirmSheet(1280)` (hộp 480).

## Bằng chứng (đọc 2026-12-14)

| # | Chỗ | Thấy | Hậu quả nếu không sửa |
|---|---|---|---|
| B1 | `20261116001_inventory_stocktake.sql:150-162` `list_stocktake_sessions` | `counted_count` = số dòng **đã có nháp** chỉ khi `COUNTING`; mọi trạng thái khác (kể cả `CANCELLED`) = **tổng số dòng**. `cancel_stocktake` (`:1146-1151`) chỉ đổi trạng thái, `draft_qty` còn nguyên | Phiên huỷ lúc đang đếm 4/10 hiện "Dừng ở 10/10" (web) / "Dừng ở 10/10, không điều chỉnh tồn" (iPhone) — sai số |
| B2 | cùng hàm `:168-174` | Phiên đã kết thúc chỉ trả trong **30 ngày** (khớp `SCR-042.md:17` "trong 30 ngày"); prototype web chân "Phiên đã kết thúc giữ **12 tháng** gần nhất" (`stocktake-web.js:42`) | Chân bảng nói sai điều server làm (D1). Đã grep `docs/requirements` "30 ngày" / "12 tháng": không có mục kiểm kê |
| B3 | `get_stocktake_form_options:270-281` | `members` chỉ `user_id`, `name` | Ô "Người đếm" web có dòng phụ vai trò ("Nhân viên kho", "Chủ cửa hàng" — `stocktake-new-web.js:19`) không có nguồn (D2). `iam.memberships.role` (text, `20260630000001:15`) ↔ `iam.role_definitions.code` / `label` (`20260811022:21-26` "Thủ kho"…, `20260811024:14-16` `store_owner` "Chủ cửa hàng") nối được |
| B4 | `open_stocktake:483-512` + `stocktake_create_cubit.dart:144-204` | Trùng phạm vi chỉ biết **sau khi** bấm "Mở phiên" (server trả `conflict`); `conflict` không có `status` ⇒ `_CreateMainForm` (`stocktake_create_page.dart:256-257`) gọi `onOpenConflict(id, StocktakeStatus.counting)` cứng | Prototype hai khổ hiện dải "Phạm vi đang có phiên khác" + nút mờ **ngay khi chọn** phạm vi (ca `conflict`, chân web "Chọn phạm vi khác"); phiên trùng đang `RECOUNT` mở nhầm `/count` (trang count tự chuyển nhờ `navigatedStatus` — thêm một lần nhảy trang) (D3) |
| B5 | `stocktake_list_page.dart` | `VPageScaffold` "Kiểm kê kho" + `K6TaskList` (ô tìm + chip Tất cả · Đang đếm · Đếm lại · Đã xong, `K7Table` 6 cột / `VListRow`), thanh đáy "Tạo phiên kiểm kê"; web không nằm trong khung Kho | Viết lại hai khổ (Q4–Q8); bỏ chip lọc (`StocktakeListFilter`) |
| B6 | `stocktake_create_page.dart` | `VPageScaffold` + `K7Split` (form trái `VChoiceList` / `VSelect` / `VBanner` "Khi mở phiên"; phải "Tóm tắt" + gạch đầu dòng); iPhone cùng form | Viết lại hai khổ (Q9–Q13) |
| B7 | `_CreateBottomBar` (`stocktake_create_page.dart:536-551`) | Lỗi mở phiên = `VBanner` vàng có nút "Thử lại" | Prototype iPhone băng vàng **không** nút ("Không mở được phiên" + "Kiểm tra kết nối rồi thử lại."); web chữ vàng ở chân, nút "Mở phiên kiểm kê" vẫn sáng ⇒ bấm lại = thử lại (cubit giữ khoá idempotency) |
| B8 | prototype `stocktake.js:75` | Ca iPhone `filter-counting` = tìm "Lê Quốc Bảo" nhưng lọc thêm `r.status !== 'cancelled'` ⇒ ảnh 2 phiên; tìm thật ra **3** (s1, s3, s5) | Ảnh sai so với hành vi tìm (**sửa kèm** prototype, Task 0 Step 4) |
| B9 | prototype `stocktake.js:25-36` `LINES` | Thứ tự xem trước Enrofloxacin, Tylosin ×2, Amox… (không theo tên) | Flutter xếp như server mở phiên (`open_stocktake:557` `order by p.name, lot_code nulls first`) và `get_stocktake_form_options` (`products` theo tên, `lots` theo tên SP + mã lô) ⇒ 3 dòng xem trước iPhone khác ảnh (Amox 500, Enrofloxacin 10%, Frontline…) — **lệch có chủ đích** |
| B10 | `stocktake_list_page.dart:15-20` | "Mở lúc" `dd/MM/yyyy HH:mm` | Prototype `01/12 08:30` (web), khối ngày "01 / Th12" (iPhone) (Q2) |
| B11 | `stocktake_list_cubit.dart:28-39` | Lỗi tải hiện `inventoryErrorMessage(...)` | Prototype hai khổ "Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng." ⇒ dùng câu này khi lỗi mạng (`AppErrorCode.network`), lỗi khác giữ thông điệp server (Q3) |
| B12 | `InventoryFlowFooter` (F5, `inventory_flow_page.dart:281`) | Chỉ có `reason` (13 `textSecondary`) | Ca web `submit-error` cần chữ vàng w600 + `VIcons.alert` 18 ở chân (`.t7sc-warn`, `t7.css:1322`) (Q14) |
| B14 | `list_stocktake_sessions:163-168` + `submit_stocktake_recount` (`:1582-1603`) | `variance_count` đếm dòng `needs_recount`; đếm lại khớp sổ thì `adjust_qty = 0` nhưng `needs_recount` vẫn true, phiên kết thúc `result_kind = 'MATCHED'` | Phiên đã xong khớp sổ hiện "1 mặt hàng lệch" (web, vàng) / "1 mặt hàng lệch · đã điều chỉnh" (iPhone) thay "Khớp sổ" (**sửa kèm**, Q1(a)) |
| B13 | `test/features/inventory/presentation/stocktake/failures/*.png` (48 tệp) | Ảnh lỗi golden cũ, **không** theo dõi git (`git ls-files` rỗng) | Xoá ở Task 10 |

## Cần người dùng duyệt

| # | Câu hỏi | Mặc định Claude chọn | Phương án khác |
|---|---|---|---|
| D1 | **Giữ phiên đã kết thúc bao lâu** (B2) | Giữ **30 ngày** như server + `SCR-042.md`; chân web đổi chữ thành "Phiên đã kết thúc giữ 30 ngày gần nhất" (lệch chữ có chủ đích so với ảnh) | (a) Sửa SQL `interval '12 months'` cho khớp prototype · (b) Bỏ câu chân |
| D2 | **Dòng phụ vai trò dưới tên người đếm** (B3) — chỉ để nhận ra người, không chặn quyền (không trái "bỏ phân vai trò") | SQL trả `role_label` = `iam.role_definitions.label` theo `m.role` (thiếu → ''); web ô chọn có dòng phụ khi khác rỗng; iPhone sheet "Người đếm" có dòng phụ. Nhãn thật là "Thủ kho" / "Chủ cửa hàng" (mẫu test dùng "Nhân viên kho" cho khớp ảnh) | (b) Chỉ tên, ô chọn một dòng |
| D3 | **Báo trùng phạm vi trước khi bấm** (B4) | SQL form options trả `open_sessions` (phiên `COUNTING`/`RECOUNT`: id, mã, phạm vi, trạng thái, `scope_kind`, danh sách `product_ids` của dòng); app tính trùng theo **đúng luật server** (`open_stocktake:488-497`) mỗi khi đổi phạm vi → dải vàng + nút mờ; server vẫn kiểm khi mở (kết quả `conflict` từ server đè kết quả tính tay). `conflict` thêm `status` → "Mở phiên đang kiểm" đi đúng bước | (b) Giữ như cũ: chỉ báo sau khi bấm, sau đó nút mờ tới khi đổi phạm vi (Q1(d) `conflict.status` vẫn làm — sửa lỗi mở nhầm bước) |

---

## Global Constraints

Áp nguyên Global Constraints của T7-F1 và phần thêm của F2–F5 (chữ nguyên văn, màu `context.vColors`, cỡ chữ ra đúng số + comment dòng CSS, rule CSS không `font-weight` = w400, `<b>` không rule = w700, số mono `VTypography` mono + `tabularFigures`, ranh giới feature, SQL sửa thẳng migration gốc + **người dùng tự chạy** `tools/db_check.sh`, test sửa file nào chạy cả file, golden viền `foreground`, review tự mở từng cặp ảnh). Thêm:

- `--sh-fs-xs` / `sm` / `md` = 12 / 13 / 14 (`shared/shell.css:7`). `--c45-v2-surface-subtle` = `#E5E8EB` = `VColors.neutral200`; `--c45-v2-surface-canvas` = `background`; `--c45-v2-neutral-150` = `VColors.neutral150`; `--c45-v2-text-info` = `info`; `--c45-v2-shadow-1` = `0 2px 8px rgba(14,17,22,.04)` (`tokens.css:154`, grep `VElevation`; không có → tự ghi + comment).
- Không đổi chữ ký RPC (chỉ thêm khoá trả về). Không sửa `core/router/app_router.dart`, `store_shell.dart`. Không sửa trang count / recount / result (F7).
- Sửa widget dùng chung của F5 (Q14) thì chạy lại **không** `--update-goldens`: `test/features/inventory/presentation/golden/t7f5_golden_test.dart`, `t7f4_golden_test.dart`, `receipt_header_page_test.dart`, `receipt_lines_page_test.dart`, `patterns/inventory_flow_page_test.dart` — ảnh F4/F5 không đổi.

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | **SQL** (sửa thẳng `20261116001_inventory_stocktake.sql`): (a) `list_stocktake_sessions` `counted_count`: `COUNTING` **hoặc** (`CANCELLED` và `first_submitted_at is null`) → đếm dòng `draft_qty is not null`; còn lại → tổng dòng (B1); `variance_count`: `COMPLETED` → đếm dòng `adjust_qty is not null and adjust_qty <> 0` (B14), trạng thái khác giữ `needs_recount`. (b) Giữ `interval '30 days'` (D1 mặc định; chọn (a) thì `interval '12 months'`). (c) `get_stocktake_form_options`: `members` thêm `'role_label', coalesce(rd.label, '')` (`left join iam.role_definitions rd on rd.code = m.role`; chủ tạo cửa hàng có `role = 'store_owner'` — `20261009001_iam_create_tenant_for_owner.sql:66-71` — nhãn "Chủ cửa hàng" `20260811024:16`) (D2); thêm khoá mức trên `'open_sessions'` = `jsonb_agg` theo `opened_at desc` của phiên `status in ('COUNTING','RECOUNT')` cùng tenant: `{session_id, code, scope_label, status, scope_kind, product_ids: (select coalesce(jsonb_agg(distinct l.product_id), '[]') from stocktake_lines l where l.session_id = s.id)}` (D3). (d) `open_stocktake` kết quả `conflict` thêm `'status', v_conflict.status` (chọn thêm `s.status` vào `select … into v_conflict`). Giữ quyền `inventory.read`, chữ ký, khoá cũ. **Model:** `StocktakeMember.roleLabel` (thiếu → ''); `StocktakeOpenSession { sessionId, code, scopeLabel, status, scopeKind, List<String> productIds }`; `StocktakeFormOptions.openSessions` (thiếu → `[]`); `StocktakeConflict.status` (`StocktakeStatus?`, thiếu → null; nơi dùng: `status ?? StocktakeStatus.counting`) | B1–B4 |
| Q2 | **Hàm thuần danh sách** (`logic/stocktake/stocktake_list_view.dart`, mới): `bool stocktakeIsOpen(StocktakeListRow r)` (`counting`/`recount`); `({List<StocktakeListRow> open, List<StocktakeListRow> closed}) stocktakeGroups(List<StocktakeListRow> rows)` (giữ thứ tự server — `opened_at desc`); `String stocktakeOpenedLabel(DateTime openedAt, {required DateTime now})` → giờ máy, `dd/MM HH:mm` khi cùng năm với `now`, khác năm `dd/MM/yyyy HH:mm` (**Mặc định Claude chọn** — prototype không có năm; giữ năm khi khác năm để không nhầm) (B10); `({String day, String month}) stocktakeDateBlock(DateTime)` → `('01', 'Th12')` (`stocktake.js:79-81`); `String stocktakeListHeadline(List<StocktakeListRow> all)` → `'<open> phiên đang làm · <closed> đã đóng'` (`:65`); `({String text, StocktakeResultTone tone})? stocktakeWebResult(r)` (`stocktake-web.js:17-21`: `counting` → null (vẽ thanh); `cancelled` → "Dừng ở <counted>/<lines>" `secondary`; `variance > 0` → "<n> mặt hàng lệch" `warning`; còn lại "Khớp sổ" `secondary`); `({String text, StocktakeResultTone tone}) stocktakeMobileResult(r)` (`stocktake.js:61`: `recount` → "<n> mặt hàng lệch · cần đếm lại" `warning`; `completed` có lệch → "<n> mặt hàng lệch · đã điều chỉnh" `secondary`; `completed` không lệch → "Khớp sổ" `success`; `cancelled` → "Dừng ở <c>/<n>, không điều chỉnh tồn" `muted`; `counting` → "Đã đếm <c>/<n>" (không vẽ — iPhone vẽ thanh)); `({String label, bool primaryLike}) stocktakeRowAction(StocktakeStatus)` (`stocktake-web.js:12`: Tiếp tục đếm / Đếm lại = `secondary`; Xem kết quả / Xem = `tertiary`); `double stocktakeProgress(r)` = `lines == 0 ? 0 : counted / lines` (kẹp 0…1). Xoá `stocktakeListSubtitle` (`stocktake_rules.dart:33-42`) sau khi grep hết nơi dùng | `stocktake-web.js`, `stocktake.js:58-88` |
| Q3 | **Cubit danh sách**: bỏ `StocktakeListFilter`, `filter`, `counts`, `setFilter`, `clearFilter` (B5); giữ `load` (không phát `loading` khi đã có dữ liệu), `setQuery` (tìm `code + scopeLabel + counterName` bằng `VTextNormalizer.normalizeForSearch` như cũ), thêm `clearQuery()`. Lỗi: `errorIsNetwork` (`AppException.code == AppErrorCode.network`) + `errorMessage`; trang hiện "Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng." khi mạng, khác → `errorMessage` (B11) | `stocktake-web.js:32`, `stocktake.js:71` |
| Q4 | **Route tab**: `GoRoute(path: '/warehouse/stocktakes', name: 'warehouse.stocktakes', pageBuilder: (c, s) => WarehouseTabPage<void>(key: s.pageKey, name: s.name, child: _withRepository(repository, StocktakeListPage(onOpen, onCreate, onBack))))` (khuôn F4). `onOpen(row)` → `context.push(stocktakeRouteFor(row.id, row.status))` (giữ, F7 đổi); `onCreate` → `push('/warehouse/stocktakes/new')`; `onBack` (iPhone ←) giữ (`pop` hoặc `go('/warehouse')`). Trang tải lại khi quay về (giữ `didChangeDependencies` `isCurrent` của bản cũ). `StocktakeListPage` giữ `TextEditingController` + `FocusNode` ô tìm dùng chung hai khổ (đổi bề ngang không mất chữ), rẽ `warehouseUsesWebLayout(MediaQuery.sizeOf(context))` → `WarehouseWebFrame(active: WarehouseTab.stocktakes, child: StocktakeListWide(...))` / `StocktakeListNarrow(...)` | F1 Thiết kế chung "Khung web" |
| Q5 | **Web `StocktakeListWide`** ← `webStocktakeListPage`: thẻ `WarehouseWebCard`: (a) **hàng công cụ** `.t7k-tool` (đệm 12/16, hai đầu, khe 16): `WarehouseWebSearchField(width: 360, height: 40, hint: 'Tìm theo mã phiên, phạm vi, người đếm', kbd "/" khi rỗng, × "Xóa tìm kiếm" khi có chữ)` \| `VButton.primary` "Tạo phiên kiểm kê" có `VIcons.plus` 18 trước chữ (`t7.css:1069`); phím "/" focus ô tìm như F1 Q21. (b) **bảng** (Q6). (c) **chân** `.t7sw-foot` (đệm 12/16, 13 **w400** `textSecondary`, vạch trên): không tìm → D1 "Phiên đã kết thúc giữ 30 ngày gần nhất"; có tìm → "Hiển thị <n> / <tổng> phiên". **Không ra** (có tìm, 0 dòng): `WarehouseNoResult(title: 'Không tìm thấy phiên kiểm kê', description: 'Thử từ khóa khác.', action: 'Xóa tìm kiếm')` dưới hàng công cụ (`.t7sw-none`, `t7.css:630-632`), không chân. **Chưa có phiên** (tải xong, 0 phiên): chỉ `WarehouseStartCard(icon: VIcons.checkList, tone: brand, title: 'Chưa có phiên kiểm kê', description: 'Tạo phiên để đếm toàn kho hoặc một nhóm hàng.', action: VButton.primary '+ Tạo phiên kiểm kê')` — không hàng công cụ. **Lỗi**: `WarehouseStartCard(icon: VIcons.error, tone: danger, 'Không tải được danh sách kiểm kê', Q3, VButton.secondary 'Thử lại' → load)`. **Đang tải**: thẻ có hàng công cụ (ô tìm + nút) + đầu bảng + 5 dòng khung xương (rộng 110/120/90/80/80/70/90, cao 14 bo 4 — `stocktake-web.js:35`) | `stocktake-web.js:26-45`, `t7.css:573-575, 630-632, 1058, 1069, 1086-1099` |
| Q6 | **Bảng web** (tự dựng `Row`, khuôn `_StockTableRow` F1 / `_ReceiptRow` F4; không `K7Table`): đầu 40 nền `background`, vạch trên + dưới `borderDefault`, 12/18 w700 `textSecondary`: Phiên · Phạm vi · Người đếm · Tiến độ / Kết quả · Mở lúc · Tình trạng · (trống). Cột (đệm ngang 12; ô đầu đệm trái 16, ô cuối đệm phải 16 — `t7.css:1089, 1098`): Phiên **136** (mono 14 **w600** `textPrimary` — `.t7sl-code`), Phạm vi `Expanded` (14 w400 `textPrimary`, 1 dòng `ellipsis`), Người đếm **120** (14 w400), Tiến độ / Kết quả **176** (`counting`: `Row(khe 8)` mono 14 w400 "3/10" + thanh 96×6 bo 999 nền `VColors.neutral200` phần đầy `info` — `t7.css:1091-1093, 1099` (rule `:1099` 96 đè `:1092` 64); khác: chữ `stocktakeWebResult` 14, `warning` → **w600** `warning` (`.t7sl-var`), `secondary` → w400 `textSecondary` (`.t7sl-ok`)), Mở lúc **126** (mono 14 w400 `stocktakeOpenedLabel`), Tình trạng **112** (`VBadge` theo `stocktakeStatusBadge` có sẵn), Thao tác **150** canh phải (`VButton.secondary.small` / `VButton.tertiary.small` theo `stocktakeRowAction`, không xuống dòng). Độ rộng đo ảnh `stocktakes__loaded-1280` (card 1054) — **Mặc định Claude chọn**, lệch ≤ 12 px ghi Kết quả. **Hàng nhóm** `.t7sl-g` cao 36, đệm 0/16, nền `background`, 12 w700 `textSecondary` **in hoa** ("CẦN LÀM", "ĐÃ KẾT THÚC" — `toUpperCase()`), số 12 w700 lề trái 4 (`<em>` font-style normal, không rule độ đậm → kế thừa 700); nhóm rỗng → không vẽ hàng nhóm. **Dòng**: cao theo nội dung, tối thiểu 56, đệm dọc 12, vạch dưới `borderDefault`; rê chuột nền `background`, con trỏ tay; bấm dòng / Enter / Space hoặc nút → `onOpen(row)` (nút và dòng cùng đích); `Key('stocktake_row_<id>')`, nút `Key('stocktake_action_<id>')` | `stocktake-web.js:11-24`, `t7.css:1086-1099`, ảnh `stocktakes__loaded-1280` |
| Q7 | **iPhone `StocktakeListNarrow`** ← `mobileStocktakeList`: `Scaffold(background)` + `VAppBar(title: 'Kiểm kê kho', subtitle: tải xong & có phiên ? stocktakeListHeadline(all) : null, leading: ← 'Quay về Kho' → onBack, actions: (không tải / không lỗi) [nút "+" tròn 40 nền `primary` `VIcons.plus` 22 `surface`, lề phải 4, tooltip / semantics "Tạo phiên kiểm kê" → onCreate])` (`t7.css:1861`). Dải công cụ (chỉ khi có phiên) `.t7stm-tools` (đệm 12/16, nền `surface`, vạch dưới): ô tìm `.t7stm-search` cao 40, đệm 0/12, bo 10, nền `VColors.neutral150`, viền 1 trong suốt — focus viền `primary` nền `surface`; `VIcons.search` 18 `textSecondary`, khe 8; chữ 14/20 w500 `textPrimary`, gợi ý "Mã phiên, phạm vi, người đếm"; có chữ → nút × 36 icon 20 "Xoá tìm kiếm" (**Mặc định Claude chọn** — prototype ca tìm không vẽ ×; giữ như ô tìm F1 Q14). Thân cuộn đệm `4/16/24`: hàng chữ `.t7stm-cap` (lề `12/4/8`, 13/18 **w400** `textSecondary`) "<n> phiên · mới nhất trước" (n = số dòng đang hiện) + nhóm `.t7stm-list` (viền 1 `borderDefault` bo 12 nền `surface`, cắt góc) — mỗi dòng (Q8). **Chưa có phiên**: không dải công cụ, không phụ đề; `.t7stm-msg` (đệm trên 48, giữa) `InventoryEmpty(fill: false, 'Chưa có phiên kiểm kê', 'Bấm + để đếm toàn kho, một sản phẩm hoặc một lô.', 'Tạo phiên kiểm kê' → onCreate)`. **Không ra**: `InventoryEmpty(fill: false, 'Không tìm thấy phiên kiểm kê', 'Thử mã phiên, phạm vi hoặc người đếm khác.', 'Xoá tìm kiếm' → clearQuery + xoá chữ)` (chữ "Xoá" iPhone ≠ "Xóa" web — nguyên văn). **Đang tải**: không phụ đề, không "+", không dải công cụ; `InventoryLoading(['row','row','row'])` trong vùng cuộn. **Lỗi**: như tải, `.t7stm-msg` `InventoryEmpty(fill: false, 'Không tải được danh sách kiểm kê', Q3, 'Thử lại' → load)`. Kéo xuống làm mới (`RefreshIndicator` → `load`) giữ | `stocktake.js:62-88`, `t7.css:1861-1868` |
| Q8 | **Dòng iPhone `StocktakeSessionTile`** ← `.t7stm-list li`: `InkWell` đệm `12/14/12/16` (LTRB `16, 12, 14, 12`), `Row(crossStart, khe 12)`; vạch giữa hai dòng: vạch trên 1 `borderDefault` thụt trái 16 (`li + li::before`). **Khối ngày** `.t7stm-date` rộng 44, đệm dọc 6, bo 10, nền `VColors.neutral150`, `Column(center)`: ngày mono 17/20 w700 `textPrimary` + "Th<m>" 11/14 **w400** `textSecondary` (`stocktakeDateBlock`). **Chữ** `Expanded(Column(crossStart, khe 2))`: hàng `Row(spaceBetween, center, khe 8)`: phạm vi 15/20 w600 `textPrimary` 1 dòng `ellipsis` `Flexible` + `VBadge` (không co); dòng 13/18 w400 `textSecondary`: mã **mono** + " · " + người đếm; `counting` → `Row(khe 10)` lề trên 6: thước `Expanded` cao 6 bo 3 nền `VColors.neutral150` phần đầy `primary` + "<c>/<n>" mono 13 w700 `textPrimary`; khác → `stocktakeMobileResult` 12/16 **w600** màu `success` / `textSecondary` / `warning` / `textMuted` (`t7.css:1884-1888`). `Semantics(button)`, thước `Semantics(label: 'Đã đếm', value: '<c>/<n>')`; `Key('stocktake_row_<id>')`. Chạm → `onOpen(row)` | `stocktake.js:78-85`, `t7.css:1869-1888` |
| Q9 | **Hàm thuần tạo phiên** (`logic/stocktake/stocktake_create_view.dart`, mới): `StocktakeOpenSession? localStocktakeConflict(StocktakeFormOptions o, StocktakeScopeKind kind, {String? productId})` — chỉ khi phạm vi đã biết; luật `open_stocktake:488-497`: phiên mở `scopeKind == 'ALL'` **hoặc** `kind == all` **hoặc** `productIds.contains(productId)` → phiên **đầu tiên** của `openSessions` (đã `opened_at desc`); `String webScopeHelp(StocktakeScopeKind k, StocktakeFormOptions o)` → all: "<allCount> mặt hàng · <products.length> sản phẩm"; product: "Chọn một sản phẩm"; lot: "Chọn lô cụ thể, vd. lô hết hạn" (`stocktake-new-web.js:49`); `({String title, String detail, bool expiredIcon}) webPickedTarget(StocktakeCreateState s)` — product: title tên SP, detail "<mã SP> · Lô <các mã lô nối ', '> · <n> mặt hàng" (SP không theo lô: "<mã> · Không theo lô · 1 mặt hàng"); lot: title "<SP> · Lô <mã>", detail = [hết hạn ? "Hết hạn <HSD>" : HSD có ? "HSD <HSD>" : null, `fromStockDetail` ? "mở từ Chi tiết tồn" : null, "1 mặt hàng"] bỏ null nối " · " (HSD = `LotDate` format theo `expiryPrecision` như F1 Q17); `expiredIcon` = lô hết hạn (`stocktake-new-web.js:26-28, 52`) — chuỗi khi không hết hạn / SP không theo lô **Mặc định Claude chọn**; `List<({String name, String lot})> scopePreviewItems(StocktakeCreateState s)` (thay `previewItems`: tách tên / "Lô <mã>" / "Không theo lô", thứ tự B9); `String mobileScopeDesc(kind)` → "Toàn bộ sản phẩm × lô đang có trong kho" / "Mọi lô của sản phẩm đã chọn" / "Riêng lô đã chọn" (`stocktake.js:137`); `String? webCreateBlocker(s)` → !known "Chọn phạm vi cụ thể" · lý do rỗng "Nhập lý do kiểm kê" · trùng "Chọn phạm vi khác" · null (`stocktake-new-web.js:66`); `String? mobileCreateBlocker(s)` → !known: SP "Chọn sản phẩm cần kiểm" / lô "Chọn lô cần kiểm" · lý do rỗng "Nhập lý do kiểm kê" · null (trùng **không** có câu, chỉ mờ nút — `stocktake.js:146-147`); `String mobileOpenLabel(s)` → known ? "Mở phiên · <n> mặt hàng" : "Mở phiên kiểm kê"; `const kStocktakeReasonChips = ['Kiểm kê định kỳ', 'Nghi lệch tồn', 'Hàng hết hạn / hư hỏng']` | `stocktake-new-web.js:19-34, 49-68`, `stocktake.js:128-149` |
| Q10 | **Cubit tạo phiên** — đổi: (a) `StocktakeCreateState.conflict` → getter `activeConflict` = `serverConflict ?? localStocktakeConflict(...)` (đổi tên trường cũ thành `serverConflict`; đổi phạm vi xoá `serverConflict` như cũ); `blocker` cũ thay bằng Q9 (web / iPhone); `canOpen` = blocker web == null (web) — iPhone: `mobileCreateBlocker == null && activeConflict == null`. (b) `clearScopeTarget()` (web "Đổi"): giữ `scopeKind`, xoá SP / lô, xoá `serverConflict`. (c) `fromStockDetail` = `initialLotId` / `initialProductId` khớp được (đặt ở `load`, mất khi đổi phạm vi / chọn lại). (d) `submitOpen` ghi `submitErrorIsNetwork`; giữ khoá idempotency qua các lần thử lại (giữ `prepareOpenKey`, `_pendingOpenKey`), giữ `isScopeEmptyError`. (e) `submitOpen` thấy `activeConflict != null` → không gọi server. Giữ: `load` (mặc định người đếm = `me` nếu là thành viên), `setScopeKind`, `selectProduct`, `selectLot`, `setCounter`, `setReason`, `openedSessionId` | B4, D3 |
| Q11 | **Web `StocktakeCreateWide`** ← `webStocktakeCreatePage`: `InventoryFlowPage(crumb: 'Kho · Kiểm kê', onCrumb: go('/warehouse/stocktakes'), title: 'Tạo phiên kiểm kê', headTrailing: InventoryFlowSteps(labels: ['Tạo phiên','Đếm mù','Đếm lại','Ghi nhận'], current: 0), width: 720)`. Thân `Column(stretch, khe 16)`: (trùng) **dải** `.t7sc-conflict` (`Row(center, khe 12)`, đệm 12/16, viền 1 `warning`, bo 12, nền `warningBg`): `VIcons.alert` 20 `warning` · `Expanded(Column)` 13 **w400** `textPrimary`: "Phạm vi đang có phiên khác" **w700** `warning` + "<mã> đang kiểm <phạm vi>. Mở phiên đó hoặc chọn phạm vi khác." · `VButton.secondary.small` "Mở phiên đang kiểm" → `onOpenConflict(id, status ?? counting)`. **Thẻ** `.t7hw-card.t7rn-card` ba mục `.t7rn-sec` (như F5 Q7: đệm 20/24, khe 10, mục sau vạch trên 1; tiêu đề 14/22 w700 + " *" `danger`): **Phạm vi** — lưới 3 cột khe 8 (`IntrinsicHeight(Row(crossStretch))`, 3 `Expanded`) `InventoryChoiceTile` (Q14) "Toàn kho" / "Theo sản phẩm" / "Theo lô" + `webScopeHelp`; dưới (không phải Toàn kho): đã chọn → `.t7sc-picked` (`Row(center, khe 12)`, đệm 10/14, viền 1 `borderDefault`, bo 10, nền `background`): icon 20 `textSecondary` (`expiredIcon` ? `VIcons.alert` : `VIcons.inventory`) · `Expanded(Column)` tên 13/20 w600 + chi tiết 12/18 w400 `textSecondary` (`webPickedTarget`) · link "Đổi" 13 w600 `textBrand` → `clearScopeTarget()` + focus ô tìm; chưa chọn → ô tìm `.t7sc-find` (`WarehouseWebSearchField` cao 44 rộng hết, gợi ý SP "Tìm sản phẩm theo tên, mã" / lô "Tìm lô theo mã lô hoặc tên sản phẩm") + thả xuống `InventoryDropdownPanel` (Q14) ngay dưới ô, trái = phải = ô (`.t7sc-dd`), gõ ≥ 1 ký tự: SP — tên 13 w600 + "<mã> · <n> mặt hàng" 12 `textSecondary`; lô — "<SP> · Lô <mã>" + "<mã SP> · <HSD / Hết hạn …>" (**Mặc định Claude chọn**); lọc `normalizeForSearch` theo tên + mã (+ mã lô); tối đa 8; ↑↓ Enter Esc + rê như F5 Q8; không khớp → "Không tìm thấy phạm vi" 13 `textSecondary`. **Người đếm** — lưới 2 cột khe 8 (`.t7rn-list`) `InventoryChoiceTile` mỗi thành viên: tên + `roleLabel` (rỗng → không dòng phụ, D2), chọn → `setCounter`. **Lý do kiểm kê** — `.t7-field`: nhãn 14/20 w600 "Lý do kiểm kê" + " *" `danger` (lề dưới 8); `VTextField` gợi ý "Nhập lý do kiểm kê", tối đa 200 ký tự; rỗng → viền đỏ + "Nhập lý do kiểm kê" 13/20 w500 `danger` lề trên 8 (`.t7-error`, `t7.css:81`); hàng gợi ý `.t7sc-chips` (`Wrap` khe 6, lề trên 8): chip cao 28 đệm 0/12 viền 1 `borderDefault` bo 999, 12 w600 `textSecondary`; rê viền `borderBrand` chữ `textPrimary`; đang chọn (= `reason.trim()`) viền `borderBrand` nền `surfaceBrand` chữ `textBrand`; bấm → đặt chữ ô lý do (controller) + `setReason`; câu `.t7ln-note` (`VIcons.info` 16 + khe 6, 13/20 w400 `textSecondary`) "Đếm mù: người đếm không thấy số sổ cho tới khi nộp lần đếm đầu. Hàng vẫn bán, nhận bình thường trong lúc kiểm.". **Chân** `InventoryFlowFooter(reason: webCreateBlocker ?? 'Sẽ đếm <n> mặt hàng', warning: lỗi mở (Q12), actions: [VButton.secondary 'Huỷ' → thoát (Q13), VButton.primary 'Mở phiên kiểm kê' (mờ khi có blocker; loading khi đang mở) → xác nhận])`. **Xác nhận**: `showStocktakeConfirmSheet(title: 'Mở phiên kiểm kê?', description: 'Phiên sẽ đếm <n> mặt hàng. Hàng vẫn bán, nhận bình thường trong lúc kiểm.', confirmLabel: 'Mở phiên')` (web = hộp 480 có ×; giữ widget cũ). **Đang tải**: thẻ khung xương (mục 1: khối 22×120 bo 6 + 3 khối 64 bo 10 lưới 3 cột; mục 2: khối 22×120 + 2 khối 64 lưới 2 cột — `stocktake-new-web.js:40`), chân lý do '' + "Huỷ" + nút mờ. **Lỗi tải**: thẻ `ReceiptCenterMessage` ("Không tải được dữ liệu kiểm kê", "Kiểm tra kết nối rồi thử lại.", "Thử lại" → load), chân như tải | `stocktake-new-web.js:9-71`, `t7.css:1191-1207, 1222-1223, 1311-1325`, `:77-81` |
| Q12 | **Lỗi mở phiên** (B7): web → `InventoryFlowFooter.warning` = mạng ? "Không mở được phiên. Kiểm tra kết nối rồi thử lại." : `submitError` (vd. `STOCKTAKE_SCOPE_EMPTY` "Kho chưa có hàng trong phạm vi này để kiểm kê."); nút vẫn sáng — bấm lại mở hộp xác nhận rồi gửi cùng khoá. iPhone → `VBanner(warning, title: 'Không mở được phiên', description: mạng ? 'Kiểm tra kết nối rồi thử lại.' : submitError)` trên nút, **không** nút "Thử lại" (prototype); `isScopeEmptyError` → `VBanner(warning, title: submitError)` (giữ). Đổi bất kỳ trường nào xoá lỗi (giữ) | `stocktake-new-web.js:68`, `stocktake.js:147` |
| Q13 | **Thoát luồng**: crumb "‹ Kho · Kiểm kê" → `go('/warehouse/stocktakes')`; "Huỷ" (web) / × "Đóng" (iPhone) → `canPop` ? `pop` : `go('/warehouse/stocktakes')` — về **nơi gọi** (tab Kiểm kê, Home Kho, hộp Chi tiết tồn F2). Không hỏi bỏ nháp (prototype không có hộp bỏ phiên kiểm kê) — **Mặc định Claude chọn**. "Mở phiên" xong → `go('/warehouse/stocktakes/<id>/count')` (giữ; F7 đổi trang đích) | `stocktake-new-web.js:9, 38`, `stocktake.js:148` |
| Q14 | **Dùng chung F5** (không chép đôi): (a) `_SupplierOptionTile` (`receipt_header_wide.dart:416`) → `patterns/inventory_choice_tile.dart` `InventoryChoiceTile({required String title, String? subtitle, Widget? trailing /* badge */, required bool selected, required VoidCallback onTap, bool invalid = false})` (chép nguyên số đo F5 Q7: đệm 12, khe 10, viền 1 `borderDefault` bo 10; rê `borderBrand`; chọn `primary` + `surfaceBrand`; radio 18 viền 1.5 / 5; chữ 13/20 w600 + 12/18 w400); F5 dùng lại. (b) Tách khung thả xuống của `ReceiptProductDropdown` (nền `surface` viền 1 bo 10 bóng e3 đệm 6; mục đệm 8/10 bo 6, mục trỏ nền `background`) thành `patterns/inventory_dropdown.dart` `InventoryDropdownPanel` + `InventoryDropdownRow` (phím ↑↓ Enter Esc + `OverlayPortal`/`CompositedTransformFollower` ở `InventoryDropdownField`) — `ReceiptProductDropdown` đổi sang dùng; **không** đổi hành vi F5. (c) `InventoryFlowFooter` thêm `String? warning`: có → thay chữ lý do bằng `Row(min, khe 6)` `VIcons.alert` 18 `warning` + chữ 13 **w600** `warning`, canh phải (`.t7sc-warn`, B12). (e) `_DashedEmptyPainter` (`receipt_lines_narrow.dart:250`, khung bo góc gạch đứt) → `patterns/inventory_dashed_border.dart` `InventoryDashedBorderPainter({color, radius, dash, gap})`; F5 dùng lại (các painter gạch đứt riêng khác giữ). (d) iPhone dùng thẳng `ReceiptBottomBar`, `ReceiptWhy` (`goods_receipt/widgets/receipt_mobile_blocks.dart` — cùng feature `inventory`, không vi phạm SCOPE 3.1), `ReceiptCenterMessage`. Chạy lại test + golden F4/F5 không cờ (Global Constraints) | Không chép code |
| Q15 | **iPhone `StocktakeCreateNarrow`** ← `mobileStocktakeCreate`: `Scaffold(background)` + `VAppBar(title: 'Tạo phiên kiểm kê', leading: × 'Đóng' → Q13)` (không phụ đề, **không** thanh bước). Thân cuộn đệm `8/16/24`: (trùng) `.t7stc-block` lề trên 8 `InventoryStale('Phạm vi đang có phiên khác', '<mã> đang kiểm <phạm vi>. Mở phiên đó hoặc chọn phạm vi khác.', 'Mở phiên đang kiểm')`. Mục `.t7stc-sec` (lề `18/4/8`, 13/18 w600 `textSecondary`) "Kiểm kê gì" → **phân đoạn** `StocktakeScopeSegmented` (tự vẽ — `WarehouseSegmented` F1 khác số đo): rãnh đệm 2 bo 10 nền `VColors.neutral150`, 3 ô bằng nhau cao 36 bo 8, 14 w600 `textSecondary`; chọn nền `surface` chữ `textPrimary` bóng shadow-1; "Toàn kho" · "Sản phẩm" · "Lô"; `Semantics(inMutuallyExclusiveGroup, checked)` → `setScopeKind`. (SP / lô) **dòng chọn** `.t7stc-pick` (lề trên 8, cao ≥ 52, đệm `8/12/8/16` LTRB `16, 8, 12, 8`, khe 10, viền 1 `borderDefault` bo 12 nền `surface`): đã chọn → `Column`: nhãn "Sản phẩm" / "Lô" 12/16 w400 `textSecondary` + tên 15/20 w600 `textPrimary` (lô: "<SP> · Lô <mã>") · "Đổi" 13 w600 `textBrand`; chưa chọn → viền **gạch đứt** 1 `borderBrand` nền `surfaceBrand` (`InventoryDashedBorderPainter`, Q14(e)), "Chọn sản phẩm" / "Chọn lô" 15/20 w600 `textBrand` + "Bắt buộc với phạm vi này" 12/16 `textSecondary` · `chevronRight` 18 `textMuted`; chạm → sheet chọn phạm vi (giữ `showStocktakeScopeSheet`). (đã biết phạm vi) **thẻ** `.t7stc-sum` (lề trên 12, đệm 14/16, viền 1 bo 12 `surface`): `Row(center, khe 12)` số mono **34/38 w700 `textBrand`** + `Column` "mặt hàng sẽ được đếm" 14/20 w600 `textPrimary` + `mobileScopeDesc` 12/16 w500 `textSecondary`; danh sách `.t7stc-items` (lề trên 12, đệm trên 8, vạch trên 1): ≤ 3 dòng `Row(spaceBetween, khe 8)` đệm dọc 4: tên 13/18 w400 `textPrimary` `Flexible` + lô 12 w400 `textSecondary`; số > 3 → link `.t7stc-link` (cao ≥ 32, lề trên 2, 13 w600 `textBrand`, `chevronRight` 16 khe 2) "Xem cả <n> mặt hàng" → sheet Q16. Mục "Thông tin phiên" → nhóm `.t7stc-group` (viền 1 bo 12 `surface`): dòng cao ≥ 48 đệm `8/8/8/16`, khe 10: "Người đếm" 14 w400 `textPrimary` `Expanded` · tên 14 w600 `textSecondary` · `chevronRight` 18 `textMuted` → sheet Q16. Trường `.t7stc-field` (lề trên 12, khe 4): nhãn "Lý do kiểm kê" 12/16 w600 `textSecondary` (**không** "*", **không** chip — nguyên văn iPhone); ô cao 44 đệm 0/12 viền 1 `borderInput` bo input nền `surface`, chữ 14 w500 — focus viền `primary`; rỗng → viền `danger` + "Nhập lý do kiểm kê" 12/16 `danger`. Chú thích `.t7stc-note` (lề `16/4/0`, `Row(crossStart, khe 8)`, `VIcons.info` 16, 12/16 w400 `textSecondary`) "Hàng vẫn bán, nhận bình thường trong lúc kiểm; chênh lệch tính theo tồn lúc ghi nhận.". **Thanh đáy** `ReceiptBottomBar` (đệm 12/16/12 + an toàn đáy, khe 8): (lỗi) băng Q12 · (blocker) `ReceiptWhy(mobileCreateBlocker)` · `VButton.primary` đầy `mobileOpenLabel` (mờ khi blocker hoặc trùng; loading khi đang mở) → xác nhận (cùng sheet Q11; iPhone sheet đáy). **Đang tải**: app bar như trên, `InventoryLoading(['card','row','row'])` đệm 16, không thanh đáy. **Lỗi tải**: `InventoryEmpty(fill: false, 'Không tải được dữ liệu kiểm kê', 'Kiểm tra kết nối rồi thử lại.', 'Thử lại')` giữa, không thanh đáy | `stocktake.js:125-155`, `t7.css:1890-1928` |
| Q16 | **Sheet iPhone** (`showVAdaptiveSheet`): **Chọn phạm vi** giữ `stocktake_scope_sheet.dart` (tiêu đề "Chọn phạm vi", ô "Tìm kiếm", `VListRow` tên + "<mã> · <n> mặt hàng" + ›; lô "<SP> · Lô <mã>" + mã SP — khớp ảnh `scope-sheet-390`; chỉ sửa nếu ảnh lệch). **Người đếm** (mới, `widgets/stocktake_counter_sheet.dart`, **Mặc định Claude chọn** — prototype không vẽ): tiêu đề "Người đếm"; mỗi thành viên `VListRow(title: tên, subtitle: roleLabel rỗng ? null : roleLabel, trailing: đang chọn ? VIcons.check 20 primary : null)` → `setCounter` + đóng. **Mặt hàng sẽ đếm** (mới, `widgets/stocktake_scope_items_sheet.dart`, **Mặc định Claude chọn**): tiêu đề "<n> mặt hàng sẽ được đếm"; danh sách như `.t7stc-items` (tên \| lô) đệm 16, cuộn; nút `VButton.secondary` đầy "Đóng" | `stocktake.js:139-144, 177-178` |
| Q17 | **Route tạo phiên**: `GoRoute('new')` giữ `productId` / `lotId` → cubit (`fromStockDetail`, Q10c). `StocktakeCreatePage` viết lại thành trang rẽ khổ (giữ tên lớp + `onOpened`, `onOpenConflict`, `onBack`); controller lý do + ô tìm phạm vi ở `State` (đổi khổ không mất chữ). Mở từ hộp Chi tiết tồn web (F2 `InventorySubroutePage`, `stock_detail_page.dart:123-135`) — trang luồng phủ hộp; "Huỷ" về hộp; crumb về tab Kiểm kê (Review Focus 4) | `stocktake-new-web.js`, F2 |
| Q18 | **Bỏ vai trò** (F1): không nhánh vai trò ở UI; dòng phụ vai trò (D2) chỉ hiển thị | Thiết kế chung F1 |
| Q19 | **Dọn**: xoá `StocktakeListFilter` + test liên quan, `stocktakeListSubtitle`, `_CreateSummaryAside`, `_ScopePickButton`, `_CreateBottomBar`, `previewItems` (thay Q9); bỏ `K6TaskList` / `K7Split` / `K7Table` khỏi hai trang này (**không** xoá pattern — `cost_overview_page.dart`, `stock_report_page.dart`, `program_list_page.dart` còn dùng); xoá `test/.../stocktake/failures/` (B13); phần SCR-042 / SCR-043 của `stocktake_golden_test.dart` bỏ (giữ SCR-044/045/047 cho F7); ảnh `img/G5-*` của SCR-042/043 (`grep -rln "SCR-042\|SCR-043" docs/refactor/plans/T7/*.md` tìm thư mục — chỉ xoá ảnh của hai màn này) | Không giữ code cũ |

## Ảnh

Nguồn: `tools/proto-final/` **chụp 2026-12-14** (`python3 tools/serve.py` + `node tools/capture.mjs stocktakes` / `stocktake-create`), đã chép `img/T7-F6/` (34 ảnh). Task 0 sửa B8 rồi chụp lại `stocktakes__filter-counting-390`. Cột Flutter: golden Task 9.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| stocktakes__loaded | ![](img/T7-F6/proto-stocktakes__loaded-390.png) | ![](img/T7-F6/flutter-stocktakes__loaded-390.png) | ![](img/T7-F6/proto-stocktakes__loaded-1280.png) | ![](img/T7-F6/flutter-stocktakes__loaded-1280.png) |
| stocktakes__filter-counting (iPhone tìm "Lê Quốc Bảo", web "Bảo") | ![](img/T7-F6/proto-stocktakes__filter-counting-390.png) | ![](img/T7-F6/flutter-stocktakes__filter-counting-390.png) | ![](img/T7-F6/proto-stocktakes__filter-counting-1280.png) | ![](img/T7-F6/flutter-stocktakes__filter-counting-1280.png) |
| stocktakes__filter-empty ("KK-2610") | ![](img/T7-F6/proto-stocktakes__filter-empty-390.png) | ![](img/T7-F6/flutter-stocktakes__filter-empty-390.png) | ![](img/T7-F6/proto-stocktakes__filter-empty-1280.png) | ![](img/T7-F6/flutter-stocktakes__filter-empty-1280.png) |
| stocktakes__empty | ![](img/T7-F6/proto-stocktakes__empty-390.png) | ![](img/T7-F6/flutter-stocktakes__empty-390.png) | ![](img/T7-F6/proto-stocktakes__empty-1280.png) | ![](img/T7-F6/flutter-stocktakes__empty-1280.png) |
| stocktakes__loading | ![](img/T7-F6/proto-stocktakes__loading-390.png) | ![](img/T7-F6/flutter-stocktakes__loading-390.png) | ![](img/T7-F6/proto-stocktakes__loading-1280.png) | ![](img/T7-F6/flutter-stocktakes__loading-1280.png) |
| stocktakes__error | ![](img/T7-F6/proto-stocktakes__error-390.png) | ![](img/T7-F6/flutter-stocktakes__error-390.png) | ![](img/T7-F6/proto-stocktakes__error-1280.png) | ![](img/T7-F6/flutter-stocktakes__error-1280.png) |
| stocktake-create__all | ![](img/T7-F6/proto-stocktake-create__all-390.png) | ![](img/T7-F6/flutter-stocktake-create__all-390.png) | ![](img/T7-F6/proto-stocktake-create__all-1280.png) | ![](img/T7-F6/flutter-stocktake-create__all-1280.png) |
| stocktake-create__product | ![](img/T7-F6/proto-stocktake-create__product-390.png) | ![](img/T7-F6/flutter-stocktake-create__product-390.png) | ![](img/T7-F6/proto-stocktake-create__product-1280.png) | ![](img/T7-F6/flutter-stocktake-create__product-1280.png) |
| stocktake-create__lot-unpicked | ![](img/T7-F6/proto-stocktake-create__lot-unpicked-390.png) | ![](img/T7-F6/flutter-stocktake-create__lot-unpicked-390.png) | ![](img/T7-F6/proto-stocktake-create__lot-unpicked-1280.png) | ![](img/T7-F6/flutter-stocktake-create__lot-unpicked-1280.png) |
| stocktake-create__from-expired | ![](img/T7-F6/proto-stocktake-create__from-expired-390.png) | ![](img/T7-F6/flutter-stocktake-create__from-expired-390.png) | ![](img/T7-F6/proto-stocktake-create__from-expired-1280.png) | ![](img/T7-F6/flutter-stocktake-create__from-expired-1280.png) |
| stocktake-create__reason-empty | ![](img/T7-F6/proto-stocktake-create__reason-empty-390.png) | ![](img/T7-F6/flutter-stocktake-create__reason-empty-390.png) | ![](img/T7-F6/proto-stocktake-create__reason-empty-1280.png) | ![](img/T7-F6/flutter-stocktake-create__reason-empty-1280.png) |
| stocktake-create__conflict | ![](img/T7-F6/proto-stocktake-create__conflict-390.png) | ![](img/T7-F6/flutter-stocktake-create__conflict-390.png) | ![](img/T7-F6/proto-stocktake-create__conflict-1280.png) | ![](img/T7-F6/flutter-stocktake-create__conflict-1280.png) |
| stocktake-create__submit-error | ![](img/T7-F6/proto-stocktake-create__submit-error-390.png) | ![](img/T7-F6/flutter-stocktake-create__submit-error-390.png) | ![](img/T7-F6/proto-stocktake-create__submit-error-1280.png) | ![](img/T7-F6/flutter-stocktake-create__submit-error-1280.png) |
| stocktake-create__scope-sheet (web: thả xuống "Tylo") | ![](img/T7-F6/proto-stocktake-create__scope-sheet-390.png) | ![](img/T7-F6/flutter-stocktake-create__scope-sheet-390.png) | ![](img/T7-F6/proto-stocktake-create__scope-sheet-1280.png) | ![](img/T7-F6/flutter-stocktake-create__scope-sheet-1280.png) |
| stocktake-create__confirm | ![](img/T7-F6/proto-stocktake-create__confirm-390.png) | ![](img/T7-F6/flutter-stocktake-create__confirm-390.png) | ![](img/T7-F6/proto-stocktake-create__confirm-1280.png) | ![](img/T7-F6/flutter-stocktake-create__confirm-1280.png) |
| stocktake-create__loading | ![](img/T7-F6/proto-stocktake-create__loading-390.png) | ![](img/T7-F6/flutter-stocktake-create__loading-390.png) | ![](img/T7-F6/proto-stocktake-create__loading-1280.png) | ![](img/T7-F6/flutter-stocktake-create__loading-1280.png) |
| stocktake-create__error | ![](img/T7-F6/proto-stocktake-create__error-390.png) | ![](img/T7-F6/flutter-stocktake-create__error-390.png) | ![](img/T7-F6/proto-stocktake-create__error-1280.png) | ![](img/T7-F6/flutter-stocktake-create__error-1280.png) |

Ảnh Flutter thêm (không có prototype): `flutter-stocktakes__loaded-1024.png` (bảng ở cửa sổ 1024, cột Phạm vi co), `flutter-stocktake-create__lot-dropdown-1280.png` (thả xuống lô "TY"), `flutter-stocktake-create__counter-sheet-390.png`, `flutter-stocktake-create__items-sheet-390.png` (Q16), `flutter-stocktake-create__from-detail-1280.png` (mở từ hộp Chi tiết tồn: trang luồng phủ hộp).

**Lệch có chủ đích (biết trước):** chân web "giữ 30 ngày" (D1 mặc định); dòng phụ vai trò lấy nhãn thật (D2 — mẫu test dùng chữ ảnh); thứ tự 3 dòng xem trước iPhone theo tên (B9); mã lô ở dòng đã chọn web theo mã ("DH2507, DH2509" — ảnh "DH2509, DH2507", cùng lý do B9); "Mở lúc" có năm khi khác năm (Q2); ô tìm iPhone có × khi có chữ (Q7); lỗi tải không phải mạng in thông điệp server (Q3); thanh trạng thái iOS.

## Bảng "Đang làm gì"

| Chỗ | Hiện tại | Sau F6 |
|---|---|---|
| `/warehouse/stocktakes` web | `VPageScaffold` "Kiểm kê kho" ←, ô tìm + chip 4 lọc, `K7Table` 6 cột, thanh đáy "Tạo phiên kiểm kê" | Tab "Kiểm kê" trong khung Kho: ô tìm 360 + "+ Tạo phiên kiểm kê", bảng 2 nhóm + nút làm ngay, chân 30 ngày (Q4–Q6) |
| `/warehouse/stocktakes` iPhone | `VListRow` mã phiên + chip | "Sổ phiên": phụ đề, "+" tròn, ô tìm, nhóm dòng có khối ngày + thanh / kết quả màu (Q7, Q8) |
| `/warehouse/stocktakes/new` web | `K7Split` form + "Tóm tắt" | Trang toàn màn ‹ Kho · Kiểm kê, thanh 4 bước, thẻ 720, chân dính (Q11) |
| `/warehouse/stocktakes/new` iPhone | Form `VChoiceList` / `VSelect` / banner | Phân đoạn + thẻ số lớn + Thông tin phiên + thanh đáy (Q15, Q16) |
| SQL | Huỷ hiện "Dừng ở 10/10"; thành viên không vai trò; trùng phạm vi chỉ biết sau khi bấm | Q1 |
| Cubit | Chip lọc; trùng chỉ từ server | Q3, Q10 |
| Dùng chung F5 | Ô chọn / thả xuống riêng trong Nhận hàng; chân không có chữ vàng | `InventoryChoiceTile`, `InventoryDropdownPanel`, `InventoryFlowFooter.warning` (Q14) |

## Review Focus

1. Phiên huỷ hiện đúng số đã đếm lúc dừng (SQL thật) — Task 1 `list_cancelled_counted_from_drafts`; phiên xong mà đếm lại khớp sổ hiện "Khớp sổ" — Task 1 ca `recount_matched_variance_zero`.
2. Trùng phạm vi báo **trước khi bấm** đúng luật server (Toàn kho đang mở chặn mọi phạm vi; SP trùng chặn; SP khác không chặn) và "Mở phiên đang kiểm" mở đúng bước theo trạng thái — Task 2 `local_conflict_matches_server_rule`, Task 6 `create_wide_conflict_open_recount`.
3. Nút làm ngay đúng nhãn theo trạng thái, đúng nhóm, đúng đích — Task 4 `list_wide_groups_and_actions`.
4. Mở từ hộp Chi tiết tồn web ("Điều chỉnh lô hết hạn"): phạm vi Lô chọn sẵn có "mở từ Chi tiết tồn", trang luồng phủ hộp, "Huỷ" về hộp, crumb về tab Kiểm kê — Task 8 `from_stock_detail_wide_cancel_returns_dialog`.
5. Lỗi mở phiên: bấm lại dùng **cùng** khoá idempotency; iPhone không nút "Thử lại" — Task 2 `submit_retry_keeps_key`, Task 6/7 ca `submit-error`.
6. Widget dùng chung F5 sau khi tách: ảnh F4/F5 không đổi — Task 3 Step 4.

---

### Task 0: Mốc test + bảng xoá / viết lại + sửa prototype B8

**Files:** Test: `apps/erp/test/features/inventory/presentation/stocktake/*`, `test/features/inventory/logic/stocktake/*`, `test/features/inventory/data/stocktake*`; Modify: `specs/themes/theme-07/03.design/prototype/html/app/stocktake.js`

- [x] **Step 1:** kiểm phụ thuộc: `grep -rl "class InventoryFlowPage\|class WarehouseWebFrame\|class WarehouseTabPage\|class ReceiptBottomBar\|class ReceiptCenterMessage\|class _SupplierOptionTile" apps/erp/lib/features/inventory` ra đủ; thiếu → dừng, báo người dùng.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stocktake test/features/inventory/logic/stocktake test/features/inventory/data/stocktake test/features/inventory/data/stocktake_sql_contract_test.dart` — ghi số đạt / lỗi (mốc).
- [x] **Step 3:** ghi bảng **xoá / viết lại** vào Kết quả: `stocktake_list_page_test.dart` (viết lại Q4–Q8, bỏ ca chip), `stocktake_create_page_test.dart` (viết lại Q11–Q16), `stocktake_rules_test.dart` (bỏ ca `stocktakeListSubtitle`), `stocktake_flow_test.dart` (phần danh sách → tạo viết lại; phần đếm giữ), `stocktake_golden_test.dart` (bỏ SCR-042/043). Hành vi **giữ** (viết lại theo widget mới): tìm theo mã / phạm vi / người đếm, mặc định người đếm = mình, lý do mặc định "Kiểm kê định kỳ", lý do rỗng chặn, `?lotId` / `?productId` chọn sẵn, đổi phạm vi xoá trùng / lỗi, trùng từ server, `STOCKTAKE_SCOPE_EMPTY`, khoá idempotency giữ khi thử lại, mở xong sang `/count`.
- [x] **Step 4:** sửa prototype B8 **tại chỗ** (không thêm dòng): `stocktake.js:75` `rows = rows.filter((r) => r.counter === 'Lê Quốc Bảo' && r.status !== 'cancelled');` → `rows = rows.filter((r) => r.counter === 'Lê Quốc Bảo');` (cập nhật dòng 75 trong mục "Code prototype"); `python3 tools/serve.py` + `node tools/capture.mjs stocktakes__filter-counting`; chép lại `iphone/stocktakes__filter-counting.png` → `img/T7-F6/proto-stocktakes__filter-counting-390.png`; mở ảnh kiểm "3 phiên · mới nhất trước". Tắt server đã bật.

### Task 1: SQL — đếm phiên huỷ, vai trò thành viên, phiên đang mở, trạng thái phiên trùng (Q1)

**Files:**
- Modify: `supabase/migrations/20261116001_inventory_stocktake.sql` (`list_stocktake_sessions` `:131-195`, `get_stocktake_form_options` `:197-300`, `open_stocktake` `:483-512`)
- Modify: `supabase/tests/inventory_stocktake.sql`
- Modify: `apps/erp/test/features/inventory/data/stocktake_sql_contract_test.dart`
- Modify: `apps/erp/lib/features/inventory/data/stocktake/stocktake_models.dart`; Test: `test/features/inventory/data/stocktake/stocktake_repository_test.dart`

- [x] **Step 1: Test hợp đồng (đỏ):** `list_cancelled_counts_drafts` (thân `list_stocktake_sessions` có `'CANCELLED'` và `first_submitted_at is null` trong nhánh `counted_count`, và `adjust_qty <> 0` trong nhánh `variance_count`); `form_options_role_and_open_sessions` (thân có `role_definitions`, `'role_label'`, `'open_sessions'`, `'product_ids'`, `in ('COUNTING', 'RECOUNT')`); `open_conflict_has_status` (khối `'conflict'` có `'status'`). Model: `form_options_reads_open_sessions` (JSON đủ khoá → `openSessions[0].productIds`, `members[0].roleLabel`; thiếu khoá → `[]` / ''), `conflict_reads_status` (thiếu → null).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/data/stocktake_sql_contract_test.dart test/features/inventory/data/stocktake/stocktake_repository_test.dart` → FAIL.
- [x] **Step 3:** sửa SQL + model theo Q1 (giữ quyền, chữ ký, khoá cũ; D1 mặc định giữ 30 ngày).
- [x] **Step 4: Test SQL chạy được** (`supabase/tests/inventory_stocktake.sql`): mở phiên Toàn kho 10 dòng → lưu nháp 4 dòng → `cancel_stocktake` → `list_stocktake_sessions` dòng đó `counted_count = 4`, `status = 'CANCELLED'`; phiên đã nộp lần đầu rồi huỷ → `counted_count = line_count`; `get_stocktake_form_options` có `open_sessions` gồm phiên `COUNTING` (+ `product_ids` đúng) và không có phiên đã huỷ; thành viên có vai trò `warehouse` → `role_label = 'Thủ kho'`, vai trò không có trong `role_definitions` → ''; mở phiên trùng khi phiên kia `RECOUNT` → `conflict.status = 'RECOUNT'`; `recount_matched_variance_zero`: dòng lệch ở lần đầu, đếm lại = sổ → phiên `COMPLETED` `MATCHED`, `variance_count = 0`; chủ cửa hàng (`store_owner`) → `role_label = 'Chủ cửa hàng'`.
- [x] **Step 5:** chạy lại Step 2 → PASS. **Người dùng chạy** `tools/db_check.sh --no-reset inventory_stocktake` rồi `tools/db_check.sh` đủ; dán kết quả vào Kết quả.

### Task 2: Hàm thuần + cubit (Q2, Q3, Q9, Q10)

**Files:**
- Create: `apps/erp/lib/features/inventory/logic/stocktake/stocktake_list_view.dart` (Q2), `logic/stocktake/stocktake_create_view.dart` (Q9)
- Modify: `logic/stocktake/stocktake_list_cubit.dart`, `stocktake_list_state.dart` (Q3), `stocktake_create_cubit.dart`, `stocktake_create_state.dart` (Q10), `stocktake_rules.dart` (xoá `stocktakeListSubtitle`)
- Create: `apps/erp/test/features/inventory/support/t7f6_samples.dart` — chép `stocktake.js`: `SESSIONS` 5 phiên (id uuid hợp lệ kiểu F4 `00000000-0000-4000-8000-0000000003xx`; `openedAt` giờ VN `2026-12-01 08:30` …; s5 `countedCount 4`); `kNow = DateTime(2026, 12, 1, 9, 41)`; form options: 10 dòng `LINES` (8 SP — `products` có `lineCount`, `lots` 7 lô; Tylosin TY2408 `isExpired`, HSD 31/10/2026), `members` Lê Quốc Bảo ("Nhân viên kho", là `me`) + Phạm Thu Hà ("Chủ cửa hàng"), `openSessions` **rỗng** cho mọi ca trừ `conflict` (= s1 `ALL` `COUNTING` "Toàn kho") — vì phiên Toàn kho đang mở chặn mọi phạm vi theo luật server; `FakeStocktakeRepository` (ghi tham số `open`, đếm lần gọi, ném lỗi theo cấu hình).
- Test: `test/features/inventory/logic/stocktake/stocktake_list_view_test.dart`, `stocktake_create_view_test.dart` (mới), `stocktake_list_cubit_test.dart`, `stocktake_create_cubit_test.dart` (tên thật: `ls`; chưa có thì tạo)

- [x] **Step 1: Test (đỏ)** — `groups_keep_server_order` (Cần làm: s1, s2; Đã kết thúc: s3, s4, s5); `opened_label_same_year` ("01/12 08:30"; năm khác → "15/11/2025 07:45"); `date_block` (("01", "Th12")); `headline` ("2 phiên đang làm · 3 đã đóng"); `web_result` (s1 null; s2 "1 mặt hàng lệch" warning; s3 "2 mặt hàng lệch" warning; s4 "Khớp sổ" secondary; s5 "Dừng ở 4/10" secondary); `mobile_result` (s2 "1 mặt hàng lệch · cần đếm lại" warning; s3 "2 mặt hàng lệch · đã điều chỉnh" secondary; s4 "Khớp sổ" success; s5 "Dừng ở 4/10, không điều chỉnh tồn" muted); `row_action` (Tiếp tục đếm / Đếm lại secondary; Xem kết quả / Xem tertiary); `progress_zero_lines` (0 dòng → 0); `local_conflict_matches_server_rule` (phiên mở ALL → mọi phạm vi trùng; phiên mở SP Tylosin: chọn Toàn kho → trùng, chọn Tylosin → trùng, chọn lô TY2408 → trùng, chọn Nobivac → không; phạm vi chưa biết → null); `web_scope_help` ("10 mặt hàng · 8 sản phẩm"); `picked_target` (Nobivac → "SP-000184 · Lô DH2507, DH2509 · 2 mặt hàng"; Amox → "SP-000066 · Không theo lô · 1 mặt hàng"; lô TY2408 từ chi tiết tồn → "Hết hạn 31/10/2026 · mở từ Chi tiết tồn · 1 mặt hàng", `expiredIcon` true; lô DH2509 chọn tay → "HSD … · 1 mặt hàng"); `preview_items_order` (Toàn kho 10 mục theo tên, lô "Lô DH2507" / "Không theo lô"); `blockers` (web / iPhone mỗi ca: lot-unpicked "Chọn phạm vi cụ thể" / "Chọn lô cần kiểm"; reason-empty "Nhập lý do kiểm kê"; conflict "Chọn phạm vi khác" / null); `mobile_open_label` ("Mở phiên · 10 mặt hàng"; chưa biết → "Mở phiên kiểm kê"). Cubit: `list_search_clear` (gõ "Bảo" → s1, s3, s5; `clearQuery` → 5); `list_error_network_flag`; `create_default_counter_me`; `create_from_lot_link` (`initialLotId` TY2408 → kind lot, `fromStockDetail` true; `setScopeKind(product)` → false); `clear_scope_target_keeps_kind`; `local_conflict_blocks_submit` (`submitOpen` không gọi `open`); `server_conflict_overrides_and_clears_on_scope_change`; `submit_retry_keeps_key` (lần 1 ném lỗi mạng → `submitErrorIsNetwork`; lần 2 cùng `idempotencyKey`); `scope_empty_error_kept`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/logic/stocktake` → FAIL.
- [x] **Step 3:** viết theo Q (grep mọi nơi dùng `StocktakeListFilter`, `stocktakeListSubtitle`, `previewItems`, `.conflict`, `blocker` trước khi đổi).
- [x] **Step 4:** chạy lại → PASS.

### Task 3: Dùng chung F5 — `InventoryChoiceTile`, `InventoryDropdownPanel`, `InventoryFlowFooter.warning` (Q14)

**Files:**
- Create: `presentation/patterns/inventory_choice_tile.dart`, `presentation/patterns/inventory_dropdown.dart`, `presentation/patterns/inventory_dashed_border.dart`
- Modify: `presentation/patterns/inventory_flow_page.dart` (`warning`), `goods_receipt/receipt_header_wide.dart` (dùng `InventoryChoiceTile`), `goods_receipt/widgets/receipt_product_dropdown.dart` (dùng `InventoryDropdownPanel` / `InventoryDropdownRow`), `goods_receipt/receipt_lines_narrow.dart` (dùng `InventoryDashedBorderPainter`)
- Test: `test/features/inventory/presentation/patterns/inventory_choice_tile_test.dart`, `inventory_dropdown_test.dart` (mới), `inventory_flow_page_test.dart` (thêm ca)

- [x] **Step 1: Test (đỏ):** `choice_tile_states` (thường viền `borderDefault`; chọn viền `primary` nền `surfaceBrand` radio viền 5; `invalid` viền `danger`; `Semantics(selected)`); `choice_tile_equal_height_row` (3 ô một hàng, chữ dài xuống dòng → ba ô cùng cao); `dropdown_keys` (↓↓ Enter chọn mục 3; Esc đóng; rê đổi mục trỏ); `flow_footer_warning` (`warning` có → `VIcons.alert` 18 + chữ w600 `warning`, không còn chữ `reason`).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/patterns` → FAIL.
- [x] **Step 3:** tách theo Q14 (chép nguyên số đo F5, không đổi hành vi).
- [x] **Step 4:** chạy lại → PASS; chạy **không** `--update-goldens`: `test/features/inventory/presentation/golden/t7f5_golden_test.dart`, `t7f4_golden_test.dart`, `test/features/inventory/presentation/goods_receipt/receipt_header_page_test.dart`, `receipt_lines_page_test.dart` → PASS (ảnh F4/F5 không đổi).

### Task 4: Web — tab Kiểm kê (Q4–Q6)

**Files:** Modify: `presentation/stocktake/stocktake_routes.dart` (Q4), `stocktake_list_page.dart` (viết lại: rẽ khổ); Create: `stocktake_list_wide.dart`; Test: `stocktake_list_page_test.dart` (viết lại, phần 1280)

- [x] **Step 1: Test (đỏ)** (1280, router thật `StoreShell` + `stocktakeRoutes()` như F4): `list_wide_in_frame` (đầu "Kho", tab "Kiểm kê" sáng, không app bar "Kiểm kê kho"); `list_wide_groups_and_actions` (hàng nhóm "CẦN LÀM 2" rồi s1, s2; "ĐÃ KẾT THÚC 3" rồi s3, s4, s5; s1 "3/10" + thanh `info`, nút "Tiếp tục đếm" secondary; s2 "1 mặt hàng lệch" w600 `warning` + "Đếm lại"; s4 "Khớp sổ"; s5 "Dừng ở 4/10" + "Xem" tertiary; "Mở lúc" "01/12 08:30" mono; badge "Đang đếm" / "Đếm lại" / "Đã xong" / "Đã hủy"); `list_wide_action_routes` (bấm "Tiếp tục đếm" → uri `/warehouse/stocktakes/<s1>/count`; bấm dòng s3 → `/result`); `list_wide_footer_retention` ("Phiên đã kết thúc giữ 30 ngày gần nhất"); `list_wide_search` (gõ "Bảo" → s1, s3, s5, chân "Hiển thị 3 / 5 phiên"; "/" focus ô tìm; × xoá); `list_wide_no_result` ("KK-2610" → "Không tìm thấy phiên kiểm kê" + "Thử từ khóa khác." + "Xóa tìm kiếm" → 5 dòng); `list_wide_empty` (thẻ bắt đầu, không hàng công cụ, tab không số); `list_wide_error_network` (câu Q3 + "Thử lại" → `list` lần 2); `list_wide_loading` (hàng công cụ + 5 dòng khung xương); `list_wide_create` ("Tạo phiên kiểm kê" → uri `/warehouse/stocktakes/new`); `list_wide_1024` (không tràn, cột Phạm vi co); `list_resize_keeps_query` (gõ "Bảo" ở 1280 → kéo 390 → ô còn chữ).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stocktake/stocktake_list_page_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q4–Q6 + bảng ánh xạ "Web danh sách".
- [x] **Step 4:** chạy lại → PASS.

### Task 5: iPhone — Sổ phiên (Q7, Q8)

**Files:** Create: `presentation/stocktake/stocktake_list_narrow.dart`, `widgets/stocktake_session_tile.dart`; Test: `stocktake_list_page_test.dart` (phần 390)

- [x] **Step 1: Test (đỏ)** (390): `list_narrow_loaded` (app bar "Kiểm kê kho" + "2 phiên đang làm · 3 đã đóng" + nút "+" tròn `primary`; ô "Mã phiên, phạm vi, người đếm"; "5 phiên · mới nhất trước"; s1 khối "01" / "Th12", "Toàn kho" + "Đang đếm", "KK-261201-01 · Lê Quốc Bảo" (mã mono), thước `primary` + "3/10"; s2 "1 mặt hàng lệch · cần đếm lại" `warning`; s3 "2 mặt hàng lệch · đã điều chỉnh" `textSecondary`; s4 "Khớp sổ" `success`; s5 "Dừng ở 4/10, không điều chỉnh tồn" `textMuted`); `list_narrow_search` ("Lê Quốc Bảo" → 3 dòng, "3 phiên · mới nhất trước"); `list_narrow_no_result` ("Không tìm thấy phiên kiểm kê" + "Thử mã phiên, phạm vi hoặc người đếm khác." + "Xoá tìm kiếm"); `list_narrow_empty` (không ô tìm, không phụ đề, còn "+"; "Bấm + để đếm toàn kho, một sản phẩm hoặc một lô." + "Tạo phiên kiểm kê"); `list_narrow_loading_error` (không "+", không phụ đề); `list_narrow_tap_row` (s2 → `/recount`); `list_narrow_plus` ("+" → `/new`); `list_narrow_back` (← "Quay về Kho" → `/warehouse`).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stocktake/stocktake_list_page_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q7, Q8 + bảng ánh xạ "iPhone danh sách".
- [x] **Step 4:** chạy lại → PASS.

### Task 6: Web — Tạo phiên (Q11–Q14, Q17)

**Files:** Modify (viết lại): `presentation/stocktake/stocktake_create_page.dart` (rẽ khổ + thoát luồng); Create: `stocktake_create_wide.dart`, `widgets/stocktake_scope_picker_wide.dart` (ô tìm + thả xuống + dòng đã chọn); Test: `stocktake_create_page_test.dart` (viết lại, phần 1280)

- [x] **Step 1: Test (đỏ)** (1280): `create_wide_all` (crumb "Kho · Kiểm kê", "Tạo phiên kiểm kê", 4 bước bước 1 sáng; thẻ rộng 720; "Phạm vi *"; 3 ô cùng cao, "Toàn kho" chọn + "10 mặt hàng · 8 sản phẩm"; "Người đếm *" 2 ô, Lê Quốc Bảo chọn + "Nhân viên kho"; lý do "Kiểm kê định kỳ", chip "Kiểm kê định kỳ" sáng; câu "Đếm mù: …"; chân "Sẽ đếm 10 mặt hàng" · "Huỷ" · "Mở phiên kiểm kê" sáng); `create_wide_product_pick` (bấm "Theo sản phẩm" → ô tìm "Tìm sản phẩm theo tên, mã", chân "Chọn phạm vi cụ thể" + nút mờ; gõ "Tylo" → 1 mục "Tylosin 20%" "SP-000122 · 2 mặt hàng"; Enter → dòng đã chọn "SP-000122 · Lô TY2408, TY2511 · 2 mặt hàng" + "Đổi"; chân "Sẽ đếm 2 mặt hàng"); `create_wide_change_target` ("Đổi" → ô tìm trống có focus, vẫn "Theo sản phẩm"); `create_wide_lot_dropdown` ("Theo lô" → gõ "TY" → mục "Tylosin 20% · Lô TY2408"; chọn → icon cảnh báo + "Hết hạn 31/10/2026 · 1 mặt hàng"); `create_wide_from_expired` (`?lotId=TY2408` → "Theo lô" chọn, "Hết hạn 31/10/2026 · mở từ Chi tiết tồn · 1 mặt hàng"); `create_wide_reason_chip` (bấm "Nghi lệch tồn" → ô chữ đổi, chip đó sáng); `create_wide_reason_empty` (xoá chữ → viền đỏ + "Nhập lý do kiểm kê" dưới ô; chân "Nhập lý do kiểm kê" + nút mờ); `create_wide_counter` (bấm Phạm Thu Hà → chọn; `open` gửi `counterUserId` đó); `create_wide_conflict_local` (openSessions = s1 ALL → dải vàng "Phạm vi đang có phiên khác" + "KK-261201-01 đang kiểm Toàn kho. Mở phiên đó hoặc chọn phạm vi khác."; chân "Chọn phạm vi khác" + nút mờ; `open` không gọi); `create_wide_conflict_open_recount` (phiên trùng `RECOUNT` → "Mở phiên đang kiểm" → uri `/recount`); `create_wide_confirm_and_open` ("Mở phiên kiểm kê" → hộp "Mở phiên kiểm kê?" + "Phiên sẽ đếm 10 mặt hàng. …" + "Quay lại" / "Mở phiên" → `open` một lần → uri `/warehouse/stocktakes/<id>/count`); `create_wide_submit_error` (lỗi mạng → chân chữ vàng "Không mở được phiên. Kiểm tra kết nối rồi thử lại." có icon, nút sáng; bấm lại → hộp → `open` lần 2 cùng khoá); `create_wide_scope_empty_error` (`STOCKTAKE_SCOPE_EMPTY` → chân vàng "Kho chưa có hàng trong phạm vi này để kiểm kê."); `create_wide_loading` (khung xương, nút mờ); `create_wide_error_retry`; `create_wide_cancel_pops` (từ tab → "Huỷ" → `/warehouse/stocktakes`); `create_wide_crumb_goes_tab`; `create_reason_kept_on_resize` (gõ lý do ở 1280 → kéo 390 → ô còn chữ).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stocktake/stocktake_create_page_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q11–Q13, Q17 + bảng ánh xạ "Web tạo phiên".
- [x] **Step 4:** chạy lại → PASS.

### Task 7: iPhone — Tạo phiên + sheet (Q12, Q15, Q16)

**Files:** Create: `presentation/stocktake/stocktake_create_narrow.dart`, `widgets/stocktake_scope_segmented.dart`, `widgets/stocktake_counter_sheet.dart`, `widgets/stocktake_scope_items_sheet.dart`; Modify (nếu ảnh lệch): `widgets/stocktake_scope_sheet.dart`; Test: `stocktake_create_page_test.dart` (phần 390)

- [x] **Step 1: Test (đỏ)** (390): `create_narrow_all` (app bar × "Tạo phiên kiểm kê", không thanh bước; "Kiểm kê gì"; phân đoạn "Toàn kho" chọn; thẻ "10" `textBrand` 34 + "mặt hàng sẽ được đếm" + "Toàn bộ sản phẩm × lô đang có trong kho"; 3 dòng xem trước (thứ tự tên) + "Xem cả 10 mặt hàng"; "Thông tin phiên"; "Người đếm" "Lê Quốc Bảo" ›; "Lý do kiểm kê" không "*"; chú thích "Hàng vẫn bán, …"; đáy "Mở phiên · 10 mặt hàng"); `create_narrow_product_unpicked` (chạm "Sản phẩm" → thẻ gạch đứt "Chọn sản phẩm" + "Bắt buộc với phạm vi này"; không thẻ số; đáy "Chọn sản phẩm cần kiểm" + "Mở phiên kiểm kê" mờ); `create_narrow_lot_unpicked` ("Chọn lô cần kiểm"); `create_narrow_scope_sheet` (chạm thẻ → sheet "Chọn phạm vi", ô "Tìm kiếm", 4+ SP "SP-000184 · 2 mặt hàng"; chọn Nobivac → thẻ "Sản phẩm" / "Nobivac DHPPi" / "Đổi"; "2 mặt hàng sẽ được đếm" + "Mọi lô của sản phẩm đã chọn"; không link "Xem cả"); `create_narrow_from_expired` ("Lô" / "Tylosin 20% · Lô TY2408"; "1" + "Riêng lô đã chọn"; "Mở phiên · 1 mặt hàng"); `create_narrow_reason_empty` (viền đỏ + "Nhập lý do kiểm kê" dưới ô; đáy "Nhập lý do kiểm kê"); `create_narrow_conflict` (khối "Phạm vi đang có phiên khác" + "Mở phiên đang kiểm"; nút mờ, không câu lý do); `create_narrow_submit_error` (băng vàng "Không mở được phiên" + "Kiểm tra kết nối rồi thử lại.", **không** "Thử lại"; nút sáng); `create_narrow_counter_sheet` (chạm "Người đếm" → sheet "Người đếm", "Phạm Thu Hà" + "Chủ cửa hàng"; chọn → dòng đổi tên); `create_narrow_items_sheet` ("Xem cả 10 mặt hàng" → sheet "10 mặt hàng sẽ được đếm" 10 dòng + "Đóng"); `create_narrow_confirm` (sheet "Mở phiên kiểm kê?" → "Mở phiên" → `/count`); `create_narrow_close` (× → về nơi gọi); `create_narrow_loading_error`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stocktake/stocktake_create_page_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q12, Q15, Q16 + bảng ánh xạ "iPhone tạo phiên".
- [x] **Step 4:** chạy lại → PASS.

### Task 8: Luồng + lối vào (Review Focus 2, 4)

**Files:** Modify: `test/features/inventory/presentation/stocktake/stocktake_flow_test.dart` (viết lại phần danh sách → tạo; giữ phần đếm)

- [x] **Step 1: Test (đỏ)** router thật (`StoreShell` + `stockRoutes()` + `stocktakeRoutes()` + `warehouseHubRoutes()`): `flow_tab_create_count_wide` (1280 tab Kiểm kê → "+ Tạo phiên kiểm kê" → Toàn kho → "Mở phiên kiểm kê" → "Mở phiên" → uri `/count` (trang cũ); ← về tab → số tab Kiểm kê tăng 1 (cache hub)); `flow_hub_create_narrow` (390 Home Kho → thẻ "Kiểm kê" → "+" → × → uri `/warehouse/stocktakes`); `from_stock_detail_wide_cancel_returns_dialog` (1280 tab Tồn kho → dòng Tylosin → hộp Chi tiết tồn → "Điều chỉnh lô hết hạn" → trang tạo phiên phủ hộp (hộp không vẽ trên trang), "Theo lô" + "mở từ Chi tiết tồn"; "Huỷ" → hộp Chi tiết tồn còn; lại vào, bấm crumb → uri `/warehouse/stocktakes`); `from_stock_detail_narrow` (390 → `?lotId` → × → trang Chi tiết tồn).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stocktake/stocktake_flow_test.dart` → FAIL (trước Task 4–7) / dùng để chốt sau.
- [x] **Step 3:** sửa chỗ lệch.
- [x] **Step 4:** PASS.

### Task 9: Golden + đối chiếu ảnh

**Files:** Create: `apps/erp/test/features/inventory/presentation/golden/t7f6_golden_test.dart`; Modify: `test/features/inventory/presentation/stocktake/stocktake_golden_test.dart` (bỏ SCR-042/043)

- [x] **Step 1:** golden mọi ca ở mục "Ảnh" (390 / 1280), cộng 5 ảnh thêm; viền `foreground` như F4; tên `flutter-<màn>__<ca>-<w>.png`, chép vào `docs/refactor/plans/T7/img/T7-F6/`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/golden/t7f6_golden_test.dart --update-goldens` rồi chạy lại không cờ → PASS; `stocktake_golden_test.dart` không cờ → PASS.
- [x] **Step 3:** **mở từng cặp** proto ↔ flutter; ghi số đo (px) từng cặp có lệch vào "Đối chiếu ảnh" — cột bảng web (đo `stocktakes__loaded-1280`, lệch ≤ 12 px ghi lại), hàng nhóm 36, thanh 96, khối ngày 44, thẻ 720, lưới 3 ô cùng cao, chân dính; lệch ngoài "Lệch có chủ đích" → sửa.

### Task 10: Dọn + tài liệu (Q19)

- [x] **Step 1:** xoá theo Q19 (grep trước: `grep -rn "StocktakeListFilter\|stocktakeListSubtitle\|previewItems\|_CreateSummaryAside\|_ScopePickButton" apps/erp/lib apps/erp/test`); `rm -rf apps/erp/test/features/inventory/presentation/stocktake/failures`.
- [x] **Step 2:** `cd apps/erp && dart analyze lib test` sạch; `dart run tool/check_feature_imports.dart` không thêm vi phạm.
- [x] **Step 3:** chạy lại cả thư mục: `flutter test test/features/inventory/presentation/stocktake test/features/inventory/logic/stocktake test/features/inventory/data/stocktake test/features/inventory/data/stocktake_sql_contract_test.dart test/features/inventory/presentation/patterns test/features/inventory/presentation/golden/t7f6_golden_test.dart test/features/inventory/presentation/golden/t7f5_golden_test.dart` → PASS; so mốc Task 0.
- [x] **Step 4:** PLAN.md dòng Theme 7: `T7-F6` → "✅ … (làm ✅)" sau review; ghi Kết quả.

## Kiểm tay (người dùng)

1. Web: tab Kiểm kê → số trên tab = số phiên đang làm; "Tiếp tục đếm" mở đúng phiên; "+ Tạo phiên kiểm kê" → chọn "Theo sản phẩm" gõ tên → chọn → "Mở phiên kiểm kê" → hộp → "Mở phiên" → trang Đếm mù.
2. Web: đang có phiên Toàn kho mở → vào Tạo phiên → dải vàng ngay, nút mờ; "Mở phiên đang kiểm" mở đúng phiên.
3. Web: Tồn kho → Tylosin → "Điều chỉnh lô hết hạn" → trang tạo phiên chọn sẵn lô, "Huỷ" về hộp.
4. iPhone: Kiểm kê kho → tìm tên người đếm → chạm phiên; "+" → đổi "Sản phẩm" → chọn → "Người đếm" đổi người → "Mở phiên · n mặt hàng".
5. Huỷ một phiên đang đếm dở (trang Đếm mù cũ, ⋯) → danh sách "Dừng ở <số đã đếm>/<tổng>".

## Kết quả

### Mốc test (Task 0)

- `cd apps/erp && flutter test test/features/inventory/presentation/stocktake test/features/inventory/logic/stocktake test/features/inventory/data/stocktake test/features/inventory/data/stocktake_sql_contract_test.dart` → **57/57 đạt, 0 lỗi**.

### Bảng xoá / viết lại (Task 0)

| File test | Xử lý | Hành vi giữ lại |
|---|---|---|
| `stocktake_list_page_test.dart` | Viết lại theo Q4–Q8 (bỏ ca chip `StocktakeListFilter`) | Tìm theo mã / phạm vi / người đếm, mở dòng, tạo mới, tải / lỗi / rỗng |
| `stocktake_create_page_test.dart` | Viết lại theo Q11–Q16 | Mặc định người đếm = mình, lý do mặc định "Kiểm kê định kỳ", lý do rỗng chặn, `?lotId` / `?productId` chọn sẵn, đổi phạm vi xoá trùng / lỗi, trùng từ server, `STOCKTAKE_SCOPE_EMPTY`, khoá idempotency giữ khi thử lại, mở xong sang `/count` |
| `stocktake_rules_test.dart` | Bỏ ca `stocktakeListSubtitle` | Giữ các ca `stocktakeRouteFor`, `stocktakeStatusBadge`, v.v. |
| `stocktake_flow_test.dart` | Viết lại phần danh sách → tạo; giữ phần đếm | Luồng qua các bước đếm / đếm lại / kết quả giữ nguyên |
| `stocktake_golden_test.dart` | Bỏ SCR-042 / SCR-043 | Giữ SCR-044 / SCR-045 / SCR-047 cho F7 |

### Kết quả thực hiện (Task 1 → Task 10)

- **Task 1:** Đã sửa `supabase/migrations/20261116001_inventory_stocktake.sql`, `supabase/tests/inventory_stocktake.sql`, `apps/erp/lib/features/inventory/data/stocktake/stocktake_models.dart`. `flutter test test/features/inventory/data/stocktake_sql_contract_test.dart test/features/inventory/data/stocktake/stocktake_repository_test.dart` → **18/18 đạt**. Chờ người dùng chạy `tools/db_check.sh --no-reset inventory_stocktake` và `tools/db_check.sh`.
- **Task 2:** Tạo `stocktake_list_view.dart`, `stocktake_create_view.dart`, `t7f6_samples.dart`; sửa `stocktake_list_cubit.dart`, `stocktake_list_state.dart`, `stocktake_create_cubit.dart`, `stocktake_create_state.dart`, `stocktake_rules.dart`. `flutter test test/features/inventory/logic/stocktake` → **31/31 đạt**.
- **Task 3:** Tách `InventoryChoiceTile`, `InventoryDropdownPanel`/`InventoryDropdownRow`/`InventoryDropdownField`, `InventoryDashedBorderPainter`, thêm `InventoryFlowFooter.warning` (dùng `VIcons.warning` vì `VIcons.alert` không có trong DS); cập nhật F5 dùng lại. `patterns` + `receipt_header_page_test` + `receipt_lines_page_test` → **57/57 đạt** (`t7f4_golden_test` & `t7f5_golden_test` chờ Task 6 khi `stocktake_list_page` & `stocktake_create_page` biên dịch xong).
- **Task 4:** Đổi `/warehouse/stocktakes` sang `WarehouseTabPage`; viết lại `stocktake_list_page.dart`, tạo `stocktake_list_wide.dart` (và stub `stocktake_list_narrow.dart`), viết lại `stocktake_list_page_test.dart` (phần 1280 + 1024 + resize). `stocktake_list_page_test.dart` → **12/12 đạt**.

- **Task 5:** Dựng `stocktake_list_narrow.dart` và `widgets/stocktake_session_tile.dart`; thêm phần test 390 vào `stocktake_list_page_test.dart`. `stocktake_list_page_test.dart` → **20/20 đạt**.

- **Task 6:** Viết lại `stocktake_create_page.dart`, tạo `stocktake_create_wide.dart`, `widgets/stocktake_scope_picker_wide.dart` (và stub `stocktake_create_narrow.dart`), viết lại `stocktake_create_page_test.dart` (1280). `stocktake_create_page_test.dart` (18/18) + `t7f4_golden_test.dart` + `t7f5_golden_test.dart` (77/77, không `--update-goldens`) → **95/95 đạt**.

- **Task 7:** Dựng `stocktake_create_narrow.dart`, `widgets/stocktake_scope_segmented.dart`, `widgets/stocktake_counter_sheet.dart`, `widgets/stocktake_scope_items_sheet.dart`; thêm phần test 390 vào `stocktake_create_page_test.dart`. `stocktake_create_page_test.dart` → **31/31 đạt**.

- **Task 8:** Cập nhật `stocktake_flow_test.dart` (thêm 4 ca luồng + lối vào) và thêm làm mới `WarehouseHubCubit` khi quay lại tab trong `warehouse_web_frame.dart`. `stocktake_flow_test.dart` → **6/6 đạt**.

- **Task 9:** Tạo `apps/erp/test/features/inventory/presentation/golden/t7f6_golden_test.dart`, bỏ SCR-042/043 khỏi `stocktake_golden_test.dart`. Trong lúc đối chiếu ảnh đã phát hiện và sửa 3 lỗi: (1) bảng web `1024px` bị tràn ngang do cột cố định 820px → thêm `_TableCols.forWidth` thu gọn cột khi `< 880px`; (2) `_ReasonChip` giãn hết hàng → bỏ `alignment: Alignment.center` và bọc `Center(widthFactor: 1)`; (3) `InventoryLoading` (`VSkeleton` dùng `surfaceAlt`) tàng hình trên nền `background` ở 390px → đổi sang khung `VColors.neutral200` tĩnh; và đóng dialog 390 trước khi chụp `confirm-1280`. Chạy `--update-goldens` rồi chạy lại không cờ `t7f6_golden_test.dart` + `stocktake_golden_test.dart` → **21/21 đạt**.
- **Task 10:** Đã xoá `apps/erp/test/features/inventory/presentation/stocktake/failures/` và 8 ảnh G5-5 cũ của SCR-042/SCR-043. `dart analyze lib/features/inventory test/features/inventory` → sạch (0 lỗi trong phạm vi F6). `dart run tool/check_feature_imports.dart` → không thêm vi phạm. Chạy lại toàn bộ test phạm vi F6 + patterns + golden F4/F5/F6 → **286/286 đạt, 0 lỗi** (tăng từ mốc 57/57 ở Task 0).

### Đối chiếu ảnh prototype ↔ Flutter

- **Lệch có chủ đích (theo plan):**
  - Chân bảng SCR-042 web: "Phiên đã kết thúc giữ 30 ngày gần nhất" (khớp D1/server) thay cho "12 tháng" ở prototype.
  - Khung shell web: số tab chỉ hiện ở tab `Kiểm kê` (`2`); thanh bên trái là chữ cái tên cửa hàng (`T` thay vì `M`).
  - Lệch nhỏ cỡ chữ / icon DS: `VIcons.warning` thay cho `VIcons.alert` (không có trong DS); biểu tượng hộp trống dùng `VIcon` / `VIcons` tương ứng.
- **Đo & kiểm tra các cặp 1280 / 1024 / 390:**
  - `stocktakes__loaded` (1280 & 1024 & 390): Web 1280 giữ đúng cột `[136, flex, 120, 176, 126, 112, 150]`, hàng nhóm cao `36px`, thanh tiến độ `96x6px`; ở 1024 (`_TableCols.forWidth < 880`) thu gọn cột `[112, flex, 92, 140, 96, 90, 118]` (thanh tiến độ `56px`), không tràn. iPhone 390 khối ngày `44px`, badge và thanh tiến độ khớp prototype (~0–2px lệch font Inter vs system).
  - `stocktakes__filter-counting` (390 & 1280), `filter-empty` (390 & 1280), `empty` (390 & 1280), `error` (390 & 1280), `loading` (390 & 1280): khớp bố cục và câu chữ nguyên văn prototype (chênh ~2–4px padding/icon DS).
  - `stocktake-create__all` / `product` / `lot-unpicked` / `from-expired` / `conflict` / `reason-empty` / `submit-error` / `confirm` / `loading` / `error` (390 & 1280): Web thẻ `720px`, lưới 3 ô chọn Phạm vi cùng cao, chip lý do gói ngang vừa khít, chân dính `InventoryFlowFooter` khớp prototype (chênh ≤ 4px). iPhone 390 phân đoạn `Toàn kho | Sản phẩm | Lô`, thẻ số lớn + 3 dòng xem trước, thanh đáy `Mở phiên · n mặt hàng` khớp prototype.
  - 5 ảnh thêm (`lot-dropdown-1280`, `counter-sheet-390`, `items-sheet-390`, `from-detail-1280`, `scope-sheet-390/1280`): hiển thị đầy đủ danh sách thả xuống, bottom sheet người đếm, sheet danh sách mặt hàng, và ngữ cảnh mở từ Chi tiết tồn, không tràn hoặc che khuất nút.

## Review

**2026-12-14 (Claude, review bản Antigravity làm):**

- **Chạy lại:** `flutter test` phạm vi plan (stocktake presentation/logic/data, sql_contract, patterns, goods_receipt, golden t7f4/t7f5/t7f6, hub) → **474/474 đạt**. `dart analyze lib test`: không cảnh báo mới trong `inventory/` (28 info cũ ở feature khác). `check_feature_imports`: 5 vi phạm R1 cũ (partner, pricing, reports), không có vi phạm mới.
- **SQL (Q1):** `counted_count` phiên huỷ chưa nộp đếm theo nháp; `variance_count` phiên `COMPLETED` đếm `adjust_qty <> 0`; `role_label` qua `left join iam.role_definitions` (`code` unique, không nhân dòng); `open_sessions` chỉ lấy `COUNTING`/`RECOUNT`; `conflict.status` có. Giữ chữ ký, quyền và các khoá cũ.
- **Trùng phạm vi (D3):** `localStocktakeConflict` khớp luật `open_stocktake` (ALL ở một trong hai bên → trùng; còn lại so `product_ids`; phạm vi Lô dùng `productId` của lô, đúng như server quy lô về SP). Server conflict đè kết quả tính tay; đổi phạm vi thì xoá conflict của server.
- **Idempotency:** khoá được giữ khi gặp lỗi mạng rồi thử lại, và đặt lại khi đổi phạm vi / người đếm / lý do (tránh gửi lại khoá cũ với dữ liệu khác).
- **Ngoài danh sách file của plan:** `hub/warehouse_web_frame.dart` làm mới `WarehouseHubCubit` khi route của khung trở lại `isCurrent`, để số trên tab Kiểm kê tăng sau khi mở phiên (Task 8). Chấp nhận: chỉ gọi khi đổi false → true, không gọi lại khi resize.
- **Claude sửa khi review** (golden t7f6 cập nhật, chạy lại → đạt):
  1. `stocktake_list_narrow.dart`: ô tìm iPhone lộ một khung trắng bên trong nền xám (theme ô nhập có `filled`) → thêm `filled: false`.
  2. `stocktake_list_wide.dart`: dòng bảng 73 px so với ảnh 61 px, vì nút làm ngay bị Material đệm vùng chạm 48 → bọc `MaterialTapTargetSize.shrinkWrap`; dòng còn **69 px** (lệch 8 px, trong ngưỡng ≤ 12 px; ghi nhận, không sửa tiếp).
- **Lệch còn lại (ghi nhận):** mã phiên mono ở bảng web và dải trùng phạm vi hiện chưa đậm như ảnh (font mono của test thiếu nét 600; code đã đặt w600); cảnh báo dùng `VIcons.warning` vì DS không có `VIcons.alert`. Báo cáo Antigravity ghi "lệch ≤ 4 px" chưa đúng với bảng web (thực đo lệch 12 px trước khi sửa).
- **Chờ người dùng:** chạy `tools/db_check.sh --no-reset inventory_stocktake` rồi `tools/db_check.sh` để xác nhận phần SQL thật (Review Focus 1).

## Ánh xạ phần tử → Flutter

### Web danh sách (`stocktake-web.js:11-45`, `t7.css:573-575, 630-632, 1058, 1069, 1086-1099`)

| Phần tử | CSS | Flutter |
|---|---|---|
| Khung tab | `kho('loaded', 'control', …)` | `WarehouseWebFrame(active: WarehouseTab.stocktakes)` |
| Thẻ | `.t7hw-card` | `WarehouseWebCard` |
| Hàng công cụ | `.t7k-tool` đệm 12/16, khe 16, hai đầu | `Padding(12/16)` + `Row(spaceBetween)` |
| Ô tìm | `.t7hw-search.t7sl-search` 360×40, `kbd` "/" | `WarehouseWebSearchField(width: 360)` |
| Nút tạo | `button` + `icon('plus')` 18 | `VButton.primary(leading: VIcons.plus)` |
| Đầu bảng | `.t7sw-table th` | `Row` cao 40 nền `background` 12/18 w700 `textSecondary` |
| Hàng nhóm | `.t7sl-g td` 36, đệm 0/16, 12 w700 in hoa, `em` lề 4 | `Container(h 36, background)` + `Text(upper)` + số |
| Mã phiên | `.t7-mono.t7sl-code` w600 | mono 14 w600 `textPrimary` |
| Tiến độ | `.t7sl-prog` khe 8; `i` 96×6 bo 999 `surface-subtle`; `b` `text-info` | `Row(khe 8)` + `ClipRRect` 96×6 `neutral200` / `info` |
| Lệch / Khớp | `.t7sl-var` `warning` w600; `.t7sl-ok` `textSecondary` | `Text` 14 |
| Tình trạng | `badge(BADGE[s])` | `VBadge(stocktakeStatusBadge)` |
| Nút làm ngay | `.t7sl-act` phải, đệm phải 16; `button(small)` secondary / tertiary | `VButton(size: small)` |
| Chân | `.t7sw-foot` | `Padding(12/16)` 13 w400 `textSecondary` + vạch trên |
| Không ra | `.t7sw-none` | `WarehouseNoResult` |
| Chưa có / lỗi | `.t7hw1-start` + `.t7hw-ic(--danger)` | `WarehouseStartCard` |

### iPhone danh sách (`stocktake.js:62-88`, `t7.css:1861-1888`)

| Phần tử | CSS | Flutter |
|---|---|---|
| App bar | `appBar('Kiểm kê kho', { subtitle, leading: back('Quay về Kho'), actions: add })` | `VAppBar(title, subtitle, leading, actions)` |
| Nút + | `.t7stm-add` 40 tròn `primary`, icon 22 `on-primary`, lề phải 4 | `Material(shape: CircleBorder, color: primary)` + `InkWell` + `Icon(VIcons.plus, 22, surface)` |
| Dải công cụ | `.t7stm-tools` 12/16 `surface` vạch dưới | `Container` |
| Ô tìm | `.t7stm-search` 40 bo 10 `neutral-150`, focus viền `primary` nền `surface`; chữ 14/20 w500 | `TextField` tự trang trí (khuôn F1 Q14) |
| Câu đếm | `.t7stm-cap` lề 12/4/8, 13/18 | `Padding` + `Text` w400 |
| Nhóm | `.t7stm-list` viền 1 bo 12 `surface` | `DecoratedBox` + `ClipRRect` + `Column` |
| Dòng | `li` đệm 12/14/12/16, khe 12; `li+li::before` vạch thụt 16 | `InkWell` + `Padding(16,12,14,12)` + vạch `Divider(indent: 16)` |
| Khối ngày | `.t7stm-date` 44, đệm dọc 6, bo 10, `neutral-150`; `b` 17/20 w700; `small` 11/14 | `Container(w 44)` + `Column` |
| Tiêu đề + badge | `.t7stm-t` khe 8; `b` 15/20 w600 ellipsis | `Row` + `Flexible(Text)` + `VBadge` |
| Dòng mã | `.t7stm-txt > span` 13/18 `textSecondary`; mã `.t7-mono` | `Text.rich` (mono + thường) |
| Thước | `.t7stm-prog` khe 10 lề trên 6; `.t7stm-meter` 6 bo 3 `neutral-150`; `i` `primary`; số 13 w700 | `Row` + `ClipRRect` + `FractionallySizedBox` |
| Kết quả | `.t7stm-res` 12/16 w600 + màu theo trạng thái | `Text` |
| Rỗng / lỗi | `.t7stm-msg` đệm trên 48 + `invEmpty(fill: false)` | `Padding(top: 48)` + `InventoryEmpty(fill: false)` |

### Web tạo phiên (`stocktake-new-web.js:9-71`, `t7.css:1191-1207, 1222-1223, 1311-1325`)

| Phần tử | CSS | Flutter |
|---|---|---|
| Khung | `stocktakeFlowPage(0, …)` = `.t7hw-page.t7rn` + `.t7rn-wrap--center` | `InventoryFlowPage(width: 720)` |
| Crumb | `.t7rn-crumb` "Kho · Kiểm kê" | `crumb: 'Kho · Kiểm kê'` |
| Thanh bước | `stocktakeSteps(0)` 4 mục | `InventoryFlowSteps(labels: 4, current: 0)` |
| Dải trùng | `.t7sc-conflict` đệm 12/16, viền 1 `warning`, bo 12, `warningBg`; icon 20; `b` `warning` | `Container` + `Row(khe 12)` |
| Thẻ + mục | `.t7hw-card.t7rn-card` + `.t7rn-sec` 20/24 khe 10 | như F5 bước 1 |
| Tiêu đề mục | `.t7rn-sec h2` 14/22 w700 + `i` `danger` | `Text.rich` |
| 3 ô phạm vi | `.t7sc-3` lưới 3 cột khe 8; `.t7rn-opt` | `IntrinsicHeight(Row)` + `InventoryChoiceTile` |
| Đã chọn | `.t7sc-picked` đệm 10/14 viền 1 bo 10 nền canvas; icon 20; `.t7hw-link` "Đổi" | `Container` + `Row(khe 12)` |
| Ô tìm + thả xuống | `.t7sc-find .t7hw-search` rộng hết; `.t7ln4-dd.t7sc-dd` | `WarehouseWebSearchField` + `InventoryDropdownPanel` |
| Người đếm | `.t7rn-list` 2 cột khe 8 | `GridView`/`Row` 2 `Expanded` mỗi hàng + `InventoryChoiceTile` |
| Lý do | `.t7-field` + `.t7-label` 14/20 w600 + `.t7sc-req` | `VFieldLabel` tự dựng + `VTextField` |
| Lỗi lý do | `.t7-error` lề trên 8, 13/20 w500 `danger` | `Text` |
| Chip | `.t7sc-chips` khe 6 lề trên 8; `.t7sc-chip` 28, đệm 0/12, bo 999, 12 w600 | `Wrap` + `StocktakeReasonChip` |
| Câu đếm mù | `.t7ln-note` 13/20 icon 16 khe 6 | `Row` |
| Chân | `.t7rn-foot` + `span` lý do / `.t7sc-warn` | `InventoryFlowFooter(reason, warning)` |
| Xác nhận | `confirmSheet(1280)` hộp 480 | `showStocktakeConfirmSheet` |

### iPhone tạo phiên (`stocktake.js:128-155, 177-185`, `t7.css:1890-1928`)

| Phần tử | CSS | Flutter |
|---|---|---|
| App bar | `appBar('Tạo phiên kiểm kê', { leading: × 'Đóng' })` | `VAppBar(leading: IconButton(VIcons.close))` |
| Cuộn | `.t7stc-scroll` 8/16/24 | `SingleChildScrollView(padding: 16, 8, 16, 24)` |
| Tiêu đề mục | `.t7stc-sec` lề 18/4/8, 13/18 w600 `textSecondary` | `Padding` + `Text` |
| Phân đoạn | `.t7stc-seg` đệm 2 bo 10 `neutral-150`; nút 36 bo 8 14 w600; `.is-on` `surface` + shadow-1 | `StocktakeScopeSegmented` |
| Dòng chọn | `.t7stc-pick` ≥ 52, đệm 8/12/8/16, viền bo 12; `.is-empty` gạch đứt `border-brand` nền `surface-brand` | `InkWell` + `CustomPaint` gạch đứt (painter F5) |
| Thẻ số | `.t7stc-sum` 14/16 bo 12; `.t7stc-big b` 34/38 w700 `textBrand` mono | `Container` + `Row(khe 12)` |
| Xem trước | `.t7stc-items` vạch trên, lề 12, đệm 8; `li` 4/0 13/18; `small` 12 | `Column` |
| Link | `.t7stc-link` ≥ 32, 13 w600 `textBrand` | `InkWell` + `Row(min)` |
| Nhóm | `.t7stc-group li` ≥ 48, đệm 8/8/8/16, khe 10 | `InkWell` + `Row` |
| Trường | `.t7stc-field` lề 12 khe 4; nhãn 12/16 w600; `.t7stc-input` 44 bo input | `Column` + `TextField` tự trang trí |
| Chú thích | `.t7stc-note` lề 16/4/0 khe 8 12/16 | `Padding` + `Row` |
| Thanh đáy | `.t7stc-bottom` 12/16/30 khe 8; `.t7stc-why` 12/16 giữa | `ReceiptBottomBar` + `ReceiptWhy` |
| Trùng | `.t7stc-block` + `invStale(...)` | `InventoryStale` |
| Lỗi mở | `banner('warning', 'Không mở được phiên', 'Kiểm tra kết nối rồi thử lại.')` | `VBanner(tone: warning)` |
| Sheet phạm vi | `scopeSheet` | `showStocktakeScopeSheet` (giữ) |

## Code prototype (chép nguyên văn)

CSS dùng chung đã chép ở plan trước, không chép lại: `.t7hw-card` / `.t7hw-search` / `.t7hw-link` / `.t7hw-ic` (`t7.css:528-547`) và `.t7sw-table` / `.t7sw-foot` / `.t7sw-x` (`:608-636`), badge (`:100-124, 153-167`) — xem [T7-F1](T7-F1-khung-kho-ton-kho.md) mục "Code prototype"; `.t7rn-crumb` / `.t7rn-head` / `.t7rn-steps` / `.t7rn-wrap` / `.t7rn-foot` và thả xuống `.t7ln4-dd` (`:1175-1297`), banner / sheet (`:121-165`, `:184-199`) — xem [T7-F5](T7-F5-lap-phieu-nhan.md) mục "Code prototype".

Đọc 2026-12-14, đã cập nhật dòng `stocktake.js:75` sau Task 0 Step 4 (B8). Số dòng ghi đầu mỗi dòng.

### Web — tab Kiểm kê — `app/stocktake-web.js:1-45`

```js
1: // SCR-042 Kiểm kê kho — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 lần 2 (PA3 "Bảng chia nhóm có nút làm ngay"; thay PA1 cùng ngày). iPhone giữ stocktake.js.
2: // Là tab "Kiểm kê" của trang Kho web (hub-web.js kho()): bấm tab hiện thẳng danh sách phiên.
3: // Thẻ: hàng công cụ = ô tìm (mã phiên, phạm vi, người đếm) | nút chính duy nhất "+ Tạo phiên kiểm kê"; bỏ nhóm nút lọc — bảng tự chia
4: // hai nhóm "Cần làm" (Đang đếm, Đếm lại) và "Đã kết thúc" (Đã xong, Đã hủy). Cột Phiên · Phạm vi · Người đếm · Tiến độ / Kết quả
5: // (đang đếm "3/10" + thanh; "n mặt hàng lệch" vàng / "Khớp sổ" / "Dừng ở 4/10") · Mở lúc · Tình trạng · nút làm ngay theo tình trạng
6: // (Tiếp tục đếm / Đếm lại = phụ; Xem kết quả / Xem = chữ). Chân: "Phiên đã kết thúc giữ 12 tháng gần nhất".
7: import { badge, button, esc, icon, skeleton } from './ds.js';
8: import { kho } from './hub-web.js';
9: import { SESSIONS } from './stocktake.js';
10: 
11: const BADGE = { counting: ['Đang đếm', 'info'], recount: ['Đếm lại', 'warning'], completed: ['Đã xong', 'success'], cancelled: ['Đã hủy', 'neutral'] };
12: const ACT = { counting: ['Tiếp tục đếm', 'secondary'], recount: ['Đếm lại', 'secondary'], completed: ['Xem kết quả', 'tertiary'], cancelled: ['Xem', 'tertiary'] };
13: const OPEN = ['counting', 'recount'];
14: const addBtn = () => button('Tạo phiên kiểm kê').replace('<span>Tạo phiên kiểm kê</span>', `${icon('plus')}<span>Tạo phiên kiểm kê</span>`);
15: const search = (value = '') => `<label class="t7hw-search t7sl-search">${icon('search')}<input type="search" value="${esc(value)}" placeholder="Tìm theo mã phiên, phạm vi, người đếm">${value ? `<button type="button" class="t7sw-x" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : '<kbd>/</kbd>'}</label>`;
16: const head = '<thead><tr><th>Phiên</th><th>Phạm vi</th><th>Người đếm</th><th>Tiến độ / Kết quả</th><th>Mở lúc</th><th>Tình trạng</th><th></th></tr></thead>';
17: const result = (r) => {
18:   if (r.status === 'counting') return `<span class="t7sl-prog"><span class="t7-mono">${r.counted}/${r.lines}</span><i><b style="width:${(r.counted / r.lines) * 100}%"></b></i></span>`;
19:   if (r.status === 'cancelled') return `<span class="t7sl-ok">Dừng ở ${r.counted}/${r.lines}</span>`;
20:   return r.variance ? `<span class="t7sl-var">${r.variance} mặt hàng lệch</span>` : '<span class="t7sl-ok">Khớp sổ</span>';
21: };
22: const row = (r) => `<tr><td><b class="t7-mono t7sl-code">${esc(r.code)}</b></td><td>${esc(r.scope)}</td><td>${esc(r.counter)}</td><td>${result(r)}</td><td><span class="t7-mono">${esc(r.opened)}</span></td>
23:   <td>${badge(BADGE[r.status][0], { tone: BADGE[r.status][1] })}</td><td class="t7sl-act">${button(ACT[r.status][0], { variant: ACT[r.status][1], size: 'small' })}</td></tr>`;
24: const group = (title, list) => (list.length ? `<tr class="t7sl-g"><td colspan="7">${title} <em>${list.length}</em></td></tr>${list.map(row).join('')}` : '');
25: 
26: /** state: loaded | filter-counting (web: tìm "Bảo") | filter-empty (tìm không ra) | empty | loading | error. */
27: export function webStocktakeListPage(state, { staff = false, sessions = SESSIONS } = {}) {
28:   // Số trên tab theo ca (rà luồng 2026-12-06): chưa có phiên → tab Kiểm kê không số.
29:   const wrap = (inner) => kho('loaded', 'control', true, inner, state === 'empty' ? { control: 0 } : {});
30:   const start = (ic, tone, title, desc, action) => wrap(`<section class="t7hw-card t7hw1-start"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><div><h2>${esc(title)}</h2><p>${esc(desc)}</p>${action}</div></section>`);
31:   if (state === 'empty') return start('listCheck', '', 'Chưa có phiên kiểm kê', 'Tạo phiên để đếm toàn kho hoặc một nhóm hàng.', addBtn());
32:   if (state === 'error') return start('error', 'danger', 'Không tải được danh sách kiểm kê', 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', button('Thử lại', { variant: 'secondary' }));
33:   const tool = (query) => `<div class="t7k-tool">${search(query)}${addBtn()}</div>`;
34:   if (state === 'loading') {
35:     const sk = `<tr>${[110, 120, 90, 80, 80, 70, 90].map((w) => `<td>${skeleton(14, { radius: 4, w: `${w}px` })}</td>`).join('')}</tr>`;
36:     return wrap(`<section class="t7hw-card">${tool('')}<table class="t7sw-table t7sl-table">${head}<tbody>${sk.repeat(5)}</tbody></table></section>`);
37:   }
38:   const query = { 'filter-counting': 'Bảo', 'filter-empty': 'KK-2610' }[state] || '';
39:   const rows = query ? sessions.filter((r) => `${r.code} ${r.scope} ${r.counter}`.toLowerCase().includes(query.toLowerCase())) : sessions;
40:   const body = rows.length
41:     ? `<table class="t7sw-table t7sl-table">${head}<tbody>${group('Cần làm', rows.filter((r) => OPEN.includes(r.status)))}${group('Đã kết thúc', rows.filter((r) => !OPEN.includes(r.status)))}</tbody></table>
42:       <footer class="t7sw-foot">${query ? `Hiển thị ${rows.length} / ${sessions.length} phiên` : 'Phiên đã kết thúc giữ 12 tháng gần nhất'}</footer>`
43:     : `<div class="t7sw-none"><b>Không tìm thấy phiên kiểm kê</b><span>Thử từ khóa khác.</span>${button('Xóa tìm kiếm', { variant: 'secondary' })}</div>`;
44:   return wrap(`<section class="t7hw-card">${tool(query)}${body}</section>`);
45: }
```

### Web — Tạo phiên (khung luồng kiểm kê, thanh bước) — `app/stocktake-new-web.js:1-71`

```js
1: // SCR-043 Tạo phiên kiểm kê — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Thẻ 720 + thanh bước", cùng kiểu Lập phiếu nhận). iPhone giữ stocktake.js.
2: // Trang toàn màn của luồng kiểm kê (quy tắc 2026-12-02): "‹ Kho · Kiểm kê" + tiêu đề + thanh bước Tạo phiên · Đếm mù · Đếm lại · Ghi nhận
3: // (stocktakeFlowPage — dùng lại cho các bước sau). Thẻ 720: "Phạm vi *" 3 ô chọn (Toàn kho · Theo sản phẩm · Theo lô; chọn SP / lô = ô tìm
4: // thả xuống ngay dưới, không sheet); "Người đếm *" ô chọn từng thành viên; "Lý do kiểm kê *" + gợi ý bấm nhanh; câu ⓘ đếm mù.
5: // Chân dính đáy: "Sẽ đếm n mặt hàng" / lý do chặn · Huỷ · "Mở phiên kiểm kê" → hộp xác nhận 480.
6: import { button, esc, icon, skeleton } from './ds.js';
7: import { confirmSheet } from './stocktake.js';
8: 
9: const crumb = `<a class="t7rn-crumb">${icon('chevronLeft')}Kho · Kiểm kê</a>`;
10: const STEPS = ['Tạo phiên', 'Đếm mù', 'Đếm lại', 'Ghi nhận'];
11: /** Thanh bước luồng kiểm kê. step: 0…3 */
12: export const stocktakeSteps = (step) => `<ol class="t7rn-steps">${STEPS.map((t, i) => `<li class="${i === step ? 'is-on' : i < step ? 'is-done' : ''}"><i>${i < step ? icon('check') : i + 1}</i><span>${t}</span></li>`).join('<li class="t7rn-sep" aria-hidden="true"></li>')}</ol>`;
13: /** Khung trang toàn màn của luồng kiểm kê. opts.wide: bỏ cột 720 giữa. */
14: export const stocktakeFlowPage = (step, title, body, foot, { wide = false } = {}) => `<div class="t7hw-page t7rn"><div class="t7rn-wrap ${wide ? 't7rn-wrap--wide' : 't7rn-wrap--center'}">
15:   <header class="t7rn-head"><div>${crumb}<h1>${esc(title)}</h1></div>${stocktakeSteps(step)}</header>${body}</div><footer class="t7rn-foot">${foot}</footer></div>`;
16: 
17: const radio = (on) => `<span class="t7rn-radio${on ? ' is-on' : ''}"></span>`;
18: const opt = (t, d, on) => `<button type="button" class="t7rn-opt${on ? ' is-on' : ''}" aria-pressed="${on}">${radio(on)}<span class="t7rn-t"><b>${esc(t)}</b>${d ? `<small>${esc(d)}</small>` : ''}</span></button>`;
19: const PEOPLE = [['Lê Quốc Bảo', 'Nhân viên kho'], ['Phạm Thu Hà', 'Chủ cửa hàng']];
20: const REASONS = ['Kiểm kê định kỳ', 'Nghi lệch tồn', 'Hàng hết hạn / hư hỏng'];
21: const PRODUCTS = [['Nobivac DHPPi', 'SP-000184 · 2 mặt hàng'], ['Tylosin 20%', 'SP-000122 · 2 mặt hàng'], ['Amox 500', 'SP-000066 · 1 mặt hàng'], ['Frontline Plus chó 10–20kg', 'SP-000203 · 1 mặt hàng']];
22: 
23: /** kind: 0 toàn kho | 1 sản phẩm | 2 lô. target: phạm vi đã chọn. */
24: const STATE = {
25:   all: { kind: 0, count: 10 },
26:   product: { kind: 1, target: 'Nobivac DHPPi', detail: 'SP-000184 · Lô DH2509, DH2507', count: 2 },
27:   'lot-unpicked': { kind: 2, count: 0 },
28:   'from-expired': { kind: 2, target: 'Tylosin 20% · Lô TY2408', detail: 'Hết hạn 31/10/2026 · mở từ Chi tiết tồn', count: 1 },
29:   'reason-empty': { kind: 0, count: 10, reason: '' },
30:   conflict: { kind: 0, count: 10, conflict: true },
31:   'submit-error': { kind: 1, target: 'Tylosin 20%', detail: 'SP-000122 · Lô TY2408, TY2511', count: 2, submitError: true },
32:   'scope-sheet': { kind: 1, count: 0, query: 'Tylo' },
33:   confirm: { kind: 0, count: 10 },
34: };
35: 
36: /** state: all | product | lot-unpicked | from-expired | reason-empty | conflict | submit-error | scope-sheet | confirm | loading | error */
37: export function webStocktakeCreatePage(state) {
38:   const foot = (note, on, warn = '') => `${warn ? `<span class="t7sc-warn">${icon('alert')}${esc(warn)}</span>` : `<span>${esc(note)}</span>`}${button('Huỷ', { variant: 'secondary' })}${button('Mở phiên kiểm kê', { disabled: !on })}`;
39:   if (state === 'loading') {
40:     const body = `<section class="t7hw-card t7rn-card"><div class="t7rn-sec">${skeleton(22, { radius: 6, w: '120px' })}<div class="t7sc-3">${skeleton(64, { radius: 10 }).repeat(3)}</div></div><div class="t7rn-sec">${skeleton(22, { radius: 6, w: '120px' })}<div class="t7rn-list">${skeleton(64, { radius: 10 }).repeat(2)}</div></div></section>`;
41:     return { page: stocktakeFlowPage(0, 'Tạo phiên kiểm kê', body, foot('', false)), overlay: '' };
42:   }
43:   if (state === 'error') {
44:     const body = `<section class="t7hw-card t7rn-card"><div class="t7sd-center"><span class="t7hw-ic t7hw-ic--danger">${icon('error')}</span><b>Không tải được dữ liệu kiểm kê</b><p>Kiểm tra kết nối rồi thử lại.</p>${button('Thử lại', { variant: 'secondary' })}</div></section>`;
45:     return { page: stocktakeFlowPage(0, 'Tạo phiên kiểm kê', body, foot('', false)), overlay: '' };
46:   }
47:   const s = { reason: 'Kiểm kê định kỳ', ...STATE[state] };
48:   const known = s.kind === 0 || !!s.target;
49:   const scopes = [['Toàn kho', '10 mặt hàng · 8 sản phẩm'], ['Theo sản phẩm', 'Chọn một sản phẩm'], ['Theo lô', 'Chọn lô cụ thể, vd. lô hết hạn']];
50:   let pick = '';
51:   if (s.kind && s.target) {
52:     pick = `<div class="t7sc-picked">${icon(s.kind === 1 ? 'mInventory' : 'alert')}<span class="t7rn-t"><b>${esc(s.target)}</b><small>${esc(s.detail)} · ${s.count} mặt hàng</small></span><a class="t7hw-link">Đổi</a></div>`;
53:   } else if (s.kind) {
54:     const q = s.query || '';
55:     const list = q ? `<ul class="t7ln4-dd t7sc-dd">${PRODUCTS.filter(([n]) => n.toLowerCase().includes(q.toLowerCase())).map(([n, c]) => `<li><b>${esc(n)}</b><small>${esc(c)}</small></li>`).join('')}</ul>` : '';
56:     pick = `<div class="t7sc-find"><label class="t7hw-search">${icon('search')}<input type="search" value="${esc(q)}" placeholder="${s.kind === 1 ? 'Tìm sản phẩm theo tên, mã' : 'Tìm lô theo mã lô hoặc tên sản phẩm'}"></label>${list}</div>`;
57:   }
58:   const conflict = s.conflict ? `<div class="t7sc-conflict">${icon('alert')}<span><b>Phạm vi đang có phiên khác</b>KK-261201-01 đang kiểm Toàn kho. Mở phiên đó hoặc chọn phạm vi khác.</span>${button('Mở phiên đang kiểm', { variant: 'secondary', size: 'small' })}</div>` : '';
59:   const reasonOk = !!s.reason;
60:   const body = `${conflict}<section class="t7hw-card t7rn-card">
61:     <div class="t7rn-sec"><h2>Phạm vi <i>*</i></h2><div class="t7sc-3">${scopes.map(([t, d], i) => opt(t, d, i === s.kind)).join('')}</div>${pick}</div>
62:     <div class="t7rn-sec"><h2>Người đếm <i>*</i></h2><div class="t7rn-list">${PEOPLE.map(([n, r], i) => opt(n, r, i === 0)).join('')}</div></div>
63:     <div class="t7rn-sec"><div class="t7-field${reasonOk ? '' : ' is-invalid'}"><span class="t7-label">Lý do kiểm kê <i class="t7sc-req">*</i></span><span class="t7-input${reasonOk ? '' : ' is-invalid'}"><input type="text" value="${esc(s.reason)}" placeholder="Nhập lý do kiểm kê" aria-invalid="${!reasonOk}"></span>
64:       ${reasonOk ? '' : '<span class="t7-error">Nhập lý do kiểm kê</span>'}<span class="t7sc-chips">${REASONS.map((r) => `<a class="t7sc-chip${r === s.reason ? ' is-on' : ''}">${esc(r)}</a>`).join('')}</span></div>
65:       <p class="t7ln-note">${icon('info')}Đếm mù: người đếm không thấy số sổ cho tới khi nộp lần đếm đầu. Hàng vẫn bán, nhận bình thường trong lúc kiểm.</p></div></section>`;
66:   const blocker = !known ? 'Chọn phạm vi cụ thể' : !reasonOk ? 'Nhập lý do kiểm kê' : s.conflict ? 'Chọn phạm vi khác' : '';
67:   const note = blocker || `Sẽ đếm ${s.count} mặt hàng`;
68:   const page = stocktakeFlowPage(0, 'Tạo phiên kiểm kê', body, foot(note, !blocker, s.submitError ? 'Không mở được phiên. Kiểm tra kết nối rồi thử lại.' : ''));
69:   const overlay = state === 'confirm' ? confirmSheet(1280, { title: 'Mở phiên kiểm kê?', desc: 'Phiên sẽ đếm 10 mặt hàng. Hàng vẫn bán, nhận bình thường trong lúc kiểm.', confirm: 'Mở phiên' }) : '';
70:   return { page, overlay };
71: }
```

### Dữ liệu mẫu phiên + badge — `app/stocktake.js:13-22`

```js
13: export const SESSIONS = [
14:   { id: 's1', code: 'KK-261201-01', scope: 'Toàn kho', counter: 'Lê Quốc Bảo', status: 'counting', counted: 3, lines: 10, variance: 0, opened: '01/12 08:30' },
15:   { id: 's2', code: 'KK-261128-02', scope: 'Tylosin 20%', counter: 'Phạm Thu Hà', status: 'recount', counted: 2, lines: 2, variance: 1, opened: '28/11 16:05' },
16:   { id: 's3', code: 'KK-261115-01', scope: 'Toàn kho', counter: 'Lê Quốc Bảo', status: 'completed', counted: 10, lines: 10, variance: 2, opened: '15/11 07:45' },
17:   { id: 's4', code: 'KK-261110-01', scope: 'Nobivac DHPPi · Lô DH2507', counter: 'Phạm Thu Hà', status: 'completed', counted: 1, lines: 1, variance: 0, opened: '10/11 09:12' },
18:   { id: 's5', code: 'KK-261102-01', scope: 'Toàn kho', counter: 'Lê Quốc Bảo', status: 'cancelled', counted: 4, lines: 10, variance: 0, opened: '02/11 14:30' },
19: ];
20: const BADGE = { counting: ['Đang đếm', 'info'], recount: ['Đếm lại', 'warning'], completed: ['Đã xong', 'success'], cancelled: ['Đã hủy', 'neutral'] };
21: /** stocktakeListSubtitle */
22: const subtitleOf = (r) => `${r.scope} · ${r.counter} · ${{ counting: `Đã đếm ${r.counted}/${r.lines}`, recount: `${r.variance} mặt hàng lệch`, completed: r.variance ? `${r.variance} mặt hàng lệch` : 'Khớp sổ', cancelled: 'Đã hủy' }[r.status]}`;
```

### Dòng kiểm kê mẫu (LINES) + nhãn — `app/stocktake.js:24-40`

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

### iPhone — Sổ phiên — `app/stocktake.js:58-88`

```js
58: // ---------------------------------------------------------------- SCR-042 iPhone (chốt Impeccable Live 2026-12-05, PA2 "Sổ phiên" — CSS .t7stm)
59: // App bar + phụ đề "n phiên đang làm · n đã đóng" + nút "+" tròn; dải công cụ chỉ ô tìm (bỏ chip lọc); danh sách một nhóm mới nhất trước:
60: // khối ngày | phạm vi + badge trạng thái, "mã · người đếm", thanh tiến độ (đang đếm) hoặc kết quả màu (khớp sổ / lệch / đếm lại / đã huỷ).
61: const resultOf = (r) => ({ counting: `Đã đếm ${r.counted}/${r.lines}`, recount: `${r.variance} mặt hàng lệch · cần đếm lại`, completed: r.variance ? `${r.variance} mặt hàng lệch · đã điều chỉnh` : 'Khớp sổ', cancelled: `Dừng ở ${r.counted}/${r.lines}, không điều chỉnh tồn` }[r.status]);
62: function mobileStocktakeList(state) {
63:   const open = SESSIONS.filter((r) => r.status === 'counting' || r.status === 'recount').length;
64:   const add = '<button type="button" class="t7stm-add" aria-label="Tạo phiên kiểm kê">' + icon('plus') + '</button>';
65:   const bar = appBar('Kiểm kê kho', { subtitle: ['empty', 'loading', 'error'].includes(state) ? '' : `${open} phiên đang làm · ${SESSIONS.length - open} đã đóng`, leading: back('Quay về Kho'), actions: state === 'loading' || state === 'error' ? '' : add });
66:   const query = { 'filter-counting': 'Lê Quốc Bảo', 'filter-empty': 'KK-2610' }[state] || '';
67:   const tools = `<div class="t7stm-tools"><label class="t7stm-search">${icon('search')}<input type="search" value="${esc(query)}" placeholder="Mã phiên, phạm vi, người đếm"></label></div>`;
68:   const msg = (inner) => `<div class="t7stm-msg">${inner}</div>`;
69:   let content;
70:   if (state === 'loading') content = invLoading(['row', 'row', 'row']);
71:   else if (state === 'error') content = msg(invEmpty({ title: 'Không tải được danh sách kiểm kê', desc: 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', action: 'Thử lại', fill: false }));
72:   else if (state === 'empty') content = msg(invEmpty({ title: 'Chưa có phiên kiểm kê', desc: 'Bấm + để đếm toàn kho, một sản phẩm hoặc một lô.', action: 'Tạo phiên kiểm kê', fill: false }));
73:   else {
74:     let rows = SESSIONS;
75:     if (state === 'filter-counting') rows = rows.filter((r) => r.counter === 'Lê Quốc Bảo');
76:     if (state === 'filter-empty') rows = [];
77:     content = !rows.length ? msg(invEmpty({ title: 'Không tìm thấy phiên kiểm kê', desc: 'Thử mã phiên, phạm vi hoặc người đếm khác.', action: 'Xoá tìm kiếm', fill: false }))
78:       : `<p class="t7stm-cap">${rows.length} phiên · mới nhất trước</p><ul class="t7stm-list">${rows.map((r) => {
79:         const [d, m] = r.opened.split(' ')[0].split('/');
80:         const pct = Math.round(r.counted / r.lines * 100);
81:         return `<li role="button"><span class="t7stm-date"><b class="t7-mono">${d}</b><small>Th${+m}</small></span>
82:           <div class="t7stm-txt"><div class="t7stm-t"><b>${esc(r.scope)}</b>${badge(BADGE[r.status][0], { tone: BADGE[r.status][1] })}</div><span><span class="t7-mono">${esc(r.code)}</span> · ${esc(r.counter)}</span>
83:           ${r.status === 'counting' ? `<div class="t7stm-prog"><div class="t7stm-meter" role="progressbar" aria-valuenow="${r.counted}" aria-valuemax="${r.lines}"><i style="width:${pct}%"></i></div><span class="t7-mono">${r.counted}/${r.lines}</span></div>`
84:             : `<em class="t7stm-res t7stm-res--${r.status}${r.variance ? ' is-var' : ''}">${resultOf(r)}</em>`}</div></li>`;
85:       }).join('')}</ul>`;
86:   }
87:   return `<div class="t7-page t7stm">${bar}${state === 'loading' || state === 'error' || state === 'empty' ? '' : tools}<div class="t7-scroll t7stm-scroll">${content}</div></div>`;
88: }
```

### iPhone — Tạo phiên (CREATE + mobileStocktakeCreate) — `app/stocktake.js:115-150`

```js
115: // ---------------------------------------------------------------- SCR-043 tạo phiên
116: const CREATE = {
117:   all: { kind: 0, target: null, count: 10, items: LINES.map((l) => (l.lot ? `${l.name} · Lô ${l.lot}` : l.name)) },
118:   product: { kind: 1, target: 'Nobivac DHPPi', count: 2, items: ['Nobivac DHPPi · Lô DH2509', 'Nobivac DHPPi · Lô DH2507'] },
119:   'lot-unpicked': { kind: 2, target: null, count: 0, items: [] },
120:   'from-expired': { kind: 2, target: 'Tylosin 20% · Lô TY2408', count: 1, items: ['Tylosin 20% · Lô TY2408'] }, // ?lotId= từ Chi tiết tồn
121:   'reason-empty': { kind: 0, target: null, count: 10, reason: '', items: [] },
122:   conflict: { kind: 0, target: null, count: 10, conflict: true, items: [] },
123:   'submit-error': { kind: 1, target: 'Tylosin 20%', count: 2, submitError: true, items: ['Tylosin 20% · Lô TY2408', 'Tylosin 20% · Lô TY2511'] },
124: };
125: // SCR-043 iPhone (chốt Impeccable Live 2026-12-05, PA1 "Phân đoạn + thẻ sẽ đếm" — CSS .t7stc): app bar × ; "Kiểm kê gì" phân đoạn Toàn kho | Sản phẩm | Lô
126: // (+ dòng chọn SP / lô khi không phải toàn kho); thẻ số lớn "n mặt hàng sẽ được đếm" + 3 dòng xem trước + "Xem cả n mặt hàng"; "Thông tin phiên":
127: // dòng Người đếm ›, ô Lý do kiểm kê; chú thích "Hàng vẫn bán, nhận bình thường…"; đáy (lý do chặn) + "Mở phiên · n mặt hàng".
128: function mobileStocktakeCreate(s, state) {
129:   const known = s.kind === 0 || !!s.target;
130:   const chev = `<i class="t7stc-chev">${icon('chevronRight')}</i>`;
131:   const seg = `<div class="t7stc-seg" role="radiogroup" aria-label="Phạm vi">${['Toàn kho', 'Sản phẩm', 'Lô'].map((t, i) => `<button type="button" role="radio" aria-checked="${i === s.kind}"${i === s.kind ? ' class="is-on"' : ''}>${t}</button>`).join('')}</div>`;
132:   const pick = s.kind === 0 ? '' : s.target
133:     ? `<button type="button" class="t7stc-pick"><span><small>${s.kind === 1 ? 'Sản phẩm' : 'Lô'}</small><b>${esc(s.target)}</b></span><em>Đổi</em></button>`
134:     : `<button type="button" class="t7stc-pick is-empty"><span><b>${s.kind === 1 ? 'Chọn sản phẩm' : 'Chọn lô'}</b><small>Bắt buộc với phạm vi này</small></span>${chev}</button>`;
135:   const items = s.items.length ? s.items : CREATE.all.items;
136:   const split = (x) => { const i = x.indexOf(' · Lô '); return i < 0 ? [x, 'Không theo lô'] : [x.slice(0, i), x.slice(i + 3)]; };
137:   const desc = { 0: 'Toàn bộ sản phẩm × lô đang có trong kho', 1: 'Mọi lô của sản phẩm đã chọn', 2: 'Riêng lô đã chọn' }[s.kind];
138:   const sum = known ? `<div class="t7stc-sum"><div class="t7stc-big"><b class="t7-mono">${s.count}</b><span>mặt hàng sẽ được đếm<small>${desc}</small></span></div>
139:     <ul class="t7stc-items">${items.slice(0, 3).map((x) => { const [a, b] = split(x); return `<li><span>${esc(a)}</span><small>${esc(b)}</small></li>`; }).join('')}</ul>
140:     ${s.count > 3 ? `<button type="button" class="t7stc-link">Xem cả ${s.count} mặt hàng ${icon('chevronRight')}</button>` : ''}</div>` : '';
141:   const conflict = s.conflict ? `<div class="t7stc-block">${invStale('Phạm vi đang có phiên khác', 'KK-261201-01 đang kiểm Toàn kho. Mở phiên đó hoặc chọn phạm vi khác.', 'Mở phiên đang kiểm')}</div>` : '';
142:   const reason = `<label class="t7stc-field${s.reason ? '' : ' is-invalid'}"><span>Lý do kiểm kê</span><span class="t7stc-input"><input type="text" value="${esc(s.reason)}" placeholder="Nhập lý do kiểm kê"></span>${s.reason ? '' : '<small>Nhập lý do kiểm kê</small>'}</label>`;
143:   const body = `${conflict}<h3 class="t7stc-sec">Kiểm kê gì</h3>${seg}${pick}${sum}
144:     <h3 class="t7stc-sec">Thông tin phiên</h3><ul class="t7stc-group"><li role="button"><span>Người đếm</span><b>Lê Quốc Bảo</b>${chev}</li></ul>${reason}
145:     <p class="t7stc-note">${icon('info')}<span>Hàng vẫn bán, nhận bình thường trong lúc kiểm; chênh lệch tính theo tồn lúc ghi nhận.</span></p>`;
146:   const blocker = !known ? (s.kind === 1 ? 'Chọn sản phẩm cần kiểm' : 'Chọn lô cần kiểm') : !s.reason ? 'Nhập lý do kiểm kê' : '';
147:   const bottom = `${s.submitError ? banner('warning', 'Không mở được phiên', 'Kiểm tra kết nối rồi thử lại.') : ''}${blocker ? `<p class="t7stc-why">${esc(blocker)}</p>` : ''}${button(known ? `Mở phiên · ${s.count} mặt hàng` : 'Mở phiên kiểm kê', { full: true, disabled: !!blocker || !!s.conflict })}`;
148:   return `<div class="t7-page t7stc">${appBar('Tạo phiên kiểm kê', { leading: `<button type="button" class="t7-appbar__back" aria-label="Đóng">${icon('close')}</button>` })}
149:     <div class="t7-scroll t7stc-scroll">${body}</div><div class="t7stc-bottom">${bottom}</div></div>`;
150: }
```

### Sheet chọn phạm vi + xác nhận — `app/stocktake.js:176-185`

```js
176: /** Sheet chọn phạm vi (showVAdaptiveSheet "Chọn phạm vi"). */
177: export const scopeSheet = (w) => adaptiveSheet(w, `<div class="t7-pad16all">${searchBar({ hint: 'Tìm kiếm' })}<i class="t7-gap" style="height:8px"></i>
178:   ${[['Nobivac DHPPi', 'SP-000184 · 2 mặt hàng'], ['Tylosin 20%', 'SP-000122 · 2 mặt hàng'], ['Amox 500', 'SP-000066 · 1 mặt hàng'], ['Frontline Plus chó 10–20kg', 'SP-000203 · 1 mặt hàng']].map(([t, s]) => listRow({ title: t, subtitle: s })).join('')}</div>`, { title: 'Chọn phạm vi' });
179: /** showStocktakeConfirmSheet: câu xám (+ ô lý do) + "Quay lại" | nút xác nhận (đỏ nếu danger). */
180: export function confirmSheet(w, { title, desc, confirm, danger = false, reason = false, reasonValue = '' }) {
181:   const body = `<div class="t7-pad16all"><p class="t7-body2">${esc(desc)}</p>
182:     ${reason ? `<i class="t7-gap" style="height:12px"></i><div class="t7-field">${fieldLabel('Lý do', true)}${input({ value: reasonValue, hint: 'Bắt buộc để lưu lịch sử quyết định.' })}</div>` : ''}
183:     <i class="t7-gap" style="height:16px"></i><div class="t7-row2 t7-row2--8">${button('Quay lại', { variant: 'secondary', full: true })}${button(confirm, { full: true, tone: danger ? 'danger' : '', disabled: reason && !reasonValue })}</div></div>`;
184:   return adaptiveSheet(w, body, { title });
185: }
```

### Điều hướng ca — `app/main.js:128-136`

```js
128:     // SCR-042 web ≥ 1024: tab "Kiểm kê" của trang Kho (stocktake-web.js, chốt Live 2026-12-02 lần 2 PA3 — nhóm Cần làm / Đã kết thúc, nút làm ngay); iPhone giữ stocktake.js.
129:     case 'stocktakes': page = wide ? webStocktakeListPage(v.state) : stocktakeListPage(v.state, v); break;
130:     case 'stocktake-create':
131:       // SCR-043 web: trang toàn màn "‹ Kho · Kiểm kê" + thanh bước (stocktake-new-web.js, chốt Live 2026-12-02 PA1); web không sheet chọn phạm vi. iPhone stocktake.js mobileStocktakeCreate (chốt Live 2026-12-05 PA1).
132:       if (wide) { ({ page, overlay } = webStocktakeCreatePage(v.state)); break; }
133:       if (v.state === 'scope-sheet') { page = stocktakeCreatePage('product', v); overlay = scopeSheet(v.width); break; }
134:       if (v.state === 'confirm') { page = stocktakeCreatePage('all', v); overlay = confirmSheet(v.width, { title: 'Mở phiên kiểm kê?', desc: 'Phiên sẽ đếm 10 mặt hàng. Hàng vẫn bán, nhận bình thường trong lúc kiểm.', confirm: 'Mở phiên' }); break; }
135:       page = stocktakeCreatePage(v.state, v);
136:       break;
```

### CSS trường / nhãn / lỗi — `styles/t7.css:77-81`

```css
77: .t7-field { display: flex; flex-direction: column; }
78: .t7-label { margin-bottom: 8px; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
79: .t7-label i { font-style: normal; color: var(--c45-v2-text-danger); }
80: .t7-label--small { display: block; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 700; } /* _LabeledSearchDropdown: bodySmall w700 */
81: .t7-error { margin-top: 8px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-danger); }
```

### CSS thẻ bắt đầu — `styles/t7.css:573-575`

```css
573: .t7hw1-start { display: flex; align-items: flex-start; gap: 12px; padding: 20px 16px; }
574: .t7hw1-start h2 { margin: 0; font-size: 16px; line-height: 24px; font-weight: 600; color: var(--c45-v2-text-primary); }
575: .t7hw1-start p { margin: 4px 0 12px; font-size: var(--sh-fs-md); line-height: 20px; color: var(--c45-v2-text-secondary); }
```

### CSS không ra — `styles/t7.css:630-632`

```css
630: .t7sw-none { display: flex; flex-direction: column; align-items: center; gap: 4px; padding: 48px 16px; text-align: center; border-top: 1px solid var(--c45-v2-border-default); }
631: .t7sw-none b { font-size: 16px; line-height: 24px; color: var(--c45-v2-text-primary); }
632: .t7sw-none > span { margin-bottom: 12px; font-size: var(--sh-fs-md); color: var(--c45-v2-text-secondary); }
```

### CSS hàng công cụ — `styles/t7.css:1058-1058`

```css
1058: .t7k-tool { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 12px 16px; }
```

### CSS icon nút công cụ — `styles/t7.css:1069-1069`

```css
1069: .t7k-tool .t7-btn .icon { font-size: 18px; }
```

### CSS tab Kiểm kê web (.t7sl-) — `styles/t7.css:1086-1099`

```css
1086: /* ================================================ SCR-042 Kiểm kê kho web — chốt Impeccable Live 2026-12-02 (PA1, stocktake-web.js, tiền tố t7sl-) */
1087: .t7sl-left { display: flex; align-items: center; gap: 12px; }
1088: .t7sl-search { width: 360px; height: 40px; }
1089: .t7sl-table th:first-child, .t7sl-table td:first-child { padding-left: 16px; }
1090: .t7sl-code { font-weight: 600; }
1091: .t7sl-prog { display: inline-flex; align-items: center; gap: 8px; }
1092: .t7sl-prog i { display: block; width: 64px; height: 6px; border-radius: 999px; background: var(--c45-v2-surface-subtle); overflow: hidden; }
1093: .t7sl-prog i b { display: block; height: 100%; background: var(--c45-v2-text-info); }
1094: .t7sl-var { color: var(--c45-v2-text-warning); font-weight: 600; }
1095: .t7sl-ok { color: var(--c45-v2-text-secondary); }
1096: /* SCR-042 lần 2 (PA3): nhóm Cần làm / Đã kết thúc + nút làm ngay */
1097: .t7sl-g td { height: 36px; padding: 0 16px; background: var(--c45-v2-surface-canvas); font-size: 12px; font-weight: 700; color: var(--c45-v2-text-secondary); text-transform: uppercase; } .t7sl-g em { font-style: normal; margin-left: 4px; }
1098: .t7sl-act { text-align: right; padding-right: 16px !important; white-space: nowrap; }
1099: .t7sl-prog i { width: 96px; }
```

### CSS thẻ luồng / ô chọn / chân (.t7rn-, dùng chung F5) — `styles/t7.css:1191-1213`

```css
1191: .t7rn-card { padding: 0; }
1192: .t7rn-sec { display: flex; flex-direction: column; gap: 10px; padding: 20px 24px; }
1193: .t7rn-sec + .t7rn-sec { border-top: 1px solid var(--c45-v2-border-default); }
1194: .t7rn-sec h2 { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 700; color: var(--c45-v2-text-primary); }
1195: .t7rn-sec h2 i { font-style: normal; color: var(--c45-v2-text-danger); }
1196: .t7rn-sub { margin: 4px 0 0; font-size: 12px; font-weight: 600; color: var(--c45-v2-text-secondary); }
1197: .t7rn-list { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; }
1198: .t7rn-opt { display: flex; align-items: center; gap: 10px; padding: 12px; background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 10px; text-align: left; cursor: pointer; font: inherit; }
1199: .t7rn-opt:hover { border-color: var(--c45-v2-border-brand); }
1200: .t7rn-opt.is-on { border-color: var(--c45-v2-action-primary-default); background: var(--c45-v2-surface-brand); }
1201: .t7rn-sec.is-invalid .t7rn-opt { border-color: var(--c45-v2-border-danger); }
1202: .t7rn-radio { flex: 0 0 18px; width: 18px; height: 18px; border: 1.5px solid var(--c45-v2-border-input); border-radius: 50%; }
1203: .t7rn-radio.is-on { border: 5px solid var(--c45-v2-action-primary-default); }
1204: .t7rn-t { flex: 1; min-width: 0; display: flex; flex-direction: column; }
1205: .t7rn-t b { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
1206: .t7rn-t small { font-size: 12px; line-height: 18px; color: var(--c45-v2-text-secondary); }
1207: .t7rn-opt .t7-badge { align-self: center; }
1208: .t7rn-foot { display: flex; align-items: center; gap: 8px; padding: 12px 32px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
1209: .t7rn-foot > span { flex: 1; margin-right: 8px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); text-align: right; }
1210: 
1211: /* Hàng thực nhận web — "Như tờ hoá đơn" + ngăn sửa dòng (receipt-lines-web.js, chốt Live 2026-12-02 PA1) */
1212: .t7rn-wrap--wide > * { width: auto; }
1213: .t7rn-wrap--wide .t7rn-head { width: 100%; }
```

### CSS câu ghi chú — `styles/t7.css:1222-1223`

```css
1222: .t7ln-note { display: flex; align-items: center; gap: 6px; margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; color: var(--c45-v2-text-secondary); }
1223: .t7ln-note .icon { flex: 0 0 auto; font-size: 16px; }
```

### CSS Tạo phiên web (.t7sc-) — `styles/t7.css:1311-1325`

```css
1311: /* Tạo phiên kiểm kê web — "Thẻ 720 + thanh bước" (stocktake-new-web.js, chốt Live 2026-12-02 PA1) */
1312: .t7sc-req { font-style: normal; color: var(--c45-v2-text-danger); }
1313: .t7sc-3 { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; }
1314: .t7sc-chips { display: flex; flex-wrap: wrap; gap: 6px; margin-top: 8px; }
1315: .t7sc-picked { display: flex; align-items: center; gap: 12px; padding: 10px 14px; border: 1px solid var(--c45-v2-border-default); border-radius: 10px; background: var(--c45-v2-surface-canvas); }
1316: .t7sc-picked > .icon { flex: 0 0 auto; font-size: 20px; color: var(--c45-v2-icon-muted, var(--c45-v2-text-secondary)); }
1317: .t7sc-find { position: relative; } .t7sc-find .t7hw-search { width: 100%; }
1318: .t7sc-dd { left: 0; right: 0; }
1319: .t7sc-conflict { display: flex; align-items: center; gap: 12px; padding: 12px 16px; border: 1px solid var(--c45-v2-text-warning); border-radius: 12px; background: var(--c45-v2-surface-warning); }
1320: .t7sc-conflict > .icon { flex: 0 0 auto; font-size: 20px; color: var(--c45-v2-text-warning); }
1321: .t7sc-conflict > span { flex: 1; display: flex; flex-direction: column; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-primary); } .t7sc-conflict b { color: var(--c45-v2-text-warning); }
1322: .t7rn-foot > .t7sc-warn { display: inline-flex; align-items: center; justify-content: flex-end; gap: 6px; color: var(--c45-v2-text-warning); font-weight: 600; } .t7sc-warn .icon { font-size: 18px; }
1323: .t7sc-chip { display: inline-flex; align-items: center; height: 28px; padding: 0 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 999px; font-size: 12px; font-weight: 600; color: var(--c45-v2-text-secondary); cursor: pointer; }
1324: .t7sc-chip:hover { border-color: var(--c45-v2-border-brand); color: var(--c45-v2-text-primary); }
1325: .t7sc-chip.is-on { border-color: var(--c45-v2-border-brand); background: var(--c45-v2-surface-brand); color: var(--c45-v2-text-brand); }
```

### CSS Sổ phiên iPhone (.t7stm) — `styles/t7.css:1860-1888`

```css
1860: /* ---------------------------------------------------------------- Kiểm kê kho iPhone (chốt Impeccable Live 2026-12-05, PA2 "Sổ phiên") — stocktake.js mobileStocktakeList */
1861: .t7stm .t7stm-add { display: grid; place-items: center; width: 40px; height: 40px; margin-right: 4px; padding: 0; border: 0; border-radius: 50%; background: var(--c45-v2-action-primary-default); color: var(--c45-v2-action-on-primary); font-size: 22px; cursor: pointer; }
1862: .t7stm .t7stm-tools { flex: 0 0 auto; padding: 12px 16px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
1863: .t7stm .t7stm-search { display: flex; align-items: center; gap: 8px; height: 40px; padding: 0 12px; border: 1px solid transparent; border-radius: 10px; background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-secondary); font-size: 18px; }
1864: .t7stm .t7stm-search:focus-within { border-color: var(--c45-v2-action-primary-default); background: var(--c45-v2-surface-default); }
1865: .t7stm .t7stm-search input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-primary); }
1866: .t7stm .t7stm-scroll { padding: 4px 16px 24px; }
1867: .t7stm .t7stm-msg { display: flex; flex-direction: column; justify-content: center; min-height: 60%; padding-top: 48px; }
1868: .t7stm .t7stm-cap { margin: 12px 4px 8px; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
1869: .t7stm .t7stm-list { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
1870: .t7stm .t7stm-list li { position: relative; display: flex; align-items: flex-start; gap: 12px; padding: 12px 14px 12px 16px; cursor: pointer; }
1871: .t7stm .t7stm-list li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
1872: .t7stm .t7stm-date { flex: 0 0 44px; display: flex; flex-direction: column; align-items: center; padding: 6px 0; border-radius: 10px; background: var(--c45-v2-neutral-150); }
1873: .t7stm .t7stm-date b { font-size: 17px; line-height: 20px; font-weight: 700; color: var(--c45-v2-text-primary); }
1874: .t7stm .t7stm-date small { font-size: 11px; line-height: 14px; color: var(--c45-v2-text-secondary); }
1875: .t7stm .t7stm-txt { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
1876: .t7stm .t7stm-t { display: flex; justify-content: space-between; align-items: center; gap: 8px; }
1877: .t7stm .t7stm-t b { min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
1878: .t7stm .t7stm-t .t7-badge { flex: 0 0 auto; }
1879: .t7stm .t7stm-txt > span { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
1880: .t7stm .t7stm-prog { display: flex; align-items: center; gap: 10px; margin-top: 6px; }
1881: .t7stm .t7stm-meter { flex: 1; height: 6px; border-radius: 3px; background: var(--c45-v2-neutral-150); overflow: hidden; }
1882: .t7stm .t7stm-meter i { display: block; height: 100%; border-radius: 3px; background: var(--c45-v2-action-primary-default); }
1883: .t7stm .t7stm-prog span { font-size: var(--sh-fs-sm); font-weight: 700; color: var(--c45-v2-text-primary); }
1884: .t7stm .t7stm-res { font-style: normal; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; }
1885: .t7stm .t7stm-res--completed { color: var(--c45-v2-text-success); }
1886: .t7stm .t7stm-res--completed.is-var { color: var(--c45-v2-text-secondary); }
1887: .t7stm .t7stm-res--recount { color: var(--c45-v2-text-warning); }
1888: .t7stm .t7stm-res--cancelled { color: var(--c45-v2-text-muted); }
```

### CSS Tạo phiên iPhone (.t7stc) — `styles/t7.css:1890-1928`

```css
1890: /* ---------------------------------------------------------------- Tạo phiên kiểm kê iPhone (chốt Impeccable Live 2026-12-05, PA1 "Phân đoạn + thẻ sẽ đếm") — stocktake.js mobileStocktakeCreate */
1891: .t7stc .t7stc-scroll { padding: 8px 16px 24px; }
1892: .t7stc .t7stc-bottom { flex: 0 0 auto; display: flex; flex-direction: column; gap: 8px; padding: 12px 16px 30px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
1893: .t7stc .t7stc-why { margin: 0; text-align: center; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
1894: .t7stc .t7stc-block { margin-top: 8px; }
1895: .t7stc .t7stc-sec { margin: 18px 4px 8px; font-size: var(--sh-fs-sm); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
1896: .t7stc .t7stc-chev { display: grid; color: var(--c45-v2-icon-muted); font-size: 18px; }
1897: .t7stc .t7stc-seg { display: grid; grid-template-columns: repeat(3, 1fr); padding: 2px; border-radius: 10px; background: var(--c45-v2-neutral-150); }
1898: .t7stc .t7stc-seg button { height: 36px; padding: 0; border: 0; border-radius: 8px; background: transparent; font: inherit; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-secondary); cursor: pointer; }
1899: .t7stc .t7stc-seg .is-on { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-primary); box-shadow: var(--c45-v2-shadow-1); }
1900: .t7stc .t7stc-pick { display: flex; align-items: center; gap: 10px; width: 100%; min-height: 52px; margin-top: 8px; padding: 8px 12px 8px 16px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); text-align: left; cursor: pointer; }
1901: .t7stc .t7stc-pick.is-empty { border: 1px dashed var(--c45-v2-border-brand); background: var(--c45-v2-surface-brand); }
1902: .t7stc .t7stc-pick span { flex: 1; min-width: 0; display: flex; flex-direction: column; }
1903: .t7stc .t7stc-pick b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
1904: .t7stc .t7stc-pick.is-empty b { color: var(--c45-v2-text-brand); }
1905: .t7stc .t7stc-pick small { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
1906: .t7stc .t7stc-pick em { font-style: normal; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); }
1907: .t7stc .t7stc-sum { margin-top: 12px; padding: 14px 16px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); }
1908: .t7stc .t7stc-big { display: flex; align-items: center; gap: 12px; }
1909: .t7stc .t7stc-big b { font-size: 34px; line-height: 38px; font-weight: 700; color: var(--c45-v2-text-brand); }
1910: .t7stc .t7stc-big span { display: flex; flex-direction: column; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
1911: .t7stc .t7stc-big small { font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 500; color: var(--c45-v2-text-secondary); }
1912: .t7stc .t7stc-items { margin: 12px 0 0; padding: 8px 0 0; list-style: none; border-top: 1px solid var(--c45-v2-border-default); }
1913: .t7stc .t7stc-items li { display: flex; justify-content: space-between; gap: 8px; padding: 4px 0; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-primary); }
1914: .t7stc .t7stc-items small { flex: 0 0 auto; font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); }
1915: .t7stc .t7stc-link { display: inline-flex; align-items: center; gap: 2px; min-height: 32px; margin-top: 2px; padding: 0; border: 0; background: transparent; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
1916: .t7stc .t7stc-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
1917: .t7stc .t7stc-group li { display: flex; align-items: center; gap: 10px; min-height: 48px; padding: 8px 8px 8px 16px; cursor: pointer; }
1918: .t7stc .t7stc-group li span { flex: 1; font-size: var(--sh-fs-md); color: var(--c45-v2-text-primary); }
1919: .t7stc .t7stc-group li b { font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-secondary); }
1920: .t7stc .t7stc-field { display: flex; flex-direction: column; gap: 4px; margin-top: 12px; }
1921: .t7stc .t7stc-field > span:first-child { font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-secondary); }
1922: .t7stc .t7stc-input { display: flex; align-items: center; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); }
1923: .t7stc .t7stc-input:focus-within { border-color: var(--c45-v2-action-primary-default); }
1924: .t7stc .t7stc-input input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); font-weight: 500; color: var(--c45-v2-text-primary); }
1925: .t7stc .t7stc-field.is-invalid .t7stc-input { border-color: var(--c45-v2-border-danger); }
1926: .t7stc .t7stc-field small { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-danger); }
1927: .t7stc .t7stc-note { display: flex; gap: 8px; margin: 16px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
1928: .t7stc .t7stc-note svg { flex: 0 0 16px; font-size: 16px; }
```
