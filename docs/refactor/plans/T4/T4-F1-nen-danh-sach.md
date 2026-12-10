# T4-F1 Nền Theme 4 + Danh sách giá riêng (PR-01) — Implementation Plan

> Phase: 10-8 (Theme 4 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-10, kể cả các mục "mặc định Claude chọn") | Làm ✅ (2026-12-10) | Review ✅ (2026-12-10, R1–R2 + N1–N2 đã sửa)
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 4 (TH-04)" (kể cả "Rà luồng 2026-12-06"); TH-04 US-01.1…01.4, mục 5.2 PR-01, 5.7.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** PR-01 có bố cục iPhone (hàng phẳng, chip có số, "‹ Khác", dòng "Đang lọc") và web (trang bảng trong khung, tab có số, bảng 6 cột) đúng prototype Theme 4 đã chốt; máy chủ trả số đếm theo tab và tổng của cửa hàng; route `/pricing/*` lồng dưới `/pricing` và có sẵn hạ tầng hộp thoại giữ route cho các plan sau.

**Architecture:** `PricingListPage` giữ cubit, `ScrollController`, ô tìm và điều hướng; bên trong chọn `PriceRuleListNarrow` (← `list.js`) hoặc `PriceRuleListWide` (← `list-web.js`) theo `isWideLayout`. Hàm thuần của màn (nhãn, %, hiệu lực gọn, nhánh thân, cột bảng) nằm ở `logic/price_rule_list_view.dart`. `search_customer_price_rules` thêm 2 trường trả về (`quick_counts`, `overall_count`), không đổi tham số. `PricingSubroutePage` (chép từ `ProductSubroutePage` của T2-F2) đặt ở `pricing/presentation/routing/`, F1 chỉ dựng + test; F3 / F5 / F6 gắn vào route.

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system` 1.10.0; Postgres (Supabase) migration.

**Spec:** thiết kế "Theme 4 về Flutter" duyệt trong chat 2026-12-10 (chép ở mục dưới). Nguồn hình: `specs/themes/theme-04/03.design/prototype/html/app/list.js` (nhánh iPhone chốt 2026-12-04), `app/list-web.js`, `app/main.js`, `styles/t4.css`.

## Thiết kế đã duyệt (phần chung cho T4-F1…F6)

- Nguồn: web = `list-web.js`, `form-web.js`, `pick-web.js`, `detail-web.js`, `history-web.js`; iPhone = nhánh "iPhone (chốt … 2026-12-04)" của `list.js`, `form.js`, `detail.js`, `history.js` + CSS `.t4m*`. **Không** dựng theo phần mô tả "Flutter cũ" trong `cases.js`.
- Khung: mọi route `/pricing*` đã nằm trong `ShellRoute(StoreShell)` (cuối `app_router.dart` thụt lề lệch nhưng ngoặc cho thấy ở trong) ⇒ web có thanh bên, iPhone không thanh dưới. Không chuyển route ra / vào khung.
- Ngưỡng: `isWideLayout` (≥ 840 và cao ≥ 480) → bố cục web; 840–1023 web không thanh bên (như Theme 2).
- Màn con web là hộp thoại đè lên bảng Giá riêng, **giữ route** (`/pricing/new`, `/pricing/:id`, `/:id/edit`, `/:id/history`), nút Back trình duyệt chỉ đóng hộp; hộp form 640, chi tiết 760, lịch sử 1080; dòng đang xem tô xanh.
- Hạ tầng hộp thoại: **chép riêng** vào `pricing/presentation/routing/` (không import `catalog/presentation`, SCOPE 3.1; gom về `core/` để sau) — người dùng chốt 2026-12-10.
- Màn chọn khách / sản phẩm / đơn vị: **bỏ route `/pricing/pick-*`**, thành sheet (iPhone) / hộp chồng (web) trả kết quả về form (F4) — người dùng chốt 2026-12-10.
- `/pricing/:id/edit` mở thẳng (không `extra`) → tải chi tiết theo id + khung xương (TH-04 F-01), không đá về danh sách (F3).
- Máy chủ (chỉ thêm, không đổi chữ ký; người dùng chạy lệnh DB): F1 đếm theo tab + tổng cửa hàng; F2 "Xem n giá riêng" dùng `search` `p_limit` 1 lấy `total_count`; F3 giá đang trùng khi mở hộp ghi đè; F4 sản phẩm kèm đơn vị + giá một lần gọi; F5 ngày máy chủ cho "Hôm nay"; F6 không đổi máy chủ — tải hết lịch sử rồi đếm ở app (người dùng chốt 2026-12-10, thay "số đếm nút chuyển lịch sử").
- Chia plan (người dùng chốt 2026-12-10, làm theo thứ tự): **F1** nền + PR-01 · **F2** PR-02 lọc / sắp xếp · **F3** PR-04 tạo / sửa + 4 hộp · **F4** PR-05…07 · **F5** PR-08 + tắt / bật lại · **F6** PR-10.

## Global Constraints

- Chữ, câu lỗi, RPC (tên + tham số), `Key` đang có giữ nguyên trừ điều ghi ở Quyết định. Giữ `Key('wgt_e02_u01_fr01_01')` ở gốc trang danh sách.
- Không đổi màu / font Mosaic. Màu `context.vColors` / `VColors.*`, khoảng cách `VSpacing`, bo `VRadius`, chữ `VTypography`; giá trị không có token ghi số kèm comment `// t4.css:<dòng>`.
- Không sửa `c45_design_system`. Widget mới trong `features/pricing/presentation/`; không import `presentation/` hay `logic/` của feature khác.
- Migration: **sửa migration chứa định nghĩa mới nhất** (`20260805001_pricing_patch_customer_phone_snapshot.sql`, đã grep 2026-12-10) theo quy tắc PLAN.md dòng 148 "Sửa thẳng trong migration gốc, không tạo migration mới chỉ để ghi đè cái cũ … cho tới khi Prod chạy thật (P10)" — quy tắc này thay câu "không sửa migration đã áp" của AGENTS.md trong giai đoạn refactor; lệnh DB người dùng tự chạy (`tools/db_check.sh pricing`) — agent không chạy.
- Chỉ chạy test liệt kê ở từng task; **không** `flutter test` toàn app. `cd apps/erp && dart run tool/check_feature_imports.dart` không thêm vi phạm.
- Tiền hiển thị bằng `MoneyFormatter.format(amountMinor:, currencyCode:)` (`105.000đ`, đúng `money()` của prototype); ngày `VDateTime.date` (`dd/MM/yyyy`).

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | **Route lồng:** thay 8 `GoRoute` `/pricing…` cấp ngang (cuối `app_router.dart`, tìm theo `name: 'pricing.*'`) bằng một `GoRoute(path: '/pricing', name: 'pricing.list', routes: [ 'new', 'pick-customer', 'pick-product', 'pick-unit/:productId', ':ruleId' (routes: 'edit', 'history') ])` — route tĩnh khai báo **trước** `:ruleId`. Giữ nguyên `name`, `builder` và cách xử lý `extra` của từng route (F3–F6 mới đổi sang `pageBuilder`). Sửa thụt lề khối này cho đúng tầng | Deep link `/pricing/r1` dựng danh sách bên dưới — điều kiện để hộp thoại web (F3+) có bảng làm nền; `push` từ danh sách vẫn chạy như cũ |
| Q2 | **`PricingSubroutePage<T>`** + **`PricingSubrouteScope`** (`pricing/presentation/routing/pricing_subroute_page.dart`): chép nguyên `catalog/presentation/routing/product_subroute_page.dart` (187 dòng, T2-F2 Q2), đổi tên lớp, comment `t2.css:189` → `t4.css` không có ⇒ giữ "85 % cao cửa sổ (như T2-F2)". Giữ `hideWhenCovered` (F6: lịch sử chồng lên chi tiết). Đầu file ghi `// Chép từ ProductSubroutePage (T2-F2). Gom về core/ sau — PLAN 10-8 Theme 4.` F1 **không** gắn vào route nào | Người dùng chốt (B) 2026-12-10 |
| Q3 | `PricingListPage` chọn thân bằng `isWideLayout(context)`: `PriceRuleListWide` / `PriceRuleListNarrow`. Trang giữ `PriceRuleListCubit`, `ScrollController`, `TextEditingController` ô tìm (một ô cho cả hai khổ, chữ giữ khi đổi bề ngang), debounce **350 ms** (giữ `price_rule_list_search_and_filter.dart:45`), `_onScroll`, `_openAddFlow`, `_openDetail` | Hai khổ dùng chung trạng thái, kéo cửa sổ không mất bộ lọc / từ khoá |
| Q4 | **Tách chip "Đang áp dụng" khỏi bộ lọc nâng cao** (**đổi có chủ đích**): `applyQuickFilter(applying)` không còn ghi `advancedFilter.status`; `applyAdvancedFilter(status: applying)` không còn bật chip; `_resolveStatuses()` chỉ trả `advancedFilter.status`. Chip "Dưới giá sàn" **vẫn là một với** `advancedFilter.warning = belowFloor` (RPC không có tham số cảnh báo riêng, `p_quick_filter = 'below_floor'` là cách lọc duy nhất) — giữ đồng bộ hai chiều như cũ. `applyQuickFilter(f)` cùng `f` đang chọn → bỏ qua | Số trên chip tính "mọi lọc trừ chip" (Q5); nếu chip Đang áp dụng ghi vào `p_statuses` thì số "Tất cả" bị khoá theo Đang áp dụng. Dòng "Đang lọc" không lặp nhãn chip |
| Q5 | **RPC đếm** (`search_customer_price_rules`, trả thêm — không đổi tham số, không cần `drop`/`grant` lại): `quick_counts` = `{"all": n, "applying": n, "below_floor": n}` đếm trên tập đã lọc **mọi điều kiện trừ `p_quick_filter`** (từ khoá, khách, sản phẩm, nguồn, trạng thái, thời gian); `overall_count` = số giá riêng chưa xoá của cửa hàng (không lọc gì). Thêm CTE `prefiltered` (điều kiện của `filtered` bỏ khối quick), `filtered` đọc từ `prefiltered` + khối quick | Prototype cần số trên chip / tab (`list.js:81`, `list-web.js:17`); PLAN 10-8 "RPC đếm theo tab lọc nhanh" |
| Q6 | Dòng dưới tiêu đề "**N** giá riêng" = `overallCount` (tổng cửa hàng). **Sửa so với prototype** (ca `list__search` ghi "2 giá riêng" = tổng theo tìm): TH-04 PR01-E01 "tổng số"; README prototype điểm 8 ghi đây là lỗi. Chưa có số (đang tải lần đầu, lỗi đầu, không quyền) → "0 giá riêng" như prototype | TH-04 5.2 |
| Q7 | Số trên chip / tab = `quickCounts`; `null` (chưa tải xong, lỗi tải đầu, không quyền) → không hiện số. Tab web đang chọn cũng lấy `quickCounts` (bằng `totalCount` khi không lọc nâng cao) | `list.js:109-114`, `list-web.js:28-35` |
| Q8 | "Hiển thị **n** / total": iPhone `shownText` (đã tải hết → bỏ "/ total"); web chân bảng luôn "Hiển thị **n** / total giá riêng". `n = items.length`, `total = totalCount` (tổng của bộ lọc đang chọn) | `list.js:101-102`, `list-web.js:86` |
| Q9 | % so với giá niêm yết: `percentVsList(price, list)` = `list == null \|\| list == 0 ? null : ((price - list) * 100 / list + 0.5).floor()` — **khớp `Math.round` của JS** (nửa làm tròn lên, kể cả số âm: −10,5 → −10). Không dùng `double.round()` (−10,5 → −11). Dấu: `p > 0` → "+p%", còn lại "p%" | `list.js:94`, `:133` |
| Q10 | **Cột bảng web** (← `--t4w-cols`): Khách hàng `flex 1.5` · Sản phẩm `flex 1.6` · Giá riêng 128 phải · Giá niêm yết 112 phải · Hiệu lực 188 · Trạng thái 128 · › 20; khe 16, đệm dòng 10 / 20. Hàm thuần `priceRuleTableLayout(double rowWidth)` (rowWidth = bề ngang thẻ − 2 viền − 40 đệm): `avail = rowWidth − cố định − khe`; `avail < 360` → ẩn "Hiệu lực"; vẫn `< 360` → ẩn thêm "Giá niêm yết"; phần còn lại chia 1.5 : 1.6 (không min). 1280 có thanh bên → đủ 6 cột (avail 418); 1024 → ẩn Hiệu lực; 840 → ẩn Hiệu lực + Giá niêm yết. **Mặc định Claude chọn** — prototype chỉ vẽ 1280 (CSS `minmax(220px, …)` tràn ở bề ngang nhỏ) | Bảng không tràn ở 840–1023 |
| Q11 | **Trạng thái thân** theo `bodyBranch` của prototype + nhánh L-04: Loading lần đầu → khung xương (iPhone 7 dòng, web 8 dòng); `NoPermission` → hộp khoá; `Loaded` rỗng + `isNoResult` → "Không tìm thấy giá riêng" + "Thử từ khóa khác hoặc bỏ bộ lọc." + nút phụ "Xóa từ khóa" (có từ khoá) / "Xóa lọc"; `Loaded` rỗng không lọc → "Chưa có giá riêng nào" + "Thêm giá riêng" (khi `canCreate`), **ẩn** nút + / nút đầu trang; `Error` + rỗng → hộp lỗi đỏ thay cả thân (iPhone: thay ô tìm + chip; web: thay thân thẻ) + "Thử lại" (`refresh`) | `list.js:145-175`, `list-web.js:72-98`; rà luồng 2026-12-06 |
| Q12 | **Lỗi tải thêm** (`Error` + `items` không rỗng): giữ danh sách, cuối danh sách dòng đỏ "Không tải thêm được." + "Thử lại" (`fetchRules()`); `_onScroll` **không** tự gọi khi state là `PriceRuleListError` (tránh lặp lỗi khi cuộn). Không toast | `list.js:154-158`, `list-web.js:82-84` |
| Q13 | "Xóa từ khóa" → xoá chữ ô tìm (controller) + `cubit.search('')`; "Xóa lọc" (dòng Đang lọc và trạng thái không ra) → `cubit.clearFilters()` = chip `all` + `advancedFilter` rỗng, giữ từ khoá + sắp xếp, tải lại một lần | `list.js:99`, `:118` |
| Q14 | Nút lọc / sắp xếp ở F1 mở **sheet cũ** (`PriceRuleFilterBottomSheet.show`, `PriceRuleSortBottomSheet.show`) như hiện tại; F2 thay bằng sheet / menu mới. Nhãn nút theo prototype: iPhone "Lọc" / "Lọc · n"; web "Bộ lọc" + viên số; sắp xếp iPhone "⇅ <nhãn>", web "⇅ Sắp xếp: <nhãn> ˅" | Chia plan |
| Q15 | **Nút tạo:** iPhone nút nổi 56 bo `VRadius.r16` tự dựng (như T2-F1 Q15, `VFloatingActionButton` chỉ tròn), `Positioned(right 16, bottom 16)` trong `Stack` thân; web `VButton` "Thêm giá riêng" `leading: VIcons.add` cao 40 ở đầu trang. Cả hai `Key('btn_create_price_rule')`, chỉ hiện khi `canCreate` và không phải (lỗi đầu \| rỗng không lọc) | `list.js:168-173`, `list-web.js:23-26`, `:95-97` |
| Q16 | **"‹ Khác"**: `Navigator.canPop(context) ? context.pop() : context.go('/more')`. iPhone luôn có (đầu `PriceRuleListNarrow`). Web: **chỉ khi bề ngang < 1024** (840–1023 không có thanh bên, `/pricing` ngoài nhánh tab nên cũng không có thanh dưới ⇒ không có lối ra) — đặt trên tiêu đề trong `.t4w-head`, cùng kiểu chữ / màu bản iPhone, cùng `Key('btn_pricing_back_more')`; ≥ 1024 ẩn (thanh bên). **Mặc định Claude chọn** — prototype không vẽ 840–1023 | Rà luồng 2026-12-06; tránh trang cụt ở 840–1023 |
| Q17 | `StoreShell._unboundedPrefixes` thêm `'/pricing'` (trang tự đệm 32, bảng đủ ngang). `shellRouteIsUnbounded('/pricing-x')` vẫn `false` (so theo đoạn) | Prototype bảng ~1132 ở 1280 |
| Q18 | Dòng web đang mở: `PriceRuleListWide(selectedId:)` tô `surfaceBrand`. Trang đặt `_openedId = id` trước `push('/pricing/$id')`, xoá sau khi `push` trả về (không nghe router) — F5 dùng khi chi tiết thành hộp thoại | `.t4w-tr.is-selected` (`t4.css:666`) |
| Q19 | Icon: `searchOff` → `VIcons.search` (DS không có, lệch chấp nhận ở golden); `alert` → `VIcons.warning`; `plus` → `VIcons.add`; `tune`, `swapVert`, `chevronLeft`, `chevronDown`, `chevronRight`, `lock`, `tag`, `cloudOff`, `close`, `search` cùng tên (grep `v_icons.dart` 2026-12-10) | — |
| Q20 | Khoá: dòng `ValueKey('price_rule_row_$id')` cả hai khổ; ô tìm `Key('input_price_rule_search')`; nút lọc `Key('btn_price_rule_filter')`; nút sắp xếp `Key('btn_price_rule_sort')`; chip / tab `ValueKey('price_rule_quick_${f.name}')`; "‹ Khác" `Key('btn_pricing_back_more')` | Test không phụ thuộc kiểu widget |
| Q21 | Bỏ lời gọi cũ về muộn: cubit tăng `_requestSeq` mỗi lần `fetchRules`; kết quả / lỗi của lần cũ (seq khác) bị bỏ. Gõ nhanh "an" → "an phát" không bị trang của "an" đè lên | T2-F1 Kết quả (lỗi gặp khi làm) |
| Q22 | Xoá `price_rule_card.dart`, `price_rule_list_view.dart`, `price_rule_list_search_and_filter.dart` (grep 2026-12-10: chỉ `pricing_list_page.dart` dùng; `PriceRuleStatusBadge` **giữ**, chi tiết còn dùng) và 3 dòng export ở `lib/features/pricing/presentation.dart` | Thay bằng Narrow / Wide |
| Q23 | `fetchRules` lần đầu ở `initState` giữ; quay về từ `push` gọi `refresh()` (giữ). iPhone giữ `RefreshIndicator`; web không kéo làm mới | Hành vi hiện có |

