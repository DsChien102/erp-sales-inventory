# T7-F3 Chính sách tồn & cận hạn (SCR-062 / 063) + Ngưỡng một sản phẩm — Implementation Plan

> Phase: 10-8 (Theme 7 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-14, kể cả "Thay đổi so với T7-F2 Q1", Q3 lệch prototype và các mục "Mặc định Claude chọn" / "sửa kèm") | Làm ✅ | Review ✅ (2026-12-14, R2; chờ người dùng chạy `db_check.sh`)
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 7 (Kho & Giá vốn)" ("Rà luồng 2026-12-06": iPhone sheet sửa số ngày cận hạn riêng); [T7-F1](T7-F1-khung-kho-ton-kho.md) "Thiết kế chung cho T7-F1…F12" + Global Constraints; [T7-F2](T7-F2-chi-tiet-ton.md) "Thay đổi so với Thiết kế chung" (hộp giữ route `InventorySubroutePage`) — áp nguyên.
> **Phụ thuộc:** làm sau **T7-F1 và T7-F2** (dùng `warehouseUsesWebLayout`, `WarehouseTabPage`, `WarehouseWebFrame`, `WarehouseSegmented`, `WarehouseTab.policy`, ô tìm web của tab Tồn kho, dải `.t7sw-stale`, `InventorySubroutePage` / `InventorySubrouteScope`, `kInventoryDialogShadow`, mẫu `t7f1_samples.dart`). 2026-12-14 cả hai **chưa làm** (`presentation/patterns/` chưa có `inventory_subroute_page.dart`, `presentation/hub/` chưa có `warehouse_web_frame.dart`): bắt đầu F3 mà thiếu → **dừng**, báo người dùng.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** Web (≥ 1024) có tab **Chính sách tồn** trong khung Kho: thẻ có tab con Ngưỡng tồn | Cận hạn; Ngưỡng tồn là bảng **chỉ đọc**, bấm dòng mở **hộp 560 có thước** sửa một sản phẩm, lưu ngay; Cận hạn là dòng "Số ngày cận hạn mặc định" + **bảng mọi sản phẩm theo lô** (lọc + tìm), bấm mở hộp 560 có thước thời gian. iPhone có trang **Chính sách tồn & cận hạn** (phân đoạn iOS, thước ngưỡng từng dòng, nhóm iOS Cận hạn), **sheet sửa ngưỡng**, **sheet số ngày riêng** (thước lô, "Nâng cao" → "Dùng mặc định"), **sheet Thêm sản phẩm**, trang **Ngưỡng một sản phẩm** — đúng prototype Theme 7 đã chốt.

**Architecture:** Bỏ mô hình "nháp nhiều dòng + thanh lưu" của tab Ngưỡng tồn (web) — mọi sửa ngưỡng là **một sản phẩm, lưu ngay** (`saveSingle`). Route `/warehouse/stock-policy` dùng `WarehouseTabPage`; khổ rộng bọc `WarehouseWebFrame(active: WarehouseTab.policy)`. Route con `product/:productId` dùng `InventorySubroutePage(maxWidth: 560)`: `go` → tab + hộp (như prototype), `push` từ hộp Chi tiết tồn F2 → hộp 560 chồng trên hộp 900 (cần sửa nhỏ luật `visible` của `InventorySubroutePage` — mục "Thay đổi so với T7-F2 Q1"), ← về hộp (giữ hợp đồng F2 Q21). Hộp số ngày cận hạn web là `showDialog` (như hộp 640 của F2). Lưu cận hạn từ hộp / sheet dựng payload từ **snapshot** (RPC thay toàn bộ danh sách riêng). RPC `get_stock_policy` trả thêm `lots` từng sản phẩm.

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system`; Postgres (Supabase) migration.

**Nguồn hình:** `specs/themes/theme-07/03.design/prototype/html/app/{policy-web.js (webPolicyPage, thresholdTab, expiryTab, webThresholdDialog, webExpiryDialog, webThresholdSingle), policy.js (policyPage nhánh iPhone: mobileThresholds, mobileExpiry; mobileThresholdSheet, mobileAddProductSheet, expiryProductSheet, mobileSingleBody, singlePage, leaveDialog, thresholdRowError), main.js:84-103, data.js}`, `styles/t7.css`. **Không** dựng theo nhánh web của `policy.js` (`thresholdTab`/`expiryTab` khi `wide`, `thresholdEditSheet` / `impactSheet` / `addProductSheet` nhánh ≥ 1024, `singlePage` nhánh `wide`) — đó là app cũ; không theo các câu "Flutter: …" trong `cases.js`.

## Bằng chứng route (đo 2026-12-14)

Test tạm (go_router 17.5.0, `ShellRoute` + `/warehouse/stock/:id` + `/warehouse/stock-policy/product/:id`, đã xoá sau khi chạy):

| Thao tác | Trang được dựng |
|---|---|
| Đang ở `/warehouse/stock/nob`, `push('/warehouse/stock-policy/product/amx')` | Chỉ trang lá `product/amx` chồng lên Chi tiết `nob`; **không** dựng trang cha `/warehouse/stock-policy`. `pop(true)` → về Chi tiết `nob` |
| `go('/warehouse/stock-policy/product/amx')` (mở thẳng / tải lại trang) | Trang cha (tab Chính sách tồn) + trang lá |

⇒ Q3: một route con hai cách mở, không cần route riêng cho đường từ Chi tiết tồn. `save_near_expiry_policy` (đọc 2026-12-14, `20261111001_inventory_stock_policy.sql:483-538`): `p_overrides` **thay toàn bộ** — sản phẩm không có trong mảng bị xoá số ngày riêng ⇒ Q9.

## Thay đổi so với T7-F2 Q1 (cần người dùng duyệt)

F2 Q1 vẽ hộp bằng `OverlayPortal` + `Visibility(visible: isCurrent, maintainState: true)`: khi có route khác đè lên, hộp **và nền chắn của nó bị ẩn**. Bảng "Bằng chứng route" chỉ chứng minh thứ tự route (đo bằng trang `builder` thường), không chứng minh hình: với Q1 nguyên bản, `push` hộp 560 từ hộp Chi tiết tồn sẽ vẽ hộp 560 **trên bảng Tồn kho**, hộp 900 biến mất tới khi ← (khác prototype F2 Q18: hộp 640 chồng trên hộp 900).

Sửa `InventorySubroutePage` (F2 chưa làm — sửa luôn khi làm F2, hoặc ở Task 4 F3 nếu F2 đã xong): `visible = isCurrent || (nextRoute là route của InventorySubroutePage && khổ rộng)` — giữ hộp dưới **được vẽ** khi hộp khác chồng lên; khi không ở trên cùng bọc `IgnorePointer` + `ExcludeFocus` (không bấm / không nhận phím). Hai nền chắn chồng nhau thành tối hơn (như hộp 640 F2 Q18). Route thường (thẻ kho, phiên kiểm kê…) đè lên → vẫn ẩn như F2. `didChangeNext` đã gọi `changedInternalState()` (F2 Q1) nên `visible` tính lại khi route kế đổi. Test Task 4 `push_from_detail_stacks_560` kiểm hộp 900 **được vẽ** (`find.byKey(stock_detail_close)` hit-test **không** được nhưng `tester.getRect` nằm trong màn hình, không `Offstage`) và giữ test F2 `box_push_shell_route_then_back`. **Mặc định Claude chọn.**

## Global Constraints

Áp nguyên Global Constraints của T7-F1 và phần thêm của T7-F2 (chữ nguyên văn, màu `context.vColors`, cỡ chữ ra đúng số + comment dòng CSS, rule CSS không `font-weight` = w400, số mono `VTypography` mono + `tabularFigures`, `VAppBar` có `subtitle`, ranh giới feature, SQL sửa thẳng migration gốc + **người dùng tự chạy** `tools/db_check.sh`, test sửa file nào chạy cả file, golden viền `foreground`, review tự mở từng cặp ảnh, `kInventoryDialogShadow` = e4). Thêm:

- Token tra 2026-12-14 (`specs/prototype/shared/tokens.css`): `warning-100` `#FBE9C6` (`:39`, vùng dưới ngưỡng / vùng cận hạn), `warning-50` `#FDF3E0` (`:38`, chip "Sau khi lưu" cảnh báo), `success-50` `#E8F6EC` (`:36`, chip "Không có cảnh báo"), `danger-50` `#FBE8E8` (`:6`, ô số ngày lỗi iPhone) → literal + `// tokens.css:<dòng>`; `neutral-150` `#F1F3F5` = `VColors.neutral150`; `neutral-200` / `surface-subtle` `#E5E8EB` = `VColors.neutral200`; `neutral-400` `#9AA3AD` = `VColors.neutral400`; `icon-secondary` = `textMuted`; `text-warning` = `warning`; `text-danger` = `danger`; `action-primary-default` = `primary`; `text-inverse` = `surface`.
- Không đổi chữ ký RPC (chỉ thêm khoá trả về `lots`).

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | **Bỏ lưu hàng loạt.** Web không còn sửa tại ô, chấm "đã sửa", thanh đáy "Huỷ thay đổi \| Lưu thay đổi (n)", sheet "Lưu n thay đổi?" (`ThresholdImpactSheet`). Mọi sửa ngưỡng (hộp web, sheet iPhone, trang một SP) = `StockPolicyCubit.saveSingle` (RPC `save_stock_thresholds` một dòng, có sẵn). Cubit bỏ `thresholdDrafts`, `editThreshold`, `discardThresholds`, `saveThresholds`, `dirtyProductIds`, `hasThresholdError`, `appliedProduct`, `FailedThresholdsSave`, `addOverride`, `editOverrideDays`, `removeOverride`, `ExpiryOverrideDraft`; `ExpiryDraft` chỉ còn `defaultDays` (nháp ô mặc định iPhone). Grep nơi dùng trước khi xoá (`grep -rn "thresholdDrafts\|saveThresholds\|discardThresholds\|ThresholdImpactSheet\|addOverride\|editOverrideDays\|removeOverride\|appliedProduct" apps/erp/lib apps/erp/test`) | `policy-web.js:2-6` "bỏ sửa tại ô, thanh lưu và hộp Lưu n thay đổi?" |
| Q2 | **Route tab** (`stock_policy_routes.dart`): `GoRoute('/warehouse/stock-policy')` đổi `builder` → `pageBuilder: (c, s) => WarehouseTabPage(key: s.pageKey, name: s.name, child: StockPolicyPage(initialTab: s.uri.queryParameters['tab']))` (giữ `?tab=expiry`, giữ đường dẫn + tên). `StockPolicyPage` giữ `StockPolicyCubit`, rẽ `warehouseUsesWebLayout(MediaQuery.sizeOf(context))` → `WarehouseWebFrame(active: WarehouseTab.policy, child: StockPolicyWide(…))` / `StockPolicyNarrow(…)`. Tab con (0 Ngưỡng tồn / 1 Cận hạn) là state của trang, dùng chung hai khổ (kéo cửa sổ không mất tab) | F1 Q2, Q24 |
| Q3 | **Route con** `product/:productId` (tên `warehouse.stock_policy.product` giữ): `builder` → `pageBuilder: (c, s) => InventorySubroutePage(key: s.pageKey, name: s.name, maxWidth: 560, background: c.vColors.surface, child: StockThresholdSinglePage(productId, initialName: s.extra is String ? s.extra as String : null))` — `background` chỉ có hiệu lực ở nhánh hộp; khổ hẹp trang tự vẽ `Scaffold(backgroundColor: context.vColors.background)` (Q27) nên nền canvas như ảnh `threshold-single__*-390`. Khổ rộng: hộp 560 (`.t7pa--560`); mở bằng `go` → tab Chính sách tồn dưới nền chắn (= `webThresholdSingle`), bằng `push` từ hộp Chi tiết tồn → hộp 560 chồng trên hộp 900 (bảng "Bằng chứng route"). Khổ hẹp: trang toàn màn (Q19). Trả `pop(true)` khi lưu xong (giữ hợp đồng F2 Q21: nơi gọi `refresh()`). **Đổi so với prototype:** "Sửa ngưỡng" từ hộp Chi tiết tồn prototype ghi "mở tab Chính sách tồn với hộp sửa ngưỡng" — Flutter giữ hộp Chi tiết tồn bên dưới để ← / Lưu quay về đó (F2 Q21 đã duyệt, test `web_threshold_saved_refreshes`); ca web `threshold-single` là `only: 'iphone'` nên không có ảnh để so. **Mặc định Claude chọn** | Bằng chứng route; F2 Q21 |
| Q4 | **Bỏ vai trò** (F1): `StockPolicyState.readOnly` = `status == conflict` (bỏ `!isOwner`); bỏ ca `staff` / `denied` (lỗi quyền vẽ như lỗi tải — "Thử lại"); `StockPolicySnapshot.isOwner` giữ ở model, không dùng. Server vẫn đòi `inventory.stock_policy.manage` khi lưu (lỗi → dải lỗi lưu Q13) | Thiết kế chung F1 |
| Q5 | **SQL `get_stock_policy`** (sửa thẳng `20261111001_inventory_stock_policy.sql:218-280`): mỗi sản phẩm thêm `'lots'` — sản phẩm theo lô: mảng lô còn tồn (`sum(physical_quantity) > 0`), **dạng y như phần tử `lots` của `get_stock_detail`** (`lot_id, lot_code, expiry_date, expiry_precision, physical, is_expired, is_near_expiry, days_to_expiry`, cùng biểu thức `_lot_expiry_end`, `inventory._today()`, `_near_expiry_days(p_tenant_id, p.id)`), xếp `expiry_end asc nulls last, lot_code asc`; không theo lô → `[]`. **Không lọc kho** — cộng theo lô trên mọi kho như `_product_stock_rows` (cùng phạm vi với `available` / `has_near_expiry` của RPC này ⇒ số lô khớp chỉ báo). Viết bằng `left join lateral (select coalesce(jsonb_agg(...), '[]') …)`. Model: `StockPolicyProduct` thêm `final List<StockLot> lots` (`StockLot.fromJson` có sẵn ở `data/stock/stock_models.dart`; thiếu khoá → `const []`). Client **dùng `days_to_expiry` / cờ của máy chủ**, không tự tính ngày | Bảng Cận hạn web, thước hai hộp / sheet số ngày, sheet Thêm sản phẩm cần lô |
| Q6 | **Hàm thuần** (`logic/stock_policy/stock_policy_view.dart`, mới): `double policyRulerMax(Iterable<num?> values, double factor)` = `max(các giá trị khác null, 1) × factor`; `double policyFraction(num v, double max)` = `clamp(v / max, 0, 1)`. Hệ số **không gộp** (mỗi thước một số như prototype): hộp ngưỡng web `[g, t, avail]` × 1.15 (`policy-web.js:51`); sheet ngưỡng iPhone `[g, t, avail]` × 1.25 (ô trống tính 0 — `Number('')`, `policy.js:168`); trang một SP × 1.25, hai ô trống × 2 (`policy.js:278`); thước dòng iPhone `[target, avail]` × 1.15 (`policy.js:44`). Chữ thang "<round(max)> <đvt>" | `policy-web.js:51-53`, `policy.js:44, 168, 278` |
| Q7 | **Xem trước "sau khi lưu"**: `StockIndicator? previewIndicator(StockPolicyProduct p, {required int threshold})` = `primaryIndicator(stockIndicators(available, threshold: threshold, hasExpired, hasNearExpiry))` (bỏ `notConfigured` vì đã có ngưỡng). Web: `StockIndicatorBadge` của sản phẩm cũ → `arrowRight` → `StockIndicatorBadge` của bản áp ngưỡng mới (không tone = "Bình thường" success không chấm, như `indicatorBadge`). iPhone: chip chữ `String thresholdPreviewLabel(...)` theo thứ tự out "Hết hàng" → expired "Có lô hết hạn" → low "Tồn thấp" → nearExpiry "Có lô cận hạn", không có → "Không có cảnh báo" (`policy.js:185-186`; chip `ok` khi "Không có cảnh báo", còn lại `warn`). Ẩn khi `blocked` | `policy-web.js:55`, `policy.js:173, 184-186` |
| Q8 | **Thước thời gian** `ExpiryRulerView expiryRuler({required List<ExpiryRulerLot> lots, required int? days, required int current})` (`ExpiryRulerLot(code, productName, expiryLabel, daysLeft)`, chỉ lô **còn hạn** `!isExpired && daysToExpiry != null`, xếp `daysLeft` tăng): `max = max(days ?? 0, current, lots.first.daysLeft, 30) × 1.5`; `inScale` = lô `daysLeft ≤ max` (mỗi lô `fraction`, `isNear = days != null && daysLeft ≤ days`); `farCount`; `scaleRight` = "<round(max)> ngày[ · <far> lô xa hơn]"; `nearLots` = `days == null ? [] : lots.where(daysLeft ≤ days)`. `current` = số ngày đang áp (riêng ?? mặc định ?? 30 — prototype `POLICY.defaultDays` luôn có). Hộp mặc định: lô của mọi sản phẩm theo lô **không có** số ngày riêng; hộp / sheet riêng: lô của sản phẩm đó | `policy-web.js:116-133`, `policy.js:245-258` |
| Q9 | **Lưu cận hạn** (cubit, payload dựng từ **snapshot**, không từ nháp): `Future<bool> saveExpiryDefault(int? days)` → `defaultDays: days`, `overrides` = mọi `nearExpiryDaysOverride` của snapshot; `Future<bool> saveExpiryOverride(String productId, int? days)` → `defaultDays` = `snapshot.nearExpiryDays`, `overrides` = snapshot bỏ `productId` rồi thêm `(productId, days)` nếu `days != null` (`null` = "Dùng mặc định"); `saveNearExpiry()` (thanh đáy iPhone) → `defaultDays` = nháp, `overrides` = snapshot. Cả ba: khoá idempotency theo payload như `saveSingle`; xong tải lại snapshot, `savedRevision = rev`; **giữ nháp ô mặc định iPhone** khi nó khác giá trị đã lưu cũ (lưu từ sheet không xoá chữ đang gõ); lỗi → `saveError` + `lastFailedSave` (`FailedNearExpirySave` / `FailedExpiryDefaultSave(days)` / `FailedExpiryOverrideSave(productId, days)`), `VERSION_CONFLICT` / `stateChanged` → `status = conflict` | RPC thay toàn bộ (Bằng chứng route) |
| Q10 | **`reloadKeepingView()`** (mới): tải lại snapshot **không** phát `loading`, xoá `saveError`, `status = ready`, giữ tab / lọc / nháp ô mặc định. Dùng cho "Tải lại" trong dải xung đột (hộp / sheet / đầu trang) — hộp đang mở không bị thay bằng khung xương. `reload()` cũ (phát `loading`, xoá nháp) giữ cho "Thử lại" khi lỗi tải | Hộp không nháy |
| Q11 | **Web — thẻ tab** (`StockPolicyWide`, `.t7hw-card.t7pw-card`: nền `surface`, viền 1 `borderDefault`, bo 12, cắt góc). **Hàng công cụ `.t7k-tool`** đệm 12/16, `Row(spaceBetween, khe 16)`: trái `.t7p2-left` `Row(khe 12)`: `WarehouseSegmented([Ngưỡng tồn, Cận hạn], showCounts: false)` · vạch `.t7p2-sep` 1 × 24 `borderDefault` · `WarehouseSegmented` lọc có số — Ngưỡng tồn: "Tất cả <n>" · "Chưa có ngưỡng <n>"; Cận hạn: "Tất cả <n>" · "Số ngày riêng <n>" · "Có lô cận hạn / hết hạn <n>"; phải (chỉ Cận hạn) ô tìm 320 × 40 gợi ý "Tên, mã sản phẩm hoặc mã lô" + phím "/" (`.t7pe-search`) — **dùng lại ô tìm của F1** (`StockListWide`, Q19 / Q21 F1): nếu F1 viết liền trong `stock_list_wide.dart` thì tách thành `WarehouseWebSearchField({controller, focusNode, hint, width})` ở `presentation/hub/` và cho F1 dùng lại (không chép đôi). **Chân `.t7sw-foot.t7p2-foot`** đệm 12/16, `Row(spaceBetween)`, 13 **w400** `textSecondary`: trái `.t7pw-hint` (`VIcons.info` 16 + khe 6 + "Thay đổi chính sách không làm đổi số tồn.") \| phải "Bấm một dòng để sửa ngưỡng" (Ngưỡng tồn) / "Bấm một dòng để đặt số ngày riêng cho sản phẩm" (Cận hạn) | `policy-web.js:16-17, 34-37, 94-99`, `t7.css:626, 706-707, 722-724, 1058, 1121-1122, 1598` |
| Q12 | **Web — bảng Ngưỡng tồn** (`.t7sw-table.t7pw-ro.t7sw-table--click`, tự dựng `Row` như F1 Q20): đầu 40 nền `background` vạch trên + dưới, 12/18 w700 `textSecondary`: "Sản phẩm" · "Khả dụng" (phải) · "Ngưỡng cảnh báo" (phải) · "Mức tồn mục tiêu" (phải) · "Chỉ báo" · (›); dòng cao 56, vạch dưới, ô đệm ngang 12 (cột đầu trái 16), rê chuột nền `background`, dòng đang mở hộp (`_openId`) nền `surfaceBrand`, con trỏ tay, Enter / Space mở. Ô: tên `.t7pw-name` 14/20 w600 + mã 12/16 w400 `textSecondary`; Khả dụng mono 14 w400 "<n> <đvt>"; ngưỡng / mục tiêu mono "<n> <đvt>" hoặc "Chưa đặt" 13 w400 `textMuted`; `StockIndicatorBadge` (chỉ báo chính, cỡ thường); › `chevronRight` 20 `textMuted` cột 40 đệm phải 12. Độ rộng cột đo ảnh `policy__thresholds-1280` (HTML tự co): Sản phẩm `Expanded`, Khả dụng 140, Ngưỡng 182, Mục tiêu 179, Chỉ báo 242, › 40 — **Mặc định Claude chọn**, lệch ≤ 12 px ghi Kết quả. Dòng tô = `_openId ?? id lấy từ `GoRouter.of(context).routerDelegate.currentConfiguration.uri` khớp `/warehouse/stock-policy/product/<id>`` (mở bằng `go` vẫn tô như prototype `webThresholdSingle`). Bấm dòng → `_openId = id`; `await context.push<bool>('/warehouse/stock-policy/product/<id>', extra: name)`; `_openId = null`; `true` → `reloadKeepingView()` + toast Q14. `Key('policy_row_<productId>')`. Lọc "Chưa có ngưỡng" không còn dòng → trong thẻ dưới hàng công cụ `.t7sw-none` (vạch trên, đệm 48/16, giữa): "Không còn sản phẩm nào chưa có ngưỡng" 16/24 w700 · "Mọi sản phẩm đã có ngưỡng cảnh báo." 14 w400 `textSecondary` đệm dưới 12 · `VButton.secondary` "Xem tất cả" → lọc Tất cả | `policy-web.js:23-38`, `t7.css:608-613, 628-632, 690-693, 733-736` |
| Q13 | **Web — hộp sửa ngưỡng** (`ThresholdEditDialog`, nội dung của `StockThresholdSinglePage` khi `InventorySubrouteScope.isDialog`; khung `PolicyDialogFrame` Q18). Đầu: tên + mã. Thân (khe 12): (1) dải xung đột / lỗi lưu (Q15); (2) `.t7pwd-now-row` `Row(spaceBetween)`: "<available>" mono 28/40 w700 `textPrimary` + khe 2 + "<đvt> khả dụng" 14 w400 `textSecondary` (canh chân chữ) \| `StockIndicatorBadge` hiện tại; (3) thước `ThresholdTrackRuler` (Q16); (4) hai ô `.t7pwd-fields` `Row(khe 12)` hai `Expanded`: nhãn "Ngưỡng cảnh báo" / "Mức tồn mục tiêu" 13/20 w600 `textPrimary` + khe 4 + `K7EditCell(unit: đvt)` (cao 40; ô ngưỡng tự focus khi mở và không lỗi; lỗi `thresholdRowError` ở **ô mục tiêu**); (5) khi không `blocked`: `.t7pwd-chg` đệm 10/14 bo 12 nền `background`, `Row(khe 8)`: "Chỉ báo sau khi lưu" 13 w400 `textSecondary` (`Expanded`) · badge cũ · `VIcons.arrowRight` 16 `textMuted` · badge mới (Q7). Chân canh phải: "Huỷ" `secondary` · "Lưu" `primary` (mờ khi `blocked = cả hai trống \|\| lỗi` hoặc đang lưu — hiện vòng quay; chưa đổi vẫn sáng như prototype, cùng luật với sheet Q23 và trang Q27). Lưu → `saveSingle` → `true`: `pop(true)`. `blocked` / lỗi theo `thresholdRowError` + `singleBlocked` có sẵn (`stock_policy_rules.dart`) | `policy-web.js:44-61`, `t7.css:737-753` |
| Q14 | **Toast "Đã lưu chính sách · Lần <revision>"** (`VToast` success, có sẵn): web — trang tab hiện sau khi hộp trả `true` / hộp số ngày đóng do lưu xong (revision = snapshot sau khi tải lại); iPhone — trang hiện sau khi sheet lưu xong / thanh đáy lưu xong; trang một SP iPhone hiện rồi `pop(true)` (giữ). Từ hộp Chi tiết tồn (F2) không toast (F2 chỉ `refresh()`) | `policy-web.js:168`, `policy.js:156` |
| Q15 | **Xung đột / lỗi lưu** (cả hộp web, sheet iPhone, trang một SP): xung đột (`status == conflict`) → dải `.t7sw-stale` (F1 Q19a: viền 1 `warning`, bo 12, nền `warningBg`, đệm 10/12/10/14, `VIcons.warning` 18, chữ 14 `textPrimary`) "**Chính sách vừa được cập nhật.** Tải lại giá trị hiện hành trước khi lưu thay đổi." + `VButton.secondary.small` "Tải lại" → `reloadKeepingView()` (Q10), "Lưu" mờ tới khi tải lại; lỗi lưu khác → dải `.t7sd-alert` (F2 Q7: viền 1 `danger`, nền `dangerBg`, bo 12, đệm 14/10/12/10, `VIcons.error` 18) "**Chưa lưu được chính sách.** <e.userMessage()>", không nút (bấm "Lưu" lần nữa = thử lại, cùng khoá idempotency). Trên iPhone ở **trang** (lưu bằng thanh đáy tab Cận hạn): xung đột `InventoryStale('Chính sách vừa được cập nhật', 'Tải lại giá trị hiện hành trước khi lưu thay đổi.', 'Tải lại')`; lỗi `VBanner(danger, 'Chưa lưu được chính sách', e.userMessage())` + `VButton.secondary` "Thử lại" (`retryLastSave`), mỗi khối + khe 12, trên phân đoạn. Sheet iPhone: hai dải như hộp web ở đầu thân sheet — **Mặc định Claude chọn** (prototype không có ca lỗi trong sheet); đóng sheet khi lỗi còn đó → khối của **trang** hiện (ảnh `policy__conflict-390` / `policy__save-error-390` ở tab Ngưỡng tồn), "Thử lại" → `retryLastSave` gửi lại `FailedSingleSave` / `FailedExpiryOverrideSave` (cùng khoá). Web: hộp số ngày (cubit của tab) đóng → `clearSaveError()` (tab web không có khối lỗi riêng — lỗi chỉ trong hộp); hộp ngưỡng route có cubit riêng nên không ảnh hưởng tab | `policy-web.js:161-164`, `policy.js:139-141` |
| Q16 | **Thước hộp web `ThresholdTrackRuler`** ← `.t7pwd-ruler`: đệm trên 22 dưới 4; rãnh cao 8 bo 999 `VColors.neutral200`; vùng dưới ngưỡng (khi có ngưỡng) từ 0 tới `t` nền `#FBE9C6` bo trái 999; vạch ngưỡng 2 × 20 (trên −6) bo 1 `warning`, chữ "Ngưỡng <t>" 12/16 w600 `textSecondary` canh giữa vạch, đáy chữ cách đỉnh rãnh 20 − 16 = 4 (`top −20`); vạch mục tiêu (khi có mục tiêu **và không lỗi**) `primary`, chữ "Mục tiêu <g>"; chấm khả dụng 14 tròn `textPrimary` viền 2 trắng + vòng 1 `textPrimary`, tâm giữa rãnh, chữ "Khả dụng <a>" 12/16 w600 `textPrimary` dưới (top 18 từ đỉnh chấm); thang lề trên 26: "0" \| "<round(max)> <đvt>" 12/16 w400 `textMuted`. Vẽ bằng `LayoutBuilder` + `Stack(clipBehavior: none)`, vị trí = `policyFraction × width`. Chữ hai vạch có thể chồng nhau khi `t ≈ g` — như prototype, không xử lý | `policy-web.js:51-53`, `t7.css:740-751` |
| Q17 | **Web — tab Cận hạn** (`expiryTab`): (a) dòng mặc định `.t7pe-def` lề `0/16/16/16` (trái/phải 16, dưới 16), đệm 14/16, viền 1 bo 12 (đang mở hộp mặc định: nền `surfaceBrand` viền `borderBrand`), `Row(khe 16)`: `Expanded(Column)` "Số ngày cận hạn mặc định" 14/20 w600 + "Áp cho mọi sản phẩm không có số ngày riêng." 13/18 w400 `textSecondary` · "<n> ngày" mono 20 w700 (chưa đặt → "Chưa đặt" 14 w400 `textMuted` — **Mặc định Claude chọn**) · `VButton.secondary.small` "Sửa" → hộp mặc định (Q18). (b) bảng `.t7sw-table.t7pw-ro.t7pe-t` (chữ 13): cột "Sản phẩm theo lô" `Expanded` (`.t7pw-name`) · "Số ngày cận hạn" 234 (riêng: mono 14 w700 "<n> ngày" + khe 8 + badge sm `info` "Riêng"; theo mặc định: mono 14 w400 `textSecondary` "<n> ngày · mặc định"; mặc định chưa đặt → "Chưa đặt · mặc định") · "Lô gần hạn nhất" 200 (mã mono 14 w600 + "HSD <HSD>" 12/16 w400 `textSecondary`; không lô → "Chưa có lô" `textMuted`) · "Còn" 115 phải (mono "<n> ngày" / "quá <n> ngày" / "—") · "Trạng thái" 185 (badge sm "Cận hạn" warning / "Đã hết hạn" danger / "Còn xa" neutral (nền `background` chữ `textPrimary`) + "+<n> lô" 12 w400 `textSecondary` lề trái 8 khi > 1 lô) · › 40. Độ rộng đo ảnh `policy__expiry-1280` — **Mặc định Claude chọn**, lệch ≤ 12 px ghi Kết quả. Hàm thuần `ExpiryRowView expiryRowView(StockPolicyProduct p, {required int? defaultDays})`: `appliedDays = override ?? defaultDays`; `lots` theo thứ tự máy chủ; `lot` = lô đầu `!isExpired && isNearExpiry`, không có → lô đầu; `status` = không lô → null; có lô `isExpired` → expired; còn lại `lot.isNearExpiry` → near, không → ok; `leftText`; `moreLots = lots.length − 1`. Lọc (`enum ExpiryFilter { all, own, alert }`): all = mọi SP `isLotTracked`; own = có số ngày riêng; alert = `status ∈ {near, expired}`; số trên viên đếm trên tập **chưa tìm**. Tìm: tên / mã SP / mã lô, không phân biệt hoa thường, bỏ dấu — dùng lại hàm so khớp của ô tìm F1 (nếu F1 viết trong cubit Tồn kho thì tách `logic/stock/stock_search.dart`, F1 gọi lại); phím "/" như F1 Q21. Bấm dòng → hộp số ngày riêng (Q18), dòng đang mở nền `surfaceBrand`. Không ra kết quả → `.t7sw-none` "Không có kết quả phù hợp" / "Thử tên, mã sản phẩm, mã lô hoặc chọn bộ lọc khác." / "Xóa tìm kiếm và bộ lọc"; không có SP theo lô → `.t7sw-none` "Chưa có sản phẩm quản lý theo lô" / "Số ngày cận hạn chỉ áp cho sản phẩm quản lý theo lô." (không nút) — **Mặc định Claude chọn**. `Key('expiry_row_<productId>')`, `Key('expiry_default_edit')` | `policy-web.js:73-101`, `t7.css:1587-1598` |
| Q18 | **Hộp 560 dùng chung `PolicyDialogFrame`** ← `.t7pa.t7pa--560` (`presentation/stock_policy/policy_dialog_frame.dart`): `Column(min)`: đầu `.t7pa-h` đệm `24/18/16/12` (`fromLTRB(24, 18, 16, 12)`), `Row(crossStart, spaceBetween, khe 12)`: tiêu đề 18/26 w700 + phụ 13/20 w400 `textSecondary` lề trên 2 \| `IconButton` 40 `VIcons.close` 20 tooltip "Đóng"; thân `.t7pa-b` `Flexible(SingleChildScrollView(padding 0/24/16, Column(stretch, khe 12)))`; chân `.t7pa-f` vạch trên 1, đệm 24/14, `Row(khe 8)`. Ngưỡng: frame đặt trong `InventorySubroutePage` (Q3 — nền `surface`, bo 16, e4); số ngày: `showPolicyDialog(context, builder)` = `showDialog` (navigator gốc, `barrierColor` `VColors.neutral900` α 0.48) + `Dialog(insetPadding 24, backgroundColor surface, shape bo 16)` + `ConstrainedBox(maxWidth 560, maxHeight 85% cao cửa sổ)` + bóng e4, `BlocProvider.value` cubit của tab. **Hộp số ngày `ExpiryDaysDialog`** ← `webExpiryDialog`: đầu riêng "<tên>" / "<mã> · Số ngày cận hạn riêng", mặc định "Số ngày cận hạn mặc định" / "Áp cho mọi sản phẩm không có số ngày riêng."; thân: dải Q15, thước `ExpiryTrackRuler` (Q8, như Q16: vùng cận hạn `#FBE9C6` tới `n`, vạch `warning` chữ "<n> ngày"; chấm lô 10 tròn viền 2 trắng nền `VColors.neutral400` (trong vùng `warning`), chữ mã lô mono 12/16 w600 `textSecondary` dưới (top 14); thang "Hôm nay" \| `scaleRight`); ô `.t7pwd-fields`: nhãn "Số ngày cận hạn" + `K7EditCell(unit: 'ngày')` — hộp riêng ô rộng 240 + "Mặc định: <n> ngày" 13 w400 `textSecondary` canh đáy đệm dưới 10; hộp mặc định ô đầy; kết quả: lỗi → không; `n == null` → `.t7pwd-chg` "Chưa đặt: không đánh dấu lô cận hạn."; có → `.t7pwd-chg--list` (`Column(stretch, khe 4)`): "Lô cận hạn sau khi lưu" 13 `textSecondary` + danh sách chấm (lề trái 16, 13 `textPrimary`): "**<mã>**[ · <tên SP> (chỉ hộp mặc định)] · HSD <HSD> · còn <n> ngày" hoặc "Không có lô nào trong khoảng này."; chân: hộp riêng **có** số ngày riêng → `VButton.tertiary` "Dùng mặc định" trái → `saveExpiryOverride(id, null)`; `Spacer`; "Huỷ"; "Lưu" | `policy-web.js:116-142`, `t7.css:736, 754-770, 773-784` |
| Q19 | **Lỗi ô số ngày + nút Lưu (sửa kèm).** Hộp mặc định: `defaultDaysError` (trống hợp lệ = chưa đặt); Lưu mờ khi lỗi, khi **chưa đổi** (`days == saved`). Hộp / sheet riêng: `overrideDaysError` (**trống = lỗi** "Số ngày cận hạn phải lớn hơn 0." — prototype web để trống vẫn bật Lưu, mà ô trống ở hộp riêng không rõ nghĩa (bỏ số ngày riêng đã có "Dùng mặc định"); **Mặc định Claude chọn**); Lưu mờ khi lỗi hoặc chưa đổi (prototype web bật Lưu khi chưa đổi, iPhone `unchanged` mờ — Flutter theo iPhone cả hai khổ, **Mặc định Claude chọn**; ảnh `policy__expiry-product-1280` Lưu sáng = lệch có chủ đích). "Dùng mặc định" chỉ khi sản phẩm **đang có** số ngày riêng (prototype web vẽ cho mọi SP — nút vô nghĩa với SP chưa có riêng; iPhone `cur != null` — Flutter theo iPhone, **sửa kèm**). Không sửa prototype (web đã chốt). Nút Lưu ngưỡng (Q13 / Q23 / Q27) giữ luật prototype (chỉ `blocked`) | `policy-web.js:122, 141`, `policy.js:249, 259-262` |
| Q20 | **Rời hộp khi đang sửa (web)**: hộp ngưỡng (route) và hộp số ngày đã đổi giá trị so với lúc mở mà bấm ×, "Huỷ", Esc, chạm nền → `showVConfirmDialog(title 'Bỏ thay đổi chưa lưu?', message 'Các giá trị vừa sửa sẽ không được lưu.', cancel 'Ở lại', action 'Bỏ thay đổi', destructive)`; "Bỏ thay đổi" → đóng hộp. Hộp route: `PopScope(canPop: !dirty, onPopInvokedWithResult: …)` (nền chắn / Esc của `InventorySubroutePage` gọi `maybePop` ⇒ qua `PopScope`); hộp `showDialog`: `PopScope` trong builder + × / Huỷ gọi cùng hàm. Xác nhận hiện **trên** hộp (ảnh prototype `policy-sheet__leave-1280` vẽ xác nhận trên bảng không hộp — lệch có chủ đích: web không còn sửa ngoài hộp). **Mặc định Claude chọn** | `policy-web.js:172`, `policy.js:266` |
| Q21 | **iPhone — trang `StockPolicyNarrow`** ← `policyPage` (nhánh hẹp): `Scaffold(background)` + `VAppBar(title 'Chính sách tồn & cận hạn', leading ← tooltip 'Quay về Kho')` (← `pop`, không pop được → `go('/warehouse')`; còn nháp ô mặc định → xác nhận Q20); thân `ListView` đệm 16 (bó 1024 không áp ở khổ hẹp): khối Q15 · phân đoạn `.t7thm-seg` (lưới 2 cột, đệm 2, bo 9, nền `VColors.neutral200`; nút cao 32 bo 7, 13 w600 `textSecondary`; chọn: nền `surface`, chữ `textPrimary`, bóng `shadow-1` = `BoxShadow(offset: Offset(0, 2), blurRadius: 8, color: Color(0x0A0E1116))` — `tokens.css:154`) · khe 12 (chỉ tab Cận hạn; tab Ngưỡng tồn chip có lề trên 12 riêng) · thân tab. **Thanh đáy** chỉ tab Cận hạn: `InventoryFooter` một nút đầy "Lưu thay đổi" (mờ khi `!expiryDirty \|\| lỗi \|\| đang lưu`) → `saveNearExpiry()` | `policy.js:129-158`, `t7.css:2595-2597` |
| Q22 | **iPhone — tab Ngưỡng tồn** ← `mobileThresholds` (`.t7thm`): chip `.t7thm-chips` lề 12/0 khe 6: nút cao 32 đệm 0/12 viền 1 `borderDefault` bo 16 nền `surface`, 13 w600 `textSecondary` + số w600 `textMuted` (lề trái 2) — chọn: nền + viền `textPrimary`, chữ `surface`, số α 0.7 — **không** dùng `K7FilterChips`; nhóm `.t7thm-group` viền 1 bo 12 nền `surface` cắt góc, vạch giữa dòng lùi trái 16; dòng `InkWell` cao ≥ 56 đệm `16/10/8/10` khe 10: `Expanded(Column(khe 4))` + `chevronRight` 18 `textMuted`. Có ngưỡng: hàng `.t7thm-l` (tên 15/20 w600 ellipsis \| `StockIndicatorBadge`) · thước `ThresholdRowMeter` (cao 8 bo 4 lề trên 2 nền `VColors.neutral150`; vùng dưới ngưỡng `#FBE9C6` bo trái 4; vạch đầy khả dụng trên 2 dưới 2 bo 2 `primary`, ≤ ngưỡng → `warning`; vạch mục tiêu 2 nhô 3 trên/dưới bo 1 `textPrimary`; Q6) · "Khả dụng **<a>** · Ngưỡng <t> · Mục tiêu <g> <đvt>" mono 11/16 w400 `textSecondary`, số khả dụng `textPrimary` w700. Chưa có ngưỡng: tên 15/20 w600 + "Chưa có ngưỡng · " 12/16 w400 `textSecondary` + "Đặt ngưỡng" w600 `textBrand`. Chạm dòng → sheet sửa ngưỡng (Q23); `Key('policy_row_<id>')`. Hết dòng (lọc Chưa có ngưỡng) → `InventoryEmpty(fill: false, 'Không còn sản phẩm nào chưa có ngưỡng', 'Mọi sản phẩm đã có ngưỡng cảnh báo.', 'Xem tất cả')`. Câu cuối "Thay đổi chính sách không làm đổi số tồn." 12/16 w400 `textMuted` lề `12/4/0/4` | `policy.js:40-52`, `t7.css:2598-2623` |
| Q23 | **iPhone — sheet sửa ngưỡng `ThresholdEditSheet`** (viết lại) ← `mobileThresholdSheet` (`.t7tem`): `showModalBottomSheet(isScrollControlled, useSafeArea, backgroundColor: background (canvas), shape trên VRadius.sheet, showDragHandle)`; đầu `.t7tem-head` đệm `16/4/16/12`: tên 20/26 w700 + "<mã> · Khả dụng <a> <đvt>" 13/18 w400 `textSecondary` lề trên 2 \| nút × tròn 36 nền `VColors.neutral200` icon 18 `textSecondary` lề `−4` trên `−8` phải, tooltip "Đóng" (không "Huỷ"); thân đệm ngang 16: dải Q15 · thẻ thước `.t7tem-card` (đệm `28/14/12`, viền 1 bo 12 `surface`): `ThresholdDotRuler` — rãnh cao 10 bo 5 `VColors.neutral150`, vùng dưới ngưỡng `#FBE9C6` (khi ô ngưỡng có chữ), chấm khả dụng 18 (viền 3 `surface`, nền `primary`, vòng 1 `borderDefault`, trên −4) + số mono 12 w700 `textPrimary` phía trên (đáy cách 18), vạch mục tiêu 2 nhô 5 `textPrimary` (khi ô mục tiêu có chữ và không lỗi); chú thích lề trên 14 khe 12, 11 w400 `textSecondary`: ô 10 bo 3 `#FBE9C6` "Dưới ngưỡng" · tròn 10 `primary` "Khả dụng" · vạch 2 × 10 `textPrimary` "Mục tiêu" · hai ô `.t7tem-two` lưới 2 cột khe 8 lề trên 12: nhãn 12/16 w600 `textSecondary` khe 6 + `PolicyNumberField` (cao 44, đệm 0/12, viền 1 `borderDefault` bo 10 nền `surface`, số mono 17 w700 canh phải + khe 6 + đvt 13 w400 `textSecondary`; lỗi: viền + số `danger`; trống: "—" w500 `textMuted` khi không focus); lỗi `.t7tem-err` 12/16 `danger` lề `6/4/0/4` · "Sau khi lưu" `.t7tem-after` (lề trên 12, đệm 10/12, bo 10, nền `surface`, viền 1): `Row(spaceBetween)` "Sau khi lưu" 13 `textSecondary` \| `Row(khe 6)` badge hiện tại · `arrowRight` 14 `textMuted` · chip Q7 (đệm 2/10 bo 12, 13 w600; ok: nền `#E8F6EC` chữ `success`; warn: nền `#FDF3E0` chữ `warning`); chân `.t7tem-act` đệm `16/16/16/0` + an toàn đáy: `VButton.primary` đầy "Lưu" (mờ khi `blocked`). Mở với giá trị hiện tại (chưa có ngưỡng → hai ô trống). Lưu → `saveSingle` → `true`: đóng sheet, toast Q14 | `policy.js:166-177`, `t7.css:2657-2690` |
| Q24 | **iPhone — tab Cận hạn** ← `mobileExpiry` (`.t7exm`): tiêu đề nhóm `.t7exm-sec` 12/16 w700 `textSecondary` lề `20/4/8/4` (nhóm đầu lề trên 8); nhóm `.t7exm-group` viền 1 bo 12 `surface` cắt góc, dòng cao ≥ 52 đệm `16/8/8/8` khe 10, vạch giữa lùi 16. **"Mặc định cho mọi sản phẩm"**: dòng "Số ngày cận hạn" 14 `textPrimary` (`Expanded`) + ô `PolicyDaysInlineField` `.t7exm-in` (cao 36, đệm 0/12, lề phải 8, bo 8, nền `VColors.neutral150`; số mono 17 w700 canh phải rộng ≥ 28, khe 6, "ngày" 13 `textSecondary`; lỗi: viền trong 1 `danger` nền `#FBE8E8` số `danger`) — `TextField` số nguyên → `editDefaultDays`; câu `.t7exm-cap` 12/16 w400 lề `8/4/0/4`: lỗi `danger` `capDaysError`; có số "Lô còn ≤ <n> ngày tới hạn dùng sẽ được đánh dấu cận hạn."; trống "Chưa đặt: không đánh dấu lô cận hạn." **"Sản phẩm có số ngày riêng"** + viên số (đệm 0/6, bo 8, nền `VColors.neutral150`): mỗi SP có số ngày riêng: `Expanded(Column(khe 2))` tên 15/20 w600 + "<mã>[ · mặc định <n> ngày]" 12/16 w400 `textSecondary` (phần sau khi nháp mặc định hợp lệ, có số) · "<d> ngày" mono 15 w700 · `chevronRight` 18 `textMuted` → sheet số ngày riêng (Q25); rỗng: dòng cao ≥ 44 "Chưa có sản phẩm nào có chính sách riêng." 13 `textSecondary`; dòng cuối `.t7exm-add`: `VIcons.plus` 18 `textBrand` khe 8 "Thêm sản phẩm" 14 w600 `textBrand` → sheet Thêm (Q26). Câu cuối "Thay đổi chính sách không làm đổi số tồn." 12/16 `textMuted` lề `16/4/0/4` | `policy.js:91-100`, `t7.css:2625-2655` |
| Q25 | **iPhone — sheet số ngày riêng `ExpiryProductSheet`** (mới) ← `expiryProductSheet` (`.t7tem.t7epm`): khung + đầu như Q23, phụ "<mã> · Số ngày cận hạn riêng"; thẻ thước `.t7tem-card.t7epm-card` (đệm `8/14/12`) chứa `ExpiryTrackRuler` (Q18, cùng widget web); hàng ô `.t7epm-one` lưới 2 cột khe 8 canh đáy: nhãn "Số ngày cận hạn" + `PolicyNumberField(unit 'ngày')` \| "Mặc định: <n> ngày" 13 `textSecondary` đệm dưới 12 (mặc định chưa đặt → "Mặc định: chưa đặt" — **Mặc định Claude chọn**); lỗi `.t7tem-err`; kết quả `.t7tem-after.t7epm-after` (`Column(stretch, khe 4)`): "Lô cận hạn sau khi lưu" + danh sách chấm "**<mã>** · HSD <HSD mono> · còn <n> ngày" / "Không có lô nào trong khoảng này."; **"Nâng cao"** (chỉ khi SP đang có số ngày riêng — `hanh-dong-nguy-hiem-an-di`): nút gập `.t7epm-adv` lề trên 12, đệm 12/14, viền 1 bo 12 `surface`: "Nâng cao" 14 w600 + "Dùng mặc định (<n> ngày)" 13 `textSecondary` + `chevronDown` 18 `textMuted`; mở ra (`chevronUp`) thêm `VButton.secondary` đầy "Dùng mặc định" (lề trên 8) → `saveExpiryOverride(id, null)` — phần mở **Mặc định Claude chọn** (prototype chỉ vẽ trạng thái gập); chân "Lưu" đầy (Q19). Ô khởi đầu: SP đang có riêng → số đó; SP mới (từ Q26) → `snapshot.nearExpiryDays ?? ''` (đã lưu, không lấy nháp). Lưu → `saveExpiryOverride` → đóng + toast | `policy.js:245-263`, `t7.css:2746-2756` |
| Q26 | **iPhone — sheet Thêm sản phẩm** (viết lại `near_expiry_add_sheet.dart`) ← `mobileAddProductSheet` (`.t7apm`): khung + đầu như Q23: "Thêm sản phẩm" + "Chọn sản phẩm để đặt số ngày cận hạn riêng"; ô tìm `.t7apm-search` cao 40 đệm 0/12 bo 10 nền `VColors.neutral200`, `VIcons.search` 18 `textMuted`, gợi ý "Tìm sản phẩm theo tên hoặc mã" 14 `textMuted` — `TextField` thật lọc tên / mã (prototype vẽ tĩnh — **Mặc định Claude chọn**), lề dưới 12; nhóm `.t7apm-group` dòng cao ≥ 56 đệm `16/8/8/8`: tên 15/20 w600 + "<mã> · <n> lô · hạn gần nhất <HSD mono>" 12/16 w400 (lô = `lots` máy chủ, gần nhất = lô đầu theo thứ tự máy chủ; không lô → "<mã> · 0 lô") + `chevronRight` 18 `textMuted`; câu `.t7apm-cap` "Chỉ hiện sản phẩm quản lý theo lô và chưa có số ngày riêng." 12/16 `textSecondary` lề `8/4/0/4`, đệm dưới 8. Danh sách = SP `isLotTracked` không có số ngày riêng; rỗng → nhóm một dòng "Mọi sản phẩm theo lô đã có số ngày riêng." 13 `textSecondary` (**Mặc định Claude chọn**). Chạm → đóng sheet rồi mở Q25 với SP đó (rà luồng 2026-12-06) | `policy.js:222-229`, `t7.css:2692-2710` |
| Q27 | **iPhone — trang Ngưỡng một SP** (`StockThresholdSinglePage` khổ hẹp, viết lại) ← `singlePage` / `mobileSingleBody` (`.t7tem.t7sgm`): `VAppBar(title: tên (đang tải: initialName ?? 'Ngưỡng tồn'), subtitle 'Ngưỡng tồn', leading chevronLeft 'Quay lại')`; `Scaffold(backgroundColor: background)`; thân `ListView` đệm 16: dải Q15 · thẻ `.t7sgm-top` (đệm 14/16, viền 1 bo 12 `surface`, `Row(spaceBetween)`): "Khả dụng" 12/16 w400 `textSecondary` + số mono 24/30 w700 + khe + đvt sans 14 w500 `textSecondary` \| `StockIndicatorBadge` · thẻ thước Q23 (lề trên 12, hệ số Q6) · hai ô Q23 (lề trên 12) · trống cả hai → `.t7sgm-cap` "Nhập ngưỡng để được cảnh báo khi khả dụng xuống thấp." 12/16 `textSecondary` lề `8/4/0/4` · "Sau khi lưu" dạng cột (`.t7sgm .t7tem-after`: `Column(crossStart, khe 6)`) · "Thay đổi chính sách không làm đổi số tồn." 12/16 `textMuted` lề `16/4/0/4`; thanh đáy `InventoryFooter` "Lưu" đầy (mờ khi `blocked`). Tải: `InventoryLoading()`; không tìm thấy: tiêu đề "Ngưỡng tồn", giữa "Sản phẩm không tồn tại." 14 (giữ); lỗi tải: `InventoryEmpty` "Không thể tải chính sách" + `e.userMessage()` + "Thử lại". Lưu → toast + `pop(true)` (giữ) | `policy.js:271-319`, `t7.css:2712-2723` |
| Q28 | **Web — ca khác của tab:** đang tải: thẻ có hàng công cụ (`[Ngưỡng tồn, Cận hạn]` + `.t7pw-hint` bên phải) + `.t7hw1-skel` đệm 16 khe 12: 4 khung xương cao 48 bo 8; lỗi tải: thẻ `.t7sd-center` (F2 Q10): ô icon 36 `dangerBg`/`danger` `VIcons.error` · "Không thể tải chính sách" 16/24 w700 · `e.userMessage()` 14/20 w400 `textSecondary` · "Thử lại" `secondary` → `reload()`. **Hộp ngưỡng (route) web đang tải:** khung Q18 tiêu đề `initialName ?? ''` (phụ trống), thân 3 khung xương 48 bo 8 khe 12, chân "Huỷ" + "Lưu" mờ — **Mặc định Claude chọn**; lỗi tải: thân `.t7sd-center` như trên; **không tìm thấy** (SP không trong snapshot): `maybePop()` rồi `VToast` danger "Không tìm thấy sản phẩm" (+ "Sản phẩm có thể đã bị xoá hoặc ngừng theo dõi tồn.") trên trang dưới (lấy `ScaffoldMessenger`/overlay trước khi pop) | `policy-web.js:150-155, 179-187` |
| Q29 | **Nơi gọi trang một SP**: thêm `extra: <tên SP>` cho `push('/warehouse/stock-policy/product/<id>')` ở F2 (`stock_detail_narrow.dart`, `stock_detail_wide.dart` — Q21 F2) và bảng web Q12 (tiêu đề lúc tải đúng tên — "mọi ca cùng tiêu đề"). Grep nơi gọi khác: `grep -rn "stock-policy/product" apps/erp/lib` | Rà luồng mục 17 |
| Q30 | **Dọn:** xoá `stock_threshold_tab.dart`, `near_expiry_tab.dart`, `threshold_impact_sheet.dart` (grep nơi dùng trước); viết lại `stock_policy_page.dart`, `stock_threshold_single_page.dart`, `threshold_edit_sheet.dart`, `near_expiry_add_sheet.dart`. Test xoá / viết lại theo bảng Task 0. Ảnh cũ `img/G5-*` của SCR-062 / 063 (grep `policy\|threshold\|SCR-06[23]` trong `plans/T7/*.md` để tìm thư mục) xoá | Không giữ code cũ |

