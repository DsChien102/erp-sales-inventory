# T2-F1 Nền Theme 2 + Khu Sản phẩm + Danh sách (SP-01) — Implementation Plan

> Phase: 10-8 (Theme 2 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-07, kể cả các mục "mặc định Claude chọn"; bổ sung review 2026-12-08 đã duyệt — Q3, Q4, Q12 sửa, Q5 chấp nhận chi phí, Q23 mới, Task 2 vá tạm, test thêm) | Làm ✅ 2026-12-08 (còn chạy DB + kiểm tay) | Review ⬜
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 2 (TH-02)"; TH-02 US-01.x, KI-12 (🔧), KI-13 (bỏ); "Rà luồng 2026-12-06".

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** Khu Sản phẩm thôi chia 2 cột; SP-01 có bố cục iPhone (hàng phẳng, nút Tồn kho, chip số riêng) và web (trang bảng đủ ngang; đã chọn sản phẩm → bảng thu hẹp + ngăn 560) đúng prototype Theme 2 đã chốt; lọc "Còn hàng / Hết hàng" chạy ở máy chủ có số đếm (KI-12); bỏ SP-02 và chip "Đã xóa".

**Architecture:** `ProductAreaShell` chỉ cấp `ProductListCubit`; web (`isWideLayout`) shell tự dựng `ProductAreaWide(list: ProductCatalogTabPage(compact: có sản phẩm đang mở), child: <Navigator lồng>, paneOpen)` — `child` luôn được gắn (ở ngăn hoặc `Offstage`), route `/products/items` trên web trả `SizedBox.shrink()`; hẹp trả `child`. Bộ lọc (chip / tab / tồn) chuyển vào cubit, suy ra từ `ProductSearchCriteria` (một nguồn sự thật, giữ khi đổi bề ngang). `ProductCatalogTabPage` giữ điều hướng + `ScrollController`, bên trong `ProductListNarrow` (← `list.js`) / `ProductListWide` (← `list-web.js`). Ngăn chi tiết ở plan này vẫn là `ProductControlCenterPage` hiện có (T2-F2 vẽ lại).

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system` 1.10.0; Postgres (Supabase) migration.

**Spec:** thiết kế "Theme 2 về Flutter" duyệt trong chat 2026-12-07 (chép ở mục dưới). Nguồn hình: `specs/themes/theme-02/03.design/prototype/html/app/list.js`, `app/list-web.js`, `app/main.js` (`productArea`), `styles/t2.css`.

## Thiết kế đã duyệt (phần chung cho T2-F1…F6)

- Nguồn: web = `list-web.js`, `pcc-web.js`, `settings-web.js`, nhánh web của `create.js`; iPhone = nhánh "iPhone (chốt 2026-12-03)" của `list.js`, `create.js`, `pcc.js`, `sub.js`, `settings.js`. SP-05…08 iPhone giữ bố cục Flutter, chỉ sửa lỗi.
- Ngưỡng: `isWideLayout` (≥ 840 **và** cao ≥ 480) → web; bỏ hẳn `VListDetailLayout`. ≥ 1024 khung có thanh bên 84; 840–1023 không thanh bên (thanh dưới như Theme 3).
- Khu Sản phẩm web: `/products/items` = trang bảng đủ ngang; `/products/items/:id` = bảng thu hẹp + ngăn 560. **Vùng khu < 920 → ngăn đè lên bên phải bảng, bóng + nền mờ** (người dùng chốt 2026-12-07). iPhone: danh sách, chạm → push PCC toàn màn.
- Màn con web (SP-05…09, 11…13, 21, 22) là hộp thoại đè lên khu, **giữ route** `/products/items/:id/<x>` — nút Back trình duyệt chỉ đóng hộp (người dùng chốt 2026-12-07). Làm từ T2-F2.
- Cài đặt sản phẩm: `/more/product-settings/*` vào trong `StoreShell` ngoài nhánh tab (như `/more/users`); web trang 2 cột + hộp thoại (T2-F6).
- Thành phần web dùng chung đặt trong `catalog/presentation/` (không import `partner/presentation/shared` — SCOPE 3.1; không sửa `c45_design_system`).
- Chia plan (người dùng chốt 2026-12-07, làm theo thứ tự): **F1** nền + khu + SP-01 (bỏ SP-02) · **F2** SP-04 PCC + vòng đời + SP-21/22 + bỏ khôi phục · **F3** SP-05…08 · **F4** SP-09, 11…13 · **F5** SP-03 · **F6** SP-14…20.
- Rà luồng 2026-12-06 thuộc F1: đang tải = khung xương; lỗi tải có "Thử lại"; bảng web có nhãn "Ngừng KD"; bỏ chip "Đã xóa".

## Global Constraints

- Chữ, câu lỗi, RPC, `Key` đang có giữ nguyên trừ điều ghi ở Quyết định. Giữ: `wgt_e01_u01_fr01_01` (trang danh sách), `btn_create_product` (nút + iPhone **và** nút "Tạo sản phẩm" web), `input_product_search`, `wgt_e01_u02_fr01_01` / `wgt_e02_u03_fr01_01` (PCC).
- Không đổi màu / font Mosaic. Màu `context.vColors` / `VColors.*`, khoảng cách `VSpacing`, bo `VRadius`, chữ `VTypography`; giá trị không có token ghi số kèm comment `// t2.css:<dòng>`.
- Không sửa `c45_design_system`. Widget mới trong `features/catalog/presentation/`; không import `presentation/` của feature khác.
- Migration: **sửa migration gốc** chứa định nghĩa mới nhất (quy tắc PLAN.md); lệnh DB người dùng tự chạy (`tools/db_check.sh`) — agent không chạy.
- Chỉ chạy test liệt kê ở từng task; **không** `flutter test` toàn app. `cd apps/erp && dart run tool/check_feature_imports.dart` không thêm vi phạm.

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | Bỏ `VListDetailLayout` ở 7 chỗ: `product_area_shell.dart:55`, `product_catalog_tab_page.dart:195/238/262`, `product_control_center_page.dart:108`, `product_control_center_body.dart:151`, `app_router.dart:542` (khối "Chọn một sản phẩm để xem chi tiết."). Chỗ cần phân nhánh dùng `isWideLayout(context)` (`core/config/wide_layout.dart`) | Thiết kế đã duyệt |
| Q2 | `ProductAreaShell({required child, String? selectedId, productRepository, cubit})`: giữ tạo cubit + `fetchProducts(criteria: productListCriteria(ProductListFilter.all))` một lần. `isWideLayout` → `ProductAreaWide(list: ProductCatalogTabPage(cubit, selectedId, compact: selectedId != null), child: child, paneOpen: selectedId != null, onClosePane: () => context.go('/products/items'))`; hẹp → `child`. Router `/products/items`: `isWideLayout(context)` → `const SizedBox.shrink()` (web, danh sách do shell dựng); hẹp → `ProductCatalogTabPage(cubit: context.read())`. **`child` của ShellRoute là Navigator lồng** (chứa `[/products/items, /:productId]` khi mở ngăn) — nếu route web vẫn trả danh sách thì có **hai** `ProductCatalogTabPage` (hai `BlocListener` → toast Q12 hai lần, trùng `Key`) | Cùng vị trí cây ở web → giữ State trang (ô tìm, cuộn) khi mở / đóng ngăn; Navigator lồng không bị gỡ / gắn lại (cách `VListDetailLayout` cũ đặt ô giữ chỗ ở cột phải) |
| Q3 | `ProductAreaWide` là **`StatefulWidget`**, `LayoutBuilder`. **Một hình cây duy nhất cho cả 3 trường hợp** (review 2026-12-08: bản trước đổi `Stack` ↔ `Row` làm `list` đổi cha ⇒ State `ProductCatalogTabPage` bị dựng lại, mất chữ ô tìm + vị trí cuộn khi mở / đóng ngăn hoặc qua mốc 920): `Stack(children: [Positioned(left 0, top 0, bottom 0, right: (paneOpen && w ≥ 920) ? 561 : 0, child: KeyedSubtree(key: _listKey, child: list)), scrim (luôn có mặt: `IgnorePointer` + ẩn khi không đè), Positioned(right 0, top 0, bottom 0, width 560, child: Offstage(offstage: !paneOpen, child: KeyedSubtree(key: _paneKey, child: <khung ngăn: ≥ 920 viền trái 1 `borderDefault`; < 920 `DecoratedBox` bóng `VShadows.e3`> (child))))])`. `_listKey`, `_paneKey` là `GlobalKey` tạo **trong `State`** (không tạo trong `build` hay trong `ProductAreaShell` stateless — đổi mỗi lần build sẽ dựng lại Navigator). ≥ 920: bảng thu hẹp bên trái + ngăn 560 cạnh; < 920: bảng đủ ngang, nền mờ, ngăn đè; scrim `VColors.neutral900.withValues(alpha: 0.48)` (`overlay-black-48`), **chạm scrim gọi `onClosePane`** (mặc định Claude chọn — prototype là ảnh tĩnh). Ngăn nền `colors.background` | Người dùng chốt 2026-12-07; prototype `t2.css:1551-1563`, ảnh `proto-pcc__ready-900.png` |
| Q4 | **Bộ lọc vào cubit.** `ProductListFilter` chuyển sang `logic/product_list_filter.dart`, **bỏ `deleted`**. Cubit giữ `ProductSearchCriteria _criteria` và **mọi lời gọi `fetchProducts` không truyền `criteria` dùng `_criteria` ở mọi trạng thái** (**sửa kèm — lỗi tìm thấy:** code cũ `product_list_cubit.dart:35-38` rơi về `ProductSearchCriteria()` = chỉ `{active}` khi state không phải `Loaded`, nên kéo làm mới / về từ PCC / `onMutated` lúc đang `Loading` hoặc `Error` làm mất sản phẩm ngừng KD), `ProductListFilter get filter => productListFilterOf(_criteria)`, `selectFilter(f)` = `fetchProducts(criteria: productListCriteria(f, keyword: _criteria.keyword), isRefresh: true)`, bỏ qua nếu `f == filter`. `_criteria` khởi đầu = `productListCriteria(ProductListFilter.all)` (`{active, inactive}`, không phải `ProductSearchCriteria()` = `{active}`); `fetchProducts(criteria: c)` gán `_criteria = c` trước khi `await`. **`searchByKeyword` cũng sửa** (review 2026-12-08 — cùng lỗi: `product_list_cubit.dart:109-112` rơi về `ProductSearchCriteria()` khi không `Loaded`, và dựng tiêu chí bằng cách liệt kê từng trường nên sẽ **rớt `stockFilter`**): thêm `ProductSearchCriteria.copyWith({…, keyword, sortOrder, stockFilter})` (dùng sentinel / `ValueGetter` cho trường nullable), `searchByKeyword` = `fetchProducts(criteria: _criteria.copyWith(keyword: …, sortOrder: …), isRefresh: true)`. Trang bỏ `_selectedFilter`, `_criteriaForFilter` | Danh sách web (shell) và danh sách hẹp (route) là hai State khác nhau; lọc ở State trang sẽ lệch với tiêu chí cubit khi đổi bề ngang |
| Q5 | **Sửa kèm KI-12 (TH-02 🔧 US-01.3 FR-03):** `catalog.search_products` thêm `p_stock_filter text default null` (`'in_stock'` = `coalesce(available,0) > 0`, `'out_of_stock'` = `<= 0`) và 2 cột `in_stock_count`, `out_of_stock_count` (đếm trên tập đã lọc mọi thứ **trừ** tồn). `total_count` và trang tính sau lọc tồn. "Hết hàng" gồm cả sản phẩm ngừng KD (`_product_stock_rows` chỉ trả `active` ⇒ available null → 0) — **giữ ngữ nghĩa cũ** (README điểm 3). Bỏ lọc tồn cục bộ (`product_catalog_list_body.dart:72-80`) và đếm cục bộ (`product_list_cubit.dart:87-94`). **Chi phí (chấp nhận, ghi lại):** trước đây `_product_stock_rows` chỉ chạy cho 20 dòng của trang; nay chạy cho **toàn bộ tập khớp** ở mọi lần gọi (kể cả nạp thêm và `ai-assistant/tools/search.ts`), mỗi lô gọi `_near_expiry_days`. Quy mô đồ án (vài trăm sản phẩm) chấp nhận được; nếu chậm, bước sau là tách hàm chỉ tính `available` không xét hạn gần | TH-02 KI-12 "Sửa … P5" chưa làm; prototype web hiện số trên "Còn hàng / Hết hàng" |
| Q6 | Số đếm chỉ ghi khi danh sách **không lọc** (không từ khoá, không readiness, `businessStatuses == {active, inactive}`, `stockFilter == null`, không trường bổ sung); `inStockCount` / `outOfStockCount` lấy từ máy chủ như 3 số kia | Giữ cách cũ, thêm điều kiện tồn |
| Q7 | **Bỏ SP-02** (prototype bỏ nút lọc thông tin bổ sung cả 2 khổ): xoá `custom_field_filter_sheet.dart`, nút `btn_filter_custom_fields`, `_loadFilterOptions`, `_customFieldFilters` ở trang. **Giữ** `ProductRepository.listCustomFieldFilterOptions` + `ProductSearchCriteria.customFieldFilters` (parity test `product_rpc_parity_test.dart:289`; RPC giữ chữ ký) | `list.js:1`, `list-web.js:2` |
| Q8 | **Bỏ chip "Đã xóa"** (đang hiện vì `ProductCatalogFilterChips` lặp `ProductListFilter.values`): bỏ `deleted`, `deletedCount`, nhánh `includeSoftDeleted` ở trang, câu "Không có sản phẩm đã xóa." | Rà luồng 2026-12-06, TH-02 KI-13 "Bỏ" |
| Q9 | iPhone nút "Tồn kho" (`tune` 18) mở `showProductStockFilterSheet` (`showVAdaptiveSheet`, tiêu đề "Lọc theo tồn kho"): 3 dòng 52 "Tất cả" / "Còn hàng n" / "Hết hàng n", ✓ ở dòng đang chọn, chạm là áp + đóng. Đang lọc tồn → nút nền `surfaceBrand` viền `borderBrand` chữ `textBrand`, nhãn = tên bộ lọc; không chip trạng thái nào bật | Ca prototype mới `list__stock-sheet` (thêm 2026-12-07, **mặc định Claude chọn** — prototype chưa vẽ sheet; người dùng đổi khi duyệt) |
| Q10 | "Hiển thị **n** / total sản phẩm": `n = items.length`; `total = state.totalCount` (tổng **của bộ lọc đang chọn**, máy chủ trả); đã tải hết → bỏ "/ total". Prototype mẫu dùng tổng toàn bộ (`counts.all`) — **sửa so với prototype**: lọc "Thiếu dữ liệu" mà ghi "/ 48" là sai | Lọc ở máy chủ (Q5) nên `totalCount` đúng |
| Q11 | Lỗi tải: `ProductListError(message, {canRetry = true})`; `canRetry = false` khi `AppException.isNoPermission`. Thân: "Lỗi: <message>" chữ `danger` canh giữa + `VButton.secondary` "Thử lại" (cách 16) → `cubit.retry()` (= `fetchProducts(criteria: _criteria, isRefresh: true)`). Không quyền: không nút | TH-02 L-07, `list.js:124-125` |
| Q12 | **Sửa kèm — nạp thêm lỗi:** trang 2+ lỗi → emit lại `ProductListLoaded` cũ với `loadMoreError = userMessage`; trang hiện `VToast` danger "Không tải thêm được" + câu, rồi `clearLoadMoreError()`. **`loadMoreError` phải nằm trong `ProductListLoaded.props`** (Equatable — thiếu thì `clearLoadMoreError()` phát state "bằng" state cũ, Cubit bỏ qua, lỗi không bao giờ được xoá). Lần đầu / làm mới lỗi vẫn `ProductListError` | Đang thay cả danh sách bằng dòng lỗi (`product_list_cubit.dart:104`); như 10-8l Q20 |
| Q13 | Web bảng: cột (Sản phẩm `flex 2.4, min 240` · Thông tin bổ sung `flex 2, min 170` · Giá bán `flex 1, min 110`, phải · ĐVT 64 · Tồn kho `flex .7, min 72`, phải · › 20), khe 16, đệm dòng 10 / 20. Thẻ bảng < 800 → ẩn "Thông tin bổ sung" (prototype `t2.css:1554-1558`, ảnh `proto-list__loaded-840.png`). `compact` (đang mở ngăn) → 3 cột Sản phẩm `1fr` · Giá bán 112 · Tồn kho 72, đệm dòng 16 (`t2.css:729-736`) | `list-web.js:41`, `t2.css:628` |
| Q14 | Điều hướng: web chạm dòng → `context.go('/products/items/$id', extra: ProductControlCenterRouteArgs(product: model))`, cùng id đang mở → bỏ qua; hẹp → `push` rồi `fetchProducts(isRefresh: true)` khi về (giữ). Tạo xong: web `go` PCC mới, hẹp như cũ (giữ `_onCreateProduct`) | Hành vi 5-W giữ |
| Q15 | Nút tạo: iPhone nút nổi 56 bo `VRadius.r16` (tự dựng, `VFloatingActionButton` chỉ tròn) (prototype `radius-5` = 16) nền `primary`, icon `add` 26 trắng, **luôn hiện** (như prototype); web nút `VButton` "Tạo sản phẩm" cao 40 ở đầu trang, ẩn khi `globalTotalCount == 0` (khối rỗng có nút riêng). Cùng `Key('btn_create_product')` | `list.js:144`, `list-web.js:99` |
| Q16 | PCC tạm (đến T2-F2): `isWideLayout` → `leading` = nút × (`VIcons.close`, tooltip "Đóng") → `context.go('/products/items')`; hẹp giữ ←. `ProductDeleteConfirmDialog.show(isSplit: isWideLayout(context))` | Bỏ `isSplitOf` (Q1) mà ngăn web vẫn đóng được |
| Q17 | `StoreShell._unboundedPrefixes` thêm `'/products/items'` (bảng đủ ngang ở ≥ 1024, không bó 1120). Route ngoài khung `/products/items/new`, `/:id/<x>` không bị ảnh hưởng | Prototype bảng ~1196 ở 1280 |
| Q18 | Bỏ ⋮ (README điểm 5); thiếu giá iPhone "Chưa có giá" (`caption` w500 `textMuted`), web "—" `textMuted`; ĐVT thiếu web "—"; ĐVT chữ thường (giữ) | `list.js:111`, `list-web.js:67-69` |
| Q19 | Icon "filter" của prototype → `VIcons.tune` (DS không có `filter`); lệch icon ghi chấp nhận ở golden | grep `v_icons.dart` 2026-12-07 |
| Q20 | Khoá dòng: `ValueKey('product_row_$id')` cả 2 khổ; ô tìm giữ `input_product_search`, nút × `btn_clear_product_search` | Test tìm dòng không phụ thuộc kiểu widget |
| Q21 | Nạp thêm: khung xương **3 dòng** (prototype `list.js:133`, `list-web.js:90`) thay 20 | Prototype |
| Q22 | iPhone giữ `RefreshIndicator` bọc danh sách; web không kéo làm mới | Như 10-8l Q14 |
| Q23 | Ô tìm lấy chữ ban đầu từ cubit: `ProductSearchField(initial: cubit.criteria.keyword ?? '')` (cubit lộ `ProductSearchCriteria get criteria => _criteria`) | Review 2026-12-08: đổi 1280 ↔ 700 tạo State trang mới (cây khác nhau) ⇒ ô tìm trống trong khi cubit vẫn lọc theo từ khoá |

## Ảnh

Nguồn: `specs/themes/theme-02/03.design/prototype/html/tools/proto-final/` chụp lại 2026-12-07 (sau khi thêm ca `stock-sheet` và bố cục 840–1023). Ảnh 840 / 900 chụp bằng `index.html?...&device=web&w=<rộng>` (tham số xem thêm 2026-12-07). Cột Flutter: golden Task 5.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| list__loaded | ![](img/T2-F1/proto-list__loaded-390.png) | ![](img/T2-F1/flutter-list__loaded-390.png) | ![](img/T2-F1/proto-list__loaded-1280.png) | ![](img/T2-F1/flutter-list__loaded-1280.png) |
| list__loading | ![](img/T2-F1/proto-list__loading-390.png) | ![](img/T2-F1/flutter-list__loading-390.png) | ![](img/T2-F1/proto-list__loading-1280.png) | ![](img/T2-F1/flutter-list__loading-1280.png) |
| list__search | ![](img/T2-F1/proto-list__search-390.png) | ![](img/T2-F1/flutter-list__search-390.png) | ![](img/T2-F1/proto-list__search-1280.png) | ![](img/T2-F1/flutter-list__search-1280.png) |
| list__chip-ready | ![](img/T2-F1/proto-list__chip-ready-390.png) | ![](img/T2-F1/flutter-list__chip-ready-390.png) | ![](img/T2-F1/proto-list__chip-ready-1280.png) | ![](img/T2-F1/flutter-list__chip-ready-1280.png) |
| list__chip-inactive | ![](img/T2-F1/proto-list__chip-inactive-390.png) | ![](img/T2-F1/flutter-list__chip-inactive-390.png) | ![](img/T2-F1/proto-list__chip-inactive-1280.png) | ![](img/T2-F1/flutter-list__chip-inactive-1280.png) |
| list__chip-in-stock | ![](img/T2-F1/proto-list__chip-in-stock-390.png) | ![](img/T2-F1/flutter-list__chip-in-stock-390.png) | ![](img/T2-F1/proto-list__chip-in-stock-1280.png) | ![](img/T2-F1/flutter-list__chip-in-stock-1280.png) |
| list__chip-out-of-stock | ![](img/T2-F1/proto-list__chip-out-of-stock-390.png) | ![](img/T2-F1/flutter-list__chip-out-of-stock-390.png) | ![](img/T2-F1/proto-list__chip-out-of-stock-1280.png) | ![](img/T2-F1/flutter-list__chip-out-of-stock-1280.png) |
| list__end | ![](img/T2-F1/proto-list__end-390.png) | ![](img/T2-F1/flutter-list__end-390.png) | ![](img/T2-F1/proto-list__end-1280.png) | ![](img/T2-F1/flutter-list__end-1280.png) |
| list__more | ![](img/T2-F1/proto-list__more-390.png) | ![](img/T2-F1/flutter-list__more-390.png) | ![](img/T2-F1/proto-list__more-1280.png) | ![](img/T2-F1/flutter-list__more-1280.png) |
| list__empty | ![](img/T2-F1/proto-list__empty-390.png) | ![](img/T2-F1/flutter-list__empty-390.png) | ![](img/T2-F1/proto-list__empty-1280.png) | ![](img/T2-F1/flutter-list__empty-1280.png) |
| list__empty-filter | ![](img/T2-F1/proto-list__empty-filter-390.png) | ![](img/T2-F1/flutter-list__empty-filter-390.png) | ![](img/T2-F1/proto-list__empty-filter-1280.png) | ![](img/T2-F1/flutter-list__empty-filter-1280.png) |
| list__no-result | ![](img/T2-F1/proto-list__no-result-390.png) | ![](img/T2-F1/flutter-list__no-result-390.png) | ![](img/T2-F1/proto-list__no-result-1280.png) | ![](img/T2-F1/flutter-list__no-result-1280.png) |
| list__error | ![](img/T2-F1/proto-list__error-390.png) | ![](img/T2-F1/flutter-list__error-390.png) | ![](img/T2-F1/proto-list__error-1280.png) | ![](img/T2-F1/flutter-list__error-1280.png) |
| list__error-permission | ![](img/T2-F1/proto-list__error-permission-390.png) | ![](img/T2-F1/flutter-list__error-permission-390.png) | ![](img/T2-F1/proto-list__error-permission-1280.png) | ![](img/T2-F1/flutter-list__error-permission-1280.png) |
| list__stock-sheet | ![](img/T2-F1/proto-list__stock-sheet-390.png) | ![](img/T2-F1/flutter-list__stock-sheet-390.png) | — (web dùng nút phân đoạn) | — |

Bề ngang khác:

| Ca | Prototype | Flutter |
|---|---|---|
| list__loaded 840 (ẩn cột Thông tin bổ sung) | ![](img/T2-F1/proto-list__loaded-840.png) | ![](img/T2-F1/flutter-list__loaded-840.png) |
| list__loaded 900 | ![](img/T2-F1/proto-list__loaded-900.png) | ![](img/T2-F1/flutter-list__loaded-900.png) |
| pcc__ready 900 (ngăn đè; nội dung ngăn là T2-F2 — ở F1 chỉ so khung: bảng thu hẹp, nền mờ, ngăn 560 bóng) | ![](img/T2-F1/proto-pcc__ready-900.png) | ![](img/T2-F1/flutter-area__pane-900.png) |

## Code prototype (chép nguyên văn)

### Hàm thuần dùng chung — `app/list.js:13-56`

```js
export const FILTERS = [
  ['all', 'Tất cả'], ['readyToSell', 'Sẵn sàng bán'], ['incomplete', 'Thiếu dữ liệu'], ['inactive', 'Ngừng KD'],
  ['inStock', 'Còn hàng'], ['outOfStock', 'Hết hàng'],
];
export const filterLabel = (id) => FILTERS.find(([k]) => k === id)[1];

/** _ProductCatalogEmptyState: [tiêu đề, mô tả | null, có nút "Tạo sản phẩm"]. Không xét từ khoá. */
export function emptyCopy(filter, hasProducts) {
  if (!hasProducts) return ['Chưa có sản phẩm nào được tạo', null, true];
  if (filter !== 'all') return [`Không có sản phẩm "${filterLabel(filter)}"`, null, false];
  return ['Không tìm thấy sản phẩm', 'Hãy thử tìm kiếm với từ khóa khác hoặc tạo sản phẩm mới.', false];
}