## Ảnh

Nguồn: `specs/themes/theme-04/03.design/prototype/html/tools/proto-final/` **chụp lại 2026-12-10** (code prototype sửa 2026-12-09) bằng Chrome headless 390 × 844 / 1280 × 800. Prototype không vẽ 840–1023 ⇒ ảnh Flutter 1024 / 840 không có cặp (so bằng mắt với Q10). Cột Flutter: golden Task 6.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| list__loaded | ![](img/T4-F1/proto-list__loaded-390.png) | ![](img/T4-F1/flutter-list__loaded-390.png) | ![](img/T4-F1/proto-list__loaded-1280.png) | ![](img/T4-F1/flutter-list__loaded-1280.png) |
| list__loading | ![](img/T4-F1/proto-list__loading-390.png) | ![](img/T4-F1/flutter-list__loading-390.png) | ![](img/T4-F1/proto-list__loading-1280.png) | ![](img/T4-F1/flutter-list__loading-1280.png) |
| list__search | ![](img/T4-F1/proto-list__search-390.png) | ![](img/T4-F1/flutter-list__search-390.png) | ![](img/T4-F1/proto-list__search-1280.png) | ![](img/T4-F1/flutter-list__search-1280.png) |
| list__chip-applying | ![](img/T4-F1/proto-list__chip-applying-390.png) | ![](img/T4-F1/flutter-list__chip-applying-390.png) | ![](img/T4-F1/proto-list__chip-applying-1280.png) | ![](img/T4-F1/flutter-list__chip-applying-1280.png) |
| list__chip-below | ![](img/T4-F1/proto-list__chip-below-390.png) | ![](img/T4-F1/flutter-list__chip-below-390.png) | ![](img/T4-F1/proto-list__chip-below-1280.png) | ![](img/T4-F1/flutter-list__chip-below-1280.png) |
| list__filtered | ![](img/T4-F1/proto-list__filtered-390.png) | ![](img/T4-F1/flutter-list__filtered-390.png) | ![](img/T4-F1/proto-list__filtered-1280.png) | ![](img/T4-F1/flutter-list__filtered-1280.png) |
| list__sorted | ![](img/T4-F1/proto-list__sorted-390.png) | ![](img/T4-F1/flutter-list__sorted-390.png) | ![](img/T4-F1/proto-list__sorted-1280.png) | ![](img/T4-F1/flutter-list__sorted-1280.png) |
| list__more | ![](img/T4-F1/proto-list__more-390.png) | ![](img/T4-F1/flutter-list__more-390.png) | ![](img/T4-F1/proto-list__more-1280.png) | ![](img/T4-F1/flutter-list__more-1280.png) |
| list__end | ![](img/T4-F1/proto-list__end-390.png) | ![](img/T4-F1/flutter-list__end-390.png) | ![](img/T4-F1/proto-list__end-1280.png) | ![](img/T4-F1/flutter-list__end-1280.png) |
| list__empty | ![](img/T4-F1/proto-list__empty-390.png) | ![](img/T4-F1/flutter-list__empty-390.png) | ![](img/T4-F1/proto-list__empty-1280.png) | ![](img/T4-F1/flutter-list__empty-1280.png) |
| list__no-result | ![](img/T4-F1/proto-list__no-result-390.png) | ![](img/T4-F1/flutter-list__no-result-390.png) | ![](img/T4-F1/proto-list__no-result-1280.png) | ![](img/T4-F1/flutter-list__no-result-1280.png) |
| list__error | ![](img/T4-F1/proto-list__error-390.png) | ![](img/T4-F1/flutter-list__error-390.png) | ![](img/T4-F1/proto-list__error-1280.png) | ![](img/T4-F1/flutter-list__error-1280.png) |
| list__error-more | ![](img/T4-F1/proto-list__error-more-390.png) | ![](img/T4-F1/flutter-list__error-more-390.png) | ![](img/T4-F1/proto-list__error-more-1280.png) | ![](img/T4-F1/flutter-list__error-more-1280.png) |
| list__no-permission | ![](img/T4-F1/proto-list__no-permission-390.png) | ![](img/T4-F1/flutter-list__no-permission-390.png) | ![](img/T4-F1/proto-list__no-permission-1280.png) | ![](img/T4-F1/flutter-list__no-permission-1280.png) |
| list__no-create | ![](img/T4-F1/proto-list__no-create-390.png) | ![](img/T4-F1/flutter-list__no-create-390.png) | ![](img/T4-F1/proto-list__no-create-1280.png) | ![](img/T4-F1/flutter-list__no-create-1280.png) |

Bề ngang khác + khung hộp thoại:

| Ca | Prototype | Flutter |
|---|---|---|
| list__loaded 1024 (ẩn "Hiệu lực", Q10) | — | ![](img/T4-F1/flutter-list__loaded-1024.png) |
| list__loaded 840 (ẩn "Hiệu lực" + "Giá niêm yết", không thanh bên, có "‹ Khác" — Q16) | — | ![](img/T4-F1/flutter-list__loaded-840.png) |
| Khung hộp thoại 1280 (chỉ so nền mờ phủ cả thanh bên, hộp 760 giữa, dòng đang mở tô xanh — nội dung hộp là F5) | ![](img/T4-F1/proto-dialog-frame__detail-1280.png) | ![](img/T4-F1/flutter-dialog-frame-1280.png) |

**Lệch có chủ đích so với ảnh prototype:** `list__search` dòng đầu "24 giá riêng" (Q6, prototype "2"); số trên chip / tab ở ca `search` / `filtered` theo `quickCounts` thật của bộ lọc (prototype để số mẫu 24 / 15 / 1).

## Code prototype (chép nguyên văn)

### Hàm thuần dùng chung — `app/list.js:13-38`, `:81-102`

```js
/** PriceRuleSortOptionLabel. */
export const SORTS = [
  ['updatedAtDesc', 'Cập nhật gần nhất'], ['updatedAtAsc', 'Cập nhật cũ nhất'], ['customerNameAsc', 'Tên khách hàng A-Z'],
  ['customerNameDesc', 'Tên khách hàng Z-A'], ['priceDesc', 'Giá riêng cao → thấp'], ['priceAsc', 'Giá riêng thấp → cao'],
  ['warningsFirst', 'Cảnh báo cần xử lý trước'],
];
export const sortLabel = (id) => SORTS.find(([k]) => k === id)[1];

/** PriceRuleAdvancedFilter.activeCount: đếm số nhóm khác null. */
export const activeCount = (f) => ['status', 'warning', 'source', 'updatedWithin'].filter((k) => f[k] != null).length;

/** PriceRuleCard._formatEffective: "từ – đến", không có ngày đến → "Không giới hạn". */
export const effectiveText = (from, to) => `${from} – ${to ?? 'Không giới hạn'}`;

/**
 * _PriceRuleListBody: thứ tự nhánh. Trả mã nhánh để test.
 * Nhánh "Không thể tải dữ liệu" không bao giờ tới: page đã thay cả thân bằng _PricingListErrorState khi Error + items rỗng.
 * Rỗng sau tìm / lọc vẫn rơi vào "Chưa có giá riêng nào" (không có L-04).
 */
export function bodyBranch({ kind, items }) {
  if (kind === 'error' && items === 0) return 'page-error';
  if (kind === 'loading-first') return 'skeleton';
  if (kind === 'no-permission') return 'no-permission';
  if (items === 0 && kind === 'loaded') return 'empty';
  return 'list';
}
// …
/** Số trên chip (RPC đếm theo nhóm nhanh). Chưa tải xong → không số. */
const QUICK_COUNTS = { all: 24, applying: 15, belowFloor: 1 };
const QUICK = [['all', 'Tất cả'], ['applying', 'Đang áp dụng'], ['belowFloor', 'Dưới giá sàn']];
const FILTER_LABELS = {
  status: { applying: 'Đang áp dụng', notYetEffective: 'Chưa hiệu lực', disabled: 'Đã tắt', expired: 'Hết hiệu lực', needsReview: 'Cần kiểm tra' },
  warning: { belowFloor: 'Dưới giá sàn' },
  source: { manual: 'Tạo thủ công' },
  updatedWithin: { last7Days: '7 ngày gần đây', last30Days: '30 ngày gần đây' },
};
/** Nhãn các bộ lọc nâng cao đang bật, theo thứ tự nhóm. */
export const activeFilterLabels = (f) => Object.keys(FILTER_LABELS).filter((k) => f[k] != null).map((k) => FILTER_LABELS[k][f[k]]);

/** % so với giá niêm yết, làm tròn; không có giá niêm yết → null. */
export const percentVsList = (price, list) => (list ? Math.round(((price - list) / list) * 100) : null);
/** Hiệu lực gọn trên dòng (đủ "từ – đến" ở màn chi tiết): có ngày đến → "Đến dd/mm/yyyy"; không → "Từ dd/mm/yyyy". */
export const effectiveShort = (from, to) => (to ? `Đến ${to}` : `Từ ${from}`);
/** Tìm / lọc không ra (L-04): cùng chữ cho iPhone và web. Rà luồng 2026-12-06. */
export const isNoResult = (s) => !!(s.query || s.quick !== 'all' || activeCount(s.filter));
export const noResultParts = (s) => ({ title: 'Không tìm thấy giá riêng', desc: 'Thử từ khóa khác hoặc bỏ bộ lọc.', action: s.query ? 'Xóa từ khóa' : 'Xóa lọc' });

/** "Hiển thị n / tổng" (đã tải hết → "Hiển thị n"). */
export const shownText = (n, total, reachedMax) => `Hiển thị <b>${n}</b>${reachedMax ? '' : ` / ${total}`}`;
```

### Dữ liệu / định dạng — `app/data.js:3-14`, `:33-41`; `app/ds.js:108-115`

```js
/** MoneyFormatter.formatMinor (core/formatting/money_formatter.dart): "95.000đ" — không có dấu cách (Theme 2 dùng "125.000 đ"). */
export function money(minor) {
  const neg = minor < 0;
  const digits = String(Math.abs(Math.round(minor)));
  let out = '';
  for (let i = 0; i < digits.length; i++) {
    const fromEnd = digits.length - i;
    out += digits[i];
    if (fromEnd > 1 && fromEnd % 3 === 1) out += '.';
  }
  return `${neg ? '-' : ''}${out}đ`;
}

/** PriceRuleStatusBadge: nhãn + VBadgeStatus → tone. draft / cancelled đều ra neutral → "Đã tắt" và "Hết hiệu lực" cùng màu. */
export const STATUS = {
  applying: ['Đang áp dụng', 'success'],
  notYetEffective: ['Chưa hiệu lực', 'info'],
  disabled: ['Đã tắt', 'neutral'],
  expired: ['Hết hiệu lực', 'neutral'],
  needsReview: ['Cần kiểm tra', 'warning'],
  deleted: ['Đã xóa', 'neutral'],
};

export function initials(name) {
  const words = String(name).trim().split(/\s+/);
  if (!words.length || !words[0]) return '?';
  if (words.length === 1) return words[0].slice(0, 1).toUpperCase();
  return `${words[0].slice(0, 1)}${words[words.length - 1].slice(0, 1)}`.toUpperCase();
}
/** VAvatar(name, textSize 14): VIconBox tròn 40, tone success → nền successBg, chữ success. */
export const avatar = (name) => iconBox({ label: initials(name), size: 40, iconSize: 14, circle: true, cls: 't4-ibox--success' });
```

### iPhone — `app/list.js:104-175`