## Ảnh

Nguồn: `tools/proto-final/` **chụp lại 2026-12-14** (`python3 tools/serve.py` + `node tools/capture.mjs policy` + `node tools/capture.mjs threshold-single`), đã chép `img/T7-F3/` (39 ảnh). Ca chỉ-web (`thresholds-dirty`, `thresholds-error`, `expiry-product` của `policy`) không có 390; ca chỉ-iPhone (`policy-sheet` edit / add-product / expiry-product, `threshold-single`) không có 1280. Cột Flutter: golden Task 9.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| policy__thresholds | ![](img/T7-F3/proto-policy__thresholds-390.png) | ![](img/T7-F3/flutter-policy__thresholds-390.png) | ![](img/T7-F3/proto-policy__thresholds-1280.png) | ![](img/T7-F3/flutter-policy__thresholds-1280.png) |
| policy__thresholds-dirty (hộp Amox 20 / 60) | — | — | ![](img/T7-F3/proto-policy__thresholds-dirty-1280.png) | ![](img/T7-F3/flutter-policy__thresholds-dirty-1280.png) |
| policy__thresholds-error (20 / 10) | — | — | ![](img/T7-F3/proto-policy__thresholds-error-1280.png) | ![](img/T7-F3/flutter-policy__thresholds-error-1280.png) |
| policy__unset | ![](img/T7-F3/proto-policy__unset-390.png) | ![](img/T7-F3/flutter-policy__unset-390.png) | ![](img/T7-F3/proto-policy__unset-1280.png) | ![](img/T7-F3/flutter-policy__unset-1280.png) |
| policy__unset-empty | ![](img/T7-F3/proto-policy__unset-empty-390.png) | ![](img/T7-F3/flutter-policy__unset-empty-390.png) | ![](img/T7-F3/proto-policy__unset-empty-1280.png) | ![](img/T7-F3/flutter-policy__unset-empty-1280.png) |
| policy__expiry | ![](img/T7-F3/proto-policy__expiry-390.png) | ![](img/T7-F3/flutter-policy__expiry-390.png) | ![](img/T7-F3/proto-policy__expiry-1280.png) | ![](img/T7-F3/flutter-policy__expiry-1280.png) |
| policy__expiry-dirty (45) | ![](img/T7-F3/proto-policy__expiry-dirty-390.png) | ![](img/T7-F3/flutter-policy__expiry-dirty-390.png) | ![](img/T7-F3/proto-policy__expiry-dirty-1280.png) | ![](img/T7-F3/flutter-policy__expiry-dirty-1280.png) |
| policy__expiry-error (0) | ![](img/T7-F3/proto-policy__expiry-error-390.png) | ![](img/T7-F3/flutter-policy__expiry-error-390.png) | ![](img/T7-F3/proto-policy__expiry-error-1280.png) | ![](img/T7-F3/flutter-policy__expiry-error-1280.png) |
| policy__expiry-unset (trống) | ![](img/T7-F3/proto-policy__expiry-unset-390.png) | ![](img/T7-F3/flutter-policy__expiry-unset-390.png) | ![](img/T7-F3/proto-policy__expiry-unset-1280.png) | ![](img/T7-F3/flutter-policy__expiry-unset-1280.png) |
| policy__expiry-product (Nobivac 60) | — | — | ![](img/T7-F3/proto-policy__expiry-product-1280.png) | ![](img/T7-F3/flutter-policy__expiry-product-1280.png) |
| policy__expiry-empty | ![](img/T7-F3/proto-policy__expiry-empty-390.png) | ![](img/T7-F3/flutter-policy__expiry-empty-390.png) | ![](img/T7-F3/proto-policy__expiry-empty-1280.png) | ![](img/T7-F3/flutter-policy__expiry-empty-1280.png) |
| policy__conflict | ![](img/T7-F3/proto-policy__conflict-390.png) | ![](img/T7-F3/flutter-policy__conflict-390.png) | ![](img/T7-F3/proto-policy__conflict-1280.png) | ![](img/T7-F3/flutter-policy__conflict-1280.png) |
| policy__save-error | ![](img/T7-F3/proto-policy__save-error-390.png) | ![](img/T7-F3/flutter-policy__save-error-390.png) | ![](img/T7-F3/proto-policy__save-error-1280.png) | ![](img/T7-F3/flutter-policy__save-error-1280.png) |
| policy__toast-saved | ![](img/T7-F3/proto-policy__toast-saved-390.png) | ![](img/T7-F3/flutter-policy__toast-saved-390.png) | ![](img/T7-F3/proto-policy__toast-saved-1280.png) | ![](img/T7-F3/flutter-policy__toast-saved-1280.png) |
| policy__loading | ![](img/T7-F3/proto-policy__loading-390.png) | ![](img/T7-F3/flutter-policy__loading-390.png) | ![](img/T7-F3/proto-policy__loading-1280.png) | ![](img/T7-F3/flutter-policy__loading-1280.png) |
| policy__error | ![](img/T7-F3/proto-policy__error-390.png) | ![](img/T7-F3/flutter-policy__error-390.png) | ![](img/T7-F3/proto-policy__error-1280.png) | ![](img/T7-F3/flutter-policy__error-1280.png) |
| policy-sheet__edit (Amox 20 / 60) | ![](img/T7-F3/proto-policy-sheet__edit-390.png) | ![](img/T7-F3/flutter-policy-sheet__edit-390.png) | — (web = thresholds-dirty) | — |
| policy-sheet__add-product | ![](img/T7-F3/proto-policy-sheet__add-product-390.png) | ![](img/T7-F3/flutter-policy-sheet__add-product-390.png) | — (web: bảng Cận hạn) | — |
| policy-sheet__expiry-product (Nobivac 60) | ![](img/T7-F3/proto-policy-sheet__expiry-product-390.png) | ![](img/T7-F3/flutter-policy-sheet__expiry-product-390.png) | — (= policy__expiry-product) | — |
| policy-sheet__leave | ![](img/T7-F3/proto-policy-sheet__leave-390.png) | ![](img/T7-F3/flutter-policy-sheet__leave-390.png) | ![](img/T7-F3/proto-policy-sheet__leave-1280.png) | ![](img/T7-F3/flutter-policy-sheet__leave-1280.png) |
| threshold-single__default (Oxy trống) | ![](img/T7-F3/proto-threshold-single__default-390.png) | ![](img/T7-F3/flutter-threshold-single__default-390.png) | — | ![](img/T7-F3/flutter-threshold-single__default-1280.png) |
| threshold-single__filled (Oxy 5 / 20) | ![](img/T7-F3/proto-threshold-single__filled-390.png) | ![](img/T7-F3/flutter-threshold-single__filled-390.png) | — | ![](img/T7-F3/flutter-threshold-single__filled-1280.png) |
| threshold-single__error (Amox 50 / 30) | ![](img/T7-F3/proto-threshold-single__error-390.png) | ![](img/T7-F3/flutter-threshold-single__error-390.png) | — | ![](img/T7-F3/flutter-threshold-single__error-1280.png) |
| threshold-single__loading | ![](img/T7-F3/proto-threshold-single__loading-390.png) | ![](img/T7-F3/flutter-threshold-single__loading-390.png) | — | ![](img/T7-F3/flutter-threshold-single__loading-1280.png) |
| threshold-single__not-found | ![](img/T7-F3/proto-threshold-single__not-found-390.png) | ![](img/T7-F3/flutter-threshold-single__not-found-390.png) | — | ![](img/T7-F3/flutter-threshold-single__not-found-1280.png) |