/** _buildStockInfo: stockQuantity null → "Chưa TL tồn"; có stockLabel (= số tồn dạng chuỗi) → "Hết" (warning w500) / số trơn (bodyDefault); còn lại không vẽ gì. */
export function stockText(item) {
  if (item.stock == null) return { text: 'Chưa TL tồn', kind: 'muted' };
  if (item.stockLabel) return item.stock === 0 ? { text: 'Hết', kind: 'out' } : { text: item.stockLabel, kind: 'normal' };
  return null;
}

/** Giá trị trường bổ sung kiểu số: VNumberValidator.format (nguyên → không phần thập phân). */
export function cfDisplay(value) { … }   // = khối VNumberValidator trong product_list_item_tile.dart:69-82, chuyển nguyên sang hàm Dart
```

(`localStockFilter` `list.js:31-35` **không** chép — Q5 lọc ở máy chủ.)

### iPhone — `app/list.js:59-170`

```js
// iPhone (thiết kế lại, chốt Impeccable Live 2026-12-03 — phương án "dày, hàng phẳng"):
//   thanh tiêu đề 56 "Sản phẩm" + "<n> sản phẩm" (bỏ ⋮ không làm gì, không nút quét mã);
//   ô tìm + nút "Tồn kho" (gom chip Còn hàng / Hết hàng; đang lọc → nhãn bộ lọc, nền brand);
//   hàng chip Trạng thái có số riêng (Thiếu dữ liệu số vàng), dòng "Hiển thị n / 48 sản phẩm";
//   danh sách phẳng nền trắng, vạch ngăn thụt sau ảnh: ảnh 40 · tên 1 dòng (+ nhãn Ngừng KD) ·
//   dòng phụ "tên thương mại · Trường: giá trị" · bên phải giá đậm + chấm tồn "24 hộp" / "Hết hàng" / "Chưa TL tồn".

const STATUS_FILTERS = FILTERS.slice(0, 4);
const STOCK_FILTERS = ['inStock', 'outOfStock'];

/** Tồn trên iPhone: số + ĐVT chữ thường ("24 hộp"); 0 → "Hết hàng"; chưa theo dõi → "Chưa TL tồn". */
export function stockMobile(item) {
  const st = stockText(item);
  if (!st) return null;
  if (st.kind === 'out') return { text: 'Hết hàng', kind: 'out' };
  if (st.kind === 'muted') return st;
  return { text: `${st.text}${item.unit ? ` ${item.unit.toLowerCase()}` : ''}`, kind: 'normal' };
}