```js
function toolsRow(s) {
  const n = activeCount(s.filter);
  return `<div class="t4m-tools">${searchBar({ value: s.query, hint: 'Tìm khách hàng, sản phẩm...', clear: !!s.query })}<button type="button" class="t4m-filter${n ? ' is-on' : ''}" aria-label="Lọc giá riêng${n ? `, đang lọc ${n}` : ''}">${icon('tune')}<span>${n ? `Lọc · ${n}` : 'Lọc'}</span></button></div>`;
}

function quickChips(s, showCounts) {
  return `<div class="t4m-chips">${QUICK.map(([id, label]) => {
    const on = s.quick === id;
    return `<button type="button" class="t4m-chip${on ? ' is-on' : ''}${id === 'belowFloor' ? ' is-danger' : ''}" aria-pressed="${on}">${label}${showCounts ? `<span>${QUICK_COUNTS[id]}</span>` : ''}</button>`;
  }).join('')}</div>`;
}

const activeFilterRow = (s) => {
  const labels = activeFilterLabels(s.filter);
  return labels.length ? `<div class="t4m-active"><span>Đang lọc: <b>${labels.map(esc).join(' · ')}</b></span><button type="button" class="t4m-link">Xóa lọc</button></div>` : '';
};

const metaRow = (s) => `<div class="t4m-meta"><span>${shownText(s.items.length, s.total, s.reachedMax)}</span><button type="button" class="t4m-sort">${icon('swapVert')}<span>${esc(sortLabel(s.sort))}</span></button></div>`;

const statusDot = (r) => {
  const [label, tone] = STATUS[r.status];
  return `<span class="t4m-stat is-${tone}"><i></i>${esc(label)}</span>`;
};

/** Một dòng giá riêng (iPhone). Đã tắt / hết hiệu lực → avatar, tên khách, giá mờ 60%. */
export function ruleRow(r) {
  const off = r.status === 'disabled' || r.status === 'expired';
  const p = percentVsList(r.price, r.list);
  const below = `<span class="t4m-below">${icon('alert')}Dưới giá sàn</span>`;
  const was = p != null ? `<span class="t4m-was"><s>${money(r.list)}</s> ${p > 0 ? '+' : ''}${p}%</span>` : '<span class="t4m-was">Chưa có giá niêm yết</span>';
  return `<li class="t4m-row${off ? ' is-off' : ''}">
    ${avatar(r.customer)}
    <span class="t4m-main"><b class="t4m-cus">${esc(r.customer)}</b><span class="t4m-prod">${esc(r.product)} · ${esc(r.unit)}</span><span class="t4m-foot">${statusDot(r)}<span class="t4m-eff">${esc(effectiveShort(r.from, r.to))}</span></span></span>
    <span class="t4m-side"><b class="t4m-money${r.below ? ' is-danger' : ''}">${money(r.price)}</b>${r.below ? below : was}</span>
  </li>`;
}

const skelRow = () => `<li class="t4m-row" aria-hidden="true">${skeleton(40, { w: '40px', radius: 20 })}
  <span class="t4m-main">${skeleton(14, { w: '170px', radius: 4 })}${gap(6)}${skeleton(12, { w: '130px', radius: 4 })}${gap(8)}${skeleton(12, { w: '96px', radius: 4 })}</span>
  <span class="t4m-side">${skeleton(14, { w: '76px', radius: 4 })}${gap(6)}${skeleton(12, { w: '56px', radius: 4 })}</span></li>`;

function listBody(s) {
  const branch = bodyBranch({ kind: s.kind, items: s.items.length });
  if (branch === 'skeleton') return `<div class="t4m-scroll"><ul class="t4m-list">${Array.from({ length: 7 }, skelRow).join('')}</ul></div>`;
  if (branch === 'no-permission') return legacyEmpty({ ic: 'lock', title: 'Không có quyền truy cập', desc: 'Bạn không có quyền xem danh sách giá riêng.' });
  if (branch === 'empty' && isNoResult(s)) {
    const n = noResultParts(s);
    return emptyState({ header: [emptyMedia('searchOff'), emptyTitle(n.title), emptyDesc(n.desc)], content: `${gap(24)}${button(n.action, { variant: 'secondary' })}` });
  }
  if (branch === 'empty') return legacyEmpty({ ic: 'tag', title: 'Chưa có giá riêng nào', desc: 'Tạo giá riêng để bắt đầu.', action: s.canCreate ? 'Thêm giá riêng' : '' });
  const errMore = s.kind === 'error';
  const tail = errMore
    ? `<div class="t4m-tail is-error"><span>Không tải thêm được.</span><button type="button" class="t4m-link">Thử lại</button></div>`
    : s.reachedMax ? '<p class="t4m-tail">Đã ở cuối danh sách</p>' : '';
  const more = !errMore && !s.reachedMax ? Array.from({ length: 2 }, skelRow).join('') : '';
  return `<div class="t4m-scroll"${s.scrollEnd ? ' data-scroll-end' : ''}>${metaRow(s)}<ul class="t4m-list">${s.items.map(ruleRow).join('')}${more}</ul>${tail}</div>`;
}

export function listPage(s, v) { // eslint-disable-line no-unused-vars
  const isInitialError = s.kind === 'error' && s.items.length === 0;
  const loading = s.kind === 'loading-first';
  const body = isInitialError
    ? legacyEmpty({ ic: 'cloudOff', tone: 'danger', title: 'Không tải được danh sách', desc: 'Vui lòng kiểm tra kết nối internet\nhoặc thử lại sau.', action: 'Thử lại' })
    : `${toolsRow(s)}${quickChips(s, !loading && s.kind !== 'no-permission')}${activeFilterRow(s)}${listBody(s)}`;
  const emptyWithAction = !isInitialError && s.kind === 'loaded' && s.items.length === 0 && !isNoResult(s);
  const showFab = !isInitialError && s.canCreate && !emptyWithAction;
  return `<div class="t4-page t4m">
    <header class="t4m-bar"><button type="button" class="t4m-back" aria-label="Quay lại Khác">${icon('chevronLeft')}<span>Khác</span></button><h1>Giá riêng</h1><p>${s.total} giá riêng</p></header>
    ${body}
    ${showFab ? `<button type="button" class="t4m-fab" aria-label="Thêm giá riêng">${icon('plus')}</button>` : ''}
  </div>`;
}
```

### Web — `app/list-web.js:17-98`

```js
/** Số mẫu cho tab không chọn (Tất cả 24 · Đang áp dụng 15 · Dưới giá sàn 1, cùng số với các ca chip). */
const TAB_SAMPLE = { all: 24, applying: 15, belowFloor: 1 };
const TABS = [['all', 'Tất cả'], ['applying', 'Đang áp dụng'], ['belowFloor', 'Dưới giá sàn']];

const avatar = (name) => `<span class="t4w-av" aria-hidden="true">${esc(initials(name))}</span>`;

function head(s) {
  const cta = s.canCreate ? `<button type="button" class="t4-btn t4-btn--primary t4w-cta">${icon('plus')}<span>Thêm giá riêng</span></button>` : '';
  return `<div class="t4w-head"><div><h1>Giá riêng</h1><p>${s.total} giá riêng</p></div>${cta}</div>`;
}

function tabs(s) {
  const loading = s.kind === 'loading-first';
  return `<div class="t4w-tabs" role="tablist" aria-label="Lọc nhanh">${TABS.map(([id, label]) => {
    const on = s.quick === id;
    const n = loading ? null : on ? s.total : TAB_SAMPLE[id];
    return `<button type="button" role="tab" aria-selected="${on}" class="t4w-tab${on ? ' is-on' : ''}${id === 'belowFloor' ? ' is-danger' : ''}"><span>${label}</span>${n != null ? `<b>${n}</b>` : ''}</button>`;
  }).join('')}</div>`;
}

function tools(s) {
  const n = activeCount(s.filter);
  return `<div class="t4w-tools">
    <div class="t4w-search">${searchBar({ value: s.query, hint: 'Tìm theo khách hàng, SĐT, sản phẩm...', clear: !!s.query })}</div>
    <button type="button" class="t4w-tool${n ? ' is-active' : ''}" aria-label="Lọc quy tắc giá">${icon('tune')}<span>Bộ lọc</span>${n ? `<b>${n}</b>` : ''}</button>
    <span class="t4w-grow"></span>
    <button type="button" class="t4w-tool">${icon('swapVert')}<span>Sắp xếp: ${esc(sortLabel(s.sort))}</span>${icon('chevronDown')}</button>
  </div>`;
}

const HEAD_ROW = '<div class="t4w-tr t4w-tr--head"><span>Khách hàng</span><span>Sản phẩm</span><span class="is-num">Giá riêng</span><span class="is-num">Giá niêm yết</span><span>Hiệu lực</span><span>Trạng thái</span><span></span></div>';

function row(r) {
  const [label, tone] = STATUS[r.status];
  return `<div class="t4w-tr" tabindex="0">
      <span class="t4w-cust">${avatar(r.customer)}<b>${esc(r.customer)}</b></span>
      <span class="t4w-prod"><b>${esc(r.product)}</b><small>Đơn vị: ${esc(r.unit)}</small></span>
      <span class="is-num t4w-price${r.below ? ' is-danger' : ''}"><b>${money(r.price)}</b></span>
      <span class="is-num t4w-list">${r.list != null ? money(r.list) : '—'}</span>
      <span class="t4w-eff">${esc(effectiveText(r.from, r.to))}</span>
      <span class="t4w-status">${badge(label, { tone, small: true })}${r.below ? `<span class="t4w-floor">${icon('alert')}Dưới giá sàn</span>` : ''}</span>
      <span class="t4w-go">${icon('chevronRight')}</span>
    </div>`;
}

/** Dòng khung: tròn 32 + vạch theo cột. */
const skelRow = () => `<div class="t4w-tr t4w-tr--skel"><span class="t4w-cust">${skeleton(32, { radius: 16, w: '32px' })}${skeleton(14, { w: '140px', radius: 4 })}</span><span class="t4w-prod">${skeleton(14, { w: '160px', radius: 4 })}${skeleton(12, { w: '72px', radius: 4 })}</span><span class="is-num">${skeleton(14, { w: '80px', radius: 4 })}</span><span class="is-num">${skeleton(14, { w: '72px', radius: 4 })}</span><span>${skeleton(12, { w: '150px', radius: 4 })}</span><span>${skeleton(20, { w: '90px', radius: 10 })}</span><span></span></div>`;

const center = (html) => `<div class="t4w-center">${html}</div>`;
const legacy = ({ ic, title, desc = '', action = '', tone = '' }) => {
  const h = [emptyMedia(ic), emptyTitle(title)];
  if (desc) h.push(emptyDesc(desc));
  return emptyState({ header: h, tone, fill: false, content: action ? `${gap(32)}${button(action)}` : '' });
};

function table(s) {
  const branch = bodyBranch({ kind: s.kind, items: s.items.length });
  if (branch === 'skeleton') return `<div class="t4w-table">${HEAD_ROW}<div class="t4w-rows">${skelRow().repeat(8)}</div></div>`;
  if (branch === 'no-permission') return center(legacy({ ic: 'lock', title: 'Không có quyền truy cập', desc: 'Bạn không có quyền xem danh sách giá riêng.' }));
  // Rà luồng 2026-12-06: tìm / lọc không ra có trạng thái riêng (L-04) như iPhone; lỗi tải thêm có "Thử lại".
  if (branch === 'empty' && isNoResult(s)) {
    const n = noResultParts(s);
    return center(emptyState({ header: [emptyMedia('searchOff'), emptyTitle(n.title), emptyDesc(n.desc)], fill: false, content: `${gap(24)}${button(n.action, { variant: 'secondary' })}` }));
  }
  if (branch === 'empty') return center(legacy({ ic: 'tag', title: 'Chưa có giá riêng nào', desc: 'Tạo giá riêng để bắt đầu.', action: s.canCreate ? 'Thêm giá riêng' : '' }));
  const loader = s.kind === 'error'
    ? '<div class="t4w-more-err"><span>Không tải thêm được.</span><button type="button" class="t4w-link">Thử lại</button></div>'
    : s.reachedMax ? '' : skelRow();
  return `<div class="t4w-table">${HEAD_ROW}<div class="t4w-rows"${s.scrollEnd ? ' data-scroll-end' : ''}>${s.items.map(row).join('')}${loader}</div></div>
    <div class="t4w-foot"><span>Hiển thị <b>${s.items.length}</b> / ${s.total} giá riêng</span></div>`;
}

/** Trang PR-01 web: đầu trang + một thẻ (tab · công cụ · bảng · chân). Lỗi tải đầu → thẻ chỉ còn hộp lỗi (như Flutter thay cả thân). */
export function webListPage(s) {
  const initialError = s.kind === 'error' && s.items.length === 0;
  const cardBody = initialError
    ? center(legacy({ ic: 'cloudOff', tone: 'danger', title: 'Không tải được danh sách', desc: 'Vui lòng kiểm tra kết nối internet\nhoặc thử lại sau.', action: 'Thử lại' }))
    : `${tabs(s)}${tools(s)}${table(s)}`;
  // Danh sách rỗng: chỉ nút "Thêm giá riêng" giữa thẻ, đầu trang không lặp lại (rà luồng 2026-12-06, như iPhone).
  const emptyCta = s.kind === 'loaded' && s.items.length === 0 && !isNoResult(s);
  return `<div class="t4-page"><div class="t4w">${head({ ...s, canCreate: s.canCreate && !initialError && !emptyCta })}<div class="t4w-card">${cardBody}</div></div></div>`;
}
```

### Trạng thái rỗng dùng chung — `app/list.js:67-72`, `app/ds.js:127-139`

```js
/** Legacy VEmptyState (icon, title, description, actionLabel): canh giữa; nút VButton medium cách 32. tone primary / warning / danger đổi hộp icon. */
export function legacyEmpty({ ic, title, desc = '', action = '', tone = '' }) {
  const head = [emptyMedia(ic), emptyTitle(title)];
  if (desc) head.push(emptyDesc(desc));
  return emptyState({ header: head, tone, content: action ? `${gap(32)}${button(action)}` : '' });
}

/**
 * VEmptyState: đệm 24, nội dung canh giữa (cả dọc khi có chiều cao); VEmptyHeader tối đa 360, khe: sau phần tử 1 = 16, sau đó = 4.
 * VEmptyMedia: VIconBox 64 (icon 28), bo 16, nền surfaceAlt + icon textSecondary; tone danger → dangerBg + danger.
 * VEmptyTitle: headingH3 18/26 w700 canh giữa (tone danger → chữ danger). VEmptyDescription: bodyDefault textSecondary canh giữa.
 * header: mảng phần tử đã dựng (media / title / desc / gap(n)).
 */
export function emptyState({ header, content = '', tone = '', bg = '', fill = true, cls = '' }) {
  const items = header.map((h, i) => (i === 0 ? h : `<i class="t4-gap" style="height:${i === 1 ? 16 : 4}px"></i>${h}`)).join('');
  return `<div class="t4-empty${tone ? ` t4-empty--${tone}` : ''}${bg ? ` t4-empty--${bg}` : ''}${fill ? ' t4-empty--fill' : ''} ${cls}"><div class="t4-empty__inner"><div class="t4-empty__head">${items}</div>${content}</div></div>`;
}
export const emptyMedia = (ic) => iconBox({ ic, size: 64, iconSize: 28.16, radius: 16, cls: 't4-empty__media' });
export const emptyTitle = (text) => `<h2 class="t4-empty__title">${esc(text).replace(/\n/g, '<br>')}</h2>`;
export const emptyDesc = (text) => `<p class="t4-empty__desc">${esc(text).replace(/\n/g, '<br>')}</p>`;
```

### CSS iPhone — `styles/t4.css:798-860`