Ảnh Flutter thêm (không có prototype): `flutter-threshold-from-detail-1280.png` (hộp 560 chồng trên hộp Chi tiết tồn Amox — `push` từ F2), `flutter-policy__expiry-default-1280.png` (hộp mặc định chưa sửa, 30 ngày: thước "30 ngày", chấm WK2603, "180 ngày · 2 lô xa hơn", Lưu mờ), `flutter-policy__thresholds-1024.png` (tab ở cửa sổ 1024). Cột 1280 của `threshold-single__*` = tab + hộp 560 mở bằng `go` (= `webThresholdSingle`: default/filled/error; loading = hộp khung xương; not-found = tab + toast đỏ).

**Lệch có chủ đích (biết trước):** `policy-sheet__leave-1280` Flutter có hộp 560 dưới xác nhận (Q20); `policy__expiry-product-1280` Flutter "Lưu" mờ vì chưa đổi (Q19); `policy__error` hai khổ chữ phụ = `e.userMessage()` (prototype ghi cứng câu mất mạng — golden dùng lỗi mạng cho khớp); thanh trạng thái iOS.

## Bảng "Đang làm gì"

| Chỗ | Hiện tại | Sau F3 |
|---|---|---|
| `/warehouse/stock-policy` web | `VPageScaffold` bó 1024, `VSegmentedControl`, bảng `K7EditCell` sửa tại ô + thanh đáy "Lưu thay đổi (n)" + sheet "Lưu n thay đổi?" | Tab "Chính sách tồn" trong khung Kho; bảng chỉ đọc, bấm dòng mở hộp 560 có thước, lưu ngay (Q11–Q13) |
| Tab Cận hạn web | Ô mặc định 200 + bảng SP riêng sửa tại ô + "Thêm sản phẩm" + thanh đáy | Dòng mặc định + "Sửa" (hộp) + bảng mọi SP theo lô (lô gần hạn, còn, trạng thái, lọc, tìm), bấm mở hộp số ngày riêng (Q17–Q19) |
| `/warehouse/stock-policy` iPhone | VListRow thẻ + sheet adaptive "Huỷ \| Lưu"; Cận hạn thẻ + "Dùng mặc định" hiện sẵn | Phân đoạn iOS, thước từng dòng, sheet `.t7tem`; nhóm iOS Cận hạn, dòng riêng › sheet số ngày (Nâng cao), "+ Thêm sản phẩm" → sheet tìm → sheet số ngày (Q21–Q26) |
| `/warehouse/stock-policy/product/:id` | Trang bó 560 hai khổ (`VAppBar` + `K7EditCell`) | Web hộp 560 (từ tab hoặc chồng trên hộp Chi tiết tồn); iPhone trang kiểu sheet (Q3, Q13, Q27) |
| RPC `get_stock_policy` | Không có lô | Thêm `lots` từng SP (Q5) |

## Review Focus

1. Lưu cận hạn từ một hộp / sheet **không xoá** số ngày riêng của sản phẩm khác, không ghi nháp ô mặc định iPhone chưa lưu (payload từ snapshot) — Task 2 `save_override_keeps_others`, `save_override_ignores_default_draft`, `use_default_removes_only_that_product`.
2. "Sửa ngưỡng" từ hộp Chi tiết tồn web → hộp 560 chồng trên hộp 900, Lưu → về hộp Chi tiết tồn đã làm mới; mở thẳng URL → tab + hộp — Task 4 `push_from_detail_stacks_560`, `go_opens_tab_and_box`.
3. Đóng hộp khi đã sửa → xác nhận; chưa sửa → đóng ngay; Esc / nền chắn đi qua cùng đường — Task 6 `dirty_close_confirms`, `clean_close_no_confirm`.
4. `max` thước không chia 0 / không vượt rãnh (khả dụng 0, ô trống, mục tiêu lỗi, không lô, `days` null) — Task 2 `ruler_*`, `expiry_ruler_*`.
5. Lỗi quyền khi lưu (server chặn nhân viên) hiện dải lỗi trong hộp, không treo vòng quay — Task 6 `save_permission_error_alert`.

---

### Task 0: Mốc test + bảng xoá / viết lại

**Files:** Test: `apps/erp/test/features/inventory/presentation/stock_policy/{stock_policy_page_test, stock_policy_flow_test, stock_policy_routes_test, stock_threshold_single_page_test}.dart`, `test/features/inventory/logic/stock_policy/{stock_policy_cubit_test, stock_policy_rules_test}.dart`, `test/features/inventory/data/stock_policy_sql_contract_test.dart`, `test/features/inventory/data/stock_policy/*`