/** Dòng "Hiển thị": đã tải hết → "Hiển thị n sản phẩm"; chưa → "Hiển thị n / tổng sản phẩm". */
export function shownText(shown, total, reachedMax) {
  return `Hiển thị <b>${shown}</b>${total != null && !reachedMax ? ` / ${total}` : ''} sản phẩm`;
}

/** Ô tìm + nút Tồn kho (đang lọc tồn → nhãn bộ lọc, nền brand). */
function toolsRow(v) {
  const on = STOCK_FILTERS.includes(v.filter);
  const label = on ? filterLabel(v.filter) : 'Tồn kho';
  return `<div class="t2l-tools">${searchBar({ value: v.query || '', hint: 'Tìm tên, SKU, barcode, thông tin bổ sung...', clear: !!v.query })}<button type="button" class="t2l-filter${on ? ' is-on' : ''}" aria-label="Lọc tồn kho">${icon('filter')}<span>${label}</span></button></div>`;
}

/** Chip Trạng thái: nhãn + số riêng (chưa có số → chỉ nhãn). Đang lọc tồn → không chip nào bật. */
const statusChips = (v) => `<div class="t2l-chips">${STATUS_FILTERS.map(([id, label]) => {
  const on = v.filter === id;
  const n = v.counts[id];
  return `<button type="button" class="t2l-chip${on ? ' is-on' : ''}${id === 'incomplete' ? ' is-warn' : ''}" aria-pressed="${on}">${label}${n != null ? `<span>${n}</span>` : ''}</button>`;
}).join('')}</div>`;

/** Ảnh 40 bo 8 hoặc ô xám có icon ảnh. */
const thumb = (item) => (item.img != null
  ? `<img class="t2l-thumb" src="${photo(item.img)}" alt="" width="40" height="40">`
  : `<span class="t2l-thumb is-empty">${icon('image')}</span>`);

/** Một dòng sản phẩm (iPhone). */
export function itemTile(item, { selected = false } = {}) {
  const st = stockMobile(item);
  const sub = [item.tradeName ? esc(item.tradeName) : '', item.cf.map(([k, val]) => `${esc(k)}: ${esc(cfDisplay(val))}`).join(' · ')].filter(Boolean).join(' · ');
  const tag = item.status === 'inactive' ? '<span class="t2-badge t2-badge--neutral t2-badge--sm">Ngừng KD</span>' : '';
  return `<li class="t2l-row${item.status !== 'active' ? ' is-off' : ''}${selected ? ' is-selected' : ''}">
    ${thumb(item)}
    <span class="t2l-main"><span class="t2l-line"><b class="t2l-name">${esc(item.name)}</b>${tag}</span>${sub ? `<span class="t2l-sub">${sub}</span>` : ''}</span>
    <span class="t2l-side">${item.price != null ? `<b class="t2l-price">${esc(money(item.price))}</b>` : '<span class="t2l-price is-none">Chưa có giá</span>'}${st ? `<span class="t2l-stock is-${st.kind}"><i></i>${esc(st.text)}</span>` : ''}</span>
  </li>`;
}

/** Dòng khung khi đang tải: ảnh 40, 2 vạch trái, 2 vạch phải. */
const skelTile = () => `<li class="t2l-row" aria-hidden="true">${skeleton(40, { w: '40px', radius: 8 })}
  <span class="t2l-main">${skeleton(14, { w: '170px', radius: 4 })}${gap(6)}${skeleton(12, { w: '110px', radius: 4 })}</span>
  <span class="t2l-side">${skeleton(14, { w: '72px', radius: 4 })}${gap(6)}${skeleton(12, { w: '44px', radius: 4 })}</span></li>`;

/** Thân: đang tải / lỗi / rỗng / danh sách (+ đang tải thêm / cuối danh sách). */
function listBody(v) {
  if (v.kind === 'loading') return `<div class="t2l-scroll"><ul class="t2l-list">${Array.from({ length: 8 }, skelTile).join('')}</ul></div>`;
  // L-07: "Lỗi: …" + "Thử lại" (sửa 2026-12-06; lỗi không có quyền thì không có nút).
  if (v.kind === 'error') return `<div class="t2-center"><div class="t2-retry"><p class="t2-errtext">Lỗi: ${esc(v.error)}</p>${v.retry ? button('Thử lại', { variant: 'secondary' }) : ''}</div></div>`;
  const items = localStockFilter(v.items, v.filter);
  if (!items.length && v.kind !== 'more') {
    const [title, desc, act] = emptyCopy(v.filter, v.hasProducts);
    const head = [emptyMedia('inventory'), emptyTitle(title), ...(desc ? [emptyDesc(desc)] : [])];
    return emptyState({ header: head, content: act ? `${gap(32)}${button('Tạo sản phẩm', { cls: 't2-btn--lead' })}` : '' });
  }
  const rows = items.map((p) => itemTile(p, { selected: p.id === v.selectedId })).join('');
  const tail = v.kind === 'more' ? Array.from({ length: 3 }, skelTile).join('') : '';
  const end = v.kind !== 'more' && v.reachedMax ? '<p class="t2-endnote">Đã ở cuối danh sách</p>' : '';
  return `<div class="t2l-count">${shownText(items.length, v.counts.all, v.reachedMax)}</div>
    <div class="t2l-scroll"${v.scrollEnd ? ' data-scroll-end' : ''}><ul class="t2l-list">${rows}${tail}</ul>${end}</div>`;
}

/** SP-01 iPhone. placeWidth giữ chữ ký cũ (không dùng: thân đủ ngang khung). */
export function listPage(v, placeWidth) {
  return `<div class="t2-page t2l">
    <header class="t2l-bar"><div class="t2l-titles"><h1>Sản phẩm</h1><p>${v.counts.all ?? 0} sản phẩm</p></div></header>
    ${toolsRow(v)}${statusChips(v)}${listBody(v)}
    <button type="button" class="t2l-fab" aria-label="Tạo sản phẩm">${icon('plus')}</button>
  </div>`;
}

/** T2-F1 (chốt 2026-12-07): sheet "Lọc theo tồn kho" mở từ nút Tồn kho (iPhone). Dòng 52: nhãn + số (muted) + ✓ ở dòng đang chọn. */
export function stockSheet(v) {
  const on = STOCK_FILTERS.includes(v.filter) ? v.filter : 'all';
  const row = (id, label, n) => `<button type="button" class="t2l-opt${on === id ? ' is-on' : ''}" aria-pressed="${on === id}"><span>${label}${n != null ? ` <small>${n}</small>` : ''}</span>${on === id ? icon('check') : ''}</button>`;
  return `<div class="t2l-opts">${row('all', 'Tất cả', null)}${row('inStock', 'Còn hàng', v.counts.inStock)}${row('outOfStock', 'Hết hàng', v.counts.outOfStock)}</div>`;
}
```

### Web — `app/list-web.js:10-102`

```js
const thumb = (item, size) => (item.img != null
  ? `<img class="t2w-thumb" src="${photo(item.img)}" alt="" width="${size}" height="${size}" style="--s:${size}px">`
  : `<span class="t2w-thumb t2w-thumb--empty" style="--s:${size}px">${icon('image')}</span>`);

const stockCell = (item) => {
  const st = stockText(item);
  return st ? `<span class="t2w-stock is-${st.kind}">${esc(st.text)}</span>` : '';
};
/** Nhãn "Ngừng KD" cạnh tên (như iPhone, thêm 2026-12-06). */
const statusTag = (item) => (item.status === 'inactive' ? '<span class="t2-badge t2-badge--neutral t2-badge--sm">Ngừng KD</span>' : '');

/** Trạng thái không có dòng: lỗi / rỗng / không kết quả (giữ nguyên chữ của ProductCatalogEmptyState). */
function emptyOrError(v) {
  // L-07: "Lỗi: …" + "Thử lại" (sửa 2026-12-06; lỗi không có quyền thì không có nút).
  if (v.kind === 'error') return `<div class="t2w-center"><div class="t2-retry"><p class="t2-errtext">Lỗi: ${esc(v.error)}</p>${v.retry ? button('Thử lại', { variant: 'secondary' }) : ''}</div></div>`;
  const [title, desc, act] = emptyCopy(v.filter, v.hasProducts);
  const head = [emptyMedia('inventory'), emptyTitle(title), ...(desc ? [emptyDesc(desc)] : [])];
  return `<div class="t2w-center">${emptyState({ header: head, content: act ? `${gap(32)}${button('Tạo sản phẩm', { cls: 't2-btn--lead' })}` : '' })}</div>`;
}

const STATUS_TABS = FILTERS.slice(0, 4);
const STOCK_SEG = [['all', 'Tất cả'], ['inStock', 'Còn hàng'], ['outOfStock', 'Hết hàng']];
const COLS = [['Sản phẩm'], ['Thông tin bổ sung'], ['Giá bán', true], ['ĐVT'], ['Tồn kho', true], ['']];

function tabsBar(v) {
  const tab = (id, label, n, extra = '') => {
    const on = v.filter === id;
    return `<button type="button" class="t2b-tab${on ? ' is-on' : ''}${extra}" role="tab" aria-selected="${on}">${label}${n != null ? `<b>${n}</b>` : ''}</button>`;
  };
  return `<div class="t2b-tabs" role="tablist" aria-label="Trạng thái">${STATUS_TABS.map(([id, label]) => tab(id, `<span>${label}</span>`, v.counts[id], id === 'incomplete' ? ' is-warn' : '')).join('')}</div>`;
}

function toolsBar(v) {
  const stockOn = ['inStock', 'outOfStock'].includes(v.filter) ? v.filter : 'all';
  const seg = STOCK_SEG.map(([id, label]) => {
    const n = id === 'all' ? null : v.counts[id];
    return `<button type="button" class="t2b-seg__opt${stockOn === id ? ' is-on' : ''}" aria-pressed="${stockOn === id}">${label}${n != null ? ` <small>${n}</small>` : ''}</button>`;
  }).join('');
  return `<div class="t2b-tools">
    <div class="t2b-search">${searchBar({ value: v.query || '', hint: 'Tìm tên, SKU, barcode, thông tin bổ sung...', clear: !!v.query })}</div>
    <div class="t2b-seg" role="group" aria-label="Tồn kho"><span class="t2b-seg__label">Tồn kho</span>${seg}</div>
  </div>`;
}

const tableHead = () => `<div class="t2b-tr t2b-tr--head" role="row">${COLS.map(([t, num]) => `<span${num ? ' class="is-num"' : ''} role="columnheader">${t}</span>`).join('')}</div>`;

const tableRow = (item, selected) => `<div class="t2b-tr${selected ? ' is-selected' : ''}" role="row">
  <span class="t2b-prod">${thumb(item, 40)}<span class="t2b-prod__text"><b>${esc(item.name)}</b>${statusTag(item)}${item.tradeName ? `<small>${esc(item.tradeName)}</small>` : ''}</span></span>
  <span>${item.cf.length ? `<span class="t2b-cfs">${item.cf.map(([k, val]) => `<span class="t2b-cf">${esc(k)}: ${esc(cfDisplay(val))}</span>`).join('')}</span>` : '<i class="t2w-none">—</i>'}</span>
  <span class="is-num">${item.price != null ? `<b class="t2b-money">${esc(money(item.price))}</b>` : '<i class="t2w-none">—</i>'}</span>
  <span class="t2b-unit">${item.unit ? esc(item.unit.toLowerCase()) : '<i class="t2w-none">—</i>'}</span>
  <span class="is-num">${stockCell(item)}</span>
  <span class="t2b-go" aria-hidden="true">${icon('chevronRight')}</span></div>`;

const tableSkel = () => `<div class="t2b-tr" aria-hidden="true">
  <span class="t2b-prod">${skeleton(40, { w: '40px', radius: 8 })}<span class="t2b-prod__text">${skeleton(14, { w: '180px', radius: 4 })}${gap(6)}${skeleton(12, { w: '110px', radius: 4 })}</span></span>
  <span>${skeleton(18, { w: '120px', radius: 9 })}</span><span class="is-num">${skeleton(14, { w: '80px', radius: 4 })}</span><span>${skeleton(12, { w: '32px', radius: 4 })}</span><span class="is-num">${skeleton(14, { w: '28px', radius: 4 })}</span><span></span></div>`;

function tableFoot(v) {
  if (v.kind === 'loading') return '';
  const shown = rowsOf(v).length;
  const total = v.counts.all;
  const note = v.kind === 'more' ? 'Đang tải thêm...' : v.reachedMax ? 'Đã ở cuối danh sách' : 'Cuộn xuống để tải thêm';
  return `<footer class="t2b-foot"><span>Hiển thị <b>${shown}</b>${total != null && !v.reachedMax ? ` / ${total}` : ''} sản phẩm</span><span>${note}</span></footer>`;
}

function tableCard(v) {
  let body;
  if (isEmpty(v)) body = emptyOrError(v);
  else {
    const skel = (n) => Array.from({ length: n }, tableSkel).join('');
    const rows = v.kind === 'loading' ? skel(8) : rowsOf(v).map((p) => tableRow(p, p.id === v.selectedId)).join('') + (v.kind === 'more' ? skel(3) : '');
    body = `<div class="t2b-table" role="table">${tableHead()}<div class="t2b-rows"${v.scrollEnd ? ' data-scroll-end' : ''}>${rows}</div></div>${tableFoot(v)}`;
  }
  return `<section class="t2b-card">${tabsBar(v)}${toolsBar(v)}${body}</section>`;
}