```css
/* PR-01 Danh sách giá riêng — iPhone (list.js listPage, chốt qua Impeccable Live 2026-12-04): hàng phẳng như SP-01 iPhone TH-02 (.t2l-*) */
.t4m { position: relative; display: flex; flex-direction: column; height: 100%; background: var(--c45-v2-surface-canvas); }
.t4m .t4m-bar { flex: 0 0 auto; padding: 6px 16px 4px; background: var(--c45-v2-surface-default); }
.t4m .t4m-bar h1 { margin: 0; font-size: 22px; line-height: 32px; font-weight: 700; letter-spacing: -0.3px; color: var(--c45-v2-text-primary); }
.t4m .t4m-bar p { margin: 0; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; }
/* ← "Khác" trên danh sách iPhone (rà luồng 2026-12-06: /pricing không có thanh dưới, cần lối về). */
.t4m .t4m-back { display: inline-flex; align-items: center; gap: 2px; height: 32px; margin: 0 0 0 -8px; padding: 0 8px 0 2px; border: 0; background: none; font: inherit; font-size: var(--sh-fs-md); font-weight: 500; color: var(--c45-v2-info-500); cursor: pointer; }
.t4m .t4m-back svg { font-size: 22px; }
.t4m .t4m-tools { flex: 0 0 auto; display: flex; gap: var(--c45-v2-space-2); padding: 8px 16px 10px; background: var(--c45-v2-surface-default); }
.t4m .t4m-tools .t4-search { height: 44px; font-size: 18px; }
.t4m .t4m-filter { flex: 0 0 auto; display: inline-flex; align-items: center; gap: 6px; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-strong); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-primary); cursor: pointer; }
.t4m .t4m-filter svg { font-size: 18px; color: var(--c45-v2-text-secondary); }
.t4m .t4m-filter.is-on { background: var(--c45-v2-surface-brand); border-color: var(--c45-v2-border-brand); color: var(--c45-v2-text-brand); }
.t4m .t4m-filter.is-on svg { color: var(--c45-v2-text-brand); }
.t4m .t4m-chips { flex: 0 0 auto; display: flex; gap: 6px; padding: 0 16px 10px; overflow-x: auto; scrollbar-width: none; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t4m .t4m-chips::-webkit-scrollbar { display: none; }
.t4m .t4m-chip { flex: 0 0 auto; display: inline-flex; align-items: center; gap: 6px; height: 34px; padding: 0 10px 0 12px; border: 1px solid var(--c45-v2-border-strong); border-radius: var(--c45-v2-radius-pill); background: var(--c45-v2-surface-default); font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-primary); white-space: nowrap; cursor: pointer; }
.t4m .t4m-chip span { font-size: var(--sh-fs-xs); color: var(--c45-v2-text-muted); font-variant-numeric: tabular-nums; }
.t4m .t4m-chip.is-danger span { color: var(--c45-v2-text-danger); }
.t4m .t4m-chip.is-on { background: var(--c45-v2-action-primary-default); border-color: var(--c45-v2-action-primary-default); color: var(--c45-v2-text-inverse); }
.t4m .t4m-chip.is-on span { color: var(--c45-v2-primary-150); }
.t4m .t4m-active { flex: 0 0 auto; display: flex; align-items: center; gap: 8px; padding: 2px 8px 2px 16px; background: var(--c45-v2-surface-brand); border-bottom: 1px solid var(--c45-v2-border-default); font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t4m .t4m-active > span { flex: 1; min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.t4m .t4m-active b { font-weight: 600; color: var(--c45-v2-text-primary); }
.t4m .t4m-link { flex: 0 0 auto; min-height: 40px; padding: 0 8px; border: 0; background: none; font: inherit; font-size: var(--sh-fs-xs); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t4m .t4m-scroll { flex: 1; min-height: 0; overflow-y: auto; scrollbar-width: none; padding-bottom: 96px; }
.t4m .t4m-scroll::-webkit-scrollbar { display: none; }
.t4m .t4m-meta { display: flex; align-items: center; justify-content: space-between; gap: 8px; padding: 6px 8px 2px 16px; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; }
.t4m .t4m-meta b { color: var(--c45-v2-text-primary); }
.t4m .t4m-sort { display: inline-flex; align-items: center; gap: 4px; min-width: 0; min-height: 36px; padding: 0 8px; border: 0; background: none; font: inherit; font-size: var(--sh-fs-xs); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t4m .t4m-sort span { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.t4m .t4m-sort svg { flex: 0 0 auto; font-size: 16px; }
.t4m .t4m-list { margin: 4px 0 0; padding: 0; list-style: none; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t4m .t4m-row { position: relative; display: flex; align-items: flex-start; gap: 12px; padding: 12px 16px; cursor: pointer; }
.t4m .t4m-row + .t4m-row::before { content: ''; position: absolute; top: 0; left: 68px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t4m .t4m-row > .t4-ibox { flex: 0 0 40px; }
.t4m .t4m-main { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t4m .t4m-cus { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4m .t4m-prod { display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; font-size: var(--sh-fs-sm); line-height: 18px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4m .t4m-foot { display: flex; align-items: center; gap: 8px; min-width: 0; margin-top: 4px; }
.t4m .t4m-eff { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-muted); font-variant-numeric: tabular-nums; }
.t4m .t4m-stat { display: inline-flex; align-items: center; gap: 5px; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; white-space: nowrap; color: var(--c45-v2-text-secondary); }
.t4m .t4m-stat i { width: 6px; height: 6px; border-radius: var(--c45-v2-radius-pill); background: var(--c45-v2-neutral-400); }
.t4m .t4m-stat.is-success { color: var(--c45-v2-text-brand); }
.t4m .t4m-stat.is-success i { background: var(--c45-v2-success-500); }
.t4m .t4m-stat.is-info { color: var(--c45-v2-info-500); }
.t4m .t4m-stat.is-info i { background: var(--c45-v2-info-500); }
.t4m .t4m-stat.is-warning { color: var(--c45-v2-warning-500); }
.t4m .t4m-stat.is-warning i { background: var(--c45-v2-warning-400); }
.t4m .t4m-side { flex: 0 0 auto; display: flex; flex-direction: column; align-items: flex-end; gap: 2px; padding-top: 1px; }
.t4m .t4m-money { font-family: var(--c45-v2-font-mono); font-size: 15px; line-height: 20px; font-weight: 700; color: var(--c45-v2-text-primary); white-space: nowrap; }
.t4m .t4m-money.is-danger { color: var(--c45-v2-text-danger); }
.t4m .t4m-was { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-muted); font-variant-numeric: tabular-nums; white-space: nowrap; }
.t4m .t4m-was s { text-decoration-color: var(--c45-v2-neutral-400); }
.t4m .t4m-below { display: inline-flex; align-items: center; gap: 4px; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-danger); white-space: nowrap; }
.t4m .t4m-below svg { font-size: 13px; }
.t4m .t4m-row.is-off > .t4-ibox, .t4m .t4m-row.is-off .t4m-cus, .t4m .t4m-row.is-off .t4m-money { opacity: 0.6; }
.t4m .t4m-tail { display: flex; align-items: center; justify-content: center; gap: 4px; margin: 0; padding: 12px 16px; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-muted); }
.t4m .t4m-tail.is-error { color: var(--c45-v2-text-danger); }
.t4m .t4m-fab { position: absolute; right: 16px; bottom: 16px; z-index: 5; display: grid; place-items: center; width: 56px; height: 56px; padding: 0; border: 0; border-radius: var(--c45-v2-radius-5, 16px); background: var(--c45-v2-action-primary-default); color: var(--c45-v2-text-inverse); font-size: 26px; box-shadow: var(--c45-v2-elevation-e2); cursor: pointer; }
.sh-app[data-device="iphone"][data-layout="bare"] .t4m .t4m-fab { bottom: 50px; }
.t4m > .t4-empty { flex: 1; }
/* PR-02 Bộ lọc giá riêng — iPhone (list.js filterSheet, chốt qua Impeccable Live 2026-12-04): mỗi nhóm một thanh phân đoạn */
```

### CSS web — `styles/t4.css:456-517`

```css
/* ---------------------------------------------------------------- PR-01 web (≥ 1024) — chốt Impeccable Live 2026-12-01, app/list-web.js */
.t4w { --t4w-cols: minmax(220px, 1.5fr) minmax(220px, 1.6fr) 128px 112px 188px 128px 20px; flex: 1; min-height: 0; display: flex; flex-direction: column; }
.t4w-head { flex: 0 0 auto; display: flex; align-items: flex-end; justify-content: space-between; gap: 16px; padding: 24px 32px 16px; }
.t4w-head h1 { margin: 0; font-size: 28px; line-height: 40px; font-weight: 700; letter-spacing: -0.5px; color: var(--c45-v2-text-primary); }
.t4w-head p { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4w-cta { height: 40px; gap: 6px; padding: 0 14px 0 12px; }
.t4w-cta svg { width: 18px; height: 18px; }
.t4w-card { flex: 1; min-height: 0; display: flex; flex-direction: column; margin: 0 32px 24px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); overflow: hidden; }
.t4w-tabs { flex: 0 0 auto; display: flex; gap: 4px; padding: 0 12px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t4w-tab { position: relative; display: inline-flex; align-items: center; gap: 8px; height: 48px; padding: 0 12px; border: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-secondary); cursor: pointer; }
.t4w-tab:hover { color: var(--c45-v2-text-primary); }
.t4w-tab b { min-width: 24px; padding: 0 7px; border-radius: 999px; background: var(--c45-v2-neutral-150); font-size: var(--sh-fs-xs); line-height: 20px; text-align: center; font-variant-numeric: tabular-nums; }
.t4w-tab.is-danger b { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
.t4w-tab.is-on { color: var(--c45-v2-text-brand); }
.t4w-tab.is-on b { background: var(--c45-v2-surface-brand); color: var(--c45-v2-text-brand); }
.t4w-tab.is-on::after { content: ''; position: absolute; left: 8px; right: 8px; bottom: -1px; height: 2px; border-radius: 2px; background: var(--c45-v2-action-primary-default); }
.t4w-tools { flex: 0 0 auto; display: flex; align-items: center; gap: 8px; padding: 12px 20px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t4w-search { flex: 1; max-width: 440px; display: flex; }
.t4w-search .t4-search { height: 40px; font-size: 18px; }
.t4w-grow { flex: 1; }
.t4w-tool { display: inline-flex; align-items: center; gap: 6px; height: 40px; padding: 0 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); font: inherit; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-primary); cursor: pointer; white-space: nowrap; }
.t4w-tool:hover { background: var(--c45-v2-neutral-50); }
.t4w-tool svg { width: 18px; height: 18px; color: var(--c45-v2-text-secondary); }
.t4w-tool.is-active { border-color: var(--c45-v2-border-brand); background: var(--c45-v2-surface-brand); color: var(--c45-v2-text-brand); }
.t4w-tool.is-active svg { color: var(--c45-v2-action-primary-default); }
.t4w-tool b { min-width: 20px; padding: 0 6px; border-radius: 999px; background: var(--c45-v2-action-primary-default); color: var(--c45-v2-text-inverse); font-size: var(--sh-fs-xs); line-height: 20px; text-align: center; }
.t4w-table { flex: 1; min-height: 0; display: flex; flex-direction: column; }
.t4w-rows { flex: 1; min-height: 0; overflow-y: auto; }
.t4w-tr { display: grid; grid-template-columns: var(--t4w-cols); align-items: center; column-gap: 16px; padding: 10px 20px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t4w-tr > span { min-width: 0; font-size: var(--sh-fs-md); line-height: 22px; color: var(--c45-v2-text-primary); }
.t4w-tr .is-num { text-align: right; }
.t4w-tr--head { flex: 0 0 auto; padding-block: 8px; background: var(--c45-v2-neutral-50); }
.t4w-tr--head > span { font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t4w-rows .t4w-tr { cursor: pointer; transition: background-color .12s ease-out; }
.t4w-rows .t4w-tr:hover { background: var(--c45-v2-neutral-50); }
.t4w-rows .t4w-tr:last-child { border-bottom: 0; }
.t4w-rows .t4w-tr--skel { cursor: default; }
.t4w-rows .t4w-tr--skel:hover { background: transparent; }
.t4w-tr--skel .is-num { display: flex; justify-content: flex-end; }
.t4w-tr--skel .t4w-prod { gap: 6px; }
.t4w-av { display: inline-grid; place-items: center; flex: 0 0 32px; width: 32px; height: 32px; border-radius: 999px; background: var(--c45-v2-surface-success); color: var(--c45-v2-action-primary-default); font-size: 12px; font-weight: 600; line-height: 1; }
.t4w-cust { display: flex; align-items: center; gap: 10px; }
.t4w-cust b, .t4w-prod b { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-weight: 600; }
.t4w-prod { display: flex; flex-direction: column; }
.t4w-prod small { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4w-price { display: flex; flex-direction: column; align-items: flex-end; gap: 2px; }
.t4w-price b { font-family: var(--c45-v2-font-mono); font-weight: 600; }
.t4w-price.is-danger b { color: var(--c45-v2-text-danger); }
.t4w-list { font-family: var(--c45-v2-font-mono); color: var(--c45-v2-text-secondary) !important; }
.t4w-eff { font-size: var(--sh-fs-sm) !important; color: var(--c45-v2-text-secondary) !important; white-space: nowrap; }
.t4w-go { display: grid; color: var(--c45-v2-text-muted); opacity: 0; transition: opacity .12s ease-out; }
.t4w-go svg { width: 18px; height: 18px; }
.t4w-rows .t4w-tr:hover .t4w-go, .t4w-rows .t4w-tr:focus-visible .t4w-go { opacity: 1; }
.t4w-foot { flex: 0 0 auto; padding: 10px 20px; border-top: 1px solid var(--c45-v2-border-default); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4w-foot b { color: var(--c45-v2-text-primary); font-weight: 600; }
/* Lỗi tải thêm (rà luồng 2026-12-06). */
.t4w-more-err { display: flex; align-items: center; justify-content: center; gap: 8px; padding: 12px 20px; font-size: var(--sh-fs-sm); line-height: 20px; color: var(--c45-v2-text-danger); border-top: 1px solid var(--c45-v2-border-default); }
.t4w-link { padding: 0 4px; border: 0; background: none; font: inherit; font-weight: 600; color: var(--c45-v2-info-500); cursor: pointer; }
.t4w-center { flex: 1; min-height: 0; display: flex; align-items: center; justify-content: center; padding: 32px; }
.t4w-status { display: flex; flex-direction: column; align-items: flex-start; gap: 4px; }
.t4w-floor { display: inline-flex; align-items: center; gap: 4px; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-danger); white-space: nowrap; }
.t4w-floor svg { width: 14px; height: 14px; flex: 0 0 14px; }
```

### CSS DS dùng ở hai khổ — `styles/t4.css:98-103`, `:120-128`, `:228`, `:249`, `:151-166`

```css
/* VSearchBar outlined: 44, đệm 12, viền borderInput, kính lúp 20 textSecondary + khe 5 */
.t4-search { flex: 1; min-width: 0; display: flex; align-items: center; gap: 5px; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); color: var(--c45-v2-text-secondary); font-size: 20px; }
.t4-search input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t4-search input::-webkit-search-cancel-button { display: none; }
.t4-search:focus-within, .t4-search.is-focus { border-color: var(--c45-v2-action-primary-default); box-shadow: 0 0 0 3px var(--c45-v2-surface-success); }
.t4-search__clear { display: grid; place-items: center; width: 40px; height: 40px; margin-right: -10px; padding: 0; border: 0; border-radius: var(--c45-v2-radius-pill); background: transparent; color: var(--c45-v2-text-secondary); font-size: 20px; cursor: pointer; }
.t4-badge { display: inline-flex; flex: 0 0 auto; align-self: flex-start; padding: 6px 10px; border-radius: var(--c45-v2-radius-pill); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; white-space: nowrap; }
.t4-badge--sm { padding: 2px 8px; font-size: var(--sh-fs-xs); line-height: 18px; }
.t4-badge--success { background: var(--c45-v2-surface-success); color: var(--c45-v2-text-success); }
.t4-badge--warning { background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); }

.t4-ibox { display: grid; place-items: center; flex: 0 0 auto; border-radius: var(--c45-v2-radius-icon-box); background: var(--c45-v2-surface-default); color: var(--c45-v2-text-primary); }
.t4-ibox--circle { border-radius: var(--c45-v2-radius-pill); }
.t4-ibox b { font-weight: 600; line-height: 1; }
.t4-ibox--success { background: var(--c45-v2-surface-success); color: var(--c45-v2-action-primary-default); }
.t4-badge--neutral { background: var(--c45-v2-surface-canvas); color: var(--c45-v2-text-primary); }
.t4-badge--info { background: var(--c45-v2-surface-info); color: var(--c45-v2-text-info); }
/* VEmptyState: đệm 24; header ≤ 360 */
.t4-empty { flex: 0 0 auto; display: flex; flex-direction: column; align-items: center; padding: var(--c45-v2-space-6); }
.t4-empty--fill { flex: 1; min-height: 0; justify-content: center; }
.t4-empty--surface { background: var(--c45-v2-surface-default); border-radius: var(--c45-v2-radius-card); }
.t4-empty__inner { display: flex; flex-direction: column; align-items: center; }
.t4-empty__head { max-width: 360px; display: flex; flex-direction: column; align-items: center; }
.t4-empty__media { background: var(--c45-v2-surface-canvas); color: var(--c45-v2-text-secondary); }
.t4-empty--danger .t4-empty__media { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
.t4-empty__title { margin: 0; text-align: center; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4-empty--danger .t4-empty__title { color: var(--c45-v2-text-danger); }
.t4-empty__desc { margin: 0; text-align: center; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }

/* VSkeleton */
.t4-skel { display: block; flex: 0 0 auto; background: var(--c45-v2-border-default); animation: t4-pulse 1.2s ease-in-out infinite alternate; }
@keyframes t4-pulse { from { opacity: 1; } to { opacity: .45; } }
@media (prefers-reduced-motion: reduce) { .t4-skel { animation: none; } }
```