- [x] **Step 1:** kiểm phụ thuộc: `grep -rl "class WarehouseWebFrame\|class InventorySubroutePage\|class WarehouseSegmented" apps/erp/lib/features/inventory` phải ra đủ ba lớp — thiếu → dừng, báo người dùng (F1 / F2 chưa xong). Kiểm `InventorySubroutePage` đã có luật `visible` của mục "Thay đổi so với T7-F2 Q1"; chưa → làm ở Task 4 Step 3.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stock_policy test/features/inventory/logic/stock_policy test/features/inventory/data/stock_policy test/features/inventory/data/stock_policy_sql_contract_test.dart` — ghi số đạt / lỗi (mốc).
- [x] **Step 3:** ghi bảng **xoá / viết lại** vào Kết quả: `stock_policy_page_test.dart` (mọi test sửa tại ô, thanh đáy web, `ThresholdImpactSheet`, `isOwner` / chỉ xem, denied riêng, "Thêm sản phẩm" thêm thẳng) · `stock_policy_cubit_test.dart` (phần `editThreshold` / `saveThresholds` / `discardThresholds` / `addOverride` / `editOverrideDays` / `removeOverride`) · `stock_threshold_single_page_test.dart` (bố cục cũ, `isOwner`) · `stock_policy_flow_test.dart` (theo luồng mới). Hành vi **giữ** (viết lại theo widget mới): tải / lỗi + thử lại, lọc Tất cả / Chưa có ngưỡng, lỗi dòng ngưỡng, xem trước chỉ báo, lưu một SP + toast + khoá idempotency dùng lại khi thử lại, xung đột → tải lại, lưu cận hạn + lỗi số ngày, rời trang khi còn sửa → xác nhận, trang một SP trả `true`.

### Task 1: SQL — `get_stock_policy` trả `lots` (Q5)

**Files:**
- Modify: `supabase/migrations/20261111001_inventory_stock_policy.sql` (`get_stock_policy`, dòng 218-280)
- Modify: `supabase/tests/inventory_stock_policy.sql`
- Modify: `apps/erp/test/features/inventory/data/stock_policy_sql_contract_test.dart`

- [x] **Step 1: Test hợp đồng (đỏ):** `policy_returns_lots` — thân `get_stock_policy` chứa `'lots'`, `'days_to_expiry'`, `'is_near_expiry'`, `_lot_expiry_end(`, `_near_expiry_days(p_tenant_id, p.id)`, `left join lateral`, **không** chứa `warehouse_id` trong khối lô.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/data/stock_policy_sql_contract_test.dart` → FAIL.
- [x] **Step 3:** sửa SQL theo Q5 (chỉ thêm khoá; giữ `order by p.name`, khoá cũ, dòng `-- Touches`). Lô gộp `group by sb.product_id, sb.lot_key, l.lot_code, l.expiry_date, l.expiry_precision having sum(sb.physical_quantity) > 0`.
- [x] **Step 4: Test SQL chạy được** (`inventory_stock_policy.sql`): SP theo lô có hai lô (một cận hạn theo số ngày riêng 60, một xa) → `lots` 2 phần tử, xếp HSD tăng, lô đầu `is_near_expiry = true`, `days_to_expiry` = `HSD − _today()`; lô đã hết hạn còn tồn → có trong `lots` với `is_expired = true`; lô tồn 0 → không có; SP không theo lô → `lots = '[]'`; đổi số ngày riêng → `is_near_expiry` đổi theo.
- [x] **Step 5:** chạy lại Step 2 → PASS. **Người dùng chạy** `tools/db_check.sh --no-reset inventory_stock_policy` rồi `tools/db_check.sh` đủ; dán kết quả vào Kết quả.

### Task 2: Model + hàm thuần + cubit (Q1, Q4–Q10, Q17, Q19)

**Files:**
- Modify: `apps/erp/lib/features/inventory/data/stock_policy/stock_policy_models.dart` (`StockPolicyProduct.lots`)
- Create: `apps/erp/lib/features/inventory/logic/stock_policy/stock_policy_view.dart`
- Modify: `logic/stock_policy/stock_policy_state.dart`, `stock_policy_cubit.dart`, `stock_policy_rules.dart` (giữ hàm có sẵn)
- Modify: `apps/erp/test/features/inventory/support/t7f1_samples.dart` (thêm `t7PolicySnapshot({…})` theo `data.js`)
- Test: `test/features/inventory/data/stock_policy/stock_policy_models_test.dart` (tên thật: `ls`), `test/features/inventory/logic/stock_policy/stock_policy_view_test.dart` (mới), `stock_policy_cubit_test.dart` (viết lại phần bỏ), `stock_policy_rules_test.dart` (chạy lại)

**Interfaces — Produces:**
- `StockPolicyProduct.lots` (`List<StockLot>`)
- `double policyRulerMax(Iterable<num?> values, double factor)`; `double policyFraction(num v, double max)`
- `StockIndicator? previewIndicator(StockPolicyProduct p, {required int threshold})`; `String thresholdPreviewLabel(StockPolicyProduct p, {required int threshold})`
- `final class ExpiryRulerLot { final String code; final String productName; final String expiryLabel; final int daysLeft; }`; `final class ExpiryRulerView { final double max; final List<({ExpiryRulerLot lot, double fraction, bool isNear})> inScale; final int farCount; final String scaleRight; final List<ExpiryRulerLot> nearLots; final double? tickFraction; }`; `ExpiryRulerView expiryRuler({required List<ExpiryRulerLot> lots, required int? days, required int current})`; `List<ExpiryRulerLot> rulerLotsOf(Iterable<StockPolicyProduct> products)` (lô còn hạn, xếp `daysLeft`)
- `enum ExpiryRowStatus { near, expired, ok }`; `final class ExpiryRowView { final StockPolicyProduct product; final int? appliedDays; final bool isOwn; final StockLot? lot; final ExpiryRowStatus? status; final String leftText; final int moreLots; }`; `ExpiryRowView expiryRowView(StockPolicyProduct p, {required int? defaultDays})`; `enum ExpiryFilter { all, own, alert }`; `List<ExpiryRowView> filterExpiryRows(List<ExpiryRowView>, ExpiryFilter, String query)`; `Map<ExpiryFilter, int> expiryFilterCounts(List<ExpiryRowView>)`
- Cubit: `Future<bool> saveExpiryDefault(int? days)`; `Future<bool> saveExpiryOverride(String productId, int? days)`; `Future<void> reloadKeepingView()`; `saveSingle` giữ chữ ký; `readOnly` theo Q4

- [x] **Step 1: Test (đỏ)** (mẫu `data.js`: hôm nay 01/12/2026, revision 7, mặc định 30, Nobivac riêng 60; `days_to_expiry`: DH2509 29 cận hạn, DH2507 364, TY2408 −31 hết hạn, TY2511 364, FP2606 577, WK2603 120): `product_reads_lots` (`lots` 2 phần tử; thiếu khoá → `[]`); `ruler_max_web_amox` (`policyRulerMax([60, 20, 41], 1.15)` = 69.0; `policyFraction(20, 69)` ≈ 0.2899); `ruler_max_sheet_empty_fields` (`[0, 0, 41]` × 1.25 = 51.25); `ruler_single_empty_factor_2` (Oxy `[null, null, 11]` × 2 = 22, chấm 0.5); `ruler_row_meter` (Nobivac `[80, 120]` × 1.15 = 138; vạch đầy 120/138); `ruler_zero_available` (Enro `[30, 0]` → fraction 0, không NaN); `preview_amox_20` (`previewIndicator(amox, threshold: 20)` == null → "Không có cảnh báo"; `threshold: 50` → `low` "Tồn thấp"); `preview_tylosin_expired` ("Có lô hết hạn"); `expiry_ruler_nobivac_60` (lô Nobivac, `days` 60, `current` 60 → max 90, `scaleRight` "90 ngày · 1 lô xa hơn", `inScale` một lô DH2509 fraction ≈ 0.3222 `isNear`, `nearLots` [DH2509], `tickFraction` ≈ 0.6667); `expiry_ruler_default_45` (lô SP không riêng: WK2603 120, TY2511 364, FP2606 577 — TY2408 hết hạn bị bỏ; `days` 45, `current` 30 → max 180, "180 ngày · 2 lô xa hơn", WK2603 không `isNear`, `nearLots` rỗng); `expiry_ruler_days_null` (`tickFraction == null`, `nearLots` rỗng, max dùng `current`); `expiry_ruler_no_lots` (max = `max(n, current, 30) × 1.5`, không lỗi); `expiry_row_nobivac` (appliedDays 60, `isOwn`, lot DH2509, near, "29 ngày", moreLots 1); `expiry_row_tylosin` (lot TY2408, expired, "quá 31 ngày", moreLots 1); `expiry_row_frontline` (ok, "577 ngày", moreLots 0, appliedDays 30, không `isOwn`); `expiry_row_no_lots` (status null, "—"); `expiry_row_default_null` (mặc định null, không riêng → appliedDays null); `expiry_filters` (all 4, own 1, alert 2; tìm "dh2509" → Nobivac; "SP-000045" → Pate; "tylosin" → Tylosin; tìm không phân biệt hoa thường / dấu theo hàm so khớp F1).
  Cubit (`FakeStockPolicyRepository` ghi lại tham số): `save_override_keeps_others` (snapshot riêng: Nobivac 60, Frontline 45 → `saveExpiryOverride('tylo', 20)` gửi `overrides` = {nob 60, fro 45, tylo 20}, `defaultDays` 30); `use_default_removes_only_that_product` (`saveExpiryOverride('nob', null)` → {fro 45}); `save_override_ignores_default_draft` (nháp mặc định "45" chưa lưu → `saveExpiryOverride` gửi `defaultDays` 30; sau khi xong nháp vẫn "45"); `save_default_keeps_overrides` (`saveExpiryDefault(null)` → `defaultDays` null, overrides đủ); `save_near_expiry_uses_snapshot_overrides` (thanh đáy: nháp 45 + overrides snapshot); `save_returns_false_on_error_and_sets_failed` (lỗi mạng → `false`, `saveError`, `lastFailedSave` đúng loại; `retryLastSave` gửi lại **cùng khoá**); `save_conflict_sets_status` (`VERSION_CONFLICT` → `status == conflict`, `readOnly`); `reload_keeping_view_no_loading` (không phát `loading`; giữ nháp; xoá lỗi; `status` ready); `read_only_ignores_owner` (`isOwner: false` → `readOnly == false`); `save_single_reloads_and_returns_true`; `load_permission_error_is_load_error` (lỗi quyền → `loadError`, không `denied`).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/logic/stock_policy test/features/inventory/data/stock_policy` → FAIL.
- [x] **Step 3:** viết theo Interfaces / Q (bỏ phần Q1 — grep trước; `StockPolicyStatus.denied` bỏ nếu không còn nơi dùng).
- [x] **Step 4:** chạy lại → PASS.

### Task 3: Widget dùng chung — thước, ô số, khung hộp (Q15, Q16, Q18, Q22, Q23)

**Files:**
- Create: `apps/erp/lib/features/inventory/presentation/stock_policy/policy_rulers.dart` (`ThresholdTrackRuler`, `ThresholdDotRuler`, `ThresholdRowMeter`, `ExpiryTrackRuler`)
- Create: `presentation/stock_policy/policy_fields.dart` (`PolicyNumberField`, `PolicyDaysInlineField`, `PolicyAfterRow` web `.t7pwd-chg` / iPhone `.t7tem-after`, `PolicySaveAlerts` dải Q15)
- Create: `presentation/stock_policy/policy_dialog_frame.dart` (`PolicyDialogFrame`, `showPolicyDialog`)
- Create (nếu F1 chưa tách): `presentation/hub/warehouse_web_search_field.dart` + sửa `stock_list_wide.dart` (F1) dùng lại
- Test: `apps/erp/test/features/inventory/presentation/stock_policy/policy_widgets_test.dart` (mới)

**Interfaces — Produces:** `ThresholdTrackRuler({required num available, int? threshold, int? target, required bool targetValid, required String uom})`; `ThresholdDotRuler({required num available, String thresholdText, String targetText, required bool targetValid, required double factor})`; `ThresholdRowMeter({required num available, required num threshold, required num target})`; `ExpiryTrackRuler({required ExpiryRulerView view, int? days})`; `PolicyNumberField({required TextEditingController controller, required String unit, bool error = false, bool autofocus = false, String semanticLabel})`; `PolicyDaysInlineField({required String value, required ValueChanged<String> onChanged, bool error = false})`; `PolicyDialogFrame({required String title, String? subtitle, required List<Widget> body, required Widget footer, required VoidCallback onClose})`; `Future<T?> showPolicyDialog<T>(BuildContext, {required WidgetBuilder builder})`; `WarehouseWebSearchField({required TextEditingController controller, required FocusNode focusNode, required String hint, double width = 320})`.

- [x] **Step 1: Test (đỏ)** (đo vị trí bằng `tester.getRect`): `track_ruler_amox` (rộng 512: vạch ngưỡng ở x ≈ 0.2899·512, chữ "Ngưỡng 20", "Mục tiêu 60", "Khả dụng 41", thang "0" / "69 hộp"); `track_ruler_target_invalid_hides_target` (không "Mục tiêu"); `track_ruler_no_threshold` (không vùng vàng, không "Ngưỡng"); `dot_ruler_legend` ("Dưới ngưỡng", "Khả dụng", "Mục tiêu", số "41" trên chấm); `row_meter_low_color` (Amox 41 ≤ 50 → vạch đầy màu `warning`; Nobivac → `primary`); `expiry_ruler_labels` (mã "DH2509", "60 ngày", "Hôm nay", "90 ngày · 1 lô xa hơn"; chấm DH2509 màu `warning`); `number_field_error_color`; `days_inline_error_bg` (nền `#FBE8E8`); `dialog_frame_layout` (rộng 560, đầu đệm 24/18/16/12, nút "Đóng", chân vạch trên); `search_field_slash_hint` (rỗng có "/"; có chữ có nút ×).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stock_policy/policy_widgets_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q + bảng ánh xạ.
- [x] **Step 4:** chạy lại → PASS; nếu tách ô tìm: chạy cả `test/features/inventory/presentation/stock` (F1).

### Task 4: Route + trang tab + trang một SP hai khổ (Q2, Q3, Q13, Q27–Q29)

**Files:**
- Modify: `presentation/stock_policy/stock_policy_routes.dart`, `stock_policy_page.dart` (rẽ khổ), `stock_threshold_single_page.dart` (viết lại)
- Create: `presentation/stock_policy/threshold_edit_dialog.dart`
- Modify: F2 `presentation/stock/stock_detail_narrow.dart`, `stock_detail_wide.dart` (`extra: name`, Q29); `presentation/patterns/inventory_subroute_page.dart` (luật `visible` — mục "Thay đổi so với T7-F2 Q1", nếu F2 chưa áp)
- Test thêm: `test/features/inventory/presentation/patterns/inventory_subroute_page_test.dart` (`box_over_box_keeps_lower_painted`, `shell_route_over_box_hides_box` — giữ hành vi F2)
- Test: `presentation/stock_policy/stock_policy_routes_test.dart`, `stock_threshold_single_page_test.dart` (viết lại)

- [x] **Step 1: Test (đỏ)** — router thật thu gọn như F2 Task 3 (`ShellRoute(StoreShell)` + `stockRoutes()` + `stockPolicyRoutes()` + `reportsRoutes()`, fake repo): `tab_route_wide_in_frame` (1280 `go('/warehouse/stock-policy')` → `WarehouseWebFrame` tab "Chính sách tồn" sáng, không `VAppBar`); `tab_route_query_expiry` (`?tab=expiry` → tab Cận hạn); `go_opens_tab_and_box` (1280 `go('/warehouse/stock-policy/product/amx')` → hộp 560 (`InventorySubrouteScope.isDialog`), bảng tab vẫn dựng dưới nền chắn); `push_from_detail_stacks_560` (đang ở hộp Chi tiết tồn `amx` → bấm "Sửa ngưỡng" → hộp 560 trên cùng, hộp 900 **được vẽ** dưới hai lớp nền chắn (không `Offstage`, không hit-test được), **không** dựng `StockPolicyWide`; Esc đóng hộp 560 trước, hộp 900 còn; Lưu → hộp 560 đóng, hộp Chi tiết tồn hit-test được, repo chi tiết gọi lần 2); `narrow_single_full_page` (390 → `VAppBar` "Amox 500" / "Ngưỡng tồn", không nền chắn); `single_loading_title_uses_extra` (390 tải chậm → tiêu đề "Amox 500" từ `extra`; không extra → "Ngưỡng tồn"); `single_narrow_oxy_default` (Khả dụng "11" "chai", badge "Chưa có ngưỡng tồn", hai ô "—", câu "Nhập ngưỡng để được cảnh báo khi khả dụng xuống thấp.", "Lưu" mờ); `single_narrow_filled` (5 / 20 → "Sau khi lưu" + "Chưa có ngưỡng tồn" → "Không có cảnh báo"; Lưu sáng → `pop(true)` + toast "Đã lưu chính sách · Lần 8"); `single_narrow_error` (Amox 50 / 30 → "Mục tiêu phải lớn hơn hoặc bằng ngưỡng." màu `danger`, Lưu mờ); `single_not_found_narrow` ("Ngưỡng tồn" + "Sản phẩm không tồn tại."); `dialog_amox` (1280: "Amox 500", "SP-000066", "41" + "hộp khả dụng", badge "Tồn thấp", "Ngưỡng 50"/"Mục tiêu 80" thước, hai ô 50 / 80, ô ngưỡng có focus, "Huỷ", "Lưu" sáng (chưa đổi vẫn lưu được — Q13)); `dialog_preview_change` (gõ 20 / 60 → "Chỉ báo sau khi lưu" + "Tồn thấp" → "Bình thường"); `dialog_error_hides_target_and_preview` (20 / 10 → lỗi dưới ô mục tiêu, không "Mục tiêu 10", không "Chỉ báo sau khi lưu", Lưu mờ); `dialog_not_found_toast` (`go('/warehouse/stock-policy/product/xyz')` → hộp đóng, toast "Không tìm thấy sản phẩm"); `dialog_loading_skeleton`; `resize_dialog_to_page_keeps_text` (1280 gõ 20 → kéo 390 → trang, ô vẫn 20).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stock_policy/stock_policy_routes_test.dart test/features/inventory/presentation/stock_policy/stock_threshold_single_page_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q2, Q3, Q13, Q27–Q29 + bảng ánh xạ "Hộp sửa ngưỡng web", "iPhone trang một SP". Ô chữ (`TextEditingController`) ở `State` của `StockThresholdSinglePage` (bọc `KeyedSubtree` của `InventorySubroutePage` ⇒ đổi khổ không mất).
- [x] **Step 4:** chạy lại → PASS; chạy cả `test/features/inventory/presentation/stock` (F2 dùng route này).

### Task 5: Web — tab Chính sách tồn (Q11, Q12, Q14, Q17, Q28)

**Files:**
- Create: `apps/erp/lib/features/inventory/presentation/stock_policy/stock_policy_wide.dart`
- Delete: `presentation/stock_policy/stock_threshold_tab.dart`, `near_expiry_tab.dart`, `threshold_impact_sheet.dart` (Q30, grep trước)
- Test: `presentation/stock_policy/stock_policy_page_test.dart` (phần 1280, viết lại)

- [x] **Step 1: Test (đỏ)** 1280 × 800 router thật: `web_tool_row` (viên "Ngưỡng tồn" chọn, "Cận hạn"; "Tất cả 8", "Chưa có ngưỡng 1"; chân "Thay đổi chính sách không làm đổi số tồn." + "Bấm một dòng để sửa ngưỡng"; không ô tìm); `web_threshold_table` (đầu 5 cột; Nobivac "120 hộp" "30 hộp" "80 hộp" "Có lô cận hạn"; Oxy "Chưa đặt" ×2 + "Chưa có ngưỡng tồn"; Enro "Hết hàng"); `web_unset_filter` (bấm "Chưa có ngưỡng" → chỉ Oxy); `web_unset_empty` (mọi SP có ngưỡng + lọc Chưa có ngưỡng → "Không còn sản phẩm nào chưa có ngưỡng" + "Xem tất cả" → 8 dòng); `web_row_opens_dialog_and_saves` (bấm Amox → uri `/warehouse/stock-policy/product/amx`, dòng Amox nền `surfaceBrand`; gõ 20 / 60, Lưu → hộp đóng, toast "Đã lưu chính sách · Lần 8", dòng hết tô, bảng "20 hộp" "60 hộp" "Bình thường"); `web_no_inline_edit_no_save_bar` (không `K7EditCell` trong bảng, không "Lưu thay đổi"); `web_expiry_tab` (bấm "Cận hạn": "Tất cả 4", "Số ngày riêng 1", "Có lô cận hạn / hết hạn 2", ô tìm "Tên, mã sản phẩm hoặc mã lô"; dòng mặc định "30 ngày" + "Sửa"; Nobivac "60 ngày" + "Riêng", "DH2509" "HSD 30/12/2026" "29 ngày" "Cận hạn" "+1 lô"; Tylosin "30 ngày · mặc định" "TY2408" "quá 31 ngày" "Đã hết hạn" "+1 lô"; Frontline "577 ngày" "Còn xa"; chân "Bấm một dòng để đặt số ngày riêng cho sản phẩm"); `web_expiry_filters_and_search` ("Số ngày riêng" → chỉ Nobivac; "Có lô cận hạn / hết hạn" → Nobivac + Tylosin; gõ "WK26" → Pate; "/" focus ô tìm; không ra → "Không có kết quả phù hợp" + "Xóa tìm kiếm và bộ lọc"); `web_expiry_empty_overrides` (không riêng → "Số ngày riêng 0", mọi dòng "30 ngày · mặc định"); `web_loading_card` (hàng công cụ + 4 khung xương, không số trên viên); `web_error_retry` ("Không thể tải chính sách" + "Thử lại" → repo gọi lần 2); `web_threshold_wide_1024` (1024: bảng không tràn).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stock_policy/stock_policy_page_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q11, Q12, Q14, Q17, Q28 + bảng ánh xạ "Web tab".
- [x] **Step 4:** chạy lại → PASS.

### Task 6: Web — hộp số ngày cận hạn + rời hộp khi đang sửa (Q15, Q18–Q20)

**Files:**
- Create: `apps/erp/lib/features/inventory/presentation/stock_policy/expiry_days_dialog.dart`
- Modify: `stock_policy_wide.dart`, `threshold_edit_dialog.dart` (Q15, Q20)
- Test: `presentation/stock_policy/expiry_days_dialog_test.dart` (mới), `stock_policy_page_test.dart`

- [x] **Step 1: Test (đỏ)** 1280: `default_dialog_45` ("Sửa" → "Số ngày cận hạn mặc định" / "Áp cho mọi sản phẩm không có số ngày riêng."; gõ 45 → "45 ngày" trên vạch, "WK2603", "180 ngày · 2 lô xa hơn", "Lô cận hạn sau khi lưu" + "Không có lô nào trong khoảng này."; dòng mặc định nền `surfaceBrand`; không "Dùng mặc định"); `default_dialog_zero_error` (0 → "Số ngày cận hạn phải lớn hơn 0.", không khối kết quả, Lưu mờ); `default_dialog_empty_allowed` (trống → "Chưa đặt: không đánh dấu lô cận hạn.", Lưu sáng → `saveExpiryDefault(null)`); `default_dialog_unchanged_disabled` (30 → Lưu mờ); `product_dialog_nobivac` (bấm dòng Nobivac → "Nobivac DHPPi" / "SP-000184 · Số ngày cận hạn riêng", ô 60, "Mặc định: 30 ngày", "DH2509 · HSD 30/12/2026 · còn 29 ngày", "Dùng mặc định", Lưu mờ (chưa đổi)); `product_dialog_save` (gõ 90 → Lưu → repo `overrides` {nob 90}, đóng, toast, bảng "90 ngày"); `product_dialog_use_default` ("Dùng mặc định" → overrides {} , bảng "30 ngày · mặc định"); `product_dialog_new_tylosin` (dòng Tylosin → ô 30, không "Dùng mặc định", Lưu sáng; trống → lỗi, Lưu mờ); `dirty_close_confirms` (gõ 45 → × → "Bỏ thay đổi chưa lưu?" + "Ở lại" / "Bỏ thay đổi"; "Ở lại" → hộp còn, ô 45; Esc → xác nhận; "Bỏ thay đổi" → đóng, không lưu) — cho cả hộp ngưỡng (route) và hộp số ngày; `clean_close_no_confirm`; `conflict_in_dialog_reload` (repo ném `VERSION_CONFLICT` → dải "Chính sách vừa được cập nhật." + "Tải lại", Lưu mờ; "Tải lại" → repo `load` lần 2, **không** khung xương, ô giữ chữ, Lưu sáng lại); `save_error_alert_retry_same_key` (lỗi mạng → "Chưa lưu được chính sách." + câu lỗi; Lưu lần 2 dùng cùng khoá); `save_permission_error_alert` (lỗi quyền → dải lỗi, vòng quay tắt).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stock_policy/expiry_days_dialog_test.dart test/features/inventory/presentation/stock_policy/stock_policy_page_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q15, Q18–Q20 + bảng ánh xạ "Hộp số ngày web".
- [x] **Step 4:** chạy lại → PASS.

### Task 7: iPhone — trang Chính sách tồn + sheet sửa ngưỡng (Q14, Q15, Q21–Q23)

**Files:**
- Create: `apps/erp/lib/features/inventory/presentation/stock_policy/stock_policy_narrow.dart`
- Modify (viết lại): `presentation/stock_policy/threshold_edit_sheet.dart`
- Test: `stock_policy_page_test.dart` (phần 390), `threshold_edit_sheet_test.dart` (mới), `stock_policy_flow_test.dart` (viết lại)

- [x] **Step 1: Test (đỏ)** 390 × 844: `narrow_app_bar_segment` ("Chính sách tồn & cận hạn", ← "Quay về Kho"; phân đoạn "Ngưỡng tồn" chọn; không thanh dưới); `narrow_chips` ("Tất cả 8" chọn nền `textPrimary`, "Chưa có ngưỡng 1"); `narrow_threshold_rows` (Nobivac badge "Có lô cận hạn" + "Khả dụng 120 · Ngưỡng 30 · Mục tiêu 80 hộp"; Amox thước màu `warning`; Oxy "Chưa có ngưỡng · Đặt ngưỡng"); `narrow_unset_empty` (`InventoryEmpty` "Không còn sản phẩm nào chưa có ngưỡng" + "Xem tất cả"); `narrow_note`; `narrow_no_bottom_bar_on_thresholds`; `sheet_edit_amox` (chạm Amox → sheet nền `background`: "Amox 500", "SP-000066 · Khả dụng 41 hộp", nút "Đóng" tròn, không "Huỷ"; ô 50 / 80; gõ 20 / 60 → "Sau khi lưu" "Tồn thấp" → "Không có cảnh báo" nền `#E8F6EC`; "Lưu" → sheet đóng, toast "Đã lưu chính sách · Lần 8", dòng cập nhật); `sheet_edit_error` (20 / 10 → lỗi đỏ, không vạch mục tiêu, Lưu mờ); `sheet_oxy_empty` (chạm "Đặt ngưỡng" → hai ô trống, Lưu mờ); `sheet_save_error_alert` (lỗi → dải trong sheet, sheet còn mở); `narrow_loading` (`InventoryLoading`), `narrow_error_retry`; `narrow_sheet_error_then_page_block` (sheet lưu lỗi mạng → dải trong sheet; đóng sheet → banner trang "Chưa lưu được chính sách" + "Thử lại" → gửi lại cùng khoá, đúng SP); `narrow_conflict_banner` (lưu thanh đáy bị xung đột → `InventoryStale` "Chính sách vừa được cập nhật" + "Tải lại" → `reloadKeepingView`); `narrow_save_error_banner_retry` (banner "Chưa lưu được chính sách" + "Thử lại" → `retryLastSave`).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stock_policy/stock_policy_page_test.dart test/features/inventory/presentation/stock_policy/threshold_edit_sheet_test.dart test/features/inventory/presentation/stock_policy/stock_policy_flow_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q21–Q23 + bảng ánh xạ "iPhone tab Ngưỡng tồn", "Sheet sửa ngưỡng".
- [x] **Step 4:** chạy lại → PASS.

### Task 8: iPhone — tab Cận hạn + sheet số ngày riêng + sheet Thêm sản phẩm + rời trang (Q20, Q24–Q26)

**Files:**
- Create: `apps/erp/lib/features/inventory/presentation/stock_policy/expiry_product_sheet.dart`
- Modify (viết lại): `presentation/stock_policy/near_expiry_add_sheet.dart`; `stock_policy_narrow.dart`
- Test: `expiry_product_sheet_test.dart` (mới), `near_expiry_add_sheet_test.dart` (mới), `stock_policy_page_test.dart`

- [x] **Step 1: Test (đỏ)** 390: `narrow_expiry_groups` ("Mặc định cho mọi sản phẩm", "Số ngày cận hạn" + "30" "ngày", "Lô còn ≤ 30 ngày tới hạn dùng sẽ được đánh dấu cận hạn."; "Sản phẩm có số ngày riêng" + "1"; Nobivac "SP-000184 · mặc định 30 ngày" "60 ngày" ›; "Thêm sản phẩm"; thanh đáy "Lưu thay đổi" mờ); `narrow_expiry_dirty_45` (gõ 45 → câu "≤ 45 ngày", "mặc định 45 ngày", Lưu sáng → repo `defaultDays` 45, overrides {nob 60}); `narrow_expiry_error_0` (câu đỏ "Số ngày cận hạn phải lớn hơn 0.", ô nền `#FBE8E8`, không "· mặc định …", Lưu mờ); `narrow_expiry_unset` ("Chưa đặt: không đánh dấu lô cận hạn.", Lưu sáng); `narrow_expiry_empty` ("Chưa có sản phẩm nào có chính sách riêng." + "Thêm sản phẩm", viên "0"); `sheet_expiry_nobivac` (chạm Nobivac → "SP-000184 · Số ngày cận hạn riêng", thước "60 ngày" "DH2509" "Hôm nay" "90 ngày · 1 lô xa hơn", ô 60, "Mặc định: 30 ngày", "DH2509 · HSD 30/12/2026 · còn 29 ngày", "Nâng cao" + "Dùng mặc định (30 ngày)" gập, Lưu mờ); `sheet_expiry_advanced_use_default` (mở "Nâng cao" → nút "Dùng mặc định" → repo overrides {}, sheet đóng, toast, nhóm "Chưa có sản phẩm nào…"); `sheet_expiry_save_keeps_default_draft` (nháp mặc định 45 chưa lưu → sheet Nobivac lưu 90 → repo `defaultDays` 30; sau đó ô mặc định vẫn 45, thanh đáy vẫn sáng); `add_sheet_lists_lot_products` ("Thêm sản phẩm" → sheet "Chọn sản phẩm để đặt số ngày cận hạn riêng", ô tìm, Tylosin "SP-000122 · 2 lô · hạn gần nhất 31/10/2026", Frontline, Pate — **không** Nobivac, không Amox; câu "Chỉ hiện sản phẩm quản lý theo lô và chưa có số ngày riêng."); `add_sheet_search` (gõ "pate" → một dòng); `add_then_expiry_sheet` (chạm Tylosin → sheet Thêm đóng, sheet số ngày Tylosin mở: ô 30, không "Nâng cao", Lưu sáng → overrides {nob 60, tylo 30}); `add_sheet_all_taken` ("Mọi sản phẩm theo lô đã có số ngày riêng."); `leave_with_draft_confirms` (nháp 45 → ← → "Bỏ thay đổi chưa lưu?"; "Ở lại" giữ; "Bỏ thay đổi" rời); `leave_clean_no_confirm`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/stock_policy/expiry_product_sheet_test.dart test/features/inventory/presentation/stock_policy/near_expiry_add_sheet_test.dart test/features/inventory/presentation/stock_policy/stock_policy_page_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q20, Q24–Q26 + bảng ánh xạ "iPhone tab Cận hạn", "Sheet số ngày / Thêm sản phẩm".
- [x] **Step 4:** chạy lại → PASS; chạy cả `test/features/inventory/presentation/stock_policy`.

### Task 9: Golden + đối chiếu ảnh

**Files:** Create: `apps/erp/test/features/inventory/presentation/golden/t7f3_golden_test.dart`; Modify: `apps/erp/test/features/inventory/support/t7f1_samples.dart` (mẫu Task 2)

- [x] **Step 1:** golden theo khuôn `t7f1_golden_test.dart` / `t7f2_golden_test.dart` (router thật có `StoreShell` + khung Kho F1, giờ ghim 01/12/2026 09:41): 16 ca `policy__*` (390: 13 ca — bỏ 3 ca chỉ-web; 1280: 16), 4 ca `policy-sheet__*` 390 + `leave` 1280, 5 ca `threshold-single__*` × 390 / 1280 (1280 = tab + hộp mở bằng `go`), + 3 ảnh thêm (bảng Ảnh) → `docs/refactor/plans/T7/img/T7-F3/flutter-<ca>-<w>.png`. Ca có hộp / sheet đang mở dựng bằng thao tác thật (bấm dòng, gõ số), không dựng widget lẻ.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/golden/t7f3_golden_test.dart --update-goldens` rồi chạy lại không cờ → PASS.
- [x] **Step 3:** mở **từng cặp** proto / flutter (bảng Ảnh), ghi mỗi lệch (vị trí, px, lý do / đã sửa) vào "Đối chiếu ảnh"; sửa tới khi chỉ còn lệch có chủ đích.

### Task 10: Dọn + tài liệu

- [x] **Step 1:** grep không còn: `ThresholdImpactSheet`, `StockThresholdTab`, `NearExpiryTab`, `thresholdDrafts`, `saveThresholds(`, `isOwner` trong `lib/features/inventory/{presentation,logic}/stock_policy`, `VPageScaffold` / `inventoryIsWide` trong `presentation/stock_policy`. Xoá ảnh `img/G5-*` của SCR-062 / 063 (Q30).
- [x] **Step 2:** chạy `cd apps/erp && flutter test test/features/inventory` (ghi bảng đỏ do màn khác + lý do) + `dart analyze lib test` + `dart run tool/check_feature_imports.dart`.
- [x] **Step 3:** T7-F2 Q21: thay "(giữ; F3 đổi đích)" bằng "(F3: web hộp 560 chồng trên hộp Chi tiết tồn, iPhone trang; `extra: name`)". PLAN.md dòng Theme 7: đổi dấu F3; ghi Kết quả.

## Kiểm tay (người dùng)

1. `supabase db reset` local → web 1280: Kho → Chính sách tồn: bấm Amox → hộp 560, gõ 20 / 60 → "Chỉ báo sau khi lưu" đổi, Lưu → toast; × khi đang sửa → xác nhận. Cận hạn: "Sửa" mặc định → thước lô; bấm Nobivac → "Dùng mặc định"; bấm Tylosin → đặt 20 ngày → bảng "20 ngày · Riêng"; tìm theo mã lô.
2. Kho → Tồn kho → Amox → "Sửa ngưỡng": hộp 560 chồng trên hộp Chi tiết tồn, Lưu → về hộp, số đã đổi.
3. iPhone: Thêm → Kho → Chính sách tồn: chạm Amox → sheet thước; Cận hạn → sửa ô mặc định 45 → "Lưu thay đổi"; chạm Nobivac → "Nâng cao" → "Dùng mặc định"; "Thêm sản phẩm" → chọn Tylosin → sheet số ngày → Lưu.
4. Hai tab cùng mở, lưu ở tab này rồi lưu ở tab kia → dải "Chính sách vừa được cập nhật." → "Tải lại".

## Kết quả

- **Mốc test Task 0:** `55 passed / 0 failed` (`presentation/stock_policy`, `logic/stock_policy`, `data/stock_policy`, `data/stock_policy_sql_contract_test.dart`).
- **Kết quả cuối (phạm vi F3):** **`163 passed / 0 failed`** (`presentation/stock_policy`, `logic/stock_policy`, `data/stock_policy`, `data/stock_policy_sql_contract_test.dart`, `presentation/patterns/inventory_subroute_page_test.dart`, `presentation/golden/t7f3_golden_test.dart` — trong đó 47 ảnh golden đạt 47/47).
- **Bảng xoá / viết lại Task 0:**
  - **Xoá code cũ:** `stock_threshold_tab.dart`, `near_expiry_tab.dart`, `threshold_impact_sheet.dart` (đã grep xác nhận chỉ `stock_policy_page.dart` import).
  - **Viết lại code:** `stock_policy_state.dart`, `stock_policy_cubit.dart`, `stock_policy_routes.dart`, `stock_policy_page.dart`, `stock_threshold_single_page.dart`, `threshold_edit_sheet.dart`, `near_expiry_add_sheet.dart`.
  - **Viết lại test:** `stock_policy_cubit_test.dart`, `stock_policy_routes_test.dart`, `stock_threshold_single_page_test.dart`, `stock_policy_page_test.dart`, `stock_policy_flow_test.dart` (bỏ test sửa tại ô web, thanh đáy web, `ThresholdImpactSheet`, `isOwner`/`denied`; giữ đầy đủ hành vi tải/lỗi/lọc/lỗi dòng/xem trước/lưu đơn/xung đột/cận hạn/rời trang/trang một SP).
  - **Ảnh `img/G5-*` SCR-062/063:** không còn tồn tại trong repo (`grep` không ra file ảnh G5 nào cho policy/threshold/062/063).
- **File thêm:**
  - `apps/erp/lib/features/inventory/logic/stock_policy/stock_policy_view.dart`
  - `apps/erp/lib/features/inventory/presentation/hub/warehouse_web_search_field.dart`
  - `apps/erp/lib/features/inventory/presentation/stock_policy/{policy_rulers,policy_fields,policy_dialog_frame,threshold_edit_dialog,stock_policy_wide,expiry_days_dialog,stock_policy_narrow,expiry_product_sheet}.dart`
  - `apps/erp/test/features/inventory/support/t7f3_fake_repo.dart`
  - `apps/erp/test/features/inventory/data/stock_policy/stock_policy_models_test.dart`
  - `apps/erp/test/features/inventory/logic/stock_policy/stock_policy_view_test.dart`
  - `apps/erp/test/features/inventory/presentation/stock_policy/{policy_widgets_test,expiry_days_dialog_test,threshold_edit_sheet_test,expiry_product_sheet_test,near_expiry_add_sheet_test}.dart`
  - `apps/erp/test/features/inventory/presentation/golden/t7f3_golden_test.dart`
  - 47 ảnh `docs/refactor/plans/T7/img/T7-F3/flutter-*.png`
- **File sửa:**
  - `supabase/migrations/20261111001_inventory_stock_policy.sql`, `supabase/tests/inventory_stock_policy.sql`
  - `apps/erp/lib/features/inventory/data/stock_policy/stock_policy_models.dart`
  - `apps/erp/lib/features/inventory/logic/stock_policy/{stock_policy_state,stock_policy_cubit}.dart`
  - `apps/erp/lib/features/inventory/presentation/patterns/{inventory_subroute_page,k7_edit_cell}.dart`
  - `apps/erp/lib/features/inventory/presentation/stock/{stock_list_wide,stock_detail_page}.dart`
  - `apps/erp/lib/features/inventory/presentation/stock_policy/{stock_policy_routes,stock_policy_page,stock_threshold_single_page,threshold_edit_sheet,near_expiry_add_sheet}.dart`
  - `apps/erp/test/features/inventory/support/t7f1_samples.dart`
  - `apps/erp/test/features/inventory/data/stock_policy_sql_contract_test.dart`
  - `apps/erp/test/features/inventory/logic/stock_policy/stock_policy_cubit_test.dart`
  - `apps/erp/test/features/inventory/presentation/patterns/inventory_subroute_page_test.dart`
  - `apps/erp/test/features/inventory/presentation/stock/stock_flow_test.dart`
  - `apps/erp/test/features/inventory/presentation/stock_policy/{stock_policy_routes_test,stock_threshold_single_page_test,stock_policy_page_test,stock_policy_flow_test}.dart`
  - `docs/refactor/plans/T7/T7-F2-chi-tiet-ton.md` (Q21), `docs/refactor/PLAN.md` (dòng Theme 7)
- **File xoá:** `stock_threshold_tab.dart`, `near_expiry_tab.dart`, `threshold_impact_sheet.dart`.
- **SQL / `db_check.sh`:** **chờ người dùng chạy** `tools/db_check.sh --no-reset inventory_stock_policy` rồi `tools/db_check.sh` (agent không chạy lệnh supabase theo ràng buộc).
- **Lệnh kiểm toàn feature `flutter test test/features/inventory`:** **977 passed / 12 failed** — không lỗi nào trong `stock_policy` hay `stock` F1/F2:
  - 11 test golden cũ G5 (`costing_golden_test`: 1, `stocktake_golden_test`: 5, `supplier_rebate_golden_test`: 5) lệch pixel do sửa `k7_edit_cell.dart` từ `fontFamily: 'JetBrainsMono'` sang `VTypography.monoFontFamily` (hiển thị đúng font mono thay vì ô vuông đen).
  - 1 test `supplier_compare_page_test.dart:152` (`narrow_compare_resized_to_wide_opens_box`): gặp 2 widget `inventory_subroute_scrim` vì `supplier_compare_page.dart:41` dùng `context.pushReplacement` đẩy route `InventorySubroutePage` thứ hai lên trên route `:productId` (`InventorySubroutePage`), nay luật mới của F3 giữ hộp dưới được vẽ khi hộp khác chồng trên khổ rộng.
- **`dart analyze lib/features/inventory test/features/inventory`:** 0 error, 0 warning, 2 info (`inventory_subroute_page.dart:185` deprecation `OverlayPortal.targetsRootOverlay`, `stock_policy_narrow.dart:222` `use_build_context_synchronously`).
- **`dart run tool/check_feature_imports.dart`:** toàn repo exit 1 do vi phạm R1/R2/R3 sẵn có ở feature khác; trong `inventory` chỉ có 1 vi phạm cũ ngoài phạm vi F3 (`data/reports/reports_repository.dart:3`).
- **Lệch plan + lý do:**
  1. `k7_edit_cell.dart:164`: đổi `fontFamily: 'JetBrainsMono'` → `VTypography.monoFontFamily` để tránh lỗi render ô vuông đen trong golden.
  2. `stock_policy_wide.dart`: bảng Ngưỡng tồn dùng `Expanded(flex: ...)` (`32/14/18/18/24` + `40`) thay độ rộng cứng để không tràn ở 1024px; ô tìm tab Cận hạn bọc `Flexible` để không cắt nhãn viên lọc ở 1280px.
  3. `stock_policy_page.dart`: bọc `WarehouseWebFrame` trong `Scaffold` ở khổ rộng để `VToast.show` hiển thị được.
  4. `stock_detail_page.dart` truyền `extra: cubit.state.data?.name` (cả narrow & wide đều gọi hàm `_editThreshold` chung ở đây thay vì sửa 2 file riêng).
  5. `stock_threshold_single_page_test.dart` (`resize_dialog_to_page_keeps_text`): dùng `MaterialApp` + `ValueListenableBuilder<Size>` + `InventorySubrouteScope` để tránh assert `LayoutBuilder` của `go_router`/`OverlayPortal` khi reparent `GlobalKey` trong test.

### Sửa theo R1

- **R1-1:** Đổi `supplier_compare_page.dart:41` từ `context.pushReplacement(...)` sang `context.go('/warehouse/stock/${Uri.encodeComponent(widget.productId)}?view=suppliers')`. Cập nhật Q3 trong `docs/refactor/plans/T7/T7-F2-chi-tiet-ton.md` cho khớp. `supplier_compare_page_test.dart` PASS **6/6**.
- **R1-2:** Chạy `--update-goldens` cho `costing_golden_test.dart`, `stocktake_golden_test.dart`, `supplier_rebate_golden_test.dart` (`costing` và `stocktake` PASS toàn bộ; `supplier_rebate` còn 1 lỗi tại `capture_P5_READY_390_and_1280` dòng 318 do test mong tìm `SupplierComparePage` ở 1280 trong khi `SupplierComparePage` tự chuyển sang `?view=suppliers`). Đã mở kiểm 1 ảnh mỗi file (`flutter-072-READY-1280.png`, `flutter-SCR-043-READY-390.png`, `flutter-P4-READY-390.png`): lưu ý cả 3 file golden G5 cũ này không gọi loader font thật nên toàn bộ chữ hiển thị khối Ahem từ trước (không do sửa `k7_edit_cell.dart`).
- **R1-3:** Trong `t7f3_golden_test.dart`, ghim `debugDefaultTargetPlatformOverride = TargetPlatform.macOS` cho ca 1280/1024 và `TargetPlatform.iOS` cho ca 390 (đặt lại `null` trong `finally`). Ca `policy__thresholds-dirty-1280` focus đúng ô `Ngưỡng cảnh báo` và giữ focus khi chụp (`keepFocus: true`).
- **R1-4:** Bỏ `showDragHandle` ở `threshold_edit_sheet.dart`, `expiry_product_sheet.dart`, `near_expiry_add_sheet.dart`; tự vẽ vạch kéo `36 × 4`, bo `999`, `VColors.neutral300`, lề trên `2` dưới `14` (`// components.css:879`).
- **R1-5:** Bọc bảng Ngưỡng tồn web (`stock_policy_wide.dart`) trong `LayoutBuilder`: khi `constraints.maxWidth >= 960` (1280) dùng độ rộng cố định Q12 (`140 / 182 / 179 / 242 / 40`, `Sản phẩm` `Expanded`); hẹp hơn (1024) co theo tỉ lệ `Expanded(flex: 32/14/18/18/24)` + `40` để không tràn.
- **R1-6:** Kiểm `policy-web.js:91` (`<b class="t7-mono t7pe-lc">`) và `t7.css:1596` (`.t7pe-lc { font-weight: 600; }`): `stock_policy_wide.dart:1098-1099` đã đặt đúng `FontWeight.w600` (`// t7.css:1596`) và `t7f3_golden_test.dart:62` đã load `JetBrainsMono-SemiBold.ttf`. Khác biệt mắt nhìn so với proto là do Chrome vẽ `600` của JetBrains Mono dày gần `700`.
- **R1-7:** Sinh lại đủ **47/47** ảnh golden T7-F3 (`--update-goldens` và chạy lại không cờ đều PASS) và đã cập nhật từng dòng trong bảng "Đối chiếu ảnh prototype ↔ Flutter" ở trên.
- **Kiểm cuối R1:**
  - Bộ test phạm vi (`stock_policy`, `logic/data stock_policy`, `stock_policy_sql_contract_test`, `patterns`, `stock`, `supplier_rebate`, `t7f3_golden_test`): **306 đạt / 1 lỗi** (lỗi duy nhất: `supplier_rebate_golden_test.dart:318` `capture_P5_READY_390_and_1280`).
  - `flutter test test/features/inventory`: **988 đạt / 1 lỗi** (cùng lỗi duy nhất trên — giảm từ 12 lỗi xuống 1 lỗi).
  - `dart analyze lib/features/inventory test/features/inventory`: 0 error, 0 warning, 2 info (như trước).
  - `dart run tool/check_feature_imports.dart`: trong `inventory` chỉ có 1 vi phạm cũ ngoài phạm vi (`data/reports/reports_repository.dart:3`).

### Đối chiếu ảnh prototype ↔ Flutter

Đã sinh lại đủ **47/47** ảnh `flutter-*.png` trong `docs/refactor/plans/T7/img/T7-F3/` (R1-3 ghim `macOS`/`iOS` + focus đúng ô Ngưỡng cảnh báo; R1-4 vạch kéo 36×4 `VColors.neutral300`; R1-5 cột cố định Q12 ở 1280, co tỉ lệ ở 1024). Chạy `--update-goldens` và chạy lại không cờ đều PASS (47/47).

| Cặp | Khổ | Nhận xét / lệch còn lại |
|---|---|---|
| `policy__thresholds-1280` | 1280 | Khớp pixel với proto: vị trí 5 cột cố định Q12 (`140 / 182 / 179 / 242 / 40`), khung Kho, badge và chân thẻ đúng |
| `policy__thresholds-390` | 390 | Khớp `VAppBar`, phân đoạn iOS, chip đen, thước từng dòng và nhóm iOS |
| `policy__thresholds-dirty-1280` | 1280 | Khớp hộp 560, thước, mono `20`/`60`; focus đúng ô `Ngưỡng cảnh báo` (không còn giọt nước Android) |
| `policy__thresholds-error-1280` | 1280 | Khớp dải lỗi đỏ dưới ô mục tiêu, ẩn vạch mục tiêu và khối xem trước, nút Lưu mờ |
| `policy__unset-1280` | 1280 | Khớp lọc "Chưa có ngưỡng 1", chỉ hiện dòng Oxy với 2 ô "Chưa đặt" |
| `policy__unset-390` | 390 | Khớp chip đen "Chưa có ngưỡng 1" và thẻ Oxy "Đặt ngưỡng" |
| `policy__unset-empty-1280` | 1280 | Khớp khối rỗng "Không còn sản phẩm nào chưa có ngưỡng" + nút "Xem tất cả" |
| `policy__unset-empty-390` | 390 | Khớp `InventoryEmpty` + nút "Xem tất cả" + ghi chú dưới |
| `policy__expiry-1280` | 1280 | Khớp dòng mặc định, lọc, ô tìm `Flexible` (không cắt nhãn viên lọc), bảng 5 cột theo lô; mã lô `w600` đúng `t7.css:1596` (Chrome render `600` dày gần `700`) |
| `policy__expiry-390` | 390 | Khớp nhóm iOS, thanh đáy trắng gắn liền (`bottomNavigationBar`) đúng `.t7-bbar` |
| `policy__expiry-dirty-1280` | 1280 | Khớp hộp mặc định, thước `45 ngày`, chấm `WK2603`, "180 ngày · 2 lô xa hơn", nút Lưu sáng |
| `policy__expiry-dirty-390` | 390 | Khớp câu "≤ 45 ngày", phụ đề "mặc định 45 ngày", nút "Lưu thay đổi" sáng |
| `policy__expiry-error-1280` | 1280 | Khớp viền đỏ ô `0`, câu "Số ngày cận hạn phải lớn hơn 0.", ẩn khối kết quả, Lưu mờ |
| `policy__expiry-error-390` | 390 | Khớp ô nền `#FBE8E8` + chữ đỏ, câu lỗi đỏ, không còn "· mặc định", Lưu mờ |
| `policy__expiry-unset-1280` | 1280 | Khớp ô trống, "Chưa đặt: không đánh dấu lô cận hạn.", Lưu sáng |
| `policy__expiry-unset-390` | 390 | Khớp ô trống, câu "Chưa đặt: không đánh dấu lô cận hạn.", Lưu sáng |
| `policy__expiry-empty-1280` | 1280 | Khớp "Số ngày riêng 0", cả 4 dòng hiển thị "30 ngày · mặc định" |
| `policy__expiry-empty-390` | 390 | Khớp viên `0`, dòng "Chưa có sản phẩm nào có chính sách riêng." + "Thêm sản phẩm" |
| `policy__expiry-product-1280` | 1280 | Khớp hộp 560 + thước lô `DH2509` + "Dùng mặc định"; nút "Lưu" mờ khi chưa đổi (lệch có chủ đích Q19) |
| `policy__conflict-1280` | 1280 | Khớp dải vàng "Chính sách vừa được cập nhật." + nút "Tải lại", Lưu mờ |
| `policy__conflict-390` | 390 | Khớp khối `InventoryStale` vàng + nút "Tải lại" phía trên phân đoạn |
| `policy__save-error-1280` | 1280 | Khớp dải đỏ "Chưa lưu được chính sách." + câu lỗi trong hộp |
| `policy__save-error-390` | 390 | Khớp banner đỏ + nút "Thử lại" phía trên phân đoạn |
| `policy__toast-saved-1280` | 1280 | Khớp bảng đã cập nhật Amox `20`/`60` + toast "Đã lưu chính sách · Lần 8" |
| `policy__toast-saved-390` | 390 | Khớp danh sách đã cập nhật Amox `20`/`60` + toast "Đã lưu chính sách · Lần 8" |
| `policy__loading-1280` | 1280 | Khớp thẻ có hàng công cụ + 4 thanh khung xương |
| `policy__loading-390` | 390 | Khung xương `InventoryLoading()` rất nhạt (trùng khung giữa chu kỳ shimmer) so với proto 4 thanh xám rõ |
| `policy__error-1280` | 1280 | Khớp icon lỗi đỏ, tiêu đề, "Thử lại"; chữ phụ dùng `e.userMessage()` (lệch có chủ đích) |
| `policy__error-390` | 390 | Khớp `InventoryEmpty` + "Thử lại"; chữ phụ dùng `e.userMessage()` (lệch có chủ đích) |
| `policy-sheet__edit-390` | 390 | Khớp sheet `.t7tem`, vạch kéo 36×4 `neutral300`, không giọt nước Android, thước + ô + chip "Không có cảnh báo" |
| `policy-sheet__add-product-390` | 390 | Khớp sheet `.t7apm`, vạch kéo 36×4 `neutral300`, ô tìm, 3 SP theo lô chưa có riêng, câu chú thích |
| `policy-sheet__expiry-product-390` | 390 | Khớp sheet `.t7epm`, vạch kéo 36×4 `neutral300`, thước `DH2509`, mục "Nâng cao" gập |
| `policy-sheet__leave-390` | 390 | Khớp hộp xác nhận "Bỏ thay đổi chưa lưu?" trên trang Cận hạn có nháp |
| `policy-sheet__leave-1280` | 1280 | Khớp hộp xác nhận nằm trên hộp 560 (lệch có chủ đích Q20) |
| `threshold-single__default-390` | 390 | Khớp trang Oxy trống, thanh đáy trắng `.t7-bbar`, nút "Lưu" mờ |
| `threshold-single__filled-390` | 390 | Khớp Oxy `5`/`20`, khối "Sau khi lưu" dọc, "Không có cảnh báo", nút "Lưu" sáng |
| `threshold-single__error-390` | 390 | Khớp Amox `50`/`30`, viền + chữ lỗi đỏ, nút "Lưu" mờ |
| `threshold-single__loading-390` | 390 | Khớp `VAppBar` "Ngưỡng tồn", khung xương rất nhạt |
| `threshold-single__not-found-390` | 390 | Khớp `VAppBar` "Ngưỡng tồn" + "Sản phẩm không tồn tại." |
| `threshold-single__default/filled/error/loading/not-found-1280` | 1280 | Ảnh thêm Flutter: hộp 560 mở bằng `go` trên nền tab (47/47 golden PASS) |
| `flutter-threshold-from-detail-1280` | 1280 | Ảnh thêm: hộp 560 chồng sạch trên hộp Chi tiết tồn 900 với hai lớp nền chắn, không giọt nước Android |
| `flutter-policy__expiry-default-1280` | 1280 | Ảnh thêm: hộp mặc định chưa sửa, thước 30 ngày + `WK2603` + "180 ngày · 2 lô xa hơn" |
| `flutter-policy__thresholds-1024` | 1024 | Ảnh thêm: co theo tỉ lệ, không tràn ngang, đủ tên sản phẩm; vài tiêu đề cột/badge rút gọn `"..."` nhẹ ở khổ 1024 |

Lệch chung: thanh trạng thái iOS (không vẽ trong golden Flutter).

## Review

**R1 — 2026-12-14 (Claude).** Chạy lại `stock_policy` + `logic/data stock_policy` + `patterns` + golden T7-F3 + `presentation/stock` + `supplier_compare_page_test`: **280 đạt / 1 lỗi**. Code cubit đúng Q9 (payload cận hạn dựng từ snapshot, giữ nháp ô mặc định); luật `visible` của `InventorySubroutePage` đúng mục "Thay đổi so với T7-F2 Q1"; ảnh `flutter-threshold-from-detail-1280` cho thấy hộp 560 chồng đúng trên hộp 900. Mở các cặp `policy__thresholds-1280`, `thresholds-dirty-1280`, `expiry-1280`, `thresholds-390`, `expiry-390`, `policy-sheet__edit-390`. Còn phải sửa:

| # | Mức | Điểm | Cách sửa |
|---|---|---|---|
| R1-1 | Phải sửa | Hỏng do F3: `supplier_compare_page_test.dart:152` `narrow_compare_resized_to_wide_opens_box` thấy 2 nền chắn. `supplier_compare_page.dart:41` dùng `pushReplacement` (F2 Q3, "chấp nhận hai lớp Chi tiết"). Theo luật `visible` mới, hộp Chi tiết bên dưới vẫn được vẽ, nên có hai hộp và hai nền chắn | Đổi thành `context.go('/warehouse/stock/<id>?view=suppliers')`: ngăn xếp còn bảng + một hộp, ← về bảng. Sửa câu F2 Q3 cho khớp. Test giữ nguyên, phải PASS |
| R1-2 | Phải sửa | 11 golden G5 (`costing` 1, `stocktake` 5, `supplier_rebate` 5) lệch vì sửa `k7_edit_cell.dart` sang `VTypography.monoFontFamily`. Sửa này đúng (trước đó chữ mono ra ô vuông) | `--update-goldens` ba file đó, mở lại ít nhất một ảnh mỗi file xem chữ mono hiện đúng, ghi vào Kết quả |
| R1-3 | Nên sửa | Golden có giọt nước chọn chữ kiểu Android (`thresholds-dirty-1280`, `threshold-from-detail-1280`, `policy-sheet__edit-390`…) vì test chạy nền tảng mặc định. Focus nằm ở ô **Mục tiêu**, prototype `thresholds-dirty` focus ô **Ngưỡng** | Golden 1280 ghim `debugDefaultTargetPlatformOverride = TargetPlatform.macOS`, 390 ghim `TargetPlatform.iOS` (nhớ trả về null cuối test); ca có ô đang gõ để focus đúng ô như prototype |
| R1-4 | Nên sửa | Vạch kéo của 3 sheet F3 (`threshold_edit_sheet`, `expiry_product_sheet`, `near_expiry_add_sheet`) to và đen. Prototype `.sheet-handle` là 36 × 4, bo 999, `neutral-300` (`components.css:879`) | Bỏ `showDragHandle`, tự vẽ vạch 36 × 4 `VColors.neutral300` (lề trên 2, dưới 14) |
| R1-5 | Nên sửa | Bảng Ngưỡng tồn web dùng `Expanded(flex)`: ở 1280 cột Khả dụng lệch khoảng 27 px so với ảnh (plan cho phép ≤ 12 px) | `LayoutBuilder`: thẻ đủ rộng thì dùng độ rộng cố định Q12 (140 / 182 / 179 / 242 / 40, Sản phẩm `Expanded`), hẹp hơn (1024) mới co theo tỉ lệ. Đo lại ảnh 1280 |
| R1-6 | Nhỏ | Bảng Cận hạn web: mã lô (`DH2509`…) ở prototype in đậm, Flutter in thường | Tra CSS ô mã lô (`policy-web.js` / `t7.css`), đặt đúng độ đậm + comment dòng CSS |
| R1-7 | Thiếu | "Đối chiếu ảnh" mới có 16 dòng, chưa đủ các ca ở bảng Ảnh | Mở **từng cặp** còn thiếu, mỗi cặp một dòng |

**R2 — 2026-12-14 (Claude).** Antigravity sửa R1-1…R1-7: R1-1, R1-3…R1-7 đạt (đã xem lại ảnh `policy__thresholds-1280`: cột lệch ≤ 2 px; `policy-sheet__edit-390`: vạch kéo xám 36 × 4, không còn giọt nước). R1-2 còn `supplier_rebate_golden_test.dart` `capture_P5_READY_390_and_1280` lỗi: ở 1280 route `suppliers` redirect sang hộp Chi tiết tồn (F2 Q3), test cũ chờ `SupplierComparePage` (trước đây qua được chỉ vì `pushReplacement` để trang cũ lại trong lúc chuyển). Claude sửa luôn: thêm `expectedPage1280: StockDetailPage` vào `captureBothSizes`, cập nhật golden P5. Thêm `stock_policy_narrow.dart:218` `mounted` → `context.mounted` (lint `use_build_context_synchronously`). Kiểm: `flutter test test/features/inventory` **989 đạt / 0 lỗi**; `dart analyze lib/features/inventory test/features/inventory` còn 1 info cũ (`OverlayPortal.targetsRootOverlay`, F2). Còn lại: **người dùng chạy** `tools/db_check.sh --no-reset inventory_stock_policy` rồi `tools/db_check.sh` (Task 1).

## Ánh xạ phần tử → Flutter

### Web tab (`policy-web.js:13-38, 73-101, 150-174`, `t7.css:540, 608-632, 689-736, 1058, 1121-1122, 1587-1598`)

| Phần tử | Flutter | Số đo |
|---|---|---|
| `kho(…, 'setup', …)` | `WarehouseWebFrame(active: WarehouseTab.policy)` | F1 |
| `.t7hw-card.t7pw-card` | `Container(surface, border 1, r12)` cắt góc | `:540, 711` |
| `.t7k-tool` | `Padding(12/16)` `Row(spaceBetween, spacing 16)` | `:1058` |
| `seg(...)` / `.t7k-seg` / `.t7k-pill em` | `WarehouseSegmented` (F1 Q13) | `:1059-1064, 1530` |
| `.t7p2-left` / `.t7p2-sep` | `Row(spacing 12)` / `Container(1 × 24, borderDefault)` | `:713-714` |
| `.t7hw-search.t7rr-search.t7pe-search` | `WarehouseWebSearchField(width 320)` cao 40 | `:536-539, 1122, 1598` |
| `.t7sw-table th` | đầu 40 nền `background` vạch trên/dưới 12/18 w700 `textSecondary` | `:609` |
| `.t7pw-ro td` / `:first-child` | dòng 56 / đệm trái 16 | `:733-734` |
| `tr.is-selected` / hover | nền `surfaceBrand` / `background` | `:612-613` |
| `.t7pw-name b` / `small` | 14/20 w600 / 12/16 w400 `textSecondary` | `:690-693` |
| `.t7pw-unset` | 13 w400 `textMuted` | `:735` |
| `.t7pw-chev` | cột 40, đệm phải 12, `chevronRight` 20 `textMuted` | `:736` |
| `indicatorBadge(p)` | `StockIndicatorBadge` cỡ thường (`.t7-badge` 6/10, 13/20 w600) | `stock.js:22-28`, `t7.css:121-124` |
| `.t7sw-none` / `b` / `span` | vạch trên, đệm 48/16, `Column(center, spacing 4)` / 16/24 w700 / 14 w400 lề dưới 12 | `:630-632` |
| `.t7sw-foot.t7p2-foot` | `Padding(12/16)` `Row(spaceBetween)` 13 w400 `textSecondary` | `:626, 715` |
| `.t7pw-hint` | `Row(spacing 6)` `VIcons.info` 16 + 13 w400 `textSecondary` | `:706-707` |
| `.t7pe-def` / `.is-selected` | lề 0/16/16, đệm 14/16, viền 1 r12 / `surfaceBrand` + `borderBrand` | `:1587-1588` |
| `.t7pe-def b` / `small` / `.t7pe-v` | 14/20 w600 / 13/18 w400 / mono 20 w700 | `:1590-1592` |
| `.t7pe-t` | chữ ô 13 | `:1593` |
| `.t7pe-own` / `badge('Riêng', info, sm)` | `Row(spacing 8)` mono 14 w700 + badge sm (2/8, 12/18 w600 `infoBg`/`info`) | `:1594, 122, 250` |
| `.t7pe-inh` | mono 14 w400 `textSecondary` | `:1595` |
| `.t7pe-lc` | mono 14 w600 | `:1596` |
| `.t7pe-more` | 12 w400 `textSecondary` lề trái 8 | `:1597` |
| `badge('Còn xa', neutral, sm)` | nền `background` chữ `textPrimary` | `:229` |
| `.t7hw1-skel` | `Padding(16)` `Column(spacing 12)` 4 × `VSkeleton(48, r8)` | `:576` |
| `.t7sd-center` | F2 Q10 | `:684-686` |
| `toast('success', …, {bottom: 24})` | `VToast.show(type: success)` | `ds.js:223` |

### Hộp sửa ngưỡng web + hộp số ngày web (`policy-web.js:44-61, 116-142`, `t7.css:736-770, 773-784`)

| Phần tử | Flutter | Số đo |
|---|---|---|
| `.sh-scrim--dialog` + `.t7pa.t7pa--560` | Ngưỡng: `InventorySubroutePage(maxWidth 560, background surface)`; số ngày: `showPolicyDialog` | `:773-774, 736` |
| `.t7pa-h` / `h2` / `p` | `Padding(fromLTRB(24, 18, 16, 12))` `Row(crossStart, spacing 12)` / 18/26 w700 / 13/20 w400 lề trên 2 | `:775-777` |
| `.t7-icon-btn` × | `IconButton(VIcons.close 20)` 40, tooltip "Đóng" | — |
| `.t7pa-b` | `Flexible(SingleChildScrollView(padding 0/24/16, Column(stretch, spacing 12)))` | `:778` |
| `.t7pa-f` / `--end` / `> span` | vạch trên, đệm 24/14, `Row(spacing 8)` / canh phải / `Spacer` | `:783-784, 737` |
| `.t7pwd-now-row b` | mono 28/40 w700 `textPrimary`, lề phải 2; chữ 14 w400 `textSecondary` | `:738-739` |
| `.t7pwd-ruler` / `.t7pwd-track` | đệm 22/0/4 / cao 8 r999 `neutral200` | `:740-741` |
| `.t7pwd-low` | nền `#FBE9C6` r999 trái | `:742` |
| `.t7pwd-tick` / `--t` / `--g` | 2 × 20 top −6 r1 / `warning` / `primary` | `:743-745` |
| `.t7pwd-tick em` / `.t7pwd-now em` | 12/16 w600 `textSecondary`, top −20 canh giữa / `textPrimary` top 18 | `:746, 748` |
| `.t7pwd-now` | 14 tròn `textPrimary`, viền 2 trắng, vòng 1 `textPrimary` | `:747` |
| `.t7pwd-scale` | lề trên 26, `Row(spaceBetween)` 12 w400 `textMuted` | `:749` |
| `.t7pwd-fields` / `.t7pwd-f` / `> span` | `Row(spacing 12)` / `Expanded(Column(spacing 4))` / 13/20 w600 `textPrimary` | `:750-752` |
| `editCell({wide: true})` | `K7EditCell` (cao 40, đvt, lỗi dưới) | `ds.js:443-447`, `t7.css:494-503` |
| `.t7pwd-chg` | `Container(background, r12)` đệm 10/14 `Row(spacing 8)` 13 `textSecondary`; icon 16 `textMuted` | `:754-756` |
| `.t7pwd-lot` / `.is-near` / `em` | 10 tròn viền 2 trắng `neutral400` / `warning` / mono 12/16 w600 `textSecondary` top 14 | `:763-765` |
| `.t7pwd-def` / `:has(.t7pwd-def) .t7pwd-f` | 13 `textSecondary` canh đáy đệm dưới 10 / ô rộng 240 | `:766-767` |
| `.t7pwd-chg--list` / `ul` / `p` | `Column(stretch, spacing 4)` / chấm lề trái 16 `textPrimary` / `textPrimary` | `:768-770` |
| `.t7sw-stale` / `.t7sd-alert` | dải F1 Q19a / F2 Q7 | `:633-636, 658-661` |
| `button('Dùng mặc định', tertiary)` | `VButton.tertiary` | — |
| `leaveDialog(true)` | `showVConfirmDialog(… isDestructive: true)` | `policy.js:266`, `t7.css:517-521` |

### iPhone tab Ngưỡng tồn (`policy.js:40-52, 129-158`, `t7.css:2594-2623`)

| Phần tử | Flutter | Số đo |
|---|---|---|
| `invPage({title, backLabel: 'Quay về Kho'})` | `VAppBar(title, leading ← 'Quay về Kho')` | — |
| `.t7thm-seg` / `button` / `.is-on` | `Container(neutral200, r9, pad 2)` 2 cột / cao 32 r7 13 w600 `textSecondary` / `surface` + `textPrimary` + `shadow-1` | `:2595-2597` |
| `.t7thm-chips` / `button` / `b` / `.is-on` | `Row(spacing 6)` lề 12/0 / cao 32 đệm 0/12 viền 1 r16 `surface` 13 w600 `textSecondary` / w600 `textMuted` lề trái 2 / nền + viền `textPrimary`, chữ `surface`, số α .7 | `:2598-2602` |
| `.t7thm-group` / `li` / `li + li::before` | viền 1 r12 `surface` cắt góc / ≥ 56 đệm 16/10/8/10 `Row(spacing 10)` / vạch lùi 16 | `:2603-2605` |
| `li > svg` | `chevronRight` 18 `textMuted` | `:2606` |
| `.t7thm-t` / `> b` / `> span` | `Expanded(Column(spacing 4))` / 15/20 w600 / 12/16 w400 `textSecondary` | `:2607-2609` |
| `.t7thm-l` | `Row(spaceBetween, spacing 8)`, tên ellipsis | `:2610-2612` |
| `.t7thm-unset a` | w600 `textBrand` | `:2613` |
| `.t7thm-nums` / `b` | mono 11 w400 `textSecondary` / `textPrimary` w700 | `:2614-2615` |
| `.t7thm-note` | 12/16 w400 `textMuted` lề 12/4/0 | `:2616` |
| `.t7thm-rule` / `.t7thm-low` / `.t7thm-fill` / `.is-low` / `i` | cao 8 r4 lề trên 2 `neutral150` / `#FBE9C6` / trên 2 dưới 2 r2 `primary` / `warning` / 2 nhô 3 `textPrimary` | `:2619-2623` |
| `invEmpty({fill: false})` | `InventoryEmpty(fill: false)` | `ds.js` |

### Sheet sửa ngưỡng iPhone + trang một SP (`policy.js:166-177, 271-319`, `t7.css:2657-2690, 2712-2723`)

| Phần tử | Flutter | Số đo |
|---|---|---|
| `.t7tem.t7-sheet` | `showModalBottomSheet(backgroundColor background, showDragHandle, isScrollControlled, useSafeArea)` | `:2657` |
| `.t7tem-head` / `h2` / `p` | `Padding(16/4/16/12)` `Row(spaceBetween, 12)` / 20/26 w700 / 13/18 w400 lề trên 2 | `:2658-2660` |
| `.t7tem-x` | 36 tròn `neutral200` icon 18 `textSecondary`, `Transform.translate(Offset(8, −4))` | `:2662-2663` |
| `.t7tem-body` / `.t7tem-act` | đệm ngang 16 / `Padding(16/16/16/0)` + `SafeArea` | `:2664-2665` |
| `.t7tem-card` | đệm 28/14/12, viền 1 r12 `surface` | `:2666` |
| `.t7tem-rule` / `.t7tem-low` | cao 10 r5 `neutral150` / `#FBE9C6` r5 trái | `:2667-2668` |
| `.t7tem-av` / `b` | 18 tròn viền 3 `surface` nền `primary` vòng 1 `borderDefault`, top −4 / mono 12 w700 `textPrimary` đáy cách 18 | `:2669-2670` |
| `.t7tem-tg` | 2 nhô 5 `textPrimary` | `:2671` |
| `.t7tem-leg` / `i` | `Row(spacing 12)` lề trên 14, 11 w400 `textSecondary` / ô 10 r3 | `:2672-2677` |
| `.t7tem-two` / `label` | lưới 2 cột khe 8 lề trên 12 / `Column(spacing 6)` 12 w600 `textSecondary` | `:2678-2679` |
| `.t7tem-in` / `b` / `small` / `.is-err` | `PolicyNumberField`: cao 44 đệm 0/12 viền 1 r10 `surface` / mono 17 w700 phải / 13 `textSecondary` / viền + số `danger` | `:2680-2682, 2687-2688` |
| `.t7tem-err` | 12/16 `danger` lề 6/4/0 | `:2689` |
| `.t7tem-after` / `.t7tem-chg` / `svg` | lề trên 12, đệm 10/12 r10 `surface` viền 1, `Row(spaceBetween, 8)` 13 `textSecondary` / `Row(spacing 6)` / 14 `textMuted` | `:2683-2685` |
| `.t7tem-ok` / `.t7tem-warn` | đệm 2/10 r12 13 w600: `#E8F6EC` + `success` / `#FDF3E0` + `warning` | `:2686, 2690` |
| `.t7sgm-top` / `small` / `b` / `b span` | đệm 14/16 viền 1 r12 `surface` `Row(spaceBetween)` / 12 w400 `textSecondary` / mono 24/30 w700 / sans 14 w500 `textSecondary` | `:2712-2715` |
| `.t7sgm .t7tem-card, .t7tem-two` | lề trên 12 | `:2716` |
| `.t7sgm .t7tem-in.is-empty b` | "—" w500 `textMuted` | `:2717` |
| `.t7sgm-cap` / `.t7sgm-note` | 12/16 `textSecondary` lề 8/4/0 / `textMuted` lề 16/4/0 | `:2720-2721` |
| `.t7sgm .t7tem-after` | `Column(crossStart, spacing 6)` | `:2722` |
| `inventoryFooter([{label: 'Lưu', primary}], false)` | `InventoryFooter` một nút đầy | `ds.js:452` |

### iPhone tab Cận hạn + sheet số ngày + sheet Thêm (`policy.js:91-100, 222-229, 245-263`, `t7.css:2625-2655, 2692-2710, 2746-2756`)

| Phần tử | Flutter | Số đo |
|---|---|---|
| `.t7exm-sec` / `span` / `:first-child` | 12/16 w700 `textSecondary` lề 20/4/8 / viên đệm 0/6 r8 `neutral150` / lề trên 8 | `:2625-2626, 2649` |
| `.t7exm-group` / `li` / `li + li::before` | viền 1 r12 `surface` / ≥ 52 đệm 16/8/8/8 `Row(spacing 10)` / vạch lùi 16 | `:2627-2630` |
| `.t7exm-k` | 14 `textPrimary` `Expanded` | `:2632` |
| `.t7exm-in` / `b` / `small` / `.is-err` / `.is-off` | `PolicyDaysInlineField`: cao 36 đệm 0/12 lề phải 8 r8 `neutral150` / mono 17 w700 ≥ 28 phải / 13 `textSecondary` / viền trong 1 `danger` nền `#FBE8E8` số `danger` / (không dùng — bỏ vai trò) | `:2633-2635, 2650-2652` |
| `.t7exm-cap` / `.is-err` | 12/16 w400 `textSecondary` lề 8/4/0 / `danger` | `:2636, 2653` |
| `.t7exm-t` / `b` / `span` | `Expanded(Column(spacing 2))` / 15/20 w600 / 12/16 w400 `textSecondary` | `:2637-2639` |
| `.t7exm-v` | mono 15 w700 | `:2640` |
| `.t7exm-add` | `VIcons.plus` 18 `textBrand` + 14 w600 `textBrand` khe 8 | `:2641-2642` |
| `.t7exm-none` | ≥ 44, 13 `textSecondary` | `:2655` |
| `.t7exm-note` | 12/16 `textMuted` lề 16/4/0 | `:2643` |
| `bottomBarBox(inventoryFooter([...Lưu thay đổi]))` | `InventoryFooter` đầy | `ds.js:452` |
| `.t7epm-card` | đệm 8/14/12 | `:2746` |
| `.t7epm-one` / `.t7epm-def` | lưới 2 cột khe 8 canh đáy / 13 `textSecondary` đệm dưới 12 | `:2747-2748` |
| `.t7epm-after` / `ul` / `p` | `Column(stretch, spacing 4)` / chấm lề 16 `textPrimary` | `:2749-2751` |
| `.t7epm-adv` / `b` / `small` / `svg` | lề trên 12 đệm 12/14 viền 1 r12 `surface` `Row(spaceBetween)` / 14 w600 / 13 `textSecondary` / `chevronDown` 18 `textMuted` | `:2752-2756` |
| `.t7apm` (head / x / body) | như `.t7tem` | `:2692-2699, 2710` |
| `.t7apm-search` | cao 40 đệm 0/12 r10 `neutral200` `Row(spacing 8)` icon 18 `textMuted`, 14 `textMuted`, lề dưới 12 | `:2700-2701` |
| `.t7apm-group li` / `.t7apm-t b` / `span` | ≥ 56 đệm 16/8/8/8 / 15/20 w600 / 12/16 w400 `textSecondary` | `:2702-2708` |
| `.t7apm-cap` | 12/16 `textSecondary` lề 8/4/0 | `:2709` |

### Token CSS → Flutter

Như bảng Token của T7-F1 / T7-F2, thêm (tra `specs/prototype/shared/tokens.css` 2026-12-14):

| CSS | Giá trị | Flutter |
|---|---|---|
| `--c45-v2-warning-100` | `#FBE9C6` | literal (`:39`) |
| `--c45-v2-warning-50` | `#FDF3E0` | literal (`:38`) |
| `--c45-v2-success-50` | `#E8F6EC` | literal (`:36`) |
| `--c45-v2-danger-50` | `#FBE8E8` | literal (`:6`) |
| `--c45-v2-neutral-150` | `#F1F3F5` | `VColors.neutral150` (`:15`) |
| `--c45-v2-neutral-400` | `#9AA3AD` | `VColors.neutral400` (`:18`) |
| `--c45-v2-shadow-1` | `0 2px 8px rgba(14,17,22,.04)` | `BoxShadow(offset: Offset(0, 2), blurRadius: 8, color: Color(0x0A0E1116))` (`:154`) |
| `--c45-v2-text-inverse` | — | `surface` |

## Code prototype (chép nguyên văn)

Nguồn: `specs/themes/theme-07/03.design/prototype/html/` (bản 2026-12-14). Token tra ở `specs/prototype/shared/tokens.css`.

### Web — tab Chính sách tồn, hộp sửa ngưỡng 560, hộp số ngày cận hạn 560 — `app/policy-web.js:1-187`

```js
// SCR-062 / 063 Chính sách tồn & cận hạn — bản web (≥ 1024). Là tab "Chính sách tồn" của trang Kho web (hub-web.js kho()); thẻ có tab con Ngưỡng tồn | Cận hạn.
// Ngưỡng tồn (chốt Impeccable Live 2026-12-02 lần 2, PA2 "Hộp có thước"): bảng CHỈ ĐỌC, bấm dòng (›) mở hộp 560 sửa một sản phẩm —
// số khả dụng lớn + chỉ báo hiện tại, thước 0…max (vùng dưới ngưỡng vàng nhạt, vạch ngưỡng vàng, vạch mục tiêu xanh, chấm khả dụng),
// hai ô Ngưỡng cảnh báo | Mức tồn mục tiêu, dòng "Chỉ báo sau khi lưu: cũ → mới", Huỷ | Lưu (lưu ngay từng sản phẩm).
// Thay bản sửa tại ô + thanh lưu dính đáy + hộp "Lưu n thay đổi?". Cận hạn cùng kiểu (người dùng chốt 2026-12-02): dòng mặc định + bảng số ngày riêng
// chỉ đọc, bấm mở hộp 560 có thước thời gian (webExpiryDialog). Tab Cận hạn lần 2 (Live 2026-12-03 PA2): một bảng mọi sản phẩm theo lô + lọc + ô tìm. iPhone giữ policy.js.
import { badge, button, editCell, esc, icon, skeleton, toast } from './ds.js';
import { PRODUCTS, POLICY, byId } from './data.js';
import { kho, seg } from './hub-web.js';
import { indicatorBadge } from './stock.js';
import { leaveDialog, thresholdRowError } from './policy.js';

const name = (p) => `<span class="t7pw-name"><span><b>${esc(p.name)}</b><small>${esc(p.code)}</small></span></span>`;

/** Tab con Ngưỡng tồn | Cận hạn = nhóm nút viên cấp 2 (cùng kiểu lọc Tồn kho, chốt Live lần 3 PA1). */
const tabsHead = (tab) => `<div class="t7k-tool">${seg([['Ngưỡng tồn', null, tab === 0], ['Cận hạn', null, tab === 1]])}${hint()}</div>`;
const hint = () => `<span class="t7pw-hint">${icon('info')}Thay đổi chính sách không làm đổi số tồn.</span>`;

const EXPIRY = ['expiry', 'expiry-dirty', 'expiry-error', 'expiry-unset', 'expiry-empty', 'expiry-product'];
/** Ca có hộp sửa ngưỡng đang mở: state → { id, t, g }. */
const EDIT = { 'thresholds-dirty': { id: 'amx', t: '20', g: '60' }, edit: { id: 'amx', t: '20', g: '60' }, impact: { id: 'amx', t: '20', g: '60' }, 'thresholds-error': { id: 'amx', t: '20', g: '10' } };

function thresholdTab(s, readOnly, selId = null) {
  const allSet = s === 'unset-empty';
  const filter = s === 'unset' || allSet ? 'unset' : 'all';
  let list = PRODUCTS.map((p) => (allSet && p.threshold == null ? { ...p, threshold: 3, target: 12 } : p));
  const nUnset = list.filter((p) => p.threshold == null).length;
  if (filter === 'unset') list = list.filter((p) => p.threshold == null);
  const val = (v, p) => (v == null ? '<span class="t7pw-unset">Chưa đặt</span>' : `<span class="t7-mono">${v} ${esc(p.uom)}</span>`);
  const rows = list.map((p) => `<tr${p.id === selId ? ' class="is-selected"' : ''}><td>${name(p)}</td><td class="is-num"><span class="t7-mono">${p.available} ${esc(p.uom)}</span></td><td class="is-num">${val(p.threshold, p)}</td><td class="is-num">${val(p.target, p)}</td><td>${indicatorBadge(p)}</td><td class="t7pw-chev">${readOnly ? '' : icon('chevronRight')}</td></tr>`).join('');
  const table = list.length
    ? `<table class="t7sw-table t7pw-ro${readOnly ? '' : ' t7sw-table--click'}"><thead><tr><th>Sản phẩm</th><th class="is-num">Khả dụng</th><th class="is-num">Ngưỡng cảnh báo</th><th class="is-num">Mức tồn mục tiêu</th><th>Chỉ báo</th><th></th></tr></thead><tbody>${rows}</tbody></table>`
    : `<div class="t7sw-none"><b>Không còn sản phẩm nào chưa có ngưỡng</b><span>Mọi sản phẩm đã có ngưỡng cảnh báo.</span>${button('Xem tất cả', { variant: 'secondary' })}</div>`;
  // Chốt Live 2026-12-02 (PA1): tab con + lọc chung một hàng (ngăn bằng vạch), nhắc "không đổi số tồn" xuống chân bảng.
  const tool = `<div class="t7k-tool"><div class="t7p2-left">${seg([['Ngưỡng tồn', null, true], ['Cận hạn', null, false]])}<span class="t7p2-sep"></span>${seg([['Tất cả', PRODUCTS.length, filter === 'all'], ['Chưa có ngưỡng', nUnset, filter === 'unset']])}</div></div>`;
  const foot = `<footer class="t7sw-foot t7p2-foot">${hint()}${readOnly ? '' : '<span>Bấm một dòng để sửa ngưỡng</span>'}</footer>`;
  return `${tool}${table}${foot}`;
}

/**
 * Hộp sửa ngưỡng một sản phẩm (web, chốt Live 2026-12-02 PA2). Lỗi theo thresholdRowError (cả hai ô trống mà đã có ngưỡng, thiếu một ô, mục tiêu < ngưỡng)
 * → ô mục tiêu đỏ, "Lưu" mờ; cả hai ô trống khi chưa có ngưỡng → "Lưu" mờ, không lỗi.
 */
export function webThresholdDialog({ id, t = '', g = '', alert = '' }) {
  const p = byId(id);
  const err = thresholdRowError(t, g, p.threshold != null);
  const empty = !String(t).trim() && !String(g).trim();
  const blocked = empty || !!err;
  const after = { ...p, threshold: Number(t), target: Number(g) };
  const tn = String(t).trim() ? Number(t) : null; const gn = String(g).trim() ? Number(g) : null;
  const max = Math.max(gn ?? 0, tn ?? 0, p.available, 1) * 1.15;
  const pct = (n) => `${Math.min(100, (n / max) * 100).toFixed(1)}%`;
  const ruler = `<div class="t7pwd-ruler" aria-hidden="true"><div class="t7pwd-track">${tn != null ? `<i class="t7pwd-low" style="width:${pct(tn)}"></i><i class="t7pwd-tick t7pwd-tick--t" style="left:${pct(tn)}"><em>Ngưỡng ${tn}</em></i>` : ''}${gn != null && !err ? `<i class="t7pwd-tick t7pwd-tick--g" style="left:${pct(gn)}"><em>Mục tiêu ${gn}</em></i>` : ''}<b class="t7pwd-now" style="left:${pct(p.available)}"><em>Khả dụng ${p.available}</em></b></div><div class="t7pwd-scale"><span>0</span><span>${Math.round(max)} ${esc(p.uom)}</span></div></div>`;
  const f = (label, v, extra = {}) => `<label class="t7pwd-f"><span>${esc(label)}</span>${editCell({ value: v, unit: p.uom, wide: true, ...extra })}</label>`;
  const change = blocked ? '' : `<div class="t7pwd-chg"><span>Chỉ báo sau khi lưu</span>${indicatorBadge(p)}${icon('arrowRight')}${indicatorBadge(after)}</div>`;
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t7pa t7pa--560" role="dialog" aria-modal="true" aria-label="Sửa ngưỡng ${esc(p.name)}">
    <header class="t7pa-h"><div><h2>${esc(p.name)}</h2><p>${esc(p.code)}</p></div><button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t7pa-b">${alert}<div class="t7pwd-now-row"><span><b class="t7-mono">${p.available}</b> ${esc(p.uom)} khả dụng</span>${indicatorBadge(p)}</div>${ruler}
      <div class="t7pwd-fields">${f('Ngưỡng cảnh báo', t, { focus: !err })}${f('Mức tồn mục tiêu', g, { error: err || '' })}</div>${change}</div>
    <footer class="t7pa-f t7pa-f--end">${button('Huỷ', { variant: 'secondary' })}${button('Lưu', { disabled: blocked })}</footer></section></div>`;
}

/** Ca tab Cận hạn có hộp sửa đang mở: state → { id (null = mặc định), days }. */
const EXPIRY_EDIT = { 'expiry-dirty': { id: null, days: '45' }, 'expiry-error': { id: null, days: '0' }, 'expiry-unset': { id: null, days: '' }, 'expiry-product': { id: 'nob', days: '60' } };

/**
 * Tab Cận hạn web (chốt Impeccable Live 2026-12-03 PA2 "Một bảng mọi sản phẩm theo lô"): hàng công cụ tab con | lọc Tất cả · Số ngày riêng ·
 * Có lô cận hạn / hết hạn + ô tìm (tên, mã SP hoặc mã lô); dòng "Số ngày cận hạn mặc định" + nút Sửa (mở webExpiryDialog mặc định);
 * bảng mọi sản phẩm theo lô: số ngày áp dụng ("30 ngày · mặc định" mờ | "60 ngày" + nhãn Riêng), lô gần hạn nhất + HSD, Còn, trạng thái
 * (Cận hạn / Đã hết hạn / Còn xa, "+n lô"); bấm dòng mở hộp sửa số ngày riêng — thay nút + hộp "Thêm sản phẩm" (web không còn).
 * Thêm cho web so với Flutter: liệt kê mọi sản phẩm theo lô, cột lô / còn / trạng thái, lọc, ô tìm.
 */
function expiryTab(s, readOnly, selId) {
  const ov = s === 'expiry-empty' ? [] : POLICY.overrides;
  const own = Object.fromEntries(ov.map((o) => [o.id, Number(o.days)]));
  const def = Number(POLICY.defaultDays);
  const tracked = PRODUCTS.filter((p) => p.lotTracked);
  const lotsOf = (p) => p.lots.map((l) => ({ ...l, left: daysLeft(l.expiry) })).sort((a, b) => a.left - b.left);
  const status = (l, d) => (l.left < 0 ? 'expired' : l.left <= d ? 'near' : 'ok');
  const TONE = { near: ['Cận hạn', 'warning'], expired: ['Đã hết hạn', 'danger'], ok: ['Còn xa', 'neutral'] };
  const rowsData = tracked.map((p) => {
    const d = own[p.id] ?? def; const ls = lotsOf(p);
    const l = ls.find((x) => x.left >= 0 && status(x, d) === 'near') || ls[0];
    const st = !l ? null : ls.some((x) => x.left < 0) ? 'expired' : status(l, d);
    return { p, d, ls, l, st };
  });
  const nAlert = rowsData.filter((r) => r.st === 'near' || r.st === 'expired').length;
  const chev = readOnly ? '' : icon('chevronRight');
  const rows = rowsData.map(({ p, d, ls, l, st }) => `<tr${p.id === selId ? ' class="is-selected"' : ''}><td>${name(p)}</td>
    <td>${own[p.id] != null ? `<span class="t7pe-own"><b class="t7-mono">${d} ngày</b>${badge('Riêng', { tone: 'info', small: true })}</span>` : `<span class="t7pe-inh t7-mono">${d} ngày · mặc định</span>`}</td>
    <td>${l ? `<span class="t7sw-name"><b class="t7-mono t7pe-lc">${esc(l.code)}</b><small>HSD ${esc(l.expiry)}</small></span>` : '<span class="t7pw-unset">Chưa có lô</span>'}</td>
    <td class="is-num t7-mono">${l ? (l.left < 0 ? `quá ${-l.left} ngày` : `${l.left} ngày`) : '—'}</td>
    <td>${st ? badge(TONE[st][0], { tone: TONE[st][1], small: true }) : ''}${ls.length > 1 ? `<small class="t7pe-more">+${ls.length - 1} lô</small>` : ''}</td><td class="t7pw-chev">${chev}</td></tr>`).join('');
  const filters = seg([['Tất cả', tracked.length, true], ['Số ngày riêng', ov.length, false], ['Có lô cận hạn / hết hạn', nAlert, false]]);
  const search = `<div class="t7rr-right"><label class="t7hw-search t7rr-search t7pe-search">${icon('search')}<input type="search" placeholder="Tên, mã sản phẩm hoặc mã lô"><kbd>/</kbd></label></div>`;
  const tool = `<div class="t7k-tool"><div class="t7p2-left">${seg([['Ngưỡng tồn', null, false], ['Cận hạn', null, true]])}<span class="t7p2-sep"></span>${filters}</div>${search}</div>`;
  const defRow = `<div class="t7pe-def${selId === null ? ' is-selected' : ''}"><div><b>Số ngày cận hạn mặc định</b><small>Áp cho mọi sản phẩm không có số ngày riêng.</small></div><b class="t7-mono t7pe-v">${def} ngày</b>${readOnly ? '' : button('Sửa', { variant: 'secondary', size: 'small' })}</div>`;
  const table = `<table class="t7sw-table t7pw-ro t7pe-t${readOnly ? '' : ' t7sw-table--click'}"><thead><tr><th>Sản phẩm theo lô</th><th>Số ngày cận hạn</th><th>Lô gần hạn nhất</th><th class="is-num">Còn</th><th>Trạng thái</th><th></th></tr></thead><tbody>${rows}</tbody></table>`;
  const foot = `<footer class="t7sw-foot t7p2-foot">${hint()}${readOnly ? '' : '<span>Bấm một dòng để đặt số ngày riêng cho sản phẩm</span>'}</footer>`;
  return `${tool}${defRow}${table}${foot}`;
}

/** Số ngày từ hôm nay (01/12/2026) đến HSD; "mm/yyyy" tính cuối tháng. */
const TODAY = Date.UTC(2026, 11, 1);
export function daysLeft(expiry) {
  const a = expiry.split('/').map(Number);
  const t = a.length === 3 ? Date.UTC(a[2], a[1] - 1, a[0]) : Date.UTC(a[1], a[0], 0);
  return Math.round((t - TODAY) / 86400000);
}

/**
 * Hộp sửa số ngày cận hạn (web, 2026-12-02, cùng kiểu hộp có thước của Ngưỡng tồn — người dùng chốt đổi cả tab Cận hạn).
 * id = null → số ngày mặc định (áp cho lô của mọi sản phẩm không có số ngày riêng); id → số ngày riêng của sản phẩm (+ "Dùng mặc định").
 * Thước thời gian Hôm nay → max: vùng cận hạn vàng nhạt tới vạch số ngày, chấm từng lô còn hạn; dòng "Lô cận hạn sau khi lưu".
 */
export function webExpiryDialog({ id = null, days = '' }) {
  const p = id ? byId(id) : null;
  const taken = POLICY.overrides.map((o) => o.id);
  const lots = (p ? [p] : PRODUCTS.filter((x) => x.lotTracked && !taken.includes(x.id)))
    .flatMap((x) => x.lots.filter((l) => !l.expired).map((l) => ({ ...l, p: x, left: daysLeft(l.expiry) })))
    .sort((a, b) => a.left - b.left);
  const err = days !== '' && !(Number(days) > 0) ? 'Số ngày cận hạn phải lớn hơn 0.' : '';
  const n = days === '' || err ? null : Number(days);
  const cur = Number(p ? POLICY.overrides.find((o) => o.id === id)?.days ?? POLICY.defaultDays : POLICY.defaultDays);
  const max = Math.max(n ?? 0, cur, lots[0]?.left ?? 0, 30) * 1.5;
  const pct = (d) => `${Math.min(100, (d / max) * 100).toFixed(1)}%`;
  const inScale = lots.filter((l) => l.left <= max);
  const far = lots.length - inScale.length;
  const ruler = `<div class="t7pwd-ruler" aria-hidden="true"><div class="t7pwd-track">${n != null ? `<i class="t7pwd-low" style="width:${pct(n)}"></i><i class="t7pwd-tick t7pwd-tick--t" style="left:${pct(n)}"><em>${n} ngày</em></i>` : ''}${inScale.map((l) => `<b class="t7pwd-lot${n != null && l.left <= n ? ' is-near' : ''}" style="left:${pct(l.left)}"><em>${esc(l.code)}</em></b>`).join('')}</div><div class="t7pwd-scale"><span>Hôm nay</span><span>${Math.round(max)} ngày${far ? ` · ${far} lô xa hơn` : ''}</span></div></div>`;
  const near = n == null ? [] : lots.filter((l) => l.left <= n);
  const result = err ? '' : n == null
    ? '<div class="t7pwd-chg"><span>Chưa đặt: không đánh dấu lô cận hạn.</span></div>'
    : `<div class="t7pwd-chg t7pwd-chg--list"><span>Lô cận hạn sau khi lưu</span>${near.length ? `<ul>${near.map((l) => `<li><b class="t7-mono">${esc(l.code)}</b>${p ? '' : ` · ${esc(l.p.name)}`} · HSD ${esc(l.expiry)} · còn ${l.left} ngày</li>`).join('')}</ul>` : '<p>Không có lô nào trong khoảng này.</p>'}</div>`;
  const head = p
    ? `<div><h2>${esc(p.name)}</h2><p>${esc(p.code)} · Số ngày cận hạn riêng</p></div>`
    : `<div><h2>Số ngày cận hạn mặc định</h2><p>Áp cho mọi sản phẩm không có số ngày riêng.</p></div>`;
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t7pa t7pa--560" role="dialog" aria-modal="true" aria-label="${p ? `Sửa số ngày cận hạn ${esc(p.name)}` : 'Sửa số ngày cận hạn mặc định'}">
    <header class="t7pa-h">${head}<button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t7pa-b">${ruler}
      <div class="t7pwd-fields"><label class="t7pwd-f"><span>Số ngày cận hạn</span>${editCell({ value: days, unit: 'ngày', wide: true, error: err, focus: !err })}</label>${p ? `<span class="t7pwd-def">Mặc định: ${POLICY.defaultDays} ngày</span>` : ''}</div>${result}</div>
    <footer class="t7pa-f">${p ? button(`Dùng mặc định`, { variant: 'tertiary' }) : ''}<span></span>${button('Huỷ', { variant: 'secondary' })}${button('Lưu', { disabled: !!err })}</footer></section></div>`;
}

/**
 * SCR-062 / 063 web: tab "Chính sách tồn" của trang Kho. Trả { page, overlay }.
 * state như policy.js + ca sheet: edit | impact | thresholds-dirty | thresholds-error → hộp sửa ngưỡng Amox đang mở (web không có lưu hàng loạt nên
 * không có hộp "Lưu n thay đổi?"; tác động nằm trong hộp); conflict | save-error → báo trong hộp; leave. (add-product chỉ iPhone: web chọn sản phẩm ngay trên bảng Cận hạn.)
 * opts.edit = { id, t, g } mở hộp cho sản phẩm khác (webThresholdSingle).
 */
export function webPolicyPage(state, { edit = null } = {}) {
  const card = (inner) => `<section class="t7hw-card t7pw-card">${inner}</section>`;
  const center = (ic, tone, title, desc, action) => card(`<div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(title)}</b><p>${esc(desc)}</p>${action}</div>`);
  const wrap = (body, overlay = '') => ({ page: kho(state === 'staff' ? 'staff' : 'loaded', 'setup', state !== 'staff', body), overlay });
  if (state === 'loading') return wrap(card(`${tabsHead(0)}<div class="t7hw1-skel">${[1, 2, 3, 4].map(() => skeleton(48, { radius: 8 })).join('')}</div>`));
  if (state === 'error') return wrap(center('error', 'danger', 'Không thể tải chính sách', 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', button('Thử lại', { variant: 'secondary' })));
  const readOnly = state === 'staff';
  const tab = EXPIRY.includes(state) ? 1 : 0;
  const top = [
    readOnly ? `<div class="t7pw-note t7pw-note--info">${icon('info')}<span><b>Chỉ chủ cửa hàng thay đổi được chính sách.</b> Bạn có thể xem các mức hiện tại.</span></div>` : '',
  ].join('');
  const alert = {
    conflict: `<div class="t7sw-stale">${icon('alert')}<span><b>Chính sách vừa được cập nhật.</b> Tải lại giá trị hiện hành trước khi lưu thay đổi.</span>${button('Tải lại', { variant: 'secondary', size: 'small' })}</div>`,
    'save-error': `<div class="t7sd-alert">${icon('error')}<span><b>Chưa lưu được chính sách.</b> Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.</span></div>`,
  }[state] || '';
  const dlg = readOnly ? null : edit || EDIT[state] || (alert ? { id: 'amx', t: '20', g: '60' } : null);
  const xdlg = readOnly ? null : EXPIRY_EDIT[state] || null;
  const body = `${top}${card(`${tab === 0 ? thresholdTab(state, readOnly, dlg?.id) : expiryTab(state, readOnly, xdlg ? xdlg.id : undefined)}`)}`;
  const toastHtml = state === 'toast-saved' ? toast('success', `Đã lưu chính sách · Lần ${POLICY.revision + 1}`, '', { bottom: 24 }) : '';
  let overlay = toastHtml;
  if (dlg) overlay = webThresholdDialog({ ...dlg, alert });
  if (xdlg) overlay = webExpiryDialog(xdlg);
  if (state === 'leave') overlay = leaveDialog(true);
  return wrap(body, overlay);
}

/** "Sửa ngưỡng" / "Đặt ngưỡng" từ hộp Chi tiết tồn (người dùng chốt 2026-12-02): web chỉ sửa ngưỡng ở tab Chính sách tồn —
 *  mở tab đó với hộp sửa ngưỡng của đúng sản phẩm (chốt Live 2026-12-02 PA2). Thay trang /warehouse/stock-policy/product/:id.
 *  state: default | filled | error | staff | loading | denied | not-found */
export function webThresholdSingle(state) {
  if (state === 'loading') return webPolicyPage(state);
  if (state === 'not-found') {
    const r = webPolicyPage('thresholds');
    return { ...r, overlay: toast('danger', 'Không tìm thấy sản phẩm', 'Sản phẩm có thể đã bị xoá hoặc ngừng theo dõi tồn.', { bottom: 24 }) };
  }
  const E = { default: { id: 'oxy' }, filled: { id: 'oxy', t: '5', g: '20' }, error: { id: 'amx', t: '50', g: '30' } }[state];
  return webPolicyPage('thresholds', { edit: E });
}
```

### iPhone — trang, tab Ngưỡng tồn / Cận hạn, sheet sửa ngưỡng, sheet Thêm, sheet số ngày riêng, trang một SP, luật lỗi (nhánh web của file này là app cũ — không dựng) — `app/policy.js:1-319`

```js
// SCR-062 / 063 Chính sách tồn & cận hạn (CAP-01 rút gọn) + trang ngưỡng một sản phẩm — vẽ đúng Flutter:
//   apps/erp/lib/features/inventory/presentation/stock_policy/{stock_policy_page, stock_threshold_tab, near_expiry_tab,
//   threshold_edit_sheet, threshold_impact_sheet, near_expiry_add_sheet, stock_threshold_single_page}.dart
// Thân bó 1024 (web), thanh đáy bó 1024. Tab "Ngưỡng tồn": web sửa tại ô (K7EditCell) + thanh đáy "Huỷ thay đổi | Lưu thay đổi (n)";
// iPhone không có thanh đáy — bấm thẻ mở sheet sửa một sản phẩm (lưu ngay). Tab "Cận hạn": thanh đáy "Lưu thay đổi" ở cả hai khổ.
import { adaptiveSheet, banner, icon, bottomBarBox, button, confirmDialog, esc, filterChips, inventoryFooter, invDenied, invEmpty, invLoading, invLocked, invStale,
  editCell, listRow, segmented, table, toast } from './ds.js';
import { PRODUCTS, POLICY, byId, hasExpired, hasNear, stockIndicators } from './data.js';
import { indicatorBadge, invPage } from './stock.js';

const ROW_ERR = 'Mục tiêu phải lớn hơn hoặc bằng ngưỡng.';
const DAYS_ERR = 'Số ngày cận hạn phải lớn hơn 0.';

/** thresholdRowError */
export function thresholdRowError(t, g, configured) {
  const ts = String(t).trim(); const gs = String(g).trim();
  if (!ts && !gs) return configured ? ROW_ERR : null;
  if (!ts || !gs) return ROW_ERR;
  const ti = Number(ts); const gi = Number(gs);
  if (!Number.isInteger(ti) || !Number.isInteger(gi) || ti < 0 || gi < ti) return ROW_ERR;
  return null;
}

/** Bản nháp web theo ca: { id: [ngưỡng, mục tiêu] }. */
const DRAFTS = {
  'thresholds-dirty': { amx: ['20', '60'], oxy: ['5', '20'] },
  'thresholds-error': { amx: ['20', '10'] },
  'edit-sheet': { amx: ['20', '60'] },
  impact: { amx: ['20', '60'], oxy: ['5', '20'] },
};

const nameCell = (p, dirty) => `<div class="t7-cellname t7-cellname--dot">${dirty ? '<i class="t7-dirty" aria-label="Đã sửa"></i>' : ''}<span><b>${esc(p.name)}</b><small>${esc(p.code)}</small></span></div>`;
const applied = (p, d) => (d ? { ...p, threshold: Number(d[0]), target: Number(d[1]) } : p);

/**
 * iPhone tab Ngưỡng tồn (chốt Impeccable Live 2026-12-05, PA1 "Thước ngưỡng" — CSS .t7thm): chip viên Tất cả n | Chưa có ngưỡng n; nhóm iOS mỗi sản phẩm:
 * tên + nhãn chỉ báo; thước (vùng dưới ngưỡng vàng nhạt, khả dụng xanh / vàng khi ≤ ngưỡng, vạch đen = mục tiêu); "Khả dụng a · Ngưỡng t · Mục tiêu g đvt" mono.
 * Chưa có ngưỡng → "Chưa có ngưỡng · Đặt ngưỡng". Bấm dòng mở sheet sửa (nhân viên: không ›, không "Đặt ngưỡng").
 */
function mobileThresholds(visible, total, unsetCount, filter, readOnly) {
  const chip = (k, t, n) => `<button type="button" aria-pressed="${filter === k}"${filter === k ? ' class="is-on"' : ''}>${t} <b>${n}</b></button>`;
  const chips = `<div class="t7thm-chips">${chip('all', 'Tất cả', total)}${chip('unset', 'Chưa có ngưỡng', unsetCount)}</div>`;
  const nav = readOnly ? '' : icon('chevronRight');
  const ruler = (p) => { const max = Math.max(p.target, p.available, 1) * 1.15; const pc = (n) => Math.min(100, n / max * 100).toFixed(1);
    return `<div class="t7thm-rule" aria-hidden="true"><span class="t7thm-low" style="width:${pc(p.threshold)}%"></span><span class="t7thm-fill${p.available <= p.threshold ? ' is-low' : ''}" style="width:${pc(p.available)}%"></span><i style="left:${pc(p.target)}%"></i></div>`; };
  const row = (p) => (p.threshold == null
    ? `<li${readOnly ? '' : ' role="button"'}><div class="t7thm-t"><b>${esc(p.name)}</b><span class="t7thm-unset">Chưa có ngưỡng${readOnly ? '' : ' · <a>Đặt ngưỡng</a>'}</span></div>${nav}</li>`
    : `<li${readOnly ? '' : ' role="button"'}><div class="t7thm-t"><div class="t7thm-l"><b>${esc(p.name)}</b>${indicatorBadge(p)}</div>${ruler(p)}<span class="t7-mono t7thm-nums">Khả dụng <b>${p.available}</b> · Ngưỡng ${p.threshold} · Mục tiêu ${p.target} ${esc(p.uom)}</span></div>${nav}</li>`);
  const content = visible.length ? `<ul class="t7thm-group">${visible.map(row).join('')}</ul>`
    : invEmpty({ title: 'Không còn sản phẩm nào chưa có ngưỡng', desc: 'Mọi sản phẩm đã có ngưỡng cảnh báo.', action: 'Xem tất cả', fill: false });
  return `<div class="t7thm">${chips}${content}<p class="t7thm-note">Thay đổi chính sách không làm đổi số tồn.</p></div>`;
}

function thresholdTab(state, wide, readOnly) {
  const drafts = DRAFTS[state] || {};
  const allConfigured = state === 'unset-empty';
  const list = PRODUCTS.map((p) => (allConfigured && p.threshold == null ? { ...p, threshold: 3, target: 12 } : p));
  const unsetCount = list.filter((p) => p.threshold == null).length;
  const filter = state === 'unset' || state === 'unset-empty' ? 'unset' : 'all';
  const visible = filter === 'all' ? list : list.filter((p) => p.threshold == null);
  if (!wide) return mobileThresholds(visible, list.length, unsetCount, filter, readOnly);
  const chips = filterChips([['all', 'Tất cả', list.length], ['unset', 'Chưa có ngưỡng', unsetCount]], filter);
  let content;
  if (!visible.length) {
    content = invEmpty({ title: 'Không còn sản phẩm nào chưa có ngưỡng', desc: 'Mọi sản phẩm đã có ngưỡng cảnh báo.', action: 'Xem tất cả', fill: false });
  } else if (wide) {
    content = table([
      { label: 'Sản phẩm' }, { label: 'ĐVT' }, { label: 'Khả dụng', numeric: true }, { label: 'Ngưỡng cảnh báo', numeric: true, w: '168px' }, { label: 'Mức tồn mục tiêu', numeric: true, w: '168px' }, { label: 'Chỉ báo' },
    ], visible.map((p) => {
      const d = drafts[p.id];
      const t = d ? d[0] : p.threshold ?? ''; const g = d ? d[1] : p.target ?? '';
      const err = thresholdRowError(t, g, p.threshold != null);
      return [nameCell(p, !!d), `<span class="t7-cell14">${esc(p.uom)}</span>`, `<span class="t7-mono t7-cell14">${p.available}</span>`,
        editCell({ value: t, unit: p.uom, disabled: readOnly, wide: true }), editCell({ value: g, unit: p.uom, disabled: readOnly, error: err || '', wide: true }),
        indicatorBadge(applied(p, d))];
    }), { cls: 't7-table--edit' });
  } else {
    content = `<div class="t7-stack8">${visible.map((p) => listRow({
      title: p.name, subtitle: p.threshold != null ? `Ngưỡng ${p.threshold} · Mục tiêu ${p.target} ${p.uom}` : 'Chưa có ngưỡng',
      trailing: `<span class="t7-maxw150">${indicatorBadge(p)}</span>`, nav: !readOnly, asCard: true,
    })).join('')}</div>`;
  }
  return `${chips}<i class="t7-gap" style="height:12px"></i>${content}<i class="t7-gap" style="height:12px"></i><p class="t7-note12">Thay đổi chính sách không làm đổi số tồn.</p>`;
}

/**
 * iPhone tab Cận hạn (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS" — CSS .t7exm): nhóm "Mặc định cho mọi sản phẩm" — dòng Số ngày cận hạn + ô số "n ngày" bên phải;
 * câu dưới ("Lô còn ≤ n ngày tới hạn dùng sẽ được đánh dấu cận hạn." / chưa đặt / lỗi đỏ). Nhóm "Sản phẩm có số ngày riêng n": tên, "mã · mặc định n ngày" | "x ngày" ›
 * (bấm mở — "Dùng mặc định" nằm trong đó, không hiện sẵn), dòng cuối "+ Thêm sản phẩm". Nhân viên: ô xám, không ›, không thêm. Thanh đáy Lưu thay đổi giữ nguyên.
 */
function mobileExpiry(days, daysErr, overrides, readOnly) {
  const set = !!days.trim();
  const cap = daysErr ? `<p class="t7exm-cap is-err">${esc(daysErr)}</p>` : `<p class="t7exm-cap">${set ? `Lô còn ≤ ${esc(days)} ngày tới hạn dùng sẽ được đánh dấu cận hạn.` : 'Chưa đặt: không đánh dấu lô cận hạn.'}</p>`;
  const def = `<h3 class="t7exm-sec">Mặc định cho mọi sản phẩm</h3><ul class="t7exm-group"><li><span class="t7exm-k">Số ngày cận hạn</span><span class="t7exm-in${daysErr ? ' is-err' : ''}${readOnly ? ' is-off' : ''}"><b class="t7-mono">${esc(days)}</b><small>ngày</small></span></li></ul>${cap}`;
  const rows = overrides.map((o) => { const p = byId(o.id); return `<li${readOnly ? '' : ' role="button"'}><div class="t7exm-t"><b>${esc(p.name)}</b><span>${esc(p.code)}${set && !daysErr ? ` · mặc định ${esc(days)} ngày` : ''}</span></div><b class="t7-mono t7exm-v">${esc(o.days)} ngày</b>${readOnly ? '' : icon('chevronRight')}</li>`; }).join('');
  const empty = overrides.length ? '' : '<li class="t7exm-none">Chưa có sản phẩm nào có chính sách riêng.</li>';
  const add = readOnly ? '' : `<li role="button" class="t7exm-add">${icon('plus')}<span>Thêm sản phẩm</span></li>`;
  const own = `<h3 class="t7exm-sec">Sản phẩm có số ngày riêng <span>${overrides.length}</span></h3>${rows || empty || add ? `<ul class="t7exm-group">${rows}${empty}${add}</ul>` : ''}`;
  return `<div class="t7exm">${def}${own}<p class="t7exm-note">Thay đổi chính sách không làm đổi số tồn.</p></div>`;
}

function expiryTab(state, wide, readOnly) {
  const days = { 'expiry-dirty': '45', 'expiry-error': '0', 'expiry-unset': '' }[state] ?? POLICY.defaultDays;
  const overrides = state === 'expiry-empty' ? [] : POLICY.overrides;
  const daysErr = days.trim() && !(Number.isInteger(Number(days)) && Number(days) > 0) ? DAYS_ERR : '';
  if (!wide) return mobileExpiry(days, daysErr, overrides, readOnly);
  const ovRows = overrides.map((o) => ({ p: byId(o.id), days: o.days }));
  const list = !ovRows.length
    ? '<p class="t7-note12 t7-padv8">Chưa có sản phẩm nào có chính sách riêng.</p>'
    : `${wide
      ? table([{ label: 'Sản phẩm' }, { label: 'Số ngày', numeric: true, w: '200px' }, { label: '' }], ovRows.map(({ p, days: dd }) => [
        nameCell(p, false), editCell({ value: dd, unit: 'ngày', disabled: readOnly, wide: true }), `<div class="t7-right">${button('Dùng mặc định', { variant: 'tertiary', disabled: readOnly })}</div>`]), { cls: 't7-table--edit' })
      : `<div class="t7-stack8">${ovRows.map(({ p, days: dd }) => `<div class="t7-card t7-card--pad12"><div class="t7-ovhead"><span><b>${esc(p.name)}</b><small>${esc(p.code)}</small></span>${readOnly ? '' : button('Dùng mặc định', { variant: 'tertiary' })}</div><i class="t7-gap" style="height:8px"></i>${editCell({ value: dd, unit: 'ngày', disabled: readOnly })}</div>`).join('')}</div>`}<i class="t7-gap" style="height:8px"></i>`;
  return `<h3 class="t7-h15">Mặc định cho mọi sản phẩm</h3><i class="t7-gap" style="height:8px"></i>
    <span class="t7-flabel13">Số ngày cận hạn</span><i class="t7-gap" style="height:4px"></i>
    ${editCell({ value: days, unit: 'ngày', error: daysErr, disabled: readOnly, maxW: wide ? 200 : null, wide })}<i class="t7-gap" style="height:4px"></i>
    <p class="t7-note12">${days.trim() ? 'Tính từ ngày hiện tại đến hạn dùng.' : 'Chưa đặt: không đánh dấu lô cận hạn.'}</p>
    <i class="t7-gap" style="height:16px"></i><h3 class="t7-h15">Sản phẩm có chính sách riêng</h3><i class="t7-gap" style="height:8px"></i>
    ${list}${readOnly ? '' : `<i class="t7-gap" style="height:8px"></i><div class="${wide ? 't7-start' : ''}">${button('Thêm sản phẩm', { variant: 'secondary', full: !wide })}</div>`}
    <i class="t7-gap" style="height:12px"></i><p class="t7-note12">Thay đổi chính sách không làm đổi số tồn.</p>`;
}

const EXPIRY_STATES = ['expiry', 'expiry-dirty', 'expiry-error', 'expiry-unset', 'expiry-empty', 'add-product'];

/**
 * SCR-062 / 063. state: thresholds | thresholds-dirty | thresholds-error | unset | unset-empty | expiry | expiry-dirty | expiry-error |
 * expiry-unset | expiry-empty | staff | conflict | save-error | toast-saved | loading | denied | error
 */
export function policyPage(state, v, { base } = {}) {
  const wide = v.width >= 1024;
  const page = (body, bottom = '', toastHtml = '', center = false) => invPage({ title: 'Chính sách tồn & cận hạn', backLabel: 'Quay về Kho', body, wide, maxW: 1024, bottom, toastHtml, center });
  if (state === 'loading') return page(invLoading(['card', 'row', 'row', 'row']));
  if (state === 'error') return page(invEmpty({ title: 'Không thể tải chính sách', desc: 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', action: 'Thử lại', fill: false }), '', '', true);
  const s = base || state;
  const readOnly = s === 'staff';
  const tab = EXPIRY_STATES.includes(s) ? 1 : 0;
  const top = [
    readOnly ? invLocked('Chỉ chủ cửa hàng thay đổi được chính sách.', 'Bạn có thể xem các mức hiện tại.') : '',
    s === 'conflict' ? invStale('Chính sách vừa được cập nhật', 'Tải lại giá trị hiện hành trước khi lưu thay đổi.', 'Tải lại') : '',
    s === 'save-error' ? banner('error', 'Chưa lưu được chính sách', 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', { footer: button('Thử lại', { variant: 'secondary' }) }) : '',
  ].filter(Boolean).map((h) => `${h}<i class="t7-gap" style="height:12px"></i>`).join('');
  const seg = wide ? segmented(['Ngưỡng tồn', 'Cận hạn'], tab) : `<div class="t7thm-seg" role="tablist">${['Ngưỡng tồn', 'Cận hạn'].map((t, i) => `<button type="button" role="tab" aria-selected="${i === tab}"${i === tab ? ' class="is-on"' : ''}>${t}</button>`).join('')}</div>`;
  const body = `${top}${seg}<i class="t7-gap" style="height:12px"></i>${tab === 0 ? thresholdTab(s, wide, readOnly) : expiryTab(s, wide, readOnly)}`;

  let bottom = '';
  if (!readOnly) {
    if (tab === 0 && wide) {
      const n = Object.keys(DRAFTS[s] || {}).length;
      const hasErr = s === 'thresholds-error';
      bottom = bottomBarBox(inventoryFooter([{ label: 'Huỷ thay đổi', disabled: !n }, { label: `Lưu thay đổi (${n})`, primary: true, disabled: !n || hasErr }], true), 1024);
    } else if (tab === 1) {
      const dirty = s === 'expiry-dirty' || s === 'expiry-unset';
      bottom = bottomBarBox(inventoryFooter([{ label: 'Lưu thay đổi', primary: true, disabled: !dirty || s === 'expiry-error' }], wide), wide ? 1024 : null);
    }
  }
  const toastHtml = state === 'toast-saved' ? toast('success', `Đã lưu chính sách · Lần ${POLICY.revision + 1}`, '', { bottom: wide || tab === 1 ? 84 : 14 }) : '';
  return page(body, bottom, toastHtml);
}

// ---------------------------------------------------------------- sheet / hộp
/**
 * iPhone sheet sửa ngưỡng (chốt Impeccable Live 2026-12-05, PA1 "Thước + hai ô cạnh nhau" — CSS .t7tem): nền canvas, đầu tên SP + "mã · Khả dụng n đvt" + × tròn (thay Huỷ);
 * thẻ thước (dưới ngưỡng vàng nhạt, chấm khả dụng có số, vạch đen mục tiêu) + chú thích; hai ô Ngưỡng cảnh báo | Mức tồn mục tiêu cạnh nhau (lỗi: ô đỏ + câu lỗi);
 * dòng "Sau khi lưu: chỉ báo hiện tại → chỉ báo mới"; một nút Lưu (mờ khi trống / lỗi).
 */
function mobileThresholdSheet(p, t, g, err, blocked, preview) {
  const tn = Number(t); const gn = Number(g);
  const max = Math.max(gn || 0, tn || 0, p.available, 1) * 1.25; const pc = (n) => Math.min(100, n / max * 100).toFixed(1);
  const rule = `<div class="t7tem-card"><div class="t7tem-rule" aria-hidden="true">${t.trim() ? `<span class="t7tem-low" style="width:${pc(tn)}%"></span>` : ''}<span class="t7tem-av" style="left:${pc(p.available)}%"><b class="t7-mono">${p.available}</b></span>${g.trim() && !err ? `<i class="t7tem-tg" style="left:${pc(gn)}%"></i>` : ''}</div>
    <div class="t7tem-leg"><span><i class="is-low"></i>Dưới ngưỡng</span><span><i class="is-av"></i>Khả dụng</span><span><i class="is-tg"></i>Mục tiêu</span></div></div>`;
  const field = (label, val, bad) => `<label><span>${label}</span><span class="t7tem-in${bad ? ' is-err' : ''}"><b class="t7-mono">${esc(val)}</b><small>${esc(p.uom)}</small></span></label>`;
  const two = `<div class="t7tem-two">${field('Ngưỡng cảnh báo', t, false)}${field('Mức tồn mục tiêu', g, !!err)}</div>${err ? `<p class="t7tem-err">${esc(err)}</p>` : ''}`;
  const after = preview ? `<div class="t7tem-after"><span>Sau khi lưu</span><span class="t7tem-chg">${indicatorBadge(p)}${icon('arrowRight')}<span class="${preview === 'Không có cảnh báo' ? 't7tem-ok' : 't7tem-warn'}">${esc(preview)}</span></span></div>` : '';
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7tem" role="dialog" aria-modal="true" aria-label="${esc(p.name)}"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <div class="t7tem-head"><div><h2>${esc(p.name)}</h2><p>${esc(p.code)} · Khả dụng ${p.available} ${esc(p.uom)}</p></div><button type="button" class="t7tem-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t7tem-body">${rule}${two}${after}</div><div class="t7tem-act">${button('Lưu', { full: true, disabled: blocked })}</div></section></div>`;
}