/** Trang SP-01 web: tiêu đề + nút Tạo sản phẩm, rồi một thẻ bảng chiếm phần còn lại. */
export function webListPage(v) {
  return `<div class="t2-page t2b">
    <header class="t2b-head"><div><h1>Sản phẩm</h1><p>${v.counts.all ?? 0} sản phẩm trong cửa hàng</p></div>${v.hasProducts === false ? '' : button('Tạo sản phẩm', { cls: 't2b-cta' })}</header>
    ${tableCard(v)}
  </div>`;
}
```

Khu (đã chọn sản phẩm) — `app/pcc-web.js:81`, `app/main.js` (`productArea`):

```js
export const webPccArea = (lv, paneHtml) => `<div class="t2d"><div class="t2d-table">${webListPage(lv)}</div>${paneHtml}</div>`;
// main.js: const wide = v.width >= WIDE (840); wide && !detail → webListPage; wide && webDetail → webPccArea
```

### CSS (`styles/t2.css`, token đã thay giá trị ở bảng Token)

```css
/* 98-103 VSearchBar */
.t2-search { flex: 1; min-width: 0; display: flex; align-items: center; gap: 5px; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); color: var(--c45-v2-text-secondary); font-size: 20px; }
.t2-search input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t2-search:focus-within, .t2-search.is-focus { border-color: var(--c45-v2-action-primary-default); box-shadow: 0 0 0 3px var(--c45-v2-surface-success); }
.t2-search__clear { display: grid; place-items: center; width: 40px; height: 40px; margin-right: -10px; padding: 0; border: 0; border-radius: var(--c45-v2-radius-pill); background: transparent; color: var(--c45-v2-text-secondary); font-size: 20px; cursor: pointer; }
/* 120-121, 228 VBadge */
.t2-badge { display: inline-flex; flex: 0 0 auto; align-self: flex-start; padding: 6px 10px; border-radius: var(--c45-v2-radius-pill); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; white-space: nowrap; }
.t2-badge--sm { padding: 2px 8px; font-size: var(--sh-fs-xs); line-height: 18px; }
.t2-badge--neutral { background: var(--c45-v2-surface-canvas); color: var(--c45-v2-text-primary); }
/* 264-265, 1546 */
.t2-endnote { flex: 0 0 auto; margin: 0; padding: var(--c45-v2-space-4) 0; text-align: center; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-errtext { margin: 0; padding: 0 var(--c45-v2-space-4); text-align: center; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-danger); }
.t2-retry { display: flex; flex-direction: column; align-items: center; gap: 16px; padding: 0 24px; text-align: center; }