### Token CSS → Flutter

| CSS | Flutter |
|---|---|
| `action-primary-default` #2F7A3A | `colors.primary` |
| `surface-default` / `surface-canvas` | `colors.surface` / `colors.background` |
| `surface-brand` #EBF4EE, `border-brand` #BDD9C2, `text-brand` #26612F | `colors.surfaceBrand`, `colors.borderBrand`, `colors.textBrand` |
| `surface-success` #EBF4EE (nền avatar, vòng focus) | `colors.successBg` |
| `surface-danger` #F8ECEC, `text-danger` #B53232 | `colors.dangerBg`, `colors.danger` |
| `surface-warning`, `text-warning` / `warning-500` #935A0A | `colors.warningBg`, `colors.warning` |
| `info-500` #2559C4 ("‹ Khác", "Thử lại" web, chấm "Chưa hiệu lực") | `colors.info` (= `VColors.blue600` #2559C4) |
| `border-default` / `border-strong` / `border-input` | `colors.borderDefault` / `borderStrong` / `borderInput` |
| `text-primary` / `text-secondary` / `text-muted` / `text-inverse` | `colors.textPrimary` / `textSecondary` / `textMuted` / `textInverse` |
| `neutral-50` #F8FAFB, `neutral-150` #F1F3F5, `neutral-400` #9AA3AD | `VColors.neutral50`, `VColors.neutral150`, `VColors.neutral400` |
| `success-500` #2F7A3A, `warning-400` #E5A41F | `colors.success`, `VColors.yellow400` |
| `primary-150` #DCEFDE (số trên chip đang chọn) | `VColors.primary100` (#DDEBE0, lệch nhỏ chấp nhận — như T2-F1) |
| `elevation-e2` | `VShadows.e2` |
| `radius-input` 8, `radius-card` 12, `radius-pill`, `radius-5` 16 | `VRadius.input`, `VRadius.card`, `VRadius.pill`, `VRadius.r16` |
| Chữ `fs-xs` 12 / `fs-sm` 13 / `fs-md` 14 | `VTypography.caption` / `bodySmall` / `bodyDefault` (+ `copyWith(fontWeight, height)`) |
| 22 / 32 w700 ls −0.3 (tiêu đề iPhone), 28 / 40 w700 ls −0.5 (tiêu đề web), 15 / 20 w700 mono (giá iPhone) | Số kèm `// t4.css:801`, `// t4.css:459`, `// t4.css:848` |
| `font-mono` | `VTypography.bodyDefaultMono` (giá web), `bodyDefaultMono.copyWith(fontSize: 15, height: 20 / 15, fontWeight: w700)` (giá iPhone) |
| `font-variant-numeric: tabular-nums` | `FontFeature.tabularFigures()` |

### Ánh xạ phần tử → Flutter

| Prototype | Flutter |
|---|---|
| `.t4m` | `PriceRuleListNarrow`: `ColoredBox(background)` + `Stack[Column(...), FAB]` |
| `.t4m-bar` + `.t4m-back` | Khối `surface` đệm 6 / 16 / 4: nút "‹ Khác" (`InkWell` cao 32, lề trái −8, `VIcon(chevronLeft, 22, info)` + khe 2 + "Khác" `bodyDefault` w500 `info`, `Semantics(button, label: 'Quay lại Khác')`, Q16); "Giá riêng" 22 / 32 w700 ls −0.3 `textPrimary`; "<N> giá riêng" `caption` w600 h 16 `textSecondary` tabular (Q6) |
| `.t4m-tools` + `.t4-search` | Hàng nền `surface` đệm 8 / 16 / 10, khe 8: `VSearchBar(controller, hintText: 'Tìm khách hàng, sản phẩm...')` cao 44 (`Expanded`) + nút "Lọc" (`_NarrowFilterButton`: cao 44, đệm 12, viền `borderStrong` bo `input`, nền `surface`, `VIcon(tune, 18, textSecondary)` + khe 6 + chữ `bodySmall` w600; đang lọc → nền `surfaceBrand`, viền `borderBrand`, chữ + icon `textBrand`, nhãn "Lọc · n"; `semanticLabel` "Lọc giá riêng, đang lọc n") |
| `.t4m-chips` / `.t4m-chip` | `SingleChildScrollView` ngang, đệm 0 / 16 / 10, khe 6, nền `surface`, gạch dưới `borderDefault`; chip cao 34 bo pill viền `borderStrong` đệm 12 / 10, chữ `bodySmall` w600 + khe 6 + số `caption` `textMuted` tabular (belowFloor số `danger`); chọn: nền + viền `primary`, chữ `textInverse`, số `VColors.primary100`; `Semantics(selected:)` |
| `.t4m-active` | Chỉ khi `advancedFilter.activeCount > 0`: hàng nền `surfaceBrand` đệm 2 / 8 / 2 / 16 gạch dưới; "Đang lọc: **a · b**" `caption` h 16 `textSecondary` (đậm w600 `textPrimary`) 1 dòng `…`; nút "Xóa lọc" min cao 40 đệm 8 `caption` w600 `textBrand` (Q13) |
| `.t4m-meta` + `.t4m-sort` | Đầu danh sách cuộn: đệm 6 / 8 / 2 / 16; trái `Text.rich` "Hiển thị **n** / total" `caption` h 16 `textSecondary` tabular; phải nút sắp xếp min cao 36 đệm 8: `VIcon(swapVert, 16, textBrand)` + khe 4 + nhãn `caption` w600 `textBrand` 1 dòng `…` (Q14) |
| `.t4m-list` / `.t4m-row` | Khối nền `surface` lề trên 4, viền trên / dưới `borderDefault`; dòng `InkWell` đệm 12 / 16 khe 12 canh trên; vạch giữa dòng thụt trái 68 (`Divider(indent: 68, height: 1)`); `ValueKey('price_rule_row_$id')`, `Semantics(button, label: '<khách>, <SP>')` |
| avatar | `VAvatar(name: khách, size: 40, textSize: 14, backgroundColor: colors.successBg)` (chữ `primary` — kiểm màu chữ mặc định của `VAvatar` ở golden) |
| `.t4m-main` | `Expanded(Column)` khe 2: khách `bodyDefault` w600 h 20 1 dòng `…`; "<SP> · <ĐV>" `bodySmall` w500 h 18 `textSecondary` tối đa 2 dòng; khe 4 + hàng: chấm trạng thái + khe 8 + hiệu lực gọn `caption` h 16 `textMuted` tabular 1 dòng `…` |
| `.t4m-stat` | Chấm 6 tròn + khe 5 + nhãn `caption` w600 h 16: success chữ `textBrand` chấm `success`; info chữ + chấm `info`; warning chữ `warning` chấm `VColors.yellow400`; neutral chữ `textSecondary` chấm `VColors.neutral400` (`priceRuleStatusLook`, Task 2) |
| `.t4m-side` | Cột phải canh phải khe 2, đệm trên 1: giá 15 / 20 w700 mono (`danger` khi dưới sàn); dưới: dưới sàn → `VIcon(warning, 13, danger)` + khe 4 + "Dưới giá sàn" `caption` w600 `danger`; có giá niêm yết → "<niêm yết gạch ngang (màu gạch `VColors.neutral400`)> ±p%" `caption` `textMuted`; không → "Chưa có giá niêm yết" |
| `.is-off` | avatar, tên khách, giá `Opacity(0.6)` khi `derivedStatus` ∈ {disabled, expired} |
| `.t4m-tail` | "Đã ở cuối danh sách" `caption` `textMuted` giữa đệm 12 / 16; lỗi: "Không tải thêm được." `danger` + khe 4 + nút "Thử lại" `caption` w600 `textBrand` (Q12) |
| `.t4m-fab` | `_CreateFab` 56, bo `VRadius.r16`, nền `primary`, `VIcon(add, 26, textInverse)`, bóng `VShadows.e2`, `Positioned(right 16, bottom 16)`, `Semantics(button, label: 'Thêm giá riêng')`, `Key('btn_create_price_rule')` (Q15). Danh sách đệm đáy 96 |
| `legacyEmpty` / `emptyState` | `VEmptyState` (`VEmptyMedia(icon)`, `VEmptyTitle`, `VEmptyDescription`; `tone: danger` cho lỗi đầu) + `VEmptyContent` nút cách 32 (`VButton` chính) / 24 (`VButton.secondary` cho L-04) |
| `.t4w` / `.t4w-head` | `PriceRuleListWide`: `Column`; đầu đệm 24 / 32 / 16, canh đáy: "Giá riêng" 28 / 40 w700 ls −0.5 + "<N> giá riêng" `bodyDefault` w500 h 22 `textSecondary`; phải `VButton` "Thêm giá riêng" cao 40 `leading: VIcons.add` (Q15) |
| `.t4w-card` | `Expanded(Container)` lề 0 / 32 / 24, viền `borderDefault`, bo `card`, nền `surface`, `ClipRRect` |
| `.t4w-tabs` / `.t4w-tab` | Hàng đệm ngang 12 khe 4 + gạch dưới; tab cao 48 đệm 12 khe 8: chữ `bodyDefault` w600 `textSecondary` (chọn `textBrand` + vạch dưới 2 bo 2 `primary` thụt 8); viên số min 24 đệm 7 cao 20 bo pill nền `VColors.neutral150` `caption` tabular (belowFloor nền `dangerBg` chữ `danger`; chọn nền `surfaceBrand` chữ `textBrand`); `Semantics(selected:)`; `ValueKey('price_rule_quick_…')` |
| `.t4w-tools` | Hàng đệm 12 / 20 khe 8 gạch dưới: ô tìm cao 40 tối đa 440 (`hintText: 'Tìm theo khách hàng, SĐT, sản phẩm...'`); nút "Bộ lọc" cao 40 đệm 12 viền `borderInput` bo `input` chữ `bodyDefault` w600, icon 18 `textSecondary`, đang lọc nền `surfaceBrand` viền `borderBrand` chữ `textBrand` icon `primary` + viên số 20 nền `primary` chữ `textInverse` `caption`; `Spacer`; nút "Sắp xếp: <nhãn>" cùng kiểu + `VIcon(chevronDown, 18)` |
| `.t4w-tr--head` | Hàng nền `VColors.neutral50` đệm 8 / 20: `caption` w600 h 18 `textSecondary`; cột số canh phải |
| `.t4w-tr` | `_PriceRuleTableRow`: `InkWell` đệm 10 / 20, gạch dưới (dòng cuối không), hover `VColors.neutral50`, `selectedId` → `surfaceBrand`; `FocusableActionDetector` Enter / Space mở; › 18 `textMuted` chỉ hiện khi hover / focus |
| `.t4w-cust` | avatar 32 (`VAvatar(size: 32, textSize: 12, backgroundColor: successBg)`) + khe 10 + tên `bodyDefault` w600 1 dòng `…` |
| `.t4w-prod` | tên SP `bodyDefault` w600 1 dòng `…` + "Đơn vị: <ĐV>" `bodySmall` w500 h 20 `textSecondary` |
| `.t4w-price` / `.t4w-list` | giá `bodyDefaultMono` w600 phải (`danger` khi dưới sàn); niêm yết `bodyDefaultMono` `textSecondary` phải, thiếu "—" |
| `.t4w-eff` | `effectiveText` `bodySmall` `textSecondary` 1 dòng |
| `.t4w-status` | `PriceRuleStatusBadge` bản nhỏ (`VBadge(isSmall: true, tone)`) + khi dưới sàn khe 4 + `VIcon(warning, 14, danger)` + khe 4 + "Dưới giá sàn" `caption` w600 h 18 `danger` |
| `.t4w-foot` | Hàng đệm 10 / 20 gạch trên: "Hiển thị **n** / total giá riêng" `bodySmall` w500 `textSecondary` (số `textPrimary` w600) |
| `.t4w-more-err` | Dòng đệm 12 / 20 gạch trên canh giữa: "Không tải thêm được." `bodySmall` `danger` + khe 8 + "Thử lại" w600 `info` (Q12) |
| `.t4w-center` | `Center` đệm 32 chứa `VEmptyState` (không `fill`) |
| khung xương | `VSkeletonScope` chỉ bọc dòng khung (T2-F1 Kết quả); iPhone dòng: tròn 40 + vạch 170×14 / 130×12 / 96×12 bo 4 + phải 76×14 / 56×12; web: tròn 32 + 140×14 · 160×14 / 72×12 · 80×14 · 72×14 · 150×12 · 90×20 bo 10 |

## Bảng "Đang làm gì"

| Thứ bị thay / xoá | Đang làm gì | Sau khi sửa nằm ở đâu | Test giữ hành vi |
|---|---|---|---|
| 8 `GoRoute` `/pricing…` cấp ngang | Mỗi màn một route; `/pricing/:ruleId/edit` không `extra` → `go('/pricing')` | Lồng dưới `/pricing` (Q1), `builder` / xử lý `extra` giữ | có sẵn `router_edit_without_extra_goes_list`; T0 `t0_deep_link_detail_opens` |
| `PricingListPage` + `VPageScaffold` | App bar "Giá riêng" + "<totalCount> giá riêng", FAB `VFloatingActionButton` khi `canCreate` | Đầu Narrow / Wide (Q6, Q15) | T0 `t0_title_and_create` (đổi số theo Q6 — **đổi có chủ đích**, ghi trong test) |
| `PriceRuleListSearchAndFilter` | Ô tìm debounce 350 ms → `cubit.search`; nút lọc 44 (số khi lọc) → sheet lọc; 3 chip → `applyQuickFilter`; "Sắp xếp: … ›" → sheet sắp xếp | Ô tìm ở trang (Q3); nút lọc / sắp xếp mở sheet cũ (Q14); chip / tab có số | T0 `t0_search_debounced_once`, `t0_quick_below_floor_params`, `t0_filter_sheet_applies`, `t0_sort_sheet_applies` |
| `PriceRuleListView` + `PriceRuleCard` | Thẻ: avatar, khách, SP, "Đơn vị: …", badge, giá riêng / niêm yết, hiệu lực; chạm → `push('/pricing/$id')` rồi `refresh()`; vạch khung khi tải thêm | Dòng Narrow / bảng Wide; chạm giữ `push` + `refresh` (Q23) | T0 `t0_tap_row_opens_detail_and_refreshes` (tìm theo chữ tên khách) |
| `_onScroll` | Còn 200 px → `fetchRules()` (cubit bỏ qua khi đã hết) | Giữ; bỏ qua khi `PriceRuleListError` (Q12) | T0 `t0_scroll_loads_next_page` |
| `_PriceRuleListBody` | Khung 6 thẻ; khoá; lỗi rỗng; rỗng "Chưa có giá riêng nào" (kể cả khi tìm không ra) | Q11 (L-04 mới — **đổi có chủ đích**) | T0 `t0_empty_copy`; Task 4 / 5 |
| `PriceRuleListCubit.applyQuickFilter` / `applyAdvancedFilter` | Chip applying ⇄ status applying; chip belowFloor ⇄ warning belowFloor | Bỏ cặp applying (Q4); giữ belowFloor | có sẵn `switching quick filter to all clears applying status in advancedFilter` → viết lại thành `quick applying does not touch advanced status`; `b1_quick_below_floor_params` giữ |
| `PriceRuleListCubit` lỗi | `Error` giữ `items`; trang hiện danh sách, vạch khung đứng mãi | `Error` + items → dòng "Thử lại" (Q12) | Task 2 / 4 |
| `presentation.dart` exports | Xuất card, list view, search-and-filter | Gỡ 3 dòng (Q22) | `dart analyze` |
| `StoreShell._unboundedPrefixes` | Không có `/pricing` (thân bó 1120 ở ≥ 1024) | Thêm (Q17) | Task 3 `store_shell_test` |