/** ThresholdEditSheet (iPhone: bấm thẻ ở tab Ngưỡng tồn). */
export function thresholdEditSheet(windowWidth, { id = 'amx', t = '20', g = '60' } = {}) {
  const p = byId(id);
  const err = thresholdRowError(t, g, p.threshold != null);
  const blocked = (!t.trim() && !g.trim()) || !!err;
  const inds = stockIndicators({ available: p.available, threshold: Number(t), hasExpired: hasExpired(p), hasNearExpiry: hasNear(p) });
  const order = [['out', 'Hết hàng'], ['expired', 'Có lô hết hạn'], ['low', 'Tồn thấp'], ['nearExpiry', 'Có lô cận hạn']];
  const preview = blocked ? '' : (order.find(([k]) => inds.includes(k)) || [null, 'Không có cảnh báo'])[1];
  if (windowWidth < 1024) return mobileThresholdSheet(p, t, g, err, blocked, preview);
  const body = `<div class="t7-pad16all">
    <p class="t7-body14">Khả dụng ${p.available} ${esc(p.uom)}</p><i class="t7-gap" style="height:12px"></i>
    <span class="t7-flabel13">Ngưỡng cảnh báo</span><i class="t7-gap" style="height:4px"></i>${editCell({ value: t, unit: p.uom, wide: windowWidth >= 1024 })}
    <i class="t7-gap" style="height:12px"></i><span class="t7-flabel13">Mức tồn mục tiêu</span><i class="t7-gap" style="height:4px"></i>${editCell({ value: g, unit: p.uom, error: err || '', wide: windowWidth >= 1024 })}
    ${preview ? `<i class="t7-gap" style="height:12px"></i><p class="t7-body14">Sau khi lưu: ${esc(preview)}</p>` : ''}
    <i class="t7-gap" style="height:16px"></i><div class="t7-acts">${button('Huỷ', { variant: 'secondary' })}${button('Lưu', { disabled: blocked })}</div></div>`;
  return adaptiveSheet(windowWidth, body, { title: p.name });
}