/* 1126-1166 iPhone SP-01 */
.t2l .t2l-bar { flex: 0 0 auto; display: flex; align-items: center; height: 56px; padding: 0 16px; background: var(--c45-v2-surface-default); }
.t2l .t2l-titles { flex: 1; min-width: 0; }
.t2l h1 { margin: 0; font-size: var(--sh-fs-h3); line-height: 24px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2l .t2l-titles p { margin: 0; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t2l .t2l-tools { flex: 0 0 auto; display: flex; gap: var(--c45-v2-space-2); padding: 0 var(--c45-v2-space-4) var(--c45-v2-space-2); background: var(--c45-v2-surface-default); }
.t2l .t2l-filter { flex: 0 0 auto; display: inline-flex; align-items: center; gap: 6px; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-strong); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-primary); cursor: pointer; }
.t2l .t2l-filter svg { font-size: 18px; color: var(--c45-v2-text-secondary); }
.t2l .t2l-filter.is-on { background: var(--c45-v2-surface-brand); border-color: var(--c45-v2-border-brand); color: var(--c45-v2-text-brand); }
.t2l .t2l-filter.is-on svg { color: var(--c45-v2-text-brand); }
.t2l .t2l-chips { flex: 0 0 auto; display: flex; gap: 6px; padding: 0 var(--c45-v2-space-4) 10px; overflow-x: auto; scrollbar-width: none; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t2l .t2l-chip { flex: 0 0 auto; display: inline-flex; align-items: center; gap: 6px; height: 34px; padding: 0 10px 0 12px; border: 1px solid var(--c45-v2-border-strong); border-radius: var(--c45-v2-radius-pill); background: var(--c45-v2-surface-default); font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-primary); white-space: nowrap; cursor: pointer; }
.t2l .t2l-chip span { font-size: var(--sh-fs-xs); font-weight: 600; color: var(--c45-v2-text-muted); font-variant-numeric: tabular-nums; }
.t2l .t2l-chip.is-warn span { color: var(--c45-v2-text-warning); }
.t2l .t2l-chip.is-on { background: var(--c45-v2-action-primary-default); border-color: var(--c45-v2-action-primary-default); color: var(--c45-v2-text-inverse); }
.t2l .t2l-chip.is-on span { color: var(--c45-v2-primary-150); }
.t2l .t2l-count { flex: 0 0 auto; padding: 10px var(--c45-v2-space-4) 6px; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2l .t2l-count b { color: var(--c45-v2-text-primary); }
.t2l .t2l-scroll { flex: 1; min-height: 0; overflow-y: auto; scrollbar-width: none; padding-bottom: 88px; }
.t2l .t2l-list { margin: 0; padding: 0; list-style: none; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t2l .t2l-row { position: relative; display: flex; align-items: center; gap: 12px; min-height: 64px; padding: 10px var(--c45-v2-space-4); cursor: pointer; }
.t2l .t2l-row + .t2l-row::before { content: ''; position: absolute; top: 0; left: 68px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t2l .t2l-row.is-selected { background: var(--c45-v2-surface-brand); }
.t2l .t2l-thumb { flex: 0 0 40px; width: 40px; height: 40px; border-radius: var(--c45-v2-radius-input); object-fit: cover; }
.t2l .t2l-thumb.is-empty { display: grid; place-items: center; background: var(--c45-v2-surface-canvas); color: var(--c45-v2-text-muted); font-size: 18px; }
.t2l .t2l-main { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t2l .t2l-line { display: flex; align-items: center; gap: 6px; min-width: 0; }
.t2l .t2l-name { min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2l .t2l-sub { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-xs); line-height: 17px; color: var(--c45-v2-text-secondary); }
.t2l .t2l-side { flex: 0 0 auto; display: flex; flex-direction: column; align-items: flex-end; gap: 2px; }
.t2l .t2l-price { font-size: var(--sh-fs-md); line-height: 20px; font-weight: 700; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; white-space: nowrap; }
.t2l .t2l-price.is-none { font-size: var(--sh-fs-xs); font-weight: 500; color: var(--c45-v2-text-muted); }
.t2l .t2l-stock { display: inline-flex; align-items: center; gap: 5px; font-size: var(--sh-fs-xs); line-height: 17px; font-weight: 500; color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; white-space: nowrap; }
.t2l .t2l-stock i { width: 6px; height: 6px; border-radius: var(--c45-v2-radius-pill); background: var(--c45-v2-success-500); }
.t2l .t2l-stock.is-out { color: var(--c45-v2-text-warning); font-weight: 600; }
.t2l .t2l-stock.is-out i { background: var(--c45-v2-warning-400); }
.t2l .t2l-stock.is-muted i { background: var(--c45-v2-neutral-300); }
.t2l .t2l-row.is-off .t2l-thumb, .t2l .t2l-row.is-off .t2l-name { opacity: 0.6; }
.t2l .t2l-fab { position: absolute; right: var(--c45-v2-space-4); bottom: var(--c45-v2-space-4); z-index: 5; display: grid; place-items: center; width: 56px; height: 56px; padding: 0; border: 0; border-radius: var(--c45-v2-radius-5); background: var(--c45-v2-action-primary-default); color: var(--c45-v2-text-inverse); font-size: 26px; box-shadow: var(--c45-v2-elevation-e2); cursor: pointer; }
/* 1565-1571 sheet Tồn kho */
.t2l-opts { display: flex; flex-direction: column; padding: 4px 0 8px; }
.t2l-opt { display: flex; align-items: center; justify-content: space-between; gap: 12px; height: 52px; padding: 0 20px; border: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); text-align: left; cursor: pointer; }
.t2l-opt + .t2l-opt { border-top: 1px solid var(--c45-v2-border-default); }
.t2l-opt small { margin-left: 6px; font-size: var(--sh-fs-xs); font-weight: 600; color: var(--c45-v2-text-muted); font-variant-numeric: tabular-nums; }
.t2l-opt.is-on { color: var(--c45-v2-text-brand); }
.t2l-opt svg { width: 20px; height: 20px; color: var(--c45-v2-action-primary-default); }

/* 616-678 web SP-01 */
.t2w-center { flex: 1; display: flex; align-items: center; justify-content: center; }
.t2w-none { font-style: normal; color: var(--c45-v2-text-muted); }
.t2w-thumb { display: grid; place-items: center; flex: 0 0 var(--s); width: var(--s); height: var(--s); border-radius: var(--c45-v2-radius-input); object-fit: cover; }
.t2w-thumb--empty { background: var(--c45-v2-surface-canvas); color: var(--c45-v2-text-secondary); }
.t2w-thumb--empty svg { width: 40%; height: 40%; }
.t2w-stock { font-size: var(--sh-fs-md); line-height: 22px; color: var(--c45-v2-text-primary); }
.t2w-stock.is-out { color: var(--c45-v2-text-warning); font-weight: 500; }
.t2w-stock.is-muted { font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t2b { --t2b-cols: minmax(240px, 2.4fr) minmax(170px, 2fr) minmax(110px, 1fr) 64px minmax(72px, .7fr) 20px; }
.t2b-head { flex: 0 0 auto; display: flex; align-items: flex-end; justify-content: space-between; gap: 16px; padding: 24px 32px 16px; }
.t2b-head h1 { margin: 0; font-size: 28px; line-height: 40px; font-weight: 700; letter-spacing: -0.5px; color: var(--c45-v2-text-primary); }
.t2b-head p { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2b-cta { height: 40px; }
.t2b-card { flex: 1; min-height: 0; display: flex; flex-direction: column; margin: 0 32px 24px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); overflow: hidden; }
.t2b-tabs { flex: 0 0 auto; display: flex; align-items: stretch; gap: 4px; padding: 0 12px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t2b-tab { position: relative; display: inline-flex; align-items: center; gap: 8px; height: 48px; padding: 0 12px; border: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-secondary); cursor: pointer; }
.t2b-tab:hover { color: var(--c45-v2-text-primary); }
.t2b-tab b { min-width: 24px; padding: 0 7px; border-radius: 999px; background: var(--c45-v2-neutral-150); font-size: var(--sh-fs-xs); line-height: 20px; font-weight: 600; text-align: center; color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; }
.t2b-tab.is-warn b { background: var(--c45-v2-warning-50); color: var(--c45-v2-text-warning); }
.t2b-tab.is-on { color: var(--c45-v2-text-brand); }
.t2b-tab.is-on::after { content: ''; position: absolute; left: 8px; right: 8px; bottom: -1px; height: 2px; border-radius: 2px; background: var(--c45-v2-action-primary-default); }
.t2b-tab.is-on b { background: var(--c45-v2-surface-brand); color: var(--c45-v2-text-brand); }
.t2b-tools { flex: 0 0 auto; display: flex; align-items: center; gap: 8px; padding: 12px 20px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t2b-search { flex: 1; max-width: 440px; display: flex; }
.t2b-search .t2-search { height: 40px; }
.t2b-seg { display: inline-flex; align-items: center; height: 40px; padding: 3px; gap: 2px; border: 1px solid var(--c45-v2-border-strong); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-neutral-50); }
.t2b-seg__label { padding: 0 8px 0 6px; font-size: var(--sh-fs-xs); font-weight: 600; color: var(--c45-v2-text-secondary); }
.t2b-seg__opt { height: 32px; padding: 0 12px; border: 0; border-radius: 6px; background: transparent; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); cursor: pointer; }
.t2b-seg__opt small { font-size: var(--sh-fs-xs); font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2b-seg__opt.is-on { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-primary); box-shadow: 0 1px 2px rgba(14,17,22,.08), 0 0 0 1px var(--c45-v2-border-default); }
.t2b-tr { display: grid; grid-template-columns: var(--t2b-cols); align-items: center; column-gap: 16px; padding: 10px 20px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t2b-tr > span { min-width: 0; font-size: var(--sh-fs-md); line-height: 22px; color: var(--c45-v2-text-primary); }
.t2b-tr .is-num { text-align: right; }
.t2b-tr--head { padding-block: 8px; background: var(--c45-v2-neutral-50); }
.t2b-tr--head > span { font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t2b-rows .t2b-tr:hover { background: var(--c45-v2-neutral-50); }
.t2b-rows .t2b-tr:last-child { border-bottom: 0; }
.t2b-tr.is-selected { background: var(--c45-v2-surface-brand); }
.t2b-prod { display: flex; align-items: center; gap: 12px; }
.t2b-prod__text { min-width: 0; display: flex; flex-direction: column; align-items: flex-start; }
.t2b-prod__text b { max-width: 100%; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-weight: 600; }
.t2b-prod__text small { max-width: 100%; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2b-prod__text .t2-badge { margin-top: 2px; }
.t2b-cfs { display: flex; flex-wrap: wrap; gap: 4px; }
.t2b-cf { padding: 1px 8px; border: 1px solid var(--c45-v2-border-default); border-radius: 999px; background: var(--c45-v2-surface-canvas); font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 500; color: var(--c45-v2-text-secondary); white-space: nowrap; }
.t2b-money { font-weight: 600; font-variant-numeric: tabular-nums; }
.t2b-unit { font-size: var(--sh-fs-sm) !important; color: var(--c45-v2-text-secondary) !important; }
.t2b .t2w-stock.is-out { font-weight: 600; }
.t2b-go { display: grid; color: var(--c45-v2-text-muted); opacity: 0; }
.t2b-go svg { width: 18px; height: 18px; }
.t2b-rows .t2b-tr:hover .t2b-go, .t2b-tr.is-selected .t2b-go { opacity: 1; }
.t2b-foot { flex: 0 0 auto; display: flex; justify-content: space-between; gap: 16px; padding: 10px 20px; border-top: 1px solid var(--c45-v2-border-default); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2b-foot b { font-weight: 600; color: var(--c45-v2-text-primary); }
.t2b-card .t2w-center { padding: 32px; }

/* 727-736 bảng thu hẹp khi mở ngăn (compact) */
.t2d { flex: 1; min-height: 0; display: flex; }
.t2d-table { flex: 1; min-width: 0; min-height: 0; display: flex; flex-direction: column; }
.t2d-table .t2b { --t2b-cols: minmax(0, 1fr) 112px 72px; }
.t2d-table .t2b-head { padding: 20px 20px 12px 24px; }
.t2d-table .t2b-card { margin: 0 16px 16px 24px; }
.t2d-table .t2b-tools { flex-wrap: wrap; padding: 12px 16px; }
.t2d-table .t2b-search { flex-basis: 100%; max-width: none; }
.t2d-table .t2b-tab { padding: 0 8px; gap: 6px; }
.t2d-table .t2b-tr, .t2d-table .t2b-foot { padding-inline: 16px; }
.t2d-table .t2b-tr > :nth-child(2), .t2d-table .t2b-tr > :nth-child(4), .t2d-table .t2b-tr > :nth-child(6) { display: none; }
.t2d-pane { position: relative; flex: 0 0 var(--t2d-w); width: var(--t2d-w); min-height: 0; display: flex; flex-direction: column; border-left: 1px solid var(--c45-v2-border-default); background: var(--c45-v2-surface-canvas); }

/* 1551-1563 T2-F1: web 840–1023 */
.t2-area > .t2b .t2b-card { container-type: inline-size; }
@container (max-width: 799px) {
  .t2b-tr { grid-template-columns: minmax(240px, 2.4fr) minmax(110px, 1fr) 64px minmax(72px, .7fr) 20px; }
  .t2b-tr > :nth-child(2) { display: none; }
}
.t2d { container-type: inline-size; position: relative; }
@container (max-width: 919px) {
  .t2d-table { position: relative; }
  .t2d-table::after { content: ''; position: absolute; inset: 0; background: var(--c45-v2-overlay-black-48); }
  .t2d-pane { position: absolute; top: 0; right: 0; bottom: 0; z-index: 2; border-left: 0; box-shadow: var(--c45-v2-elevation-e3); }
}
```

### Token CSS → Flutter

| CSS | Flutter |
|---|---|
| `action-primary-default` #2F7A3A | `colors.primary` |
| `surface-default` / `surface-canvas` #F6F8F9 | `colors.surface` / `colors.background` |
| `surface-brand` #EBF4EE, `border-brand`, `text-brand` | `colors.surfaceBrand`, `colors.borderBrand`, `colors.textBrand` |
| `surface-success` (vòng focus) | `colors.successBg` |
| `border-default` / `border-strong` / `border-input` | `colors.borderDefault` / `borderStrong` / `borderInput` |
| `text-primary` / `text-secondary` / `text-muted` / `text-inverse` | `colors.textPrimary` / `textSecondary` / `textMuted` / `textInverse` |
| `text-warning` #935A0A, `text-danger` | `colors.warning`, `colors.danger` |
| `neutral-50` #F8FAFB, `neutral-150` #F1F3F5, `neutral-300` #D0D5DA | `VColors.neutral50`, `VColors.neutral150`, `VColors.neutral300` |
| `warning-50` #FDF3E0 | `colors.warningBg` (#F9F1E2, lệch nhỏ chấp nhận — DS không có #FDF3E0) |
| `warning-400` #E5A41F | `VColors.yellow400` |
| `success-500` #2F7A3A | `colors.success` |
| `primary-150` #DCEFDE (số trên chip đang chọn) | `VColors.primary100` (#DDEBE0, lệch nhỏ chấp nhận) |
| `overlay-black-48` | `VColors.neutral900.withValues(alpha: 0.48)` |
| `elevation-e2` / `e3` | `VShadows.e2` / `VShadows.e3` |
| `radius-input` 8, `radius-card` 12, `radius-pill`, `radius-5` 16, 6 | `VRadius.input`, `VRadius.card`, `VRadius.pill`, `VRadius.r16`, `VRadius.r6` |
| Chữ `fs-xs` 12 / `fs-sm` 13 / `fs-md` 14 / `fs-h3` 18; 28 (tiêu đề web) | `VTypography.caption` / `bodySmall` / `bodyDefault` / `headingH3` (+ `copyWith(fontWeight, height)`); 28 / 40 w700 `letterSpacing: -0.5` (`// t2.css:630`) |
| `font-variant-numeric: tabular-nums` | `FontFeature.tabularFigures()` |

Icon (`shared/icons.js` → `VIcons`): `search`→`search`, `close`→`close`, `filter`→`tune` (Q19), `image`→`image`, `inventory`→`inventory`, `plus`→`add`, `chevronRight`→`chevronRight`, `check`→`check`.

### Ánh xạ phần tử → Flutter

| Prototype | Flutter |
|---|---|
| `.t2l-bar` | `ProductListNarrow` đầu: `ColoredBox(surface)` cao 56, đệm ngang 16; "Sản phẩm" `headingH3` w700 h 24/18; "<n> sản phẩm" `caption` w600 `textSecondary` |
| `.t2l-tools` + `.t2-search` | `ProductSearchField(height: 44)` (`Expanded`) + khe 8 + `_StockFilterButton` (44, viền `borderStrong` bo `input`, icon `tune` 18 `textSecondary` + khe 6 + chữ `bodySmall` w600); nền `surface`, đệm 0 / 16 / 8 |
| `.t2l-chips` / `.t2l-chip` | `ListView` ngang cao 34 + đệm dưới 10, khe 6, gạch dưới `borderDefault`; chip `_StatusChip` (34, bo pill, viền `borderStrong`, đệm 12 / 10, chữ `bodySmall` w600 + khe 6 + số `caption` w600 `textMuted`; `incomplete` số `warning`; chọn nền + viền `primary`, chữ `textInverse`, số `VColors.primary100`) |
| `.t2l-count` | `Text.rich` "Hiển thị **n** / total sản phẩm" `caption` w500 `textSecondary`, số `textPrimary`; đệm 10 / 16 / 6 |
| `.t2l-list` + `.t2l-row` | `ProductListRowNarrow`: `InkWell` nền `surface` (chọn `surfaceBrand`), min cao 64, đệm 10 / 16, khe 12; vạch trên thụt 68 (`Divider(indent: 68)` giữa dòng); khối danh sách viền trên / dưới `borderDefault`; `Semantics(button, label: name)`; `ValueKey('product_row_$id')` |
| `.t2l-thumb` | `ProductThumb(imageUrl, size: 40)`: `CatalogStorageImage` bo `VRadius.input`; trống → ô `background` icon `image` 18 `textMuted` |
| `.t2l-name` + `.t2-badge--sm` | `Row`: tên `bodyDefault` w600 h 20 1 dòng `…` (`Flexible`) + khe 6 + `ProductInactiveTag` (`VBadge(label: 'Ngừng KD', tone: neutral, isSmall: true)`) |
| `.t2l-sub` | `productListSubtitle(item)` `caption` w400 h 17 `textSecondary` 1 dòng `…` |
| `.t2l-side` | Cột phải: giá `bodyDefault` w700 h 20 tabular (thiếu → "Chưa có giá" `caption` w500 `textMuted`); khe 2; tồn: chấm 6 (`success` / `VColors.yellow400` / `VColors.neutral300`) + khe 5 + `caption` w500 `textSecondary` (`out` → `warning` w600) |
| `.is-off` | ảnh + tên `Opacity(0.6)` khi `businessStatus != active` |
| `.t2l-fab` | `_CreateFab` (trong `product_list_narrow.dart`): `DecoratedBox(boxShadow: VShadows.e2)` + `Material(color: primary, shape: RoundedRectangleBorder(VRadius.r16))` + `InkWell` 56 × 56, `VIcon(add, 26, textInverse)`, `Semantics(button, label: 'Tạo sản phẩm')`, `Key('btn_create_product')`; đặt `Positioned(right 16, bottom 16)` trong `Stack` thân (Q15). `VFloatingActionButton` chỉ vẽ tròn, không nhận bo góc |
| `.t2l-opt` | `ProductStockFilterSheet`: 3 `InkWell` cao 52, đệm ngang 20, chữ `bodyDefault` w600 (chọn `textBrand`) + số `caption` w600 `textMuted` cách 6, ✓ `check` 20 `primary`; gạch giữa `borderDefault` |
| `.t2-retry` + `.t2-errtext` | `ProductListErrorView(message, onRetry)`: cột giữa, đệm ngang 24, chữ "Lỗi: …" `bodyDefault` w500 `danger` canh giữa, khe 16, `VButton(label: 'Thử lại', variant: secondary)` |
| `emptyState` | `ProductListEmptyView(copy, onCreate)`: `VEmptyState` (`VEmptyMedia(icon: VIcons.inventory)`, `VEmptyTitle`, `VEmptyDescription`), nút "Tạo sản phẩm" `leading: VIcons.add` cách 32 khi `showCreate` |
| `.t2-endnote` | "Đã ở cuối danh sách" `bodySmall` w500 `textSecondary`, đệm dọc 16 |
| `.t2b-head` | `ProductListWide` đầu: đệm 24 / 32 / 16 (compact 20 / 20 / 12 / 24); "Sản phẩm" 28 / 40 w700 ls −0.5; "<n> sản phẩm trong cửa hàng" `bodyDefault` w500 `textSecondary`; phải `VButton('Tạo sản phẩm')` cao 40 |
| `.t2b-card` | `Container` viền `borderDefault` bo `card` nền `surface`, `ClipRRect`, lề 0 / 32 / 24 (compact 0 / 16 / 16 / 24) |
| `.t2b-tabs` / `.t2b-tab` | `_StatusTabs`: hàng đệm ngang 12 khe 4 + gạch dưới; tab cao 48 đệm 12 (compact 8, khe 6), chữ `bodyDefault` w600 `textSecondary` (chọn `textBrand` + vạch dưới 2 bo 2 `primary`, thụt 8); số: viên 20 min 24 đệm 7 nền `VColors.neutral150` chữ `caption` w600 tabular (`incomplete` nền `warningBg` chữ `warning`; chọn `surfaceBrand` / `textBrand`); `Semantics(selected)` |
| `.t2b-tools` | Hàng đệm 12 / 20 (compact 12 / 16, `Wrap`: tìm đủ ngang rồi seg), khe 8, gạch dưới; `ProductSearchField(height: 40)` tối đa 440 |
| `.t2b-seg` | `_StockSegment`: cao 40 đệm 3 khe 2, viền `borderStrong` bo `input`, nền `VColors.neutral50`; "Tồn kho" `caption` w600 `textSecondary` đệm 6 / 8; nút 32 bo 6 đệm 12 `bodySmall` w600 (`textSecondary`; chọn nền `surface` + bóng `0 1 2 rgba(14,17,22,.08)` + viền 1 `borderDefault`, chữ `textPrimary`); số `caption` w500 |
| `.t2b-tr--head` / `.t2b-tr` | `_ProductTable`: hàng đầu nền `VColors.neutral50` đệm 8 / 20 chữ `caption` w600 `textSecondary`; dòng `InkWell` đệm 10 / 20 (compact 16), gạch dưới (dòng cuối không), hover `VColors.neutral50`, chọn `surfaceBrand`, › 18 `textMuted` chỉ hiện khi hover / chọn; Enter / Space mở (`FocusableActionDetector`) |
| `.t2b-prod` | ảnh 40 + khe 12 + cột: tên `bodyDefault` w600 `…`, nhãn Ngừng KD (cách 2), tên thương mại `bodySmall` w500 `textSecondary` `…` |
| `.t2b-cf` | `Wrap` khe 4: viên đệm 1 / 8 viền `borderDefault` nền `background` chữ `caption` w500 `textSecondary`; trống "—" `textMuted` |
| `.t2b-money`, `.t2b-unit`, `.t2w-stock` | giá `bodyDefault` w600 tabular phải; ĐVT `bodySmall` `textSecondary`; tồn `bodyDefault` tabular phải (`out` `warning` w600, `muted` `bodySmall` `textSecondary`) |
| `.t2b-foot` | hàng đệm 10 / 20 gạch trên, `bodySmall` w500 `textSecondary`: trái "Hiển thị **n** / total sản phẩm", phải ghi chú (Q10) |
| `.t2d` / `.t2d-pane` / overlay | `ProductAreaWide` (Q3) |

## Bảng "Đang làm gì"

| Thứ bị thay / xoá | Đang làm gì | Sau khi sửa nằm ở đâu | Test giữ hành vi |
|---|---|---|---|
| `ProductAreaShell` + `VListDetailLayout` | Tạo cubit, tải một lần `{active, inactive}`; ≥ 840 hai cột (danh sách 360 \| PCC), dòng chọn tô | Shell (Q2) + `ProductAreaWide` (Q3); hai cột → bảng + ngăn (**đổi có chủ đích**) | có sẵn W1 `w1_open_list_searches_once`; `catalog_5w_wide_layout_test` viết lại Task 4 |
| Router `/products/items` | Rộng: ô "Chọn một sản phẩm để xem chi tiết." (giữ Navigator lồng ở cột phải); hẹp: danh sách | Rộng: `SizedBox.shrink()` (Navigator lồng ở ngăn / `Offstage`, danh sách do shell dựng); hẹp: danh sách | Task 4 `area_list_only_without_pane`, `area_single_list_instance` |
| `ProductCatalogTabPage._onScroll` | Gần cuối 200 / nội dung ngắn hơn khung → `fetchProducts()`; bỏ qua khi `Loading` hoặc `hasReachedMax` | Trang mới giữ y nguyên, dùng cho cả `ListView` hẹp và thân bảng web | T0 `t0_scroll_loads_page_2` |
| `_onSearch` + `ProductListSearchBar` | Gõ chờ 300 ms → `searchByKeyword` (giữ readiness / statuses, sort relevance khi có từ khoá) | `ProductSearchField` chờ 300 ms → `searchByKeyword` (giữ thêm `stockFilter`) | T0 `t0_search_debounced_once` |
| `_criteriaForFilter` / `_onFilterChanged` | Chip → criteria (ready / incomplete: `{active, inactive}` + readiness; inactive: `{inactive}`; deleted: soft_deleted; tồn / all: `{active, inactive}` + lọc cục bộ); giữ từ khoá; cùng chip → bỏ qua | `productListCriteria` + `cubit.selectFilter` (Q4); tồn → `stockFilter` (**đổi có chủ đích**, Q5); bỏ deleted (Q8) | T0 `t0_chip_criteria` (ready / incomplete / inactive); có sẵn `b3_chip_criteria` viết lại Task 2 |
| `_showFilterBottomSheet` + `CustomFieldFilterSheet` | Lọc trường bổ sung (SP-02) | Bỏ (Q7, **đổi có chủ đích**) | — (bỏ test H2 "filter options loading error is ignored": không còn tải tuỳ chọn) |
| `_navigateToProduct(Model)` | Rộng: `go` (bỏ qua nếu đang chọn); hẹp: `push` rồi tải lại | Như cũ, phân nhánh `isWideLayout` (Q14) | có sẵn W2, `split_select_updates_url_and_selection` (viết lại cho bảng) |
| `_onCreateProduct` | `push('/products/items/new')`; có kết quả → tải lại + rộng `go` / hẹp mở PCC; không → tải lại | Nguyên | có sẵn W3 |
| `VPageScaffold` app bar | "Sản phẩm" + "<n> sản phẩm" (`globalTotalCount ?? 0`), nút ⋮ không làm gì, FAB `btn_create_product` | Đầu `ProductListNarrow` / `ProductListWide` (bỏ ⋮, Q18) | T0 `t0_title_count` |
| `ProductCatalogListBody` | Lần đầu: 8 xương; lỗi: "Lỗi: …" đỏ; lọc tồn cục bộ; rỗng 4 kiểu câu; nạp thêm: 20 xương; cuối: "Đã ở cuối danh sách"; `RefreshIndicator` | Narrow / Wide; lỗi có "Thử lại" (Q11); không lọc cục bộ (Q5); nạp thêm 3 xương (Q21); bỏ câu "đã xóa" (Q8) | T0 `t0_empty_copies`, `t0_end_note`; Task 3 |
| `ProductListItemTile` | VCard ảnh 60, tên, "Đã xóa", tên thương mại, ô trường 11 px, giá sau VAT / "_", ĐVT / "–", tồn "Chưa TL tồn" / "Hết" / số | `ProductListRowNarrow` / dòng bảng (Q13, Q18) | Task 3 `row_texts` |
| `ProductListCubit` số đếm | 3 số từ máy chủ khi không lọc; tồn đếm cục bộ khi tải hết; `deletedCount` | 5 số từ máy chủ (Q5, Q6); bỏ `deletedCount` | có sẵn `counts groups and stock when catalog list is unfiltered` (viết lại Task 2) |
| `ProductListCubit` tiêu chí mặc định | `fetchProducts()` không `criteria` khi state không `Loaded` → `ProductSearchCriteria()` (`{active}`) | Luôn `_criteria` (Q4, **sửa kèm**) | Task 2 `refresh while loading keeps criteria` |
| `ProductListCubit` lỗi | Mọi lỗi → `ProductListError(catalogErrorMessage(e))`, mất danh sách | Lỗi nạp thêm giữ danh sách (Q12); `canRetry` (Q11) | có sẵn `emits ProductListError with permission denied message on AppException` |
| `ProductControlCenterPage` `isSplit` | Split: không ← ; hẹp: ← `pop` / `go('/products/items')` | `isWideLayout` → nút × `go('/products/items')` (Q16) | có sẵn `split_no_back_button` → viết lại `pane_has_close_button` |
| `ProductControlCenterBody` → `ProductDeleteConfirmDialog(isSplit:)` | Split: `onDeleted` + `go('/products/items')`; hẹp: `pop(true)` | `isSplit: isWideLayout(context)` | có sẵn W5, `split_delete_clears_detail` |
| `presentation.dart` exports | Xuất `product_list_item_tile`, `product_list_item_skeleton_tile`, `product_list_search_bar` | Gỡ (grep 2026-12-07: không feature khác dùng) | `dart analyze` |

## Review Focus

1. **Kéo cửa sổ 1280 → 700 khi đang mở ngăn** (vào bằng `go`), rồi ←: về danh sách hẹp, bộ lọc đang chọn vẫn còn (cubit giữ), không ném lỗi; ngược lại 700 → 1280 khi đang ở PCC (vào bằng `push`): hiện bảng + ngăn. Test ở Task 4 (`resize_wide_to_narrow_keeps_filter`, `resize_narrow_to_wide_after_push` — go_router `push` trong `ShellRoute` có đưa `productId` vào `state.pathParameters` của shell hay không là điểm chưa chắc, phải có test).
2. **Lọc "Hết hàng" + từ khoá + đổi sang chip "Thiếu dữ liệu"**: tiêu chí giữ từ khoá, bỏ `stockFilter`; số trên tab / nút phân đoạn **không** bị ghi đè bởi kết quả đã lọc. Test ở Task 2.
3. **840 × 800**: bảng không tràn, cột "Thông tin bổ sung" ẩn; mở ngăn → ngăn đè, chạm nền mờ đóng ngăn, URL về `/products/items`. Test ở Task 4 + golden 840 / 900.
4. **Nạp trang 2 lỗi khi đang lọc "Còn hàng"**: trang 1 còn nguyên, toast đúng một lần, cuộn tiếp ở cuối thì thử lại được. Test ở Task 2, 3.
5. **Chữ to (textScaler 2.0) ở 320 × 640**: dòng iPhone (tên + nhãn Ngừng KD + giá), hàng chip, nút Tồn kho không tràn. Test ở Task 3.
6. **Mở / đóng ngăn và qua mốc 920 không mất State bảng**: chữ ô tìm và vị trí cuộn còn nguyên (Q3). Test ở Task 4 `area_list_state_kept`.

---

### Task 0: Test giữ hành vi trên code cũ

**Files:**
- Create: `apps/erp/test/features/catalog/presentation/t2f1_behavior_preservation_test.dart`

**Interfaces:**
- Consumes: `test/features/catalog/catalog_e2e_harness.dart`, `support/catalog_router_harness.dart`, `support/fake_catalog_backend.dart`, `support/recording_catalog_repositories.dart` (ghi lời gọi `search` kèm `criteria`). Chỉ tìm theo chữ / `Key` có sẵn (`input_product_search`, `btn_create_product`, chữ trên chip) — không theo kiểu widget sẽ bị xoá.
- Produces: không.

- [ ] **Step 1: Viết ca** ở 390 × 844:

```dart
testWidgets('t0_search_debounced_once', …)   // nhập 'amox' vào Key('input_product_search'); pump(299ms) → không gọi thêm; pump(1ms) → đúng 1 search mới, criteria.keyword == 'amox', sortOrder == relevanceDesc
testWidgets('t0_chip_criteria', …)           // chạm 'Sẵn sàng bán…' → readinessFilter readyToSell, statuses {active, inactive}; 'Ngừng KD…' → statuses {inactive}; chạm lại cùng chip → không gọi thêm
testWidgets('t0_chip_keeps_keyword', …)      // tìm 'amox' rồi chạm 'Thiếu dữ liệu…' → criteria.keyword == 'amox'
testWidgets('t0_scroll_loads_page_2', …)     // 25 sản phẩm: cuộn cuối → search offset 20 đúng 1 lần
testWidgets('t0_title_count', …)             // find.text('<tổng> sản phẩm') findsOneWidget
testWidgets('t0_empty_copies', …)            // rỗng hoàn toàn → 'Chưa có sản phẩm nào được tạo' + nút 'Tạo sản phẩm'; tìm không ra → 'Không tìm thấy sản phẩm' + câu mô tả
testWidgets('t0_end_note', …)                // tải hết → 'Đã ở cuối danh sách'
```

- [ ] **Step 2: Chạy, phải xanh trên code cũ** — `cd apps/erp && flutter test test/features/catalog/presentation/t2f1_behavior_preservation_test.dart`. Ghi tên ca vào mục Kết quả. Các ca này phải còn xanh sau Task 4 (được đổi cách chạm chip sang tìm theo nhãn mới, không đổi điều kiện kiểm).

### Task 1: RPC lọc tồn ở máy chủ (KI-12)

**Files:**
- Modify: `supabase/migrations/20260805003_catalog_search_products_summary_counts.sql` (định nghĩa mới nhất của `catalog.search_products` — đã grep 2026-12-07)
- Modify: `supabase/tests/catalog_stock_ledger.sql` (đã có A còn 5, B còn 0)
- Modify: `docs/requirements/TH-02-san-pham-va-gia-ban.md` (KI-12 cột Đích: "Đã sửa T2-F1"; mục RPC `search_products` thêm tham số / cột)

**Interfaces:**
- Người gọi khác (grep 2026-12-07): `supabase/functions/ai-assistant/tools/search.ts:42` gọi theo tên tham số → tham số mặc định không ảnh hưởng; không migration sau nào `grant` chữ ký 9 tham số.
- Produces: `catalog.search_products(p_tenant_id uuid, p_keyword text, p_business_statuses text[], p_readiness_filter text, p_include_soft_deleted boolean, p_limit int, p_offset int, p_custom_field_filters jsonb, p_sort_order text, p_stock_filter text default null)`; cột trả thêm `in_stock_count bigint`, `out_of_stock_count bigint` (sau `inactive_count`).

- [ ] **Step 1: Viết ca test (đỏ)** cuối khối 1 của `catalog_stock_ledger.sql`:

```sql
-- 1b. search_stock_filter_server (T2-F1, KI-12)
select count(*), max(total_count), max(in_stock_count), max(out_of_stock_count)
  into v_cnt, v_total, v_in, v_out
from catalog.search_products(p_tenant_id => v_tenant_id, p_stock_filter => 'in_stock');
-- kỳ vọng: 1 dòng (A), total 1, in 1, out 1
select count(*), max(total_count) into v_cnt, v_total
from catalog.search_products(p_tenant_id => v_tenant_id, p_stock_filter => 'out_of_stock');
-- kỳ vọng: 1 dòng (B), total 1
select count(*), max(in_stock_count), max(out_of_stock_count) into v_cnt, v_in, v_out
from catalog.search_products(p_tenant_id => v_tenant_id);
-- kỳ vọng: 2 (không lọc), in 1, out 1
select count(*) into v_cnt from catalog.search_products(p_tenant_id => v_tenant_id, p_stock_filter => 'abc');
-- kỳ vọng: 2 — giá trị lạ coi như không lọc (như p_sort_order)
```

Mỗi kỳ vọng sai → `raise exception 'FAIL: search_stock_filter_server …'`. Khai báo `v_cnt, v_total, v_in, v_out bigint` ở `declare`.

- [ ] **Step 2: Sửa hàm** trong migration:
  - `drop function if exists` giữ chữ ký 9 tham số cũ (Dev đã có); thêm tham số `p_stock_filter text default null` cuối danh sách; `revoke` / `grant` đổi sang 10 kiểu.
  - `v_stock_filter := case when p_stock_filter in ('in_stock','out_of_stock') then p_stock_filter end;`
  - CTE `matched` như cũ; thêm CTE `stocked as materialized (select m.*, coalesce(st.available, 0) as avail from matched m left join inventory._product_stock_rows(p_tenant_id, (select coalesce(array_agg(id), array[]::uuid[]) from matched)) st on st.product_id = m.id)`.
  - `counted` đọc từ `stocked`: `total_count = count(*) filter (where <khớp tồn>)`, 3 số cũ cũng `filter (where <khớp tồn> and …)`, `in_stock_count = count(*) filter (where avail > 0)`, `out_of_stock_count = count(*) filter (where avail <= 0)`; `<khớp tồn>` = `v_stock_filter is null or (v_stock_filter = 'in_stock' and avail > 0) or (v_stock_filter = 'out_of_stock' and avail <= 0)`.
  - `ranked` / `page` lấy từ `stocked` có `where <khớp tồn>`; `page_stock` giữ (đọc `physical` cho `has_stock`).
  - Thêm 2 cột vào `returns table` và `select` cuối.

- [ ] **Step 3: Người dùng chạy** `tools/db_check.sh catalog` (reset local + plpgsql_check + `catalog_th02.sql`, `catalog_stock_ledger.sql`). Kỳ vọng: không lỗi mới. Sửa migration đã áp ⇒ Dev cần `supabase db reset --linked` (hỏi người dùng, ghi ở Kiểm tay).

### Task 2: Dữ liệu + logic danh sách

**Files:**
- Modify: `apps/erp/lib/features/catalog/data/models/product_search.dart`, `data/product_repository.dart:51-118`
- Create: `apps/erp/lib/features/catalog/logic/product_list_filter.dart`, `logic/product_list_view.dart`
- Modify: `logic/product_list_cubit.dart`, `logic/product_list_state.dart`
- Delete: `presentation/widgets/product_list_filter.dart` (chuyển sang logic)
- Modify (vá tạm để build xanh giữa các task — review 2026-12-08): `presentation/pages/product_catalog_tab_page.dart` (import `logic/product_list_filter.dart`; bỏ `case ProductListFilter.deleted` và dòng `ProductListFilter.deleted: _cubit.deletedCount!` ở :327-328), `presentation/widgets/product_catalog_list_body.dart:173` (bỏ nhánh `deleted`), `presentation/widgets/product_catalog_filter_chips.dart` (import mới), `test/features/catalog/presentation/catalog_5w_wide_layout_test.dart:10` (import mới), `test/.../pages/product_catalog_tab_page_test.dart` (xoá 4 ca `g2_*` ở đây thay vì Task 3). Task 3 / 4 mới xoá hẳn các file này
- Modify: `test/features/catalog/support/fake_catalog_backend.dart:817-860` (lọc tồn + 2 số), `support/fake_catalog_repositories.dart`, `support/recording_catalog_repositories.dart` (truyền `stockFilter`)
- Test: `test/features/catalog/logic/product_list_cubit_test.dart`, Create `test/features/catalog/logic/product_list_view_test.dart`, Modify `test/features/catalog/data/product_rpc_parity_test.dart` (tham số `p_stock_filter`)

**Interfaces:**
- Produces (dữ liệu):
  - `enum ProductStockFilter { inStock, outOfStock }` + `String toWire()` → `'in_stock'` / `'out_of_stock'` (trong `product_search.dart`).
  - `ProductSearchCriteria({…, ProductStockFilter? stockFilter})`, `final ProductStockFilter? stockFilter`; `ProductSearchCriteria copyWith({String? Function()? keyword, ProductSortOrder? sortOrder, ProductStockFilter? Function()? stockFilter, …})` (Q4).
  - `ProductSearchResultDto({…, int? inStockCount, int? outOfStockCount})`.
  - `ProductRepository.search` gửi `'p_stock_filter': criteria.stockFilter?.toWire()`; đọc `in_stock_count`, `out_of_stock_count`.
- Produces (logic):
  - `enum ProductListFilter { all, readyToSell, incomplete, inactive, inStock, outOfStock }` với `final String label` (chữ như cũ).
  - `ProductListFilter productListFilterOf(ProductSearchCriteria c)`: `stockFilter` → inStock / outOfStock; readiness → readyToSell / incomplete; `businessStatuses == {inactive}` → inactive; còn lại all.
  - `ProductSearchCriteria productListCriteria(ProductListFilter f, {String? keyword})`: như `_criteriaForFilter` cũ (`product_catalog_tab_page.dart:104-144`) bỏ nhánh deleted và `customFieldFilters`; inStock / outOfStock → `{active, inactive}` + `stockFilter`. Sort mặc định (giữ: đổi chip khi có từ khoá → `updatedAtDesc` như cũ).
  - `typedef ProductListEmptyCopy = ({String title, String? description, bool showCreate});` `ProductListEmptyCopy productListEmptyCopy({required ProductListFilter filter, required bool hasProducts})` (← `emptyCopy`).
  - `enum ProductStockTone { normal, out, muted }`; `typedef ProductStockText = ({String text, ProductStockTone tone});` `ProductStockText? productStockText(ProductListItemDto item)` (← `stockText`); `ProductStockText? productStockTextNarrow(ProductListItemDto item)` (← `stockMobile`, ĐVT = `item.baseUnit?.toLowerCase()`).
  - `String productCustomFieldValueText(CustomFieldListValueDto cf)` (← `product_list_item_tile.dart:69-82`).
  - `String productListSubtitle(ProductListItemDto item)` (← `itemTile` `sub`: tên thương mại · "Trường: giá trị" nối " · ").
  - Cubit: `ProductSearchCriteria get criteria` (Q23); `ProductListFilter get filter`; `Future<void> selectFilter(ProductListFilter f)`; `Future<void> retry()`; `int? inStockCount, outOfStockCount` (máy chủ); bỏ `deletedCount`; `void clearLoadMoreError()`.
  - State: `ProductListLoaded({…, String? loadMoreError})`; `ProductListError(String message, {bool canRetry = true})`.

- [ ] **Step 1: Viết test (đỏ)**

```dart
// product_list_view_test.dart
test('filterOf round-trips every filter', …)            // for f in values: productListFilterOf(productListCriteria(f)) == f
test('criteria keeps keyword, default sort', …)         // productListCriteria(incomplete, keyword: 'amox') → keyword 'amox', sortOrder updatedAtDesc, statuses {active, inactive}
test('stock criteria uses server filter', …)            // inStock → stockFilter inStock, readinessFilter null, statuses {active, inactive}
test('empty copy', …)                                   // (all, false) → ('Chưa có sản phẩm nào được tạo', null, true); (incomplete, true) → ('Không có sản phẩm "Thiếu dữ liệu"', null, false); (all, true) → ('Không tìm thấy sản phẩm', 'Hãy thử tìm kiếm với từ khóa khác hoặc tạo sản phẩm mới.', false)
test('stock text web / narrow', …)                      // stock null → ('Chưa TL tồn', muted) cả hai; 0 + label '0' → ('Hết', out) / ('Hết hàng', out); 24 + unit 'Hộp' → ('24', normal) / ('24 hộp', normal); 24 không unit → ('24', normal)
test('custom field number text', …)                     // fieldType number '1500' → '1.500'; '2.5' → '2,5'; text 'Viên nén' → 'Viên nén'
test('subtitle joins trade name and fields', …)         // 'Amoxi-Vet 500 · Dạng bào chế: Viên nén · Hàm lượng (mg): 500'; không gì → ''

// product_list_cubit_test.dart
test('selectFilter outOfStock sends server stock filter and keeps keyword', …)
test('selectFilter same filter does nothing', …)
test('counts only from unfiltered list, incl. stock', …)  // tải không lọc: inStock 29 / outOfStock 19 từ backend; selectFilter(inStock) → số không đổi
test('filter survives error and retry uses same criteria', …) // selectFilter(inactive) lỗi → filter == inactive; retry() → criteria statuses {inactive}
test('refresh while loading keeps criteria', …)          // selectFilter(inactive), đang Loading gọi fetchProducts(isRefresh: true) → search nhận statuses {inactive} (không rơi về {active})
test('permission error cannot retry', …)                // AppException(noPermission) → ProductListError.canRetry == false
test('load-more failure keeps page and sets loadMoreError', …) // trang 2 ném → state ProductListLoaded, items 20, loadMoreError != null; clearLoadMoreError() → null
test('load more ignored while loading', …)              // gọi fetchProducts() 2 lần liền khi đang Loading → 1 lời search
test('search while loading keeps filter and stock', …)  // selectFilter(outOfStock), đang Loading gọi searchByKeyword('amox') → criteria statuses {active, inactive}, stockFilter outOfStock, keyword 'amox', sort relevanceDesc
test('clearLoadMoreError emits state without error', …)  // sau lỗi trang 2: clearLoadMoreError() → state mới phát ra, loadMoreError == null (Equatable props)
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/catalog/logic/`
- [ ] **Step 3: Cài đặt** dữ liệu, `product_list_filter.dart`, `product_list_view.dart`, cubit / state; sửa fake backend (lọc tồn theo `stockQuantity > 0` / `<= 0 || null`; trả 2 số khi không lọc).
- [ ] **Step 4: Sửa test cũ đổi có chủ đích**: `counts groups and stock when catalog list is unfiltered` (số tồn từ backend), xoá `g2_deleted_count_set_only_for_deleted_criteria`; parity test thêm `p_stock_filter: null`.
- [ ] **Step 5: Chạy, xanh** — `cd apps/erp && flutter test test/features/catalog/logic/ test/features/catalog/data/ test/features/catalog/presentation/pages/product_catalog_tab_page_test.dart && dart analyze lib/features/catalog test/features/catalog` (không lỗi biên dịch sau khi vá tạm)

### Task 3: iPhone — `ProductListNarrow` + sheet Tồn kho

**Files:**
- Create: `apps/erp/lib/features/catalog/presentation/widgets/list/product_list_parts.dart` (`ProductThumb`, `ProductInactiveTag`, `ProductListErrorView`, `ProductListEmptyView`, `ProductSearchField`)
- Create: `presentation/widgets/list/product_list_narrow.dart`, `presentation/widgets/list/product_stock_filter_sheet.dart`
- Modify: `presentation/pages/product_catalog_tab_page.dart` (bỏ `_selectedFilter`, `_criteriaForFilter`, SP-02; `build` chọn Narrow / Wide; toast nạp thêm lỗi; ô tìm `initial` từ cubit — Q23)
- Delete: `widgets/product_list_item_tile.dart`, `product_list_item_skeleton_tile.dart`, `product_catalog_list_body.dart`, `product_catalog_filter_chips.dart`, `product_list_search_bar.dart`, `custom_field_filter_sheet.dart`; gỡ 3 dòng export ở `lib/features/catalog/presentation.dart:40-42`
- Test: Create `test/features/catalog/presentation/widgets/product_list_narrow_test.dart`; Modify `test/features/catalog/presentation/pages/product_catalog_tab_page_test.dart` (bỏ H2, `b3_*` dùng nhãn mới, `g2_*` đã xoá ở Task 2, `selectedId highlights…` dùng `ValueKey('product_row_…')`), `pages/product_soft_delete_e2e_test.dart:236-302` (tìm dòng theo `ValueKey`)

**Interfaces:**
- Consumes: Task 2 (`ProductListFilter`, `productStockTextNarrow`, `productListSubtitle`, `productListEmptyCopy`, `cubit.filter / selectFilter / retry / inStockCount / outOfStockCount / clearLoadMoreError`).
- Produces:
  - `ProductSearchField({Key? key, required ValueChanged<String> onChanged, double height = 44, String initial = ''})` — `TextField` hint "Tìm tên, SKU, barcode, thông tin bổ sung...", `Key('input_product_search')`, nút × `Key('btn_clear_product_search')` (xoá + gọi ngay `onChanged('')`), chờ 300 ms.
  - `ProductThumb({String? imageUrl, double size = 40})`, `ProductInactiveTag()`, `ProductListErrorView({required String message, VoidCallback? onRetry})`, `ProductListEmptyView({required ProductListEmptyCopy copy, VoidCallback? onCreate})`.
  - `ProductListNarrow({required ScrollController scrollController, required ValueChanged<ProductListItemDto> onOpen, required VoidCallback onCreate, required Future<void> Function() onRefresh, required VoidCallback onStockFilter, String? selectedId})` — đọc `ProductListCubit` bằng `BlocBuilder`.
  - `Future<ProductListFilter?> showProductStockFilterSheet(BuildContext context, {required ProductListFilter current, int? inStockCount, int? outOfStockCount})` (`showVAdaptiveSheet`, tiêu đề "Lọc theo tồn kho").

- [ ] **Step 1: Viết test (đỏ)** ở 390 × 844 với fake 25 sản phẩm (1 ngừng KD, 1 không ảnh, 1 không giá, 1 hết hàng):

```dart
testWidgets('header shows title and total', …)            // 'Sản phẩm', '25 sản phẩm'; không có Icon moreVert
testWidgets('row texts', …)                               // ValueKey('product_row_p1'): tên, '125.000 đ', '24 hộp'; không giá → 'Chưa có giá'; hết → 'Hết hàng'; ngừng KD → 'Ngừng KD' + Opacity 0.6 ở tên
testWidgets('status chips show counts and select', …)     // 'Thiếu dữ liệu' + '17'; chạm → cubit.filter == incomplete
testWidgets('stock button opens sheet and applies', …)    // chạm 'Tồn kho' → sheet 'Lọc theo tồn kho', 'Còn hàng' '29'; chạm 'Hết hàng' → filter outOfStock, nút đổi nhãn 'Hết hàng'
testWidgets('shown text uses filtered total', …)          // tổng toàn bộ 48; lọc incomplete total 30, đã tải 20 → 'Hiển thị 20 / 30 sản phẩm' (không '/ 48'); tải hết 30 → 'Hiển thị 30 sản phẩm'. (Bản trước dùng 17 / 17 — đã tải hết nên "/ total" bị ẩn, ca không kiểm được Q10)
testWidgets('error shows retry; permission has none', …)  // 'Lỗi: Đã xảy ra lỗi. Vui lòng thử lại.' + 'Thử lại' → retry gọi search; noPermission → không 'Thử lại'
testWidgets('load-more failure toast once', …)            // trang 2 ném → danh sách 20 dòng còn, VToast 'Không tải thêm được' 1 lần
testWidgets('loading shows 8 skeleton rows; more shows 3', …)
testWidgets('text scale 2.0 at 320 has no overflow', …)   // tester.view 320×640, MediaQuery textScaler 2.0; không exception tràn
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/catalog/presentation/widgets/product_list_narrow_test.dart`
- [ ] **Step 3: Cài đặt** theo mục "Code prototype → iPhone" + bảng ánh xạ; trang: hẹp → `ProductListNarrow`, toast nạp thêm lỗi bằng `BlocListener` (`loadMoreError != null` → `VToast.show(title: 'Không tải thêm được', message: …, type: danger)` rồi `clearLoadMoreError()`).
- [ ] **Step 4: Xoá file cũ, sửa test cũ** (danh sách Files). `grep -rn "ProductListItemTile\|ProductCatalogListBody\|ProductCatalogFilterChips\|ProductListSearchBar\|CustomFieldFilterSheet\|ProductListFilter.deleted" apps/erp/lib apps/erp/test` → rỗng.
- [ ] **Step 5: Chạy, xanh** — `cd apps/erp && flutter test test/features/catalog/presentation/widgets/product_list_narrow_test.dart test/features/catalog/presentation/pages/ test/features/catalog/presentation/t2f1_behavior_preservation_test.dart`

### Task 4: Web — `ProductListWide` + `ProductAreaWide` + shell / router / PCC tạm

**Files:**
- Create: `apps/erp/lib/features/catalog/presentation/widgets/list/product_list_wide.dart`, `presentation/product_area_wide.dart`
- Modify: `presentation/product_area_shell.dart`, `presentation/pages/product_catalog_tab_page.dart` (tham số `compact`; web → `ProductListWide`), `core/router/app_router.dart:529-583` (bỏ khối `isSplitOf`), `presentation/pages/product_control_center_page.dart:108,186-198` (Q16), `presentation/widgets/product_control_center_body.dart:151`, `features/dashboard/presentation/store_shell.dart:23-29` (Q17)
- Test: viết lại `test/features/catalog/presentation/catalog_5w_wide_layout_test.dart` → `catalog_t2f1_area_test.dart` (xoá file cũ); Create `test/features/catalog/presentation/widgets/product_list_wide_test.dart`; Modify `test/features/dashboard/presentation/store_shell_test.dart` (ca `shellRouteIsUnbounded`: thêm `/products/items`, `/products/items/p1` → true)

**Interfaces:**
- Consumes: Task 2, Task 3 (`ProductThumb`, `ProductInactiveTag`, `ProductListErrorView`, `ProductListEmptyView`, `ProductSearchField`).
- Produces:
  - `ProductListWide({required ScrollController scrollController, required ValueChanged<ProductListItemDto> onOpen, required VoidCallback onCreate, required bool compact, String? selectedId})`.
  - `const double kProductDetailPaneWidth = 560; const double kProductAreaOverlayBelow = 920; const double kProductTableHideCustomFieldsBelow = 800;` (trong `product_area_wide.dart`).
  - `ProductAreaWide({required Widget list, required Widget child, required bool paneOpen, required VoidCallback onClosePane})`.
  - `ProductCatalogTabPage({ProductListCubit? cubit, String? selectedId, bool compact = false})`.
  - `ProductAreaShell` như Q2 (chữ ký giữ).

- [ ] **Step 1: Viết test (đỏ)**

```dart
// product_list_wide_test.dart (1280 × 800, không khung)
testWidgets('header, tabs with counts, stock segment', …)   // 'Sản phẩm', '25 sản phẩm trong cửa hàng', Key('btn_create_product') có chữ 'Tạo sản phẩm'; tab 'Thiếu dữ liệu' + '17'; seg 'Còn hàng' + '29'
testWidgets('table columns and row cells', …)               // 'Thông tin bổ sung','Giá bán','ĐVT','Tồn kho'; dòng không giá → '—'; ngừng KD → 'Ngừng KD'
testWidgets('segment selects stock filter', …)              // chạm 'Hết hàng' → cubit.filter outOfStock; không tab nào selected
testWidgets('foot texts', …)                                // 'Hiển thị 20 / 25 sản phẩm' + 'Cuộn xuống để tải thêm'; tab 'Thiếu dữ liệu' (total 22) → 'Hiển thị 20 / 22 sản phẩm'; tải hết → 'Đã ở cuối danh sách'
testWidgets('hides custom fields column below 800', …)      // bề ngang 840 → không có 'Thông tin bổ sung'
testWidgets('compact shows 3 columns', …)                   // compact: true → không 'Thông tin bổ sung', không 'ĐVT'; có 'Giá bán','Tồn kho'
testWidgets('empty hides header create button', …)          // tổng 0 → find.byKey(Key('btn_create_product')) findsNothing; find.text('Tạo sản phẩm') findsOneWidget (nút trong khối rỗng)
testWidgets('enter on focused row opens', …)                // Tab tới dòng, Enter → onOpen gọi

// catalog_t2f1_area_test.dart (router thật như catalog_5w_wide_layout_test)
testWidgets('area_list_only_without_pane', …)               // 1280: /products/items → bảng đủ ngang, không ô 'Chọn một sản phẩm…'
testWidgets('area_select_row_opens_pane_and_url', …)        // chạm dòng → URL /products/items/p1, ngăn 560 bên phải, dòng chọn nền surfaceBrand
testWidgets('area_switch_a_to_b', …)                        // giữ ca split_switch_a_to_b cũ
testWidgets('area_single_list_instance', …)                  // 1280, ngăn mở: find.byType(ProductCatalogTabPage, skipOffstage: false) findsOneWidget; trang 2 lỗi → VToast 'Không tải thêm được' đúng 1 lần
testWidgets('area_filter_kept_when_opening_pane', …)        // chọn tab 'Thiếu dữ liệu' rồi mở dòng → tab vẫn chọn
testWidgets('area_overlay_below_920', …)                    // 900 × 800: ngăn đè (Stack), nền mờ; chạm nền mờ → URL /products/items
testWidgets('pane_has_close_button', …)                     // 1280: PCC có nút 'Đóng' → URL /products/items; 390: có ← không có ×
testWidgets('area_delete_clears_pane', …)                   // giữ ca split_delete_clears_detail
testWidgets('area_deactivate_refreshes_list', …)            // giữ ca split_deactivate_refreshes_list
testWidgets('resize_wide_to_narrow_keeps_filter', …)        // 1280 tìm 'amox' + lọc inactive + mở p6 → đổi 700 → ← → danh sách hẹp, chip 'Ngừng KD' chọn, ô Key('input_product_search') có chữ 'amox' (Q23)
testWidgets('resize_narrow_to_wide_after_push', …)          // 700: chạm dòng p1 (push) → đổi 1280 → bảng thu hẹp + ngăn có PCC p1, dòng p1 chọn; không ném lỗi
testWidgets('area_list_state_kept', …)                      // 1280: tìm 'a', cuộn bảng 300 → mở p1 → đổi 900 (đè) → chạm nền mờ đóng → chữ ô tìm còn 'a', offset cuộn không về 0 (Q3)
testWidgets('area_deep_link_selects_row', …)                // giữ ca split_deep_link_selects_row: mở thẳng /products/items/p1 ở 1280 → bảng thu hẹp + ngăn, dòng p1 chọn
testWidgets('subscreen_full_page_and_back', …)              // giữ ca split_subscreen_full_page (màn con vẫn toàn màn tới T2-F2)
testWidgets('subscreen_no_extra_back_to_pane', …)           // giữ ca split_w6_no_extra
testWidgets('sheets_are_dialogs_1280', …)                   // giữ ca w9_sheets_are_dialogs_1280
```

(Review 2026-12-08: bản trước bỏ sót 3 ca của file cũ — `split_deep_link_selects_row`, `split_w6_no_extra`, `w9_sheets_are_dialogs_1280` — khi xoá `catalog_5w_wide_layout_test.dart`; đã thêm lại ở trên.)

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/catalog/presentation/widgets/product_list_wide_test.dart test/features/catalog/presentation/catalog_t2f1_area_test.dart`
- [ ] **Step 3: Cài đặt** theo "Code prototype → Web", CSS khu, bảng ánh xạ, Q1–Q3, Q13–Q17.
- [ ] **Step 4: Kiểm không còn chia 2 cột** — `grep -rn "VListDetailLayout\|isSplitOf" apps/erp/lib/features/catalog apps/erp/lib/core/router` → rỗng.
- [ ] **Step 5: Chạy, xanh** — `cd apps/erp && flutter test test/features/catalog/presentation/ test/features/dashboard/`

### Task 5: Golden + đối chiếu ảnh + tài liệu

**Files:**
- Create: `apps/erp/test/features/catalog/presentation/t2f1_list_golden_test.dart`
- Modify: `docs/refactor/PLAN.md` (bảng 10-8 dòng "Theme 2 (TH-02)": cột "Plan chuyển Flutter" T2-F1…F6), `docs/refactor/CHECKLIST.md` (SP-02 ghi "bỏ — T2-F1"), `specs/themes/theme-02/03.design/prototype/html/README.md` (hiện trạng đợt 1 điểm 1–12: ghi "đã sửa T2-F1" ở điểm 1, 3, 4, 5, 6, 11; điểm 8, 9 giữ như prototype)

**Interfaces:**
- Consumes: dữ liệu `specs/themes/theme-02/03.design/prototype/html/app/data.js` (`PRODUCTS`, `COUNTS`) chép thành `ProductListItemDto` trong test; ảnh minh hoạ prototype → ô trống `ProductThumb` (ghi lệch chấp nhận).

- [ ] **Step 1: Golden** theo khuôn `test/features/partner/presentation/partner_list_golden_test.dart` (`RepaintBoundary` ở `MaterialApp.builder`, `loadInterFont`, font icon `VIcons`; ghi `${repoRoot()}/docs/refactor/plans/T2/img/T2-F1/flutter-<ca>-<rộng>.png`): mọi ca ở mục Ảnh × 390 / 1280 (trừ `stock-sheet` chỉ 390), cộng `list__loaded` 840 và 900, `area__pane-900` (khu có ngăn đè). Một ca 1280 có `StoreShell` thật (thanh bên 84).
- [ ] **Step 2: Chạy** — `cd apps/erp && flutter test test/features/catalog/presentation/t2f1_list_golden_test.dart --update-goldens`
- [ ] **Step 3: So từng cặp ảnh** ở mục Ảnh; sửa lệch > 2 px; lệch chấp nhận ghi ở Kết quả (ảnh minh hoạ ↔ ô trống, icon `tune` ↔ funnel, `warningBg` / `primary100`).
- [ ] **Step 4: Kiểm toàn phạm vi** — `cd apps/erp && flutter test test/features/catalog && dart analyze lib test && dart run tool/check_feature_imports.dart`. Kỳ vọng: PASS; không info / warning mới ở `features/catalog`; không vi phạm import mới.
- [ ] **Step 5: Tài liệu** (Files ở trên) và liệt kê toàn bộ file đã sửa ở mục Kết quả.

## Kiểm tay (người dùng)

- [ ] DB: `tools/db_check.sh catalog` xanh; reset Dev (`supabase db reset --linked`) khi người dùng đồng ý. **Chưa áp migration thì app mới không tải được danh sách sản phẩm** (app luôn gửi `p_stock_filter`); `db push` không áp lại migration đã chạy.
- [ ] iPhone: tìm, 4 chip, nút Tồn kho (sheet, nhãn đổi), cuộn nạp thêm, kéo làm mới, lỗi mạng → "Thử lại", tạo sản phẩm, mở PCC rồi ←.
- [ ] Web 1280: tab, nút phân đoạn tồn, Tab + Enter trên bảng, mở ngăn / đổi sản phẩm / × đóng, ← trình duyệt; 900: ngăn đè, chạm nền mờ; 840: cột Thông tin bổ sung ẩn.
- [ ] CHECKLIST SP-01 cột "Mới".

## Kết quả

**Task 0** (`t2f1_behavior_preservation_test.dart`, 8/8 trên code cũ và sau khi sửa): `t0_search_debounced_once`, `t0_chip_criteria`, `t0_chip_keeps_keyword`, `t0_scroll_loads_page_2`, `t0_title_count`, `t0_empty_copies`, `t0_empty_search_copy`, `t0_end_note`.

**Đã tạo** (`apps/erp/`):
- `lib/features/catalog/logic/product_list_filter.dart`, `logic/product_list_view.dart`
- `lib/features/catalog/presentation/product_area_wide.dart`
- `lib/features/catalog/presentation/widgets/list/` (`product_list_parts`, `product_list_narrow`, `product_list_wide`, `product_stock_filter_sheet`)
- `test/features/catalog/`: `logic/product_list_view_test.dart`, `presentation/catalog_t2f1_area_test.dart`, `presentation/t2f1_behavior_preservation_test.dart`, `presentation/t2f1_list_golden_test.dart`, `presentation/widgets/product_list_narrow_test.dart`, `presentation/widgets/product_list_wide_test.dart`, `support/list_page_harness.dart`, `support/paged_product_repository.dart`
- `docs/refactor/plans/T2/img/T2-F1/flutter-*.png`

**Đã sửa:** `lib/core/router/app_router.dart`; `lib/features/catalog/`: `data/models/product_search.dart`, `data/product_repository.dart`, `logic/product_list_cubit.dart`, `logic/product_list_state.dart`, `presentation.dart`, `presentation/pages/product_catalog_tab_page.dart`, `presentation/pages/product_control_center_page.dart`, `presentation/product_area_shell.dart`, `presentation/widgets/product_control_center_body.dart`; `lib/features/dashboard/presentation/store_shell.dart`; test: `data/product_rpc_parity_test`, `logic/product_list_cubit_test`, `presentation/catalog_5w_behavior_preservation_test`, `presentation/pages/product_catalog_tab_page_test`, `presentation/pages/product_soft_delete_e2e_test`, `support/fake_catalog_backend`, `dashboard/presentation/store_shell_test`. Ngoài app: `supabase/migrations/20260805003_catalog_search_products_summary_counts.sql`, `supabase/tests/catalog_stock_ledger.sql`, TH-02 (US-01.3, FR-03, KI-12), CHECKLIST (SP-02), README prototype Theme 2.

**Đã xoá:** `presentation/widgets/`: `custom_field_filter_sheet`, `product_catalog_filter_chips`, `product_catalog_list_body`, `product_list_filter`, `product_list_item_skeleton_tile`, `product_list_item_tile`, `product_list_search_bar`; test `catalog_5w_wide_layout_test`.

**Khác plan (đã quyết khi làm):**
- **Sửa tài liệu nghiệp vụ:** bảng US-01.3 của TH-02 trước ghi "Hết hàng = có hồ sơ tồn và = 0", mâu thuẫn Q5 của plan (tồn khả dụng ≤ 0, gồm cả sản phẩm ngừng KD) — đã sửa bảng theo Q5.
- Ca `t0_empty_copies` tách thành 2 (`t0_empty_copies`, `t0_empty_search_copy`).
- `kProductTableHideCustomFieldsBelow` đặt ở `product_list_wide.dart` (widget không import ngược khu).
- `PLAN.md` không đổi: dòng Theme 2 đã có link T2-F1.
- Số / tiền giữ định dạng của app ("125,000 đ", "1,500"), không theo prototype ("125.000 đ").
- Cubit bỏ qua kết quả của lời gọi cũ về muộn; `ProductListLoading` giữ `totalCount` để chân bảng không mất "/ N" khi tải thêm.
- Toast nạp thêm lỗi: "Không tải thêm được. <câu>"; chỉ thử lại khi người dùng cuộn lại.
- Trang đầu không đủ lấp khung (cửa sổ cao) thì tự nạp trang sau.
- "Tất cả" ở sheet / nút phân đoạn Tồn kho chỉ bỏ lọc tồn, không đụng chip / tab trạng thái.
- Bảng web có `ScaffoldMessenger` riêng (toast không hiện lặp ở bảng và ngăn).
- Xoá 2 ca e2e dựa chip "Đã xóa" (`fr02_03`, `fr04_01`); ca B3 chuyển sang khổ 390.
- `VSkeletonScope` chỉ bọc dòng khung xương (hết hoạt ảnh chạy mãi — nhiều ca lỗi sẵn do `pumpAndSettle` nay đạt).

**Lệch ảnh chấp nhận:** ảnh minh hoạ ↔ ô trống; icon `tune` ↔ phễu; icon trạng thái rỗng là hộp của DS; icon thanh điều hướng và chữ đầu logo là của khung hiện có; định dạng số; ảnh golden không có thanh trạng thái iOS; một số ca đã lọc ghi "Hiển thị n sản phẩm" + "Đã ở cuối danh sách" (dữ liệu giả của golden, không phải code); lệch 1 px do viền thẻ. `area__pane-900` chỉ so khung (nội dung ngăn là T2-F2).

**Kiểm (2026-12-08):**
- `flutter test test/features/catalog` → 573 đạt, 23 lỗi, cả 23 thuộc lỗi sẵn (trước khi sửa là 42).
- `flutter test test/features/dashboard` → 10 lỗi `home_golden_test`, có sẵn (chạy với `store_shell.dart` bản HEAD cũng 10 lỗi).
- `dart analyze lib test` → No issues found.
- `dart run tool/check_feature_imports.dart` → không thêm vi phạm.
- **Chưa chạy:** `tools/db_check.sh catalog` (người dùng chạy).

## Review

<!-- Claude ghi sau khi người dùng code xong -->