## Review Focus

1. **Gõ nhanh rồi đổi chip** ("an" → "an phát" → chip "Dưới giá sàn"): chỉ kết quả của lời gọi cuối được vẽ; số trên chip là của "an phát" (Q21, Q5). Test ở Task 2 `stale response is ignored`.
2. **Chip "Đang áp dụng" + bộ lọc nâng cao "Đã tắt"**: danh sách rỗng → trạng thái "Không tìm thấy giá riêng" + "Xóa lọc"; chạm "Xóa lọc" về "Tất cả", không lọc nâng cao, **giữ từ khoá**, đúng 1 lời `search`. Test ở Task 2 `clearFilters keeps query`, Task 4 `no-result clear filters`.
3. **% âm nửa đơn vị**: giá 89.500đ / niêm yết 100.000đ → "-10%": `percentVsList(89500, 100000) == -10` (JS `Math.round(-10.5) = -10`), `percentVsList(10050, 10000) == 1`. Test ở Task 2.
4. **Lỗi tải trang 2 rồi cuộn tiếp**: không tự gọi lại, chỉ "Thử lại" gọi, danh sách cũ còn nguyên. Test ở Task 2 + Task 4.
5. **Web 1024 / 840**: bảng không tràn, cột ẩn đúng Q10; chữ to 1,3 ở 1280 vẫn không tràn tab / nút. Test ở Task 5.
6. **Deep link `/pricing/r1` rồi ←, và `push` dòng từ danh sách**: đúng một trang danh sách trong cây (kể cả offstage), không lời `search` thừa khi chi tiết mở; về danh sách đã tải (không màn trắng), +1 lời khi quay về. Test ở Task 0 + Task 3.

---

### Task 0: Test giữ hành vi trên code cũ

**Files:**
- Create: `apps/erp/test/features/pricing/presentation/t4f1_behavior_preservation_test.dart`

**Interfaces:**
- Consumes: `test/features/pricing/pricing_e2e_harness.dart` (`setUpPricingE2E`, `buildPricingRouter`, `findByWgtKey`), `support/fake_customer_price_rule_repository.dart` (`searchCalls`, tham số lần gọi cuối). Chỉ tìm theo chữ / `Key` có sẵn, không theo kiểu widget sẽ bị xoá.

- [ ] **Step 1: Viết ca** ở 390 × 844:

```dart
testWidgets('t0_title_and_create', …)                 // '<total> giá riêng' findsOneWidget; có nút tạo (tìm theo Semantics label 'Thêm giá riêng' hoặc icon add) khi createManual
testWidgets('t0_search_debounced_once', …)            // gõ 'an' vào ô tìm; pump(349ms) → searchCalls không đổi; pump(1ms) → +1, q == 'an'
testWidgets('t0_quick_below_floor_params', …)         // chạm chữ 'Dưới giá sàn' → quickFilter belowFloor gửi đi, cursor null
testWidgets('t0_scroll_loads_next_page', …)           // 25 dòng: cuộn cuối → 1 lời search có cursor
testWidgets('t0_tap_row_opens_detail_and_refreshes', …) // n0 = searchCalls ngay trước khi chạm; chạm tên khách dòng đầu → wgt_e02_u03_fr01_01; lúc chi tiết đang mở: searchCalls == n0 và find.byKey(Key('wgt_e02_u01_fr01_01'), skipOffstage: false) findsOneWidget (route lồng không dựng lại / nhân đôi danh sách); ← → searchCalls == n0 + 1
testWidgets('t0_empty_copy', …)                       // rỗng → 'Chưa có giá riêng nào', 'Tạo giá riêng để bắt đầu.'
testWidgets('t0_deep_link_detail_opens', …)           // initialLocation '/pricing/rule-1' → wgt_e02_u03_fr01_01
testWidgets('t0_filter_sheet_applies', …)             // mở sheet lọc, chọn 'Đã tắt', 'Áp dụng' → statuses [disabled]
testWidgets('t0_sort_sheet_applies', …)               // mở sheet sắp xếp, 'Giá riêng cao → thấp', 'Áp dụng' → sort priceDesc
```

- [ ] **Step 2: Chạy, phải xanh trên code cũ** — `cd apps/erp && flutter test test/features/pricing/presentation/t4f1_behavior_preservation_test.dart`. Ghi tên ca vào Kết quả. Sau Task 5 các ca này phải còn xanh; chỉ được đổi **cách tìm** (Key mới Q20) và số ở `t0_title_and_create` (Q6, ghi comment), không đổi điều kiện kiểm khác.

### Task 1: RPC đếm theo tab + tổng cửa hàng

**Files:**
- Modify: `supabase/migrations/20260805001_pricing_patch_customer_phone_snapshot.sql` (khối "6. Update pricing.search_customer_price_rules", dòng ~543-927)
- Modify: `supabase/tests/pricing_th04.sql` (Ca 6, sau đoạn `customer_name_asc`)
- Modify: `docs/requirements/TH-04-chinh-sach-gia.md` (US-01.1 / US-01.3: số trên chip; mục RPC `search_customer_price_rules` thêm 2 trường trả về)

**Interfaces:**
- Produces: JSON trả về thêm `'quick_counts', jsonb_build_object('all', int, 'applying', int, 'below_floor', int)` và `'overall_count', int`. Tham số không đổi.

- [ ] **Step 1: Viết ca test (đỏ)** trong Ca 6 (4 giá riêng của `v_p2`, đều đang áp dụng, không dưới sàn):

```sql
-- Ca 6b: quick_counts / overall_count (T4-F1 Q5)
v_res := pricing.search_customer_price_rules(p_tenant_id => v_ta, p_business_date => current_date, p_product_id => v_p2, p_quick_filter => 'below_floor');
-- kỳ vọng: total_count 0; quick_counts {all 4, applying 4, below_floor 0} (không theo quick filter)
v_res := pricing.search_customer_price_rules(p_tenant_id => v_ta, p_business_date => current_date, p_product_id => v_p2, p_q => 'cường');
-- kỳ vọng: total_count 1; quick_counts.all 1 (theo từ khoá)
v_res := pricing.search_customer_price_rules(p_tenant_id => v_ta, p_business_date => current_date, p_product_id => v_p2, p_statuses => array['disabled']);
-- kỳ vọng: quick_counts {all 0, applying 0, below_floor 0}
-- overall_count = (select count(*) from pricing.customer_price_rules where tenant_id = v_ta and status <> 'deleted' and deleted_at is null) ở cả 3 lời gọi
```

Mỗi kỳ vọng sai → `raise exception 'FAIL: Ca 6b …'`. Ca có dòng dưới sàn đã có ở Ca 3 (`below_floor_price`): thêm một lời gọi không lọc cho tenant đó, kỳ vọng `quick_counts.below_floor >= 1`.

- [ ] **Step 2: Sửa hàm**: tách `filtered` thành `prefiltered` (mọi điều kiện hiện có **trừ** khối `v_quick_filter`) và `filtered` (`select * from prefiltered where <khối quick>`); thêm `quick_counts_cte as (select count(*)::int as all_cnt, count(*) filter (where derived_status = 'applying')::int as applying_cnt, count(*) filter (where effective_warning_codes ? 'below_floor_price')::int as below_cnt from prefiltered)` và `overall_cte as (select count(*)::int as cnt from base_rules)`; đọc vào 2 biến mới ở `select … into`; thêm 2 khoá vào `jsonb_build_object` cuối. `drop` / `revoke` / `grant` giữ nguyên.
- [ ] **Step 2b: Chạy test Dart đọc SQL** — `cd apps/erp && flutter test test/features/pricing/data/pricing_sql_contract_test.dart test/features/pricing/data/pricing_rpc_parity_test.dart` (đọc trước `pricing_sql_contract_test.dart`, `pricing_parity_expectations.dart`: nếu chúng ghim nội dung migration / phong bì trả về thì sửa kỳ vọng ở đây, ghi "đổi có chủ đích — T4-F1 Q5").
- [ ] **Step 3: Người dùng chạy** `tools/db_check.sh pricing` (reset local + plpgsql_check + `pricing_th04.sql`). Kỳ vọng `pricing_th04: OK`, không lỗi mới. Sửa migration đã áp ⇒ Dev cần `supabase db reset --linked` (hỏi người dùng, ghi ở Kiểm tay).

### Task 2: Dữ liệu + logic danh sách

**Files:**
- Modify: `apps/erp/lib/features/pricing/data/models/customer_price_rule.dart` (`CustomerPriceRuleSearchResultDto`), `data/mappers/customer_price_rule_json.dart:129-154`
- Create: `apps/erp/lib/features/pricing/logic/price_rule_list_view.dart`
- Modify: `logic/price_rule_list_cubit.dart`, `logic/price_rule_list_state.dart`
- Modify: `test/features/pricing/support/fake_pricing_backend.dart`, `support/fake_customer_price_rule_repository.dart` (trả 2 trường mới; ghi tham số lần gọi)
- Test: Modify `test/features/pricing/logic/price_rule_list_cubit_test.dart`, `test/features/pricing/data/customer_price_rule_repository_test.dart` (đọc 2 trường); Create `test/features/pricing/logic/price_rule_list_view_test.dart`

**Interfaces:**
- Produces (dữ liệu):
  - `final class PriceRuleQuickCounts { const PriceRuleQuickCounts({required this.all, required this.applying, required this.belowFloor}); final int all, applying, belowFloor; int of(CustomerPriceRuleQuickFilter f); }` (Equatable).
  - `CustomerPriceRuleSearchResultDto({…, PriceRuleQuickCounts? quickCounts, int? overallCount})` — mapper: trường thiếu → `null` (máy chủ chưa áp migration vẫn chạy được), có mà sai kiểu → `FormatException`.
- Produces (logic, `price_rule_list_view.dart`, hàm thuần):
  - `int? percentVsList(int priceMinor, int? listMinor)` (Q9).
  - `String effectiveShort(EffectivePeriodDto p)` → `'Đến dd/MM/yyyy'` / `'Từ dd/MM/yyyy'`; `String effectiveText(EffectivePeriodDto p)` → `'dd/MM/yyyy – dd/MM/yyyy'` / `'… – Không giới hạn'`.
  - `bool isBelowFloor(CustomerPriceRuleListItemDto r)` = `warningCodes.contains('below_floor_price')`; `bool isRuleOff(r)` = derived ∈ {disabled, expired}.
  - `enum PriceRuleStatusTone { success, info, neutral, warning }`; `({String label, PriceRuleStatusTone tone}) priceRuleStatusLook(CustomerPriceRuleDerivedStatus s)` — nhãn + tone như `data.js:34-41` (applying success, notYetEffective info, disabled / expired neutral, needsReview warning).
  - `List<String> activeFilterLabels(PriceRuleAdvancedFilter f)` — thứ tự status, warning, source, updatedWithin; nhãn `list.js:84-89` (status gồm 'Chưa hiệu lực'; source manual 'Tạo thủ công'; nguồn khác dùng nhãn hiện có của sheet lọc).
  - `bool isNoResult({String? query, CustomerPriceRuleQuickFilter quick, PriceRuleAdvancedFilter advanced})`; `({String title, String description, String action}) noResultCopy({String? query})` ("Xóa từ khóa" khi có từ khoá, còn lại "Xóa lọc").
  - `enum PriceRuleListBodyBranch { pageError, skeleton, noPermission, empty, noResult, list }`; `PriceRuleListBodyBranch priceRuleListBodyBranch(PriceRuleListState s)`.
  - `final class PriceRuleTableLayout { bool showListPrice; bool showEffective; double customerWidth; double productWidth; }`; `PriceRuleTableLayout priceRuleTableLayout(double rowWidth)` (Q10: cố định 128 / 112 / 188 / 128 / 20, khe 16, ngưỡng 360).
- Produces (cubit / state):
  - State: thêm `PriceRuleQuickCounts? quickCounts`, `int? overallCount` vào lớp gốc + `props`; `Loading` giữ giá trị cũ; `NoPermission` để `null`.
  - Cubit: `void clearFilters()` (Q13); `void applyQuickFilter(f)` bỏ qua khi trùng; bỏ cặp applying (Q4); `_requestSeq` (Q21) — chỉ để bỏ kết quả cũ của lời **làm mới / tìm / đổi lọc**; `fetchRules()` nạp thêm (không `isRefresh`) **trả về ngay** khi state đang là `PriceRuleListLoading(isFirstLoad: false)` (chặn nạp thêm chồng nhau khi cuộn — code cũ không chặn) và khi `PriceRuleListLoading(isFirstLoad: true)`. `search('')` giữ.

- [ ] **Step 1: Viết test (đỏ)**