/** ThresholdImpactSheet (web: "Lưu thay đổi (n)"). */
export function impactSheet(windowWidth) {
  const drafts = DRAFTS.impact;
  const ids = Object.keys(drafts);
  const low = (list) => list.filter((p) => stockIndicators({ available: p.available, threshold: p.threshold, hasExpired: hasExpired(p), hasNearExpiry: hasNear(p) }).includes('low')).length;
  const before = low(PRODUCTS);
  const after = low(PRODUCTS.map((p) => applied(p, drafts[p.id])));
  const lines = PRODUCTS.filter((p) => ids.includes(p.id)).map((p) => {
    const d = drafts[p.id];
    const old = p.threshold != null ? `${p.threshold} / ${p.target}` : 'chưa có';
    return `<p class="t7-body14 t7-mb8"><b>${esc(p.name)}</b>: ${esc(old)} → ${d[0]} / ${d[1]} ${esc(p.uom)}</p>`;
  }).join('');
  const body = `<div class="t7-pad16all">${lines}<i class="t7-gap" style="height:8px"></i><p class="t7-body14">Tồn thấp: ${before} → ${after} sản phẩm</p><i class="t7-gap" style="height:4px"></i>
    <p class="t7-note12">Thay đổi chính sách không làm đổi số tồn.</p><i class="t7-gap" style="height:16px"></i>
    <div class="t7-acts">${button('Huỷ', { variant: 'secondary' })}${button('Lưu chính sách')}</div></div>`;
  return adaptiveSheet(windowWidth, body, { title: `Lưu ${ids.length} thay đổi?` });
}

/** NearExpiryAddSheet: sản phẩm theo lô chưa có chính sách riêng. */
/** Hạn lô "dd/MM/yyyy" hoặc "MM/yyyy" → số ngày từ hôm nay 01/12/2026 (MM/yyyy tính từ mùng 1). */
const expiryDays = (txt) => { const pp = txt.split('/').map(Number); const [d, m, y] = pp.length === 2 ? [1, pp[0], pp[1]] : pp; return Math.round((Date.UTC(y, m - 1, d) - Date.UTC(2026, 11, 1)) / 864e5); };
/**
 * iPhone sheet Thêm sản phẩm (chốt Impeccable Live 2026-12-05, PA1 "Tìm + nhóm iOS" — CSS .t7apm): nền canvas, "Thêm sản phẩm" + phụ đề + × tròn (bỏ Đóng);
 * ô tìm "Tìm sản phẩm theo tên hoặc mã"; nhóm iOS: tên, "mã · n lô · hạn gần nhất dd/MM/yyyy" ›; câu "Chỉ hiện sản phẩm quản lý theo lô và chưa có số ngày riêng."
 */
function mobileAddProductSheet(options) {
  const rows = options.map((p) => { const near = [...p.lots].sort((a, b) => expiryDays(a.expiry) - expiryDays(b.expiry))[0];
    return `<li role="button"><div class="t7apm-t"><b>${esc(p.name)}</b><span>${esc(p.code)} · ${p.lots.length} lô${near ? ` · hạn gần nhất <span class="t7-mono">${esc(near.expiry)}</span>` : ''}</span></div>${icon('chevronRight')}</li>`; }).join('');
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7apm" role="dialog" aria-modal="true" aria-label="Thêm sản phẩm"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <div class="t7apm-head"><div><h2>Thêm sản phẩm</h2><p>Chọn sản phẩm để đặt số ngày cận hạn riêng</p></div><button type="button" class="t7apm-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t7apm-body"><div class="t7apm-search">${icon('search')}<span>Tìm sản phẩm theo tên hoặc mã</span></div><ul class="t7apm-group">${rows}</ul>
    <p class="t7apm-cap">Chỉ hiện sản phẩm quản lý theo lô và chưa có số ngày riêng.</p></div></section></div>`;
}
export function addProductSheet(windowWidth) {
  const taken = POLICY.overrides.map((o) => o.id);
  const options = PRODUCTS.filter((p) => p.lotTracked && !taken.includes(p.id));
  if (windowWidth < 1024) return mobileAddProductSheet(options);
  const body = `<div class="t7-pad16all"><div class="t7-stack8">${options.map((p) => listRow({ title: p.name, subtitle: p.code })).join('')}</div>
    <i class="t7-gap" style="height:16px"></i><div class="t7-acts">${button('Đóng', { variant: 'secondary' })}</div></div>`;
  return adaptiveSheet(windowWidth, body, { title: 'Thêm sản phẩm' });
}

/**
 * iPhone sheet sửa số ngày cận hạn riêng (rà luồng 2026-12-06, người dùng chốt — cùng khung sheet sửa ngưỡng .t7tem, thước như hộp web webExpiryDialog .t7pwd-):
 * mở từ dòng "Sản phẩm có số ngày riêng" hoặc khi chọn sản phẩm ở sheet Thêm sản phẩm. Đầu tên + "mã · Số ngày cận hạn riêng" + × tròn;
 * thẻ thước Hôm nay → n ngày (vùng cận hạn vàng nhạt tới vạch số ngày, chấm từng lô còn hạn, lô trong vùng màu vàng); ô Số ngày cận hạn + "Mặc định: 30 ngày";
 * "Lô cận hạn sau khi lưu" (danh sách lô / "Không có lô nào…"); dòng "Nâng cao" gập (phụ đề "Dùng mặc định (30 ngày)" — mở ra mới có nút bỏ số ngày riêng, không hiện sẵn); Lưu (mờ khi chưa đổi hoặc số ngày sai).
 */
export function expiryProductSheet(windowWidth, { id = 'nob', days = '60' } = {}) {
  const p = byId(id);
  const cur = POLICY.overrides.find((o) => o.id === id)?.days;
  const lots = p.lots.filter((l) => !l.expired).map((l) => ({ ...l, left: expiryDays(l.expiry) })).sort((a, b) => a.left - b.left);
  const err = days !== '' && !(Number.isInteger(Number(days)) && Number(days) > 0) ? DAYS_ERR : '';
  const n = days === '' || err ? null : Number(days);
  const max = Math.max(n ?? 0, Number(cur ?? POLICY.defaultDays), lots[0]?.left ?? 0, 30) * 1.5;
  const pct = (d) => `${Math.min(100, (d / max) * 100).toFixed(1)}%`;
  const inScale = lots.filter((l) => l.left <= max);
  const far = lots.length - inScale.length;
  const ruler = `<div class="t7tem-card t7epm-card"><div class="t7pwd-ruler" aria-hidden="true"><div class="t7pwd-track">${n != null ? `<i class="t7pwd-low" style="width:${pct(n)}"></i><i class="t7pwd-tick t7pwd-tick--t" style="left:${pct(n)}"><em>${n} ngày</em></i>` : ''}${inScale.map((l) => `<b class="t7pwd-lot${n != null && l.left <= n ? ' is-near' : ''}" style="left:${pct(l.left)}"><em>${esc(l.code)}</em></b>`).join('')}</div><div class="t7pwd-scale"><span>Hôm nay</span><span>${Math.round(max)} ngày${far ? ` · ${far} lô xa hơn` : ''}</span></div></div></div>`;
  const field = `<div class="t7tem-two t7epm-one"><label><span>Số ngày cận hạn</span><span class="t7tem-in${err ? ' is-err' : ''}"><b class="t7-mono">${esc(days || '—')}</b><small>ngày</small></span></label><span class="t7epm-def">Mặc định: ${POLICY.defaultDays} ngày</span></div>${err ? `<p class="t7tem-err">${esc(err)}</p>` : ''}`;
  const near = n == null ? [] : lots.filter((l) => l.left <= n);
  const result = err ? '' : `<div class="t7tem-after t7epm-after"><span>Lô cận hạn sau khi lưu</span>${near.length ? `<ul>${near.map((l) => `<li><b class="t7-mono">${esc(l.code)}</b> · HSD <span class="t7-mono">${esc(l.expiry)}</span> · còn ${l.left} ngày</li>`).join('')}</ul>` : '<p>Không có lô nào trong khoảng này.</p>'}</div>`;
  const unchanged = cur != null && String(cur) === days;
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7tem t7epm" role="dialog" aria-modal="true" aria-label="Số ngày cận hạn riêng ${esc(p.name)}"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <div class="t7tem-head"><div><h2>${esc(p.name)}</h2><p>${esc(p.code)} · Số ngày cận hạn riêng</p></div><button type="button" class="t7tem-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t7tem-body">${ruler}${field}${result}${cur != null ? `<button type="button" class="t7epm-adv" aria-expanded="false"><span><b>Nâng cao</b><small>Dùng mặc định (${POLICY.defaultDays} ngày)</small></span>${icon('chevronDown')}</button>` : ''}</div><div class="t7tem-act">${button('Lưu', { full: true, disabled: unchanged || !!err })}</div></section></div>`;
}

/** showVConfirmDialog khi rời trang còn thay đổi chưa lưu. */
export const leaveDialog = (wide) => confirmDialog({ title: 'Bỏ thay đổi chưa lưu?', message: 'Các giá trị vừa sửa sẽ không được lưu.', cancel: 'Ở lại', action: 'Bỏ thay đổi', destructive: true, wide });

// ---------------------------------------------------------------- trang ngưỡng một sản phẩm (/warehouse/stock-policy/product/:id)
const SINGLE = { default: ['oxy', '', ''], filled: ['oxy', '5', '20'], error: ['amx', '50', '30'], staff: ['amx', '50', '80'] };

/**
 * iPhone trang ngưỡng một SP (chốt Impeccable Live 2026-12-05, PA1 "Giống sheet sửa ngưỡng" — CSS .t7tem + .t7sgm): thẻ "Khả dụng n đvt" số lớn + chỉ báo hiện tại;
 * thẻ thước (dưới ngưỡng vàng nhạt, chấm khả dụng, vạch mục tiêu) + chú thích; hai ô Ngưỡng cảnh báo | Mức tồn mục tiêu (trống "—" mờ; lỗi đỏ + câu lỗi; nhân viên xám);
 * trống → câu "Nhập ngưỡng để được cảnh báo khi khả dụng xuống thấp."; có số hợp lệ → "Sau khi lưu: hiện tại → mới". Thanh đáy Lưu (nhân viên: banner chỉ xem, không thanh đáy).
 */
function mobileSingleBody(p, t, g, err, preview, readOnly) {
  const tn = Number(t); const gn = Number(g);
  const max = Math.max(gn || 0, tn || 0, p.available, 1) * (t.trim() || g.trim() ? 1.25 : 2); const pc = (n) => Math.min(100, n / max * 100).toFixed(1);
  const top = `<div class="t7sgm-top"><div><small>Khả dụng</small><b class="t7-mono">${p.available} <span>${esc(p.uom)}</span></b></div>${indicatorBadge(p)}</div>`;
  const rule = `<div class="t7tem-card"><div class="t7tem-rule" aria-hidden="true">${t.trim() ? `<span class="t7tem-low" style="width:${pc(tn)}%"></span>` : ''}<span class="t7tem-av" style="left:${pc(p.available)}%"><b class="t7-mono">${p.available}</b></span>${g.trim() && !err ? `<i class="t7tem-tg" style="left:${pc(gn)}%"></i>` : ''}</div>
    <div class="t7tem-leg"><span><i class="is-low"></i>Dưới ngưỡng</span><span><i class="is-av"></i>Khả dụng</span><span><i class="is-tg"></i>Mục tiêu</span></div></div>`;
  const field = (label, val, bad) => `<label><span>${label}</span><span class="t7tem-in${bad ? ' is-err' : ''}${readOnly ? ' is-off' : ''}${val.trim() ? '' : ' is-empty'}"><b class="t7-mono">${val.trim() ? esc(val) : '—'}</b><small>${esc(p.uom)}</small></span></label>`;
  const two = `<div class="t7tem-two">${field('Ngưỡng cảnh báo', t, false)}${field('Mức tồn mục tiêu', g, !!err)}</div>${err ? `<p class="t7tem-err">${esc(err)}</p>` : ''}`;
  const after = preview && !readOnly ? `<div class="t7tem-after"><span>Sau khi lưu</span><span class="t7tem-chg">${indicatorBadge(p)}${icon('arrowRight')}<span class="${preview === 'Không có cảnh báo' ? 't7tem-ok' : 't7tem-warn'}">${esc(preview)}</span></span></div>` : '';
  const hint = !t.trim() && !g.trim() ? '<p class="t7sgm-cap">Nhập ngưỡng để được cảnh báo khi khả dụng xuống thấp.</p>' : '';
  const lock = readOnly ? `${invLocked('Chỉ chủ cửa hàng thay đổi được chính sách.', 'Bạn có thể xem các mức hiện tại.')}<i class="t7-gap" style="height:12px"></i>` : '';
  return `<div class="t7tem t7sgm">${lock}${top}${rule}${two}${hint}${after}<p class="t7sgm-note">Thay đổi chính sách không làm đổi số tồn.</p></div>`;
}

/** state: default | filled | error | staff | loading | denied | not-found (VAppBar showBackButton: nút ← mặc định chevronLeft). */
export function singlePage(state, v) {
  const wide = v.width >= 1024;
  const bare = (title, body, center = true) => invPage({ title, body, wide, maxW: 560, center, backIcon: 'chevronLeft' });
// Rà luồng 2026-12-06 (mục 17): mọi ca của một màn dùng cùng tiêu đề với ca thường.
  if (state === 'loading') return invPage({ title: byId(SINGLE.default[0]).name, body: invLoading(), wide, maxW: 560, backIcon: 'chevronLeft' });
  if (state === 'not-found') return bare('Ngưỡng tồn', '<p class="t7-body14 t7-center">Sản phẩm không tồn tại.</p>');
  const [id, t0, g0] = SINGLE[state];
  const p = byId(id);
  const t = state === 'staff' ? String(p.threshold) : t0;
  const g = state === 'staff' ? String(p.target) : g0;
  const readOnly = state === 'staff';
  const err = thresholdRowError(t, g, p.threshold != null);
  const blocked = (!t.trim() && !g.trim()) || !!err;
  const inds = stockIndicators({ available: p.available, threshold: Number(t), hasExpired: hasExpired(p), hasNearExpiry: hasNear(p) });
  const order = [['out', 'Hết hàng'], ['expired', 'Có lô hết hạn'], ['low', 'Tồn thấp'], ['nearExpiry', 'Có lô cận hạn']];
  const preview = blocked ? '' : (order.find(([k]) => inds.includes(k)) || [null, 'Không có cảnh báo'])[1];
  if (!wide) {
    const bottom = readOnly ? '' : bottomBarBox(inventoryFooter([{ label: 'Lưu', primary: true, disabled: blocked }], false), null);
    return invPage({ title: p.name, subtitle: 'Ngưỡng tồn', body: mobileSingleBody(p, t, g, err, preview, readOnly), wide, maxW: 560, bottom, backIcon: 'chevronLeft' });
  }
  const body = `${readOnly ? `${invLocked('Chỉ chủ cửa hàng thay đổi được chính sách.', 'Bạn có thể xem các mức hiện tại.')}<i class="t7-gap" style="height:12px"></i>` : ''}
    <p class="t7-body14">Khả dụng ${p.available} ${esc(p.uom)}</p><i class="t7-gap" style="height:12px"></i>
    <span class="t7-flabel13">Ngưỡng cảnh báo</span><i class="t7-gap" style="height:4px"></i>${editCell({ value: t, unit: p.uom, disabled: readOnly, wide })}
    <i class="t7-gap" style="height:12px"></i><span class="t7-flabel13">Mức tồn mục tiêu</span><i class="t7-gap" style="height:4px"></i>${editCell({ value: g, unit: p.uom, error: err || '', disabled: readOnly, wide })}
    ${preview ? `<i class="t7-gap" style="height:12px"></i><p class="t7-body14">Sau khi lưu: ${esc(preview)}</p>` : ''}
    <i class="t7-gap" style="height:12px"></i><p class="t7-note12">Thay đổi chính sách không làm đổi số tồn.</p>`;
  const bottom = readOnly ? '' : bottomBarBox(inventoryFooter([{ label: 'Lưu', primary: true, disabled: blocked }], wide), 560);
  return invPage({ title: p.name, subtitle: 'Ngưỡng tồn', body, wide, maxW: 560, bottom, backIcon: 'chevronLeft' });
}
```

### Điều phối ca (web / iPhone) — `app/main.js:84-103`

```js
    // SCR-062 / 063 web ≥ 1024: tab "Chính sách tồn" của trang Kho (policy-web.js, chốt 2026-12-02); iPhone giữ policy.js.
    case 'policy':
      if (wide) { ({ page, overlay } = webPolicyPage(v.state)); break; }
      page = policyPage(v.state === 'expiry-product' ? 'expiry' : v.state, v); // expiry-product: ca chỉ web (hộp số ngày riêng), iPhone vẽ tab Cận hạn
      break;
    case 'policy-sheet':
      // Web: sửa tại ô (không sheet sửa), không hộp "Lưu n thay đổi?" (tác động nằm trên thanh lưu); còn Bỏ thay đổi?. Thêm sản phẩm chỉ iPhone (web chọn ngay trên bảng Cận hạn, Live 2026-12-03 PA2).
      if (wide) { ({ page, overlay } = webPolicyPage({ edit: 'edit', impact: 'impact', leave: 'leave' }[v.state])); break; }
      if (v.state === 'edit') { page = policyPage('thresholds', v); overlay = thresholdEditSheet(v.width); break; }
      if (v.state === 'impact') { page = policyPage('thresholds-dirty', v); overlay = impactSheet(v.width); break; }
      if (v.state === 'add-product') { page = policyPage('expiry', v); overlay = addProductSheet(v.width); break; }
      if (v.state === 'expiry-product') { page = policyPage('expiry', v); overlay = expiryProductSheet(v.width); break; }
      page = policyPage(wide ? 'thresholds-dirty' : 'expiry-dirty', v);
      overlay = leaveDialog(wide);
      break;
    case 'threshold-single':
      // Web: không có trang riêng — "Sửa ngưỡng" mở tab Chính sách tồn lọc sẵn sản phẩm (người dùng chốt 2026-12-02). iPhone giữ trang.
      if (wide) { ({ page, overlay } = webThresholdSingle(v.state)); break; }
      page = singlePage(v.state, v);
      break;
```

### Nhóm nút viên web — `app/hub-web.js:58-58`

```js
export const seg = (items) => `<div class="t7k-seg" role="tablist">${items.map(([l, n, on]) => `<a class="t7k-pill${on ? ' is-on' : ''}" role="tab" aria-selected="${!!on}">${esc(l)}${n != null ? `<em>${n}</em>` : ''}</a>`).join('')}</div>`;
```

### Chỉ báo + nhãn (dùng cho badge, xem trước) — `app/data.js:26-60`

```js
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