```dart
// price_rule_list_view_test.dart
test('percentVsList rounds like JS Math.round', …)   // (10500,12500) == -16; (8950,10000) == -10; (10050,10000) == 1; (100, null) == null; (100, 0) == null
test('effective texts', …)                           // to null → 'Từ 01/07/2026' / '01/07/2026 – Không giới hạn'; to 31/12/2026 → 'Đến 31/12/2026' / '15/09/2026 – 31/12/2026'
test('status look', …)                               // expired → ('Hết hiệu lực', neutral); notYetEffective → ('Chưa hiệu lực', info)
test('active filter labels order', …)                // status disabled + source manual → ['Đã tắt', 'Tạo thủ công']
test('no-result copy', …)                            // query 'xyz' → action 'Xóa từ khóa'; query null + quick applying → isNoResult true, action 'Xóa lọc'; mọi thứ trống → isNoResult false
test('body branch', …)                               // Loading(isFirstLoad) → skeleton; Error items [] → pageError; Error items [1] → list; Loaded [] + query → noResult; Loaded [] → empty; NoPermission → noPermission
test('table layout', …)                              // 1090 → cả 6 cột, customer ≈ 202.3, product ≈ 215.7; 834 → !showEffective, showListPrice; 734 → !showEffective, !showListPrice

// price_rule_list_cubit_test.dart
test('reads quick counts and overall count', …)       // backend {all 24, applying 15, below_floor 1}, overall 24 → state.quickCounts.applying == 15, overallCount 24
test('quick applying does not touch advanced status', …) // applyQuickFilter(applying) → advancedFilter.status null; tham số statuses null, quickFilter applying  (thay ca cũ "switching quick filter to all clears applying status")
test('advanced status applying keeps chip', …)       // applyAdvancedFilter(status: applying) → quickFilter all
test('below floor chip and warning stay in sync', …)  // applyQuickFilter(belowFloor) → advanced.warning belowFloor; applyAdvancedFilter(warning null) → quick all
test('same quick filter does nothing', …)             // applyQuickFilter(all) khi đang all → searchCalls không đổi
test('clearFilters keeps query', …)                   // search('an'), quick applying, advanced disabled → clearFilters() → quick all, advanced empty, q 'an', đúng 1 lời search
test('stale response is ignored', …)                  // lời 1 (q 'an') chậm 50ms, lời 2 (q 'an phát') nhanh → state cuối items của 'an phát'
test('load more ignored while loading', …)            // trang 2 đang chờ (Completer): gọi fetchRules() thêm 2 lần → tổng 1 lời search có cursor; xong trang 2 → items 40
test('refresh during load more wins', …)              // trang 2 đang chờ, search('an') → kết quả trang 2 về sau bị bỏ (seq), state cuối là của 'an'
test('load more error keeps items', …)                // trang 2 ném → PriceRuleListError, items 20, quickCounts giữ
test('missing counts parse as null', …)               // (repository test) envelope không có quick_counts / overall_count → null; quick_counts sai kiểu → FormatException
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/pricing/logic/ test/features/pricing/data/customer_price_rule_repository_test.dart`
- [ ] **Step 3: Cài đặt** dữ liệu, `price_rule_list_view.dart`, cubit / state; fake backend trả `quick_counts` (đếm trên tập đã lọc trừ quick) + `overall_count`.
- [ ] **Step 4: Sửa test cũ đổi có chủ đích**: `switching quick filter to all clears applying status in advancedFilter` → thay bằng ca Q4 ở trên (ghi comment "T4-F1 Q4").
- [ ] **Step 5: Chạy, xanh** — lệnh Step 2 + `flutter test test/features/pricing/data/` (gồm `pricing_rpc_parity_test`, `pricing_sql_contract_test`) + `dart analyze lib/features/pricing test/features/pricing`

### Task 3: Route lồng + hạ tầng hộp thoại + khung

**Files:**
- Modify: `apps/erp/lib/core/router/app_router.dart` (khối `// ── Pricing (TH-04 EP02) ──`, Q1)
- Create: `apps/erp/lib/features/pricing/presentation/routing/pricing_subroute_page.dart` (Q2)
- Modify: `apps/erp/lib/features/dashboard/presentation/store_shell.dart` (`_unboundedPrefixes`, Q17)
- Modify: `test/features/pricing/pricing_e2e_harness.dart:58-110` (GoRouter riêng của test lồng như Q1)
- Test: Create `test/features/pricing/presentation/routing/pricing_subroute_page_test.dart`, `test/features/pricing/presentation/pricing_routes_test.dart`; Modify `test/features/dashboard/presentation/store_shell_test.dart`

**Interfaces:**
- Produces: `PricingSubroutePage<T>({required LocalKey key, required double maxWidth, required Widget child, bool hideWhenCovered = false})`; `PricingSubrouteScope.maybeOf(context)?.isDialog`.
- Route: `/pricing` (`pricing.list`) con: `new` (`pricing.new`), `pick-customer`, `pick-product`, `pick-unit/:productId`, `:ruleId` (`pricing.detail`) con `edit` (`pricing.edit`), `history` (`pricing.history`).

- [ ] **Step 1: Viết test (đỏ)**

```dart
// pricing_routes_test.dart (appRouter thật như catalog_router_harness, fake repository)
testWidgets('deep link detail builds list below', …)   // go('/pricing/rule-1') → trang chi tiết; lúc đang mở: searchCalls == 1, find.byKey(Key('wgt_e02_u01_fr01_01'), skipOffstage: false) findsOneWidget; pop → danh sách hiện, không màn trắng; searchCalls == 2 (dựng + quay về)
testWidgets('named routes still resolve', …)           // namedLocation('pricing.history', {ruleId: 'r1'}) == '/pricing/r1/history'; 'pricing.edit' == '/pricing/r1/edit'; 'pricing.pick-unit' == '/pricing/pick-unit/p1'
testWidgets('pick routes are not captured by :ruleId', …) // go('/pricing/pick-customer') → PricingPickCustomerPage (không phải chi tiết id 'pick-customer')

// pricing_subroute_page_test.dart (GoRouter thử: '/' + con 'x' dùng PricingSubroutePage(maxWidth: 760))
testWidgets('wide shows dialog with scrim over whole window', …) // 1280×800: hộp rộng 760 giữa; ColoredBox nền mờ phủ 1280×800; PricingSubrouteScope.isDialog true
testWidgets('narrow is full page', …)                  // 390×844: con chiếm hết, isDialog false
testWidgets('scrim tap and Esc close', …)              // chạm nền mờ → về '/'; mở lại, Esc → về '/'
testWidgets('resize keeps child state', …)             // TextField trong con gõ 'abc'; 1280 → 390 → chữ còn 'abc'

// store_shell_test.dart
test('pricing is unbounded', …)                        // shellRouteIsUnbounded('/pricing') và '/pricing/r1' true; '/pricing-x' false
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/pricing/presentation/routing/ test/features/pricing/presentation/pricing_routes_test.dart test/features/dashboard/presentation/store_shell_test.dart`
- [ ] **Step 3: Cài đặt** Q1, Q2, Q17. Harness test lồng giống router thật.
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `flutter test test/features/pricing/presentation/pages/` (e2e cũ dùng harness đã lồng) + `test/features/pricing/presentation/t4f1_behavior_preservation_test.dart`

### Task 4: iPhone — `PriceRuleListNarrow`

**Files:**
- Create: `apps/erp/lib/features/pricing/presentation/widgets/list/price_rule_list_parts.dart` (`PriceRuleStatusDot`, `PriceRuleListEmptyView`, `PriceRuleNoResultView`, `PriceRuleListErrorView`, `PriceRuleLoadMoreError`)
- Create: `presentation/widgets/list/price_rule_list_narrow.dart`
- Modify: `presentation/pages/pricing_list_page.dart` (Q3; hẹp → Narrow)
- Delete: `presentation/widgets/price_rule_card.dart`, `price_rule_list_view.dart`, `price_rule_list_search_and_filter.dart`; gỡ export (Q22)
- Test: Create `test/features/pricing/presentation/widgets/price_rule_list_narrow_test.dart`; Modify `test/features/pricing/presentation/pages/pricing_pages_test.dart` (`wgt_e02_u01_fr01_01`, `h8_list_title`, `h2_filter_sheet_chips` tìm theo Key mới), `pricing_list_detail_choose_e2e_test.dart` (`PriceRuleCard` → `ValueKey('price_rule_row_…')`, `VFloatingActionButton` → `Key('btn_create_price_rule')`), `pricing_form_e2e_test.dart` (nút tạo)

**Interfaces:**
- Consumes: Task 2 (`price_rule_list_view.dart`, state `quickCounts` / `overallCount`, `clearFilters`).
- Produces:
  - `PriceRuleListNarrow({required TextEditingController searchController, required ValueChanged<String> onSearchChanged, required ScrollController scrollController, required ValueChanged<String> onOpen, required VoidCallback onCreate, required VoidCallback onFilter, required VoidCallback onSort, required VoidCallback onBack, required Future<void> Function() onRefresh, required VoidCallback onClearQuery})` — đọc `PriceRuleListCubit` bằng `BlocBuilder`.
  - Parts dùng chung cho Wide: `PriceRuleListEmptyView({VoidCallback? onCreate})`, `PriceRuleNoResultView({required String? query, required VoidCallback onClearQuery, required VoidCallback onClearFilters})`, `PriceRuleListErrorView({required VoidCallback onRetry})`, `PriceRuleLoadMoreError({required VoidCallback onRetry, required bool wide})`.

- [ ] **Step 1: Viết test (đỏ)** ở 390 × 844 với 7 dòng của `data.js` `RULES` (chép thành DTO), `quickCounts` {24, 15, 1}, `overallCount` 24:

```dart
testWidgets('header back, title, overall count', …)   // '‹ Khác' (Key btn_pricing_back_more), 'Giá riêng', '24 giá riêng'; chạm Khác khi không pop được → go('/more')
testWidgets('chips show counts and select', …)        // 'Đang áp dụng' + '15'; chạm → cubit.state.quickFilter applying
testWidgets('row texts', …)                           // r1: 'Công ty TNHH Thú y An Phát', 'Amoxicillin 500mg · Hộp', 'Đang áp dụng', 'Từ 01/07/2026', '105.000đ', '125.000đ', '-16%'; r2: 'Dưới giá sàn', 'Đến 31/12/2026', giá màu danger; r6: 'Chưa có giá niêm yết'; r4 Opacity 0.6
testWidgets('active filter row and clear', …)         // advanced status disabled + source manual → 'Đang lọc: ' + 'Đã tắt · Tạo thủ công'; nút lọc 'Lọc · 2'; chạm 'Xóa lọc' → clearFilters
testWidgets('meta shows n / total and sort label', …) // 'Hiển thị 7 / 24'; tải hết → 'Hiển thị 7'; 'Cập nhật gần nhất'
testWidgets('end note', …)                            // hasReachedMax → 'Đã ở cuối danh sách'
testWidgets('no-result has clear keyword', …)         // q 'xyz' rỗng → 'Không tìm thấy giá riêng', 'Xóa từ khóa'; chạm → ô tìm trống + search('')
testWidgets('empty hides fab, shows add', …)          // rỗng không lọc → 'Thêm giá riêng' (VButton), không Key btn_create_price_rule
testWidgets('initial error replaces tools', …)        // Error items [] → 'Không tải được danh sách', 'Thử lại'; không ô tìm; không FAB
testWidgets('load more error tail', …)                // Error items 7 → 'Không tải thêm được.' + 'Thử lại' → fetchRules gọi 1 lần; cuộn tới cuối không gọi thêm
testWidgets('no permission keeps tools, no counts', …) // NoPermission → 'Không có quyền truy cập'; chip không có số; không FAB
testWidgets('loading shows 7 skeleton rows', …)
testWidgets('text scale 2.0 at 320 has no overflow', …)
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/pricing/presentation/widgets/price_rule_list_narrow_test.dart`
- [ ] **Step 3: Cài đặt** theo "Code prototype → iPhone" + bảng ánh xạ; trang hẹp → `PriceRuleListNarrow`, `_onScroll` bỏ qua khi `PriceRuleListError`.
- [ ] **Step 4: Xoá file cũ, sửa test cũ** (danh sách Files). `grep -rn "PriceRuleCard\|PriceRuleListView\|PriceRuleListSearchAndFilter" apps/erp/lib apps/erp/test` → rỗng.
- [ ] **Step 5: Chạy, xanh** — `cd apps/erp && flutter test test/features/pricing/presentation/ test/features/pricing/presentation_module/`

### Task 5: Web — `PriceRuleListWide`

**Files:**
- Create: `apps/erp/lib/features/pricing/presentation/widgets/list/price_rule_list_wide.dart`
- Modify: `presentation/pages/pricing_list_page.dart` (rộng → Wide; `_openedId`, Q18)
- Test: Create `test/features/pricing/presentation/widgets/price_rule_list_wide_test.dart`; thêm vào `pricing_routes_test.dart` ca khung

**Interfaces:**
- Consumes: Task 2, Task 4 (parts).
- Produces: `PriceRuleListWide({required TextEditingController searchController, required ValueChanged<String> onSearchChanged, required ScrollController scrollController, required ValueChanged<String> onOpen, required VoidCallback onCreate, required VoidCallback onFilter, required VoidCallback onSort, required VoidCallback onClearQuery, required VoidCallback onBack, String? selectedId})` — `onBack` chỉ dùng khi bề ngang < 1024 (Q16).

- [ ] **Step 1: Viết test (đỏ)** (1280 × 800, trong `StoreShell` thật cho ca có thanh bên; còn lại không khung):

```dart
testWidgets('head, tabs with counts, tools', …)       // 'Giá riêng', '24 giá riêng', Key btn_create_price_rule chữ 'Thêm giá riêng'; tab 'Dưới giá sàn' + '1'; 'Bộ lọc'; 'Sắp xếp: Cập nhật gần nhất'
testWidgets('table header and cells', …)              // 'Khách hàng','Sản phẩm','Giá riêng','Giá niêm yết','Hiệu lực','Trạng thái'; r1 'Đơn vị: Hộp', '01/07/2026 – Không giới hạn'; r6 '—'; r2 'Dưới giá sàn'
testWidgets('foot always n / total', …)               // 'Hiển thị 7 / 24 giá riêng' (cả khi tải hết)
testWidgets('filter count badge', …)                  // advanced 2 bộ lọc → nút 'Bộ lọc' có '2'
testWidgets('columns hide at 1024 and 840', …)        // 1024 có thanh bên: không 'Hiệu lực', có 'Giá niêm yết'; 840: không cả hai; không exception tràn
testWidgets('enter on focused row opens', …)          // Tab tới dòng, Enter → onOpen('r1')
testWidgets('selected row tinted', …)                 // selectedId 'r1' → nền surfaceBrand
testWidgets('empty: only center add button', …)       // rỗng không lọc → không Key btn_create_price_rule ở đầu; 'Thêm giá riêng' giữa thẻ
testWidgets('initial error inside card', …)           // 'Không tải được danh sách' trong thẻ; không tab / ô tìm
testWidgets('load more error row', …)                 // 'Không tải thêm được.' + 'Thử lại'
testWidgets('text scale 1.3 no overflow', …)
testWidgets('back to Khác only below 1024', …)       // 900×800 (không thanh bên): Key btn_pricing_back_more có, chạm khi không pop được → go('/more'); 1280: không có

// pricing_routes_test.dart
testWidgets('web keeps sidebar and full width', …)    // 1280: ErpSideNavigation có; thẻ bảng rộng > 1120 − 64 (không bó 1120)
testWidgets('resize keeps query and filter', …)        // 1280 gõ 'an' + tab 'Đang áp dụng' → 390 → ô tìm 'an', chip 'Đang áp dụng' chọn; 0 lời search mới
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/pricing/presentation/widgets/price_rule_list_wide_test.dart test/features/pricing/presentation/pricing_routes_test.dart`
- [ ] **Step 3: Cài đặt** theo "Code prototype → Web", Q10, Q14, Q15, Q18.
- [ ] **Step 4: Chạy, xanh** — `cd apps/erp && flutter test test/features/pricing/ test/features/dashboard/presentation/store_shell_test.dart`

### Task 6: Golden + đối chiếu ảnh + tài liệu

**Files:**
- Create: `apps/erp/test/features/pricing/presentation/t4f1_list_golden_test.dart`
- Modify: `docs/refactor/PLAN.md` (dòng "Theme 4 (TH-04)" cột "Plan chuyển Flutter": T4-F1 ✅ khi xong), `specs/themes/theme-04/03.design/prototype/html/README.md` (hiện trạng đợt 1 điểm 1–17: ghi "đã sửa T4-F1" ở 1, 5, 6, 8, 9 (một phần), 10, 11, 12, 13, 14 (iPhone vẫn hiện ô tìm như prototype), 15, 16, 17)

**Interfaces:**
- Consumes: `RULES`, `STATUS` của `app/data.js` chép thành DTO trong test; khuôn golden `test/features/catalog/presentation/t2f1_list_golden_test.dart` (`RepaintBoundary` ở `MaterialApp.builder`, `loadInterFont`, font mono + icon; ghi `${repoRoot()}/docs/refactor/plans/T4/img/T4-F1/flutter-<ca>-<rộng>.png`).