### Dữ liệu mẫu sản phẩm + lô + chính sách — `app/data.js:62-100`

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
export const byId = (id) => PRODUCTS.find((p) => p.id === id);
```

###  — `app/data.js:124-124`

```js
export const POLICY = { revision: 7, defaultDays: '30', overrides: [{ id: 'nob', days: '60' }] };
```

### Badge chỉ báo — `app/stock.js:22-28`

```js
export function indicatorBadge(p, filter = null) {
  const k = primaryIndicator(indicatorsOf(p), filter);
  if (!k) return dotBadge('Bình thường', { tone: 'success' }).replace('<i class="t7-dot" aria-hidden="true"></i>', '');
  const ind = IND[k];
  if (ind.tone) return dotBadge(ind.label, { tone: ind.tone, hollow: ind.tone === 'danger' });
  return `<span class="t7-badge t7-badge--nc">${esc(ind.label)}</span>`;
}
```

### DS — toast, ô sửa K7EditCell, InventoryFooter, hộp xác nhận — `app/ds.js:223-229`

```js
export function toast(type, title, message, { bottom = 14, left = 0, width = null } = {}) {
  const pos = width != null ? `left:${left + 31}px;width:${width - 62}px;right:auto` : '';
  return `<div class="t7-toast t7-toast--${type}" role="status" aria-label="${esc(title)}" style="bottom:${bottom}px;${pos}">
    <span class="t7-toast__icon">${icon(TOAST_ICON[type])}</span>
    <span class="t7-toast__msg">${esc(message || title)}</span>
    <button type="button" class="t7-toast__close" aria-label="Đóng">${icon('close')}</button>
  </div>`;
```

###  — `app/ds.js:440-464`

```js
 * K7EditCell: ô cao 40 (web) / 44 (iPhone), đệm ngang 12, bo 8, viền 1 #E5E8EB (lỗi #B53232; focus #B8DFBD 1.5), tắt nền #E5E8EB;
 * số canh phải 14/20 w500 mono; đơn vị (khe 6) 12/16 textSecondary; lỗi: khe 2 + 12/16 #B53232.
 */
export function editCell({ value = '', unit = '', error = '', disabled = false, focus = false, maxW = null, wide = false }) {
  const c = ['t7-ecell', wide ? 't7-ecell--web' : '', error ? 'is-error' : '', disabled ? 'is-disabled' : '', focus ? 'is-focus' : ''].filter(Boolean).join(' ');
  return `<div class="t7-ecellw"${maxW ? ` style="max-width:${maxW}px"` : ''}><span class="${c}"><input type="text" inputmode="numeric" value="${esc(value)}"${disabled ? ' disabled' : ''}>${unit ? `<em>${esc(unit)}</em>` : ''}</span>${error ? `<small class="t7-ecell__err">${esc(error)}</small>` : ''}</div>`;
}

/**
 * InventoryFooter: web → hàng nút canh phải khe 12; iPhone → 1 nút full; 2 nút Phụ | Chính chia đều khe 8
 * (nhãn > 17 ký tự → xếp dọc, chính ở trên). actions: [{label, primary, disabled}].
 */
export function inventoryFooter(actions, wide) {
  const b = (a, full) => button(a.label, { variant: a.primary ? 'primary' : 'secondary', disabled: a.disabled, full });
  if (wide) return `<div class="t7-foot t7-foot--web">${actions.map((a) => b(a, false)).join('')}</div>`;
  if (actions.length === 1) return b(actions[0], true);
  if (actions.length >= 3 || actions.some((a) => a.label.length > 17)) {
    const ordered = [...actions.filter((a) => a.primary), ...actions.filter((a) => !a.primary)];
    return `<div class="t7-stack8">${ordered.map((a) => b(a, true)).join('')}</div>`;
  }
  return `<div class="t7-row2 t7-row2--8">${actions.map((a) => b(a, true)).join('')}</div>`;
}

/** Thanh đáy Scaffold.bottomNavigationBar của Kho: nền surface, gạch trên borderDefault, đệm 16 / 12 (+ vùng an toàn iPhone), nội dung bó maxW canh giữa. */
export const bottomBarBox = (inner, maxW = null) => `<footer class="t7-bbar"><div class="t7-bbar__in"${maxW ? ` style="max-width:${maxW}px"` : ''}>${inner}</div></footer>`;
```

###  — `app/ds.js:487-491`

```js
export function confirmDialog({ title, message, cancel, action, destructive = false, wide = false }) {
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t7-confirm${wide ? ' t7-confirm--web' : ''}" role="alertdialog" aria-modal="true" aria-label="${esc(title)}">
    <h2>${esc(title)}</h2><p>${esc(message)}</p>
    <div class="t7-confirm__acts">${button(cancel, { variant: 'secondary' })}${button(action, { tone: destructive ? 'danger' : '' })}</div></section></div>`;
}
```

### CSS — badge — `styles/t7.css:121-124`

```css
.t7-badge { display: inline-flex; flex: 0 0 auto; align-self: flex-start; padding: 6px 10px; border-radius: var(--c45-v2-radius-pill); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; white-space: nowrap; }
.t7-badge--sm { padding: 2px 8px; font-size: var(--sh-fs-xs); line-height: 18px; }
.t7-badge--success { background: var(--c45-v2-surface-success); color: var(--c45-v2-text-success); }
.t7-badge--warning { background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); }
```

###  — `styles/t7.css:229-229`

```css
.t7-badge--neutral { background: var(--c45-v2-surface-canvas); color: var(--c45-v2-text-primary); }
```

###  — `styles/t7.css:250-251`

```css
.t7-badge--info { background: var(--c45-v2-surface-info); color: var(--c45-v2-text-info); }
.t7-badge--danger { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
```

###  — `styles/t7.css:441-444`

```css
.t7-badge { align-items: center; }
.t7-dot { flex: 0 0 8px; width: 8px; height: 8px; margin-right: 4px; border-radius: 50%; background: currentColor; }
.t7-dot--hollow { background: transparent; border: 2px solid currentColor; }
.t7-badge--nc { background: var(--c45-v2-border-default); color: var(--c45-v2-text-primary); }
```

### CSS — ô sửa, hộp xác nhận — `styles/t7.css:494-503`

```css
.t7-ecellw { display: flex; flex-direction: column; width: 100%; }
.t7-ecell { display: flex; align-items: center; gap: 6px; height: 44px; padding: 0 12px; border: 1px solid #E5E8EB; border-radius: 8px; background: #FFFFFF; }
.t7-ecell--web { height: 40px; }
.t7-ecell.is-focus { border: 1.5px solid #B8DFBD; }
.t7-ecell.is-error { border-color: #B53232; }
.t7-ecell.is-disabled { background: #E5E8EB; }
.t7-ecell input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; text-align: right; font-family: var(--c45-v2-font-mono); font-size: 14px; line-height: 20px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t7-ecell.is-disabled input { color: var(--c45-v2-text-secondary); }
.t7-ecell em { font-style: normal; font-size: 12px; line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7-ecell__err { margin-top: 2px; font-size: 12px; line-height: 16px; color: #B53232; }
```

###  — `styles/t7.css:517-521`

```css
.t7-confirm { width: calc(100% - 80px); min-width: 280px; max-width: 440px; padding: 20px; background: var(--c45-v2-surface-default); border-radius: var(--c45-v2-radius-sheet); box-shadow: var(--c45-v2-elevation-e4); }
.t7-confirm--web { padding: 24px; }
.t7-confirm h2 { margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7-confirm p { margin: 8px 0 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t7-confirm__acts { display: flex; flex-wrap: wrap; justify-content: flex-end; gap: 8px; margin-top: 24px; }
```

### CSS — ô tìm, thẻ, ô icon, khung xương web — `styles/t7.css:536-547`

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

###  — `styles/t7.css:572-572`

```css
.t7hw-ic--danger { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
```

###  — `styles/t7.css:576-576`

```css
.t7hw1-skel { display: flex; flex-direction: column; gap: 12px; padding: 16px; }
```

### CSS — bảng web, rỗng, dải dữ liệu cũ — `styles/t7.css:608-636`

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

### CSS — dải lỗi, khối giữa (F2) — `styles/t7.css:658-661`

```css
.t7sd-alert { display: flex; align-items: center; gap: 10px; padding: 10px 12px 10px 14px; border: 1px solid var(--c45-v2-text-danger); border-radius: 12px; background: var(--c45-v2-surface-danger); font-size: var(--sh-fs-md); color: var(--c45-v2-text-primary); }
.t7sd-alert > .icon { flex: 0 0 auto; font-size: 18px; color: var(--c45-v2-text-danger); }
.t7sd-alert > span { flex: 1; }
.t7sd-alert .t7-btn--sm, .t7sd-lots .t7-btn--sm { margin: 0; }
```

###  — `styles/t7.css:684-686`

```css
.t7sd-center { display: flex; flex-direction: column; align-items: center; gap: 6px; padding: 40px 16px; text-align: center; }
.t7sd-center b { font-size: 16px; line-height: 24px; color: var(--c45-v2-text-primary); }
.t7sd-center p { margin: 0 0 10px; font-size: var(--sh-fs-md); line-height: 20px; color: var(--c45-v2-text-secondary); }
```

### CSS — Chính sách tồn web (.t7pw-, .t7p2-, .t7pwd-) — `styles/t7.css:689-770`

```css
/* ================================================ SCR-062 / 063 Chính sách tồn web — chốt Impeccable Live 2026-12-02 (policy-web.js, tiền tố t7pw-) */
.t7pw-name { display: flex; align-items: center; gap: 8px; }
.t7pw-name > span { display: flex; flex-direction: column; }
.t7pw-name b { font-weight: 600; line-height: 20px; }
.t7pw-name small { font-size: 12px; line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7pw-table td { height: 60px; }
.t7pw-cell { width: 168px; }
.t7pw-cell .t7-ecellw { margin-left: auto; max-width: 150px; }
.t7pw-table tr.is-dirty td { background: var(--c45-v2-surface-brand); }
.t7pw-bar { display: flex; align-items: center; justify-content: space-between; gap: 12px; padding: 12px 16px; }
.t7pw-chips { display: flex; gap: 8px; }
.t7pw-chip { display: inline-flex; align-items: center; gap: 6px; padding: 5px 12px; border: 1px solid var(--c45-v2-border-strong); border-radius: 999px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7pw-chip em { font-style: normal; color: var(--c45-v2-text-secondary); }
.t7pw-chip.is-on { background: var(--c45-v2-surface-brand); border-color: var(--c45-v2-border-brand); color: var(--c45-v2-text-brand); }
.t7pw-chip.is-on em { color: var(--c45-v2-text-brand); }
.t7pw-hint { display: inline-flex; align-items: center; gap: 6px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7pw-hint .icon { font-size: 16px; }
.t7pw-save { position: sticky; bottom: 0; display: flex; align-items: center; gap: 8px; padding: 12px 16px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); box-shadow: 0 -4px 12px rgb(16 24 40 / 6%); }
.t7pw-save > span { flex: 1; display: inline-flex; align-items: center; gap: 6px; font-size: var(--sh-fs-md); color: var(--c45-v2-text-secondary); }
.t7pw-save > span b { color: var(--c45-v2-text-primary); }
.t7pw-save .icon { font-size: 16px; color: var(--c45-v2-action-primary-default); }
.t7hw > .t7pw-save { border: 1px solid var(--c45-v2-border-default); border-radius: 12px; }
.t7pw-card { overflow: visible; }
/* Ngưỡng tồn — hàng công cụ gộp tab con + lọc, chân bảng (chốt Live 2026-12-02 PA1) */
.t7p2-left { display: flex; align-items: center; gap: 12px; }
.t7p2-sep { width: 1px; height: 24px; background: var(--c45-v2-border-default); }
.t7p2-foot { display: flex; justify-content: space-between; align-items: center; }
.t7pw-def { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 4px 16px 16px; }
.t7pw-def > div { display: flex; flex-direction: column; }
.t7pw-def b { font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7pw-def small { font-size: var(--sh-fs-sm); line-height: 20px; color: var(--c45-v2-text-secondary); }
.t7pw-def .t7-ecellw { width: 200px; }
.t7pw-empty { margin: 0; padding: 16px; border-top: 1px solid var(--c45-v2-border-default); font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7pw-add { padding: 12px 16px; }
.t7pw-table .t7-btn--sm { margin: 0; }
.t7pw-table th:first-child, .t7pw-table td:first-child { padding-left: 16px; }
.t7pw-table td { vertical-align: top; padding-top: 10px; }
.t7pw-table td:not(.t7pw-cell) { padding-top: 14px; }
.t7pw-note { display: flex; align-items: center; gap: 10px; padding: 10px 14px; border-radius: 12px; font-size: var(--sh-fs-md); color: var(--c45-v2-text-primary); }
.t7pw-note .icon { font-size: 18px; flex: 0 0 auto; }
.t7pw-note--info { background: var(--c45-v2-surface-info); border: 1px solid var(--c45-v2-border-default); }
.t7pw-note--info .icon { color: var(--c45-v2-text-info); }
/* Ngưỡng tồn web — chốt Live 2026-12-02 lần 2 (PA2): bảng chỉ đọc, bấm dòng mở hộp 560 có thước (webThresholdDialog, tiền tố t7pwd-) */
.t7pw-ro td { height: 56px; }
.t7pw-ro th:first-child, .t7pw-ro td:first-child { padding-left: 16px; }
.t7pw-unset { font-size: var(--sh-fs-sm); color: var(--c45-v2-text-muted); }
.t7pw-chev { width: 40px; padding-right: 12px; text-align: right; color: var(--c45-v2-icon-secondary); font-size: 20px; }
.t7pa--560 { width: 560px; }
.t7pa-f--end { justify-content: flex-end; }
.t7pwd-now-row { display: flex; align-items: center; justify-content: space-between; font-size: var(--sh-fs-md); color: var(--c45-v2-text-secondary); }
.t7pwd-now-row b { margin-right: 2px; font-size: 28px; line-height: 40px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7pwd-ruler { padding: 22px 0 4px; }
.t7pwd-track { position: relative; height: 8px; border-radius: 999px; background: var(--c45-v2-surface-subtle); }
.t7pwd-low { position: absolute; left: 0; top: 0; bottom: 0; border-radius: 999px 0 0 999px; background: var(--c45-v2-warning-100); }
.t7pwd-tick { position: absolute; top: -6px; width: 2px; height: 20px; border-radius: 1px; }
.t7pwd-tick--t { background: var(--c45-v2-text-warning); }
.t7pwd-tick--g { background: var(--c45-v2-action-primary-default); }
.t7pwd-tick em, .t7pwd-now em { position: absolute; top: -20px; left: 50%; transform: translateX(-50%); font-style: normal; font-size: 12px; line-height: 16px; font-weight: 600; white-space: nowrap; color: var(--c45-v2-text-secondary); }
.t7pwd-now { position: absolute; top: 50%; width: 14px; height: 14px; margin: -7px 0 0 -7px; border-radius: 50%; background: var(--c45-v2-text-primary); border: 2px solid #fff; box-shadow: 0 0 0 1px var(--c45-v2-text-primary); }
.t7pwd-now em { top: 18px; color: var(--c45-v2-text-primary); }
.t7pwd-scale { display: flex; justify-content: space-between; margin-top: 26px; font-size: 12px; color: var(--c45-v2-text-muted); }
.t7pwd-fields { display: flex; gap: 12px; }
.t7pwd-f { display: flex; flex-direction: column; gap: 4px; flex: 1; min-width: 0; }
.t7pwd-f > span { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7pwd-f .t7-ecellw { max-width: none; }
.t7pwd-chg { display: flex; align-items: center; gap: 8px; padding: 10px 14px; border-radius: 12px; background: var(--c45-v2-surface-canvas); font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7pwd-chg > span:first-child { flex: 1; }
.t7pwd-chg .icon { font-size: 16px; color: var(--c45-v2-icon-secondary); }
/* Cận hạn web (2026-12-02): dòng mặc định + bảng chỉ đọc, hộp số ngày có thước thời gian (webExpiryDialog) */
.t7pw-def--click { margin: 0 0 12px; padding: 12px 16px; border-top: 1px solid var(--c45-v2-border-default); border-bottom: 1px solid var(--c45-v2-border-default); cursor: pointer; }
.t7pw-def--click:hover { background: var(--c45-v2-surface-canvas); }
.t7pw-def.is-selected { background: var(--c45-v2-surface-brand); }
.t7pw-defv { display: inline-flex; align-items: center; gap: 12px; color: var(--c45-v2-icon-secondary); font-size: 20px; }
.t7pw-defv b { font-size: var(--sh-fs-md); }
.t7pwd-lot { position: absolute; top: 50%; width: 10px; height: 10px; margin: -5px 0 0 -5px; border-radius: 50%; background: var(--c45-v2-neutral-400); border: 2px solid #fff; }
.t7pwd-lot.is-near { background: var(--c45-v2-text-warning); }
.t7pwd-lot em { position: absolute; top: 14px; left: 50%; transform: translateX(-50%); font-style: normal; font-size: 12px; line-height: 16px; font-weight: 600; white-space: nowrap; color: var(--c45-v2-text-secondary); font-family: var(--c45-v2-font-mono); }
.t7pwd-def { align-self: flex-end; padding-bottom: 10px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7pwd-fields:has(.t7pwd-def) .t7pwd-f { flex: 0 0 240px; }
.t7pwd-chg--list { flex-direction: column; align-items: stretch; gap: 4px; }
.t7pwd-chg--list ul { margin: 0; padding: 0 0 0 16px; color: var(--c45-v2-text-primary); }
.t7pwd-chg--list p { margin: 0; color: var(--c45-v2-text-primary); }
```

### CSS — hộp .t7pa — `styles/t7.css:773-784`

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

### CSS — hàng công cụ, nhóm viên, ô tìm phải — `styles/t7.css:1058-1069`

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

###  — `styles/t7.css:1121-1122`

```css
.t7rr-right { display: flex; align-items: center; gap: 12px; margin-left: auto; }
.t7rr-search { width: 260px; height: 40px; }
```

###  — `styles/t7.css:1530-1530`

```css
.t7k-seg .t7k-pill em { margin-left: 6px; font-style: normal; font-size: 12px; color: var(--c45-v2-text-secondary); }
```

### CSS — tab Cận hạn web (.t7pe-) — `styles/t7.css:1587-1598`

```css
.t7pe-def { display: flex; align-items: center; gap: 16px; margin: 0 16px 16px; padding: 14px 16px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; }
.t7pe-def.is-selected { background: var(--c45-v2-surface-brand); border-color: var(--c45-v2-border-brand); }
.t7pe-def > div { flex: 1; display: flex; flex-direction: column; }
.t7pe-def > div b { font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7pe-def small { font-size: 13px; line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7pe-v { font-size: 20px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7pe-t { font-size: var(--sh-fs-sm); }
.t7pe-own { display: inline-flex; align-items: center; gap: 8px; }
.t7pe-inh { color: var(--c45-v2-text-secondary); }
.t7pe-lc { font-weight: 600; }
.t7pe-more { margin-left: 8px; font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7pe-search { width: 320px; }
```

### CSS — iPhone: tab Ngưỡng tồn, Cận hạn, sheet sửa ngưỡng, sheet Thêm, trang một SP, sheet số ngày riêng — `styles/t7.css:2594-2756`

```css
/* ---------------------------------------------------------------- Chính sách — tab Ngưỡng tồn iPhone (chốt Impeccable Live 2026-12-05, PA1 "Thước ngưỡng") — policy.js mobileThresholds; .t7thm-seg dùng cả tab Cận hạn */
.t7thm-seg { display: grid; grid-template-columns: 1fr 1fr; padding: 2px; border-radius: 9px; background: var(--c45-v2-neutral-200); }
.t7thm-seg button { height: 32px; border: 0; border-radius: 7px; background: transparent; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7thm-seg .is-on { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-primary); box-shadow: var(--c45-v2-shadow-1); }
.t7thm .t7thm-chips { display: flex; gap: 6px; margin: 12px 0; }
.t7thm .t7thm-chips button { height: 32px; padding: 0 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 16px; background: var(--c45-v2-surface-default); font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7thm .t7thm-chips b { margin-left: 2px; font-weight: 600; color: var(--c45-v2-text-muted); }
.t7thm .t7thm-chips .is-on { border-color: var(--c45-v2-text-primary); background: var(--c45-v2-text-primary); color: var(--c45-v2-text-inverse); }
.t7thm .t7thm-chips .is-on b { color: inherit; opacity: .7; }
.t7thm .t7thm-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7thm .t7thm-group > li { position: relative; display: flex; align-items: center; gap: 10px; min-height: 56px; padding: 10px 8px 10px 16px; cursor: pointer; }
.t7thm .t7thm-group > li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7thm .t7thm-group > li > svg { flex: none; width: 18px; height: 18px; color: var(--c45-v2-text-muted); }
.t7thm .t7thm-t { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 4px; }
.t7thm .t7thm-t > b, .t7thm .t7thm-l > b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7thm .t7thm-t > span { font-size: 12px; line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7thm .t7thm-l { display: flex; justify-content: space-between; align-items: center; gap: 8px; }
.t7thm .t7thm-l > b { min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.t7thm .t7thm-l > :last-child { flex: none; }
.t7thm .t7thm-unset a { font-weight: 600; color: var(--c45-v2-text-brand); }
.t7thm .t7thm-nums { font-size: 11px !important; }
.t7thm .t7thm-nums b { color: var(--c45-v2-text-primary); }
.t7thm .t7thm-note { margin: 12px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-muted); }
.t7thm .t7thm-n { flex: none; display: flex; flex-direction: column; align-items: flex-end; gap: 1px; }
.t7thm-seg { margin: 0; }
.t7thm .t7thm-rule { position: relative; height: 8px; margin-top: 2px; border-radius: 4px; background: var(--c45-v2-neutral-150); }
.t7thm .t7thm-rule .t7thm-low { position: absolute; left: 0; top: 0; bottom: 0; border-radius: 4px 0 0 4px; background: var(--c45-v2-warning-100, #fdf0d5); }
.t7thm .t7thm-rule .t7thm-fill { position: absolute; left: 0; top: 2px; bottom: 2px; border-radius: 2px; background: var(--c45-v2-action-primary-default); }
.t7thm .t7thm-rule .t7thm-fill.is-low { background: var(--c45-v2-text-warning, #b45309); }
.t7thm .t7thm-rule i { position: absolute; top: -3px; bottom: -3px; width: 2px; margin-left: -1px; border-radius: 1px; background: var(--c45-v2-text-primary); }
/* ---------------------------------------------------------------- Chính sách — tab Cận hạn iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS") — policy.js mobileExpiry */
.t7exm .t7exm-sec { margin: 20px 4px 8px; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 700; color: var(--c45-v2-text-secondary); }
.t7exm .t7exm-sec span { padding: 0 6px; border-radius: 8px; background: var(--c45-v2-neutral-150); }
.t7exm .t7exm-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7exm .t7exm-group > li { position: relative; display: flex; align-items: center; gap: 10px; min-height: 52px; padding: 8px 8px 8px 16px; }
.t7exm .t7exm-group > li[role="button"] { cursor: pointer; }
.t7exm .t7exm-group > li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7exm .t7exm-group > li > svg { flex: none; width: 18px; height: 18px; color: var(--c45-v2-text-muted); }
.t7exm .t7exm-k { flex: 1; font-size: var(--sh-fs-md); color: var(--c45-v2-text-primary); }
.t7exm .t7exm-in { display: inline-flex; align-items: baseline; gap: 6px; height: 36px; padding: 0 12px; margin-right: 8px; border-radius: 8px; background: var(--c45-v2-neutral-150); line-height: 36px; }
.t7exm .t7exm-in b { min-width: 28px; text-align: right; font-size: 17px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7exm .t7exm-in small { font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7exm .t7exm-cap { margin: 8px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7exm .t7exm-t { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t7exm .t7exm-t > b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7exm .t7exm-t > span { font-size: 12px; line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7exm .t7exm-v { flex: none; font-size: 15px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7exm .t7exm-group > li.t7exm-add { gap: 8px; color: var(--c45-v2-text-brand); font-size: var(--sh-fs-md); font-weight: 600; }
.t7exm .t7exm-group > li.t7exm-add > svg { color: var(--c45-v2-text-brand); }
.t7exm .t7exm-note { margin: 16px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-muted); }
.t7exm .t7exm-addbtn { display: flex; align-items: center; justify-content: center; gap: 6px; width: 100%; height: 44px; margin-top: 8px; border: 1px dashed var(--c45-v2-border-default); border-radius: 12px; background: transparent; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t7exm .t7exm-addbtn svg { width: 16px; height: 16px; }
.t7exm .t7exm-tl { position: relative; height: 10px; margin-top: 16px; border-radius: 5px; background: var(--c45-v2-neutral-150); }
.t7exm .t7exm-tl i { position: absolute; top: -4px; bottom: -4px; width: 2px; margin-left: -1px; background: var(--c45-v2-text-warning, #b45309); }
.t7exm .t7exm-tlk { position: relative; display: flex; justify-content: space-between; height: 18px; margin-top: 6px; font-size: 11px; color: var(--c45-v2-text-secondary); }
.t7exm .t7exm-tlk span:nth-child(2) { position: absolute; transform: translateX(-50%); font-weight: 700; color: var(--c45-v2-text-warning, #b45309); }
.t7exm .t7exm-sec:first-child { margin-top: 8px; }
.t7exm .t7exm-in.is-err { box-shadow: inset 0 0 0 1px var(--c45-v2-text-danger); background: var(--c45-v2-danger-50, #fbe8e8); }
.t7exm .t7exm-in.is-err b { color: var(--c45-v2-text-danger); }
.t7exm .t7exm-in.is-off b { color: var(--c45-v2-text-secondary); }
.t7exm .t7exm-cap.is-err { color: var(--c45-v2-text-danger); }
.t7exm .t7exm-group > li.t7exm-none { min-height: 44px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
/* ---------------------------------------------------------------- Sheet sửa ngưỡng iPhone (chốt Impeccable Live 2026-12-05, PA1 "Thước + hai ô") — policy.js mobileThresholdSheet */
.t7tem.t7-sheet { background: var(--c45-v2-surface-canvas); }
.t7tem .t7tem-head { display: flex; justify-content: space-between; gap: 12px; padding: 4px 16px 12px; }
.t7tem .t7tem-head h2 { margin: 0; font-size: 20px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7tem .t7tem-head p { display: flex; align-items: center; flex-wrap: wrap; gap: 6px; margin: 2px 0 0; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7tem .t7tem-head p b { color: var(--c45-v2-text-primary); }
.t7tem .t7tem-x { flex: 0 0 36px; display: grid; place-items: center; width: 36px; height: 36px; margin: -4px -8px 0 0; padding: 0; border: 0; border-radius: 50%; background: var(--c45-v2-neutral-200); color: var(--c45-v2-text-secondary); cursor: pointer; }
.t7tem .t7tem-x svg { width: 18px; height: 18px; }
.t7tem .t7tem-body { padding: 0 16px; }
.t7tem .t7tem-act { padding: 16px 16px 0; }
.t7tem .t7tem-card { padding: 28px 14px 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); }
.t7tem .t7tem-rule { position: relative; height: 10px; border-radius: 5px; background: var(--c45-v2-neutral-150); }
.t7tem .t7tem-low { position: absolute; left: 0; top: 0; bottom: 0; border-radius: 5px 0 0 5px; background: var(--c45-v2-warning-100, #fdf0d5); }
.t7tem .t7tem-av { position: absolute; top: -4px; width: 18px; height: 18px; margin-left: -9px; border: 3px solid var(--c45-v2-surface-default); border-radius: 50%; background: var(--c45-v2-action-primary-default); box-shadow: 0 0 0 1px var(--c45-v2-border-default); }
.t7tem .t7tem-av b { position: absolute; bottom: 18px; left: 50%; transform: translateX(-50%); font-size: 12px; color: var(--c45-v2-text-primary); }
.t7tem .t7tem-tg { position: absolute; top: -5px; bottom: -5px; width: 2px; margin-left: -1px; background: var(--c45-v2-text-primary); }
.t7tem .t7tem-leg { display: flex; gap: 12px; margin-top: 14px; font-size: 11px; color: var(--c45-v2-text-secondary); }
.t7tem .t7tem-leg span { display: inline-flex; align-items: center; gap: 4px; }
.t7tem .t7tem-leg i { width: 10px; height: 10px; border-radius: 3px; }
.t7tem .t7tem-leg .is-low { background: var(--c45-v2-warning-100, #fdf0d5); }
.t7tem .t7tem-leg .is-av { border-radius: 50%; background: var(--c45-v2-action-primary-default); }
.t7tem .t7tem-leg .is-tg { width: 2px; background: var(--c45-v2-text-primary); }
.t7tem .t7tem-two { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin-top: 12px; }
.t7tem .t7tem-two label { display: flex; flex-direction: column; gap: 6px; font-size: var(--sh-fs-xs); font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7tem .t7tem-in { display: inline-flex; align-items: baseline; justify-content: flex-end; gap: 6px; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 10px; background: var(--c45-v2-surface-default); line-height: 44px; }
.t7tem .t7tem-in b { font-size: 17px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7tem .t7tem-in small { font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7tem .t7tem-after { display: flex; justify-content: space-between; align-items: center; gap: 8px; margin-top: 12px; padding: 10px 12px; border-radius: 10px; background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7tem .t7tem-chg { display: inline-flex; align-items: center; gap: 6px; }
.t7tem .t7tem-chg > svg { width: 14px; height: 14px; color: var(--c45-v2-text-muted); }
.t7tem .t7tem-ok { padding: 2px 10px; border-radius: 12px; background: var(--c45-v2-success-50, #e8f5ec); font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-success); }
.t7tem .t7tem-in.is-err { border-color: var(--c45-v2-text-danger); }
.t7tem .t7tem-in.is-err b { color: var(--c45-v2-text-danger); }
.t7tem .t7tem-err { margin: 6px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-danger); }
.t7tem .t7tem-warn { padding: 2px 10px; border-radius: 12px; background: var(--c45-v2-warning-50, #fdf3e0); font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-warning, #b45309); }
/* ---------------------------------------------------------------- Sheet Thêm sản phẩm (cận hạn riêng) iPhone (chốt Impeccable Live 2026-12-05, PA1 "Tìm + nhóm iOS") — policy.js mobileAddProductSheet */
.t7apm.t7-sheet { background: var(--c45-v2-surface-canvas); }
.t7apm .t7apm-head { display: flex; justify-content: space-between; gap: 12px; padding: 4px 16px 12px; }
.t7apm .t7apm-head h2 { margin: 0; font-size: 20px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7apm .t7apm-head p { display: flex; align-items: center; flex-wrap: wrap; gap: 6px; margin: 2px 0 0; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7apm .t7apm-head p b { color: var(--c45-v2-text-primary); }
.t7apm .t7apm-x { flex: 0 0 36px; display: grid; place-items: center; width: 36px; height: 36px; margin: -4px -8px 0 0; padding: 0; border: 0; border-radius: 50%; background: var(--c45-v2-neutral-200); color: var(--c45-v2-text-secondary); cursor: pointer; }
.t7apm .t7apm-x svg { width: 18px; height: 18px; }
.t7apm .t7apm-body { padding: 0 16px; }
.t7apm .t7apm-search { display: flex; align-items: center; gap: 8px; height: 40px; padding: 0 12px; margin-bottom: 12px; border-radius: 10px; background: var(--c45-v2-neutral-200); font-size: var(--sh-fs-md); color: var(--c45-v2-text-muted); }
.t7apm .t7apm-search svg { width: 18px; height: 18px; }
.t7apm .t7apm-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7apm .t7apm-group > li { position: relative; display: flex; align-items: center; gap: 10px; min-height: 56px; padding: 8px 8px 8px 16px; cursor: pointer; }
.t7apm .t7apm-group > li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7apm .t7apm-group > li > svg { flex: none; width: 18px; height: 18px; color: var(--c45-v2-text-muted); }
.t7apm .t7apm-t { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t7apm .t7apm-t b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7apm .t7apm-t > span { font-size: 12px; line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7apm .t7apm-cap { margin: 8px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7apm .t7apm-body { padding-bottom: 8px; }
/* ---------------------------------------------------------------- Ngưỡng một SP iPhone (chốt Impeccable Live 2026-12-05, PA1 "Giống sheet sửa ngưỡng") — policy.js mobileSingleBody, dùng .t7tem */
.t7sgm .t7sgm-top { display: flex; justify-content: space-between; align-items: center; padding: 14px 16px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); }
.t7sgm .t7sgm-top small { display: block; font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); }
.t7sgm .t7sgm-top b { font-size: 24px; line-height: 30px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7sgm .t7sgm-top b span { font-family: var(--c45-v2-font-sans); font-size: 14px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t7sgm .t7tem-card, .t7sgm .t7tem-two { margin-top: 12px; }
.t7sgm .t7tem-in.is-empty b { font-weight: 500; color: var(--c45-v2-text-muted); }
.t7sgm .t7tem-in.is-off { background: var(--c45-v2-neutral-150); }
.t7sgm .t7tem-in.is-off b { color: var(--c45-v2-text-secondary); }
.t7sgm .t7sgm-cap { margin: 8px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7sgm .t7sgm-note { margin: 16px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-muted); }
.t7sgm .t7tem-after { flex-direction: column; align-items: flex-start; gap: 6px; }
.t7sgm .t7tem-after .t7tem-chg > span, .t7tem .t7tem-chg .t7-badge { white-space: nowrap; }
/* ---------------------------------------------------------------- Home Kho iPhone (chốt Impeccable Live 2026-12-05, PA3 "Lưới 2 cột" theo đúng web) — hub.js mobileHubBody */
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

/* iPhone sheet sửa số ngày cận hạn riêng (rà luồng 2026-12-06 — policy.js expiryProductSheet): khung .t7tem + thước .t7pwd- của hộp web */
.t7epm .t7epm-card { padding: 8px 14px 12px; }
.t7epm .t7epm-one { grid-template-columns: 1fr 1fr; align-items: end; }
.t7epm .t7epm-def { padding-bottom: 12px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7epm .t7epm-after { flex-direction: column; align-items: stretch; gap: 4px; }
.t7epm .t7epm-after ul { margin: 0; padding: 0 0 0 16px; color: var(--c45-v2-text-primary); }
.t7epm .t7epm-after p { margin: 0; color: var(--c45-v2-text-primary); }
.t7epm .t7epm-adv { display: flex; align-items: center; justify-content: space-between; gap: 8px; width: 100%; margin-top: 12px; padding: 12px 14px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); font: inherit; text-align: left; cursor: pointer; }
.t7epm .t7epm-adv span { display: flex; flex-direction: column; gap: 2px; }
.t7epm .t7epm-adv b { font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-primary); }
.t7epm .t7epm-adv small { font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7epm .t7epm-adv svg { width: 18px; height: 18px; color: var(--c45-v2-icon-secondary); }
```