- [ ] **Step 1: Golden** mọi ca ở mục Ảnh × 390 / 1280, cộng `list__loaded` 1024 + 840 và `dialog-frame-1280` (route thử `/pricing/r1` dùng `PricingSubroutePage(maxWidth: 760, child: <ô trống 760 × 600 nền surface>)`, dòng r1 tô xanh). Ca 1280 dựng trong `StoreShell` thật (thanh bên 84).
- [ ] **Step 2: Chạy** — `cd apps/erp && flutter test test/features/pricing/presentation/t4f1_list_golden_test.dart --update-goldens`
- [ ] **Step 3: So từng cặp ảnh** ở mục Ảnh; sửa lệch > 2 px; lệch chấp nhận ghi ở Kết quả (icon `searchOff` ↔ `search`, `primary100`, số trên chip theo dữ liệu thật — Q6 / Q7, thanh trạng thái iOS).
- [ ] **Step 4: Kiểm toàn phạm vi** — `cd apps/erp && flutter test test/features/pricing test/features/dashboard/presentation/store_shell_test.dart && dart analyze lib test && dart run tool/check_feature_imports.dart`. Kỳ vọng: PASS (trừ lỗi có sẵn ở `TEST-BASELINE.md`); không info / warning mới ở `features/pricing`; không vi phạm import mới.
- [ ] **Step 5: Tài liệu** (Files ở trên) và liệt kê toàn bộ file đã sửa ở mục Kết quả.

## Kiểm tay (người dùng)

- [ ] DB: `tools/db_check.sh pricing` xanh; reset Dev (`supabase db reset --linked`) khi người dùng đồng ý. Chưa áp migration thì app vẫn chạy (Task 2: trường thiếu → `null`) nhưng chip / tab không có số và dòng đầu "0 giá riêng".
- [ ] iPhone: "‹ Khác", tìm, 3 chip (số), nút Lọc (sheet cũ) → dòng "Đang lọc" + "Xóa lọc", sắp xếp (sheet cũ), cuộn nạp thêm, kéo làm mới, mất mạng khi cuộn → "Thử lại", tìm "xyz" → "Xóa từ khóa", tạo giá riêng, mở chi tiết rồi ←.
- [ ] Web 900 (thu nhỏ cửa sổ): có "‹ Khác" ở đầu trang, bấm về Khác.
- [ ] Web 1280: thanh bên mục Quản lý sáng, tab, Bộ lọc / Sắp xếp, Tab + Enter trên bảng, mở chi tiết (vẫn toàn trang tới F5) rồi ← trình duyệt; 1024 / 840: cột ẩn, không tràn.
- [ ] CHECKLIST PR-01 cột "Mới".

## Kết quả

- **Task 0 (9 ca giữ hành vi trên code cũ, đều còn xanh sau Task 5):** `t0_title_and_create`, `t0_search_debounced_once`, `t0_quick_below_floor_params`, `t0_scroll_loads_next_page`, `t0_tap_row_opens_detail_and_refreshes`, `t0_empty_copy`, `t0_deep_link_detail_opens`, `t0_filter_sheet_applies`, `t0_sort_sheet_applies` (`apps/erp/test/features/pricing/presentation/t4f1_behavior_preservation_test.dart`).
- **File đã tạo:**
  - `apps/erp/lib/features/pricing/logic/price_rule_list_view.dart`
  - `apps/erp/lib/features/pricing/presentation/routing/pricing_subroute_page.dart`
  - `apps/erp/lib/features/pricing/presentation/widgets/list/price_rule_list_parts.dart`
  - `apps/erp/lib/features/pricing/presentation/widgets/list/price_rule_list_narrow.dart`
  - `apps/erp/lib/features/pricing/presentation/widgets/list/price_rule_list_wide.dart`
  - `apps/erp/test/features/pricing/support/t4f1_sample_rules.dart`
  - `apps/erp/test/features/pricing/logic/price_rule_list_view_test.dart`
  - `apps/erp/test/features/pricing/presentation/t4f1_behavior_preservation_test.dart`
  - `apps/erp/test/features/pricing/presentation/routing/pricing_subroute_page_test.dart`
  - `apps/erp/test/features/pricing/presentation/pricing_routes_test.dart`
  - `apps/erp/test/features/pricing/presentation/widgets/price_rule_list_narrow_test.dart`
  - `apps/erp/test/features/pricing/presentation/widgets/price_rule_list_wide_test.dart`
  - `apps/erp/test/features/pricing/presentation/t4f1_list_golden_test.dart`
  - 33 ảnh golden ở `docs/refactor/plans/T4/img/T4-F1/flutter-*.png`
- **File đã sửa:**
  - `supabase/migrations/20260805001_pricing_patch_customer_phone_snapshot.sql` (thêm `quick_counts`, `overall_count`)
  - `supabase/tests/pricing_th04.sql` (thêm Ca 3b, Ca 6b)
  - `docs/requirements/TH-04-chinh-sach-gia.md` (US-01.1, US-01.3, mục 6.2)
  - `apps/erp/lib/features/pricing/data/models/customer_price_rule.dart` (`PriceRuleQuickCounts`, `CustomerPriceRuleSearchResultDto`)
  - `apps/erp/lib/features/pricing/data/mappers/customer_price_rule_json.dart`
  - `apps/erp/lib/features/pricing/logic/price_rule_list_state.dart`, `price_rule_list_cubit.dart`
  - `apps/erp/lib/core/router/app_router.dart` (route `/pricing/*` lồng dưới `/pricing`, Q1)
  - `apps/erp/lib/features/dashboard/presentation/store_shell.dart` (`_unboundedPrefixes` thêm `'/pricing'`, Q17)
  - `apps/erp/lib/features/pricing/presentation/pages/pricing_list_page.dart`, `pricing_form_page.dart` (`returnCreatedToCaller` giữ nguyên cả luồng deep link `/pricing/new` lẫn luồng push từ danh sách sau khi lồng route)
  - `apps/erp/lib/features/pricing/presentation.dart` (gỡ 3 export cũ, Q22)
  - `apps/erp/test/features/pricing/support/fake_pricing_backend.dart`, `fake_customer_price_rule_repository.dart`, `pricing_e2e_harness.dart`
  - `apps/erp/test/features/pricing/logic/price_rule_list_cubit_test.dart`, `data/customer_price_rule_repository_test.dart`
  - `apps/erp/test/features/pricing/presentation/pages/pricing_pages_test.dart`, `pricing_list_detail_choose_e2e_test.dart`, `pricing_form_e2e_test.dart`
  - `apps/erp/test/features/dashboard/presentation/store_shell_test.dart`
  - `docs/refactor/PLAN.md`, `specs/themes/theme-04/03.design/prototype/html/README.md`
- **File đã xoá (Q22):**
  - `apps/erp/lib/features/pricing/presentation/widgets/price_rule_card.dart`
  - `apps/erp/lib/features/pricing/presentation/widgets/price_rule_list_view.dart`
  - `apps/erp/lib/features/pricing/presentation/widgets/price_rule_list_search_and_filter.dart`
- **Khác plan / ghi chú kỹ thuật:**
  - `PricingFormPage` thêm tham số optional `bool returnCreatedToCaller = false` (mặc định `false` cho deep link `/pricing/new` → `context.go('/pricing/${rule.id}')`; `PricingListPage._openAddFlow` truyền `extra: true` để `pop(rule)` rồi mở chi tiết và refresh khi quay về). Giải quyết xung đột khi `/pricing/new` được lồng dưới `/pricing` khiến `context.canPop()` luôn `true`.
  - Khi F3/F5/F6 gắn `PricingSubroutePage` vào route trong `StoreShell`, nhớ đặt `parentNavigatorKey: rootNavigatorKey` để nền mờ phủ cả thanh bên (đã xác nhận ở `flutter-dialog-frame-1280.png`).
- **Lệch ảnh chấp nhận:** icon `VIcons.search` thay `searchOff` (Q19); số chip đang chọn `VColors.primary100` thay `primary-150`; `list__search` / `list__filtered` dùng `overallCount` = 24 và `quickCounts` thật của bộ lọc (Q6, Q7); không có thanh trạng thái iOS.
- **Lệnh kiểm + kết quả:**
  - `cd apps/erp && dart analyze lib test` → **No issues found!**
  - `cd apps/erp && dart run tool/check_feature_imports.dart` → không có vi phạm import mới ở `features/pricing`.
  - `cd apps/erp && flutter test test/features/pricing/presentation/t4f1_list_golden_test.dart` → 33/33 PASS.
  - `cd apps/erp && flutter test test/features/pricing test/features/dashboard/presentation/store_shell_test.dart` → 364 PASS / 6 FAIL (đều là 6 lỗi có sẵn trong `docs/refactor/TEST-BASELINE.md` dòng 100–105: `pricing_form_e2e_test` `e2e_e02_u04_fr01_05` và 5 ca ở `pricing_pages_test`).
  - Lệnh DB (`tools/db_check.sh pricing`, `supabase db reset --linked`): chưa chạy — chờ người dùng tự chạy ở mục Kiểm tay.

## Review

<!-- Claude ghi sau khi người dùng code xong -->

**Review code 2026-12-10** trên working tree (chưa commit; bỏ qua phần catalog / Theme 2 lẫn trong working tree).

Đã chạy: `flutter test test/features/pricing test/features/dashboard/presentation/store_shell_test.dart` → 364 đạt / 6 lỗi, cả 6 có tên trong `TEST-BASELINE.md` (`pricing_form_e2e_test` `fr01_05` + 5 ca `pricing_pages_test`), khớp Kết quả. `dart analyze` pricing + router + dashboard sạch. `check_feature_imports`: 3 vi phạm R1 ở `pricing/data` đều có từ `HEAD`, không có vi phạm mới.

Đạt: Q1 (route lồng, tĩnh trước `:ruleId`), Q2 (chép đúng `ProductSubroutePage`, kể cả bản sửa Esc của T2-F4, chỉ khác comment), Q3, Q4 (cặp applying bỏ, belowFloor giữ đồng bộ), Q5 (migration: `prefiltered` / `filtered` / `quick_counts_cte` / `overall_cte` đúng; `overall_cte` đếm `base_rules` đã lọc tenant + chưa xoá; SQL test Ca 3b, 6b đủ), Q6, Q8, Q9 (`+0.5).floor()`), Q10, Q11, Q12 (`_onScroll` bỏ qua `Error`, "Thử lại" nạp tiếp từ `Error` giữ items + cursor), Q13, Q15–Q18, Q20, Q21 (`_requestSeq` bỏ kết quả cũ cả nhánh lỗi), Q22. Mapper: trường thiếu → `null`, sai kiểu → `FormatException`. `returnCreatedToCaller` (Khác plan) hợp lý: chỉ danh sách gọi `/pricing/new` (grep).

| # | Mức | Vấn đề | Sửa |
|---|---|---|---|
| R1 | Phải sửa | **Web 1280: nút "Sắp xếp" không sát mép phải** — cách mép trong thẻ ~62 px thay vì 20 (`flutter-list__loaded-1280.png` so `proto-…-1280.png`), ô tìm 440 thay vì ~364. Lệch > 2 px (Task 6 Step 3). Nguyên nhân `_WideToolsRow` (`price_rule_list_wide.dart:385`): ô tìm `Flexible(flex: 2)` + `maxWidth 440` và `Spacer()` flex 1 — phần ô tìm không dùng hết (bị kẹp 440) bị bỏ trống chứ không dồn cho `Spacer`. Prototype là `.t4w-search { flex: 1; max-width: 440 }` + `.t4w-grow { flex: 1 }` (`t4.css:473-475`, `list-web.js:39-44`). Ở 840 / 1024 chưa kẹp nên trông đúng | `Expanded(child: Row([Flexible(child: ConstrainedBox(maxWidth: 440, child: ô tìm)), SizedBox(8), _WideFilterButton, const Spacer()]))`, `SizedBox(8)`, `_WideSortButton` (bỏ `Flexible(flex: 0)`). Ô tìm và khoảng trống chia 1 : 1 như CSS; khi bị kẹp 440 phần dư nằm trong `Row` con nên nút sắp xếp vẫn sát phải. Thêm ca `sort_button_flush_right` (1280 và 1600: mép phải nút = mép phải thẻ − 1 − 20) vào `price_rule_list_wide_test.dart`; chạy lại golden |
| R2 | Phải sửa | **Số trên chip / tab nhấp nháy mỗi lần tìm / đổi chip / sắp xếp / quay về từ chi tiết**: `_NarrowQuickChips` (`price_rule_list_narrow.dart:~305`) và `_WideTabs` (`price_rule_list_wide.dart:225`) ẩn số khi `PriceRuleListLoading.isFirstLoad`, mà mọi lời làm mới đều `isFirstLoad: true` ⇒ số biến mất rồi hiện lại sau mỗi lần gõ (debounce 350 ms). Cubit đã cố ý giữ `quickCounts` trong `Loading` (Task 2) và dòng đầu "N giá riêng" vẫn đứng yên ⇒ hai chỗ không nhất quán. Q7 "chưa tải xong" = chưa có số lần nào | Bỏ điều kiện `Loading` ở cả hai: `counts = state is PriceRuleListNoPermission ? null : state.quickCounts` (lần đầu `quickCounts` vốn `null` nên vẫn không hiện số). Ca `counts_kept_while_refreshing` ở Narrow + Wide: đang `Loaded` {24, 15, 1}, `search('an')` với backend chờ `Completer` → vẫn thấy '15' |
| N1 | Nên sửa | Q1 ghi "sửa thụt lề khối này cho đúng tầng" — khối `// ── Pricing` (`app_router.dart:1093-1162`) vẫn thụt 8 trong khi các route cùng cấp thụt 4 | `dart format` không sửa được (ngoặc đúng); dời tay khối lùi 4 cột |
| N2 | Ghi nhận | `onRefresh: () async => _cubit.refresh()` (`pricing_list_page.dart:151`) xong ngay ⇒ vòng kéo làm mới tắt trước khi có dữ liệu (code cũ cũng vậy) | Nếu muốn: `refresh()` trả `Future<void>` (`fetchRules` đã là `Future`) và `onRefresh: _cubit.refresh` |

Tài liệu: TH-04 (3.4, FR-01, US-01.3 FR-01, bảng RPC), PLAN.md, README prototype đã cập nhật đúng plan.

**Đã sửa 2026-12-10 (người dùng bảo sửa luôn):**

- R1: `_WideToolsRow` thành `Expanded(Row[Flexible(ô tìm ≤ 440), 8, Bộ lọc, Spacer])`, 8, nút sắp xếp. Golden `flutter-list__loaded-1280.png` chụp lại: nút sát mép phải, ô tìm ~361 (prototype ~364). Test `sort button flush right at 1280` / `at 1600` (`price_rule_list_wide_test.dart`).
- R2: `_NarrowQuickChips`, `_WideTabs` chỉ ẩn số khi `PriceRuleListNoPermission`. Test `counts kept while refreshing` ở Narrow + Wide.
- N1: khối route `/pricing` lùi 4 cột cho cùng tầng các route khác.
- N2: `PriceRuleListCubit.refresh()` trả `Future<void>`; `onRefresh: _cubit.refresh`.

Chạy lại: test Narrow + Wide 33 đạt; golden 33/33 (`--update-goldens`); `flutter test test/features/pricing test/features/dashboard/presentation/store_shell_test.dart` → 368 đạt / 6 lỗi (đúng 6 ca baseline như trên); `dart analyze lib test` sạch; `check_feature_imports` không thêm vi phạm.

**Plan đóng 2026-12-10.** Còn chờ người dùng: `tools/db_check.sh pricing`; `supabase db reset --linked` cho Dev (người dùng quyết); mục Kiểm tay.
